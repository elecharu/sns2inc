CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TAL0001_R05(
-- *****************************************************************************
-- Comment: 설비 일상점검 등록 (태블릿)
-- Create: 2026-05-12 : 이대규
-- Modify: 2026-10-23 11:30:      2공장 기준으로 재작성 (설비=MSTEQM.FANO·FACTORYCD '07', 점검항목=일상점검 계획 최신 승인 REV, 작업장·라인 조회조건 추가)
-- Modify: 2026-11-26 LIST_PLAN_ITEM·LIST_CHKRSTEQM_EDIT 에 계획 리비전번호 REVTEXT 추가 (설비 REV, 설비그룹 REV 있으면 '(그룹 n)')
-- Modify: 2026-12-07 신정수 LIST_EQMCD 에 LINENM·EQMGROUP2NM(설비 버튼 라인명/설비중분류명/설비명), LIST_PLAN_ITEM 에 [1] 점검라인·생산품목·위치사진 추가, LIST_EQMIMG(위치사진) 추가. 파라미터 변경 없음
-- Modify: 2026-12-10 신정수 LIST_CHKRSTEQM 작업자 조건 LIKE 부분일치 → 같은 사원만 (비어 있으면 전체). 파라미터 변경 없음
-- Modify: 2026-12-14 신정수 같은 점검코드를 판정범위만 달리해 여러 줄 (순번 CHKSEQ): 조회·등록·수정·이미 등록한 항목 확인을 점검코드 + 순번으로. $CHKSEQ_LIST 파라미터 추가
-- Modify: 2026-12-16 신정수 점검기준 해석 불가 숫자 항목은 작업자가 판정을 직접 고름 (판정 칸 누르기): 등록·수정에 모든 항목 판정 저장(CHKRSTEQMKND.JUDGE Y/N, 자동판정 포함),
--                            실적 항목 조회(LIST_CHKRSTEQMKND, LIST_CHKRSTEQM_EDIT)에 MANJUDGE 추가. $JUDGE_LIST 파라미터 추가 (SYSTEM_PARAMETERS 갱신 필요)
-- Modify: 2026-12-18 신정수 LIST_PLAN_ITEM 점검주기 추가: 04 1회/Month(같은 달이면 뺌), 05 2회/주 (월,수)(월·수요일 작업일에만, 같은 작업일이면 뺌),
--                            06 1회/공구교환시(항상 표시). 이력 찾는 기간 9일 → 32일. 파라미터 변경 없음
-- Modify: 2026-12-29 김영철 LIST_EQMCD 정렬: 설비중분류명의 공정 번호(10공정·20공정·30공정…) 순 → 번호 없는 설비는 뒤로 → 설비번호(FANO). 파라미터 변경 없음
--         2026-10-23 11:50:      라인 조회조건 제거 (작업장만 사용, LIST_LINEEQM·$LINEEQMCD 삭제)
--         2026-10-23 15:24:      공정(EQMTP)·라인(EQMGROUP1) 조회조건 추가 (DC_COMBO EQMTP·EQMGROUP1 콤보 기준)
--         2026-11-26:            점검항목 조회(LIST_PLAN_ITEM, LIST_CHKRSTEQMKND, LIST_CHKRSTEQM_EDIT)에 점검기준(CHKSTD)·판정범위(STDTP, MINVAL, MAXVAL) 추가
--                                (화면에서 점검값 입력 즉시 자동판정, 판정은 저장하지 않음). 실적 조회의 점검주기는 기준정보 → 그 점검에 쓴 계획 REV
--         2026-11-26:            LIST_PLAN_ITEM: 점검주기별로 이번 기간에 이미 등록한 항목은 뺌 (01 1회/Shift 작업조, 03 1회/Day 작업일, 02 1회/Week 월~일 주)
--                                ADD_CHKRSTEQM: 계획 전체 항목을 다 입력해야 하던 검사 → 1개 이상
-- *****************************************************************************
  IN $LINECD          VARCHAR(20),      -- 조회조건 작업장
  IN $EQMTP           VARCHAR(50),      -- 조회조건 공정 (MSTEQM.EQMTP, FM100)
  IN $EQMGROUP1       VARCHAR(50),      -- 조회조건 라인 (MSTEQM.EQMGROUP1, FM113)
  IN $EQMCD           VARCHAR(20),      -- 설비 (MSTEQM.FANO)
  IN $SDATE           VARCHAR(20),
  IN $EDATE           VARCHAR(20),
  IN $EMPCD           VARCHAR(20),      -- 점검자
  IN $CHKRSTKEY       VARCHAR(20),
  IN $BASEDATE        VARCHAR(20),      -- 점검일자
  IN $DATE            VARCHAR(20),      -- 등록일자
  IN $BASETIME        VARCHAR(20),      -- 등록시간 (HH:MM)
  IN $REVCD           VARCHAR(20),      -- 적용 설비 리비전키
  IN $GRPREVCD        VARCHAR(20),      -- 적용 설비그룹 리비전키
  IN $PROBLEM         VARCHAR(1000),
  IN $SOLUTION        VARCHAR(1000),

  IN $PLANTP_LIST     MEDIUMTEXT,
  IN $CHKKNDCD_LIST   MEDIUMTEXT,
  IN $CHKSEQ_LIST     MEDIUMTEXT,       -- 순번 (같은 점검코드 여러 줄) 2026-12-14
  IN $CHKVALUE_LIST   MEDIUMTEXT,
  IN $REMARK_LIST     MEDIUMTEXT,
  IN $JUDGE_LIST      MEDIUMTEXT,       -- 판정 (Y 합격 / N 불합격, 자동판정·직접 판정 모두) 2026-12-16
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************
  DECLARE _$PLANTP     CHAR(1);
  DECLARE _$CHKKNDCD   VARCHAR(20);
  DECLARE _$CHKSEQ     VARCHAR(20);   -- 2026-12-14 순번
  DECLARE _$CHKVALUE   VARCHAR(1000);
  DECLARE _$REMARK     VARCHAR(1000);
  DECLARE _$JUDGE      VARCHAR(10);   -- 2026-12-16 판정

  DECLARE _$EQMGRP     VARCHAR(50);
  DECLARE _$REVCD      VARCHAR(20);
  DECLARE _$GRPREVCD   VARCHAR(20);
  DECLARE _$ITEMREVCD  VARCHAR(20);
  DECLARE _$CHKRSTKEY  VARCHAR(20);
  DECLARE _$ITEMCNT    INT;
  DECLARE _$ROWCNT     INT DEFAULT 0;

  DECLARE _$DAYSTART   VARCHAR(5);    -- 2026-11-26 주간 시작 (PP161100N.REF01)
  DECLARE _$NIGHTSTART VARCHAR(5);    -- 2026-11-26 야간 시작 (PP161102N.REF01)
  DECLARE _$NOW        VARCHAR(19);
  DECLARE _$NOWWD      VARCHAR(10);   -- 지금의 작업일
  DECLARE _$NOWSHIFT   CHAR(1);       -- 지금의 작업조 (D 주간 / N 야간)
  DECLARE _$NOWYW      INT;           -- 지금 작업일의 주 (월~일, YEARWEEK mode 3)
-- ****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST_EQMCD' THEN  -- 설비 목록 (2공장, 작업장·공정·라인 조건)

  SELECT
      MSTEQM.FANO AS EQMCD
    , MSTEQM.EQMNM
    -- 2026-12-07 설비 버튼 글자: 라인명 / 설비중분류명 / 설비명 (라인 = 설비가 매칭된 생산라인 MSTLINE_EQM, 없으면 설비대분류 FM113)
    , COALESCE((SELECT GROUP_CONCAT(DISTINCT MSTLINE_EQM.EQMNM ORDER BY MSTLINE_EQM.EQMNM SEPARATOR ', ')
                  FROM MSTEQM_MATCH
                  INNER JOIN MSTLINE_EQM
                    ON MSTLINE_EQM.EQMCD = MSTEQM_MATCH.EQMCD
                  WHERE MSTEQM_MATCH.FANO = MSTEQM.FANO)
             , NULLIF(GPCD('FM113', MSTEQM.EQMGROUP1), ''), IFNULL(MSTEQM.EQMGROUP1, '')) AS LINENM
    , COALESCE(NULLIF(GPCD('FM114', MSTEQM.EQMGROUP2), ''), IFNULL(MSTEQM.EQMGROUP2, '')) AS EQMGROUP2NM   -- 설비중분류
  FROM MSTEQM
  WHERE MSTEQM.FACTORYCD = '07'
    AND MSTEQM.USEYN = 'Y'
    AND ($LINECD = '' OR MSTEQM.LINECD = $LINECD)
    AND ($EQMTP = '' OR MSTEQM.EQMTP = $EQMTP)
    AND ($EQMGROUP1 = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
  -- 2026-12-29 공정 번호(설비중분류명 '10공정' 등의 앞 숫자) 순, 번호가 없으면 뒤로, 같으면 설비번호 순
  ORDER BY IF(GPCD('FM114', MSTEQM.EQMGROUP2) REGEXP '^[0-9]+공정',
              CAST(REGEXP_REPLACE(GPCD('FM114', MSTEQM.EQMGROUP2), '[^0-9].*$', '') AS UNSIGNED),
              999999)
         , MSTEQM.FANO
  ;

-- ****************************************************************************
WHEN 'LIST_CHKRSTEQM' THEN  -- 일상점검 실적 목록

  SELECT
      LEFT(CHKRSTEQM.CHKTIME, 16) AS CHKTIME
    , CHKRSTEQM.EMPCD
    , CHKRSTEQM.CHKRSTKEY
  FROM CHKRSTEQM
  WHERE CHKRSTEQM.EQMCD = $EQMCD
    AND CHKRSTEQM.CHKTP = '01'
    AND CHKRSTEQM.BASEDATE BETWEEN $SDATE AND $EDATE
    AND (IFNULL($EMPCD, '') = '' OR CHKRSTEQM.EMPCD = $EMPCD)   -- 2026-12-10 LIKE 부분일치 → 같은 사원만 (비어 있으면 전체, 점검자 NULL 실적 포함)
  ORDER BY CHKRSTEQM.CHKTIME
  ;

-- ****************************************************************************
WHEN 'LIST_CHKRSTEQMKND' THEN  -- 일상점검 실적 항목

  SELECT
      CHKRSTEQMKND.PLANTP
    , CHKRSTEQMKND.CHKKNDCD
    , CHKRSTEQMKND.CHKSEQ   -- 2026-12-14
    , CHKRSTEQMKND.CHKKNDNM
    , CHKRSTEQMKND.CHKLOC
    , CHKRSTEQMKND.CHKMTH
    , CHKRSTEQMKND.CHKVALTP
    , CHKRSTEQMKND.CHKVALUE
    -- 2026-11-26 점검주기·점검기준·판정범위는 그 점검에 쓴 계획 REV 에서 (전에는 점검주기를 기준정보 MSTCHKKND 에서)
    , IFNULL(PLAN_D.CHKCYCLE, '') AS CHKCYCLE
    , IFNULL(PLAN_D.CHKSTD, '') AS CHKSTD
    , IFNULL(PLAN_D.STDTP, '') AS STDTP
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(PLAN_D.MINVAL AS CHAR))), '') AS MINVAL
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(PLAN_D.MAXVAL AS CHAR))), '') AS MAXVAL
    , CHKRSTEQMKND.REMARK
    , CHKRSTEQMKND.JUDGE AS MANJUDGE   -- 2026-12-16 저장된 판정 (Y/N. 화면 판정 칸 JUDGE 와 겹치지 않게 MANJUDGE)
    , CHKRSTEQMKND.SORTNO
  FROM CHKRSTEQMKND
  INNER JOIN CHKRSTEQM
    ON CHKRSTEQM.CHKRSTKEY = CHKRSTEQMKND.CHKRSTKEY
  LEFT JOIN MSTEQMREV_DETAIL AS PLAN_D
    ON PLAN_D.REVCD = IF(CHKRSTEQMKND.PLANTP = 'G', CHKRSTEQM.GRPREVCD, CHKRSTEQM.REVCD)
   AND PLAN_D.CHKKNDCD = CHKRSTEQMKND.CHKKNDCD
   AND PLAN_D.CHKSEQ = CHKRSTEQMKND.CHKSEQ   -- 2026-12-14
  WHERE CHKRSTEQMKND.CHKRSTKEY = $CHKRSTKEY
  ORDER BY (CHKRSTEQMKND.PLANTP = 'G') DESC, CHKRSTEQMKND.SORTNO, CHKRSTEQMKND.CHKKNDCD, CHKRSTEQMKND.CHKSEQ
  ;

