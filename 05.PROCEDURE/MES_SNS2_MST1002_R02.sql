CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST1002_R02(
-- *****************************************************************************
-- Comment: 작업장정보
-- Create: 2024-02-22 13:50: 김영철
-- Modify: 2026-11-30: 신정수 주간생산계획 대상 작업장 여부(MSTLINE.WEEKPLANYN)
--           SEL_LINE 컬럼 추가, SAVE_WEEKPLAN 추가, $LINECD_LIST·$WEEKPLANYN_LIST 추가
-- *****************************************************************************
  IN $FACTORYCD VARCHAR(20),
  IN $LINECD VARCHAR(20),
  IN $USEYN VARCHAR(1),
  IN $LINECD_LIST MEDIUMTEXT,       -- 주간생산계획 대상 여부 저장 (2026-11-30)
  IN $WEEKPLANYN_LIST MEDIUMTEXT,
  IN $CALLTYPE VARCHAR(50),
  IN $KEYWORD VARCHAR(1000)
  )
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************
  DECLARE _$LINECD     VARCHAR(20);
  DECLARE _$WEEKPLANYN VARCHAR(10);
-- *****************************************************************************

  CASE $CALLTYPE
-- ****************************************************************************
  WHEN 'SEL_LINE' THEN

    SELECT
      B.FACTORYNM, A.LINECD, A.LINENM, A.FACTORYCD,
--       GPCD('CUSTCD', A.OSCCUSTCD) AS OSCCUSTCD,
      A.OSCCUSTCD,
      A.PRDDEPTCD, A.LINEGROUP, A.PRART_OUT_WH,
      A.SEMI_OUT_WH, A.PROD_OUT_WH, A.SEMI_IN_WH, A.PROD_IN_WH,
      A.DIS_OUT_WH, A.MHYN, A.USEYN, A.SDT,
      A.EDT, A.SUMWC, A.PRCCD,
      A.WEEKPLANYN    -- 주간생산계획 대상 여부 (2026-11-30)
      FROM MSTLINE AS A
      INNER JOIN MSTFACTORY AS B ON A.FACTORYCD = B.FACTORYCD
      WHERE B.FACTORYCD LIKE CONCAT('%', $FACTORYCD ,'%')
        AND A.USEYN = $USEYN
    ORDER BY A.LINECD, A.FACTORYCD;

-- ****************************************************************************
    WHEN 'SEL_LINE_PRC' THEN

    SELECT
      LINECD, GPCD('PRCCD', PRCCD) AS PRCNM,
      GPCD('WARECD', PART_OUT_WH) AS PART_OUT_WH,
      GPCD('WARECD', SEMI_OUT_WH) AS SEMI_OUT_WH,
      GPCD('WARECD', PROD_OUT_WH) AS PROD_OUT_WH,
      GPCD('WARECD', SEMI_IN_WH) AS SEMI_IN_WH,
      GPCD('WARECD', PROD_IN_WH) AS PROD_IN_WH,
      SDT, EDT, USYN, REMARK
      FROM MSTLINE_PRC
      WHERE LINECD = $LINECD
    ORDER BY PRCCD;

-- ****************************************************************************
  WHEN 'SAVE_WEEKPLAN' THEN -- 2026-11-30 주간생산계획 대상 작업장 여부 저장 (넘어온 작업장만)

    IF TRIM(IFNULL($LINECD_LIST, '')) = '' THEN
      CALL COMERR('저장할 작업장이 없습니다.');
      LEAVE PROC;
    END IF;

    WHILE LENGTH($LINECD_LIST) > 0 DO
      CALL COMSPLIT($LINECD_LIST, _$LINECD);
      CALL COMSPLIT($WEEKPLANYN_LIST, _$WEEKPLANYN);

      UPDATE MSTLINE
         SET MSTLINE.WEEKPLANYN = IF(IFNULL(_$WEEKPLANYN, '') = 'Y', 'Y', 'N')
           , MTIME = CALLTIME()
           , MEMP = CALLEMP()
           , MPRG = CALLPRG()
       WHERE MSTLINE.LINECD = _$LINECD;
    END WHILE;

-- ****************************************************************************
  END CASE;END
