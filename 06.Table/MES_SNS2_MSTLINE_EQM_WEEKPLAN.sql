-- 2026-11-30 신정수 : 주간생산계획 대상 라인 여부 (라인정보 MST1002_R05 에서 관리, 주간생산계획 등록 PRD1001_R02 에서 N 인 라인 제외)
ALTER TABLE MES_SNS2.MSTLINE_EQM
  ADD COLUMN WEEKPLANYN CHAR(1) NOT NULL DEFAULT 'Y' COMMENT '주간생산계획 대상 여부';
