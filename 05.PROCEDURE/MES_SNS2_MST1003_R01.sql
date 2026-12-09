CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST1003_R01(
-- *****************************************************************************
-- Comment: 공정라우팅
-- Create: 2024-02-22 13:50: 김영철
-- Modify: 2024-08-01 13:50: 김영철
-- *****************************************************************************
  IN $FACTORYCD VARCHAR(20), 
  IN $ROUTCD VARCHAR(20), 
  IN $ROUTNM VARCHAR(20),
  IN $ITEMID VARCHAR(20),
  IN $USEYN VARCHAR(1),
  IN $CALLTYPE VARCHAR(50), 
  IN $KEYWORD VARCHAR(1000)
  )
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  CASE $CALLTYPE
-- ****************************************************************************
  WHEN 'SEL_ROUT_MATCH' THEN
  
    SELECT 
      CAST(A.ITEMID AS CHAR) AS ITEMID, A.ROUTCD, A.BASEYN, A.FACTORYCD, 
      A.PLAN_RT, A.LOT_FIT, A.LOT_MIN, A.LOT_MAX, 
      C.USEYN,
      A.SDT, A.EDT, A.REMARK, A.REMP, A.RTIME
      FROM MSTROUT_MATCH AS A 
      INNER JOIN MSTFACTORY AS B ON A.FACTORYCD = B.FACTORYCD
      INNER JOIN MSTROUT AS C ON A.ROUTCD = C.ROUTCD
      WHERE B.FACTORYCD LIKE CONCAT('%', $FACTORYCD, '%')
        AND A.ITEMID LIKE CONCAT('%', $ITEMID, '%')
        AND C.USEYN = $USEYN
    ORDER BY A.ROUTCD, A.ITEMID, A.FACTORYCD, C.USEYN;

-- ****************************************************************************
  WHEN 'SEL_ROUT' THEN
  
    SELECT 
      ROUTCD, ROUTNM, ROUT_BC, MSTROUT.FACTORYCD, MSTROUT.USEYN,
      SDT, EDT, ENTID, MSTROUT.REMARK, MSTROUT.REMP, MSTROUT.RTIME
      FROM MSTROUT 
      WHERE MSTROUT.FACTORYCD LIKE CONCAT('%', $FACTORYCD, '%')
        AND ROUTCD = $ROUTCD
    ORDER BY ROUTCD, USEYN;


-- ****************************************************************************
  WHEN 'SEL_ROUT_DETAIL' THEN
  
    SELECT 
      ROUTCD, ROUTSEQ, PRCCD, FACTORYCD, 
      LINCD, EQMCD, ENTYN, ENDYN, 
      AUTOYN, OUTYN, INSPC_BC, READTIME, 
      SDT, EDT, REMARK, REMP, RTIME
      FROM MSTROUT_DETAIL
      WHERE ROUTCD = $ROUTCD
    ORDER BY ROUTCD, ROUTSEQ;

-- ****************************************************************************
  END CASE;
END