-- ****************************************************************************
WHEN 'LIST_PLAN_ITEM' THEN  -- 점검 등록 팝업: 설비그룹·설비의 최신 승인 일상점검 항목

  SET _$EQMGRP = (SELECT IFNULL(MSTEQM.EQMGUBUN, '') FROM MSTEQM
                  WHERE MSTEQM.FANO = $EQMCD AND MSTEQM.FACTORYCD = '07' AND MSTEQM.USEYN = 'Y' LIMIT 1);

  IF _$EQMGRP IS NULL THEN
    CALL COMERR('사용 중인 설비를 선택하세요.');
    LEAVE PROC;
  END IF;

  SET _$GRPREVCD = (SELECT MSTEQMREV_HEADER.REVCD FROM MSTEQMREV_HEADER
                    WHERE MSTEQMREV_HEADER.CHKTP = '01' AND MSTEQMREV_HEADER.PLANTP = 'G' AND MSTEQMREV_HEADER.PLANCD = _$EQMGRP
                      AND MSTEQMREV_HEADER.APRVSTT = 'A'
                    ORDER BY MSTEQMREV_HEADER.REVNUM DESC LIMIT 1);
  SET _$REVCD    = (SELECT MSTEQMREV_HEADER.REVCD FROM MSTEQMREV_HEADER
                    WHERE MSTEQMREV_HEADER.CHKTP = '01' AND MSTEQMREV_HEADER.PLANTP = 'E' AND MSTEQMREV_HEADER.PLANCD = $EQMCD
                      AND MSTEQMREV_HEADER.APRVSTT = 'A'
                    ORDER BY MSTEQMREV_HEADER.REVNUM DESC LIMIT 1);

  IF NOT EXISTS (SELECT 1 FROM MSTEQMREV_DETAIL WHERE MSTEQMREV_DETAIL.REVCD IN (_$GRPREVCD, _$REVCD)) THEN
    CALL COMERR('해당 설비에 승인된 일상점검 항목이 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-11-26 점검주기별로 이번 기간에 이미 점검값을 등록한 항목은 뺌
  --   01 1회/Shift = 같은 작업일 + 같은 작업조 / 03 1회/Day = 같은 작업일 / 02 1회/Week = 같은 주(월~일) / 그 밖의 값·빈값 = 항상 표시
  --   2026-12-18 04 1회/Month = 같은 달 / 05 2회/주 (월,수) = 월·수요일 작업일에만 표시, 같은 작업일 / 06 1회/공구교환시 = 항상 표시
  --              한 달을 보려고 이미 등록한 이력 찾는 기간 9일 → 32일
  --   작업조: 주간 시작(06:00)~야간 시작(16:00) 전 = 그날 주간, 야간 시작 이후 = 그날 야간, 자정~주간 시작 전 = 전날 야간 (공통코드 PP161)
  --   이력 시간은 실적 등록일시(CHKRSTEQM.CHKTIME)
  SET _$DAYSTART   = IFNULL((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161100N' LIMIT 1), '06:00');
  SET _$NIGHTSTART = IFNULL((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N' LIMIT 1), '16:00');
  SET _$NOW        = CALLTIME();
  SET _$NOWWD      = IF(SUBSTRING(_$NOW, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(_$NOW, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(_$NOW, 10));
  SET _$NOWSHIFT   = IF(SUBSTRING(_$NOW, 12, 5) >= _$DAYSTART AND SUBSTRING(_$NOW, 12, 5) < _$NIGHTSTART, 'D', 'N');
  SET _$NOWYW      = YEARWEEK(_$NOWWD, 3);

  SET _$ITEMCNT = (SELECT COUNT(*)
                     FROM MSTEQMREV_DETAIL
                     WHERE MSTEQMREV_DETAIL.REVCD IN (_$GRPREVCD, _$REVCD)
                       AND (MSTEQMREV_DETAIL.CHKCYCLE <> '05' OR DAYOFWEEK(_$NOWWD) IN (2, 4))   -- 2026-12-18 2회/주 (월,수): 월·수요일 작업일에만
                       AND NOT EXISTS (SELECT 1
                     FROM CHKRSTEQM AS DONE_H
                     INNER JOIN CHKRSTEQMKND AS DONE_K
                       ON DONE_K.CHKRSTKEY = DONE_H.CHKRSTKEY
                     WHERE DONE_H.EQMCD = $EQMCD
                       AND DONE_H.CHKTP = '01'
                       AND DONE_H.CHKTIME >= DATE_FORMAT(DATE_SUB(LEFT(_$NOW, 10), INTERVAL 32 DAY), '%Y-%m-%d')
                       AND DONE_K.PLANTP = IF(MSTEQMREV_DETAIL.REVCD = _$GRPREVCD, 'G', 'E')
                       AND DONE_K.CHKKNDCD = MSTEQMREV_DETAIL.CHKKNDCD
                       AND DONE_K.CHKSEQ = MSTEQMREV_DETAIL.CHKSEQ   -- 2026-12-14
                       AND TRIM(DONE_K.CHKVALUE) <> ''
                       AND (   (MSTEQMREV_DETAIL.CHKCYCLE = '01'   -- 1회/Shift: 같은 작업일 + 작업조
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) >= _$DAYSTART AND SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$NIGHTSTART, 'D', 'N') = _$NOWSHIFT)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '03'   -- 1회/Day: 같은 작업일
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '02'   -- 1회/Week: 같은 주 (월~일)
                                AND YEARWEEK(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 3) = _$NOWYW)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '04'   -- 2026-12-18 1회/Month: 같은 달 (작업일 기준)
                                AND LEFT(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 7) = LEFT(_$NOWWD, 7))
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '05'   -- 2026-12-18 2회/주 (월,수): 같은 작업일 (월·수요일에만 목록에 나옴)
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD))));

  IF _$ITEMCNT = 0 THEN
    CALL COMERR(CONCAT('이번 ', IF(_$NOWSHIFT = 'D', '주간', '야간'), ' 작업조(작업일 ', _$NOWWD, ')에 등록할 일상점검 항목이 없습니다.'
                      , '\n점검주기별로 이미 등록한 항목은 빠집니다. (1회/Shift: 작업조, 1회/Day: 작업일, 1회/Week: 주, 1회/Month: 달, 2회/주 (월,수): 월·수요일만)'));
    LEAVE PROC;
  END IF;

  -- 설비그룹 항목을 먼저, 설비 항목을 뒤에 표시
  SELECT
      'G' AS PLANTP
    , IFNULL(_$REVCD, '') AS REVCD
    , IFNULL(_$GRPREVCD, '') AS GRPREVCD
    , CONCAT(IFNULL((SELECT CAST(REV_H.REVNUM AS SIGNED) FROM MSTEQMREV_HEADER AS REV_H WHERE REV_H.REVCD = _$REVCD), '')
           , IFNULL(CONCAT(' (그룹 ', (SELECT CAST(REV_H.REVNUM AS SIGNED) FROM MSTEQMREV_HEADER AS REV_H WHERE REV_H.REVCD = _$GRPREVCD), ')'), '')) AS REVTEXT   -- 2026-11-26 리비전번호 (화면 표시)
    , MSTEQMREV_DETAIL.CHKKNDCD
    , MSTEQMREV_DETAIL.CHKSEQ   -- 2026-12-14
    , MSTEQMREV_DETAIL.CHKKNDNM
    , MSTEQMREV_DETAIL.CHKLOC
    , MSTEQMREV_DETAIL.CHKMTH
    , MSTEQMREV_DETAIL.CHKVALTP
    , MSTEQMREV_DETAIL.CHKCYCLE
    , MSTEQMREV_DETAIL.CHKSTD   -- 2026-11-26 점검기준·판정범위 (화면 자동판정)
    , MSTEQMREV_DETAIL.STDTP
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(MSTEQMREV_DETAIL.MINVAL AS CHAR))), '') AS MINVAL
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(MSTEQMREV_DETAIL.MAXVAL AS CHAR))), '') AS MAXVAL
    , MSTEQMREV_DETAIL.SORTNO
    , '' AS CHKVALUE
    , '' AS REMARK
  FROM MSTEQMREV_DETAIL
  WHERE MSTEQMREV_DETAIL.REVCD = _$GRPREVCD
    AND (MSTEQMREV_DETAIL.CHKCYCLE <> '05' OR DAYOFWEEK(_$NOWWD) IN (2, 4))   -- 2026-12-18 2회/주 (월,수): 월·수요일 작업일에만
    AND NOT EXISTS (SELECT 1
                     FROM CHKRSTEQM AS DONE_H
                     INNER JOIN CHKRSTEQMKND AS DONE_K
                       ON DONE_K.CHKRSTKEY = DONE_H.CHKRSTKEY
                     WHERE DONE_H.EQMCD = $EQMCD
                       AND DONE_H.CHKTP = '01'
                       AND DONE_H.CHKTIME >= DATE_FORMAT(DATE_SUB(LEFT(_$NOW, 10), INTERVAL 32 DAY), '%Y-%m-%d')
                       AND DONE_K.PLANTP = IF(MSTEQMREV_DETAIL.REVCD = _$GRPREVCD, 'G', 'E')
                       AND DONE_K.CHKKNDCD = MSTEQMREV_DETAIL.CHKKNDCD
                       AND DONE_K.CHKSEQ = MSTEQMREV_DETAIL.CHKSEQ   -- 2026-12-14
                       AND TRIM(DONE_K.CHKVALUE) <> ''
                       AND (   (MSTEQMREV_DETAIL.CHKCYCLE = '01'   -- 1회/Shift: 같은 작업일 + 작업조
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) >= _$DAYSTART AND SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$NIGHTSTART, 'D', 'N') = _$NOWSHIFT)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '03'   -- 1회/Day: 같은 작업일
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '02'   -- 1회/Week: 같은 주 (월~일)
                                AND YEARWEEK(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 3) = _$NOWYW)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '04'   -- 2026-12-18 1회/Month: 같은 달 (작업일 기준)
                                AND LEFT(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 7) = LEFT(_$NOWWD, 7))
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '05'   -- 2026-12-18 2회/주 (월,수): 같은 작업일 (월·수요일에만 목록에 나옴)
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD)))

  UNION ALL

  SELECT
      'E' AS PLANTP
    , IFNULL(_$REVCD, '') AS REVCD
    , IFNULL(_$GRPREVCD, '') AS GRPREVCD
    , CONCAT(IFNULL((SELECT CAST(REV_H.REVNUM AS SIGNED) FROM MSTEQMREV_HEADER AS REV_H WHERE REV_H.REVCD = _$REVCD), '')
           , IFNULL(CONCAT(' (그룹 ', (SELECT CAST(REV_H.REVNUM AS SIGNED) FROM MSTEQMREV_HEADER AS REV_H WHERE REV_H.REVCD = _$GRPREVCD), ')'), '')) AS REVTEXT   -- 2026-11-26 리비전번호 (화면 표시)
    , MSTEQMREV_DETAIL.CHKKNDCD
    , MSTEQMREV_DETAIL.CHKSEQ   -- 2026-12-14
    , MSTEQMREV_DETAIL.CHKKNDNM
    , MSTEQMREV_DETAIL.CHKLOC
    , MSTEQMREV_DETAIL.CHKMTH
    , MSTEQMREV_DETAIL.CHKVALTP
    , MSTEQMREV_DETAIL.CHKCYCLE
    , MSTEQMREV_DETAIL.CHKSTD   -- 2026-11-26 점검기준·판정범위 (화면 자동판정)
    , MSTEQMREV_DETAIL.STDTP
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(MSTEQMREV_DETAIL.MINVAL AS CHAR))), '') AS MINVAL
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(MSTEQMREV_DETAIL.MAXVAL AS CHAR))), '') AS MAXVAL
    , MSTEQMREV_DETAIL.SORTNO
    , '' AS CHKVALUE
    , '' AS REMARK
  FROM MSTEQMREV_DETAIL
  WHERE MSTEQMREV_DETAIL.REVCD = _$REVCD
    AND (MSTEQMREV_DETAIL.CHKCYCLE <> '05' OR DAYOFWEEK(_$NOWWD) IN (2, 4))   -- 2026-12-18 2회/주 (월,수): 월·수요일 작업일에만
    AND NOT EXISTS (SELECT 1
                     FROM CHKRSTEQM AS DONE_H
                     INNER JOIN CHKRSTEQMKND AS DONE_K
                       ON DONE_K.CHKRSTKEY = DONE_H.CHKRSTKEY
                     WHERE DONE_H.EQMCD = $EQMCD
                       AND DONE_H.CHKTP = '01'
                       AND DONE_H.CHKTIME >= DATE_FORMAT(DATE_SUB(LEFT(_$NOW, 10), INTERVAL 32 DAY), '%Y-%m-%d')
                       AND DONE_K.PLANTP = IF(MSTEQMREV_DETAIL.REVCD = _$GRPREVCD, 'G', 'E')
                       AND DONE_K.CHKKNDCD = MSTEQMREV_DETAIL.CHKKNDCD
                       AND DONE_K.CHKSEQ = MSTEQMREV_DETAIL.CHKSEQ   -- 2026-12-14
                       AND TRIM(DONE_K.CHKVALUE) <> ''
                       AND (   (MSTEQMREV_DETAIL.CHKCYCLE = '01'   -- 1회/Shift: 같은 작업일 + 작업조
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) >= _$DAYSTART AND SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$NIGHTSTART, 'D', 'N') = _$NOWSHIFT)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '03'   -- 1회/Day: 같은 작업일
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '02'   -- 1회/Week: 같은 주 (월~일)
                                AND YEARWEEK(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 3) = _$NOWYW)
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '04'   -- 2026-12-18 1회/Month: 같은 달 (작업일 기준)
                                AND LEFT(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 7) = LEFT(_$NOWWD, 7))
                            OR (MSTEQMREV_DETAIL.CHKCYCLE = '05'   -- 2026-12-18 2회/주 (월,수): 같은 작업일 (월·수요일에만 목록에 나옴)
                                AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$NOWWD)))

  ORDER BY PLANTP DESC, SORTNO, CHKKNDCD, CHKSEQ
  ;

  -- [1] 2026-12-07 팝업 머리: 점검라인·생산품목(코드·품명·규격)·위치사진 (1행)
  --     점검라인 = 설비가 매칭된 생산라인(MSTEQM_MATCH → MSTLINE_EQM), 생산품목 = 그 라인에 지금 선택된 생산품(PRDLINEITEM, 가장 최근 선택)
  --     위치사진 = 설비 최신 승인 REV 의 사진(MSTEQMREV_HEADER.IMGFILEKEY), 없으면 빈값
  SELECT
      IFNULL(LINE_ITEM.LINENM, IFNULL((SELECT GROUP_CONCAT(DISTINCT MSTLINE_EQM.EQMNM ORDER BY MSTLINE_EQM.EQMNM SEPARATOR ', ')
                                         FROM MSTEQM_MATCH
                                         INNER JOIN MSTLINE_EQM
                                           ON MSTLINE_EQM.EQMCD = MSTEQM_MATCH.EQMCD
                                         WHERE MSTEQM_MATCH.FANO = $EQMCD), '')) AS LINENM
    , IFNULL(LINE_ITEM.ITEMCD, '') AS ITEMCD
    , IFNULL(LINE_ITEM.ITEMNM, '') AS ITEMNM
    , IFNULL(LINE_ITEM.ITEMSPEC, '') AS ITEMSPEC
    , IFNULL((SELECT MSTEQMREV_HEADER.IMGFILEKEY FROM MSTEQMREV_HEADER WHERE MSTEQMREV_HEADER.REVCD = _$REVCD), '') AS IMGFILEKEY
    , IFNULL((SELECT FILEURL(MSTEQMREV_HEADER.IMGFILEKEY) FROM MSTEQMREV_HEADER
               WHERE MSTEQMREV_HEADER.REVCD = _$REVCD AND MSTEQMREV_HEADER.IMGFILEKEY <> ''), '') AS IMGURL
  FROM (SELECT 1 AS ONE) AS DUAL_ROW
  LEFT JOIN (SELECT MSTLINE_EQM.EQMNM AS LINENM, MSTITEM.ITEMCD, MSTITEM.ITEMNM, MSTITEM.ITEMSPEC
               FROM MSTEQM_MATCH
               INNER JOIN MSTLINE_EQM
                 ON MSTLINE_EQM.EQMCD = MSTEQM_MATCH.EQMCD
               INNER JOIN PRDLINEITEM
                 ON PRDLINEITEM.EQMCD = MSTEQM_MATCH.EQMCD
               INNER JOIN MSTITEM
                 ON MSTITEM.ITEMID = PRDLINEITEM.ITEMID
              WHERE MSTEQM_MATCH.FANO = $EQMCD
              ORDER BY PRDLINEITEM.INPUTTIME DESC
              LIMIT 1) AS LINE_ITEM
    ON 1 = 1
  ;

