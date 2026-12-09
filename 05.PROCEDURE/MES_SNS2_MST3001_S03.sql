CREATE DEFINER=`root`@`%`
PROCEDURE `MES_SNS2`.`MST3001_S03`(
-- *****************************************************************************
-- Comment: 설비부품 사용이력 조회
-- Create:  2026-12-09  생성  한성수
-- Modify:  2026-12-09        한성수  출고일자·품목별 사용부품 집계, 선택 일자·품목의 사용처(라인·설비·출고자·공무작업일지 고장유형·고장부위) 출고 목록 (재고미관리 자동출고 OUT_99 제외), 품목유형 표시·조회조건, 사용처 작업장·공정 추가
-- *****************************************************************************
  IN $SDATE             VARCHAR(10),   -- 출고 시작일자
  IN $EDATE             VARCHAR(10),   -- 출고 종료일자
  IN $ITEMID            VARCHAR(100),  -- 품목 (조회조건 품목, 사용처 조회 시 선택 품목)
  IN $ITEMCG            VARCHAR(100),  -- 품목유형 (조회조건, '*' 전체)
  IN $OUTDATE           VARCHAR(10),   -- 사용처 조회 출고일자

-- *****************************************************************************
  IN $CALLTYPE          VARCHAR(50),
  IN $KEYWORD           VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'LIST_DAY' THEN -- 출고일자·품목별 사용부품 집계 (설비부품 출고 이력)

    SELECT OUT_SUM.INOUTDATE,
           OUT_SUM.ITEMID,
           MSTITEM.ITEMCG,
           MSTITEM.ITEMCD,
           MSTITEM.ITEMNM,
           MSTITEM.ITEMSPEC,
           MSTITEM.ITEMUNIT,
           OUT_SUM.OUTCNT,
           OUT_SUM.OUTQTY
    FROM (
      SELECT INOUTDATE, ITEMID, COUNT(*) AS OUTCNT, CAST(SUM(INOUTQTY) AS DOUBLE) AS OUTQTY
      FROM INOUT_EQMPARTS
      WHERE INOROUT = 'OUT'
        AND INOUTTP_EQMPARTS <> 'OUT_99'   -- 재고미관리 자동출고 제외 (사용처 없음)
        AND INOUTDATE BETWEEN $SDATE AND $EDATE
        AND ($ITEMID = '' OR ITEMID = $ITEMID)
      GROUP BY INOUTDATE, ITEMID
    ) OUT_SUM
    LEFT JOIN MSTITEM
      ON MSTITEM.ITEMID = OUT_SUM.ITEMID
    WHERE (COALESCE($ITEMCG, '') IN ('', '*') OR MSTITEM.ITEMCG = $ITEMCG)   -- 품목유형 (품목별 집계 후 품목 기준으로 거름)
    ORDER BY OUT_SUM.INOUTDATE DESC, MSTITEM.ITEMCD;

-- *****************************************************************************

  WHEN 'LIST_USE' THEN -- 선택 출고일자·품목의 사용처 (출고 건별, 연결된 공무작업일지 고장유형·고장부위, 연결 없으면 공백)

    SELECT IFNULL(MSTEQM.LINECD, '') AS LINECD,   -- 작업장 (설비 미지정이면 공백)
           IFNULL(MSTEQM.EQMTP, '') AS EQMTP,     -- 공정
           IF(INOUT_EQMPARTS.EQMGROUP1 = '', '미지정', GPCD('FM113', INOUT_EQMPARTS.EQMGROUP1)) AS EQMGROUP1NM,
           IF(INOUT_EQMPARTS.EQMCD = '', '미지정', INOUT_EQMPARTS.EQMCD) AS EQMCD,
           IFNULL(MSTEQM.EQMNM, '') AS EQMNM,
           CAST(INOUT_EQMPARTS.INOUTQTY AS DOUBLE) AS OUTQTY,
           GPCD('EMPCD', INOUT_EQMPARTS.EMPCD) AS EMPNM,
           IFNULL(EQMREP.FAILTP, '') AS FAILTP,      -- 고장유형 (공통코드 FM307)
           IFNULL(EQMREP.FAILPART, '') AS FAILPART   -- 고장부위 (공통코드 FM303)
    FROM INOUT_EQMPARTS
    LEFT JOIN MSTEQM
      ON MSTEQM.FANO = INOUT_EQMPARTS.EQMCD
    LEFT JOIN (
      SELECT INOUTKEY, MIN(EQMREPKEY) AS EQMREPKEY   -- 출고 1건당 공무작업일지 1건 (중복 행 방지)
      FROM EQMREP_PART
      WHERE PARTTP = 'OUT'
      GROUP BY INOUTKEY
    ) REP_PART
      ON REP_PART.INOUTKEY = INOUT_EQMPARTS.INOUTKEY
    LEFT JOIN EQMREP
      ON EQMREP.EQMREPKEY = REP_PART.EQMREPKEY
    WHERE INOUT_EQMPARTS.INOROUT = 'OUT'
      AND INOUT_EQMPARTS.INOUTTP_EQMPARTS <> 'OUT_99'
      AND INOUT_EQMPARTS.INOUTDATE = $OUTDATE
      AND INOUT_EQMPARTS.ITEMID = $ITEMID
    ORDER BY INOUT_EQMPARTS.RTIME;

-- *****************************************************************************
END CASE;

END
