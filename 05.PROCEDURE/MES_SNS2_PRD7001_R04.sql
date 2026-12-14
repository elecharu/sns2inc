CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD7001_R04(
-- *****************************************************************************
-- Comment: 단말기별 설비 정보
-- Create: 2023-11-23 16:46: 김영철 
-- Modify:
-- *****************************************************************************
  IN $TMLCD    VARCHAR(20),    -- 단말기 코드
  IN $BDVCD    VARCHAR(10),    -- 단말기 이름
  IN $IPADDR   VARCHAR(100),   -- IP 주소
  IN $EQMCD    VARCHAR(20),    -- 설비 코드
  IN $EQMNO    VARCHAR(100),   -- 설비호기
  IN $EQMNM    VARCHAR(100),   -- 설비명
  IN $EQMTP    VARCHAR(10),    -- 설비 유형
  IN $PRCCD    VARCHAR(10),    -- 공정 유형
  IN $EQMSPEC  VARCHAR(100),   -- 설비 규격
  IN $EQMSER   VARCHAR(100),   -- 시리얼 번호
  IN $EPOWER   DECIMAL(20,8),  -- 전력 용량 (㎾)
  IN $EVOLT    DECIMAL(20,8),  -- 사용 전류 (V)
  IN $REMARK   VARCHAR(1000),  -- 비고

  IN $TMLCD_LIST  MEDIUMTEXT,   -- 리스트 - 단말기 코드
  IN $EQMCD_LIST  MEDIUMTEXT,   -- 리스트 - 설비 코드
  IN $REMARK_LIST MEDIUMTEXT,   -- 리스트 - 비고

-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y'; 
-- *****************************************************************************

  DECLARE _$TMLCD   VARCHAR(20);
  DECLARE _$EQMCD   VARCHAR(20);
  DECLARE _$REMARK  VARCHAR(1000);

-- ****************************************************************************
CASE $CALLTYPE
-- * ***************************************************************************
WHEN 'LIST_MSTTML' THEN

    SELECT
      TMLCD, TMLNM,
      FACTORYCD
      FROM MSTTML
      WHERE (TMLCD LIKE CONCAT('%', $KEYWORD, '%')
        OR   FACTORYCD LIKE CONCAT('%', $KEYWORD, '%'))
      AND FACTORYCD = '06';

-- * ***************************************************************************
WHEN 'LIST_MSTTMLEQM' THEN

  SELECT
    MSTTMLEQM.TMLCD, MSTTMLEQM.EQMCD, MSTLINE_EQM.EQMNM, MSTLINE_EQM.EQMNO
    FROM MSTTMLEQM 
    LEFT JOIN MSTLINE_EQM ON MSTTMLEQM.EQMCD = MSTLINE_EQM.EQMCD
    WHERE MSTTMLEQM.TMLCD = $TMLCD;

-- ****************************************************************************
WHEN 'UP_MSTTMLEQM' THEN

  WHILE LENGTH($TMLCD_LIST) > 0 DO
    CALL COMSPLIT($TMLCD_LIST, _$TMLCD);
    CALL COMSPLIT($EQMCD_LIST, _$EQMCD);
    CALL COMSPLIT($REMARK_LIST, _$REMARK);

    IF _$EQMCD <> '' THEN

      INSERT INTO MSTTMLEQM (
        TMLCD,        EQMCD,        REMARK,
        RTIME,        REMP,         RPRG  
        ) VALUES (
        _$TMLCD,      _$EQMCD,      _$REMARK,
        CALLTIME(),   CALLEMP(),    CALLPRG()
        ) ON DUPLICATE KEY UPDATE
        TMLCD   = _$TMLCD,
        EQMCD   = _$EQMCD,
        REMARK  = _$REMARK,
        MTIME   = CALLTIME(),
        MEMP    = CALLEMP(),
        MPRG    = CALLPRG();

    END IF;

  END WHILE;

-- ****************************************************************************
WHEN 'DEL_MSTTMLEQM' THEN

  WHILE LENGTH($TMLCD_LIST) > 0 DO
    CALL COMSPLIT($TMLCD_LIST, _$TMLCD);
    CALL COMSPLIT($EQMCD_LIST, _$EQMCD);

    DELETE MSTTMLEQM
      FROM MSTTMLEQM
      WHERE EQMCD = _$EQMCD
        AND TMLCD = _$TMLCD;

  END WHILE; 

-- ****************************************************************************

END CASE; END