-- ****************************************************************************
WHEN 'LIST_EQMIMG' THEN  -- 2026-12-07 위치사진: 설비 최신 승인 REV 의 사진 (없으면 0행). 생산실적등록(TML2010) 일상점검 팝업에서 씀

  SELECT
      MSTEQMREV_HEADER.IMGFILEKEY AS FILEKEY
    , FILEURL(MSTEQMREV_HEADER.IMGFILEKEY) AS FILEURL
  FROM MSTEQMREV_HEADER
  WHERE MSTEQMREV_HEADER.REVCD = (SELECT REV_H.REVCD FROM MSTEQMREV_HEADER AS REV_H
                                   WHERE REV_H.CHKTP = '01' AND REV_H.PLANTP = 'E' AND REV_H.PLANCD = $EQMCD
                                     AND REV_H.APRVSTT = 'A'
                                   ORDER BY REV_H.REVNUM DESC LIMIT 1)
    AND MSTEQMREV_HEADER.IMGFILEKEY <> ''
  ;

-- ****************************************************************************
WHEN 'ADD_CHKRSTEQM' THEN  -- 일상점검 등록

  IF $EQMCD = '' THEN
    CALL COMERR('설비를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EMPCD = '' THEN
    CALL COMERR('점검자를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $BASEDATE = '' THEN
    CALL COMERR('점검일자를 지정하세요.');
    LEAVE PROC;
  END IF;

  IF $DATE = '' OR $BASETIME = '' THEN
    CALL COMERR('등록일자와 등록시간을 지정하세요.');
    LEAVE PROC;
  END IF;

  IF $CHKKNDCD_LIST = '' THEN
    CALL COMERR('일상점검 항목이 없습니다.');
    LEAVE PROC;
  END IF;

  SET _$EQMGRP = (SELECT IFNULL(MSTEQM.EQMGUBUN, '') FROM MSTEQM
                  WHERE MSTEQM.FANO = $EQMCD AND MSTEQM.FACTORYCD = '07' AND MSTEQM.USEYN = 'Y' LIMIT 1);

  IF _$EQMGRP IS NULL THEN
    CALL COMERR('사용 중인 설비를 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 팝업에서 조회한 승인 REV 가 지금도 최신 승인본인지 확인
  SET _$GRPREVCD = (SELECT MSTEQMREV_HEADER.REVCD FROM MSTEQMREV_HEADER
                    WHERE MSTEQMREV_HEADER.CHKTP = '01' AND MSTEQMREV_HEADER.PLANTP = 'G' AND MSTEQMREV_HEADER.PLANCD = _$EQMGRP
                      AND MSTEQMREV_HEADER.APRVSTT = 'A'
                    ORDER BY MSTEQMREV_HEADER.REVNUM DESC LIMIT 1);
  SET _$REVCD    = (SELECT MSTEQMREV_HEADER.REVCD FROM MSTEQMREV_HEADER
                    WHERE MSTEQMREV_HEADER.CHKTP = '01' AND MSTEQMREV_HEADER.PLANTP = 'E' AND MSTEQMREV_HEADER.PLANCD = $EQMCD
                      AND MSTEQMREV_HEADER.APRVSTT = 'A'
                    ORDER BY MSTEQMREV_HEADER.REVNUM DESC LIMIT 1);

  IF IFNULL(_$GRPREVCD, '') <> $GRPREVCD OR IFNULL(_$REVCD, '') <> $REVCD THEN
    CALL COMERR('일상점검 계획이 변경되었습니다. 점검 창을 다시 열어주세요.');
    LEAVE PROC;
  END IF;

  SET _$ITEMCNT = (SELECT COUNT(*) FROM MSTEQMREV_DETAIL WHERE MSTEQMREV_DETAIL.REVCD IN (_$GRPREVCD, _$REVCD));

  SET _$CHKRSTKEY = GETKEY('CHKRSTKEY');

  INSERT INTO CHKRSTEQM (
      CHKRSTKEY, CHKTP, EQMCD, EMPCD, BASEDATE
    , BASEWGTP, CHKTIME, REVCD, GRPREVCD
    , PROBLEM, SOLUTION, REMARK
    , RTIME, REMP, RPRG)
  VALUES (
      _$CHKRSTKEY, '01', $EQMCD, $EMPCD, $BASEDATE
    , '', CONCAT($DATE, ' ', $BASETIME, ':00'), IFNULL(_$REVCD, ''), IFNULL(_$GRPREVCD, '')
    , '', '', ''
    , CALLTIME(), CALLEMP(), CALLPRG());

  WHILE LENGTH($CHKKNDCD_LIST) > 0 DO
    CALL COMSPLIT($PLANTP_LIST, _$PLANTP);
    CALL COMSPLIT($CHKKNDCD_LIST, _$CHKKNDCD);
    CALL COMSPLIT($CHKSEQ_LIST, _$CHKSEQ);   -- 2026-12-14
    CALL COMSPLIT($CHKVALUE_LIST, _$CHKVALUE);
    CALL COMSPLIT($REMARK_LIST, _$REMARK);
    CALL COMSPLIT($JUDGE_LIST, _$JUDGE);   -- 2026-12-16
    SET _$JUDGE = IF(IFNULL(_$JUDGE, '') IN ('Y', 'N'), _$JUDGE, '');   -- 판정 목록을 안 보내는 화면은 빈값

    SET _$ITEMREVCD = IF(_$PLANTP = 'G', _$GRPREVCD, _$REVCD);
    SET _$CHKSEQ = IFNULL(NULLIF(TRIM(_$CHKSEQ), ''), '1');   -- 2026-12-14 빈값이면 1 (순번 추가 전 화면)

    IF NOT EXISTS (SELECT 1 FROM MSTEQMREV_DETAIL WHERE MSTEQMREV_DETAIL.REVCD = _$ITEMREVCD AND MSTEQMREV_DETAIL.CHKKNDCD = _$CHKKNDCD
                     AND MSTEQMREV_DETAIL.CHKSEQ = _$CHKSEQ) THEN
      CALL COMERR('승인된 계획에 없는 점검항목입니다. 점검 창을 다시 열어주세요.');
      LEAVE PROC;
    END IF;

    IF TRIM(_$CHKVALUE) = '' THEN
      CALL COMERR('점검값을 모두 입력하세요.');
      LEAVE PROC;
    END IF;

    -- 승인본의 항목정보를 그대로 저장
    INSERT INTO CHKRSTEQMKND (
        CHKRSTKEY, PLANTP, CHKKNDCD, CHKSEQ, CHKKNDNM
      , CHKLOC, CHKMTH, CHKVALTP
      , SORTNO, CHKVALUE, REMARK, JUDGE
      , RTIME, REMP, RPRG)
    SELECT
        _$CHKRSTKEY, _$PLANTP, MSTEQMREV_DETAIL.CHKKNDCD, MSTEQMREV_DETAIL.CHKSEQ, MSTEQMREV_DETAIL.CHKKNDNM
      , MSTEQMREV_DETAIL.CHKLOC, MSTEQMREV_DETAIL.CHKMTH, MSTEQMREV_DETAIL.CHKVALTP
      , MSTEQMREV_DETAIL.SORTNO, _$CHKVALUE, _$REMARK
      , _$JUDGE   -- 2026-12-16 판정 (자동판정·직접 판정 모두, Y 합격 / N 불합격)
      , CALLTIME(), CALLEMP(), CALLPRG()
    FROM MSTEQMREV_DETAIL
    WHERE MSTEQMREV_DETAIL.REVCD = _$ITEMREVCD
      AND MSTEQMREV_DETAIL.CHKKNDCD = _$CHKKNDCD
      AND MSTEQMREV_DETAIL.CHKSEQ = _$CHKSEQ   -- 2026-12-14
    ;

    SET _$ROWCNT = _$ROWCNT + 1;
  END WHILE;

  -- 2026-11-26 점검주기별로 이미 등록한 항목은 등록 목록에서 빠지므로, 계획 전체 항목 수와 같은지 대신 1개 이상인지만 확인
  --            (계획에 없는 항목은 위 루프에서 막음)
  IF _$ROWCNT = 0 THEN
    CALL COMERR('등록할 점검항목이 없습니다. 점검 창을 다시 열어주세요.');
    LEAVE PROC;
  END IF;

-- ****************************************************************************
WHEN 'LIST_CHKRSTEQM_EDIT' THEN  -- 수정 팝업: 실적 헤더·항목

  SELECT
      CHKRSTEQMKND.PLANTP
    , CHKRSTEQMKND.CHKKNDCD
    , CHKRSTEQMKND.CHKSEQ   -- 2026-12-14
    , CHKRSTEQMKND.CHKKNDNM
    , CHKRSTEQMKND.CHKLOC
    , CHKRSTEQMKND.CHKMTH
    , CHKRSTEQMKND.CHKVALTP
    -- 2026-11-26 점검주기·점검기준·판정범위는 그 점검에 쓴 계획 REV 에서 (전에는 점검주기를 기준정보 MSTCHKKND 에서)
    , IFNULL(PLAN_D.CHKCYCLE, '') AS CHKCYCLE
    , IFNULL(PLAN_D.CHKSTD, '') AS CHKSTD
    , IFNULL(PLAN_D.STDTP, '') AS STDTP
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(PLAN_D.MINVAL AS CHAR))), '') AS MINVAL
    , IFNULL(TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(PLAN_D.MAXVAL AS CHAR))), '') AS MAXVAL
    , CHKRSTEQMKND.CHKVALUE
    , CHKRSTEQMKND.REMARK
    , CHKRSTEQMKND.JUDGE AS MANJUDGE   -- 2026-12-16 저장된 판정 (Y/N. 화면 판정 칸 JUDGE 와 겹치지 않게 MANJUDGE)
    , CHKRSTEQMKND.SORTNO
    , CHKRSTEQM.EQMCD
    , CHKRSTEQM.BASEDATE
    , CHKRSTEQM.EMPCD
    , LEFT(CHKRSTEQM.CHKTIME, 10) AS DATE
    , SUBSTRING(CHKRSTEQM.CHKTIME, 12, 5) AS TIME
    , CONCAT(IFNULL((SELECT CAST(REV_H.REVNUM AS SIGNED) FROM MSTEQMREV_HEADER AS REV_H WHERE REV_H.REVCD = CHKRSTEQM.REVCD), '')
           , IFNULL(CONCAT(' (그룹 ', (SELECT CAST(REV_H.REVNUM AS SIGNED) FROM MSTEQMREV_HEADER AS REV_H WHERE REV_H.REVCD = CHKRSTEQM.GRPREVCD), ')'), '')) AS REVTEXT   -- 2026-11-26 그 점검에 쓴 계획 리비전번호
  FROM CHKRSTEQMKND
  INNER JOIN CHKRSTEQM
    ON CHKRSTEQM.CHKRSTKEY = CHKRSTEQMKND.CHKRSTKEY
  LEFT JOIN MSTEQMREV_DETAIL AS PLAN_D
    ON PLAN_D.REVCD = IF(CHKRSTEQMKND.PLANTP = 'G', CHKRSTEQM.GRPREVCD, CHKRSTEQM.REVCD)
   AND PLAN_D.CHKKNDCD = CHKRSTEQMKND.CHKKNDCD
   AND PLAN_D.CHKSEQ = CHKRSTEQMKND.CHKSEQ   -- 2026-12-14
  WHERE CHKRSTEQMKND.CHKRSTKEY = $CHKRSTKEY
    AND CHKRSTEQM.CHKTP = '01'
  ORDER BY (CHKRSTEQMKND.PLANTP = 'G') DESC, CHKRSTEQMKND.SORTNO, CHKRSTEQMKND.CHKKNDCD, CHKRSTEQMKND.CHKSEQ
  ;

