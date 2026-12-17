-- *****************************************************************************
-- Comment: EQM1001_R02 점검방법 텍스트 컬럼(CHKMTHDESC) 추가
-- Create:  2026-12-17  한성수
-- *****************************************************************************
-- 실행 순서
--   1. 이 파일 (컬럼 추가)
--   2. 05.Procedure/MES_SNS2_EQM1001_R02.sql (프로시저 저장)
--   3. 05.Procedure/MES_SNS2_EQM1001_R02_SYSTEM_PARAMETERS.sql (파라미터 등록)
-- 기존 행은 빈 값('')으로 채워짐, 여러 번 실행해도 오류 없음
-- *****************************************************************************
ALTER TABLE MES_SNS2.MSTCHKKND
  ADD COLUMN IF NOT EXISTS CHKMTHDESC VARCHAR(1000) NOT NULL DEFAULT '' COMMENT '점검방법 설명' AFTER CHKMTH;

-- 확인: 전체 건수와 CHKMTHDESC 빈 값 건수가 같으면 정상 (변경 전 22건)
SELECT COUNT(*) AS CNT,
       SUM(CHKMTHDESC = '') AS EMPTY_CNT
FROM MES_SNS2.MSTCHKKND;
