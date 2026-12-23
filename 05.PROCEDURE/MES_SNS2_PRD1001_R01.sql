CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD1001_R01(
  -- *****************************************************************************
-- Comment: 월간생산계획 등록
-- Create: 2026-09-23 신정수 
-- Modify: 2026-11-30 신정수 LIST_MONTHPLAN(미저장 월) UPH: MSTITEM_FACTORY.UPH → 생산기준정보(MSTEQM_STD) 라인별 3600 / CT / (EFFI / 100) 의 합계
--           (조회월에 적용 중인 줄, 설비마다 가장 최근 시작일 줄, CT·EFFI 가 0보다 큰 줄만, 합계는 반올림해 정수). 파라미터 변경 없음
-- Modify: 2026-12-09 신정수 LIST_MONTHPLAN(미저장 월) 생산라인수(COUNT_LINE): 생산기준정보 전체 설비 수 → UPH 와 같은 조건의 설비 수
--           (조회 공장, 조회월에 적용 중, CT·EFFI 가 0보다 큰 줄). 끝난 설비·다른 공장 줄까지 세던 것 수정. 파라미터 변경 없음
-- Modify: 2026-12-09 신정수 LIST_MONTHPLAN(미저장 월) UPH 식: 3600 / CT / (효율 / 100) → 3600 / CT * (효율 / 100)
--           효율로 나눠 효율이 낮을수록 UPH 가 커지던 것 수정 (주간생산계획 PRD1001_R02 와 같은 식). 파라미터 변경 없음
-- Modify: 2026-12-10 신정수 LIST_MONTHPLAN(미저장 월) UPH·생산라인수: 단독라인(MSTEQM_STD.EFFI_BC = 'PP891100')만 계산, 공용라인 제외
--           라인마다 조회월에 적용 중인 최신 기준 1줄을 고른 뒤 그 줄이 단독일 때만 넣음
--           생산라인수는 따로 세던 ITEMLINE 을 없애고 UPH 를 더한 라인 수(ITEM_UPH 안 COUNT)로 셈. 파라미터 변경 없음
-- Modify: 2026-12-10 신정수 LIST_MONTHPLAN: 부하율 100% 초과 줄은 배경 분홍(BACKGROUND = 'PINK'), 저장된 월의 확정·저장 색보다 우선. 파라미터 변경 없음
-- Modify: 2026-12-18 신정수 SAVE_MONTHPLAN: 저장된 줄을 다시 저장할 때 생산라인수·UPH·CAPA 수량(COUNT_LINE, UPH, CAPAQTY)도 갱신
--           (화면에서 M4 공용라인 제품을 고르면 그 제품의 생산라인수·UPH·CAPA 가 바뀜). 파라미터 변경 없음
-- Modify: 2026-12-21 신정수 LIST_MONTHPLAN(미저장 월): 외주작업장(MSTLINE.OSCCUSTCD)에서만 만드는 제품도 조회 (사용자 요청)
--           작업장은 기본 라우팅 작업장 중 사내 작업장 먼저, 없으면 외주작업장 (같은 쪽이면 작업장코드 순 첫 번째)
--           라우팅 작업장을 JOIN 하지 않고 하위쿼리로 골라, 라우팅·공정이 여러 줄이어도 수주수량이 부풀지 않게 함. 파라미터 변경 없음
-- *****************************************************************************
  IN $SMONTH VARCHAR(10),      -- 조회년월
  IN $FACTORYCD VARCHAR(20),   -- 공장코드
  IN $ITEMID INT,              -- 품목번호
  IN $ITEMCD VARCHAR(20),      -- 품목코드   

  IN $ITEMID_LIST MEDIUMTEXT,
  IN $LINECD_LIST MEDIUMTEXT,
  IN $SALUP_LIST MEDIUMTEXT,
  IN $UPH_LIST MEDIUMTEXT,
  IN $COUNTLINE_LIST MEDIUMTEXT,
  IN $WORKHOURS_LIST MEDIUMTEXT,

  IN $SUMQTY_LIST MEDIUMTEXT,
  IN $SAFEQTY_LIST MEDIUMTEXT,
  IN $CAPAQTY_LIST MEDIUMTEXT,
  IN $ODRQTY_LIST MEDIUMTEXT,
  IN $PLANQTY_LIST MEDIUMTEXT,
  IN $STOCKYN_LIST MEDIUMTEXT,
  IN $SALODRDKEY_LIST_LIST TEXT,
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y'; 
-- *****************************************************************************
  DECLARE _$WORKHOURS_SMONTH DECIMAL(20, 8);

  DECLARE _$ITEMID VARCHAR(100);
  DECLARE _$LINECD VARCHAR(100);
  DECLARE _$SALUP VARCHAR(100);
  DECLARE _$UPH VARCHAR(100);
  DECLARE _$COUNT_LINE VARCHAR(100);
  DECLARE _$WORKHOURS VARCHAR(100);
  DECLARE _$SUMQTY VARCHAR(100);
  DECLARE _$SAFEQTY VARCHAR(100);
  DECLARE _$CAPAQTY VARCHAR(100);
  DECLARE _$ODRQTY VARCHAR(100);
  DECLARE _$PLANQTY VARCHAR(100);
  DECLARE _$STOCKYN VARCHAR(100);
  DECLARE _$SALODRDKEY_LIST MEDIUMTEXT;
-- ****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST_MONTHPLAN' THEN  -- 월생산계획 조회 

  IF EXISTS (SELECT ITEMID FROM PRDPLAN_M WHERE PMONTH = $SMONTH) THEN
    SELECT
        PLAN.LINECD
      , IFNULL(MSTLINE.LINENM, '') AS LINENM
      , CAST(PLAN.ITEMID AS CHAR) AS ITEMID
      , MSTITEM.ITEMCD
      , MSTITEM.ITEMNM
      , MSTITEM.ITEMSPEC      
      , PLAN.SALUP
      , PLAN.UPH
      , PLAN.COUNT_LINE
      , PLAN.WORKHOURS
      , PLAN.SUMQTY
      , PLAN.SAFEQTY
      , PLAN.CAPAQTY
      , (PLAN.CAPAQTY * PLAN.SALUP) AS CAPAAMT
      , PLAN.ODRQTY
      , (PLAN.ODRQTY * PLAN.SALUP) AS ODRAMT
      , PLAN.STOCKYN
      , PLAN.PLANQTY
      , (PLAN.PLANQTY * PLAN.SALUP) AS PLANAMT
      , IF(PLAN.CAPAQTY = 0, 0, ROUND(PLAN.PLANQTY / PLAN.CAPAQTY * 100, 1)) AS LOADFACTOR -- 부하율 = 월생산계획수량 / 생산CAPA수량 * 100
      , IF(PLAN.UPH = 0, 0, ROUND(PLAN.PLANQTY / (PLAN.UPH * 20), 1)) AS WORKDAYS_EXPECTED  -- 생산계획수량을 만드는데 필요한 근무일수 = 월생산계획수량 / (UPH * 20 hours)
      , PLAN.APPYN
      , CASE WHEN PLAN.CAPAQTY <> 0 AND ROUND(PLAN.PLANQTY / PLAN.CAPAQTY * 100, 1) > 100 THEN 'PINK'   -- 부하율 100% 초과
             WHEN PLAN.APPYN = 'Y' THEN 'LIGHTGRAY'
             WHEN PLAN.APPYN = 'N' THEN 'LIGHTCYAN' 
        END AS BACKGROUND
    FROM PRDPLAN_M AS PLAN
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = PLAN.ITEMID
    LEFT JOIN MSTLINE
      ON MSTLINE.LINECD = PLAN.LINECD
    WHERE PLAN.PMONTH = $SMONTH
    ORDER BY PLAN.LINECD , MSTITEM.ITEMCD
    ;

    IF EXISTS (SELECT ITEMID FROM PRDPLAN_M WHERE PMONTH = $SMONTH AND APPYN = 'Y') THEN
      SELECT CONCAT('[', $SMONTH, '] 월 생산계획 확정됨') AS INFO;
    ELSE
      SELECT CONCAT('[', $SMONTH, '] 월 생산계획 저장됨') AS INFO;
    END IF;
  ELSE
    SET _$WORKHOURS_SMONTH = IFNULL((
                                        SELECT
                                          SUM(DAYTIME + NIGHTTIME + OVERTIME_DY + OVERTIME_NT) / 60
                                        FROM PRDWORKTIME
                                        WHERE LEFT(WORKDATE, 7) = $SMONTH
                                     ), 0);    

    SELECT
        RESULT.LINECD
      , IFNULL((SELECT MSTLINE.LINENM FROM MSTLINE WHERE MSTLINE.LINECD = RESULT.LINECD), '') AS LINENM   -- 2026-12-21
      , CAST(RESULT.ITEMID AS CHAR) AS ITEMID
      , RESULT.ITEMCD
      , RESULT.ITEMNM
      , RESULT.ITEMSPEC
      , RESULT.SALUP
      , RESULT.UPH
      , RESULT.COUNT_LINE
      , RESULT.WORKHOURS
      , RESULT.SUMQTY
      , RESULT.SAFEQTY
      , RESULT.CAPAQTY
      , RESULT.CAPAAMT
      , RESULT.ODRQTY
      , RESULT.ODRAMT
      , RESULT.PLANQTY
      , RESULT.PLANAMT
      , IF(RESULT.CAPAQTY = 0, 0, ROUND(RESULT.PLANQTY / RESULT.CAPAQTY * 100, 1)) AS LOADFACTOR -- 부하율 = 월생산계획수량 / 생산CAPA수량 * 100
      , IF(RESULT.UPH = 0, 0, ROUND(RESULT.PLANQTY / (RESULT.UPH * 20), 1)) AS WORKDAYS_EXPECTED  -- 생산계획수량을 만드는데 필요한 근무일수 = 월생산계획수량 / (UPH * 20 hours)
      , IF(RESULT.CAPAQTY <> 0 AND ROUND(RESULT.PLANQTY / RESULT.CAPAQTY * 100, 1) > 100, 'PINK', '') AS BACKGROUND   -- 부하율 100% 초과 줄 분홍
      , RESULT.SALODRDKEY_LIST
    FROM (
            SELECT
                -- 2026-12-21 기본 라우팅(사용 중)의 작업장 중 사용·조회 공장인 것, 사내 작업장 먼저 없으면 외주작업장
                (SELECT MSTLINE.LINECD
                   FROM MSTROUT_MATCH
                   INNER JOIN MSTROUT
                     ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
                    AND MSTROUT.USEYN = 'Y'
                   INNER JOIN MSTROUT_DETAIL
                     ON MSTROUT_DETAIL.ROUTCD = MSTROUT_MATCH.ROUTCD
                   INNER JOIN MSTLINE
                     ON MSTLINE.LINECD = MSTROUT_DETAIL.LINCD
                  WHERE MSTROUT_MATCH.ITEMID = SALODRD.ITEMID
                    AND MSTROUT_MATCH.BASEYN = 'Y'
                    AND MSTLINE.USEYN = 'Y'
                    AND MSTLINE.FACTORYCD = $FACTORYCD
                  ORDER BY IF(IFNULL(MSTLINE.OSCCUSTCD, '') = '', 0, 1), MSTLINE.LINECD
                  LIMIT 1) AS LINECD
              , SALODRD.ITEMID
              , MSTITEM.ITEMCD
              , MSTITEM.ITEMNM
              , MSTITEM.ITEMSPEC  
              , SALODRD.SALUP
              , IFNULL(ITEM_UPH.UPH, 0) AS UPH   -- 2026-11-30 생산기준정보 라인별 UPH 합계 (아래 ITEM_UPH)
              , IFNULL(ITEM_UPH.COUNT_LINE, 0) AS COUNT_LINE   -- 2026-12-10 UPH 를 더한 단독라인 수 (아래 ITEM_UPH)
              , _$WORKHOURS_SMONTH AS WORKHOURS
              , IFNULL(COMLOT_ITEM.SUMQTY, 0) AS SUMQTY
              , IFNULL(ITEM_FAC.SAFEQTY, 0) AS SAFEQTY
              , IFNULL(ITEM_UPH.UPH, 0) * _$WORKHOURS_SMONTH AS CAPAQTY
              , (IFNULL(ITEM_UPH.UPH, 0) * _$WORKHOURS_SMONTH) * SALODRD.SALUP AS CAPAAMT
              , SUM(SALODRD.SALQTY) AS ODRQTY
              , SUM(SALODRD.SALQTY) * SALODRD.SALUP AS ODRAMT
              , SUM(SALODRD.SALQTY) AS PLANQTY
              , SUM(SALODRD.SALQTY) * SALODRD.SALUP AS PLANAMT
              , GROUP_CONCAT(CONCAT(SALODRD.SALODRKEY, '_', LPAD(CAST(SALODRD.ODRSEQ AS CHAR), 3, '0')) ORDER BY SALODRD.SALODRKEY, SALODRD.ODRSEQ SEPARATOR '>') AS SALODRDKEY_LIST
            FROM SALODR
            INNER JOIN SALODRD
              ON SALODRD.SALODRKEY = SALODR.SALODRKEY
            INNER JOIN MSTITEM
              ON MSTITEM.ITEMID = SALODRD.ITEMID
            INNER JOIN MSTITEM_FACTORY AS ITEM_FAC
              ON ITEM_FAC.ITEMID = MSTITEM.ITEMID
            LEFT JOIN (
                        SELECT
                            COMLOT.ITEMID
                          , SUM(COMLOT.LOTQTY) AS SUMQTY
                        FROM COMLOT
                        WHERE COMLOT.WARECD = '04S200_N'  -- 제품창고
                          AND LOTQTY > 0
                        GROUP BY COMLOT.ITEMID
                      ) AS COMLOT_ITEM  -- 제품별 현재고
              ON COMLOT_ITEM.ITEMID = MSTITEM.ITEMID
            LEFT JOIN (
                        -- 2026-11-30 제품별 UPH = 라인(설비)별 UPH 의 합계
                        -- 2026-12-09 설비 UPH = 3600 / CT * (효율 / 100)  (예전: / (효율 / 100) 로 나눔)
                        --   조회월에 적용 중인 줄(SDT ≤ 월말, EDT 없음 또는 ≥ 월초) 중 설비마다 가장 최근 시작일 줄 1개
                        --   CT·EFFI 가 0 이하이거나 시작일이 빈 줄은 제외 (0 으로 나누기 방지, 시작일 없는 예전 수신 줄 제외)
                        -- 2026-12-10 단독라인(EFFI_BC = 'PP891100')만. 최신 기준 1줄을 고른 뒤 거름 (최신이 공용이면 예전 단독 줄이 있어도 제외)
                        --   생산라인수 = 여기서 UPH 를 더한 라인 수
                        SELECT
                            STD.ITEMID
                          , ROUND(SUM(3600 / STD.CT * (STD.EFFI / 100)), 0) AS UPH   -- 합계를 반올림해 소수점 없음 (CAPA 도 이 값으로)
                          , COUNT(DISTINCT STD.EQMCD) AS COUNT_LINE                   -- 2026-12-10 UPH 를 더한 단독라인 수
                        FROM MSTEQM_STD AS STD
                        INNER JOIN (
                                     SELECT
                                         MSTEQM_STD.ITEMID
                                       , MSTEQM_STD.EQMCD
                                       , MAX(MSTEQM_STD.SDT) AS SDT
                                     FROM MSTEQM_STD
                                     WHERE MSTEQM_STD.FACTORYCD = $FACTORYCD
                                       AND MSTEQM_STD.CT > 0
                                       AND MSTEQM_STD.EFFI > 0
                                       AND IFNULL(MSTEQM_STD.SDT, '') <> ''
                                       AND MSTEQM_STD.SDT <= CONCAT(LAST_DAY(CONCAT($SMONTH, '-01')), ' 23:59:59')
                                       AND (IFNULL(MSTEQM_STD.EDT, '') = '' OR MSTEQM_STD.EDT >= CONCAT($SMONTH, '-01'))
                                     GROUP BY MSTEQM_STD.ITEMID, MSTEQM_STD.EQMCD
                                   ) AS LAST_STD
                          ON LAST_STD.ITEMID = STD.ITEMID
                         AND LAST_STD.EQMCD = STD.EQMCD
                         AND LAST_STD.SDT = STD.SDT
                        WHERE STD.FACTORYCD = $FACTORYCD
                          AND STD.CT > 0
                          AND STD.EFFI > 0
                          AND STD.EFFI_BC = 'PP891100'   -- 2026-12-10 단독라인만 (공용라인 PP891200 제외)
                        GROUP BY STD.ITEMID
                      ) AS ITEM_UPH -- 제품별 UPH (생산기준정보)
              ON ITEM_UPH.ITEMID = SALODRD.ITEMID
            WHERE LEFT(SALODR.ODRDATE, 7) = $SMONTH
              AND ITEM_FAC.FACTORYCD = $FACTORYCD -- 수주품목이 2공장
              AND MSTITEM.ITEMCG = 'DM100100' -- 제품
              AND MSTITEM.ITEMSRC = 'DM160100' -- 제조
              -- 2026-12-21 작업장 조건(사용·조회 공장)은 위 LINECD 하위쿼리로 옮기고 외주작업장 제외는 뺌
            GROUP BY SALODRD.ITEMID
         ) AS RESULT
    WHERE RESULT.LINECD IS NOT NULL   -- 2026-12-21 기본 라우팅에 사용 중인 작업장이 없으면 제외 (예전 INNER JOIN 과 같음)
    ORDER BY RESULT.LINECD, RESULT.ITEMCD
    ;

    SELECT CONCAT('[', $SMONTH, '] 월 생산계획 저장필요') AS INFO;
  END IF;

-- ****************************************************************************
WHEN 'SAVE_MONTHPLAN' THEN  -- 월생산계획 저장

  IF $SMONTH = '' THEN
    CALL COMERR('년월을 선택하세요.');
    LEAVE PROC;
  END IF;

  WHILE LENGTH($ITEMID_LIST) > 0 DO
    CALL COMSPLIT($ITEMID_LIST, _$ITEMID);
    CALL COMSPLIT($LINECD_LIST, _$LINECD);
    CALL COMSPLIT($SALUP_LIST, _$SALUP);
    CALL COMSPLIT($UPH_LIST, _$UPH);
    CALL COMSPLIT($COUNTLINE_LIST, _$COUNT_LINE);
    CALL COMSPLIT($WORKHOURS_LIST, _$WORKHOURS);
    CALL COMSPLIT($SUMQTY_LIST, _$SUMQTY);
    CALL COMSPLIT($SAFEQTY_LIST, _$SAFEQTY);
    CALL COMSPLIT($CAPAQTY_LIST, _$CAPAQTY);
    CALL COMSPLIT($ODRQTY_LIST, _$ODRQTY);
    CALL COMSPLIT($PLANQTY_LIST, _$PLANQTY);
    CALL COMSPLIT($STOCKYN_LIST, _$STOCKYN);
    CALL COMSPLIT($SALODRDKEY_LIST_LIST, _$SALODRDKEY_LIST);

    IF (SELECT APPYN FROM PRDPLAN_M WHERE PMONTH = $SMONTH AND ITEMID = CAST(_$ITEMID AS INT)) = 'Y' THEN
      CALL COMERR(CONCAT('확정된 생산계획은 수정이 불가능합니다.'
                        , '\n- 계획월: ', $SMONTH
                        , '\n- 품목코드: ', (SELECT ITEMCD FROM MSTITEM WHERE ITEMID = CAST(_$ITEMID AS INT))
                        )
                 );
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT APPYN FROM PRDPLAN_M WHERE PMONTH = $SMONTH AND ITEMID = CAST(_$ITEMID AS INT))  THEN
      UPDATE PRDPLAN_M
      SET PLANQTY = CAST(_$PLANQTY AS DECIMAL(20, 8))
        , STOCKYN = _$STOCKYN
        , COUNT_LINE = CAST(_$COUNT_LINE AS DECIMAL(20, 8))   -- 2026-12-18 공용라인 선택 반영
        , UPH = CAST(_$UPH AS DECIMAL(20, 8))                 -- 2026-12-18
        , CAPAQTY = CAST(_$CAPAQTY AS DECIMAL(20, 8))         -- 2026-12-18
        , MTIME = CALLTIME()
        , MEMP = CALLEMP()
        , MPRG = CALLPRG()
      WHERE PMONTH = $SMONTH 
       AND ITEMID = CAST(_$ITEMID AS INT)
      ;
    ELSE
      INSERT INTO PRDPLAN_M(
          PMONTH
        , ITEMID
        , LINECD
        , SALUP
        , COUNT_LINE
        , UPH
        , WORKHOURS
        , SUMQTY
        , SAFEQTY
        , CAPAQTY
        , ODRQTY
        , PLANQTY
        , APPYN
        , STOCKYN
        , RTIME, REMP, RPRG)
      VALUES (
          $SMONTH
        , CAST(_$ITEMID AS INT)
        , _$LINECD
        , CAST(_$SALUP AS DECIMAL(20, 8))
        , CAST(_$COUNT_LINE AS DECIMAL(20, 8))
        , CAST(_$UPH AS DECIMAL(20, 8))
        , CAST(_$WORKHOURS AS DECIMAL(20, 8))
        , CAST(_$SUMQTY AS DECIMAL(20, 8))
        , CAST(_$SAFEQTY AS DECIMAL(20, 8))
        , CAST(_$CAPAQTY AS DECIMAL(20, 8))
        , CAST(_$ODRQTY AS DECIMAL(20, 8))
        , CAST(_$PLANQTY AS DECIMAL(20, 8))
        , 'N'
        , _$STOCKYN
        , CALLTIME(), CALLEMP(), CALLPRG()
      );

