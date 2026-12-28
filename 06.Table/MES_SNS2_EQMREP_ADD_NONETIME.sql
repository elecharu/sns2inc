-- 2026-12-24 한성수 설비 수리정보 비가동종료시간 컬럼 추가 (TML2050_R01 수리종료, EQM1001_R01 공무작업일지)
--   비가동발생 = 수리시작(REPSTIME), 비가동종료 = 공무작업일지에서 저장한 값 (빈값이면 수리종료 REPETIME 과 같음)
--   TML2050_R01·EQM1001_R01 프로시저 저장 전에 1회 실행 (이미 추가했으면 생략)
ALTER TABLE MES_SNS2.EQMREP
  ADD COLUMN NONETIME VARCHAR(19) NOT NULL DEFAULT '' COMMENT '비가동종료시간 (빈값이면 수리종료와 같음, 공무작업일지에서 수정)' AFTER REPETIME;
