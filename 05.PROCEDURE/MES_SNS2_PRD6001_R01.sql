CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD6001_R01(
-- *****************************************************************************
-- Comment: 설비 일상점검 항목 등록 (EQM1001_R02 정기점검 항목 등록과 동일, CHKTP = '01' 일상점검)
-- Create: 2026-10-23 10:10:
-- Modify: 2026-12-14 신정수 SAVE_MSTCHKKND: 설비점검계획에 등록된 항목도 수정 가능 (계획·실적은 등록 당시 값을 따로 저장해서 영향 없음,
--                           고친 값은 이후 계획에 추가하는 항목부터 적용). 파라미터 변경 없음
--         2026-12-14 신정수 DELETE_MSTCHKKND: 계획 등록·점검실적 있는 항목도 삭제 가능 (계획·실적은 등록 당시 값을 따로 저장)
--                           ADD_MSTCHKKND: 지운 코드가 계획·실적에 남아 있으면 같은 코드로 다시 등록 못 함 (다른 뜻의 항목과 섞이지 않게). 파라미터 변경 없음
-- *****************************************************************************
  IN $CHKTP         VARCHAR(20),
  IN $CHKKNDCD      VARCHAR(100),
  IN $CHKKNDNM      VARCHAR(1000),
  IN $CHKLOC        VARCHAR(100),
  IN $CHKMTH        VARCHAR(100),
  IN $CHKVALTP      VARCHAR(100),
  IN $SORTNO        DECIMAL(20, 8),
  IN $USEYN         VARCHAR(1),
  IN $REMARK        VARCHAR(1000),
  IN $CHKCYCLE      VARCHAR(20),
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
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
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
  WHERE MSTCHKKND.CHKTP = '01'
    AND (MSTCHKKND.CHKKNDCD LIKE CONCAT('%', $KEYWORD, '%')
      OR MSTCHKKND.CHKKNDNM LIKE CONCAT('%', $KEYWORD, '%'))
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

  -- 점검코드는 일상/정기 구분 없이 MSTCHKKND 전체에서 중복 불가
  IF EXISTS (SELECT 1 FROM MSTCHKKND WHERE CHKKNDCD = $CHKKNDCD ) THEN
      CALL COMERR('이미 등록되는 점검코드 입니다.');
      LEAVE PROC;
  END IF;

  -- 2026-12-14 지운 점검코드가 설비점검계획·점검실적에 남아 있으면 다시 쓰지 않음 (예전 계획·실적과 다른 뜻의 항목이 같은 코드로 섞임)
  IF EXISTS (SELECT 1 FROM MSTEQMREV_DETAIL WHERE CHKKNDCD = $CHKKNDCD LIMIT 1)
     OR EXISTS (SELECT 1 FROM CHKRSTEQMKND WHERE CHKKNDCD = $CHKKNDCD LIMIT 1) THEN
      CALL COMERR('설비점검계획이나 점검실적에 남아 있는 점검코드입니다. 다른 점검코드를 입력하세요.');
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
    WHERE CHKTP = '01';
  END IF;

  INSERT INTO MSTCHKKND (
    CHKKNDCD, CHKKNDNM, CHKTP, CHKCYCLE,
    CHKLOC, CHKMTH, CHKVALTP,
    SORTNO, USEYN, REMARK,
    RTIME, REMP, RPRG
    ) VALUES (
    $CHKKNDCD, $CHKKNDNM, '01', $CHKCYCLE,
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

    -- 2026-12-14 설비점검계획에 등록된 항목도 수정 가능 (계획 MSTEQMREV_DETAIL·실적 CHKRSTEQMKND 는 등록 당시 점검명·점검항목 등을 따로 저장)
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
      AND CHKTP = '01'
    ;
  END WHILE;

-- ****************************************************************************
WHEN 'DELETE_MSTCHKKND' THEN

  WHILE LENGTH($CHKKNDCD_LIST) > 0 DO

    CALL COMSPLIT($CHKKNDCD_LIST, _$CHKKNDCD);

    -- 2026-12-14 설비점검계획에 등록된 항목·점검실적이 있는 항목도 삭제 가능
    --            (계획·실적은 등록 당시 점검명 등을 따로 저장. 이미 등록된 계획은 계속 쓰고, 계획에 새로 추가만 못 함)
    DELETE FROM MSTCHKKND WHERE CHKKNDCD = _$CHKKNDCD AND CHKTP = '01';

  END WHILE;


-- ****************************************************************************
END CASE; END
