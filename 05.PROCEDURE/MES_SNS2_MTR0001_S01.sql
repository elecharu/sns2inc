CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MTR0001_S01(
-- *****************************************************************************
-- Comment: 입고조회
-- Create: 2026-04-22 14:16 이대규
-- Modify: 2026-12-10 신정수 LIST_MTRIN: 품목 조건 LIKE 부분 일치 → 같은 품목ID 만 (ID 일부가 겹치는 품목도 나오던 것 수정). 파라미터 변경 없음
-- *****************************************************************************
  IN $COMPANYCD     VARCHAR(20),       -- 법인 코드
  IN $FACTORYCD     VARCHAR(20),       -- 공장 코드
  IN $SDATE     VARCHAR(10),           -- 시작일자
  IN $EDATE     VARCHAR(10),           -- 종료일자
  IN $CUSTCD    VARCHAR(100),          -- 거래처
  IN $ITEMTP      VARCHAR(100),
  IN $ITEMID      VARCHAR(100),
  IN $DATETP      VARCHAR(100),
  IN $MTRODRKEY  VARCHAR(20),
  IN $MTRODRSEQ  INT,

-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

-- ****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************
WHEN 'LIST_MTRIN' THEN -- 입고 조회
  SELECT 
    MTRODRD.MTRODRSTT,
    MTRODR.MTRODRDATE,
    MTRODR.CUSTCD,
    MSTITEM.ITEMCG,
    MSTITEM.ITEMCD,
    MSTITEM.ITEMNM,
    MSTITEM.ITMAT,
    MSTITEM.DUKE,
    MSTITEM.ITLENGTH,
    MSTITEM.POK,
    MTRODRD.MTRODRKEY,
    MTRODRD.MTRODRSEQ,
    MTRODRD.ODRQTY
    , MTRODRD.MTRODRPRICE
    , MTRODRD.MTRODRAMT
    , MTRODRD.MTRODRFPRICE
    , MTRODRD.MTRODRFAMT
    , MSTITEM.ITEMUNIT
    , MTRODRD.ODRQTY - IFNULL(SUM(COMINLOT.INQTY),0) AS MISSQTY,  
    CASE WHEN  MTRODRD.ODRQTY = IFNULL(SUM(COMINLOT.INQTY),0) 
         THEN 'LIGHTCYAN'
    END AS BACKGROUND
    FROM MTRODR
    INNER JOIN MTRODRD ON MTRODR.MTRODRKEY = MTRODRD.MTRODRKEY
    INNER JOIN MSTITEM ON MSTITEM.ITEMID = MTRODRD.ITEMID
    LEFT JOIN MTRIN ON MTRIN.MTRODRKEY = MTRODRD.MTRODRKEY
                    AND MTRIN.MTRODRSEQ = MTRODRD.MTRODRSEQ
    LEFT JOIN COMIN ON COMIN.MTRINKEY = MTRIN.MTRINKEY
    LEFT JOIN COMINLOT ON COMINLOT.INKEY = COMIN.INKEY
    WHERE MTRODR.MTRODRDATE BETWEEN $SDATE AND $EDATE
      AND MTRODR.ODRFACTORY LIKE CONCAT('%', $FACTORYCD, '%')
      AND MTRODR.CUSTCD LIKE CONCAT('%', $CUSTCD, '%')
      AND (IFNULL($ITEMID, '') = '' OR MTRODRD.ITEMID = $ITEMID)
      GROUP BY MTRODRD.MTRODRKEY, MTRODRD.MTRODRSEQ
      ORDER BY  MTRODR.MTRODRDATE,
                MTRODR.CUSTCD,
                MTRODRD.ITEMID;

-- ****************************************************************************
WHEN 'LIST_COMLOT' THEN

  SELECT 
    COMIN.INKEY,
    COMIN.INDATE,
    COMINLOT.LOTKEY,
    COMINLOT.INQTY   
  FROM COMIN
  INNER JOIN COMINLOT ON COMINLOT.INKEY = COMIN.INKEY
  INNER JOIN MTRIN ON MTRIN.MTRINKEY = COMIN.MTRINKEY
  INNER JOIN MTRODRD ON MTRIN.MTRODRKEY = MTRODRD.MTRODRKEY
                     AND MTRIN.MTRODRSEQ = MTRODRD.MTRODRSEQ
  WHERE MTRIN.MTRODRKEY = $MTRODRKEY
    AND MTRIN.MTRODRSEQ = $MTRODRSEQ;

-- ****************************************************************************

END CASE;  END