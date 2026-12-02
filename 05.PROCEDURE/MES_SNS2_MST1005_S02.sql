CREATE DEFINER=`root`@`%`
PROCEDURE `MES_SNS2`.`MST1005_S02`(
-- *****************************************************************************
-- Comment: 설비등급별 설비 조회
-- Create: 	2026-11-25  	생성 			한성수
-- Modify: 	2026-11-25 					한성수	공장 조건 설비등급별 설비대수·등급 기준 집계(설비 없는 등급 포함), 선택 등급 설비 목록 조회
-- Modify: 	2026-12-02 					한성수	작업장·공정·라인 조건 추가 (설비대수 집계·설비 목록), 설비대수 집계 단순화
-- *****************************************************************************
  IN $FACTORYCD         VARCHAR(10),   -- 공장
  IN $LINECD            VARCHAR(10),   -- 작업장
  IN $EQMTP             VARCHAR(10),   -- 공정(설비구분)
  IN $EQMGROUP1         VARCHAR(10),   -- 라인(설비대분류)
  IN $EQMGRADE          VARCHAR(10),   -- 설비등급

-- *****************************************************************************
  IN $CALLTYPE          VARCHAR(50),
  IN $KEYWORD           VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'LIST_GRADE' THEN -- 설비등급별 설비대수 집계 (설비등급기준 사용중 리비전의 모든 등급, 설비 없는 등급은 0대)

    SELECT
      GRADE.EQMGRADE,
      MAX(GRADE.SCORENM) AS SCORENM,
      MAX(GRADE.MNGNM) AS MNGNM,
      MAX(GRADE.CHKCYCLE2) AS CHKCYCLE2,
      COUNT(GRADE.FANO) AS EQMCNT
    FROM (
      -- 사용중 리비전의 등급 기준 (설비 없음)
      SELECT MSTEQM_GRADEREV_SCORE.EQMGRADE,
             MSTEQM_GRADEREV_SCORE.SCORENM,
             MSTEQM_GRADEREV_SCORE.MNGNM,
             MSTEQM_GRADEREV_SCORE.CHKCYCLE2,
             NULL AS FANO
      FROM MSTEQM_GRADEREV_SCORE
      INNER JOIN MSTEQM_GRADEREV
        ON MSTEQM_GRADEREV.REVCD = MSTEQM_GRADEREV_SCORE.REVCD
       AND MSTEQM_GRADEREV.USEYN = 'Y'

      UNION ALL

      -- 조건에 맞는 설비 (설비 1건 = 1대)
      SELECT EQMGRADE, NULL, NULL, NULL, FANO
      FROM MSTEQM
      WHERE USEYN = 'Y'
        AND FACTORYCD = $FACTORYCD
        AND ($LINECD = '' OR LINECD = $LINECD)
        AND ($EQMTP = '' OR EQMTP = $EQMTP)
        AND ($EQMGROUP1 = '' OR EQMGROUP1 = $EQMGROUP1)
    ) GRADE
    LEFT JOIN COMTYPE
      ON COMTYPE.GPCD = 'FM110'
     AND COMTYPE.TPCD = GRADE.EQMGRADE
    GROUP BY GRADE.EQMGRADE
    ORDER BY MAX(COMTYPE.SORTNO) IS NULL, MAX(COMTYPE.SORTNO), GRADE.EQMGRADE;

-- *****************************************************************************

  WHEN 'LIST_EQM' THEN -- 선택 등급의 설비 목록 조회

    SELECT MSTEQM.LINECD, MSTEQM.EQMTP, MSTEQM.EQMGROUP1, MSTEQM.EQMGUBUN,
           MSTEQM.FANO, MSTEQM.EQMNM, MSTEQM.EQMSTT, LEFT(MSTEQM.SETDATE, 10) AS SETDATE
    FROM MSTEQM
    WHERE MSTEQM.USEYN = 'Y'
      AND MSTEQM.FACTORYCD = $FACTORYCD
      AND MSTEQM.EQMGRADE = $EQMGRADE
      AND ($LINECD = '' OR MSTEQM.LINECD = $LINECD)
      AND ($EQMTP = '' OR MSTEQM.EQMTP = $EQMTP)
      AND ($EQMGROUP1 = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
    ORDER BY MSTEQM.LINECD, MSTEQM.EQMTP, MSTEQM.EQMGROUP1, MSTEQM.FANO;

-- *****************************************************************************
END CASE;

END
