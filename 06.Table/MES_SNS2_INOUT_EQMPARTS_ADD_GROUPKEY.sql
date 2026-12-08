-- 2026-12-08 한성수 설비부품 입출고이력 그룹키 컬럼 추가
--   재고관리 안 하는 품목(MSTITEM_EQMPARTS.STOCKYN = 'N')을 TML1010_R08에서 입고할 때 입고와 OUT_99 자동출고에 같은 그룹키 저장
--   그룹키가 있는 입고는 R08 입고 이력·입고취소에서 제외, 기존 이력은 ''
ALTER TABLE MES_SNS2.INOUT_EQMPARTS
  ADD COLUMN GROUPKEY VARCHAR(100) NOT NULL DEFAULT '' COMMENT '그룹키 (재고미관리 입고·자동출고 연결)' AFTER MTRODRSEQ;
