CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MTR0001_R01(
-- *****************************************************************************
-- Comment: 발주등록
-- Create: 2025-04-01 14:16 이대규 
-- 선택 취소, 선택 마감 부분 수정 필요
-- *****************************************************************************
  IN $COMPANYCD     VARCHAR(20),       -- 법인 코드
  IN $FACTORYCD     VARCHAR(20),       -- 공장 코드
  IN $SDATE     VARCHAR(20),           -- 시작일자
  IN $EDATE     VARCHAR(20),           -- 종료일자
  IN $CUSTCD    VARCHAR(20),           -- 거래처
  IN $MTRODRSTT VARCHAR(20),           -- 발주상태
  IN $MTRODRKEY VARCHAR(20),           -- 발주키
  IN $ODRDATE   VARCHAR(10),           -- 발주날짜  
  IN $MTRODRTP  VARCHAR(10),           -- 발주종류
  IN $REMARK    VARCHAR(100),           -- 발주해더비고
  IN $DEPTP     VARCHAR(10),           -- 구매부서
  IN $EMPCD     VARCHAR(10),           -- 사원
 
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************
-- ****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************
WHEN 'LIST_MTRODR' THEN -- 발주등록 왼쪽 조회

  SELECT 
    ODR.MTRODRDATE
    , ODR.MTRODRKEY
    , ODR.MTRODRSTT
    , ODR.CUSTCD
    , GPCD('CUSTCD', ODR.CUSTCD) AS CUSTNM
    , ODR.EXPDATE
    , ODR.ODREMPID
    FROM MTRODR AS ODR
    WHERE ODR.MTRODRDATE BETWEEN $SDATE AND $EDATE
      AND ODR.ODRFACTORY LIKE CONCAT('%', $FACTORYCD, '%')
      AND ODR.CUSTCD LIKE CONCAT('%', $CUSTCD, '%');

-- ****************************************************************************
WHEN 'LIST_MTRODRD' THEN -- 발주등록 오른쪽 조회

  SELECT 
    ODRD.MTRODRKEY
    , ODRD.MTRODRSEQ
    , ODRD.MTRODRSTT
    , LEFT(ODRD.EXPDATE, 10) AS EXPDATE
    , ODRD.ODRDELEMPID
    , ODRD.ODRQTY
    , ODRD.MTRODRPRICE
    , ODRD.MTRODRAMT
    , ODRD.MTRODRFPRICE
    , ODRD.MTRODRFAMT
    , ITEM.ITEMCG
    , ITEM.ITEMCD
    , ITEM.ITEMNM
    , ITEM.ITEMSPEC
    FROM MTRODR AS ODR
    INNER JOIN MTRODRD AS ODRD ON ODR.MTRODRKEY = ODRD.MTRODRKEY
    INNER JOIN MSTITEM AS ITEM ON ODRD.ITEMID = ITEM.ITEMID
    WHERE ODRD.MTRODRKEY = $MTRODRKEY
    ORDER BY ODRD.MTRODRSEQ;
  
-- ****************************************************************************
END CASE;  END