CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.EQM1001_S06(
-- *****************************************************************************
-- Comment: 정기점검 계획·완료 현황
--          계획 = 정기점검 주기관리(CHKPLANEQM_YEARPLAN, CHKTP 02) 월별 점검자 배정 설비
--          완료 = 계획 중 정기점검 실적(CHKRSTEQM, CHKTP 02)이 연결된 설비 (배정 없는 달 실적은 가까운 미실시 배정 월로 연결, EQM1001_R03 월별 출력과 같은 기준)
-- Create: 	2026-12-07  	생성 			한성수
-- *****************************************************************************
  IN $SYEAR          VARCHAR(50),
  IN $LINECD         VARCHAR(20),
  IN $EQMTP          VARCHAR(20),
  IN $EQMGROUP1      VARCHAR(20),
  IN $FANO           VARCHAR(20),
  IN $EMPCD          VARCHAR(20),
  IN $MM             VARCHAR(20),
  IN $SEL_LINECD     VARCHAR(20),
  IN $SEL_EQMTP      VARCHAR(20),
  IN $SEL_EQMGROUP1  VARCHAR(20),

-- *****************************************************************************
  IN $CALLTYPE       VARCHAR(50),
  IN $KEYWORD        VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  IF IFNULL($SYEAR, '') = '' THEN
    CALL COMERR('조회년도를 지정해주세요.');
    LEAVE PROC;
  END IF;

  SET $LINECD = IFNULL($LINECD, '');
  SET $EQMTP = IFNULL($EQMTP, '');
  SET $EQMGROUP1 = IFNULL($EQMGROUP1, '');
  SET $FANO = IFNULL($FANO, '');
  SET $EMPCD = IFNULL($EMPCD, '');
  SET $MM = IFNULL($MM, '');

  CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'LIST_MONTH' THEN -- 월별 계획·완료 대수

    SELECT IFNULL(CONCAT(MONTH_NO.MM, '월'), '합계') AS MMNM,
           IFNULL(MONTH_NO.MM, '') AS MM,
           COUNT(PLAN_ROW.EQMCD) AS PLANCNT,
           COUNT(PLAN_ROW.CHKINFO) AS DONECNT,
           COUNT(PLAN_ROW.EQMCD) - COUNT(PLAN_ROW.CHKINFO) AS UNDONECNT,
           IF(COUNT(PLAN_ROW.EQMCD) = 0, '', CONCAT(ROUND(COUNT(PLAN_ROW.CHKINFO) * 100 / COUNT(PLAN_ROW.EQMCD)), '%')) AS DONERATE,
           IF(MONTH_NO.MM IS NULL, '#EEEEEE', '') AS BACKGROUND
    FROM (SELECT 1 AS MM UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
          UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12) MONTH_NO
    LEFT JOIN (
      -- ② 설비·계획 월 1행 + ③에서 그 계획 월로 연결된 첫 점검 (점검일|점검자)
      SELECT EQM_YEAR.Y_EQMCD AS EQMCD,
             PLAN_NO.PM,
             ELT(PLAN_NO.PM, EQM_YEAR.MONTH_01, EQM_YEAR.MONTH_02, EQM_YEAR.MONTH_03, EQM_YEAR.MONTH_04, EQM_YEAR.MONTH_05, EQM_YEAR.MONTH_06,
                             EQM_YEAR.MONTH_07, EQM_YEAR.MONTH_08, EQM_YEAR.MONTH_09, EQM_YEAR.MONTH_10, EQM_YEAR.MONTH_11, EQM_YEAR.MONTH_12) AS PLANEMP,
             MIN(RST.R_INFO) AS CHKINFO
      FROM (
        -- ① 설비별 연간 계획 1행: MMSTAT = 1~12월 한 글자씩 0 계획 없음 / 1 계획·미실시 / 2 계획·실시 (예: 010200000100)
        SELECT PLAN.EQMCD AS Y_EQMCD,
               PLAN.MONTH_01, PLAN.MONTH_02, PLAN.MONTH_03, PLAN.MONTH_04, PLAN.MONTH_05, PLAN.MONTH_06,
               PLAN.MONTH_07, PLAN.MONTH_08, PLAN.MONTH_09, PLAN.MONTH_10, PLAN.MONTH_11, PLAN.MONTH_12,
               CONCAT(IF(IFNULL(PLAN.MONTH_01, '') = '', '0', IF(FIND_IN_SET(1, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_02, '') = '', '0', IF(FIND_IN_SET(2, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_03, '') = '', '0', IF(FIND_IN_SET(3, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_04, '') = '', '0', IF(FIND_IN_SET(4, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_05, '') = '', '0', IF(FIND_IN_SET(5, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_06, '') = '', '0', IF(FIND_IN_SET(6, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_07, '') = '', '0', IF(FIND_IN_SET(7, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_08, '') = '', '0', IF(FIND_IN_SET(8, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_09, '') = '', '0', IF(FIND_IN_SET(9, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_10, '') = '', '0', IF(FIND_IN_SET(10, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_11, '') = '', '0', IF(FIND_IN_SET(11, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_12, '') = '', '0', IF(FIND_IN_SET(12, RST_MM.MMLIST), '2', '1'))) AS MMSTAT
        FROM CHKPLANEQM_YEARPLAN PLAN
        INNER JOIN MSTEQM
          ON MSTEQM.FANO = PLAN.EQMCD
        -- 설비별 점검한 달 목록 (예: 4,8,11)
        LEFT JOIN (
          SELECT EQMCD AS M_EQMCD,
                 GROUP_CONCAT(MONTH(BASEDATE)) AS MMLIST
          FROM CHKRSTEQM
          WHERE CHKTP = '02'
            AND BASEDATE LIKE CONCAT($SYEAR, '-%')
          GROUP BY EQMCD
        ) RST_MM
          ON RST_MM.M_EQMCD = PLAN.EQMCD
        WHERE PLAN.YEAR = $SYEAR
          AND PLAN.CHKTP = '02'
          AND MSTEQM.USEYN = 'Y'
          AND MSTEQM.FACTORYCD = '07'
          AND ($LINECD = '' OR MSTEQM.LINECD = $LINECD)
          AND ($EQMTP = '' OR MSTEQM.EQMTP = $EQMTP)
          AND ($EQMGROUP1 = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
          AND (MSTEQM.FANO LIKE CONCAT('%', $FANO, '%') OR MSTEQM.EQMNM LIKE CONCAT('%', $FANO, '%'))
        GROUP BY PLAN.EQMCD
      ) EQM_YEAR
      INNER JOIN (SELECT 1 AS PM UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
                 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12) PLAN_NO
        ON SUBSTRING(EQM_YEAR.MMSTAT, PLAN_NO.PM, 1) <> '0'
      -- ③ 설비·달별 첫 점검 (점검일|점검자) 연결: 계획 월에 한 점검, 또는 미실시 계획 월이면 다음 미실시 계획 월 전까지 계획 없는 달에 한 점검 (첫 미실시 계획 월은 1월부터)
      LEFT JOIN (
        SELECT EQMCD AS R_EQMCD,
               MONTH(BASEDATE) AS R_MM,
               MIN(CONCAT(BASEDATE, '|', EMPCD)) AS R_INFO
        FROM CHKRSTEQM
        WHERE CHKTP = '02'
          AND BASEDATE LIKE CONCAT($SYEAR, '-%')
        GROUP BY EQMCD,
                 MONTH(BASEDATE)
      ) RST
        ON RST.R_EQMCD = EQM_YEAR.Y_EQMCD
       AND (   RST.R_MM = PLAN_NO.PM
            OR (    SUBSTRING(EQM_YEAR.MMSTAT, PLAN_NO.PM, 1) = '1'
                AND SUBSTRING(EQM_YEAR.MMSTAT, RST.R_MM, 1) = '0'
                AND RST.R_MM BETWEEN IF(LOCATE('1', EQM_YEAR.MMSTAT) = PLAN_NO.PM, 1, PLAN_NO.PM)
                                 AND IF(LOCATE('1', EQM_YEAR.MMSTAT, PLAN_NO.PM + 1) = 0, 12, LOCATE('1', EQM_YEAR.MMSTAT, PLAN_NO.PM + 1) - 1)
               )
           )
      GROUP BY EQM_YEAR.Y_EQMCD,
               PLAN_NO.PM
    ) PLAN_ROW
      ON PLAN_ROW.PM = MONTH_NO.MM
     -- 점검자 (계획 점검자 또는 연결 점검 점검자)
     AND ($EMPCD = '' OR PLAN_ROW.PLANEMP = $EMPCD OR SUBSTRING_INDEX(PLAN_ROW.CHKINFO, '|', -1) = $EMPCD)
    GROUP BY MONTH_NO.MM WITH ROLLUP;

-- *****************************************************************************

  WHEN 'LIST_LINE' THEN -- 선택 월(비어 있으면 연간) 라인별 계획·완료 대수

    SELECT PLAN_ROW.LINECD,
           PLAN_ROW.EQMTP,
           PLAN_ROW.EQMGROUP1,
           COALESCE(NULLIF(GPCD('FM113', PLAN_ROW.EQMGROUP1), ''), PLAN_ROW.EQMGROUP1) AS EQMGROUP1NM,
           COUNT(*) AS PLANCNT,
           COUNT(PLAN_ROW.CHKINFO) AS DONECNT,
           COUNT(*) - COUNT(PLAN_ROW.CHKINFO) AS UNDONECNT,
           CONCAT(ROUND(COUNT(PLAN_ROW.CHKINFO) * 100 / COUNT(*)), '%') AS DONERATE
    FROM (
      -- ② 설비·계획 월 1행 + ③에서 그 계획 월로 연결된 첫 점검 (점검일|점검자)
      SELECT EQM_YEAR.Y_LINECD AS LINECD,
             EQM_YEAR.Y_EQMTP AS EQMTP,
             EQM_YEAR.Y_EQMGROUP1 AS EQMGROUP1,
             ELT(PLAN_NO.PM, EQM_YEAR.MONTH_01, EQM_YEAR.MONTH_02, EQM_YEAR.MONTH_03, EQM_YEAR.MONTH_04, EQM_YEAR.MONTH_05, EQM_YEAR.MONTH_06,
                             EQM_YEAR.MONTH_07, EQM_YEAR.MONTH_08, EQM_YEAR.MONTH_09, EQM_YEAR.MONTH_10, EQM_YEAR.MONTH_11, EQM_YEAR.MONTH_12) AS PLANEMP,
             MIN(RST.R_INFO) AS CHKINFO
      FROM (
        -- ① 설비별 연간 계획 1행: MMSTAT = 1~12월 한 글자씩 0 계획 없음 / 1 계획·미실시 / 2 계획·실시 (예: 010200000100)
        SELECT PLAN.EQMCD AS Y_EQMCD,
               IFNULL(MSTEQM.LINECD, '') AS Y_LINECD,
               IFNULL(MSTEQM.EQMTP, '') AS Y_EQMTP,
               IFNULL(MSTEQM.EQMGROUP1, '') AS Y_EQMGROUP1,
               PLAN.MONTH_01, PLAN.MONTH_02, PLAN.MONTH_03, PLAN.MONTH_04, PLAN.MONTH_05, PLAN.MONTH_06,
               PLAN.MONTH_07, PLAN.MONTH_08, PLAN.MONTH_09, PLAN.MONTH_10, PLAN.MONTH_11, PLAN.MONTH_12,
               CONCAT(IF(IFNULL(PLAN.MONTH_01, '') = '', '0', IF(FIND_IN_SET(1, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_02, '') = '', '0', IF(FIND_IN_SET(2, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_03, '') = '', '0', IF(FIND_IN_SET(3, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_04, '') = '', '0', IF(FIND_IN_SET(4, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_05, '') = '', '0', IF(FIND_IN_SET(5, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_06, '') = '', '0', IF(FIND_IN_SET(6, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_07, '') = '', '0', IF(FIND_IN_SET(7, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_08, '') = '', '0', IF(FIND_IN_SET(8, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_09, '') = '', '0', IF(FIND_IN_SET(9, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_10, '') = '', '0', IF(FIND_IN_SET(10, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_11, '') = '', '0', IF(FIND_IN_SET(11, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_12, '') = '', '0', IF(FIND_IN_SET(12, RST_MM.MMLIST), '2', '1'))) AS MMSTAT
        FROM CHKPLANEQM_YEARPLAN PLAN
        INNER JOIN MSTEQM
          ON MSTEQM.FANO = PLAN.EQMCD
        -- 설비별 점검한 달 목록 (예: 4,8,11)
        LEFT JOIN (
          SELECT EQMCD AS M_EQMCD,
                 GROUP_CONCAT(MONTH(BASEDATE)) AS MMLIST
          FROM CHKRSTEQM
          WHERE CHKTP = '02'
            AND BASEDATE LIKE CONCAT($SYEAR, '-%')
          GROUP BY EQMCD
        ) RST_MM
          ON RST_MM.M_EQMCD = PLAN.EQMCD
        WHERE PLAN.YEAR = $SYEAR
          AND PLAN.CHKTP = '02'
          AND MSTEQM.USEYN = 'Y'
          AND MSTEQM.FACTORYCD = '07'
          AND ($LINECD = '' OR MSTEQM.LINECD = $LINECD)
          AND ($EQMTP = '' OR MSTEQM.EQMTP = $EQMTP)
          AND ($EQMGROUP1 = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
          AND (MSTEQM.FANO LIKE CONCAT('%', $FANO, '%') OR MSTEQM.EQMNM LIKE CONCAT('%', $FANO, '%'))
        GROUP BY PLAN.EQMCD
      ) EQM_YEAR
      INNER JOIN (SELECT 1 AS PM UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
                 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12) PLAN_NO
        ON SUBSTRING(EQM_YEAR.MMSTAT, PLAN_NO.PM, 1) <> '0'
      -- ③ 설비·달별 첫 점검 (점검일|점검자) 연결: 계획 월에 한 점검, 또는 미실시 계획 월이면 다음 미실시 계획 월 전까지 계획 없는 달에 한 점검 (첫 미실시 계획 월은 1월부터)
      LEFT JOIN (
        SELECT EQMCD AS R_EQMCD,
               MONTH(BASEDATE) AS R_MM,
               MIN(CONCAT(BASEDATE, '|', EMPCD)) AS R_INFO
        FROM CHKRSTEQM
        WHERE CHKTP = '02'
          AND BASEDATE LIKE CONCAT($SYEAR, '-%')
        GROUP BY EQMCD,
                 MONTH(BASEDATE)
      ) RST
        ON RST.R_EQMCD = EQM_YEAR.Y_EQMCD
       AND (   RST.R_MM = PLAN_NO.PM
            OR (    SUBSTRING(EQM_YEAR.MMSTAT, PLAN_NO.PM, 1) = '1'
                AND SUBSTRING(EQM_YEAR.MMSTAT, RST.R_MM, 1) = '0'
                AND RST.R_MM BETWEEN IF(LOCATE('1', EQM_YEAR.MMSTAT) = PLAN_NO.PM, 1, PLAN_NO.PM)
                                 AND IF(LOCATE('1', EQM_YEAR.MMSTAT, PLAN_NO.PM + 1) = 0, 12, LOCATE('1', EQM_YEAR.MMSTAT, PLAN_NO.PM + 1) - 1)
               )
           )
      WHERE ($MM = '' OR PLAN_NO.PM = $MM)
      GROUP BY EQM_YEAR.Y_EQMCD,
               PLAN_NO.PM
    ) PLAN_ROW
    -- 점검자 (계획 점검자 또는 연결 점검 점검자)
    WHERE ($EMPCD = '' OR PLAN_ROW.PLANEMP = $EMPCD OR SUBSTRING_INDEX(PLAN_ROW.CHKINFO, '|', -1) = $EMPCD)
    GROUP BY PLAN_ROW.LINECD,
             PLAN_ROW.EQMTP,
             PLAN_ROW.EQMGROUP1
    ORDER BY PLAN_ROW.LINECD,
             PLAN_ROW.EQMTP,
             PLAN_ROW.EQMGROUP1;

-- *****************************************************************************

  WHEN 'LIST_EQM' THEN -- 선택 월·라인 설비 목록

    SELECT PLAN_ROW.EQMCD,
           PLAN_ROW.EQMNM,
           COALESCE(NULLIF(GPCD('FM110', PLAN_ROW.EQMGRADE), ''), PLAN_ROW.EQMGRADE, '') AS EQMGRADENM,
           COALESCE(PLAN_EMP.EMPNM, PLAN_ROW.PLANEMP) AS PLANEMPNM,
           CONCAT($SYEAR, '-', LPAD(PLAN_ROW.PM, 2, '0')) AS PLANDATE,
           IFNULL(SUBSTRING_INDEX(PLAN_ROW.CHKINFO, '|', 1), '') AS CHKDATE,
           COALESCE(RST_EMP.EMPNM, SUBSTRING_INDEX(PLAN_ROW.CHKINFO, '|', -1), '') AS RSTEMPNM,
           IF(PLAN_ROW.CHKINFO IS NULL, '미완료', '완료') AS STATUSNM
    FROM (
      -- ② 설비·계획 월 1행 + ③에서 그 계획 월로 연결된 첫 점검 (점검일|점검자)
      SELECT EQM_YEAR.Y_EQMCD AS EQMCD,
             EQM_YEAR.Y_EQMNM AS EQMNM,
             EQM_YEAR.Y_EQMGRADE AS EQMGRADE,
             PLAN_NO.PM,
             ELT(PLAN_NO.PM, EQM_YEAR.MONTH_01, EQM_YEAR.MONTH_02, EQM_YEAR.MONTH_03, EQM_YEAR.MONTH_04, EQM_YEAR.MONTH_05, EQM_YEAR.MONTH_06,
                             EQM_YEAR.MONTH_07, EQM_YEAR.MONTH_08, EQM_YEAR.MONTH_09, EQM_YEAR.MONTH_10, EQM_YEAR.MONTH_11, EQM_YEAR.MONTH_12) AS PLANEMP,
             MIN(RST.R_INFO) AS CHKINFO
      FROM (
        -- ① 설비별 연간 계획 1행: MMSTAT = 1~12월 한 글자씩 0 계획 없음 / 1 계획·미실시 / 2 계획·실시 (예: 010200000100)
        SELECT PLAN.EQMCD AS Y_EQMCD,
               MSTEQM.EQMNM AS Y_EQMNM,
               MSTEQM.EQMGRADE AS Y_EQMGRADE,
               PLAN.MONTH_01, PLAN.MONTH_02, PLAN.MONTH_03, PLAN.MONTH_04, PLAN.MONTH_05, PLAN.MONTH_06,
               PLAN.MONTH_07, PLAN.MONTH_08, PLAN.MONTH_09, PLAN.MONTH_10, PLAN.MONTH_11, PLAN.MONTH_12,
               CONCAT(IF(IFNULL(PLAN.MONTH_01, '') = '', '0', IF(FIND_IN_SET(1, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_02, '') = '', '0', IF(FIND_IN_SET(2, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_03, '') = '', '0', IF(FIND_IN_SET(3, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_04, '') = '', '0', IF(FIND_IN_SET(4, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_05, '') = '', '0', IF(FIND_IN_SET(5, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_06, '') = '', '0', IF(FIND_IN_SET(6, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_07, '') = '', '0', IF(FIND_IN_SET(7, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_08, '') = '', '0', IF(FIND_IN_SET(8, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_09, '') = '', '0', IF(FIND_IN_SET(9, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_10, '') = '', '0', IF(FIND_IN_SET(10, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_11, '') = '', '0', IF(FIND_IN_SET(11, RST_MM.MMLIST), '2', '1')),
                      IF(IFNULL(PLAN.MONTH_12, '') = '', '0', IF(FIND_IN_SET(12, RST_MM.MMLIST), '2', '1'))) AS MMSTAT
        FROM CHKPLANEQM_YEARPLAN PLAN
        INNER JOIN MSTEQM
          ON MSTEQM.FANO = PLAN.EQMCD
        -- 설비별 점검한 달 목록 (예: 4,8,11)
        LEFT JOIN (
          SELECT EQMCD AS M_EQMCD,
                 GROUP_CONCAT(MONTH(BASEDATE)) AS MMLIST
          FROM CHKRSTEQM
          WHERE CHKTP = '02'
            AND BASEDATE LIKE CONCAT($SYEAR, '-%')
          GROUP BY EQMCD
        ) RST_MM
          ON RST_MM.M_EQMCD = PLAN.EQMCD
        WHERE PLAN.YEAR = $SYEAR
          AND PLAN.CHKTP = '02'
          AND MSTEQM.USEYN = 'Y'
          AND MSTEQM.FACTORYCD = '07'
          AND ($LINECD = '' OR MSTEQM.LINECD = $LINECD)
          AND ($EQMTP = '' OR MSTEQM.EQMTP = $EQMTP)
          AND ($EQMGROUP1 = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
          AND (MSTEQM.FANO LIKE CONCAT('%', $FANO, '%') OR MSTEQM.EQMNM LIKE CONCAT('%', $FANO, '%'))
          -- 선택 라인
          AND IFNULL(MSTEQM.LINECD, '') = IFNULL($SEL_LINECD, '')
          AND IFNULL(MSTEQM.EQMTP, '') = IFNULL($SEL_EQMTP, '')
          AND IFNULL(MSTEQM.EQMGROUP1, '') = IFNULL($SEL_EQMGROUP1, '')
        GROUP BY PLAN.EQMCD
      ) EQM_YEAR
      INNER JOIN (SELECT 1 AS PM UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6
                 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12) PLAN_NO
        ON SUBSTRING(EQM_YEAR.MMSTAT, PLAN_NO.PM, 1) <> '0'
      -- ③ 설비·달별 첫 점검 (점검일|점검자) 연결: 계획 월에 한 점검, 또는 미실시 계획 월이면 다음 미실시 계획 월 전까지 계획 없는 달에 한 점검 (첫 미실시 계획 월은 1월부터)
      LEFT JOIN (
        SELECT EQMCD AS R_EQMCD,
               MONTH(BASEDATE) AS R_MM,
               MIN(CONCAT(BASEDATE, '|', EMPCD)) AS R_INFO
        FROM CHKRSTEQM
        WHERE CHKTP = '02'
          AND BASEDATE LIKE CONCAT($SYEAR, '-%')
        GROUP BY EQMCD,
                 MONTH(BASEDATE)
      ) RST
        ON RST.R_EQMCD = EQM_YEAR.Y_EQMCD
       AND (   RST.R_MM = PLAN_NO.PM
            OR (    SUBSTRING(EQM_YEAR.MMSTAT, PLAN_NO.PM, 1) = '1'
                AND SUBSTRING(EQM_YEAR.MMSTAT, RST.R_MM, 1) = '0'
                AND RST.R_MM BETWEEN IF(LOCATE('1', EQM_YEAR.MMSTAT) = PLAN_NO.PM, 1, PLAN_NO.PM)
                                 AND IF(LOCATE('1', EQM_YEAR.MMSTAT, PLAN_NO.PM + 1) = 0, 12, LOCATE('1', EQM_YEAR.MMSTAT, PLAN_NO.PM + 1) - 1)
               )
           )
      WHERE ($MM = '' OR PLAN_NO.PM = $MM)
      GROUP BY EQM_YEAR.Y_EQMCD,
               PLAN_NO.PM
    ) PLAN_ROW
    LEFT JOIN MSTEMP PLAN_EMP
      ON PLAN_EMP.EMPCD = PLAN_ROW.PLANEMP
    LEFT JOIN MSTEMP RST_EMP
      ON RST_EMP.EMPCD = SUBSTRING_INDEX(PLAN_ROW.CHKINFO, '|', -1)
    -- 점검자 (계획 점검자 또는 연결 점검 점검자)
    WHERE ($EMPCD = '' OR PLAN_ROW.PLANEMP = $EMPCD OR SUBSTRING_INDEX(PLAN_ROW.CHKINFO, '|', -1) = $EMPCD)
    ORDER BY PLAN_ROW.PM,
             PLAN_ROW.EQMCD;

-- *****************************************************************************
  END CASE;

END