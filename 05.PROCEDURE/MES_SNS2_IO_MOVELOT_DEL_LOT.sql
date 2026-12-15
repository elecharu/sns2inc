CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MOVELOT_DEL_LOT(
-- *****************************************************************************
-- Comment: 무상사급 납품(외주이동, TML1010 R02) LOT 단위 삭제 - IO_MOVELOT_DEL 은 거래명세서 전체를 지우지만, 이 프로시저는 고른 LOT 만 지움
--          외주이동은 입고 전까지 재고가 움직이지 않으므로 거래명세서 상세(MTRCUST_INVOICE_DETAIL)만 지우고, 남은 LOT 이 없으면 헤더도 삭제
--          출고이력이 있는 예전 거래명세서는 그 LOT 의 출고이력만 재고 복원 후 삭제
--          입고(MTRIN)가 끝난 거래명세서는 삭제 불가
-- Create: 2026-12-02 김영철
-- *****************************************************************************
  IN $INVOICEKEY   VARCHAR(100),
  IN $LOTKEY_LIST  MEDIUMTEXT      -- 삭제할 LOT 목록 (COMSPLIT 구분자)
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  DECLARE _$LOTLIST    MEDIUMTEXT;
  DECLARE _$LOTKEY     VARCHAR(100);
  DECLARE _$OUTKEY     VARCHAR(100);
  DECLARE _$WARECD     VARCHAR(100);
  DECLARE _$QTY        DECIMAL(20, 8);
  DECLARE _$CNT        INT DEFAULT 0;

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  IF IFNULL($INVOICEKEY, '') = '' OR IFNULL($LOTKEY_LIST, '') = '' THEN
    CALL COMERR('삭제할 LOT 을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT 1 FROM MTRIN WHERE INVOICEKEY = $INVOICEKEY) THEN
    CALL COMERR('이미 S&S에 입고된 내용은 삭제할 수 없습니다.');
    LEAVE PROC;
  END IF;

  -- 1. 전부 확인한 뒤에 쓴다
  SET _$LOTLIST = $LOTKEY_LIST;

  WHILE LENGTH(_$LOTLIST) > 0 DO
    CALL COMSPLIT(_$LOTLIST, _$LOTKEY);

    IF IFNULL(_$LOTKEY, '') <> '' AND
       NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_DETAIL WHERE INVOICEKEY = $INVOICEKEY AND LOTKEY = _$LOTKEY) THEN
      CALL COMERR(CONCAT('이미 삭제되었거나 없는 LOT 입니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;
  END WHILE;

  -- 2. 삭제
  SET _$LOTLIST = $LOTKEY_LIST;

  WHILE LENGTH(_$LOTLIST) > 0 DO
    CALL COMSPLIT(_$LOTLIST, _$LOTKEY);

    IF IFNULL(_$LOTKEY, '') <> '' THEN

      -- 예전 방식(이동 시 재고 차감) 으로 등록된 거래명세서 : 그 LOT 의 출고이력 삭제 + 재고 복원
      WHILE EXISTS (SELECT 1 FROM COMOUT
                     INNER JOIN COMOUTLOT ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
                     WHERE COMOUT.INVOICEKEY = $INVOICEKEY AND COMOUTLOT.LOTKEY = _$LOTKEY) DO

        SELECT COMOUT.OUTKEY, COMOUT.WARECD, COMOUTLOT.OUTQTY
          INTO _$OUTKEY, _$WARECD, _$QTY
          FROM COMOUT
         INNER JOIN COMOUTLOT ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
         WHERE COMOUT.INVOICEKEY = $INVOICEKEY AND COMOUTLOT.LOTKEY = _$LOTKEY
         LIMIT 1;

        UPDATE COMLOT
           SET COMLOT.LOTQTY = COMLOT.LOTQTY + _$QTY,
               COMLOT.MTIME = CALLTIME(),
               COMLOT.MEMP = CALLEMP(),
               COMLOT.MPRG = CALLPRG()
         WHERE COMLOT.LOTKEY = _$LOTKEY
           AND COMLOT.WARECD = _$WARECD;

        DELETE FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY AND COMOUTLOT.LOTKEY = _$LOTKEY;
        UPDATE COMOUT SET COMOUT.OUTQTY = COMOUT.OUTQTY - _$QTY WHERE COMOUT.OUTKEY = _$OUTKEY;
        DELETE FROM COMOUT WHERE COMOUT.OUTKEY = _$OUTKEY
           AND NOT EXISTS (SELECT 1 FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY);
      END WHILE;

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
