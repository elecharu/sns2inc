CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MOVELOT_OSC_DEL_LOT(
-- *****************************************************************************
-- Comment: 외주간 이동(거래명세서 04) LOT 단위 삭제 - IO_MOVELOT_OSC_DEL 은 거래명세서 전체를 지우지만, 이 프로시저는 고른 LOT 만 되돌림
--          이동받은 외주창고에서 그 LOT 의 이동량을 빼 원래 외주창고로 돌려놓고, 그 LOT 의 출고·입고 이력과 거래명세서 상세를 삭제
--          남은 LOT 이 없으면 거래명세서 헤더·출고·입고 헤더도 삭제. ERP 로는 그 LOT 의 I 행만 D 로 송신 (WORK_DEL + @ERP_WORK_LOTKEY)
--          시편수량이 있는 LOT 은 삭제 불가
-- Create: 2026-12-02 김영철
-- Modify: 2026-12-16 김영철 ERP 마감 테이블(MSTMAGAM_PRD) 법인 컬럼명 BDVCD → COMPANYCD 변경 반영. 마감 조회 값도 사업장코드 '71' 이 아니라 2공장이 속한 법인코드 '60' 으로 수정 (MSTMAGAM_PRD 는 법인 단위 마감)
-- *****************************************************************************
  IN $INVOICEKEY   VARCHAR(100),
  IN $LOTKEY_LIST  MEDIUMTEXT      -- 삭제할 LOT 목록 (COMSPLIT 구분자)
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$LOTLIST    MEDIUMTEXT;
  DECLARE _$LOTKEY     VARCHAR(100);
  DECLARE _$MOVEWARECD VARCHAR(20);
  DECLARE _$MAGAMDT    VARCHAR(10);
  DECLARE _$OUTKEY     VARCHAR(100);
  DECLARE _$OUTWARE    VARCHAR(20);
  DECLARE _$INKEY      VARCHAR(100);
  DECLARE _$QTY        DECIMAL(20, 8);
  DECLARE _$CNT        INT DEFAULT 0;

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  IF IFNULL($INVOICEKEY, '') = '' OR IFNULL($LOTKEY_LIST, '') = '' THEN
    CALL COMERR('삭제할 LOT 을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY AND INVOICETP = '04') THEN
    CALL COMERR('외주간 이동 거래명세서가 아닙니다.');
    LEAVE PROC;
  END IF;

  -- ERP 마감 확인
  SET _$MAGAMDT = (SELECT LEFT(INVOICEDATE, 10) FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY);

  IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = _$MAGAMDT) THEN
    CALL COMERR(CONCAT('ERP에서 마감된 일자 입니다. (', _$MAGAMDT, ')'));
    LEAVE PROC;
  END IF;

  -- 이동받은 외주창고
  SELECT MSTWARE.WARECD
    INTO _$MOVEWARECD
    FROM MTRCUST_INVOICE_HEADER AS H
   INNER JOIN MSTWARE ON MSTWARE.CUSTCD = H.CUSTCD_RECIEVER
                     AND MSTWARE.FACTORYCD = '07'
   WHERE H.INVOICEKEY = $INVOICEKEY
   LIMIT 1;

  IF IFNULL(_$MOVEWARECD, '') = '' THEN
    CALL COMERR('이동 창고 정보가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 1. 전부 확인한 뒤에 쓴다
  SET _$LOTLIST = $LOTKEY_LIST;

  WHILE LENGTH(_$LOTLIST) > 0 DO
    CALL COMSPLIT(_$LOTLIST, _$LOTKEY);

    IF IFNULL(_$LOTKEY, '') <> '' THEN

      IF NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_DETAIL WHERE INVOICEKEY = $INVOICEKEY AND LOTKEY = _$LOTKEY) THEN
        CALL COMERR(CONCAT('이미 삭제되었거나 없는 LOT 입니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      IF EXISTS (SELECT 1 FROM MTRCUST_INVOICE_DETAIL WHERE INVOICEKEY = $INVOICEKEY AND LOTKEY = _$LOTKEY AND IFNULL(TESTQTY, 0) > 0) THEN
        CALL COMERR(CONCAT('시편수량이 있는 LOT 은 삭제할 수 없습니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      SET _$QTY = NULL;
      SET _$QTY = (SELECT SUM(COMOUTLOT.OUTQTY)
                     FROM COMOUT
                    INNER JOIN COMOUTLOT ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
                    WHERE COMOUT.INVOICEKEY = $INVOICEKEY
                      AND COMOUT.OUTTP = '83'
                      AND COMOUTLOT.LOTKEY = _$LOTKEY);

      IF _$QTY IS NULL THEN
        CALL COMERR(CONCAT('이동 이력이 없는 LOT 입니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      IF IFNULL((SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = _$MOVEWARECD), 0) < _$QTY THEN
        CALL COMERR(CONCAT('이동받은 창고 재고가 이동량보다 적어 삭제할 수 없습니다. (이미 사용된 재고)'
                          , '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;
    END IF;
  END WHILE;

  -- 2. 되돌림·삭제
  SET _$LOTLIST = $LOTKEY_LIST;

  WHILE LENGTH(_$LOTLIST) > 0 DO
    CALL COMSPLIT(_$LOTLIST, _$LOTKEY);

    IF IFNULL(_$LOTKEY, '') <> '' THEN

      SELECT COMOUT.OUTKEY, COMOUT.WARECD, COMOUTLOT.OUTQTY
        INTO _$OUTKEY, _$OUTWARE, _$QTY
        FROM COMOUT
       INNER JOIN COMOUTLOT ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
       WHERE COMOUT.INVOICEKEY = $INVOICEKEY
         AND COMOUT.OUTTP = '83'
         AND COMOUTLOT.LOTKEY = _$LOTKEY
       LIMIT 1;

      SET _$INKEY = NULL;
      SET _$INKEY = (SELECT COMIN.INKEY
                       FROM COMIN
                      INNER JOIN COMINLOT ON COMINLOT.INKEY = COMIN.INKEY
                      WHERE COMIN.INVOICEKEY = $INVOICEKEY
                        AND COMIN.INTP = '83'
                        AND COMINLOT.LOTKEY = _$LOTKEY
                      LIMIT 1);

      -- 2-1. 이동받은 외주창고에서 빼고, 이동으로 새로 만들어진 수량 0 LOT 은 삭제, 원래 외주창고로 복원
      UPDATE COMLOT
         SET COMLOT.LOTQTY = COMLOT.LOTQTY - _$QTY
           , COMLOT.MTIME  = CALLTIME()
           , COMLOT.MEMP   = CALLEMP()
           , COMLOT.MPRG   = CALLPRG()
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$MOVEWARECD;

      DELETE FROM COMLOT
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$MOVEWARECD
         AND COMLOT.LOTQTY = 0;

      UPDATE COMLOT
         SET COMLOT.LOTQTY = COMLOT.LOTQTY + _$QTY
           , COMLOT.MTIME  = CALLTIME()
           , COMLOT.MEMP   = CALLEMP()
           , COMLOT.MPRG   = CALLPRG()
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$OUTWARE;

      -- 2-2. ERP : 그 LOT 의 I 행만 D 로 다시 송신 (이력을 지우기 전에)
      SET @ERP_WORK_LOTKEY = _$LOTKEY;
      CALL IO_ERP_INTERFACE('WORK_DEL_INV', $INVOICEKEY, 'D');
      SET @ERP_WORK_LOTKEY = '';

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;

      -- 2-3. 이력 : LOT 상세만 지우고 수량을 줄임, 남은 LOT 이 없을 때만 헤더 삭제
      DELETE FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY AND COMOUTLOT.LOTKEY = _$LOTKEY;
      UPDATE COMOUT SET COMOUT.OUTQTY = COMOUT.OUTQTY - _$QTY WHERE COMOUT.OUTKEY = _$OUTKEY;
      DELETE FROM COMOUT WHERE COMOUT.OUTKEY = _$OUTKEY
         AND NOT EXISTS (SELECT 1 FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY);

      IF _$INKEY IS NOT NULL THEN
        DELETE FROM COMINLOT WHERE COMINLOT.INKEY = _$INKEY AND COMINLOT.LOTKEY = _$LOTKEY;
        UPDATE COMIN SET COMIN.INQTY = COMIN.INQTY - _$QTY WHERE COMIN.INKEY = _$INKEY;
        DELETE FROM COMIN WHERE COMIN.INKEY = _$INKEY
           AND NOT EXISTS (SELECT 1 FROM COMINLOT WHERE COMINLOT.INKEY = _$INKEY);
      END IF;

      DELETE FROM MTRCUST_INVOICE_DETAIL WHERE INVOICEKEY = $INVOICEKEY AND LOTKEY = _$LOTKEY;

      SET _$CNT = _$CNT + 1;
    END IF;
  END WHILE;

  DELETE FROM MTRCUST_INVOICE_HEADER
   WHERE INVOICEKEY = $INVOICEKEY
     AND NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_DETAIL AS D WHERE D.INVOICEKEY = $INVOICEKEY);

  SELECT _$CNT AS DELCNT;

-- ****************************************************************************
END IF; END
