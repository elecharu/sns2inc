CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD7001_R01(
-- *****************************************************************************
-- Comment: 단말기정보관리
-- Create: 2023-11-23 11:30: 김영철
-- Modify: 2024-06-28 14:30: 박제홍      작업장 추가
--         2024-09-13 11:20: 박제홍      외주처여부 추가
-- *****************************************************************************
  IN $TMLCD         VARCHAR(20),    -- 단말기 코드
  IN $TMLNM         VARCHAR(100),   -- 단말기 이름
  IN $SORTNO        DECIMAL(20, 0), -- 순번
  IN $FACTORYCD     VARCHAR(10),    -- 공장
  IN $WARECD        VARCHAR(10),    -- 창고
  IN $IPADDR        VARCHAR(100),   -- IP 주소
  IN $MACADDR       VARCHAR(100),   -- MAC 주소
  IN $EQMYN         VARCHAR(1),     -- 설비 연동
  IN $REMARK        VARCHAR(1000),  -- 비고
  IN $LINECD        VARCHAR(20),    -- 작업장
  IN $OSCYN         VARCHAR(1),     -- 외주처여부

  IN $TMLCD_LIST    MEDIUMTEXT,     -- 리스트 - 단말기 코드
  IN $TMLNM_LIST    MEDIUMTEXT,     -- 리스트 - 단말기 이름
  IN $SORTNO_LIST   MEDIUMTEXT,     -- 리스트 - 순번
  IN $FACTORYCD_LIST MEDIUMTEXT,     -- 리스트 - 공장
  IN $WARECD_LIST   MEDIUMTEXT,     -- 리스트 - 창고
  IN $IPADDR_LIST   MEDIUMTEXT,     -- 리스트 - IP 주소
  IN $MACADDR_LIST  MEDIUMTEXT,     -- 리스트 - MAC 주소
  IN $EQMYN_LIST    MEDIUMTEXT,     -- 리스트 - 설비 연동
  IN $REMARK_LIST   MEDIUMTEXT,     -- 리스트 - 비고
  IN $LINE_LIST     MEDIUMTEXT,     -- 리스트 - 작업장
  IN $OSC_LIST      MEDIUMTEXT,     -- 리스트 - 외주처여부
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y'; 
-- *****************************************************************************
  DECLARE _$TMLCD   VARCHAR(20);
  DECLARE _$TMLNM   VARCHAR(100);
  DECLARE _$SORTNO  DECIMAL(20, 0);
  DECLARE _$FACTORYCD VARCHAR(10);
  DECLARE _$WARECD  VARCHAR(10);
  DECLARE _$IPADDR  VARCHAR(100);
  DECLARE _$MACADDR VARCHAR(100);
  DECLARE _$EQMYN   VARCHAR(1);
  DECLARE _$REMARK  VARCHAR(1000);

  DECLARE _$LINECD  VARCHAR(20);
  DECLARE _$OSCYN VARCHAR(1);
-- ****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
-- 단말기 정보 조회

WHEN 'LIST_MSTTML' THEN

  SELECT
    MT.TMLCD,   MT.TMLNM,     CASE WHEN   MT.SORTNO > 0 THEN MT.SORTNO END AS SORTNO,
    MT.FACTORYCD,   MT.WARECD, MT.LINECD,  MT.OSCYN,
    MT.IPADDR,  MT.MACADDR,     MT.EQMYN,     MT.REMARK
    FROM MSTTML AS MT
    WHERE (MT.TMLCD    LIKE CONCAT('%', $KEYWORD, '%')
      OR  MT.TMLNM    LIKE CONCAT('%', $KEYWORD, '%'))
--       OR  MT.FACTORYCD    LIKE CONCAT('%', $KEYWORD, '%')
--       OR  MT.WARECD   LIKE CONCAT('%', $KEYWORD, '%')
--       OR  MT.IPADDR   LIKE CONCAT('%', $KEYWORD, '%')
--       OR  MT.MACADDR  LIKE CONCAT('%', $KEYWORD, '%')
--       OR  MT.REMARK   LIKE CONCAT('%', $KEYWORD, '%')
      AND MT.FACTORYCD = '07'
    ORDER BY MT.SORTNO, MT.TMLCD;

-- ****************************************************************************
-- 단말기 정보 추가

WHEN 'ADD_MSTTML' THEN

  -- 단말기 코드 빈 값 체크
  IF $TMLCD = '' THEN 
    CALL COMERR('단말기코드가 비어있습니다.');
    LEAVE PROC;
  END IF;

  -- 단말기 코드 중복 체크
  IF EXISTS (
    SELECT *
      FROM MSTTML AS MT
      WHERE MT.TMLCD = $TMLCD
  ) THEN
    CALL COMERR('이미 등록된 단말기 코드입니다.');
    LEAVE PROC;
  END IF;

  -- 등록
  INSERT INTO MSTTML (
    TMLCD,    TMLNM,  SORTNO,   FACTORYCD,  WARECD,   LINECD,
    OSCYN,
    IPADDR,   MACADDR,  EQMYN,  REMARK
    ) VALUES (
    $TMLCD,   $TMLNM, $SORTNO,  $FACTORYCD, $WARECD,  $LINECD,
    $OSCYN,
    $IPADDR,  $MACADDR, $EQMYN, $REMARK
    );

-- ****************************************************************************
-- 단말기 정보 저장

WHEN 'UP_MSTTML' THEN

  WHILE LENGTH($TMLCD_LIST) > 0 DO
    CALL COMSPLIT($TMLCD_LIST,    _$TMLCD);
    CALL COMSPLIT($TMLNM_LIST,    _$TMLNM);
    CALL COMSPLIT($SORTNO_LIST,   _$SORTNO);
    CALL COMSPLIT($FACTORYCD_LIST, _$FACTORYCD);
    CALL COMSPLIT($WARECD_LIST,   _$WARECD);
    CALL COMSPLIT($LINE_LIST,     _$LINECD);
    CALL COMSPLIT($OSC_LIST,     _$OSCYN);
    CALL COMSPLIT($IPADDR_LIST,   _$IPADDR);
    CALL COMSPLIT($MACADDR_LIST,  _$MACADDR);
    CALL COMSPLIT($EQMYN_LIST,    _$EQMYN);
    CALL COMSPLIT($REMARK_LIST,   _$REMARK);

    -- 업데이트
    UPDATE MSTTML SET
      TMLNM   = _$TMLNM,
      SORTNO  = _$SORTNO,
      FACTORYCD = _$FACTORYCD,
      WARECD  = _$WARECD,
      LINECD  = _$LINECD,
      OSCYN   = _$OSCYN,
      IPADDR  = _$IPADDR, 
      MACADDR = _$MACADDR, 
      EQMYN   = _$EQMYN, 
      REMARK  = _$REMARK,
      MTIME   = CALLTIME(),
      MEMP    = CALLEMP(),
      MPRG    = CALLPRG()
      WHERE TMLCD = _$TMLCD;

  END WHILE;
  
-- ****************************************************************************
-- 단말기 정보 삭제

WHEN 'DEL_MSTTML' THEN

  WHILE LENGTH($TMLCD_LIST) > 0 DO
    CALL COMSPLIT($TMLCD_LIST, _$TMLCD);

    DELETE MSTTML
      FROM MSTTML
      WHERE TMLCD = _$TMLCD;

  END WHILE;  

-- ****************************************************************************
END CASE; END