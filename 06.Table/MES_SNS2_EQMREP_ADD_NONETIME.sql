-- 2026-12-22 한성수 설비 수리정보 비가동종료시간 컬럼 추가 (TML2050_R01 수리종료, EQM1001_R01 공무작업일지)
--   비가동발생 = 수리시작(REPSTIME), 비가동종료 = 수리종료 시 같은 시각으로 기록 후 공무작업일지에서 수정
--   TML2050_R01·EQM1001_R01 프로시저 저장 전에 실행
ALTER TABLE MES_SNS2.EQMREP
  ADD COLUMN NONETIME VARCHAR(19) NOT NULL DEFAULT '' COMMENT '비가동종료시간 (수리종료 시 기록, 공무작업일지에서 수정)' AFTER REPETIME;

-- 이미 종료된 설비 수리는 수리종료시간으로 채움
UPDATE MES_SNS2.EQMREP
   SET NONETIME = LEFT(REPETIME, 16)
 WHERE EQMREPTP = 'EQM01'
   AND REPETIME <> ''
   AND NONETIME = '';

-- 결과 확인 (ENDCNT = NONCNT)
SELECT COUNT(*) AS ENDCNT, SUM(NONETIME <> '') AS NONCNT
FROM MES_SNS2.EQMREP
WHERE EQMREPTP = 'EQM01'
  AND REPETIME <> '';
