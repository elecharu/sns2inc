-- 2026-12-03 한성수 설비등급평가항목 기본점수 컬럼 추가
--   계산구분이 없는(수동 선택) 평가항목의 신규 평가 기본 점수, 모든 설비 공통 (NULL 이면 기본점수 없음)
--   MST1005_S01(설비등급기준 관리) 평가항목 그리드에서 입력, MST1005_R01(설비등급 평가) 신규 평가 시 표시
ALTER TABLE MES_SNS2.MSTEQM_GRADEREV_D
  ADD COLUMN DEFSCORE DECIMAL(5, 0) DEFAULT NULL COMMENT '기본점수 (계산구분 없는 항목의 신규 평가 기본값, NULL 이면 없음)' AFTER SORTNO;

-- 기존 하드코딩 기본값 이관 (고장 발생시 대체 설비 유무 2점, 작업환경 및 안전에 미치는 영향 5점, 점수별 평가기준에 있는 점수만)
UPDATE MES_SNS2.MSTEQM_GRADEREV_D
INNER JOIN MES_SNS2.MSTEQM_GRADEREV_D2
  ON MSTEQM_GRADEREV_D2.REVCD = MSTEQM_GRADEREV_D.REVCD
 AND MSTEQM_GRADEREV_D2.GMCD = MSTEQM_GRADEREV_D.GMCD
 AND MSTEQM_GRADEREV_D2.SCORE = CASE REPLACE(MSTEQM_GRADEREV_D.GMNM, ' ', '')
                                   WHEN '고장발생시대체설비유무' THEN 2
                                   WHEN '작업환경및안전에미치는영향' THEN 5
                                 END
SET MSTEQM_GRADEREV_D.DEFSCORE = MSTEQM_GRADEREV_D2.SCORE
WHERE MSTEQM_GRADEREV_D.CALCTP = '';
