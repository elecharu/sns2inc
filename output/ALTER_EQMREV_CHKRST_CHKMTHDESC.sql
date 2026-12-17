-- *****************************************************************************
-- Comment: 정기점검 계획·실적 상세에 점검방법 텍스트 컬럼(CHKMTHDESC) 추가
--          (EQM1001_R02 점검방법을 계획(EQM1001_R03)·실적(EQM1001_R04, TAL0001_R08, EQM1001_R07)까지 복사)
-- Create:  2026-12-17  한성수
-- *****************************************************************************
-- 실행 순서
--   1. 이 파일 (컬럼 추가)
--   2. 05.Procedure 프로시저 저장: EQM1001_R03, EQM1001_R04, EQM1001_R07, EQM1001_S04, TAL0001_R08
--      (파라미터 변경 없음, SYSTEM_PARAMETERS 재등록 필요 없음)
-- 기존 행(일상점검)은 빈 값('')으로 채워짐, 여러 번 실행해도 오류 없음
-- *****************************************************************************
ALTER TABLE MES_SNS2.MSTEQMREV_DETAIL
  ADD COLUMN IF NOT EXISTS CHKMTHDESC VARCHAR(1000) NOT NULL DEFAULT '' COMMENT '승인 당시 점검방법 설명' AFTER CHKMTH;

ALTER TABLE MES_SNS2.CHKRSTEQMKND
  ADD COLUMN IF NOT EXISTS CHKMTHDESC VARCHAR(1000) NOT NULL DEFAULT '' COMMENT '점검방법 설명' AFTER CHKMTH;

-- 확인: 전체 건수와 CHKMTHDESC 빈 값 건수가 같으면 정상
SELECT 'MSTEQMREV_DETAIL' AS TBL, COUNT(*) AS CNT, SUM(CHKMTHDESC = '') AS EMPTY_CNT FROM MES_SNS2.MSTEQMREV_DETAIL
UNION ALL
SELECT 'CHKRSTEQMKND', COUNT(*), SUM(CHKMTHDESC = '') FROM MES_SNS2.CHKRSTEQMKND;
