CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MOVELOT_ITEM_DEL(
-- *****************************************************************************
-- Comment: 웹 품목이동(LOT3001_R01) 이동취소 - LOT 개별 (IO_MOVELOT_ITEM 으로 만든 이동, 출고·입고구분 027 만)
--          입고창고 LOT 에서 이동량을 빼 출고창고 LOT 로 돌려놓고, 그 LOT 의 상세 이력(COMOUTLOT·COMINLOT) 삭제
--          품목별로 묶인 COMOUT·COMIN 은 이동량만큼 줄이고, 남은 LOT 상세가 없으면 삭제
-- Create: 2026-12-14 11:55: 신정수
-- Modify: 2026-12-16 김영철 ERP 마감 테이블(MSTMAGAM_PRD) 법인 컬럼명 BDVCD → COMPANYCD 변경 반영. 마감 조회 값도 사업장코드 '71' 이 아니라 2공장이 속한 법인코드 '60' 으로 수정 (MSTMAGAM_PRD 는 법인 단위 마감)
-- *****************************************************************************
  IN $OUTKEY_LIST   MEDIUMTEXT,     -- 취소할 출고키 (COMOUTLOT.OUTKEY)
  IN $LOTKEY_LIST   MEDIUMTEXT      -- 취소할 LOT (COMOUTLOT.LOTKEY)
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$MOVETP    VARCHAR(10) DEFAULT '027';   -- 출고구분(OUTTP)·입고구분(INTP) : 창고이동(Web품목이동화면)
  DECLARE _$OUTKEY    VARCHAR(100);
  DECLARE _$INKEY     VARCHAR(100);
  DECLARE _$LOTKEY    VARCHAR(100);
  DECLARE _$GROUPKEY  VARCHAR(100);
  DECLARE _$ITEMID    VARCHAR(100);
  DECLARE _$OUTWARE   VARCHAR(20);
  DECLARE _$INWARE    VARCHAR(20);
  DECLARE _$OUTDATE   VARCHAR(10);
  DECLARE _$QTY       DECIMAL(20, 8);
  DECLARE _$INLOTQTY  DECIMAL(20, 8);
  DECLARE _$CNT       INT DEFAULT 0;

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  IF IFNULL($LOTKEY_LIST, '') = '' THEN
    CALL COMERR('취소할 이동 LOT 를 선택하세요.');
    LEAVE PROC;
  END IF;

  WHILE LENGTH(IFNULL($LOTKEY_LIST, '')) > 0 DO
    CALL COMSPLIT($OUTKEY_LIST, _$OUTKEY);
    CALL COMSPLIT($LOTKEY_LIST, _$LOTKEY);

    IF IFNULL(_$LOTKEY, '') <> '' THEN

      -- 1. 확인 : 이 화면(027)으로 이동한 LOT 인지
      IF NOT EXISTS (SELECT 1
                       FROM COMOUTLOT
                      INNER JOIN COMOUT ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY
                      WHERE COMOUTLOT.OUTKEY = _$OUTKEY
                        AND COMOUTLOT.LOTKEY = _$LOTKEY
                        AND COMOUT.OUTTP = _$MOVETP) THEN
        CALL COMERR(CONCAT('이미 취소되었거나 품목이동 화면에서 이동한 LOT 가 아닙니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      SELECT COMOUTLOT.WARECD, COMOUTLOT.OUTQTY, COMOUTLOT.OUTDATE, COMOUT.GROUPKEY, COMOUT.ITEMID
        INTO _$OUTWARE, _$QTY, _$OUTDATE, _$GROUPKEY, _$ITEMID
        FROM COMOUTLOT
        INNER JOIN COMOUT
          ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY
        WHERE COMOUTLOT.OUTKEY = _$OUTKEY
          AND COMOUTLOT.LOTKEY = _$LOTKEY
        LIMIT 1;

      -- 같은 이동(GROUPKEY)·같은 품목의 입고 1건 (IO_MOVELOT_ITEM 이 품목별로 COMIN 1건을 만든다)
      SET _$INKEY  = NULL;
      SET _$INWARE = NULL;
      SELECT COMIN.INKEY, COMIN.WARECD
        INTO _$INKEY, _$INWARE
        FROM COMIN
        INNER JOIN COMINLOT
          ON COMINLOT.INKEY = COMIN.INKEY
         AND COMINLOT.LOTKEY = _$LOTKEY
        WHERE COMIN.GROUPKEY = _$GROUPKEY
          AND COMIN.ITEMID = _$ITEMID
          AND COMIN.INTP = _$MOVETP
        LIMIT 1;

      IF _$INKEY IS NULL THEN
        CALL COMERR(CONCAT('입고 이력을 찾지 못했습니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      -- ERP 마감 확인 (이동일자)
      IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = _$OUTDATE) THEN
        CALL COMERR(CONCAT('ERP에서 마감된 일자 입니다. (', _$OUTDATE, ')'));
        LEAVE PROC;
      END IF;

      -- 입고창고 재고가 이동량보다 적으면 (이미 사용·이동됨) 취소 불가. FOR UPDATE : 확인~차감 사이 행 잠금
      SET _$INLOTQTY = NULL;
      SELECT COMLOT.LOTQTY
        INTO _$INLOTQTY
        FROM COMLOT
        WHERE COMLOT.LOTKEY = _$LOTKEY
          AND COMLOT.WARECD = _$INWARE
          FOR UPDATE;

      IF IFNULL(_$INLOTQTY, 0) < _$QTY THEN
        CALL COMERR(CONCAT('입고창고 재고가 이동량보다 적어 취소할 수 없습니다. (이미 사용된 재고)'
                          , '\n- 로트번호: ', _$LOTKEY
                          , '\n- 입고창고 재고: ', FORMAT(IFNULL(_$INLOTQTY, 0), 0)
                          , '\n- 이동량: ', FORMAT(_$QTY, 0)));
        LEAVE PROC;
      END IF;

      -- 2. 되돌림 : 입고창고 차감, 출고창고 복원
      UPDATE COMLOT
         SET COMLOT.LOTQTY = COMLOT.LOTQTY - _$QTY
           , COMLOT.CRTQTY = COMLOT.CRTQTY - _$QTY
           , COMLOT.MTIME  = CALLTIME()
           , COMLOT.MEMP   = CALLEMP()
           , COMLOT.MPRG   = CALLPRG()
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$INWARE;

      -- 이 이동으로 새로 만들어진 입고창고 LOT (수량 0, 생성량 0) 는 삭제
      DELETE FROM COMLOT
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$INWARE
         AND COMLOT.LOTQTY = 0
         AND COMLOT.CRTQTY = 0;

      UPDATE COMLOT
         SET COMLOT.LOTQTY = COMLOT.LOTQTY + _$QTY
           , COMLOT.MTIME  = CALLTIME()
           , COMLOT.MEMP   = CALLEMP()
           , COMLOT.MPRG   = CALLPRG()
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$OUTWARE;

      IF ROW_COUNT() = 0 THEN
        CALL COMERR(CONCAT('출고창고 LOT 를 찾지 못해 재고를 돌려놓지 못했습니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      -- 3. 이력 : 이 LOT 상세 삭제, 품목별 출고·입고는 수량 차감 후 남은 LOT 상세가 없으면 삭제
      DELETE FROM COMOUTLOT
       WHERE COMOUTLOT.OUTKEY = _$OUTKEY
         AND COMOUTLOT.LOTKEY = _$LOTKEY;

      DELETE FROM COMINLOT
       WHERE COMINLOT.INKEY = _$INKEY
         AND COMINLOT.LOTKEY = _$LOTKEY;

      UPDATE COMOUT
         SET COMOUT.OUTQTY = COMOUT.OUTQTY - _$QTY
       WHERE COMOUT.OUTKEY = _$OUTKEY;

      UPDATE COMIN
         SET COMIN.INQTY = COMIN.INQTY - _$QTY
       WHERE COMIN.INKEY = _$INKEY;

      IF NOT EXISTS (SELECT 1 FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY) THEN
        DELETE FROM COMOUT WHERE COMOUT.OUTKEY = _$OUTKEY;
      END IF;

      IF NOT EXISTS (SELECT 1 FROM COMINLOT WHERE COMINLOT.INKEY = _$INKEY) THEN
        DELETE FROM COMIN WHERE COMIN.INKEY = _$INKEY;
      END IF;

      SET _$CNT = _$CNT + 1;
    END IF;
  END WHILE;

  IF _$CNT = 0 THEN
    CALL COMERR('취소할 이동 LOT 가 없습니다.');
    LEAVE PROC;
  END IF;

  SELECT _$CNT AS DELCNT;

-- ****************************************************************************
END IF; END