-- ****************************************************************************
WHEN 'SAVE_CHKRSTEQM' THEN  -- 일상점검 수정

  IF $EMPCD = '' THEN
    CALL COMERR('점검자를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $BASEDATE = '' THEN
    CALL COMERR('점검일자를 지정하세요.');
    LEAVE PROC;
  END IF;

  IF $DATE = '' OR $BASETIME = '' THEN
    CALL COMERR('등록일자와 등록시간을 지정하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM CHKRSTEQM WHERE CHKRSTEQM.CHKRSTKEY = $CHKRSTKEY AND CHKRSTEQM.EQMCD = $EQMCD AND CHKRSTEQM.CHKTP = '01') THEN
    CALL COMERR('수정할 일상점검 실적이 없습니다. 다시 조회하세요.');
    LEAVE PROC;
  END IF;

  UPDATE CHKRSTEQM
  SET EMPCD = $EMPCD
    , BASEDATE = $BASEDATE
    , CHKTIME = CONCAT($DATE, ' ', $BASETIME, ':00')
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG()
  WHERE CHKRSTEQM.CHKRSTKEY = $CHKRSTKEY
  ;

  WHILE LENGTH($CHKKNDCD_LIST) > 0 DO
    CALL COMSPLIT($PLANTP_LIST, _$PLANTP);
    CALL COMSPLIT($CHKKNDCD_LIST, _$CHKKNDCD);
    CALL COMSPLIT($CHKSEQ_LIST, _$CHKSEQ);   -- 2026-12-14
    CALL COMSPLIT($CHKVALUE_LIST, _$CHKVALUE);
    CALL COMSPLIT($REMARK_LIST, _$REMARK);
    CALL COMSPLIT($JUDGE_LIST, _$JUDGE);   -- 2026-12-16
    SET _$JUDGE = IF(IFNULL(_$JUDGE, '') IN ('Y', 'N'), _$JUDGE, '');   -- 판정 목록을 안 보내는 화면은 빈값

    SET _$CHKSEQ = IFNULL(NULLIF(TRIM(_$CHKSEQ), ''), '1');   -- 2026-12-14 빈값이면 1 (순번 추가 전 화면)

    IF TRIM(_$CHKVALUE) = '' THEN
      CALL COMERR('점검값을 모두 입력하세요.');
      LEAVE PROC;
    END IF;

    UPDATE CHKRSTEQMKND
    SET CHKVALUE = _$CHKVALUE
      , REMARK = _$REMARK
      , JUDGE = _$JUDGE   -- 2026-12-16 판정 (자동판정·직접 판정 모두, Y 합격 / N 불합격)
      , MTIME = CALLTIME()
      , MEMP = CALLEMP()
      , MPRG = CALLPRG()
    WHERE CHKRSTEQMKND.CHKRSTKEY = $CHKRSTKEY
      AND CHKRSTEQMKND.PLANTP = _$PLANTP
      AND CHKRSTEQMKND.CHKKNDCD = _$CHKKNDCD
      AND CHKRSTEQMKND.CHKSEQ = _$CHKSEQ   -- 2026-12-14
    ;
  END WHILE;

-- ****************************************************************************
WHEN 'DELETE_CHKRSTEQM' THEN  -- 일상점검 삭제

  IF NOT EXISTS (SELECT 1 FROM CHKRSTEQM WHERE CHKRSTEQM.CHKRSTKEY = $CHKRSTKEY AND CHKRSTEQM.EQMCD = $EQMCD AND CHKRSTEQM.CHKTP = '01') THEN
    CALL COMERR('삭제할 일상점검 실적이 없습니다. 다시 조회하세요.');
    LEAVE PROC;
  END IF;

  DELETE FROM CHKRSTEQMKND WHERE CHKRSTEQMKND.CHKRSTKEY = $CHKRSTKEY;
  DELETE FROM CHKRSTEQM WHERE CHKRSTEQM.CHKRSTKEY = $CHKRSTKEY;

-- ****************************************************************************
WHEN 'LIST_ERR' THEN  -- 문제점/조치사항 조회

  SELECT
      CHKRSTEQM.PROBLEM
    , CHKRSTEQM.SOLUTION
  FROM CHKRSTEQM
  WHERE CHKRSTEQM.CHKRSTKEY = $CHKRSTKEY
    AND CHKRSTEQM.EQMCD = $EQMCD
    AND CHKRSTEQM.CHKTP = '01'
  ;

-- ****************************************************************************
WHEN 'SAVE_ERR' THEN  -- 문제점/조치사항 저장

  UPDATE CHKRSTEQM
  SET PROBLEM = $PROBLEM
    , SOLUTION = $SOLUTION
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG()
  WHERE CHKRSTEQM.CHKRSTKEY = $CHKRSTKEY
    AND CHKRSTEQM.EQMCD = $EQMCD
    AND CHKRSTEQM.CHKTP = '01'
  ;

-- ****************************************************************************
END CASE; END
