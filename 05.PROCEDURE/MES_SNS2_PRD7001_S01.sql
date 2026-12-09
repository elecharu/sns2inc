CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD7001_S01(
-- *****************************************************************************
-- Comment: 생산팀 소모품 발주대비 입고조회 (발주 품목 단위 발주량·입고량·미입고량)
-- Create:  2026-12-09 : 신정수
--          발주 조건은 현장 소모품 입고등록(TML1030_R01 LIST_MTRODR)과 같다
--          (소모품 = MSTITEM.COMPANYCD '60' + ITEMCG 'DM100750', 발주상태 MM110201·MM110300)
--          입고량 = INOUT_PRDCONSUM 입고(IN) 이력 합계
-- Modify:  2026-12-09 신정수 완료된 발주도 조회: 발주상태 MM110201·MM110300 만 → 취소·반려(MM110250·MM110251·MM110900)·삭제(ODRDELDT) 발주 품목만 제외 (MST3001_R03 과 같은 조건)
--          2026-12-09 신정수 발주상태를 발주승인(MM110201)·납품진행(MM110300)·발주완결(MM110500)·강제완결(MM110700) 만 표시 (사용자 지시)
--          2026-12-09 신정수 품목유형 소모자재(DM100750)이고 2공장(MSTITEM_FACTORY.FACTORYCD '07')에 등록된 품목만 (사용자 지시)
-- *****************************************************************************
  IN $SDATE     VARCHAR(10),    -- 발주일자 시작
  IN $EDATE     VARCHAR(10),    -- 발주일자 끝
  IN $CUSTCD    VARCHAR(100),   -- 업체
  IN $KEYWORD   VARCHAR(100),   -- 소모품 (코드·이름·규격)
  IN $REMAINYN  VARCHAR(1),     -- 'Y' = 미입고량이 남은 발주 품목만
-- *****************************************************************************
  IN $CALLTYPE  VARCHAR(50)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  SET $SDATE    = TRIM(IFNULL($SDATE, ''));
  SET $EDATE    = TRIM(IFNULL($EDATE, ''));
  SET $CUSTCD   = TRIM(IFNULL($CUSTCD, ''));
  SET $KEYWORD  = TRIM(IFNULL($KEYWORD, ''));
  SET $REMAINYN = IFNULL($REMAINYN, 'N');

  CASE $CALLTYPE
-- *****************************************************************************
  WHEN 'LIST_MTRODRD' THEN -- 발주 품목별 발주량·입고량·미입고량

    SELECT MTRODR.MTRODRDATE,
           MTRODRD.MTRODRKEY,
           MTRODRD.MTRODRSEQ,
           GPCD('MM110', MTRODRD.MTRODRSTT) AS MTRODRSTTNM,
           IFNULL(MSTCUST.CUSTNM, MTRODR.CUSTCD) AS CUSTNM,
           MSTITEM.ITEMCD,
           MSTITEM.ITEMNM,
           MSTITEM.ITEMSPEC,
           CAST(IFNULL(MTRODRD.MTRODRPRICE, 0) AS DOUBLE) AS MTRODRPRICE,
           CAST(IFNULL(MTRODRD.ODRQTY, 0) AS DOUBLE) AS ODRQTY,
           CAST(IFNULL(INSUM.INQTY, 0) AS DOUBLE) AS INQTY,
           CAST(IFNULL(MTRODRD.ODRQTY, 0) - IFNULL(INSUM.INQTY, 0) AS DOUBLE) AS REMAINQTY,
           IFNULL(INSUM.LASTINDATE, '') AS LASTINDATE
      FROM MTRODRD
     INNER JOIN MTRODR ON MTRODR.MTRODRKEY = MTRODRD.MTRODRKEY
     INNER JOIN MSTITEM ON MSTITEM.ITEMID = MTRODRD.ITEMID
      LEFT JOIN MSTCUST ON MSTCUST.CUSTCD = MTRODR.CUSTCD
      LEFT JOIN (SELECT MTRODRKEY, MTRODRSEQ,
                        SUM(INOUTQTY) AS INQTY,
                        MAX(INOUTDATE) AS LASTINDATE
                   FROM INOUT_PRDCONSUM
                  WHERE INOROUT = 'IN'
                    AND MTRODRKEY <> ''
                  GROUP BY MTRODRKEY, MTRODRSEQ) AS INSUM
        ON INSUM.MTRODRKEY = MTRODRD.MTRODRKEY
       AND INSUM.MTRODRSEQ = MTRODRD.MTRODRSEQ
     WHERE MSTITEM.COMPANYCD = '60'
       AND MSTITEM.ITEMCG = 'DM100750'                                      -- 품목유형 소모자재
       AND EXISTS (SELECT 1                                                 -- 2공장 품목 (공장 여러 개에 등록돼도 한 줄)
                     FROM MSTITEM_FACTORY
                    WHERE MSTITEM_FACTORY.ITEMID = MSTITEM.ITEMID
                      AND MSTITEM_FACTORY.FACTORYCD = '07')
       AND MTRODRD.MTRODRSTT IN ('MM110201', 'MM110300', 'MM110500', 'MM110700')   -- 발주승인·납품진행·발주완결·강제완결
       AND IFNULL(MTRODRD.ODRDELDT, '') = ''                                -- 삭제된 발주 품목 제외
       AND ($SDATE = '' OR MTRODR.MTRODRDATE >= $SDATE)
       AND ($EDATE = '' OR MTRODR.MTRODRDATE <= $EDATE)
       AND ($CUSTCD = '' OR MTRODR.CUSTCD = $CUSTCD)
       AND ($KEYWORD = ''
            OR MSTITEM.ITEMCD LIKE CONCAT('%', $KEYWORD, '%')
            OR MSTITEM.ITEMNM LIKE CONCAT('%', $KEYWORD, '%')
            OR MSTITEM.ITEMSPEC LIKE CONCAT('%', $KEYWORD, '%'))
       AND ($REMAINYN <> 'Y' OR IFNULL(MTRODRD.ODRQTY, 0) > IFNULL(INSUM.INQTY, 0))
     ORDER BY MTRODR.MTRODRDATE DESC, MTRODRD.MTRODRKEY DESC, MTRODRD.MTRODRSEQ;

-- *****************************************************************************

  END CASE;

END