--       IF _$ITEMID = 374190 THEN
--         CALL COMERR(_$SALODRDKEY_LIST);
--         LEAVE PROC;
--       END IF;

      INSERT INTO PRDPLAN_M_SALODRD (
          PMONTH
        , SALODRKEY
        , ODRSEQ
        , CUSTCD
        , ITEMID
        , ITEMUNIT
        , SALQTY
        , SALUP
        , DLVDT
        , RTIME, REMP, RPRG)
      SELECT 
          $SMONTH
        , SALODRD.SALODRKEY
        , SALODRD.ODRSEQ
        , SALODR.CUSTCD
        , SALODRD.ITEMID
        , SALODRD.ITEMUNIT
        , SALODRD.SALQTY
        , SALODRD.SALUP
        , SALODRD.DLVDT
        , CALLTIME(), CALLEMP(), CALLPRG()
      FROM SALODRD
      INNER JOIN SALODR
        ON SALODR.SALODRKEY = SALODRD.SALODRKEY
      WHERE INSTR(_$SALODRDKEY_LIST, CONCAT(SALODRD.SALODRKEY, '_', LPAD(CAST(SALODRD.ODRSEQ AS CHAR), 3, '0'))) > 0
      ;
    END IF;
  END WHILE;

-- ****************************************************************************
WHEN 'DELETE_MONTHPLAN' THEN  -- 월생산계획 삭제

  IF $SMONTH = '' THEN
    CALL COMERR('년월을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT ITEMID FROM PRDPLAN_M WHERE PMONTH = $SMONTH AND APPYN = 'Y') THEN
    CALL COMERR(CONCAT('확정된 생산계획은 삭제할 수 없습니다.'
                      , '\n- 계획월: ', $SMONTH
                      )
               );
    LEAVE PROC;
  END IF;

  DELETE FROM PRDPLAN_M WHERE PMONTH = $SMONTH;
  DELETE FROM PRDPLAN_M_SALODRD WHERE PMONTH = $SMONTH;
-- ****************************************************************************
WHEN 'CONFIRM_MONTHPLAN' THEN  -- 월생산계획 확정

  IF $SMONTH = '' THEN
    CALL COMERR('년월을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT ITEMID FROM PRDPLAN_M WHERE PMONTH = $SMONTH) THEN
    CALL COMERR(CONCAT('저장된 월생산계획이 없습니다.'
                      , '\n- 계획월: ', $SMONTH
                      )
               );
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT ITEMID FROM PRDPLAN_M WHERE PMONTH = $SMONTH AND APPYN = 'Y') THEN
    CALL COMERR(CONCAT('이미 확정되었습니다.'
                      , '\n- 계획월: ', $SMONTH
                      )
               );
    LEAVE PROC;
  END IF;

  UPDATE PRDPLAN_M
  SET APPYN = 'Y'
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG()
  WHERE PMONTH = $SMONTH
  ;

-- ****************************************************************************
WHEN 'CANCEL_CONFIRM_MONTHPLAN' THEN  -- 월생산계획 확정취소

  IF $SMONTH = '' THEN
    CALL COMERR('년월을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT ITEMID FROM PRDPLAN_M WHERE PMONTH = $SMONTH) THEN
    CALL COMERR(CONCAT('저장된 월생산계획이 없습니다.'
                      , '\n- 계획월: ', $SMONTH
                      )
               );
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT ITEMID FROM PRDPLAN_M WHERE PMONTH = $SMONTH AND APPYN = 'Y') THEN
    CALL COMERR(CONCAT('확정된 월생산계획이 없습니다.'
                      , '\n- 계획월: ', $SMONTH
                      )
               );
    LEAVE PROC;
  END IF;

  -- 주간계획에 등록된 월생산계획은 확정취소 안되도록 제한필요 
  IF EXISTS (SELECT PDATE FROM PRDPLAN_W WHERE PMONTH = $SMONTH) THEN
    CALL COMERR(CONCAT('주간 생산계획이 생성되어 확정취소할 수 없습니다.'
                      , '\n- 계획월: ', $SMONTH
                      )
               );
    LEAVE PROC;
  END IF;

  UPDATE PRDPLAN_M
  SET APPYN = 'N'
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG()
  WHERE PMONTH = $SMONTH
  ;
-- ****************************************************************************
END CASE; END