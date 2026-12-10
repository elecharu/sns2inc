CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST1000_R02(
-- *****************************************************************************
-- Comment: 사업장관리
-- Create: 2024-03-22 15:19: 김영철 
-- Modify: 
-- *****************************************************************************

  IN $BDVCD VARCHAR(20),       -- '사업장코드'

-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  CASE $CALLTYPE
-- ****************************************************************************

  WHEN 'SEL_BDV' THEN
  
    SELECT 
      BDVCD, BDVNM, BDVBNM, PRESIDENT, 
      BDVNMENG, BDVREGNO, BDVBNM_PRT, INDKIND, 
      INDTYPE, INDKIND_PRT, INDTYPE_PRT, TAX_AREA, 
      NOTAX_AREA, NATCD, BIZ_BC, CURY_BC, 
      FRDT, TODT, OPENDT, ZIPCD, 
      ADDR, ADDR_PRT, REPRETEL, FAXNO, 
      EMAIL, HOMEURL, REPRETEL2, HOMETAX_ID, 
      FAX2, TAX_OFCCD, LOCAL_OFCCD, TAX_PAYCD, 
      VAT_CLOSEDT, HEADYN, BANKCD, 
      ACCTNM, ACCTNO, FRNYN, CON_IN_TM, 
      CON_OUT_TM, UNIT_TM, TAX_BANK, 
      TAX_ACCT, TAX_BANK_LOC, TAX_BS, APP_BS, 
      COMPANYCD, IMG, DISPSEQ, USEYN
      FROM MSTBDV
      WHERE BDVCD LIKE CONCAT('%', $BDVCD, '%');

-- ****************************************************************************
END CASE; END