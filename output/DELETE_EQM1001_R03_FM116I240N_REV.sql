-- =============================================================================
-- EQM1001_R03 설비그룹 [FM116I240N 세척기,건조기] 정기점검 리비전 삭제
-- 2026-12-17 한성수
--
-- 화면 리비전 삭제(DEL_REV)와 같은 방식입니다.
--   점검 실적(CHKRSTEQM)이 연결된 리비전은 남기고, 항목 → 승인 이력 → 헤더 순서로 지웁니다.
--   점검항목 기준정보(MSTCHKKND)는 지우지 않습니다.
--
-- ※ 'Lock wait timeout exceeded' 가 나오는 경우
--   SQL 툴의 다른 창(탭)에서 START TRANSACTION 뒤 COMMIT/ROLLBACK 없이 멈춘 스크립트가 행을 잡고 있는 상태입니다.
--   그 창에서 ROLLBACK; 을 실행하거나 툴 연결을 끊은 뒤 이 파일을 다시 실행해주세요.
-- =============================================================================
USE MES_SNS2;

-- -----------------------------------------------------------------------------
-- 1. 삭제 대상 확인 (2026-12-17 기준: REV 0 한 건, DTLCNT 1, RSTCNT 0, APRVCNT 0)
--    RSTCNT 가 0 이 아닌 리비전은 실적이 있어 2번에서 지워지지 않습니다.
-- -----------------------------------------------------------------------------
SELECT MSTEQMREV_HEADER.REVCD,
       MSTEQMREV_HEADER.REVNUM,
       MSTEQMREV_HEADER.RTIME,
       MSTEQMREV_HEADER.REMP,
       MSTEQMREV_HEADER.RPRG,
       IFNULL(DTL.CNT, 0)  AS DTLCNT,
       IFNULL(RST.CNT, 0)  AS RSTCNT,
       IFNULL(APRV.CNT, 0) AS APRVCNT
FROM MSTEQMREV_HEADER
LEFT JOIN (
  SELECT REVCD, COUNT(*) AS CNT
  FROM MSTEQMREV_DETAIL
  GROUP BY REVCD
) DTL
  ON DTL.REVCD = MSTEQMREV_HEADER.REVCD
LEFT JOIN (
  SELECT RST_REV.REVCD, COUNT(*) AS CNT
  FROM (
    SELECT REVCD FROM CHKRSTEQM WHERE REVCD IS NOT NULL
    UNION ALL
    SELECT GRPREVCD FROM CHKRSTEQM
  ) RST_REV
  GROUP BY RST_REV.REVCD
) RST
  ON RST.REVCD = MSTEQMREV_HEADER.REVCD
LEFT JOIN (
  SELECT REVCD, COUNT(*) AS CNT
  FROM CHKPLANEQM_APRV
  GROUP BY REVCD
) APRV
  ON APRV.REVCD = MSTEQMREV_HEADER.REVCD
WHERE MSTEQMREV_HEADER.CHKTP  = '02'
  AND MSTEQMREV_HEADER.PLANTP = 'G'
  AND MSTEQMREV_HEADER.PLANCD = 'FM116I240N'
ORDER BY MSTEQMREV_HEADER.REVNUM;

-- -----------------------------------------------------------------------------
-- 2. 삭제 (START TRANSACTION 부터 COMMIT 까지 한 번에 실행, 중간에 멈추면 ROLLBACK; 실행)
-- -----------------------------------------------------------------------------
START TRANSACTION;

DELETE FROM MSTEQMREV_DETAIL
WHERE REVCD IN (SELECT REVCD FROM MSTEQMREV_HEADER WHERE CHKTP = '02' AND PLANTP = 'G' AND PLANCD = 'FM116I240N')
  AND REVCD NOT IN (SELECT REVCD FROM CHKRSTEQM WHERE REVCD IS NOT NULL)
  AND REVCD NOT IN (SELECT GRPREVCD FROM CHKRSTEQM);

DELETE FROM CHKPLANEQM_APRV
WHERE REVCD IN (SELECT REVCD FROM MSTEQMREV_HEADER WHERE CHKTP = '02' AND PLANTP = 'G' AND PLANCD = 'FM116I240N')
  AND REVCD NOT IN (SELECT REVCD FROM CHKRSTEQM WHERE REVCD IS NOT NULL)
  AND REVCD NOT IN (SELECT GRPREVCD FROM CHKRSTEQM);

DELETE FROM MSTEQMREV_HEADER
WHERE CHKTP  = '02'
  AND PLANTP = 'G'
  AND PLANCD = 'FM116I240N'
  AND REVCD NOT IN (SELECT REVCD FROM CHKRSTEQM WHERE REVCD IS NOT NULL)
  AND REVCD NOT IN (SELECT GRPREVCD FROM CHKRSTEQM);

COMMIT;

-- -----------------------------------------------------------------------------
-- 3. 결과 확인 (HDRCNT 0, ORPHAN 0)
-- -----------------------------------------------------------------------------
SELECT COUNT(*) AS HDRCNT
FROM MSTEQMREV_HEADER
WHERE CHKTP  = '02'
  AND PLANTP = 'G'
  AND PLANCD = 'FM116I240N';

SELECT COUNT(*) AS ORPHAN
FROM MSTEQMREV_DETAIL
WHERE REVCD NOT IN (SELECT REVCD FROM MSTEQMREV_HEADER);
