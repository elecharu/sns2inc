CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MOVELOT_ITEM(
-- *****************************************************************************
-- Comment: 웹 품목이동(LOT3001_R01) LOT 창고이동 - 출고·입고구분 027 창고이동(Web품목이동화면) 고정
--          출고창고 LOT 에서 이동량만큼 빼고, 입고창고에 같은 LOT 번호로 더함 (없으면 새로 만듦)
--          같은 품목은 COMOUT·COMIN 1건으로 묶고 LOT 상세(COMOUTLOT·COMINLOT)는 LOT 마다, 한 번 이동은 같은 GROUPKEY
--          취소는 IO_MOVELOT_ITEM_DEL (LOT 개별)
-- Create: 2026-12-14 11:55: 신정수
-- *****************************************************************************
  IN $MOVEDATE      VARCHAR(10),    -- 이동일자 (수불일자)
  IN $OUTWARE       VARCHAR(20),    -- 출고창고
  IN $INWARE        VARCHAR(20),    -- 입고창고
  IN $LOTKEY_LIST   MEDIUMTEXT,     -- 이동 LOT
  IN $MOVEQTY_LIST  MEDIUMTEXT      -- LOT 별 이동량
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$MOVETP    VARCHAR(10) DEFAULT '027';   -- 출고구분(OUTTP)·입고구분(INTP) : 창고이동(Web품목이동화면)
  DECLARE _$GROUPKEY  VARCHAR(100);
  DECLARE _$OUTKEY    VARCHAR(100);
  DECLARE _$INKEY     VARCHAR(100);
  DECLARE _$LOTKEY    VARCHAR(100);
  DECLARE _$MOVEQTY   DECIMAL(20, 8);
  DECLARE _$LOTQTY    DECIMAL(20, 8);
  DECLARE _$INQTY     DECIMAL(20, 8);
  DECLARE _$ITEMID    VARCHAR(100);
  DECLARE _$PRCCD     VARCHAR(100);
  DECLARE _$CNT       INT DEFAULT 0;

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  IF IFNULL($MOVEDATE, '') = '' THEN
    CALL COMERR('이동일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 이동일자는 YYYY-MM-DD 형식의 실제 날짜여야 하고, 오늘보다 미래일 수 없다
  IF IFNULL(DATE_FORMAT(STR_TO_DATE($MOVEDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $MOVEDATE THEN
    CALL COMERR(CONCAT('이동일자 형식이 올바르지 않습니다. [', $MOVEDATE, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  IF $MOVEDATE > GETDATE() THEN
    CALL COMERR(CONCAT('이동일자는 오늘보다 미래일 수 없습니다. [', $MOVEDATE, ']'));
    LEAVE PROC;
  END IF;

  IF IFNULL($OUTWARE, '') = '' OR IFNULL($INWARE, '') = '' THEN
    CALL COMERR('출고창고와 입고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $OUTWARE = $INWARE THEN
    CALL COMERR('출고창고와 입고창고가 같습니다.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE MSTWARE.WARECD = $OUTWARE AND MSTWARE.USEYN = 'Y') THEN
    CALL COMERR(CONCAT('존재하지 않거나 사용하지 않는 출고창고입니다. [', $OUTWARE, ']'));
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE MSTWARE.WARECD = $INWARE AND MSTWARE.USEYN = 'Y') THEN
    CALL COMERR(CONCAT('존재하지 않거나 사용하지 않는 입고창고입니다. [', $INWARE, ']'));
    LEAVE PROC;
  END IF;

  IF IFNULL($LOTKEY_LIST, '') = '' THEN
    CALL COMERR('이동할 LOT 를 선택하세요.');
    LEAVE PROC;
  END IF;

  SET _$GROUPKEY = GETKEY('GETGROUPKEY');

  -- 같은 품목은 COMOUT·COMIN 1건으로 묶기 위한 품목별 키 (이 호출 안에서만)
  DROP TEMPORARY TABLE IF EXISTS TEMP_MOVE_ITEMKEY;
  CREATE TEMPORARY TABLE TEMP_MOVE_ITEMKEY (
    ITEMID  VARCHAR(100) NOT NULL,
    OUTKEY  VARCHAR(100) NOT NULL,
    INKEY   VARCHAR(100) NOT NULL,
    PRIMARY KEY (ITEMID)
  );

  -- 같은 LOT 가 두 번 들어오면 LOT 상세가 두 줄 생겨 LOT 개별 취소가 꼬이므로 막는다
  DROP TEMPORARY TABLE IF EXISTS TEMP_MOVE_LOTKEY;
  CREATE TEMPORARY TABLE TEMP_MOVE_LOTKEY (
    LOTKEY  VARCHAR(100) NOT NULL,
    PRIMARY KEY (LOTKEY)
  );

  WHILE LENGTH($LOTKEY_LIST) > 0 DO
    CALL COMSPLIT($LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT($MOVEQTY_LIST, _$MOVEQTY);

    IF IFNULL(_$LOTKEY, '') <> '' THEN

      IF EXISTS (SELECT 1 FROM TEMP_MOVE_LOTKEY WHERE TEMP_MOVE_LOTKEY.LOTKEY = _$LOTKEY) THEN
        CALL COMERR(CONCAT('같은 LOT 가 두 번 선택되었습니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      INSERT INTO TEMP_MOVE_LOTKEY (LOTKEY) VALUES (_$LOTKEY);

      SET _$LOTQTY = NULL;

      IF NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = $OUTWARE) THEN
        CALL COMERR(CONCAT('출고창고에 없는 LOT 입니다.'
                          , '\n- 창고: ', IFNULL((SELECT MSTWARE.WARENM FROM MSTWARE WHERE MSTWARE.WARECD = $OUTWARE), $OUTWARE)
                          , '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      -- FOR UPDATE: 같은 LOT 를 동시에 이동해 재고가 음수가 되는 것을 막는다 (재고 확인~차감 사이 행 잠금)
      SELECT COMLOT.LOTQTY, COMLOT.ITEMID, COMLOT.PRCCD
        INTO _$LOTQTY, _$ITEMID, _$PRCCD
        FROM COMLOT
        WHERE COMLOT.LOTKEY = _$LOTKEY
          AND COMLOT.WARECD = $OUTWARE
          FOR UPDATE;

      -- LOT 제조일자보다 앞선 일자로는 이동할 수 없다
      IF EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = $OUTWARE AND COMLOT.PRDDATE <> '' AND COMLOT.PRDDATE > $MOVEDATE) THEN
        CALL COMERR(CONCAT('LOT 의 제조일자보다 앞선 일자로 이동할 수 없습니다.'
                          , '\n- 로트번호: ', _$LOTKEY
                          , '\n- 이동일자: ', $MOVEDATE));
        LEAVE PROC;
      END IF;

      IF IFNULL(_$MOVEQTY, 0) <= 0 THEN
        CALL COMERR(CONCAT('이동량을 입력하세요.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      IF _$MOVEQTY > _$LOTQTY THEN
        CALL COMERR(CONCAT('이동량이 재고량보다 많습니다.'
                          , '\n- 로트번호: ', _$LOTKEY
                          , '\n- 재고량: ', FORMAT(_$LOTQTY, 0)
                          , '\n- 이동량: ', FORMAT(_$MOVEQTY, 0)));
        LEAVE PROC;
      END IF;

      -- 품목별 출고(COMOUT)·입고(COMIN) 1건 : 이 품목의 첫 LOT 이면 새로 만들고, 같은 품목의 다음 LOT 은 수량만 더함
      SET _$OUTKEY = NULL;
      SET _$INKEY  = NULL;
      SELECT TEMP_MOVE_ITEMKEY.OUTKEY, TEMP_MOVE_ITEMKEY.INKEY
        INTO _$OUTKEY, _$INKEY
        FROM TEMP_MOVE_ITEMKEY
        WHERE TEMP_MOVE_ITEMKEY.ITEMID = _$ITEMID;

      IF _$OUTKEY IS NULL THEN
        SET _$OUTKEY = GETKEY('OUTKEY');
        SET _$INKEY  = GETKEY('INKEY');

        INSERT INTO TEMP_MOVE_ITEMKEY (ITEMID, OUTKEY, INKEY) VALUES (_$ITEMID, _$OUTKEY, _$INKEY);

        INSERT INTO COMOUT (OUTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, ITEMID, PRCCD, EMPCD, GROUPKEY, RTIME, REMP, RPRG)
        VALUES (_$OUTKEY, $OUTWARE, _$MOVETP, LEFT($MOVEDATE, 10), _$MOVEQTY, _$ITEMID, _$PRCCD, CALLEMP(), _$GROUPKEY, CALLTIME(), CALLEMP(), CALLPRG());

        INSERT INTO COMIN (INKEY, WARECD, INTP, INDATE, INQTY, ITEMID, PRCCD, EMPCD, GROUPKEY, RTIME, REMP, RPRG)
        VALUES (_$INKEY, $INWARE, _$MOVETP, LEFT($MOVEDATE, 10), _$MOVEQTY, _$ITEMID, _$PRCCD, CALLEMP(), _$GROUPKEY, CALLTIME(), CALLEMP(), CALLPRG());
      ELSE
        UPDATE COMOUT
           SET COMOUT.OUTQTY = COMOUT.OUTQTY + _$MOVEQTY
         WHERE COMOUT.OUTKEY = _$OUTKEY;

        UPDATE COMIN
           SET COMIN.INQTY = COMIN.INQTY + _$MOVEQTY
         WHERE COMIN.INKEY = _$INKEY;
      END IF;

      -- 1. 출고 : 출고창고 LOT 차감
      INSERT INTO COMOUTLOT (OUTKEY, LOTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, PRCCD, ITEMID, OLDQTY, RTIME, REMP, RPRG)
      VALUES (_$OUTKEY, _$LOTKEY, $OUTWARE, _$MOVETP, LEFT($MOVEDATE, 10), _$MOVEQTY, _$PRCCD, _$ITEMID, _$LOTQTY, CALLTIME(), CALLEMP(), CALLPRG());

      UPDATE COMLOT
         SET COMLOT.LOTQTY = COMLOT.LOTQTY - _$MOVEQTY
           , COMLOT.MTIME  = CALLTIME()
           , COMLOT.MEMP   = CALLEMP()
           , COMLOT.MPRG   = CALLPRG()
       WHERE COMLOT.LOTKEY = _$LOTKEY
         AND COMLOT.WARECD = $OUTWARE;

      IF ROW_COUNT() = 0 THEN
        CALL COMERR(CONCAT('출고창고 재고를 차감하지 못했습니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      -- 2. 입고 : 입고창고에 같은 LOT 번호로 더함 (없으면 출고 LOT 정보를 복사해 새로 만듦)
      SET _$INQTY = IFNULL((SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = $INWARE), 0);

      INSERT INTO COMINLOT (INKEY, LOTKEY, WARECD, INTP, INDATE, INQTY, PRCCD, ITEMID, OLDQTY, RTIME, REMP, RPRG)
      VALUES (_$INKEY, _$LOTKEY, $INWARE, _$MOVETP, LEFT($MOVEDATE, 10), _$MOVEQTY, _$PRCCD, _$ITEMID, _$INQTY, CALLTIME(), CALLEMP(), CALLPRG());

      IF EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = $INWARE) THEN
        UPDATE COMLOT
           SET COMLOT.LOTQTY = COMLOT.LOTQTY + _$MOVEQTY
             , COMLOT.CRTQTY = COMLOT.CRTQTY + _$MOVEQTY   -- 이 창고로 들어온 양 (LOTQTY <> CRTQTY 를 '사용됨' 으로 보는 곳이 있어 같이 늘림)
             , COMLOT.MTIME  = CALLTIME()
             , COMLOT.MEMP   = CALLEMP()
             , COMLOT.MPRG   = CALLPRG()
         WHERE COMLOT.LOTKEY = _$LOTKEY
           AND COMLOT.WARECD = $INWARE;
      ELSE
        -- 실적·입고 키(MTRINKEY·PRDRSTKEY·OSCRSTKEY·SALOUTKEY)는 원래 LOT 에만 두고 복사하지 않음 (실적·입고 취소 판단이 꼬이지 않게)
        INSERT INTO COMLOT (
            LOTKEY, WARECD, LABELCD, LOTQTY, HEATNO, ITEMID, PRCCD, CRTTIME, CRTQTY, PRDDATE, CUSTCD, CUSTLOTKEY, LOTTP, GROUPKEY
          , LABELKEY
          , RTIME, REMP, RPRG)
        SELECT
            COMLOT.LOTKEY, $INWARE, COMLOT.LABELCD, _$MOVEQTY, COMLOT.HEATNO, COMLOT.ITEMID, COMLOT.PRCCD, CALLTIME(), _$MOVEQTY
          , COMLOT.PRDDATE, COMLOT.CUSTCD, COMLOT.CUSTLOTKEY, COMLOT.LOTTP, _$GROUPKEY
          , COMLOT.LABELKEY
          , CALLTIME(), CALLEMP(), CALLPRG()
          FROM COMLOT
          WHERE COMLOT.LOTKEY = _$LOTKEY
            AND COMLOT.WARECD = $OUTWARE;
      END IF;

      SET _$CNT = _$CNT + 1;
    END IF;
  END WHILE;

  DROP TEMPORARY TABLE IF EXISTS TEMP_MOVE_ITEMKEY;
  DROP TEMPORARY TABLE IF EXISTS TEMP_MOVE_LOTKEY;

  IF _$CNT = 0 THEN
    CALL COMERR('이동할 LOT 가 없습니다.');
    LEAVE PROC;
  END IF;

  SET @MOVEGROUPKEY = _$GROUPKEY;  -- ERP 송신을 붙일 때 쓸 이동 GROUPKEY

  SELECT _$GROUPKEY AS GROUPKEY, _$CNT AS LOTCNT;

-- ****************************************************************************
END IF; END
