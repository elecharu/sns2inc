-- 2026-12-01 김영철 품목 분류그룹 (ERP FAC2_MES_ITEM_GRP 수신 → MES_SNS2.MSTITEM_GRP)
--   품목그룹 세부 MSTITEM_GRP_DTL.GRPCD 가 이 테이블의 GRPCD
--   수신 프로시저 : IF_MES_SNS_FAC2.MES_IF_MSTITEM_GRP (05.Procedure\IF_MES_SNS_FAC2_MES_IF_MSTITEM_GRP.sql)
--   IFSTD 등록   : 05.Procedure\IF_MES_SNS_FAC2_IFSTD_ITEM_GRP.sql

CREATE TABLE IF NOT EXISTS MSTITEM_GRP (
  `GRPCD` varchar(10) NOT NULL DEFAULT '' COMMENT '분류그룹코드',
  `GRPSQ` int(11) DEFAULT 0 COMMENT '정렬순번',
  `GRPNM` varchar(50) DEFAULT '' COMMENT '분류그룹명',
  `FRDT` varchar(10) DEFAULT '' COMMENT '시작일',
  `TODT` varchar(10) DEFAULT '' COMMENT '종료일',
  `ITMYN` char(1) DEFAULT '' COMMENT '품목 적용여부',
  `MDLYN` char(1) DEFAULT '' COMMENT '모델 적용여부',
  `RMKS` varchar(50) DEFAULT '' COMMENT '비고',
  `RTIME` varchar(19) DEFAULT '' COMMENT '생성일',
  `REMP` varchar(20) DEFAULT '' COMMENT '생성자',
  `RPRG` varchar(20) DEFAULT '' COMMENT '생성프로그램',
  `MTIME` varchar(19) DEFAULT '' COMMENT '수정일',
  `MEMP` varchar(20) DEFAULT '' COMMENT '수정자',
  `MPRG` varchar(20) DEFAULT '' COMMENT '수정프로그램',
  PRIMARY KEY (`GRPCD`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8 COMMENT='품목 분류그룹';
