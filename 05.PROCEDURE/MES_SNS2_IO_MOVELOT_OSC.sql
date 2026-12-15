CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MOVELOT_OSC(
-- *****************************************************************************
-- Comment: 외주간 재고 이동
-- Create: 2026-10-08 : 김영철
-- Modify: 2026-11-12: 시편수량($TESTQTY_LIST) 추가 - 이동량에 포함, 이동 창고에 들어온 뒤 시편창고로 이동 (IO_MOVELOT_TEST)
-- Modify: 2026-11-12: 거래명세서 상세 수량을 LOT 재고가 아닌 이동량으로 (부분 이동 지원)
-- Modify: 2026-11-11: ERP 인터페이스(WORK_30, 창고이동 FLAG 30 외주간이동) 송신 추가
-- Modify: 2026-12-03: 신정수 이동 창고 재고(COMLOT) 생성시간 CRTTIME = 등록 시각(CALLTIME), 제조일자 PRDDATE = 원래 LOT 값 복사. 파라미터 변경 없음
-- Modify: 2026-12-10 김영철 예외처리 보강 - 이동일자 형식·미래일자·LOT 제조일자 이전 차단, 출고창고(거래처 창고)·이동창고 존재 및 사용중 확인, 출고창고가 서로 다른 LOT 혼합 차단,
--                           출고창고에 없는 LOT·이동량 0 이하·숫자 아님·같은 LOT 중복 차단, 출고 LOT 행 잠금(FOR UPDATE), 이동창고에 같은 LOT 가 이미 있으면 가산(전에는 PK 중복 오류),
--                           수량 변수 DECIMAL(20,8), 입고일자를 이동일자로 통일(전에는 오늘), 이동창고 LOT 에 LABELCD·HEATNO·PRCCD·CUSTLOTKEY·LABELKEY 복사. 파라미터 변경 없음
-- Modify: 2026-12-15 김영철 세션변수 @MTRIN_LOTLIST 초기화 (남은 값이 시편수량 이동에 영향 주지 않게)
-- Modify: 2026-12-15 김영철 외주간 이동일자가 그 LOT 가 보내는 외주처에 들어온 일자보다 앞서면 차단
-- *****************************************************************************
  IN $CUSTCD            VARCHAR(100),
  IN $MOVEDATE          VARCHAR(100),
  IN $MOVECUSTCD        VARCHAR(100),

  IN $WARECD_LIST       MEDIUMTEXT,
  IN $LOTKEY_LIST       MEDIUMTEXT,
  IN $LOTQTY_LIST       MEDIUMTEXT,
  IN $TESTQTY_LIST      MEDIUMTEXT

-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$LOTKEY       VARCHAR(100);
  DECLARE _$WARECD       VARCHAR(100);
  DECLARE _$MOVEWARECD   VARCHAR(100);
  DECLARE _$INVOICETP    VARCHAR(100);
  DECLARE _$OUTKEY       VARCHAR(100);
  DECLARE _$OUTTP        VARCHAR(100);
  DECLARE _$INKEY        VARCHAR(100);
  DECLARE _$INTP         VARCHAR(100);
  DECLARE _$INVOICEKEY   VARCHAR(100);
  DECLARE _$GROUPKEY     VARCHAR(100);
  DECLARE _$ITEMID       VARCHAR(100);

  DECLARE _$LOTQTY       DECIMAL(20, 8);
  DECLARE _$TESTQTY      DECIMAL(20, 8);
  DECLARE _$STOCKQTY     DECIMAL(20, 8);
  DECLARE _$LOTQTY_S     VARCHAR(100);
  DECLARE _$TESTQTY_S    VARCHAR(100);
  DECLARE _$MOVEDATE     VARCHAR(10);
  DECLARE _$FIRSTWARECD  VARCHAR(100);
  DECLARE _$SEENLOT      MEDIUMTEXT;

  DECLARE _$ITEMID_LIST  MEDIUMTEXT;

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  IF IFNULL($CUSTCD, '') = '' THEN
    CALL COMERR('거래처 정보가 없습니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($LOTKEY_LIST, '') = '' THEN
    CALL COMERR('납품할 로트가 없습니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($MOVECUSTCD, '') = '' THEN
    CALL COMERR('이동 거래처 정보가 없습니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($CUSTCD, '') = IFNULL($MOVECUSTCD, '') THEN
    CALL COMERR('같은 거래처로는 이동이 불가능 합니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 이동일자 : YYYY-MM-DD 형식의 실제 날짜, 오늘보다 미래 불가
  SET _$MOVEDATE = LEFT(IFNULL($MOVEDATE, ''), 10);

  IF IFNULL(DATE_FORMAT(STR_TO_DATE(_$MOVEDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> _$MOVEDATE THEN
    CALL COMERR(CONCAT('이동일자 형식이 올바르지 않습니다. [', _$MOVEDATE, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  IF _$MOVEDATE > GETDATE() THEN
    CALL COMERR(CONCAT('이동일자는 오늘보다 미래일 수 없습니다. [', _$MOVEDATE, ']'));
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE CUSTCD = $MOVECUSTCD AND FACTORYCD = '07' AND USEYN = 'Y') THEN
    CALL COMERR('이동 창고 정보가 없습니다.');
    LEAVE PROC;
  END IF;

  SELECT WARECD
    INTO _$MOVEWARECD
    FROM MSTWARE 
    WHERE CUSTCD = $MOVECUSTCD
      AND FACTORYCD = '07'
      AND USEYN = 'Y';

  IF IFNULL(_$MOVEWARECD, '') = '' THEN
    CALL COMERR('이동 창고 정보가 없습니다.');
    LEAVE PROC;
  END IF;

  -- INVOICETP -> 04 : 외주간 이동  	
  -- OUTTP -> 83 : 무상사급 외주간 창고이동
  -- INTP -> 83 : 무상사급 외주간 창고이동
  SET _$INVOICETP = '04';
  SET _$OUTTP = '83';
  SET _$INTP = '83';

  -- 거래명세서 헤더
  SET _$INVOICEKEY = GETKEY('INVOICEKEY');

  INSERT INTO MTRCUST_INVOICE_HEADER (
      INVOICEKEY, INVOICETP, INVOICEDATE, CUSTCD_GIVER, CUSTCD_RECIEVER,
      EMPCD, RTIME, REMP, RPRG
  )
  VALUES (
      _$INVOICEKEY, _$INVOICETP, _$MOVEDATE, $CUSTCD, $MOVECUSTCD,
      CALLEMP(), CALLTIME(), CALLEMP(), CALLPRG()
  );

  -- 품목 + 구분별 처리
  WHILE LENGTH(IFNULL($LOTKEY_LIST, '')) > 0 DO
    CALL COMSPLIT($WARECD_LIST, _$WARECD);
    CALL COMSPLIT($LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT($LOTQTY_LIST, _$LOTQTY_S);
    CALL COMSPLIT($TESTQTY_LIST, _$TESTQTY_S);

    -- 2026-12-10 로트·창고·수량 확인
    IF IFNULL(_$LOTKEY, '') = '' THEN
      CALL COMERR('로트번호가 없습니다.');
      LEAVE PROC;
    END IF;

    IF LOCATE(CONCAT('»', _$LOTKEY, '»'), IFNULL(_$SEENLOT, '»')) > 0 THEN
      CALL COMERR(CONCAT('같은 LOT 가 두 번 들어 있습니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    SET _$SEENLOT = CONCAT(IFNULL(_$SEENLOT, '»'), _$LOTKEY, '»');

    IF IFNULL(_$WARECD, '') = '' THEN
      CALL COMERR(CONCAT('출고창고가 없습니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 출고창고는 한 번에 한 창고 (출고이력이 창고 1개 기준으로 만들어짐)
    IF _$FIRSTWARECD IS NULL THEN
      SET _$FIRSTWARECD = _$WARECD;
    ELSEIF _$FIRSTWARECD <> _$WARECD THEN
      CALL COMERR('출고창고가 서로 다른 LOT 는 한 번에 이동할 수 없습니다.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE WARECD = _$WARECD AND CUSTCD = $CUSTCD AND USEYN = 'Y') THEN
      CALL COMERR(CONCAT('이동 거래처의 창고가 아니거나 사용하지 않는 창고입니다.', '\n- 창고: ', _$WARECD));
      LEAVE PROC;
    END IF;

    IF _$WARECD = _$MOVEWARECD THEN
      CALL COMERR('출고창고와 이동창고가 같습니다.');
      LEAVE PROC;
    END IF;

    SET _$LOTQTY_S = TRIM(IFNULL(_$LOTQTY_S, ''));
    SET _$TESTQTY_S = IFNULL(NULLIF(TRIM(IFNULL(_$TESTQTY_S, '')), ''), '0');

    IF _$LOTQTY_S NOT REGEXP '^[0-9]+(\\.[0-9]+)?$' OR _$TESTQTY_S NOT REGEXP '^[0-9]+(\\.[0-9]+)?$' THEN
      CALL COMERR(CONCAT('이동량·시편수량은 숫자로 입력하세요.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    SET _$LOTQTY = CAST(_$LOTQTY_S AS DECIMAL(20, 8));
    SET _$TESTQTY = CAST(_$TESTQTY_S AS DECIMAL(20, 8));

    IF _$LOTQTY <= 0 THEN
      CALL COMERR(CONCAT('이동량은 0보다 커야 합니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF _$TESTQTY < 0 OR _$TESTQTY > _$LOTQTY THEN
      CALL COMERR(CONCAT('시편수량은 0 이상, 이동량 이하로 입력하세요.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM COMLOT WHERE LOTKEY = _$LOTKEY AND WARECD = _$WARECD) THEN
      CALL COMERR(CONCAT('출고창고에 없는 LOT 입니다.', '\n- 창고: ', _$WARECD, '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 출고 LOT 행 잠금 후 재고 확인 (동시 이동 방지)
    SELECT LOTQTY INTO _$STOCKQTY FROM COMLOT WHERE LOTKEY = _$LOTKEY AND WARECD = _$WARECD FOR UPDATE;

    IF _$STOCKQTY < _$LOTQTY THEN
      CALL COMERR(CONCAT('재고 수량이 이동 수량 보다 작으면 이동이 불가능 합니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT 1 FROM COMLOT WHERE LOTKEY = _$LOTKEY AND WARECD = _$WARECD AND PRDDATE <> '' AND PRDDATE > _$MOVEDATE) THEN
      CALL COMERR(CONCAT('LOT 의 제조일자보다 앞선 일자로 이동할 수 없습니다.', '\n- 로트번호: ', _$LOTKEY, '\n- 이동일자: ', _$MOVEDATE));
      LEAVE PROC;
    END IF;

    -- 2026-12-15 그 LOT 가 보내는 외주처에 들어온 일자보다 앞선 일자로는 이동할 수 없다
    IF EXISTS (SELECT 1
                 FROM COMIN
                INNER JOIN COMINLOT ON COMINLOT.INKEY = COMIN.INKEY
                WHERE COMINLOT.LOTKEY = _$LOTKEY
                  AND COMIN.WARECD = _$WARECD
                  AND COMIN.INDATE > _$MOVEDATE) THEN
      CALL COMERR(CONCAT('LOT 가 외주처에 입고된 일자보다 앞선 일자로 이동할 수 없습니다.', '\n- 로트번호: ', _$LOTKEY, '\n- 이동일자: ', _$MOVEDATE));
      LEAVE PROC;
    END IF;

    -- 거래명세서 상세
    INSERT INTO MTRCUST_INVOICE_DETAIL (
      INVOICEKEY, LOTKEY, LOTQTY, ITEMID, LOTTP, WARECD, TESTQTY, RTIME, REMP, RPRG)
      SELECT 
      _$INVOICEKEY, _$LOTKEY, _$LOTQTY, ITEMID, LOTTP, _$WARECD, _$TESTQTY, CALLTIME(), CALLEMP(), CALLPRG()
      FROM COMLOT
      WHERE LOTKEY = _$LOTKEY
        AND WARECD = _$WARECD;

    -- 출고 재고 수량 차감
    UPDATE COMLOT 
      SET LOTQTY = LOTQTY - _$LOTQTY,
          MTIME = CALLTIME(),
          MEMP = CALLEMP(),
          MPRG = CALLPRG()
      WHERE LOTKEY = _$LOTKEY
        AND WARECD = _$WARECD;

    IF ROW_COUNT() = 0 THEN
      CALL COMERR(CONCAT('출고 재고 차감에 실패했습니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 입고 재고 생성 (이동창고에 같은 LOT 가 이미 있으면 가산)
    -- 2026-12-03 생성시간 = 등록 시각, 제조일자 = 원래 LOT 의 제조일자
    IF EXISTS (SELECT 1 FROM COMLOT WHERE LOTKEY = _$LOTKEY AND WARECD = _$MOVEWARECD) THEN
      UPDATE COMLOT
         SET LOTQTY = LOTQTY + _$LOTQTY,
             CRTQTY = CRTQTY + _$LOTQTY,
             MTIME = CALLTIME(),
             MEMP = CALLEMP(),
             MPRG = CALLPRG()
       WHERE LOTKEY = _$LOTKEY
         AND WARECD = _$MOVEWARECD;
    ELSE
      INSERT INTO COMLOT(
        LOTKEY, WARECD, LOTQTY,
        ITEMID, CRTTIME, CRTQTY, CUSTCD,
        LOTTP, PRDDATE,
        LABELCD, HEATNO, PRCCD, CUSTLOTKEY, LABELKEY,
        RTIME, REMP, RPRG)
        SELECT
          LOTKEY, _$MOVEWARECD, _$LOTQTY,
          ITEMID, CALLTIME(), _$LOTQTY, $CUSTCD,
          LOTTP, PRDDATE,
          LABELCD, HEATNO, PRCCD, CUSTLOTKEY, LABELKEY,
          CALLTIME(), CALLEMP(), CALLPRG()
          FROM COMLOT
          WHERE LOTKEY = _$LOTKEY
            AND WARECD = _$WARECD;
    END IF;

  END WHILE;

  SET _$ITEMID_LIST = IFNULL((SELECT GROUP_CONCAT(DISTINCT ITEMID ORDER BY ITEMID ASC SEPARATOR '»')
                                FROM MTRCUST_INVOICE_DETAIL
                                WHERE INVOICEKEY = _$INVOICEKEY), ''); 

  IF IFNULL(_$ITEMID_LIST, '') = '' THEN
    CALL COMERR('입고할 품목이 없습니다.');
    LEAVE PROC;
  END IF;

  WHILE LENGTH(IFNULL(_$ITEMID_LIST, '')) > 0 DO
    CALL COMSPLIT(_$ITEMID_LIST, _$ITEMID);

    IF IFNULL(_$ITEMID, '') = '' THEN
      CALL COMERR('품목 또는 구분 정보가 없습니다.');
      LEAVE PROC;
    END IF;

    SET _$OUTKEY = GETKEY('OUTKEY');
    SET _$INKEY = GETKEY('INKEY');
    SET _$GROUPKEY = GETGROUPKEY();

    INSERT INTO COMOUT(
      OUTKEY, WARECD, OUTTP, OUTDATE, 
      OUTQTY, ITEMID, EMPCD, GROUPKEY, INVOICEKEY,  
      RTIME, REMP, RPRG)
      SELECT 
        _$OUTKEY, B.WARECD, _$OUTTP, _$MOVEDATE,
        SUM(A.LOTQTY), A.ITEMID, CALLEMP(), _$GROUPKEY, A.INVOICEKEY, 
        CALLTIME(), CALLEMP(), CALLPRG()
        FROM MTRCUST_INVOICE_DETAIL AS A 
        INNER JOIN COMLOT AS B ON A.LOTKEY = B.LOTKEY
       WHERE A.INVOICEKEY = _$INVOICEKEY
         AND A.ITEMID = _$ITEMID
         AND B.WARECD = _$WARECD
      GROUP BY A.ITEMID;

    INSERT INTO COMOUTLOT(
      OUTKEY, LOTKEY, WARECD, OUTTP, 
      OUTDATE, OUTQTY, ITEMID, OLDQTY,  
      RTIME, REMP, RPRG)
      SELECT 
        _$OUTKEY, A.LOTKEY, B.WARECD, _$OUTTP,
        _$MOVEDATE, A.LOTQTY, A.ITEMID, B.LOTQTY + A.LOTQTY,
        CALLTIME(), CALLEMP(), CALLPRG()
        FROM MTRCUST_INVOICE_DETAIL AS A 
        INNER JOIN COMLOT AS B ON A.LOTKEY = B.LOTKEY
       WHERE A.INVOICEKEY = _$INVOICEKEY
         AND A.ITEMID = _$ITEMID
         AND B.WARECD = _$WARECD;

    -- 재고이력
    INSERT INTO COMIN (
      INKEY, ITEMID, WARECD, INTP, 
      INDATE, INQTY, EMPCD, GROUPKEY, INVOICEKEY,
      RTIME, REMP, RPRG
    )
    SELECT 
      _$INKEY, ITEMID, _$MOVEWARECD, _$INTP, 
      _$MOVEDATE, SUM(LOTQTY), CALLEMP(), _$GROUPKEY, INVOICEKEY,
      CALLTIME(), CALLEMP(), CALLPRG()
      FROM MTRCUST_INVOICE_DETAIL
     WHERE INVOICEKEY = _$INVOICEKEY
       AND ITEMID = _$ITEMID
    GROUP BY ITEMID;

    -- 재고상세이력
    INSERT INTO COMINLOT (
      INKEY, LOTKEY, WARECD, INTP, 
      INDATE, INQTY, ITEMID,
      RTIME, REMP, RPRG
    )
    SELECT 
      _$INKEY, LOTKEY, _$WARECD, _$INTP, 
      _$MOVEDATE, LOTQTY, ITEMID,
      CALLTIME(), CALLEMP(), CALLPRG()
      FROM MTRCUST_INVOICE_DETAIL
     WHERE INVOICEKEY = _$INVOICEKEY
       AND ITEMID = _$ITEMID;

  END WHILE;

  -- 시편수량 : 이동 창고에 들어온 LOT 의 시편수량을 시편창고로 이동
  SET @MTRIN_LOTLIST = '';   -- 2026-12-15 LOT 단위 입고 목록(TML1020_R09 세션변수)이 남아 있어도 시편수량 전체를 이동하도록 초기화
  CALL IO_MOVELOT_TEST(_$INVOICEKEY, _$MOVEWARECD, _$MOVEDATE);

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  -- ERP 인터페이스 (창고이동 30 외주간이동 : I)
  CALL IO_ERP_INTERFACE('WORK_30', _$INVOICEKEY, 'I');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  SET @INVOICEKEY = _$INVOICEKEY;

-- ****************************************************************************
END IF; END
