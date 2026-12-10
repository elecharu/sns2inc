CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_ETC_IN(
-- *****************************************************************************
-- Comment: 기타 입고 프로시저
-- Create: 2026-09-04: 김영철
-- Modify: 2026-11-10: 입고창고($WARECD) 파라미터 추가 (지정 시 신규/기존 로트 모두 해당 창고로 입고)
-- Modify: 2026-11-11: ERP 인터페이스(ETC_IN) 송신 추가
-- Modify: 2026-11-30: 신정수 신규 로트(GETLOTKEY_PRD) 채번 실패(빈 로트번호)면 막음 (이미 있는 번호면 같은 창고 수량 가산 그대로)
-- Modify: 2026-12-03: 신정수 재고(COMLOT) 생성시간 CRTTIME = 등록 시각(CALLTIME). 파라미터 변경 없음
-- Modify: 2026-12-09 김영철 입고구분을 ETCTP(공통코드 LE900)로 받아 COMIN·COMINLOT.ETCTP 에 저장, INTP 는 99 고정 (기타출고 IO_ETC_OUT 과 같은 방식). 파라미터 $INTP → $ETCTP
-- Modify: 2026-12-10 김영철 예외처리 보강 - 입고일자 형식·미래일자·LOT 제조일자 이전 차단, 입고창고 필수·사용중 확인, 로트 품목 일치를 전 창고 기준으로 확인
-- Modify: 2026-12-10 김영철 이미 있는 재고(COMLOT)에 기타입고할 때 최초수량(CRTQTY)도 같이 가산 (안 하면 LOTQTY > CRTQTY 가 되어 '사용된 로트'로 오판). 파라미터 변경 없음
-- *****************************************************************************
  IN $INDATE      VARCHAR(10),
  IN $ETCTP       VARCHAR(20),   -- 입고구분 (공통코드 LE900, INTP 는 99 고정)
  IN $EMPCD       VARCHAR(20),
  IN $REMARK      VARCHAR(100),
  IN $LOTKEYLIST  MEDIUMTEXT,
  IN $INQTYLIST   MEDIUMTEXT,
  IN $ITEMID_LIST MEDIUMTEXT,
  IN $WARECD      VARCHAR(100)   -- 입고창고 (필수. 2026-12-10 빈값이면 막음)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC

  DECLARE _$LOTKEY    VARCHAR(100) DEFAULT '';
  DECLARE _$INQTY     VARCHAR(100) DEFAULT '';
  DECLARE _$INQTY_N   DECIMAL(18,4) DEFAULT 0;
  DECLARE _$INKEY     VARCHAR(100) DEFAULT '';
  DECLARE _$LABELCD   VARCHAR(100) DEFAULT '';
  DECLARE _$ITEMTP    VARCHAR(100) DEFAULT '';
  DECLARE _$ITEMID    VARCHAR(100) DEFAULT '';
  DECLARE _$WARECD    VARCHAR(100) DEFAULT '';
  DECLARE _$LOT_ITEM  VARCHAR(100) DEFAULT '';
  DECLARE _$PRCCD  VARCHAR(100) DEFAULT '';

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************
-- <기타입고 이력생성 순서>
-- 1_1. 입력값 검증
-- 1_2. COMINLOT 생성
-- 1_3. COMIN 생성
-- 1_4. COMLOT 생성/수량가산
-- ****************************************************************************

  IF IFNULL($INDATE, '') = '' THEN
    CALL COMERR('입고일자가 없습니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 입고일자는 YYYY-MM-DD 형식의 실제 날짜여야 하고, 오늘보다 미래일 수 없다 (LOT번호·제조일자가 이 일자로 만들어짐)
  IF IFNULL(DATE_FORMAT(STR_TO_DATE($INDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $INDATE THEN
    CALL COMERR(CONCAT('입고일자 형식이 올바르지 않습니다. [', $INDATE, '] YYYY-MM-DD (IO_ETC_IN)'));
    LEAVE PROC;
  END IF;

  IF $INDATE > GETDATE() THEN
    CALL COMERR(CONCAT('입고일자는 오늘보다 미래일 수 없습니다. [', $INDATE, '] (IO_ETC_IN)'));
    LEAVE PROC;
  END IF;

  IF IFNULL($ETCTP, '') = '' THEN
    CALL COMERR('입고구분이 없습니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM COMTYPE WHERE COMTYPE.GPCD = 'LE900' AND COMTYPE.TPCD = $ETCTP AND COMTYPE.USEYN = 'Y' AND COMTYPE.REF11 = '1') THEN
    CALL COMERR(CONCAT('사용할 수 없는 입고구분입니다. [', $ETCTP, '] (IO_ETC_IN)'));
    LEAVE PROC;
  END IF;

  IF IFNULL($EMPCD, '') = '' THEN
    CALL COMERR('사원이 없습니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTEMP WHERE EMPCD = $EMPCD) THEN
    CALL COMERR('존재하지 않는 사원입니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  IF IFNULL($REMARK, '') = '' THEN
    CALL COMERR('사유가 없습니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  IF IFNULL($ITEMID_LIST, '') = '' THEN
    CALL COMERR('품목ID 리스트가 없습니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  IF IFNULL($INQTYLIST, '') = '' THEN
    CALL COMERR('입고수량 리스트가 없습니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 입고창고 필수 (빈 창고('')로 재고가 만들어지는 것 방지)
  IF IFNULL($WARECD, '') = '' THEN
    CALL COMERR('입고창고가 없습니다. (IO_ETC_IN)');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE WARECD = $WARECD AND USEYN = 'Y') THEN
    CALL COMERR(CONCAT('존재하지 않거나 사용하지 않는 창고입니다. [', $WARECD, '] (IO_ETC_IN)'));
    LEAVE PROC;
  END IF;

  -- 품목 리스트 기준으로 루프 (신규로트는 LOTKEYLIST가 비어있을 수 있음)
  WHILE LENGTH($ITEMID_LIST) > 0 DO

    CALL COMSPLIT($LOTKEYLIST,  _$LOTKEY);
    CALL COMSPLIT($INQTYLIST,   _$INQTY);
    CALL COMSPLIT($ITEMID_LIST, _$ITEMID);

    SET _$LOTKEY = IFNULL(_$LOTKEY, '');
    SET _$INQTY  = IFNULL(_$INQTY, '');
    SET _$ITEMID = IFNULL(_$ITEMID, '');
    SET _$WARECD = '';
    SET _$LABELCD = '';
    SET _$ITEMTP = '';
    SET _$LOT_ITEM = '';

    IF _$ITEMID = '' THEN
      CALL COMERR('품목ID가 없습니다. (IO_ETC_IN)');
      LEAVE PROC;
    END IF;

    SET _$INQTY_N = CAST(_$INQTY AS DECIMAL(18,4));
    IF _$INQTY_N <= 0 THEN
      CALL COMERR('입고수량을 확인바랍니다. (IO_ETC_IN)');
      LEAVE PROC;
    END IF;

    SET _$ITEMTP = IFNULL((SELECT ITEMCG FROM MSTITEM WHERE ITEMID = _$ITEMID), '');

    IF _$ITEMTP = '' THEN
      CALL COMERR('품목유형이 없습니다. (IO_ETC_IN)');
      LEAVE PROC;
    END IF;

    -- 라벨코드: GETLOTKEY 채번용 (창고코드와 별개)
    -- ※ 원자재 유형코드가 DM100100으로 중복 기입되어 있었음. 실제 코드 확인 필요.
    CASE _$ITEMTP
      WHEN 'DM100100' THEN 
        SET _$LABELCD = 'PRD01';  -- 제품
      WHEN 'DM100150' THEN 
        SET _$LABELCD = 'PRD01';       -- 반제품
      ELSE                 
        SET _$LABELCD = 'MTR01';  -- 원자재 등
    END CASE;

    -- ----------------------------------------------------------------
    -- 창고 결정
    -- 입고창고($WARECD) 지정 시: 신규/기존 로트 모두 해당 창고
    --   ) 기존 로트가 다른 창고에만 있으면 해당 창고에 같은 로트번호로 새로 생성 (COMLOT PK = LOTKEY + WARECD)
    -- (2026-12-10 입고창고는 필수라 미지정 경우 없음)
    -- ----------------------------------------------------------------
    SET _$WARECD = $WARECD;

        
    -- 2026-12-10 기존 로트는 어느 창고에 있든 품목이 같아야 하고, 로트 제조일자보다 앞선 일자로 입고할 수 없다
    IF _$LOTKEY <> '' THEN
      IF EXISTS (SELECT 1 FROM COMLOT WHERE LOTKEY = _$LOTKEY) THEN
        SELECT ITEMID
          INTO _$LOT_ITEM
        FROM COMLOT
        WHERE LOTKEY = _$LOTKEY
        ORDER BY CRTTIME DESC
        LIMIT 1;

        IF IFNULL(_$LOT_ITEM, '') <> '' AND _$LOT_ITEM <> _$ITEMID THEN
          CALL COMERR(CONCAT('로트번호의 품목이 일치하지 않습니다. [', _$LOTKEY, '] (IO_ETC_IN)'));
          LEAVE PROC;
        END IF;

        IF EXISTS (SELECT 1 FROM COMLOT WHERE LOTKEY = _$LOTKEY AND PRDDATE <> '' AND PRDDATE > $INDATE) THEN
          CALL COMERR(CONCAT('로트의 제조일자보다 앞선 일자로 입고할 수 없습니다. [', _$LOTKEY, '] 입고일자=', $INDATE, ' (IO_ETC_IN)'));
          LEAVE PROC;
        END IF;
      END IF;
    END IF;


    -- 신규 로트 채번
    IF _$LOTKEY = '' THEN
      IF _$LABELCD = '' THEN
        CALL COMERR(CONCAT('로트 채번용 라벨코드가 없습니다. 품목유형=', _$ITEMTP, ' (IO_ETC_IN)'));
        LEAVE PROC;
      END IF;

      IF EXISTS (SELECT 
                   MSTROUT_MATCH.ROUTCD
                 FROM MSTROUT_MATCH
                 INNER JOIN MSTROUT
                   ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
                  AND MSTROUT.USEYN = 'Y'
                 WHERE MSTROUT_MATCH.ITEMID = _$ITEMID) THEN
        SET _$PRCCD = IFNULL((
                                SELECT 
                                  MSTROUT_DETAIL.PRCCD
                                FROM MSTROUT_MATCH
                                INNER JOIN MSTROUT
                                 ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
                                AND MSTROUT.USEYN = 'Y'
                                INNER JOIN MSTROUT_DETAIL
                                  ON MSTROUT_DETAIL.ROUTCD = MSTROUT.ROUTCD                                                                      
                                WHERE MSTROUT_MATCH.ITEMID = _$ITEMID
                                LIMIT 1
                             ), '');

        SET _$LOTKEY = GETLOTKEY_PRD($INDATE, _$PRCCD, 'D');

        -- 2026-11-30 채번 실패(빈 로트번호)면 막음. 이미 있는 번호면 막지 않음: 아래 1_4 에서 같은 창고면 수량을 더하고, 없으면 새로 만듦 (사용자 지시)
        IF IFNULL(_$LOTKEY, '') = '' THEN
          CALL COMERR(CONCAT('로트번호를 만들지 못했습니다. (IO_ETC_IN)', '\n', IFNULL(@ERRMSG, '')));
          LEAVE PROC;
        END IF;
      ELSE
        SET _$LOTKEY = GETLOTKEY_DLV($INDATE);
      END IF;
      
    END IF;

    SET _$INKEY = GETKEY('INKEY');

    -- 1_2. COMINLOT 생성
    INSERT INTO COMINLOT (
      INKEY, LOTKEY, WARECD, INTP, ETCTP, INDATE, INQTY, ITEMID,
      RTIME, REMP, RPRG
    ) VALUES (
      _$INKEY, _$LOTKEY, _$WARECD, '99', $ETCTP, $INDATE, _$INQTY_N, _$ITEMID,   -- INTP 99 고정 (기타입고)
      CALLTIME(), CALLEMP(), CALLPRG()
    );

    -- 1_3. COMIN 생성
    INSERT INTO COMIN (
      INKEY, WARECD, INTP, ETCTP, INDATE,
      INQTY, ITEMID, EMPCD, REMARK,
      RTIME, REMP, RPRG
    ) VALUES (
      _$INKEY, _$WARECD, '99', $ETCTP, $INDATE,
      _$INQTY_N, _$ITEMID, $EMPCD, $REMARK,
      CALLTIME(), CALLEMP(), CALLPRG()
    );

    -- 1_4. COMLOT 생성 / 수량 가산
    IF EXISTS (
      SELECT 1 FROM COMLOT
      WHERE WARECD = _$WARECD
        AND LOTKEY = _$LOTKEY
    ) THEN
      UPDATE COMLOT
         SET LOTQTY    = LOTQTY + _$INQTY_N
           , CRTQTY    = CRTQTY + _$INQTY_N   -- 2026-12-10
           , MTIME     = CALLTIME()
           , MEMP      = CALLEMP()
           , MPRG      = CALLPRG()
       WHERE WARECD = _$WARECD
         AND LOTKEY = _$LOTKEY;
    ELSE
      INSERT INTO COMLOT (
        LOTKEY, WARECD, LABELCD, LOTQTY,
        ITEMID, CRTTIME, CRTQTY, PRDDATE,
        REMARK, RTIME, REMP, RPRG
      ) VALUES (
        _$LOTKEY, _$WARECD, _$LABELCD, _$INQTY_N,
        _$ITEMID, CALLTIME(), _$INQTY_N, $INDATE,   -- 2026-12-03 생성시간 = 등록 시각
        $REMARK, CALLTIME(), CALLEMP(), CALLPRG()
      );
    END IF;

    -- ERP 인터페이스 (기타입고 : I, 품목별 입고번호 INKEY)
    CALL IO_ERP_INTERFACE('ETC_IN', _$INKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

  END WHILE;

-- ****************************************************************************
END IF;
END