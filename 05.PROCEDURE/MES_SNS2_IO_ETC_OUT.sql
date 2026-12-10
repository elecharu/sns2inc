CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_ETC_OUT(
-- *****************************************************************************
-- Comment: 기타 출고 프로시저
-- Create: 2026-09-04: 김영철
-- Modify: 2026-11-11: ERP 인터페이스(ETC_OUT) 송신 추가
-- Modify: 2026-11-19: 출고구분을 ETCTP 로 받아 COMOUTLOT.ETCTP·COMOUT.ETCTP 에 저장, OUTTP 는 99 고정
-- Modify: 2026-12-09 김영철 로트별 창고 리스트($WARECDLIST) 추가 - 같은 로트번호가 두 창고에 있으면 창고를 로트번호만으로 찾을 때 'Result consisted of more than one row' 오류. 리스트가 비면 재고(LOTQTY)가 있는 창고로 찾음
-- Modify: 2026-12-10 신정수 출고수량이 그 로트·창고 재고보다 많으면 오류 (화면에서만 검사하던 것). 창고를 못 찾으면 앞 로트 창고가 남던 것 수정
-- Modify: 2026-12-10 김영철 예외처리 보강 - 출고일자 형식·미래일자·LOT 제조일자 이전 차단, 출고창고별 재고 부족 차단(음수 재고 방지, 행 잠금), 재고 UPDATE 영향 행 확인, 로트마다 창고 초기화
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
 DECLARE _$OUTQTY_N DECIMAL(20,8) DEFAULT 0;
 DECLARE _$LOTQTY   DECIMAL(20,8) DEFAULT 0;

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

  -- 2026-12-10 출고일자는 YYYY-MM-DD 형식의 실제 날짜여야 하고, 오늘보다 미래일 수 없다
  IF IFNULL(DATE_FORMAT(STR_TO_DATE($OUTDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $OUTDATE THEN
    CALL COMERR(CONCAT('출고일자 형식이 올바르지 않습니다. [', $OUTDATE, '] YYYY-MM-DD (IO_OUT_ETC)'));
    LEAVE PROC;
  END IF;

  IF $OUTDATE > GETDATE() THEN
    CALL COMERR(CONCAT('출고일자는 오늘보다 미래일 수 없습니다. [', $OUTDATE, '] (IO_OUT_ETC)'));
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

    SET _$WARECD    = '';   -- 2026-12-10 이전 로트의 창고가 남지 않게 매번 초기화
    SET _$WARECD_IN = '';
    IF IFNULL($WARECDLIST, '') <> '' THEN
      CALL COMSPLIT($WARECDLIST, _$WARECD_IN);
    END IF;

    IF IFNULL(_$WARECD_IN, '') <> '' THEN
      SET _$WARECD = _$WARECD_IN;
    ELSE
      -- 2026-12-10 재고 있는 창고가 없으면 SELECT INTO 의 NOT FOUND 오류 대신 안내 메시지
      SET _$WARECD = IFNULL((SELECT WARECD
                               FROM COMLOT
                              WHERE LOTKEY = _$LOTKEY
                                AND ITEMID = $ITEMID
                                AND LOTQTY > 0
                              ORDER BY LOTQTY DESC
                              LIMIT 1), '');
    END IF;

    IF IFNULL(_$WARECD, '') = '' THEN
      CALL COMERR(CONCAT('출고할 재고가 있는 창고를 찾을 수 없습니다. 로트=', _$LOTKEY, ' (IO_OUT_ETC)'));
      LEAVE PROC;
    END IF;

    SET _$OUTKEY = GETKEY('OUTKEY'); 

-- ----------------------------------------------------------------------------------------------------------------------------------------
    -- 1_1. 출고수량 여부 확인
    IF IFNULL(_$OUTQTY, '') = '' THEN
      CALL COMERR('출고수량을 확인바랍니다. (IO_OUT_ETC)');
      LEAVE PROC;
    END IF;

    SET _$OUTQTY_N = CAST(_$OUTQTY AS DECIMAL(20,8));
    IF _$OUTQTY_N <= 0 THEN
      CALL COMERR('출고수량을 확인바랍니다. (IO_OUT_ETC)');
      LEAVE PROC;
    END IF;

    -- 2026-12-10 출고창고에 그 로트가 있어야 하고, 재고가 출고수량 이상이어야 한다 (음수 재고 방지. 같은 로트 동시 출고를 막으려고 행 잠금)
    IF NOT EXISTS (SELECT 1 FROM COMLOT WHERE LOTKEY = _$LOTKEY AND ITEMID = $ITEMID AND WARECD = _$WARECD) THEN
      CALL COMERR(CONCAT('출고창고에 해당 로트가 없습니다. 로트=', _$LOTKEY, ' 창고=', _$WARECD, ' (IO_OUT_ETC)'));
      LEAVE PROC;
    END IF;

    SELECT LOTQTY INTO _$LOTQTY
      FROM COMLOT
     WHERE LOTKEY = _$LOTKEY
       AND ITEMID = $ITEMID
       AND WARECD = _$WARECD
       FOR UPDATE;

    IF _$LOTQTY < _$OUTQTY_N THEN
      CALL COMERR(CONCAT('재고가 부족합니다. 로트=', _$LOTKEY, ' 창고=', _$WARECD, ' 재고=', _$LOTQTY, ' 출고=', _$OUTQTY_N, ' (IO_OUT_ETC)'));
      LEAVE PROC;
    END IF;

    -- 로트 제조일자보다 앞선 일자로는 출고할 수 없다
    IF EXISTS (SELECT 1 FROM COMLOT WHERE LOTKEY = _$LOTKEY AND WARECD = _$WARECD AND PRDDATE <> '' AND PRDDATE > $OUTDATE) THEN
      CALL COMERR(CONCAT('로트의 제조일자보다 앞선 일자로 출고할 수 없습니다. 로트=', _$LOTKEY, ' 출고일자=', $OUTDATE, ' (IO_OUT_ETC)'));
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
        SET LOTQTY = LOTQTY - _$OUTQTY_N,
            MTIME = CALLTIME(),
            MEMP = CALLEMP(),
            MPRG = CALLPRG()
      WHERE LOTKEY = _$LOTKEY
        AND ITEMID = $ITEMID
        AND WARECD = _$WARECD;

      -- 2026-12-10 재고가 실제로 줄었는지 확인 (0행이면 이력·ERP 만 남는 것 방지)
      IF ROW_COUNT() = 0 THEN
        CALL COMERR(CONCAT('재고를 차감하지 못했습니다. 로트=', _$LOTKEY, ' (IO_OUT_ETC)'));
        LEAVE PROC;
      END IF;

-- ----------------------------------------------------------------------------------------------------------------------------------------
  -- 1_5. ERP 인터페이스 (기타출고 : I, LOT 별 출고번호 OUTKEY)
      CALL IO_ERP_INTERFACE('ETC_OUT', _$OUTKEY, 'I');

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;

    END WHILE;

-- ****************************************************************************
END IF; END