-- *****************************************************************************
-- Comment: 재경 마감 정보(MSTMAGAM_PRD) 법인 컬럼명 변경 BDVCD → COMPANYCD (다른 마스터의 법인 컬럼명과 맞춤)
--          PK (BDVCD, EDT) 도 (COMPANYCD, EDT) 로 따라 바뀜. 데이터는 그대로
--          ERP 마감 체크 프로시저(IO_ERP_INTERFACE 외 9개)와 인터페이스 수신 프로시저(MES_IF_MSTMAGAM_PRD)를 같이 반영해야 함
-- Create: 2026-12-16 김영철
-- *****************************************************************************
ALTER TABLE MSTMAGAM_PRD CHANGE COLUMN BDVCD COMPANYCD VARCHAR(10) NOT NULL DEFAULT '' COMMENT '법인코드';
