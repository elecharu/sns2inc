CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.SYS0001_R08(
-- *****************************************************************************
-- Comment: 로그인 이력
-- Create: 2025-03-27 이대규
-- *****************************************************************************
  IN $DEPTP VARCHAR(10),
  IN $EMPCD VARCHAR(20), 
  IN $SDATE VARCHAR(10),
  IN $EDATE VARCHAR(10),
  IN $IP VARCHAR(20),
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y'; 
-- *****************************************************************************

-- ****************************************************************************
CASE $CALLTYPE
-- * ***************************************************************************
WHEN 'LIST_LOGINHIS' THEN

  SELECT 
    SYSLOGINHIS.LOGINKEY, SYSLOGINHIS.USERID,
    MSTEMP.EMPCD, MSTEMP.EMPNM, GPCD('DEPTP', MSTEMP.DEPTP) AS DEPNM,
    SYSLOGINHIS.LOGINTIME, SYSLOGINHIS.LOGOUTTIME,
    SYSLOGINHIS.IP, SYSLOGINHIS.MOBILEYN, SYSLOGINHIS.REMARK
    FROM SYSLOGINHIS
    LEFT JOIN SYSUSER ON SYSLOGINHIS.USERID = SYSUSER.USERID
    LEFT JOIN MSTEMP ON SYSUSER.EMPCD = MSTEMP.EMPCD
    WHERE MSTEMP.DEPTP LIKE CONCAT('%', $DEPTP ,'%')
      AND (MSTEMP.EMPCD LIKE CONCAT('%', $EMPCD ,'%')
           OR MSTEMP.EMPNM LIKE CONCAT('%', $EMPCD ,'%')
          )
      AND LOGINTIME BETWEEN CONCAT(LEFT($SDATE, 10), ' 00:00:00') AND CONCAT(LEFT($EDATE, 10), ' 23:59:59')
      AND IP LIKE CONCAT('%', $IP ,'%')
    ORDER BY LOGINTIME DESC;

-- ****************************************************************************
END CASE; END