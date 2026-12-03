CREATE DEFINER=`root`@`%`
PROCEDURE `MES_SNS2`.`MST1006_R01`(
-- *****************************************************************************
-- Comment: 설비고장율 목표관리
-- Create: 	2026-11-26  	생성 			한성수
-- Modify: 	2026-11-26 					한성수	목표년도별 라인 목표(LIST_LINE·SAVE_LINE)·라인 설비별 목표(LIST_EQM·SAVE_EQM) 조회·저장 (목표 점유율·년 목표 비가동시간, 둘 다 비우면 목표 삭제)
-- Modify: 	2026-11-27 					한성수	설비 목표 년 목표 비가동시간 삭제(설비고장율 현황에서 사용 안 함), 설비 목표는 목표 점유율만 조회·저장, 라인 년 목표 비가동시간은 정수만 입력, 저장 후 선택 라인 찾기용 LINEKEY 삭제
-- Modify: 	2026-12-03 					한성수	목표 일괄등록 추가: 일괄등록 대상 목록(KEY_LIST) 파라미터, 조회 라인 전체 설비 조회(LIST_EQM_BATCH), 체크 라인 목표 일괄등록(BATCH_LINE, 비운 항목은 기존 값 유지)·체크 설비 목표 점유율 일괄등록(BATCH_EQM)
-- *****************************************************************************
  IN $SYEAR             VARCHAR(4),    -- 목표년도
  IN $LINECD            VARCHAR(10),   -- 작업장
  IN $EQMTP             VARCHAR(10),   -- 공정(설비구분)
  IN $EQMGROUP1         VARCHAR(10),   -- 라인(설비대분류)
  IN $FANO              VARCHAR(50),   -- 설비번호
  IN $GOALRATE          VARCHAR(20),   -- 목표 점유율(%), 빈 값은 미입력
  IN $GOALHR            VARCHAR(20),   -- 년 목표 비가동시간(hr, 정수), 빈 값은 미입력
  IN $KEY_LIST          MEDIUMTEXT,    -- 일괄등록 대상 목록 (라인: 작업장|공정|라인, 설비: 설비번호, » 구분)

-- *****************************************************************************
  IN $CALLTYPE          VARCHAR(50),
  IN $KEYWORD           VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  IF IFNULL($SYEAR, '') NOT REGEXP '^[0-9]{4}$' THEN
    CALL COMERR('목표년도를 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 저장 공통: 목표 점유율은 빈 값 또는 0 이상 숫자, 년 목표 비가동시간은 빈 값 또는 0 이상 정수
  IF $CALLTYPE IN ('SAVE_LINE', 'SAVE_EQM', 'BATCH_LINE', 'BATCH_EQM') THEN
    SET $GOALRATE = TRIM(IFNULL($GOALRATE, ''));
    SET $GOALHR = TRIM(IFNULL($GOALHR, ''));

    IF $GOALRATE <> '' AND $GOALRATE NOT REGEXP '^[0-9]+([.][0-9]+)?$' THEN
      CALL COMERR('목표 점유율은 0 이상 숫자로 입력하세요.');
      LEAVE PROC;
    END IF;

    IF $GOALHR <> '' AND $GOALHR NOT REGEXP '^[0-9]+$' THEN
      CALL COMERR('년 목표 비가동시간은 0 이상 정수로 입력하세요.');
      LEAVE PROC;
    END IF;
  END IF;

  -- 일괄등록 공통: 대상 목록은 FIND_IN_SET 비교용 쉼표 구분으로 변환, 체크한 대상이 있어야 함
  IF $CALLTYPE IN ('LIST_EQM_BATCH', 'BATCH_LINE', 'BATCH_EQM') THEN
    SET $KEY_LIST = REPLACE(IFNULL($KEY_LIST, ''), '»', ',');

    IF REPLACE($KEY_LIST, ',', '') = '' THEN
      CALL COMERR('일괄등록할 대상을 체크하세요.');
      LEAVE PROC;
    END IF;
  END IF;

  IF $CALLTYPE = 'BATCH_LINE' AND $GOALRATE = '' AND $GOALHR = '' THEN
    CALL COMERR('목표 점유율 또는 년 목표 비가동시간을 입력하세요.');
    LEAVE PROC;
  END IF;

  IF $CALLTYPE = 'BATCH_EQM' AND $GOALRATE = '' THEN
    CALL COMERR('목표 점유율을 입력하세요.');
    LEAVE PROC;
  END IF;

-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'LIST_LINE' THEN -- 라인별 목표 조회 (2공장 사용 설비의 작업장·공정·라인)

    SELECT $SYEAR AS SYEAR,
           LINE_LIST.LINECD,
           LINE_LIST.EQMTP,
           LINE_LIST.EQMGROUP1,
           CAST(MSTEQM_FAILGOAL_LINE.GOALRATE AS DOUBLE) AS GOALRATE,
           MSTEQM_FAILGOAL_LINE.GOALHR
    FROM (
      SELECT LINECD, EQMTP, EQMGROUP1
      FROM MSTEQM
      WHERE FACTORYCD = '07'
        AND USEYN = 'Y'
        AND LINECD <> ''
        AND EQMTP <> ''
        AND EQMGROUP1 <> ''
        AND ($LINECD = '' OR LINECD = $LINECD)
        AND ($EQMTP = '' OR EQMTP = $EQMTP)
        AND ($EQMGROUP1 = '' OR EQMGROUP1 = $EQMGROUP1)
      GROUP BY LINECD, EQMTP, EQMGROUP1
    ) LINE_LIST
    LEFT JOIN MSTEQM_FAILGOAL_LINE
      ON MSTEQM_FAILGOAL_LINE.SYEAR = $SYEAR
     AND MSTEQM_FAILGOAL_LINE.LINECD = LINE_LIST.LINECD
     AND MSTEQM_FAILGOAL_LINE.EQMTP = LINE_LIST.EQMTP
     AND MSTEQM_FAILGOAL_LINE.EQMGROUP1 = LINE_LIST.EQMGROUP1
    ORDER BY LINE_LIST.LINECD, LINE_LIST.EQMTP, LINE_LIST.EQMGROUP1;

-- *****************************************************************************

  WHEN 'LIST_EQM' THEN -- 선택 라인의 설비별 목표 조회

    SELECT $SYEAR AS SYEAR,
           MSTEQM.FANO,
           MSTEQM.EQMNM,
           CAST(MSTEQM_FAILGOAL.GOALRATE AS DOUBLE) AS GOALRATE
    FROM MSTEQM
    LEFT JOIN MSTEQM_FAILGOAL
      ON MSTEQM_FAILGOAL.SYEAR = $SYEAR
     AND MSTEQM_FAILGOAL.FANO = MSTEQM.FANO
    WHERE MSTEQM.FACTORYCD = '07'
      AND MSTEQM.USEYN = 'Y'
      AND MSTEQM.LINECD = $LINECD
      AND MSTEQM.EQMTP = $EQMTP
      AND MSTEQM.EQMGROUP1 = $EQMGROUP1
    ORDER BY MSTEQM.FANO;

-- *****************************************************************************

  WHEN 'SAVE_LINE' THEN -- 라인 목표 저장 (목표 점유율·년 목표 비가동시간 둘 다 비우면 목표 삭제)

    IF $GOALRATE = '' AND $GOALHR = '' THEN
      DELETE FROM MSTEQM_FAILGOAL_LINE
      WHERE SYEAR = $SYEAR
        AND LINECD = $LINECD
        AND EQMTP = $EQMTP
        AND EQMGROUP1 = $EQMGROUP1;
    ELSE
      INSERT INTO MSTEQM_FAILGOAL_LINE (
        SYEAR, LINECD, EQMTP, EQMGROUP1, GOALRATE, GOALHR,
        RTIME, REMP, RPRG
      ) VALUES (
        $SYEAR, $LINECD, $EQMTP, $EQMGROUP1, NULLIF($GOALRATE, ''), NULLIF($GOALHR, ''),
        CALLTIME(), CALLEMP(), CALLPRG()
      )
      ON DUPLICATE KEY UPDATE
        GOALRATE = VALUES(GOALRATE),
        GOALHR   = VALUES(GOALHR),
        MTIME    = CALLTIME(),
        MEMP     = CALLEMP(),
        MPRG     = CALLPRG();
    END IF;

-- *****************************************************************************

  WHEN 'SAVE_EQM' THEN -- 설비 목표 저장 (목표 점유율 비우면 목표 삭제)

    IF $GOALRATE = '' THEN
      DELETE FROM MSTEQM_FAILGOAL
      WHERE SYEAR = $SYEAR
        AND FANO = $FANO;
    ELSE
      INSERT INTO MSTEQM_FAILGOAL (
        SYEAR, FANO, GOALRATE,
        RTIME, REMP, RPRG
      ) VALUES (
        $SYEAR, $FANO, $GOALRATE,
        CALLTIME(), CALLEMP(), CALLPRG()
      )
      ON DUPLICATE KEY UPDATE
        GOALRATE = VALUES(GOALRATE),
        MTIME    = CALLTIME(),
        MEMP     = CALLEMP(),
        MPRG     = CALLPRG();
    END IF;

-- *****************************************************************************

  WHEN 'LIST_EQM_BATCH' THEN -- 설비 일괄등록 대상: 조회된 라인 전체의 설비별 목표

    SELECT MSTEQM.LINECD,
           MSTEQM.EQMTP,
           MSTEQM.EQMGROUP1,
           MSTEQM.FANO,
           MSTEQM.EQMNM,
           CAST(MSTEQM_FAILGOAL.GOALRATE AS DOUBLE) AS GOALRATE
    FROM MSTEQM
    LEFT JOIN MSTEQM_FAILGOAL
      ON MSTEQM_FAILGOAL.SYEAR = $SYEAR
     AND MSTEQM_FAILGOAL.FANO = MSTEQM.FANO
    WHERE MSTEQM.FACTORYCD = '07'
      AND MSTEQM.USEYN = 'Y'
      AND FIND_IN_SET(CONCAT(MSTEQM.LINECD, '|', MSTEQM.EQMTP, '|', MSTEQM.EQMGROUP1), $KEY_LIST) > 0
    ORDER BY MSTEQM.LINECD, MSTEQM.EQMTP, MSTEQM.EQMGROUP1, MSTEQM.FANO;

-- *****************************************************************************

  WHEN 'BATCH_LINE' THEN -- 체크 라인 목표 일괄등록 (비운 항목은 기존 값 유지)

    INSERT INTO MSTEQM_FAILGOAL_LINE (
      SYEAR, LINECD, EQMTP, EQMGROUP1, GOALRATE, GOALHR,
      RTIME, REMP, RPRG
    )
    SELECT $SYEAR, LINE_LIST.LINECD, LINE_LIST.EQMTP, LINE_LIST.EQMGROUP1, NULLIF($GOALRATE, ''), NULLIF($GOALHR, ''),
           CALLTIME(), CALLEMP(), CALLPRG()
    FROM (
      SELECT LINECD, EQMTP, EQMGROUP1
      FROM MSTEQM
      WHERE FACTORYCD = '07'
        AND USEYN = 'Y'
        AND FIND_IN_SET(CONCAT(LINECD, '|', EQMTP, '|', EQMGROUP1), $KEY_LIST) > 0
      GROUP BY LINECD, EQMTP, EQMGROUP1
    ) LINE_LIST
    ON DUPLICATE KEY UPDATE
      GOALRATE = IFNULL(VALUES(GOALRATE), MSTEQM_FAILGOAL_LINE.GOALRATE),
      GOALHR   = IFNULL(VALUES(GOALHR), MSTEQM_FAILGOAL_LINE.GOALHR),
      MTIME    = CALLTIME(),
      MEMP     = CALLEMP(),
      MPRG     = CALLPRG();

-- *****************************************************************************

  WHEN 'BATCH_EQM' THEN -- 체크 설비 목표 점유율 일괄등록

    INSERT INTO MSTEQM_FAILGOAL (
      SYEAR, FANO, GOALRATE,
      RTIME, REMP, RPRG
    )
    SELECT $SYEAR, EQM_LIST.FANO, $GOALRATE,
           CALLTIME(), CALLEMP(), CALLPRG()
    FROM (
      SELECT FANO
      FROM MSTEQM
      WHERE FACTORYCD = '07'
        AND USEYN = 'Y'
        AND FIND_IN_SET(FANO, $KEY_LIST) > 0
    ) EQM_LIST
    ON DUPLICATE KEY UPDATE
      GOALRATE = VALUES(GOALRATE),
      MTIME    = CALLTIME(),
      MEMP     = CALLEMP(),
      MPRG     = CALLPRG();

-- *****************************************************************************
END CASE;

END
