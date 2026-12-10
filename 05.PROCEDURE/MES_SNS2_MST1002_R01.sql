CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST1002_R01(
-- *****************************************************************************
-- Comment: 창고정보관리
-- Create: 2024-02-22 13:50: 김영철
-- Modify: 
-- *****************************************************************************
  IN $COMPANYCD VARCHAR(20), 
  IN $FACTORYCD VARCHAR(20),
  IN $CUSTCD VARCHAR(20), 
  IN $WARECD VARCHAR(10),
  IN $USEYN VARCHAR(1),
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$WARECD VARCHAR(10);
  DECLARE _$CUSTNM VARCHAR(100);

-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************
WHEN 'SEL_WARE' THEN
  
  SELECT 
    A.WARECD, A.WARENM, A.FACTORYCD, A.MTRYN, 
    A.PRCYN, A.PARTYN, A.PRODYN, A.VMIYN, 
    A.RTNYN, A.SALYN, A.SUBYN, A.HEADYN, 
    A.USEYN, D.CUSTNM AS CUSTCD, A.MINUS_YN, A.DEPTCD, 
    A.SORTNO
    , A.REMARK
    , A.RTIME
    , A.REMP
    -- , A.MESYN
    FROM MSTWARE AS A
    INNER JOIN MSTFACTORY AS B ON A.FACTORYCD = B.FACTORYCD
    INNER JOIN MSTCOMPANY AS C ON B.COMPANYCD = C.COMPANYCD
    LEFT JOIN MSTCUST AS D ON A.CUSTCD = D.CUSTCD
    WHERE B.FACTORYCD LIKE CONCAT('%', $FACTORYCD, '%')
      AND A.USEYN = $USEYN
    ORDER BY A.WARECD, A.FACTORYCD, A.USEYN;

-- *****************************************************************************
END CASE; END