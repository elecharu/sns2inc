CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST1000_R05(
-- *****************************************************************************
-- Comment: 거래처정보관리
-- Create: 2024-03-22 15:19: 김영철 
-- Modify: 
-- *****************************************************************************

  IN $COMPANYCD VARCHAR(20),          
  IN $CUSTNM VARCHAR(20),           -- '거래처명'
  IN $CUSTTP VARCHAR(20),           
  IN $CUST_KD VARCHAR(20),
  IN $USEYN VARCHAR(1),

-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************
  CASE $CALLTYPE
-- ****************************************************************************

  WHEN 'SEL_CUST' THEN
  
    SELECT 
      A.CUSTCD, A.CUSTNM, A.CUSTNMEN, A.CUSTNM_PRT, B.COMPANYCD AS COMCD,
      A.GPCD1, A.GPCD2, A.GPCD3, A.CUSTTP, A.CUST_KD,
      A.COM_KD, A.MNG_KD, A.SIZE_BC, A.LV_BC, A.CREDIT_BC, 
      A.TRADESDT, A.TRADEEDT, A.SALYN, A.PURYN, A.DE_BC,
      A.DI_BC, A.TAX_BC, A.ISS_BC, A.CUSTSALCD, A.CUSTPURCD, 
      A.PSET_BC, A.DAY_BC, A.PAY_BC, A.NATCD, A.CURY_BC, 
      A.CURY_BC2, A.ZIP_CD, A.CUSTADDR1, A.CUSTADDR2, A.ADDR_PRT,
      A.REPRETEL, A.CUSTFAX, A.HOMEURL, A.ESERO, 
      A.EMAIL, A.ETEL, A.CUSTMAIN, A.REGBUSSNUM, A.BIZTYPE_PRT, 
      A.BIZKIND_PRT, A.PRESIDENT, A.REPREREGNO, A.SALES_AMT, A.EMP_CNT,
      A.TRADEITEM, A.TAXNO, A.ACCTYN, A.BANKCD, A.ACCTNM, 
      A.ACCTNO, A.INCREGNO, A.USEYN, A.RPT_BC, A.INSP_BC,
      A.EXCH_BC, A.CHARGENO, A.REMARK, A.REMARK2, 
      A.REMP, A.RTIME, A.MEMP, A.MTIME, A.RPRG, A.MPRG
      FROM MSTCUST AS A
      INNER JOIN MSTCUST_DETAIL AS B ON A.CUSTCD = B.CUSTCD
      WHERE A.CUSTTP LIKE CONCAT('%', $CUSTTP, '%') 
        AND A.CUST_KD LIKE CONCAT('%', $CUST_KD, '%') 
        AND A.CUSTNM LIKE CONCAT('%', $CUSTNM, '%')
        AND B.COMPANYCD LIKE CONCAT('%', $COMPANYCD, '%') 
        AND A.USEYN = $USEYN
    ORDER BY A.CUSTCD, B.COMPANYCD, A.CUSTTP, A.CUST_KD; 

-- ****************************************************************************
  END CASE;
END