-- 2026-11-27 신정수 : SPC 모니터링(자주검사) 라인 표시여부 (MST1002_R05 에서 관리, 체크한 라인만 표시)
ALTER TABLE MES_SNS2.MSTLINE_EQM
  ADD COLUMN SPCMONYN CHAR(1) NOT NULL DEFAULT 'N' COMMENT 'SPC 모니터링(자주검사) 표시여부';
