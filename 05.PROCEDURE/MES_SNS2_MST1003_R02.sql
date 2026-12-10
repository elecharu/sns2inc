CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST1003_R02(
-- *****************************************************************************
-- Comment: 비가동코드정보
-- Create: 2024-02-22 13:50: 김영철
-- Modify: 2024-05-07 14:21: 김영철
-- *****************************************************************************

  IN $FACTORYCD VARCHAR(20),  -- 공장코드
  IN $LINECD VARCHAR(20),  
  IN $CALLTYPE VARCHAR(50),   
  IN $USEYN VARCHAR(1),
  IN $KEYWORD VARCHAR(1000)

  )
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************
  CASE $CALLTYPE
-- ****************************************************************************
  WHEN 'SEL_NON' THEN
  
    SELECT 
      MSTNON.NONCD, MSTNON.NONNM, MSTNON.PLANYN, MSTNON.STOPYN, 
      MSTNON.SPEEDYN, MSTNON.BADYN, MSTNON.NONGROUPCD1, MSTNON.NONGROUPCD2, 
      MSTNON.USEYN, MSTNON.REMARK, MSTNON.REMP, MSTNON.RTIME, 
      MSTNON.MEMP, MSTNON.MTIME, MSTNON.FACTORYCD
      FROM MSTNON 
      INNER JOIN MSTLINE
        ON MSTLINE.LINECD = MSTNON.LINECD
      WHERE MSTNON.FACTORYCD LIKE CONCAT('%', $FACTORYCD, '%')
        AND MSTNON.LINECD LIKE CONCAT('%', $LINECD, '%')
        AND MSTNON.USEYN = $USEYN
    GROUP BY MSTNON.NONCD
    ORDER BY MSTNON.NONGROUPCD1, NONCD;

-- ****************************************************************************
  END CASE;
END