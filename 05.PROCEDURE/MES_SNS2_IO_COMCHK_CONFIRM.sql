CREATE DEFINER=`root`@`%`
PROCEDURE `MES_SNS2`.`IO_COMCHK_CONFIRM`(
-- *****************************************************************************
-- Comment: 실사승인
-- Create: 	2024-10-31  	생성 			이대규
-- Modify: 	2026-11-11 					한성수	재고실사 승인 처리 마이그레이션 및 차이 로트 처리 최적화
-- Modify: 	2026-12-01 					김영철	실사 승인 시 ERP 인터페이스 송신 추가 (실사출고 → 기타출고 ETC_OUT, 실사입고 → 기타입고 ETC_IN)
-- Modify: 2026-12-10 신정수 승인자($EMPCD 추가)를 화면에서 고른 사원으로 저장 (비면 로그인 사원)
-- Modify: 2026-12-10 김영철 예외처리 보강 - 실사 행 잠금(FOR UPDATE, 동시 승인 시 재고 이중 가감·ERP 이중 송신 방지), 실사창고 확인, 실사창고에 재고 행이 없는 로트 차단,
--                       재고 행 잠금, 승인 후 재고가 음수가 되면 차단, 재고 가감 영향 행 수 확인
-- Modify: 2026-12-17 김영철 승인일자($CHKAPPDATE 추가) - 실사 입고·출고 일자(COMINLOT·COMOUTLOT·COMIN·COMOUT, ERP 송신 일자)를 화면에서 고른 날짜로 (비면 오늘)
-- *****************************************************************************
  IN $CHKKEY    VARCHAR(20),
  IN $EMPCD     VARCHAR(20),   -- 승인자 (비면 로그인 사원)
  IN $CHKAPPDATE VARCHAR(10)   -- 승인일자 (비면 오늘)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$CHKITEMID     VARCHAR(100);
  DECLARE _$CHKWARECD     VARCHAR(100);

  DECLARE _$CHKLOTLIST    MEDIUMTEXT;
  DECLARE _$DIFFQTYLIST   MEDIUMTEXT;

  DECLARE _$LOTKEY        VARCHAR(100);
  DECLARE _$OLDQTY        DECIMAL(20, 8);
  DECLARE _$DIFFQTY       DECIMAL(20, 8);

  DECLARE _$OUTKEY        VARCHAR(20);
  DECLARE _$OUTQTY        DECIMAL(20, 8);
  DECLARE _$INKEY         VARCHAR(20);
  DECLARE _$INQTY         DECIMAL(20, 8);

  DECLARE _$INTP          VARCHAR(10);
  DECLARE _$OUTTP         VARCHAR(10);

  DECLARE _$COUNT_IN      DECIMAL(20, 8);
  DECLARE _$COUNT_OUT     DECIMAL(20, 8);

  DECLARE _$CHKGROUPKEY   VARCHAR(20);
  DECLARE _$EMPCD         VARCHAR(100);
  DECLARE _$APPYN         VARCHAR(10);
  DECLARE _$APPDATE       VARCHAR(10);   -- 수불일자

  SET _$INTP  = '08'; -- 실사 (SNS2 INTP)
  SET _$OUTTP = '08'; -- 실사 (SNS2 OUTTP)

  SET _$COUNT_IN  = 0;
  SET _$COUNT_OUT = 0;

  SET _$OUTQTY = 0;
  SET _$INQTY  = 0;
-- *****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- *****************************************************************************
  SET _$CHKGROUPKEY = IFNULL((SELECT CHKGROUPKEY FROM COMCHK WHERE CHKKEY = $CHKKEY), '');

  IF _$CHKGROUPKEY = '' THEN
    CALL COMERR('실사키가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 실사 행을 잠그고(현재 읽기) 승인 여부 확인 (같은 실사를 동시에 승인하는 것 방지)
  SELECT IFNULL(CHKAPPYN, 'N') INTO _$APPYN FROM COMCHK WHERE CHKKEY = $CHKKEY FOR UPDATE;

  IF _$APPYN = 'Y' THEN
    CALL COMERR('이미 승인되었습니다.');
    LEAVE PROC;
  END IF;

  SET _$CHKITEMID = (SELECT CHKITEMCD FROM COMCHK WHERE CHKKEY = $CHKKEY);
  SET _$CHKWARECD = (SELECT CHKWARECD FROM COMCHK_GROUP WHERE CHKGROUPKEY = _$CHKGROUPKEY);

  IF IFNULL(_$CHKWARECD, '') = '' THEN
    CALL COMERR('실사 창고가 없습니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($EMPCD, '') <> '' THEN
    SET _$EMPCD = $EMPCD;   -- 화면에서 고른 승인자
  ELSE
    SET _$EMPCD = IFNULL((SELECT EMPCD FROM SYSUSER WHERE USERID = CALLEMP()), ''); -- 로그인 사원코드
  END IF;

  SET _$APPDATE = IFNULL(NULLIF($CHKAPPDATE, ''), GETDATE());

  SET _$OUTKEY = GETKEY('OUTKEY');
  SET _$INKEY  = GETKEY('INKEY');

  -- 1. 실사차이 로트리스트 생성 (차이 = 실사수량 - 전산수량, 실사로트는 실사키별 로트 1건이라 합산 없이 차이 있는 로트만)
  SELECT IFNULL(CONCAT(GROUP_CONCAT(CHKLOTKEY ORDER BY CHKLOTKEY SEPARATOR '»'), '»'), ''),
         IFNULL(CONCAT(GROUP_CONCAT(LOTCHKQTY - LOTOLDQTY ORDER BY CHKLOTKEY SEPARATOR '»'), '»'), '')
    INTO _$CHKLOTLIST, _$DIFFQTYLIST
  FROM COMCHKLOT
  WHERE CHKKEY = $CHKKEY
    AND LOTCHKQTY <> LOTOLDQTY;

  -- 2. COMLOT 업데이트 (차이가 0보다 작으면 실사출고, 크면 실사입고)
  WHILE LENGTH(_$CHKLOTLIST) > 0 DO
    CALL COMSPLIT(_$CHKLOTLIST, _$LOTKEY);
    CALL COMSPLIT(_$DIFFQTYLIST, _$DIFFQTY);

    -- 2026-12-10 실사 창고에 재고 행이 없으면 차단 (이력·ERP 만 생기고 재고는 안 바뀌던 문제), 있으면 잠금
    IF NOT EXISTS (SELECT 1 FROM COMLOT WHERE WARECD = _$CHKWARECD AND LOTKEY = _$LOTKEY) THEN
      CALL COMERR(CONCAT('실사 창고에 재고가 없는 로트입니다. [', _$LOTKEY, ']'));
      LEAVE PROC;
    END IF;

    SELECT LOTQTY INTO _$OLDQTY FROM COMLOT WHERE WARECD = _$CHKWARECD AND LOTKEY = _$LOTKEY FOR UPDATE;

    -- 2026-12-10 실사 후 재고가 바뀌어 승인하면 음수가 되는 경우 차단
    IF _$OLDQTY + _$DIFFQTY < 0 THEN
      CALL COMERR(CONCAT('승인하면 재고가 음수가 됩니다. 실사 후 재고가 변동되었는지 확인하세요. [', _$LOTKEY, '] 현재고=', _$OLDQTY, ', 차이=', _$DIFFQTY));
      LEAVE PROC;
    END IF;

    IF _$DIFFQTY < 0 THEN
      INSERT INTO COMOUTLOT (OUTKEY, LOTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, ITEMID, OLDQTY, RTIME, REMP, RPRG)
      VALUES (_$OUTKEY, _$LOTKEY, _$CHKWARECD, _$OUTTP, _$APPDATE, -(_$DIFFQTY), _$CHKITEMID, _$OLDQTY, CALLTIME(), CALLEMP(), CALLPRG());

      SET _$OUTQTY    = _$OUTQTY + _$DIFFQTY;
      SET _$COUNT_OUT = _$COUNT_OUT + 1;
    ELSE
      INSERT INTO COMINLOT (INKEY, LOTKEY, WARECD, INTP, INDATE, INQTY, ITEMID, OLDQTY, RTIME, REMP, RPRG)
      VALUES (_$INKEY, _$LOTKEY, _$CHKWARECD, _$INTP, _$APPDATE, _$DIFFQTY, _$CHKITEMID, _$OLDQTY, CALLTIME(), CALLEMP(), CALLPRG());

      SET _$INQTY    = _$INQTY + _$DIFFQTY;
      SET _$COUNT_IN = _$COUNT_IN + 1;
    END IF;

    UPDATE COMLOT
       SET LOTQTY = LOTQTY + _$DIFFQTY,
           MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG()
     WHERE WARECD = _$CHKWARECD
       AND LOTKEY = _$LOTKEY;

    IF ROW_COUNT() <> 1 THEN
      CALL COMERR(CONCAT('재고 가감에 실패했습니다. [', _$LOTKEY, ']'));
      LEAVE PROC;
    END IF;
  END WHILE;

  -- 3. COMIN, COMOUT 생성
  IF _$COUNT_OUT > 0 THEN
    INSERT INTO COMOUT (OUTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, ITEMID, EMPCD, CHKKEY, RTIME, REMP, RPRG)
    VALUES (_$OUTKEY, _$CHKWARECD, _$OUTTP, _$APPDATE, -(_$OUTQTY), _$CHKITEMID, _$EMPCD, $CHKKEY, CALLTIME(), CALLEMP(), CALLPRG());
  END IF;

  IF _$COUNT_IN > 0 THEN
    INSERT INTO COMIN (INKEY, WARECD, INTP, INDATE, INQTY, ITEMID, EMPCD, CHKKEY, RTIME, REMP, RPRG)
    VALUES (_$INKEY, _$CHKWARECD, _$INTP, _$APPDATE, _$INQTY, _$CHKITEMID, _$EMPCD, $CHKKEY, CALLTIME(), CALLEMP(), CALLPRG());
  END IF;

  -- 3_5. ERP 인터페이스 (실사출고 = 기타출고 ETC_OUT : 출고번호 OUTKEY, 실사입고 = 기타입고 ETC_IN : 입고번호 INKEY)
  IF _$COUNT_OUT > 0 THEN
    CALL IO_ERP_INTERFACE('ETC_OUT', _$OUTKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;
  END IF;

  IF _$COUNT_IN > 0 THEN
    CALL IO_ERP_INTERFACE('ETC_IN', _$INKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;
  END IF;

  -- 4. COMCHK 승인 처리
  UPDATE COMCHK
     SET CHKAPPYN = 'Y', CHKAPPEMP = _$EMPCD, CHKAPPTIME = CALLTIME(),
         MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG()
   WHERE CHKKEY = $CHKKEY;

  -- 5. 실사품목이 모두 승인되면 COMCHK_GROUP 승인
  IF NOT EXISTS (SELECT CHKKEY FROM COMCHK WHERE CHKGROUPKEY = _$CHKGROUPKEY AND CHKAPPYN <> 'Y') THEN
    UPDATE COMCHK_GROUP
       SET CHKAPPYN = 'Y', CHKAPPEMP = _$EMPCD, CHKAPPTIME = CALLTIME(),
           MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG()
     WHERE CHKGROUPKEY = _$CHKGROUPKEY;
  END IF;
-- *****************************************************************************
END IF;
END
