CREATE DEFINER=`root`@`%`
PROCEDURE `MES_SNS2`.`EQM1001_S03`(
-- *****************************************************************************
-- Comment: 설비 비가동 조회
-- Create: 	2026-11-26  	생성 			한성수
-- Modify: 	2026-11-27 					한성수	설비 수리 이력 조회(LIST_EQMREP) 추가 및 EQM1001_S05 연동
-- 			2026-12-04 					한성수	수리 이력(LIST_EQMREP) 설비 조회 호출 수리 기준으로 변경
-- 			2026-12-07 					한성수	년 설비고장율 현황(EQM1001_R06) 막대 연동 - 수리 이력 호출건수 기준 조회($R06YN), 비가동 이력 근무 중 비가동(분) 추가
-- *****************************************************************************
  IN $SDATE             VARCHAR(10),   -- 비가동일자 시작 (수리 이력은 수리시작일 시작)
  IN $EDATE             VARCHAR(10),   -- 비가동일자 종료 (수리 이력은 수리시작일 종료)
  IN $LINECD            VARCHAR(10),   -- 작업장
  IN $PRCCD             VARCHAR(10),   -- 공정
  IN $EQMCD             VARCHAR(20),   -- 라인
  IN $NONGROUPCD1       VARCHAR(10),   -- 비가동 대분류
  IN $EQMTP             VARCHAR(10),   -- 공정(설비구분, 수리 이력)
  IN $EQMGROUP1         VARCHAR(10),   -- 라인(설비대분류, 수리 이력)
  IN $FANO              VARCHAR(50),   -- 설비번호 (수리 이력, 비우면 라인 전체)
  IN $R06YN             VARCHAR(1),    -- 년 설비고장율 현황(EQM1001_R06) 호출건수 기준 수리 이력 조회 (Y)

-- *****************************************************************************
  IN $CALLTYPE          VARCHAR(50),
  IN $KEYWORD           VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$NEXTDATE    VARCHAR(10);    -- 수리 이력 수리시작일 종료 다음 날

-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'LIST_RSTNON' THEN -- 비가동 이력 조회

    SELECT PRDRSTNON.PRDNONKEY,
           LEFT(PRDRSTNON.NONSTIME, 10) AS NONDATE,
           MSTLINE.LINENM,
           IFNULL(MSTPRC.PRCNM, MSTLINE_EQM.PRCCD) AS PRCNM,
           MSTLINE_EQM.EQMNM,
           IFNULL(MSTNON.NONGROUPCD1, '') AS NONGROUPCD1,
           IFNULL(MSTNON.NONNM, PRDRSTNON.NONCD) AS NONNM,
           IFNULL(MSTNON.BADYN, '') AS BADYN,
           LEFT(PRDRSTNON.NONSTIME, 16) AS NONSTIME,
           LEFT(PRDRSTNON.NONETIME, 16) AS NONETIME,
           IF(PRDRSTNON.NONETIME = '', 0, TIMESTAMPDIFF(MINUTE, PRDRSTNON.NONSTIME, PRDRSTNON.NONETIME)) AS NONTIME,
           IFNULL(SHIFT_NON.SHIFTNONTIME, 0) AS SHIFTNONTIME,
           PRDRSTNON.PROBLEM,
           PRDRSTNON.SOLUTION,
           PRDRSTNON.REMARK,
           GPCD('EMPCD', PRDRSTNON.REMP) AS EMPNM
    FROM PRDRSTNON
    INNER JOIN MSTLINE
      ON MSTLINE.LINECD = PRDRSTNON.LINECD
    INNER JOIN MSTLINE_EQM
      ON MSTLINE_EQM.EQMCD = PRDRSTNON.EQMCD
    LEFT JOIN MSTPRC
      ON MSTPRC.PRCCD = MSTLINE_EQM.PRCCD
    LEFT JOIN MSTNON
      ON MSTNON.LINECD = PRDRSTNON.LINECD
     AND MSTNON.NONCD = PRDRSTNON.NONCD
    LEFT JOIN (
      -- 근무 중 비가동(분): 종료된 비가동이 조회기간 근무일 근무조와 겹치는 분 합계
      SELECT PRDRSTNON.PRDNONKEY,
             SUM(TIMESTAMPDIFF(MINUTE, GREATEST(PRDRSTNON.NONSTIME, SHIFT.STIME), LEAST(PRDRSTNON.NONETIME, SHIFT.ETIME))) AS SHIFTNONTIME
      FROM PRDRSTNON
      INNER JOIN (
        -- 조회기간 근무일별 주간/야간 근무조 (PP161 2공장, 야간은 종료가 시작보다 이르면 익일) - 년 설비고장율 현황(EQM1001_R06)과 같은 기준
        SELECT CONCAT(WORKDAY.WORKDATE, ' ', COMTYPE.REF01, ':00') AS STIME,
               CONCAT(IF(COMTYPE.REF02 <= COMTYPE.REF01, DATE_FORMAT(DATE_ADD(WORKDAY.WORKDATE, INTERVAL 1 DAY), '%Y-%m-%d'), WORKDAY.WORKDATE), ' ', COMTYPE.REF02, ':00') AS ETIME
        FROM (
          SELECT DATE_FORMAT(DATE_ADD($SDATE, INTERVAL NUM1.N + NUM2.N * 10 + NUM3.N * 100 DAY), '%Y-%m-%d') AS WORKDATE
          FROM (SELECT 0 AS N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
                UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS NUM1
          CROSS JOIN (SELECT 0 AS N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
                UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS NUM2
          CROSS JOIN (SELECT 0 AS N UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
                UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9) AS NUM3  -- 조회기간 최대 1000일
        ) AS WORKDAY
        INNER JOIN COMTYPE
          ON COMTYPE.GPCD = 'PP161'
         AND COMTYPE.USEYN = 'Y'
         AND COMTYPE.REF05 = '07'
        WHERE WORKDAY.WORKDATE <= $EDATE
      ) AS SHIFT
        ON SHIFT.STIME < PRDRSTNON.NONETIME
       AND SHIFT.ETIME > PRDRSTNON.NONSTIME
      WHERE PRDRSTNON.NONETIME <> ''
        AND PRDRSTNON.NONETIME > $SDATE  -- 조회기간 전에 끝난 비가동 제외
      GROUP BY PRDRSTNON.PRDNONKEY
    ) AS SHIFT_NON
      ON SHIFT_NON.PRDNONKEY = PRDRSTNON.PRDNONKEY
    WHERE MSTLINE.FACTORYCD = '07'
      AND (LEFT(PRDRSTNON.NONSTIME, 10) BETWEEN $SDATE AND $EDATE OR SHIFT_NON.PRDNONKEY IS NOT NULL)  -- 조회기간에 시작했거나 조회기간 근무조에 걸친 비가동
      AND ($LINECD = '' OR PRDRSTNON.LINECD = $LINECD)
      AND ($PRCCD = '' OR MSTLINE_EQM.PRCCD = $PRCCD)
      AND ($EQMCD = '' OR PRDRSTNON.EQMCD = $EQMCD)
      AND ($NONGROUPCD1 = '' OR MSTNON.NONGROUPCD1 = $NONGROUPCD1)
    ORDER BY PRDRSTNON.NONSTIME;

-- *****************************************************************************

  WHEN 'LIST_EQMREP' THEN -- 설비 수리 이력 (호출 수리, 설비번호 있으면 그 설비만 - 설비고장율 현황 막대와 같은 기준, R06 기준이면 설비 수리 전체)

    IF IFNULL($SDATE, '') NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' OR IFNULL($EDATE, '') NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN
      CALL COMERR('조회기간을 선택하세요.');
      LEAVE PROC;
    END IF;

    SET _$NEXTDATE = DATE_FORMAT(DATE_ADD($EDATE, INTERVAL 1 DAY), '%Y-%m-%d');

    -- 설비고장율 현황과 같은 기준: 선택 라인 2공장 사용 설비의 수리종료된 설비 수리, 수리시작일이 조회기간 안
    -- 년 설비고장율 현황(EQM1001_R06) 호출건수 기준: 수리시작일이 조회기간 안인 설비 수리 전체 (직접 수리·수리중 포함)
    SELECT MSTEQM.LINECD,
           MSTEQM.EQMTP,
           MSTEQM.EQMGROUP1,
           EQMREP.EQMCD,
           MSTEQM.EQMNM,
           IF(EQMREP.EQMCALLKEY = '', '직접 수리', '호출') AS REPGUBUN,
           LEFT(EQMREP.REPSTIME, 16) AS REPSTIME,
           LEFT(EQMREP.REPETIME, 16) AS REPETIME,
           IF(EQMREP.REPETIME >= EQMREP.REPSTIME, TIMESTAMPDIFF(MINUTE, EQMREP.REPSTIME, EQMREP.REPETIME), NULL) AS REPMIN,  -- 수리중·잘못된 시간은 빈값
           EQMREP.WORKTP,
           EQMREP.FAILTP,
           EQMREP.FAILPART,
           EQMREP.MALFUNCTION,
           EQMREP.HANDLE
    FROM EQMREP
    INNER JOIN MSTEQM
      ON MSTEQM.FANO = EQMREP.EQMCD
    WHERE ($LINECD = '' OR MSTEQM.LINECD = $LINECD)
      AND ($EQMTP = '' OR MSTEQM.EQMTP = $EQMTP)
      AND ($EQMGROUP1 = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
      AND EQMREP.EQMREPTP = 'EQM01'
      AND ($FANO = '' OR EQMREP.EQMCD = $FANO)
      AND ($R06YN = 'Y'
           OR (    MSTEQM.FACTORYCD = '07'
               AND MSTEQM.USEYN = 'Y'
               AND EQMREP.EQMCALLKEY <> ''  -- 호출로 시작된 수리
               AND EQMREP.REPETIME <> ''
               AND EQMREP.REPETIME >= EQMREP.REPSTIME))
      AND EQMREP.REPSTIME >= $SDATE
      AND EQMREP.REPSTIME < _$NEXTDATE
    ORDER BY EQMREP.REPSTIME, EQMREP.EQMREPKEY;

-- *****************************************************************************
END CASE;

END
