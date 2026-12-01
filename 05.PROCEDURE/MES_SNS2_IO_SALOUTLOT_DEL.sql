CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_SALOUTLOT_DEL(
-- *****************************************************************************
-- Comment: 출하 LOT 1개 삭제 (확정 출하의 LOT 하나만 재고 복원 후 삭제) - TML5000_R01 출하내역삭제 탭 [LOT 삭제]
--          IO_SALOUT_LOT_DEL(출하 1건 전체 삭제)의 LOT 단위판. 출고구분 01·011 만 ERP 삭제(D) 송신
--          출하에 LOT 가 남으면 출하·출고 수량만 줄이고, 하나도 안 남으면 출하·출고 이력도 지운다.
--          거래명세서(SALINVOICE)에 남은 LOT 가 없으면 거래명세서도 지운다.
-- Create: 2026-12-01 신정수
-- *****************************************************************************
  IN $SALOUTKEY  VARCHAR(20),     -- 출하번호 (확정 OUTYN = 'Y')
  IN $LOTKEY     VARCHAR(100)     -- 삭제할 LOT
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$WARECD     VARCHAR(100);
  DECLARE _$OUTTP      VARCHAR(10);
  DECLARE _$LOTQTY     DECIMAL(20, 8);
  DECLARE _$INVOICEKEY VARCHAR(50);
-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************
-- <출하 LOT 삭제 순서>
-- 1. 확정 출하·LOT 확인
-- 2. ERP 인터페이스 삭제 송신 (그 LOT 한 줄만, 출고구분 01·011)
-- 3. COMLOT 재고 복원 (출고창고의 그 LOT)
-- 4. COMOUTLOT·SALINVOICED·SALOUTLOT 에서 그 LOT 삭제
-- 5. 출하에 LOT 가 남으면 SALOUT·COMOUT 수량 감소, 안 남으면 COMOUT·SALOUT 삭제
-- 6. 거래명세서에 남은 LOT 가 없으면 SALINVOICE 삭제
-- ****************************************************************************

  -- 1. 확정 출하·LOT 확인
  IF IFNULL($SALOUTKEY, '') = '' OR IFNULL($LOTKEY, '') = '' THEN
    CALL COMERR('출하번호·LOT 가 없습니다. (IO_SALOUTLOT_DEL)');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY AND SALOUT.OUTYN = 'Y') THEN
    CALL COMERR('삭제할 출하가 없습니다.');
    LEAVE PROC;
  END IF;

  SET _$LOTQTY = (SELECT SALOUTLOT.LOTQTY FROM SALOUTLOT
                    WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY AND SALOUTLOT.LOTKEY = $LOTKEY
                    LIMIT 1);

  IF _$LOTQTY IS NULL THEN
    CALL COMERR(CONCAT('출하에 없는 LOT 입니다. 다시 조회하세요.', '\n- 로트번호: ', $LOTKEY));
    LEAVE PROC;
  END IF;

  SET _$WARECD = (SELECT SALOUT.WARECD FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY);
  SET _$OUTTP = (SELECT MAX(COMOUT.OUTTP) FROM COMOUT WHERE COMOUT.SALOUTKEY = $SALOUTKEY);
  SET _$INVOICEKEY = (SELECT MAX(SALINVOICED.INVOICEKEY) FROM SALINVOICED
                        WHERE SALINVOICED.SALOUTKEY = $SALOUTKEY AND SALINVOICED.LOTKEY = $LOTKEY);

  -- 2. ERP 인터페이스 (출하LOT : D, 그 LOT 만) - 삭제 전에 보내야 출하 정보를 읽을 수 있음
  IF IFNULL(_$OUTTP, '') IN ('01', '011') THEN
    SET @ERP_SALOUT_LOTKEY = $LOTKEY;   -- 이 호출 동안만 그 LOT 한 줄 송신 (끝나면 바로 되돌림)
    CALL IO_ERP_INTERFACE('SALOUTLOT', $SALOUTKEY, 'D');
    SET @ERP_SALOUT_LOTKEY = '';

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;
  END IF;

  -- 3. 재고 복원
  UPDATE COMLOT
     SET COMLOT.LOTQTY = COMLOT.LOTQTY + _$LOTQTY
       , COMLOT.MTIME  = CALLTIME()
       , COMLOT.MEMP   = CALLEMP()
       , COMLOT.MPRG   = CALLPRG()
   WHERE COMLOT.LOTKEY = $LOTKEY
     AND COMLOT.WARECD = _$WARECD;

  -- 4. 그 LOT 의 출고 이력·거래명세서 상세·출하 LOT 삭제
  DELETE FROM COMOUTLOT
   WHERE COMOUTLOT.OUTKEY IN (SELECT COMOUT.OUTKEY FROM COMOUT WHERE COMOUT.SALOUTKEY = $SALOUTKEY)
     AND COMOUTLOT.LOTKEY = $LOTKEY;

  DELETE FROM SALINVOICED
   WHERE SALINVOICED.SALOUTKEY = $SALOUTKEY
     AND SALINVOICED.LOTKEY = $LOTKEY;

  DELETE FROM SALOUTLOT
   WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
     AND SALOUTLOT.LOTKEY = $LOTKEY;

  -- 5. 출하에 LOT 가 남으면 수량만 줄이고, 안 남으면 출고 이력·출하 삭제
  IF EXISTS (SELECT 1 FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY) THEN
    UPDATE SALOUT
       SET SALOUT.OUTQTY = SALOUT.OUTQTY - _$LOTQTY
         , SALOUT.MTIME  = CALLTIME()
         , SALOUT.MEMP   = CALLEMP()
         , SALOUT.MPRG   = CALLPRG()
     WHERE SALOUT.SALOUTKEY = $SALOUTKEY;

    UPDATE COMOUT
       SET COMOUT.OUTQTY = COMOUT.OUTQTY - _$LOTQTY
         , COMOUT.MTIME  = CALLTIME()
         , COMOUT.MEMP   = CALLEMP()
         , COMOUT.MPRG   = CALLPRG()
     WHERE COMOUT.SALOUTKEY = $SALOUTKEY;
  ELSE
    DELETE FROM COMOUTLOT
     WHERE COMOUTLOT.OUTKEY IN (SELECT COMOUT.OUTKEY FROM COMOUT WHERE COMOUT.SALOUTKEY = $SALOUTKEY);
    DELETE FROM COMOUT WHERE COMOUT.SALOUTKEY = $SALOUTKEY;
    DELETE FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY;
  END IF;

  -- 6. 거래명세서에 남은 LOT 가 없으면 거래명세서도 삭제
  IF IFNULL(_$INVOICEKEY, '') <> ''
     AND NOT EXISTS (SELECT 1 FROM SALINVOICED WHERE SALINVOICED.INVOICEKEY = _$INVOICEKEY) THEN
    DELETE FROM SALINVOICE WHERE SALINVOICE.INVOICEKEY = _$INVOICEKEY;
  END IF;

-- ****************************************************************************
END IF; END
