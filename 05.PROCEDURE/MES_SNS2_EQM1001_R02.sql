CREATE DEFINER=`root`@`%`
PROCEDURE `MES_SNS2`.`EQM1001_R02`(
-- *****************************************************************************
-- Comment: 설비점검항목
-- Create:  2025-06-27  생성          이대규
-- Modify:  2026-09-15  마이그레이션  한성수
--          2026-09-16                한성수  공통코드(CHKLOC·CHKMTH·CHKVALTP·CHKCYCLE) 연동 및 마이그레이션
--          2026-09-23                한성수  정기점검 항목 조회 및 CRUD 유형 고정
--          2026-10-08                한성수  점검항목 참조 검증을 REV DETAIL로 전환
--          2026-11-09                한성수  정기점검(CHKTP 02) 전용 수정·삭제 제한 및 조회 정렬순서 지정
--          2026-12-14                한성수  저장 시 등록과 같은 필수값 확인, 수정일시·수정자 기록
-- *****************************************************************************
  IN $CHKTP     VARCHAR(20),
  IN $CHKKNDCD  VARCHAR(100),
  IN $CHKKNDNM  VARCHAR(1000),
  IN $CHKLOC    VARCHAR(100),
  IN $CHKMTH    VARCHAR(100),
  IN $CHKVALTP  VARCHAR(100),
  IN $SORTNO    DECIMAL(20, 8),
  IN $USEYN     VARCHAR(1),
  IN $REMARK    VARCHAR(1000),
  IN $CHKCYCLE  VARCHAR(20),
  IN $CHKKNDCD_LIST MEDIUMTEXT,
  IN $CHKLOC_LIST   MEDIUMTEXT,
  IN $CHKKNDNM_LIST MEDIUMTEXT,
  IN $CHKMTH_LIST   MEDIUMTEXT,
  IN $CHKTP_LIST    MEDIUMTEXT,
  IN $CHKVALTP_LIST MEDIUMTEXT,
  IN $USEYN_LIST    MEDIUMTEXT,
  IN $REMARK_LIST   MEDIUMTEXT,
  IN $CHKCYCLE_LIST MEDIUMTEXT,

-- *****************************************************************************
IN  $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y'; 
-- *****************************************************************************
  DECLARE _$CHKKNDCD  VARCHAR(100);
  DECLARE _$CHKLOC    VARCHAR(100);
  DECLARE _$CHKKNDNM  VARCHAR(1000);
  DECLARE _$CHKMTH    VARCHAR(100);
  DECLARE _$CHKVALTP  VARCHAR(100);
  DECLARE _$USEYN     VARCHAR(1);
  DECLARE _$REMARK    VARCHAR(1000);
  DECLARE _$CHKCYCLE  VARCHAR(20);
CASE $CALLTYPE
-- * ***************************************************************************
WHEN 'LIST_MSTCHKKND' THEN
  SELECT 
    MSTCHKKND.CHKKNDCD,
    MSTCHKKND.CHKKNDNM,
    MSTCHKKND.CHKTP,
    MSTCHKKND.CHKLOC,
    MSTCHKKND.CHKMTH,
    MSTCHKKND.CHKVALTP,
    MSTCHKKND.CHKCYCLE,
    MSTCHKKND.SORTNO,
    MSTCHKKND.USEYN,
    MSTCHKKND.REMARK
  FROM MSTCHKKND
  WHERE MSTCHKKND.CHKTP = '02'
    AND (MSTCHKKND.CHKKNDCD LIKE CONCAT('%', $KEYWORD, '%')
      OR MSTCHKKND.CHKKNDNM LIKE CONCAT('%', $KEYWORD, '%'))
  ORDER BY MSTCHKKND.SORTNO, MSTCHKKND.CHKKNDCD
  ;

-- ****************************************************************************
WHEN 'ADD_MSTCHKKND' THEN

  IF $CHKKNDCD = '' THEN
      CALL COMERR('점검코드를 입력하세요.');
      LEAVE PROC;
  END IF;

  IF $CHKKNDNM = '' THEN
      CALL COMERR('점검명을 입력하세요.');
      LEAVE PROC;
  END IF;
  
  -- 이미 투입된 점검항목 경우 수정이 불가능
  IF EXISTS (SELECT 1 FROM MSTCHKKND WHERE CHKKNDCD = $CHKKNDCD ) THEN 
      CALL COMERR('이미 등록된 점검코드 입니다.');
      LEAVE PROC;
  END IF;
  
  IF $CHKLOC = '' THEN
    CALL COMERR('점검항목을 선택하세요.');
    LEAVE PROC;
  END IF;
    
  IF $CHKMTH = '' THEN
    CALL COMERR('점검방법을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $CHKVALTP = '' THEN
    CALL COMERR('점검값 구분을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $SORTNO = '' OR $SORTNO IS NULL THEN
    SELECT IFNULL(MAX(SORTNO), 0) + 1 INTO $SORTNO
    FROM MSTCHKKND
    WHERE CHKTP = '02';
  END IF;

  INSERT INTO MSTCHKKND (
    CHKKNDCD, CHKKNDNM, CHKTP, CHKCYCLE, 
    CHKLOC, CHKMTH, CHKVALTP, 
    SORTNO, USEYN, REMARK, 
    RTIME, REMP, RPRG
    ) VALUES (
    $CHKKNDCD, $CHKKNDNM, '02', $CHKCYCLE,
    $CHKLOC, $CHKMTH, $CHKVALTP,
    $SORTNO, $USEYN, $REMARK,
    CALLTIME(), CALLEMP(), CALLPRG());


-- ****************************************************************************
WHEN 'SAVE_MSTCHKKND' THEN
  
  WHILE LENGTH($CHKKNDCD_LIST) > 0 DO
    
    CALL COMSPLIT($CHKKNDCD_LIST, _$CHKKNDCD);
    CALL COMSPLIT($CHKLOC_LIST, _$CHKLOC);    
    CALL COMSPLIT($CHKKNDNM_LIST, _$CHKKNDNM);
    CALL COMSPLIT($CHKCYCLE_LIST, _$CHKCYCLE);
    CALL COMSPLIT($CHKMTH_LIST, _$CHKMTH);
    CALL COMSPLIT($CHKVALTP_LIST, _$CHKVALTP);
    CALL COMSPLIT($USEYN_LIST, _$USEYN);
    CALL COMSPLIT($REMARK_LIST, _$REMARK);

    -- 정기점검 항목만 수정
    IF NOT EXISTS (SELECT 1 FROM MSTCHKKND WHERE CHKKNDCD = _$CHKKNDCD AND CHKTP = '02' LIMIT 1) THEN
      CALL COMERR(CONCAT('정기점검 항목이 아닙니다. (점검코드 ', _$CHKKNDCD, ') 다시 조회해주세요.'));
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT 1 FROM MSTEQMREV_DETAIL WHERE CHKKNDCD = _$CHKKNDCD) THEN
      CALL COMERR('설비점검계획에 등록된 항목은 수정이 불가능 합니다.');
      LEAVE PROC;
    END IF;

    -- 등록(ADD_MSTCHKKND)과 같은 필수값 확인
    IF COALESCE(_$CHKKNDNM, '') = '' THEN
      CALL COMERR(CONCAT('점검명을 입력하세요. (점검코드 ', _$CHKKNDCD, ')'));
      LEAVE PROC;
    END IF;

    IF COALESCE(_$CHKLOC, '') = '' THEN
      CALL COMERR(CONCAT('점검항목을 선택하세요. (점검코드 ', _$CHKKNDCD, ')'));
      LEAVE PROC;
    END IF;

    IF COALESCE(_$CHKMTH, '') = '' THEN
      CALL COMERR(CONCAT('점검방법을 선택하세요. (점검코드 ', _$CHKKNDCD, ')'));
      LEAVE PROC;
    END IF;

    IF COALESCE(_$CHKVALTP, '') = '' THEN
      CALL COMERR(CONCAT('점검값 구분을 선택하세요. (점검코드 ', _$CHKKNDCD, ')'));
      LEAVE PROC;
    END IF;

    UPDATE MSTCHKKND SET
      CHKLOC = _$CHKLOC,
      CHKKNDNM = _$CHKKNDNM,
      CHKMTH = _$CHKMTH,
      CHKVALTP = _$CHKVALTP,
      CHKCYCLE = _$CHKCYCLE,
      USEYN = _$USEYN,
      REMARK = _$REMARK,
      MTIME = CALLTIME(),
      MEMP = CALLEMP(),
      MPRG = CALLPRG()
    WHERE
      CHKKNDCD = _$CHKKNDCD
      AND CHKTP = '02'
    ;
  END WHILE;

-- ****************************************************************************
WHEN 'DELETE_MSTCHKKND' THEN
  
  WHILE LENGTH($CHKKNDCD_LIST) > 0 DO
    
    CALL COMSPLIT($CHKKNDCD_LIST, _$CHKKNDCD);

    -- 정기점검 항목만 삭제
    IF NOT EXISTS (SELECT 1 FROM MSTCHKKND WHERE CHKKNDCD = _$CHKKNDCD AND CHKTP = '02' LIMIT 1) THEN
      CALL COMERR(CONCAT('정기점검 항목이 아닙니다. (점검코드 ', _$CHKKNDCD, ') 다시 조회해주세요.'));
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT 1 FROM MSTEQMREV_DETAIL WHERE CHKKNDCD = _$CHKKNDCD) THEN
      CALL COMERR('설비점검계획에 등록된 항목은 삭제 할 수 없습니다.');
      LEAVE PROC;
    END IF; 

    IF EXISTS (SELECT 1 FROM CHKRSTEQMKND WHERE CHKKNDCD = _$CHKKNDCD) THEN
      CALL COMERR('점검실적이 있는 항목은 삭제 할 수 없습니다.');
      LEAVE PROC;
    END IF;

    DELETE FROM MSTCHKKND WHERE CHKKNDCD = _$CHKKNDCD AND CHKTP = '02';
  
  END WHILE;


-- ****************************************************************************
END CASE; END
