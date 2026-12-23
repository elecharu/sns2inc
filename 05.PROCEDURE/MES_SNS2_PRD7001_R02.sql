CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD7001_R02(
-- *****************************************************************************
-- Comment: 단말기별 자업자정보
-- Create: 2023-11-23 12:00: 김영철
-- Modify: 2026-12-22 한성수 작업자 부서명(MSTDEPT)·상태명(HR125) 조회 오류 수정, 외주 사원 소속부서(MSTEMP_OSC) 표시
-- *****************************************************************************
  IN $TMLCD         VARCHAR(20),    -- 단말기 코드
  IN $EMPCD         VARCHAR(20),    -- 사원 코드
  IN $REMARK        VARCHAR(1000),  -- 비고
  IN $TMLCD_LIST    MEDIUMTEXT,     -- 리스트 - 단말기 코드
  IN $EMPCD_LIST    MEDIUMTEXT,     -- 리스트 - 사원 코드
  IN $REMARK_LIST   MEDIUMTEXT,     -- 리스트 - 비고

-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y'; 
-- *****************************************************************************

  DECLARE _$TMLCD   VARCHAR(20);
  DECLARE _$EMPCD   VARCHAR(20);
  DECLARE _$REMARK  VARCHAR(1000);

-- ****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
-- 단말기 리스트 조회

WHEN 'LIST_MSTTML' THEN

  SELECT
    TMLCD, TMLNM,
    FACTORYCD
    FROM MSTTML
    WHERE (TMLCD LIKE CONCAT('%', $KEYWORD, '%') 
       OR FACTORYCD LIKE CONCAT('%', $KEYWORD, '%'))
    AND FACTORYCD = '07';

-- ****************************************************************************
-- 단말기별 작업자 정보 조회

WHEN 'LIST_MSTTMLEMP' THEN

  SELECT
    IFNULL(TE.TMLCD, $TMLCD) AS TMLCD,
    GPCD('TMLCD', IFNULL(TE.TMLCD, $TMLCD)) AS TMLNM,
    TE.EMPCD,
    ME.EMPNM,
    IFNULL(MSTDEPT.DEPTNM, '') AS DEPTNM,
    GPCD('HR151', ME.POSBC) AS COLONELCYNM,
    GPCD('HR125', IF(ME.STATBC <> '', ME.STATBC, ME.EMPSTT)) AS EMPSTTNM, -- 외주 사원은 EMPSTT에 저장
    TE.REMARK,
    'Y' AS REGYN
    FROM MSTTMLEMP AS TE
    LEFT JOIN MSTEMP AS ME ON TE.EMPCD = ME.EMPCD
    LEFT JOIN MSTEMP_OSC ON MSTEMP_OSC.EMPNO = ME.EMPCD
                        AND MSTEMP_OSC.USERID = ME.EMPID
    LEFT JOIN MSTDEPT ON MSTDEPT.DEPTCD = IF(ME.DEPTCD <> '', ME.DEPTCD, MSTEMP_OSC.DEPTCD) -- 외주 사원 부서는 MSTEMP_OSC에 저장
    WHERE TE.TMLCD = $TMLCD
    ORDER BY  ME.BDVCD, ME.DEPTCD = '' ASC, 
              ME.DEPTCD, 
              ME.POSBC, 
              ME.EMPNM;

-- ****************************************************************************
-- 단말기별 사원 정보 등록 (추가·수정)

WHEN 'UP_MSTTMLEMP' THEN

  WHILE LENGTH($EMPCD_LIST) > 0 DO
    CALL COMSPLIT($TMLCD_LIST,  _$TMLCD);
    CALL COMSPLIT($EMPCD_LIST,  _$EMPCD);
    CALL COMSPLIT($REMARK_LIST, _$REMARK);

    IF _$EMPCD <> '' THEN

      INSERT INTO MSTTMLEMP (
        TMLCD,      EMPCD,      REMARK,
        RTIME,      REMP,       RPRG
        ) VALUES (
        _$TMLCD,   _$EMPCD,    _$REMARK,
        CALLTIME(), CALLEMP(),  CALLPRG() 
        ) ON DUPLICATE KEY UPDATE
        TMLCD   = _$TMLCD,
        EMPCD   = _$EMPCD,
        REMARK  = _$REMARK,
        MTIME   = CALLTIME(),
        MEMP    = CALLEMP(),
        MPRG    = CALLPRG();

    END IF;

  END WHILE;

-- ****************************************************************************
-- 단말기별 사원 정보 삭제

WHEN 'DEL_MSTTMLEMP' THEN

  WHILE LENGTH($TMLCD_LIST) > 0 DO
    CALL COMSPLIT($TMLCD_LIST,  _$TMLCD);
    CALL COMSPLIT($EMPCD_LIST,  _$EMPCD);

    DELETE MSTTMLEMP
      FROM MSTTMLEMP
      WHERE EMPCD = _$EMPCD
        AND TMLCD = _$TMLCD;

  END WHILE;

-- ****************************************************************************
END CASE; END