-- 2026-12-08 한성수 설비부품 재고관리여부 컬럼 추가 (MST3001_R03 설비부품정보 그리드 재고관리 체크)
--   Y: 입고 시 재고 증가 (기존 방식), N: TML1010_R08 입고와 동시에 OUT_99(재고미관리로 인한 출고) 자동출고
--   기존 데이터는 기본값 'Y'로 모두 채워짐
ALTER TABLE MES_SNS2.MSTITEM_EQMPARTS
  ADD COLUMN STOCKYN VARCHAR(1) NOT NULL DEFAULT 'Y' COMMENT '재고관리여부 (N: 입고 시 즉시 출고)' AFTER LOCACD;

-- 결과 확인 (TOTCNT = YCNT)
SELECT COUNT(*) AS TOTCNT, SUM(STOCKYN = 'Y') AS YCNT
FROM MES_SNS2.MSTITEM_EQMPARTS;
