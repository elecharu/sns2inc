CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MOVELOT_WARE_OUT_DEL_LOT(
-- *****************************************************************************
-- Comment: 사업장 간 이동(TML1020_R03, IO_MOVELOT_WARE_OUT) 삭제 - LOT 행 단위
--          출고창고 LOT 재고를 되돌리고 그 LOT 의 출고 이력(COMOUTLOT)을 삭제. 남은 LOT 이 없을 때만 출고 헤더(COMOUT) 삭제
--          입고 이력(COMIN·COMINLOT)과 입고창고 재고는 만들지 않았으므로 처리하지 않음
--          예전(2026-12-22 이전)에 입고 이력까지 만든 이동은 IO_MOVELOT_WARE_DEL_LOT 처럼 입고창고 재고·입고 이력도 같이 되돌림
--          ERP 로는 그 LOT 의 I 행만 D 로 다시 송신 (IO_ERP_INTERFACE WORK_DEL + @ERP_WORK_LOTKEY)
--          $GROUPKEY_LIST 와 $LOTKEY_LIST 는 같은 순서의 쌍 (COMSPLIT 구분자)
-- Create: 2026-12-22 김영철
-- *****************************************************************************
  IN $GROUPKEY_LIST   MEDIUMTEXT,     -- 삭제할 LOT 의 이동 GROUPKEY 목록
  IN $LOTKEY_LIST     MEDIUMTEXT      -- 삭제할 LOT 목록 (GROUPKEY 와 쌍)
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$GROUPKEY_LIST MEDIUMTEXT;
  DECLARE _$LOTKEY_LIST   MEDIUMTEXT;
  DECLARE _$GROUPKEY  VARCHAR(100);
  DECLARE _$LOTKEY    VARCHAR(100);
  DECLARE _$INKEY     VARCHAR(100);
  DECLARE _$OUTKEY    VARCHAR(100);
  DECLARE _$INWARE    VARCHAR(20);
  DECLARE _$OUTWARE   VARCHAR(20);
  DECLARE _$MOVEQTY   DECIMAL(20, 8);
  DECLARE _$LOTQTY    DECIMAL(20, 8);
  DECLARE _$MAGAMDT   VARCHAR(10);
  DECLARE _$CNT       INT DEFAULT 0;

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  IF IFNULL($GROUPKEY_LIST, '') = '' OR IFNULL($LOTKEY_LIST, '') = '' THEN
    CALL COMERR('삭제할 이동 이력이 없습니다.');
    LEAVE PROC;
  END IF;

  -- 1. 전부 확인한 뒤에 쓴다
  SET _$GROUPKEY_LIST = $GROUPKEY_LIST;
  SET _$LOTKEY_LIST = $LOTKEY_LIST;

  WHILE LENGTH(_$GROUPKEY_LIST) > 0 DO
    CALL COMSPLIT(_$GROUPKEY_LIST, _$GROUPKEY);
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);

    SET _$INKEY = NULL;
    SET _$OUTKEY = NULL;
    SET _$INWARE = NULL;
    SET _$MOVEQTY = NULL;

    -- 출고 이력 : 이동량은 출고 LOT 상세 기준
    SELECT COMOUT.OUTKEY, COMOUT.WARECD, COMOUT.OUTDATE, COMOUTLOT.OUTQTY
      INTO _$OUTKEY, _$OUTWARE, _$MAGAMDT, _$MOVEQTY
      FROM COMOUT
     INNER JOIN COMOUTLOT ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
     WHERE COMOUT.GROUPKEY = _$GROUPKEY
       AND COMOUTLOT.LOTKEY = _$LOTKEY
     LIMIT 1;

    IF _$OUTKEY IS NULL THEN
      CALL COMERR(CONCAT('이미 삭제되었거나 없는 이동 이력입니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 예전 이동(입고 이력이 있는 건) : 입고 이력과 입고창고
    SELECT COMIN.INKEY, COMIN.WARECD
      INTO _$INKEY, _$INWARE
      FROM COMIN
     INNER JOIN COMINLOT ON COMINLOT.INKEY = COMIN.INKEY
     WHERE COMIN.GROUPKEY = _$GROUPKEY
       AND COMINLOT.LOTKEY = _$LOTKEY
     LIMIT 1;

    IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = _$MAGAMDT) THEN
      CALL COMERR(CONCAT('ERP에서 마감된 일자 입니다. (', _$MAGAMDT, ')'));
      LEAVE PROC;
    END IF;

    IF _$INKEY IS NOT NULL THEN
      SET _$LOTQTY = IFNULL((SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = _$INWARE), 0);

      IF _$LOTQTY < _$MOVEQTY THEN
        CALL COMERR(CONCAT('입고창고 재고가 이동량보다 적어 삭제할 수 없습니다. (이미 사용된 재고)'
                          , '\n- 로트번호: ', _$LOTKEY
                          , '\n- 창고: ', IFNULL((SELECT MSTWARE.WARENM FROM MSTWARE WHERE MSTWARE.WARECD = _$INWARE), _$INWARE)
                          , '\n- 재고량: ', FORMAT(_$LOTQTY, 0)
                          , '\n- 이동량: ', FORMAT(_$MOVEQTY, 0)));
        LEAVE PROC;
      END IF;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = _$OUTWARE) THEN
      CALL COMERR(CONCAT('출고창고에 로트가 없어 되돌릴 수 없습니다.'
                        , '\n- 로트번호: ', _$LOTKEY
                        , '\n- 창고: ', IFNULL((SELECT MSTWARE.WARENM FROM MSTWARE WHERE MSTWARE.WARECD = _$OUTWARE), _$OUTWARE)));
      LEAVE PROC;
    END IF;
  END WHILE;

  -- 2. 삭제
  SET _$GROUPKEY_LIST = $GROUPKEY_LIST;
  SET _$LOTKEY_LIST = $LOTKEY_LIST;

  WHILE LENGTH(_$GROUPKEY_LIST) > 0 DO
    CALL COMSPLIT(_$GROUPKEY_LIST, _$GROUPKEY);
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);

    SET _$INKEY = NULL;
    SET _$INWARE = NULL;

    SELECT COMOUT.OUTKEY, COMOUT.WARECD, COMOUTLOT.OUTQTY
      INTO _$OUTKEY, _$OUTWARE, _$MOVEQTY
      FROM COMOUT
     INNER JOIN COMOUTLOT ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
     WHERE COMOUT.GROUPKEY = _$GROUPKEY
       AND COMOUTLOT.LOTKEY = _$LOTKEY
     LIMIT 1;

    SELECT COMIN.INKEY, COMIN.WARECD
      INTO _$INKEY, _$INWARE
      FROM COMIN
     INNER JOIN COMINLOT ON COMINLOT.INKEY = COMIN.INKEY
     WHERE COMIN.GROUPKEY = _$GROUPKEY
       AND COMINLOT.LOTKEY = _$LOTKEY
     LIMIT 1;

    -- 2-1. (예전 이동만) 입고창고 LOT 차감, 이 이동으로 생긴 LOT 행이면 삭제
    IF _$INKEY IS NOT NULL THEN
      UPDATE COMLOT
         SET COMLOT.LOTQTY = COMLOT.LOTQTY - _$MOVEQTY
           , COMLOT.CRTQTY = COMLOT.CRTQTY - _$MOVEQTY
           , COMLOT.MTIME  = CALLTIME()
           , COMLOT.MEMP   = CALLEMP()
           , COMLOT.MPRG   = CALLPRG()
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$INWARE;

      DELETE FROM COMLOT
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = _$INWARE
         AND COMLOT.LOTQTY <= 0
         AND COMLOT.CRTQTY <= 0;
    END IF;

    -- 2-2. 출고창고 LOT 원복
    UPDATE COMLOT
       SET COMLOT.LOTQTY = COMLOT.LOTQTY + _$MOVEQTY
         , COMLOT.MTIME  = CALLTIME()
         , COMLOT.MEMP   = CALLEMP()
         , COMLOT.MPRG   = CALLPRG()
     WHERE COMLOT.LOTKEY = _$LOTKEY
       AND COMLOT.WARECD = _$OUTWARE;

    -- 2-3. ERP : 그 LOT 의 I 행만 D 로 다시 송신 (이력을 지우기 전에)
    SET @ERP_WORK_LOTKEY = _$LOTKEY;
    CALL IO_ERP_INTERFACE('WORK_DEL', _$GROUPKEY, 'D');
    SET @ERP_WORK_LOTKEY = '';

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    -- 2-4. 이동 이력 : LOT 상세만 지우고 수량을 줄임, 남은 LOT 이 없을 때만 헤더 삭제
    IF _$INKEY IS NOT NULL THEN
      DELETE FROM COMINLOT WHERE COMINLOT.INKEY = _$INKEY AND COMINLOT.LOTKEY = _$LOTKEY;
      UPDATE COMIN SET COMIN.INQTY = COMIN.INQTY - _$MOVEQTY WHERE COMIN.INKEY = _$INKEY;
      DELETE FROM COMIN WHERE COMIN.INKEY = _$INKEY
         AND NOT EXISTS (SELECT 1 FROM COMINLOT WHERE COMINLOT.INKEY = _$INKEY);
    END IF;

    DELETE FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY AND COMOUTLOT.LOTKEY = _$LOTKEY;
    UPDATE COMOUT SET COMOUT.OUTQTY = COMOUT.OUTQTY - _$MOVEQTY WHERE COMOUT.OUTKEY = _$OUTKEY;
    DELETE FROM COMOUT WHERE COMOUT.OUTKEY = _$OUTKEY
       AND NOT EXISTS (SELECT 1 FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY);

    SET _$CNT = _$CNT + 1;
  END WHILE;

  SELECT _$CNT AS DELCNT;

-- ****************************************************************************
END IF; END
