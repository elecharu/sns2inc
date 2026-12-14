CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST1004_R01(
-- *****************************************************************************
-- Comment: 설비별 생기팀 호출사원 정보
-- Create: 2026-10-20 17:51: 김영철
-- Modify: 2026-10-27: 조회조건 공장·작업장·사원 추가 (LIST_EQM_CALLEMP)
--         2026-11-24: 한성수 호출사원 작업장 기준 등록·조회로 변경
--         2026-11-25: 한성수 이미 등록된 호출사원 안내를 한 번에 모아서 표시, 등록 팝업 사원 목록 사원코드 순 정렬
--         2026-12-01: 한성수 작업장 구분 삭제 (호출사원 전체 공통, 사원 기준 등록·중복확인·수정·삭제)
--         2026-12-02: 한성수 등록 팝업 사원 목록에서 이미 등록된 호출사원 제외
--         2026-12-14: 한성수 없는 사원 오류에 사원코드 표시, 지연시간 수정 시 수정일시·수정자 기록(등록일시 유지)
-- *****************************************************************************

  IN $FACTORYCD       VARCHAR(10),       -- 공장
  IN $EQMCD           VARCHAR(20),
  IN $LINECD          VARCHAR(20),
  IN $EMPCD           VARCHAR(20),

  IN $EMPCD_LIST      MEDIUMTEXT,        -- 선택 사원CD 목록
  IN $EQMCD_LIST      MEDIUMTEXT,
  IN $DELAYMIN_ARRIVE_LIST      MEDIUMTEXT,
  IN $DELAYMIN_REPAIR_LIST      MEDIUMTEXT,

  IN $EQMTP           VARCHAR(10),       -- 설비구분
  IN $EQMGROUP1       VARCHAR(10),       -- 설비대분류
  IN $EQMGROUP2       VARCHAR(10),       -- 설비중분류
  IN $EQMGROUP3       VARCHAR(10),       -- 설비소분류
  IN $FANO            VARCHAR(50),       -- 설비번호

  IN $DELAYMIN_ARRIVE DECIMAL(20, 0),    -- 호출도착 지연시간(분)
  IN $DELAYMIN_REPAIR DECIMAL(20, 0),    -- 수리종료 지연시간(분)

  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';

  DECLARE _$EMPCD     VARCHAR(100) DEFAULT '';
  DECLARE _$DELAYMIN_ARRIVE VARCHAR(100) DEFAULT '';
  DECLARE _$DELAYMIN_REPAIR VARCHAR(100) DEFAULT '';
  DECLARE _$CHK_LIST  MEDIUMTEXT   DEFAULT '';
  DECLARE _$DUPNM     VARCHAR(2000) DEFAULT '';

-- *****************************************************************************
  CASE $CALLTYPE
-- ****************************************************************************
  WHEN 'LIST_EQM_CALLEMP' THEN

    -- 작업장 구분 없음 (EQMCD 미사용)
    SELECT
        MSTEMP.EMPCD
      , MSTEMP.EMPNM
      , DELAYMIN_ARRIVE
      , DELAYMIN_REPAIR
      FROM MSTEQM_CALLEMP
      INNER JOIN MSTEMP ON MSTEQM_CALLEMP.EMPCD = MSTEMP.EMPCD
      WHERE (IFNULL($EMPCD, '') = '' OR MSTEQM_CALLEMP.EMPCD = $EMPCD)
    ORDER BY MSTEMP.EMPCD;

-- ****************************************************************************
  WHEN 'LIST_EMP' THEN

    -- 이미 등록된 호출사원 제외
    SELECT
        MSTEMP.EMPCD
      , MSTEMP.EMPNM
      , MSTDEPT.DEPTNM AS DEPTCD
      FROM MSTEMP
      INNER JOIN MSTDEPT ON MSTEMP.DEPTCD = MSTDEPT.DEPTCD
      LEFT JOIN MSTEQM_CALLEMP ON MSTEMP.EMPCD = MSTEQM_CALLEMP.EMPCD
      WHERE MSTEMP.EMPCD LIKE CONCAT('%', $EMPCD, '%')
        AND MSTEMP.EMPID <> ''
        AND MSTEMP.DEPTCD = '44F30'
        AND MSTEQM_CALLEMP.EMPCD IS NULL
      ORDER BY MSTEMP.EMPCD;

-- ****************************************************************************
  WHEN 'INS_EQM_CALLEMP' THEN

    IF IFNULL($EMPCD_LIST, '') = '' THEN
      CALL COMERR('등록할 사원이 없습니다.');
      LEAVE PROC;
    END IF;

    -- 사원 확인 및 이미 등록된 사원 모으기 (한 번에 안내)
    SET _$CHK_LIST = $EMPCD_LIST;
    WHILE IFNULL(_$CHK_LIST, '') <> '' DO
      CALL COMSPLIT(_$CHK_LIST, _$EMPCD);

      -- 사원코드 확인
      IF NOT EXISTS (SELECT 1 FROM MSTEMP WHERE EMPCD = _$EMPCD LIMIT 1) THEN
        CALL COMERR(CONCAT('사원(', _$EMPCD, ')을 찾을 수 없습니다.'));
        LEAVE PROC;
      END IF;

      -- 중복 확인 (작업장 구분 없이 사원 기준)
      IF EXISTS(
        SELECT 1
          FROM MSTEQM_CALLEMP
         WHERE EMPCD = _$EMPCD) THEN
        SET _$DUPNM = CONCAT(_$DUPNM, IF(_$DUPNM = '', '', ', '), GPCD('EMPCD', _$EMPCD));
      END IF;
    END WHILE;

    IF _$DUPNM <> '' THEN
      CALL COMERR(CONCAT('이미 등록된 호출사원입니다. (', _$DUPNM, ')'));
      LEAVE PROC;
    END IF;

    -- 바깥 루프 : 사원
    WHILE IFNULL($EMPCD_LIST, '') <> '' DO
      CALL COMSPLIT($EMPCD_LIST, _$EMPCD);

      -- 작업장 구분 없음: EQMCD는 빈 값
      INSERT INTO MSTEQM_CALLEMP(
        EQMCD, EMPCD, DELAYMIN_ARRIVE, DELAYMIN_REPAIR,
        RTIME, REMP, RPRG)
        VALUES(
        '', _$EMPCD, IFNULL($DELAYMIN_ARRIVE, 0), IFNULL($DELAYMIN_REPAIR, 0),
        CALLTIME(), CALLEMP(), CALLPRG()
      );
    END WHILE;

-- ****************************************************************************
  WHEN 'UPD_EQM_CALLEMP' THEN

    IF IFNULL($EMPCD_LIST, '') = '' THEN
      CALL COMERR('수정할 호출사원이 없습니다.');
      LEAVE PROC;
    END IF;

    -- 바깥 루프 : 사원
    WHILE IFNULL($EMPCD_LIST, '') <> '' DO
      CALL COMSPLIT($EMPCD_LIST, _$EMPCD);
      CALL COMSPLIT($DELAYMIN_ARRIVE_LIST, _$DELAYMIN_ARRIVE);
      CALL COMSPLIT($DELAYMIN_REPAIR_LIST, _$DELAYMIN_REPAIR);

      -- 호출사원 지연시간 수정
      UPDATE MSTEQM_CALLEMP
         SET DELAYMIN_ARRIVE = IFNULL(_$DELAYMIN_ARRIVE, 0),
             DELAYMIN_REPAIR = IFNULL(_$DELAYMIN_REPAIR, 0),
             MTIME = CALLTIME(),
             MEMP = CALLEMP(),
             MPRG = CALLPRG()
       WHERE EMPCD = _$EMPCD;

    END WHILE;

-- ****************************************************************************
WHEN 'DEL_EQM_CALLEMP' THEN

    IF IFNULL($EMPCD_LIST, '') = '' THEN
      CALL COMERR('삭제할 호출사원을 선택하세요.');
      LEAVE PROC;
    END IF;

    WHILE IFNULL($EMPCD_LIST, '') <> '' DO
      CALL COMSPLIT($EMPCD_LIST, _$EMPCD);

      DELETE FROM MSTEQM_CALLEMP
       WHERE EMPCD = _$EMPCD;

    END WHILE;

-- ****************************************************************************
  END CASE;
END
