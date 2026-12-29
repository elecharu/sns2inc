CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MTR0001_S01(
-- *****************************************************************************
-- Comment: 입고조회
-- Create: 2026-04-22 14:16 이대규
-- Modify: 2026-12-10 신정수 LIST_MTRIN: 품목 조건 LIKE 부분 일치 → 같은 품목ID 만 (ID 일부가 겹치는 품목도 나오던 것 수정). 파라미터 변경 없음
-- Modify: 2026-12-29 한성수 입고 연결을 납품 로트(MTRCUSTLOT) 발주번호 기준으로 변경 (MTRIN 발주번호가 비어 입고가 안 나오던 것 수정), 품목 조건 문자 비교. 파라미터 변경 없음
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
    , MTRODRD.ODRQTY - IFNULL(SUM(MTRINLOT.LOTQTY),0) AS MISSQTY,  
    CASE WHEN  MTRODRD.ODRQTY = IFNULL(SUM(MTRINLOT.LOTQTY),0) 
         THEN 'LIGHTCYAN'
    END AS BACKGROUND
    FROM MTRODR
    INNER JOIN MTRODRD ON MTRODR.MTRODRKEY = MTRODRD.MTRODRKEY
    INNER JOIN MSTITEM ON MSTITEM.ITEMID = MTRODRD.ITEMID
    LEFT JOIN MTRCUSTLOT ON MTRCUSTLOT.MTRODRKEY = MTRODRD.MTRODRKEY
                         AND MTRCUSTLOT.MTRODRSEQ = MTRODRD.MTRODRSEQ
    LEFT JOIN MTRINLOT ON MTRINLOT.LOTKEY = MTRCUSTLOT.LOTKEY
    WHERE MTRODR.MTRODRDATE BETWEEN $SDATE AND $EDATE
      AND MTRODR.ODRFACTORY LIKE CONCAT('%', $FACTORYCD, '%')
      AND MTRODR.CUSTCD LIKE CONCAT('%', $CUSTCD, '%')
      AND (IFNULL($ITEMID, '') = '' OR CAST(MTRODRD.ITEMID AS CHAR) = $ITEMID)
      GROUP BY MTRODRD.MTRODRKEY, MTRODRD.MTRODRSEQ
      ORDER BY  MTRODR.MTRODRDATE,
                MTRODR.CUSTCD,
                MTRODRD.ITEMID;

-- ****************************************************************************
WHEN 'LIST_COMLOT' THEN

  SELECT 
    COMIN.INKEY,
    COMIN.INDATE,
    MTRINLOT.LOTKEY,
    MTRINLOT.LOTQTY AS INQTY
  FROM MTRCUSTLOT
  INNER JOIN MTRINLOT ON MTRINLOT.LOTKEY = MTRCUSTLOT.LOTKEY
  INNER JOIN COMIN ON COMIN.MTRINKEY = MTRINLOT.MTRINKEY
  WHERE MTRCUSTLOT.MTRODRKEY = $MTRODRKEY
    AND MTRCUSTLOT.MTRODRSEQ = $MTRODRSEQ
  ORDER BY COMIN.INDATE,
           MTRINLOT.LOTKEY;

-- ****************************************************************************

END CASE;  END