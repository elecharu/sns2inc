CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_SALOUT_OSC(
-- *****************************************************************************
-- Comment: 외주처 판매출고 출고확정 프로시저 (출고구분 31: 판매출고(유상사급 소재))
-- Create: 2026-10-26 17:02:      TML5000_R02 MAKE_SALOUT 에서 분리
-- Modify: 2026-12-10 김영철 예외처리 보강 - 출고일자 형식·미래·LOT 제조일자 이전 차단, 출하 행 잠금(FOR UPDATE, 동시 확정 방지), 출고창고에 없는 LOT 포함 시 차단(전에는 빠진 채 확정),
--                           재고 행 잠금, 재고 차감 영향 행 수 확인, 재고 차감을 출고창고 행으로 한정. 파라미터 변경 없음
-- *****************************************************************************
  IN $SALOUTKEY  VARCHAR(20),     -- 출하번호 (미확정 OUTYN = 'N')
  IN $OUTTIME    VARCHAR(19)      -- 출고일자
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$WARECD   VARCHAR(100);
  DECLARE _$OUTKEY   VARCHAR(20);
  DECLARE _$OUTTP    VARCHAR(100);
  DECLARE _$OUTQTY   DECIMAL(20, 8);
  DECLARE _$ZEROCNT  INT;
  DECLARE _$WARECNT  INT;
  DECLARE _$LOCKKEY  VARCHAR(20);
  DECLARE _$LOTCNT   INT;
  DECLARE _$STKCNT   INT;
-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************
-- <외주처 판매출고 확정 순서>
-- 1. 입력값·출하 확인
-- 2. 스캔 LOT 확인 (확정 시점 재고 0, 출고창고와 다른 창고)
-- 3. 출하 LOT 수량을 확정 시점 재고 수량으로 맞춤
-- 4. COMOUTLOT / COMOUT 생성
-- 5. COMLOT 재고 차감
-- 6. SALOUT 출고확정 (OUTYN = 'Y')
-- ****************************************************************************

  -- 1. 입력값·출하 확인
  IF $SALOUTKEY = '' THEN
    CALL COMERR('출하번호가 없습니다. (IO_SALOUT_OSC)');
    LEAVE PROC;
  END IF;

  IF $OUTTIME = '' THEN
    CALL COMERR('출고일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 출고일자 : YYYY-MM-DD 형식의 실제 날짜, 오늘보다 미래 불가
  IF IFNULL(DATE_FORMAT(STR_TO_DATE(LEFT($OUTTIME, 10), '%Y-%m-%d'), '%Y-%m-%d'), '') <> LEFT($OUTTIME, 10) THEN
    CALL COMERR(CONCAT('출고일자 형식이 올바르지 않습니다. [', $OUTTIME, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  IF LEFT($OUTTIME, 10) > GETDATE() THEN
    CALL COMERR(CONCAT('출고일자는 오늘보다 미래일 수 없습니다. [', $OUTTIME, ']'));
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY) THEN
    CALL COMERR('존재하지 않는 출하입니다. (IO_SALOUT_OSC)');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 출하 행을 잠그고(현재 읽기) 확정 여부 확인 (동시에 같은 출하를 확정하는 것 방지)
  SELECT SALOUT.SALOUTKEY INTO _$LOCKKEY FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY FOR UPDATE;

  IF (SELECT SALOUT.OUTYN FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY) = 'Y' THEN
    CALL COMERR('이미 출고확정된 출하입니다.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY) THEN
    CALL COMERR('스캔한 재고가 없습니다.');
    LEAVE PROC;
  END IF;

  SET _$WARECD = (SELECT SALOUT.WARECD FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY);

  -- 2. 스캔 LOT 확인 (확정 시점 재고/창고)
  SET _$ZEROCNT = (SELECT IFNULL(SUM(COMLOT.LOTQTY <= 0), 0)
                   FROM SALOUTLOT
                   INNER JOIN COMLOT
                     ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
                   WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY);

  SET _$WARECNT = (SELECT IFNULL(SUM(COMLOT.WARECD <> _$WARECD), 0)
                   FROM SALOUTLOT
                   INNER JOIN COMLOT
                     ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
                   WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY);

  IF _$ZEROCNT > 0 THEN
    CALL COMERR('스캔한 로트중 재고 수량이 0인 재고가 포함되어 있습니다.');
    LEAVE PROC;
  END IF;

  IF _$WARECNT > 0 THEN
    CALL COMERR('스캔한 로트중 현재고 창고가 출고창고와 다른 재고가 있습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 스캔한 LOT 가 모두 출고창고에 재고 행이 있어야 함 (없는 LOT 는 조인에서 빠져 확정되던 문제), 재고 행 잠금
  SET _$LOTCNT = (SELECT COUNT(*) FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY);

  SELECT COUNT(*) INTO _$STKCNT
    FROM SALOUTLOT
   INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY AND COMLOT.WARECD = _$WARECD
   WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
     FOR UPDATE;

  IF _$STKCNT <> _$LOTCNT THEN
    CALL COMERR('스캔한 로트중 출고창고에 재고가 없는 로트가 포함되어 있습니다.');
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT 1
               FROM SALOUTLOT
              INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY AND COMLOT.WARECD = _$WARECD
              WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
                AND COMLOT.PRDDATE <> ''
                AND COMLOT.PRDDATE > LEFT($OUTTIME, 10)) THEN
    CALL COMERR('LOT 의 제조일자보다 앞선 일자로 출고할 수 없습니다.');
    LEAVE PROC;
  END IF;

  -- 3. 확정 시점 재고 수량으로 출하 수량 맞춤
  UPDATE SALOUTLOT
  INNER JOIN COMLOT
    ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
  SET SALOUTLOT.LOTQTY = COMLOT.LOTQTY
    , SALOUTLOT.MTIME = CALLTIME()
    , SALOUTLOT.MEMP = CALLEMP()
    , SALOUTLOT.MPRG = CALLPRG()
  WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
  ;

  SET _$OUTQTY = (SELECT IFNULL(SUM(SALOUTLOT.LOTQTY), 0) FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY);

  -- 4. 재고 출고 이력 (COMOUTLOT / COMOUT)
  SET _$OUTKEY = GETKEY('COMOUT');
  SET _$OUTTP = '31';  -- 판매출고 (유상사급 소재)

  INSERT INTO COMOUTLOT (
      OUTKEY, LOTKEY, WARECD, OUTTP
    , OUTDATE, OUTQTY, PRCCD, ITEMID
    , OLDQTY
    , RTIME, REMP, RPRG)
  SELECT
      _$OUTKEY, SALOUTLOT.LOTKEY, _$WARECD, _$OUTTP
    , $OUTTIME, SALOUTLOT.LOTQTY, COMLOT.PRCCD, COMLOT.ITEMID
    , COMLOT.LOTQTY
    , CALLTIME(), CALLEMP(), CALLPRG()
  FROM SALOUTLOT
  INNER JOIN COMLOT
    ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
  WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
  ;

  INSERT INTO COMOUT (
      OUTKEY, WARECD, OUTTP, OUTDATE
    , OUTQTY, ITEMID, PRCCD, EMPCD
    , SALOUTKEY
    , RTIME, REMP, RPRG)
  SELECT
      _$OUTKEY, _$WARECD, _$OUTTP, $OUTTIME
    , IFNULL(SUM(SALOUTLOT.LOTQTY), 0), COMLOT.ITEMID, COMLOT.PRCCD, CALLEMP()
    , $SALOUTKEY
    , CALLTIME(), CALLEMP(), CALLPRG()
  FROM SALOUTLOT
  INNER JOIN COMLOT
    ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
  WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
  ;

  -- 5. 재고 차감
  UPDATE SALOUTLOT
  INNER JOIN COMLOT
    ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
  SET COMLOT.LOTQTY = COMLOT.LOTQTY - SALOUTLOT.LOTQTY
    , COMLOT.MTIME = CALLTIME()
    , COMLOT.MEMP = CALLEMP()
    , COMLOT.MPRG = CALLPRG()
  WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
    AND COMLOT.WARECD = _$WARECD
  ;

  -- 2026-12-10 차감된 LOT 수가 출하 LOT 수와 같아야 함
  IF ROW_COUNT() <> _$LOTCNT THEN
    CALL COMERR('재고 차감에 실패했습니다. (차감된 로트 수가 출하 로트 수와 다릅니다)');
    LEAVE PROC;
  END IF;

  -- 6. 출고확정
  UPDATE SALOUT
  SET OUTYN = 'Y'
    , OUTQTY = _$OUTQTY
    , SALOUTDATE = $OUTTIME
    , OUTTIME = $OUTTIME
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG()
  WHERE SALOUT.SALOUTKEY = $SALOUTKEY
  ;

-- ****************************************************************************
END IF; END
