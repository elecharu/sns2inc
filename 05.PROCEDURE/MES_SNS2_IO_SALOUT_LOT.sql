CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_SALOUT_LOT(
-- *****************************************************************************
-- Comment: 출하 출고확정 (SALOUTLOT 에 적힌 LOT 별 출하량만큼 출고창고 재고 차감) - TML5000_R01 출하등록
--          IO_SALOUT_OSC 와 달리 LOT 를 현재고 전량으로 맞추지 않음 (출하량 수정 가능), 재고는 LOT + 출고창고로 찾음
--          출고구분 : 출하(SALOUT.SALOUTTP)를 따름 (01 고객사 판매출고 / 011 유상사급 판매출고)
-- Create: 2026-11-10
-- Modify: 2026-11-11 ERP 인터페이스(SALOUTLOT) 송신 추가
--         2026-11-19 출고구분을 01 고정에서 출하의 SALOUTTP 로 (유상사급 창고 출하는 011)
-- Modify: 2026-12-10 김영철 예외처리 보강 - 출하일자 형식·미래일자·LOT 생산일자(COMLOT.PRDDATE) 이전 차단, 출고창고 존재·사용중 확인, 출하 LOT 없음·LOT 중복·품목 불일치 차단,
--                    출하(SALOUT)·재고(COMLOT) 행 잠금(FOR UPDATE)으로 동시 출하 시 이중 출고·음수 재고 방지, 재고 차감 건수 확인
-- Modify: 2026-12-15 김영철 세션변수 @ERP_SALOUT_LOTKEY 초기화 (남은 값 때문에 출하 ERP 송신이 빠지지 않게)
-- *****************************************************************************
  IN $SALOUTKEY  VARCHAR(20),     -- 출하번호 (미확정 OUTYN = 'N')
  IN $OUTDATE    VARCHAR(10)      -- 출하일자
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$WARECD   VARCHAR(100);
  DECLARE _$OUTKEY   VARCHAR(20);
  DECLARE _$OUTTP    VARCHAR(10);
  DECLARE _$OUTQTY   DECIMAL(20, 8);
  DECLARE _$OUTYN    VARCHAR(1);
  DECLARE _$LOTCNT   INT;
  DECLARE _$UPDCNT   INT;
  DECLARE _$LOCKCNT  INT;
-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  IF IFNULL($SALOUTKEY, '') = '' THEN
    CALL COMERR('출하번호가 없습니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($OUTDATE, '') = '' THEN
    CALL COMERR('출하일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 출하일자는 YYYY-MM-DD 형식의 실제 날짜여야 하고 오늘보다 미래일 수 없다
  IF IFNULL(DATE_FORMAT(STR_TO_DATE($OUTDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $OUTDATE THEN
    CALL COMERR(CONCAT('출하일자 형식이 올바르지 않습니다. [', $OUTDATE, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  IF $OUTDATE > GETDATE() THEN
    CALL COMERR(CONCAT('출하일자는 오늘보다 미래일 수 없습니다. [', $OUTDATE, ']'));
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY AND SALOUT.OUTYN = 'N') THEN
    CALL COMERR('출고확정할 출하가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 같은 출하를 동시에 확정(더블클릭 등)하지 못하게 출하 행을 잠그고, 잠근 뒤 미확정인지 다시 확인
  SELECT SALOUT.OUTYN INTO _$OUTYN FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY FOR UPDATE;

  IF _$OUTYN <> 'N' THEN
    CALL COMERR('이미 출고확정된 출하입니다.');
    LEAVE PROC;
  END IF;

  SET _$WARECD = IFNULL((SELECT SALOUT.WARECD FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY), '');

  IF _$WARECD = '' THEN
    CALL COMERR('출고창고가 없습니다.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE MSTWARE.WARECD = _$WARECD AND MSTWARE.USEYN = 'Y') THEN
    CALL COMERR(CONCAT('존재하지 않거나 사용하지 않는 출고창고입니다. [', _$WARECD, ']'));
    LEAVE PROC;
  END IF;

  SET _$LOTCNT = (SELECT COUNT(*) FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY);

  IF _$LOTCNT = 0 THEN
    CALL COMERR('출하할 LOT 가 없습니다.');
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT 1 FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY GROUP BY SALOUTLOT.LOTKEY HAVING COUNT(*) > 1) THEN
    CALL COMERR('같은 LOT 가 출하 목록에 두 번 있습니다.');
    LEAVE PROC;
  END IF;

  -- 출고창고의 출하 LOT 재고 행을 잠근다 (확인과 차감 사이에 다른 출하가 끼어들지 못하게)
  SELECT COUNT(*) INTO _$LOCKCNT
    FROM COMLOT
    INNER JOIN SALOUTLOT ON SALOUTLOT.LOTKEY = COMLOT.LOTKEY
   WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
     AND COMLOT.WARECD = _$WARECD
     FOR UPDATE;
  SET _$OUTTP = IFNULL(NULLIF((SELECT SALOUT.SALOUTTP FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY), ''), '01');

  -- 출하량이 출고창고 재고보다 많은 LOT
  IF EXISTS (SELECT 1
               FROM SALOUTLOT
               LEFT JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
                               AND COMLOT.WARECD = _$WARECD
               WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
                 AND (COMLOT.LOTKEY IS NULL OR SALOUTLOT.LOTQTY > COMLOT.LOTQTY OR SALOUTLOT.LOTQTY <= 0)) THEN
    CALL COMERR(CONCAT('출하량이 출고창고 재고보다 많거나 0 인 LOT 가 있습니다.'
                      , '\n- 로트번호: ', (SELECT SALOUTLOT.LOTKEY
                                            FROM SALOUTLOT
                                            LEFT JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
                                                            AND COMLOT.WARECD = _$WARECD
                                            WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
                                              AND (COMLOT.LOTKEY IS NULL OR SALOUTLOT.LOTQTY > COMLOT.LOTQTY OR SALOUTLOT.LOTQTY <= 0)
                                            LIMIT 1)));
    LEAVE PROC;
  END IF;

  -- 2026-12-10 출하 품목과 LOT 품목이 다르면 차단
  IF EXISTS (SELECT 1
               FROM SALOUTLOT
              INNER JOIN SALOUT ON SALOUT.SALOUTKEY = SALOUTLOT.SALOUTKEY
              INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY AND COMLOT.WARECD = _$WARECD
              WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
                AND IFNULL(SALOUT.ITEMID, '') <> ''
                AND COMLOT.ITEMID <> SALOUT.ITEMID) THEN
    CALL COMERR(CONCAT('출하 품목과 다른 LOT 가 있습니다.'
                      , '\n- 로트번호: ', (SELECT SALOUTLOT.LOTKEY
                                            FROM SALOUTLOT
                                           INNER JOIN SALOUT ON SALOUT.SALOUTKEY = SALOUTLOT.SALOUTKEY
                                           INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY AND COMLOT.WARECD = _$WARECD
                                           WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
                                             AND IFNULL(SALOUT.ITEMID, '') <> ''
                                             AND COMLOT.ITEMID <> SALOUT.ITEMID
                                           LIMIT 1)));
    LEAVE PROC;
  END IF;

  -- 2026-12-10 출하일자가 LOT 생산일자(COMLOT.PRDDATE)보다 앞서면 차단
  IF EXISTS (SELECT 1
               FROM SALOUTLOT
              INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY AND COMLOT.WARECD = _$WARECD
              WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
                AND COMLOT.PRDDATE <> ''
                AND COMLOT.PRDDATE > $OUTDATE) THEN
    CALL COMERR(CONCAT('LOT 생산일자보다 앞선 일자로 출하할 수 없습니다. 출하일자=', $OUTDATE
                      , '\n- 로트번호: ', (SELECT SALOUTLOT.LOTKEY
                                            FROM SALOUTLOT
                                           INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY AND COMLOT.WARECD = _$WARECD
                                           WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
                                             AND COMLOT.PRDDATE <> ''
                                             AND COMLOT.PRDDATE > $OUTDATE
                                           LIMIT 1)));
    LEAVE PROC;
  END IF;

  SET _$OUTQTY = (SELECT IFNULL(SUM(SALOUTLOT.LOTQTY), 0) FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY);
  SET _$OUTKEY = GETKEY('OUTKEY');

  -- 출고 이력 (LOT 별 COMOUTLOT, 출하 1건 COMOUT)
  INSERT INTO COMOUTLOT (OUTKEY, LOTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, PRCCD, ITEMID, OLDQTY, REMARK, RTIME, REMP, RPRG)
  SELECT _$OUTKEY, SALOUTLOT.LOTKEY, _$WARECD, _$OUTTP, $OUTDATE, SALOUTLOT.LOTQTY, COMLOT.PRCCD, COMLOT.ITEMID, COMLOT.LOTQTY, IFNULL(SALOUTLOT.REMARK, '')
       , CALLTIME(), CALLEMP(), CALLPRG()
  FROM SALOUTLOT
  INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY
                   AND COMLOT.WARECD = _$WARECD
  WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY;

  INSERT INTO COMOUT (OUTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, ITEMID, PRCCD, EMPCD, SALOUTKEY, RTIME, REMP, RPRG)
  SELECT _$OUTKEY, _$WARECD, _$OUTTP, $OUTDATE, _$OUTQTY, SALOUT.ITEMID
       , IFNULL((SELECT MAX(COMLOT.PRCCD)   -- 공정 : 출하 LOT 재고의 공정
                   FROM SALOUTLOT
                   INNER JOIN COMLOT ON COMLOT.LOTKEY = SALOUTLOT.LOTKEY AND COMLOT.WARECD = _$WARECD
                   WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY), '')
       , CALLEMP(), $SALOUTKEY, CALLTIME(), CALLEMP(), CALLPRG()
  FROM SALOUT
  WHERE SALOUT.SALOUTKEY = $SALOUTKEY;

  -- 재고 차감 (출고창고의 그 LOT 만)
  UPDATE COMLOT
  INNER JOIN SALOUTLOT ON SALOUTLOT.LOTKEY = COMLOT.LOTKEY
     SET COMLOT.LOTQTY = COMLOT.LOTQTY - SALOUTLOT.LOTQTY
       , COMLOT.MTIME  = CALLTIME()
       , COMLOT.MEMP   = CALLEMP()
       , COMLOT.MPRG   = CALLPRG()
   WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY
     AND COMLOT.WARECD = _$WARECD;

  -- 2026-12-10 차감한 행 수가 출하 LOT 수와 다르면 차단 (재고 행이 없는 LOT 가 조용히 빠지는 것 방지)
  SET _$UPDCNT = ROW_COUNT();

  IF _$UPDCNT <> _$LOTCNT THEN
    CALL COMERR(CONCAT('재고를 차감하지 못한 LOT 가 있습니다. (출하 LOT ', _$LOTCNT, '건, 차감 ', _$UPDCNT, '건) (IO_SALOUT_LOT)'));
    LEAVE PROC;
  END IF;

  -- 출고확정
  UPDATE SALOUT
     SET SALOUT.OUTYN      = 'Y'
       , SALOUT.OUTQTY     = _$OUTQTY
       , SALOUT.SALOUTDATE = $OUTDATE
       , SALOUT.OUTTIME    = CONCAT($OUTDATE, ' ', RIGHT(GETTIME(), 8))
       , SALOUT.MTIME      = CALLTIME()
       , SALOUT.MEMP       = CALLEMP()
       , SALOUT.MPRG       = CALLPRG()
   WHERE SALOUT.SALOUTKEY = $SALOUTKEY;

  -- ERP 인터페이스 (출하LOT : I)
  SET @ERP_SALOUT_LOTKEY = '';   -- 2026-12-15 LOT 개별 삭제(IO_SALOUTLOT_DEL)에서 남은 세션변수가 있으면 출하 송신이 빠지므로 초기화
  CALL IO_ERP_INTERFACE('SALOUTLOT', $SALOUTKEY, 'I');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

-- ****************************************************************************
END IF; END
