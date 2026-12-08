-- 2026-12-08 한성수 테스트 발주(TEST-R08-1~3) 발주부서를 생산기술보전팀(44F30)으로 변경
--   MTR0001_R04·TML1010_R08 발주조회가 생산기술보전팀 발주만 조회하므로 테스트 발주도 같은 기준으로 맞춤
--   발주 담당자도 생산기술보전팀 재직 사원(사원ID가 가장 작은 사원)으로 변경 (실제 발주는 담당자 부서 = 발주부서)
--   변경 전: 발주부서 44F10(생산관리2팀), 담당자 4438

USE MES_SNS2;

SET @NOW   = DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s');
SET @EMPID = (SELECT MIN(CAST(EMPID AS UNSIGNED))
              FROM MSTEMP
              WHERE DEPTCD = '44F30'
                AND IFNULL(LEAVEDATE, '') = '');

START TRANSACTION;

UPDATE MTRODR
SET ODRDEPT  = '44F30',
    ODREMPID = IFNULL(@EMPID, ODREMPID),
    MTIME    = @NOW,
    MEMP     = 'TEST',
    MPRG     = 'TML1010_R08_TEST'
WHERE MTRODRKEY IN ('TEST-R08-1', 'TEST-R08-2', 'TEST-R08-3');

COMMIT;

-- 결과 확인 (3건 모두 발주부서 44F30, 담당자 부서 44F30)
SELECT MTRODR.MTRODRKEY,
       MTRODR.ODRFACTORY,
       MTRODR.INFACTORYCD,
       MTRODR.ODRDEPT,
       MTRODR.ODREMPID,
       MSTEMP.EMPNM,
       MSTEMP.DEPTCD AS EMPDEPTCD
FROM MTRODR
LEFT JOIN MSTEMP
  ON MSTEMP.EMPID = CAST(MTRODR.ODREMPID AS CHAR)
WHERE MTRODR.MTRODRKEY IN ('TEST-R08-1', 'TEST-R08-2', 'TEST-R08-3')
ORDER BY MTRODR.MTRODRKEY;


-- *****************************************************************************
-- 되돌리기 (필요할 때 주석 풀고 실행)
-- *****************************************************************************
-- UPDATE MTRODR
-- SET ODRDEPT  = '44F10',
--     ODREMPID = 4438,
--     MTIME    = '',
--     MEMP     = '',
--     MPRG     = ''
-- WHERE MTRODRKEY IN ('TEST-R08-1', 'TEST-R08-2', 'TEST-R08-3');
