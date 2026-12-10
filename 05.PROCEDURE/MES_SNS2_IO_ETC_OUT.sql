CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_ETC_OUT(
-- *****************************************************************************
-- Comment: 기타 출고 프로시저
-- Create: 2026-09-04: 김영철
-- Modify: 2026-11-11: ERP 인터페이스(ETC_OUT) 송신 추가
-- Modify: 2026-11-19: 출고구분을 ETCTP 로 받아 COMOUTLOT.ETCTP·COMOUT.ETCTP 에 저장, OUTTP 는 99 고정
-- Modify: 2026-12-09 김영철 로트별 창고 리스트($WARECDLIST) 추가 - 같은 로트번호가 두 창고에 있으면 창고를 로트번호만으로 찾을 때 'Result consisted of more than one row' 오류. 리스트가 비면 재고(LOTQTY)가 있는 창고로 찾음
-- Modify: 2026-12-10 신정수 출고수량이 그 로트·창고 재고보다 많으면 오류 (화면에서만 검사하던 것). 창고를 못 찾으면 앞 로트 창고가 남던 것 수정
-- ***************************************************************************** 
 IN $ITEMID         VARCHAR(50),
 IN $OUTDATE         VARCHAR(10),
 IN $ETCTP           VARCHAR(20),   -- 출고구분 (공통코드 ETCTP)
 IN $EMPCD          VARCHAR(20),
 IN $REMARK         VARCHAR(100),

 IN $LOTKEYLIST     MEDIUMTEXT,
 IN $OUTQTYLIST      MEDIUMTEXT,
 IN $WARECDLIST      MEDIUMTEXT    -- 로트별 출고창고 (LOTKEYLIST 와 같은 순서, 빈값이면 재고 있는 창고)
 
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

 DECLARE _$LOTKEY   VARCHAR(100);
 DECLARE _$OUTQTY    VARCHAR(100);
 DECLARE _$OUTKEY    VARCHAR(100);
 DECLARE _$WARECD    VARCHAR(20);
 DECLARE _$WARECD_IN VARCHAR(20);

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************
-- <기타출고 이력생성 순서 > 
-- 1. 기타출고 이력
-- 1_1. 출고수량 입력여부 확인
-- 1_2. COMOUTLOT 생성
-- 1_3. COMOUT 생성
-- 1_4. COMLOT 업데이트
-- ****************************************************************************
  IF $ITEMID = '' THEN
    CALL COMERR('품목ID가 없습니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

  IF $OUTDATE = '' THEN
    CALL COMERR('출고일자가 없습니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

  IF $ETCTP = '' THEN
    CALL COMERR('출고구분이 없습니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

  IF $EMPCD = '' THEN
    CALL COMERR('사원이 없습니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT EMPCD FROM MSTEMP WHERE EMPCD =  $EMPCD) THEN
    CALL COMERR('존재하지 않는 사원입니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

  IF $REMARK = '' THEN
    CALL COMERR('사유가 없습니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

  IF $LOTKEYLIST = '' THEN
    CALL COMERR('로트리스트가 없습니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

  IF $OUTQTYLIST = '' THEN
    CALL COMERR('출고수량 리스트가 없습니다. (IO_OUT_ETC)');
    LEAVE PROC;
  END IF;

--   SET _$SUMOUTQTY = 0;

  WHILE LENGTH($LOTKEYLIST) > 0 DO

    CALL COMSPLIT($LOTKEYLIST, _$LOTKEY);
    CALL COMSPLIT($OUTQTYLIST, _$OUTQTY);

    SET _$WARECD_IN = '';
    SET _$WARECD    = '';   -- 아래 SELECT INTO 가 못 찾으면 앞 로트의 창고가 남으므로 비움
    IF IFNULL($WARECDLIST, '') <> '' THEN
      CALL COMSPLIT($WARECDLIST, _$WARECD_IN);
    END IF;

    IF IFNULL(_$WARECD_IN, '') <> '' THEN
      SET _$WARECD = _$WARECD_IN;
    ELSE
      SELECT WARECD INTO _$WARECD
        FROM COMLOT
       WHERE LOTKEY = _$LOTKEY
         AND ITEMID = $ITEMID
         AND LOTQTY > 0
       ORDER BY LOTQTY DESC
       LIMIT 1;
    END IF;

    SET _$OUTKEY = GETKEY('OUTKEY'); 

-- ----------------------------------------------------------------------------------------------------------------------------------------
    -- 1_1. 출고수량 여부 확인
    IF _$OUTQTY <= 0 THEN
      CALL COMERR('출고수량을 확인바랍니다. (IO_OUT_ETC)');
      LEAVE PROC;
    END IF;

    -- 1_1_2. 재고 확인 : 출고수량이 그 로트·창고 재고보다 많으면 오류
    IF CAST(_$OUTQTY AS DECIMAL(20, 8)) > IFNULL((SELECT SUM(COMLOT.LOTQTY)
                                                   FROM COMLOT
                                                  WHERE COMLOT.LOTKEY = _$LOTKEY
                                                    AND COMLOT.ITEMID = $ITEMID
                                                    AND COMLOT.WARECD = _$WARECD), 0) THEN
      CALL COMERR(CONCAT('출고수량이 재고보다 많습니다. (로트: ', _$LOTKEY, ', 창고: ', IFNULL(GPCD('WARECD', _$WARECD), _$WARECD), ') (IO_OUT_ETC)'));
      LEAVE PROC;
    END IF;
-- ----------------------------------------------------------------------------------------------------------------------------------------
-- 1_2. COMOUTLOT 테이블에 출고정보가 INSERT
    INSERT INTO COMOUTLOT
      (OUTKEY, LOTKEY, WARECD, OUTTP, ETCTP, OUTDATE, OUTQTY, ITEMID,  RTIME, REMP, RPRG)
      VALUES
      (_$OUTKEY, _$LOTKEY, _$WARECD, '99', $ETCTP, $OUTDATE, _$OUTQTY, $ITEMID, CALLTIME(), CALLEMP(), CALLPRG());   -- OUTTP 99 고정 (기타출고)
-- ----------------------------------------------------------------------------------------------------------------------------------------
-- 1_3. COMOUT 테이블 출고정보 UPDATE
    INSERT INTO COMOUT
      (OUTKEY, WARECD, OUTTP, ETCTP, OUTDATE, 
       OUTQTY, ITEMID, EMPCD, REMARK, 
       RTIME, REMP, RPRG)
      VALUES
      (_$OUTKEY, _$WARECD, '99', $ETCTP, $OUTDATE, 
       _$OUTQTY, $ITEMID, $EMPCD, $REMARK, 
       CALLTIME(), CALLEMP(), CALLPRG());
  
-- ----------------------------------------------------------------------------------------------------------------------------------------
  -- 1_4. COMLOT 테이블 출고정보 UPDATE
      UPDATE COMLOT
        SET LOTQTY = LOTQTY - _$OUTQTY,
            MTIME = CALLTIME(),
            MEMP = CALLEMP(),
            MPRG = CALLPRG()
      WHERE LOTKEY = _$LOTKEY
        AND ITEMID = $ITEMID
        AND WARECD = _$WARECD;

-- ----------------------------------------------------------------------------------------------------------------------------------------
  -- 1_5. ERP 인터페이스 (기타출고 : I, LOT 별 출고번호 OUTKEY)
      CALL IO_ERP_INTERFACE('ETC_OUT', _$OUTKEY, 'I');

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;

    END WHILE;

-- ****************************************************************************
END IF; END