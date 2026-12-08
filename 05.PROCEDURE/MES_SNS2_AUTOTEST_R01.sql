CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.AUTOTEST_R01(
-- *****************************************************************************
-- Comment: 자동검사기 측정결과 저장 (SNS 2공장 M2 열전공정 T1~T3 라인, 단독 실행 프로그램 AUTOTEST.exe)
--          검사기 PC 의 결과 DB(.accdb) measure 테이블을 1분마다 읽어 TQMAUTOTEST 에 넣는다
--          ) LIST_LAST : 라인의 파일별 마지막으로 옮긴 원본 ID (최근 10일) → 프로그램이 그 다음 줄부터 읽는다
--          ) SAVE      : 여러 줄 저장 (목록 파라미터, 줄마다 같은 순서). 이미 있는 키(라인-파일일자-원본ID)는 건너뜀
--                        ITEMID = 그 라인에서 검사 시각에 생산 중인 품목
--                          1. PRDLINEITEM(지금 선택된 생산품) 중 선택시간(INPUTTIME) <= 검사시간
--                          2. 없으면 PRDWORK 의 시작~종료시간 안 (밀린 데이터를 나중에 옮길 때)
--                          3. 둘 다 없으면 빈칸
-- Create: 2026-12-08 신정수
-- *****************************************************************************
  IN $LINECD        VARCHAR(100),   -- 작업장
  IN $PRCCD         VARCHAR(100),   -- 공정
  IN $EQMCD         VARCHAR(100),   -- 라인
  IN $FILENM        VARCHAR(200),   -- 원본 파일명
  IN $FILEDATE      VARCHAR(8),     -- 파일일자 (yyyyMMdd, 키에 씀)
  IN $SRCKEY_LIST    MEDIUMTEXT,     -- 원본 ID (measure.ID)
  IN $DATENOW_LIST   MEDIUMTEXT,     -- 검사시간
  IN $SERIAL_CODE_LIST MEDIUMTEXT,     -- 시리얼코드
  IN $WORKER_LIST    MEDIUMTEXT,     -- 작업자
  IN $CP01_LIST      MEDIUMTEXT,     -- 측정값01
  IN $CP01_N_LIST    MEDIUMTEXT,     -- 판정01
  IN $CP02_LIST      MEDIUMTEXT,     -- 측정값02
  IN $CP02_N_LIST    MEDIUMTEXT,     -- 판정02
  IN $CP03_LIST      MEDIUMTEXT,     -- 측정값03
  IN $CP03_N_LIST    MEDIUMTEXT,     -- 판정03
  IN $CP04_LIST      MEDIUMTEXT,     -- 측정값04
  IN $CP04_N_LIST    MEDIUMTEXT,     -- 판정04
  IN $CP05_LIST      MEDIUMTEXT,     -- 측정값05
  IN $CP05_N_LIST    MEDIUMTEXT,     -- 판정05
  IN $CP06_LIST      MEDIUMTEXT,     -- 측정값06
  IN $CP06_N_LIST    MEDIUMTEXT,     -- 판정06
  IN $CP07_LIST      MEDIUMTEXT,     -- 측정값07
  IN $CP07_N_LIST    MEDIUMTEXT,     -- 판정07
  IN $CP08_LIST      MEDIUMTEXT,     -- 측정값08
  IN $CP08_N_LIST    MEDIUMTEXT,     -- 판정08
  IN $CP09_LIST      MEDIUMTEXT,     -- 측정값09
  IN $CP09_N_LIST    MEDIUMTEXT,     -- 판정09
  IN $CP10_LIST      MEDIUMTEXT,     -- 측정값10
  IN $CP10_N_LIST    MEDIUMTEXT,     -- 판정10
  IN $CP11_LIST      MEDIUMTEXT,     -- 측정값11
  IN $CP11_N_LIST    MEDIUMTEXT,     -- 판정11
  IN $CP12_LIST      MEDIUMTEXT,     -- 측정값12
  IN $CP12_N_LIST    MEDIUMTEXT,     -- 판정12
  IN $CP13_LIST      MEDIUMTEXT,     -- 측정값13
  IN $CP13_N_LIST    MEDIUMTEXT,     -- 판정13
  IN $CP14_LIST      MEDIUMTEXT,     -- 측정값14
  IN $CP14_N_LIST    MEDIUMTEXT,     -- 판정14
  IN $CP15_LIST      MEDIUMTEXT,     -- 측정값15
  IN $CP15_N_LIST    MEDIUMTEXT,     -- 판정15
  IN $CP16_LIST      MEDIUMTEXT,     -- 측정값16
  IN $CP16_N_LIST    MEDIUMTEXT,     -- 판정16
  IN $CP17_LIST      MEDIUMTEXT,     -- 측정값17
  IN $CP17_N_LIST    MEDIUMTEXT,     -- 판정17
  IN $CP18_LIST      MEDIUMTEXT,     -- 측정값18
  IN $CP18_N_LIST    MEDIUMTEXT,     -- 판정18
  IN $CP19_LIST      MEDIUMTEXT,     -- 측정값19
  IN $CP19_N_LIST    MEDIUMTEXT,     -- 판정19
  IN $CP20_LIST      MEDIUMTEXT,     -- 측정값20
  IN $CP20_N_LIST    MEDIUMTEXT,     -- 판정20
  IN $CP21_LIST      MEDIUMTEXT,     -- 측정값21
  IN $CP21_N_LIST    MEDIUMTEXT,     -- 판정21
  IN $CP22_LIST      MEDIUMTEXT,     -- 측정값22
  IN $CP22_N_LIST    MEDIUMTEXT,     -- 판정22
  IN $CP23_LIST      MEDIUMTEXT,     -- 측정값23
  IN $CP23_N_LIST    MEDIUMTEXT,     -- 판정23
  IN $CP24_LIST      MEDIUMTEXT,     -- 측정값24
  IN $CP24_N_LIST    MEDIUMTEXT,     -- 판정24
  IN $CP25_LIST      MEDIUMTEXT,     -- 측정값25
  IN $CP25_N_LIST    MEDIUMTEXT,     -- 판정25
  IN $CP26_LIST      MEDIUMTEXT,     -- 측정값26
  IN $CP26_N_LIST    MEDIUMTEXT,     -- 판정26
  IN $CP27_LIST      MEDIUMTEXT,     -- 측정값27
  IN $CP27_N_LIST    MEDIUMTEXT,     -- 판정27
  IN $CP28_LIST      MEDIUMTEXT,     -- 측정값28
  IN $CP28_N_LIST    MEDIUMTEXT,     -- 판정28
  IN $CP29_LIST      MEDIUMTEXT,     -- 측정값29
  IN $CP29_N_LIST    MEDIUMTEXT,     -- 판정29
  IN $CP30_LIST      MEDIUMTEXT,     -- 측정값30
  IN $CP30_N_LIST    MEDIUMTEXT,     -- 판정30
  IN $CP31_LIST      MEDIUMTEXT,     -- 측정값31
  IN $CP31_N_LIST    MEDIUMTEXT,     -- 판정31
  IN $CP32_LIST      MEDIUMTEXT,     -- 측정값32
  IN $CP32_N_LIST    MEDIUMTEXT,     -- 판정32
  IN $TOTAL_NG_LIST  MEDIUMTEXT,     -- 종합판정
  IN $CHECK_M_LIST   MEDIUMTEXT,     -- 검사기 메시지
  IN $MD_NUM_LIST    MEDIUMTEXT,     -- 모델번호
  IN $MD_TYPE_LIST   MEDIUMTEXT,     -- 모델유형
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************
  DECLARE _$SRCKEY_LIST    MEDIUMTEXT;
  DECLARE _$DATENOW_LIST   MEDIUMTEXT;
  DECLARE _$SERIAL_CODE_LIST MEDIUMTEXT;
  DECLARE _$WORKER_LIST    MEDIUMTEXT;
  DECLARE _$CP01_LIST      MEDIUMTEXT;
  DECLARE _$CP01_N_LIST    MEDIUMTEXT;
  DECLARE _$CP02_LIST      MEDIUMTEXT;
  DECLARE _$CP02_N_LIST    MEDIUMTEXT;
  DECLARE _$CP03_LIST      MEDIUMTEXT;
  DECLARE _$CP03_N_LIST    MEDIUMTEXT;
  DECLARE _$CP04_LIST      MEDIUMTEXT;
  DECLARE _$CP04_N_LIST    MEDIUMTEXT;
  DECLARE _$CP05_LIST      MEDIUMTEXT;
  DECLARE _$CP05_N_LIST    MEDIUMTEXT;
  DECLARE _$CP06_LIST      MEDIUMTEXT;
  DECLARE _$CP06_N_LIST    MEDIUMTEXT;
  DECLARE _$CP07_LIST      MEDIUMTEXT;
  DECLARE _$CP07_N_LIST    MEDIUMTEXT;
  DECLARE _$CP08_LIST      MEDIUMTEXT;
  DECLARE _$CP08_N_LIST    MEDIUMTEXT;
  DECLARE _$CP09_LIST      MEDIUMTEXT;
  DECLARE _$CP09_N_LIST    MEDIUMTEXT;
  DECLARE _$CP10_LIST      MEDIUMTEXT;
  DECLARE _$CP10_N_LIST    MEDIUMTEXT;
  DECLARE _$CP11_LIST      MEDIUMTEXT;
  DECLARE _$CP11_N_LIST    MEDIUMTEXT;
  DECLARE _$CP12_LIST      MEDIUMTEXT;
  DECLARE _$CP12_N_LIST    MEDIUMTEXT;
  DECLARE _$CP13_LIST      MEDIUMTEXT;
  DECLARE _$CP13_N_LIST    MEDIUMTEXT;
  DECLARE _$CP14_LIST      MEDIUMTEXT;
  DECLARE _$CP14_N_LIST    MEDIUMTEXT;
  DECLARE _$CP15_LIST      MEDIUMTEXT;
  DECLARE _$CP15_N_LIST    MEDIUMTEXT;
  DECLARE _$CP16_LIST      MEDIUMTEXT;
  DECLARE _$CP16_N_LIST    MEDIUMTEXT;
  DECLARE _$CP17_LIST      MEDIUMTEXT;
  DECLARE _$CP17_N_LIST    MEDIUMTEXT;
  DECLARE _$CP18_LIST      MEDIUMTEXT;
  DECLARE _$CP18_N_LIST    MEDIUMTEXT;
  DECLARE _$CP19_LIST      MEDIUMTEXT;
  DECLARE _$CP19_N_LIST    MEDIUMTEXT;
  DECLARE _$CP20_LIST      MEDIUMTEXT;
  DECLARE _$CP20_N_LIST    MEDIUMTEXT;
  DECLARE _$CP21_LIST      MEDIUMTEXT;
  DECLARE _$CP21_N_LIST    MEDIUMTEXT;
  DECLARE _$CP22_LIST      MEDIUMTEXT;
  DECLARE _$CP22_N_LIST    MEDIUMTEXT;
  DECLARE _$CP23_LIST      MEDIUMTEXT;
  DECLARE _$CP23_N_LIST    MEDIUMTEXT;
  DECLARE _$CP24_LIST      MEDIUMTEXT;
  DECLARE _$CP24_N_LIST    MEDIUMTEXT;
  DECLARE _$CP25_LIST      MEDIUMTEXT;
  DECLARE _$CP25_N_LIST    MEDIUMTEXT;
  DECLARE _$CP26_LIST      MEDIUMTEXT;
  DECLARE _$CP26_N_LIST    MEDIUMTEXT;
  DECLARE _$CP27_LIST      MEDIUMTEXT;
  DECLARE _$CP27_N_LIST    MEDIUMTEXT;
  DECLARE _$CP28_LIST      MEDIUMTEXT;
  DECLARE _$CP28_N_LIST    MEDIUMTEXT;
  DECLARE _$CP29_LIST      MEDIUMTEXT;
  DECLARE _$CP29_N_LIST    MEDIUMTEXT;
  DECLARE _$CP30_LIST      MEDIUMTEXT;
  DECLARE _$CP30_N_LIST    MEDIUMTEXT;
  DECLARE _$CP31_LIST      MEDIUMTEXT;
  DECLARE _$CP31_N_LIST    MEDIUMTEXT;
  DECLARE _$CP32_LIST      MEDIUMTEXT;
  DECLARE _$CP32_N_LIST    MEDIUMTEXT;
  DECLARE _$TOTAL_NG_LIST  MEDIUMTEXT;
  DECLARE _$CHECK_M_LIST   MEDIUMTEXT;
  DECLARE _$MD_NUM_LIST    MEDIUMTEXT;
  DECLARE _$MD_TYPE_LIST   MEDIUMTEXT;
  DECLARE _$SRCKEY         VARCHAR(100);
  DECLARE _$DATENOW        VARCHAR(100);
  DECLARE _$SERIAL_CODE    VARCHAR(100);
  DECLARE _$WORKER         VARCHAR(100);
  DECLARE _$CP01           VARCHAR(100);
  DECLARE _$CP01_N         VARCHAR(100);
  DECLARE _$CP02           VARCHAR(100);
  DECLARE _$CP02_N         VARCHAR(100);
  DECLARE _$CP03           VARCHAR(100);
  DECLARE _$CP03_N         VARCHAR(100);
  DECLARE _$CP04           VARCHAR(100);
  DECLARE _$CP04_N         VARCHAR(100);
  DECLARE _$CP05           VARCHAR(100);
  DECLARE _$CP05_N         VARCHAR(100);
  DECLARE _$CP06           VARCHAR(100);
  DECLARE _$CP06_N         VARCHAR(100);
  DECLARE _$CP07           VARCHAR(100);
  DECLARE _$CP07_N         VARCHAR(100);
  DECLARE _$CP08           VARCHAR(100);
  DECLARE _$CP08_N         VARCHAR(100);
  DECLARE _$CP09           VARCHAR(100);
  DECLARE _$CP09_N         VARCHAR(100);
  DECLARE _$CP10           VARCHAR(100);
  DECLARE _$CP10_N         VARCHAR(100);
  DECLARE _$CP11           VARCHAR(100);
  DECLARE _$CP11_N         VARCHAR(100);
  DECLARE _$CP12           VARCHAR(100);
  DECLARE _$CP12_N         VARCHAR(100);
  DECLARE _$CP13           VARCHAR(100);
  DECLARE _$CP13_N         VARCHAR(100);
  DECLARE _$CP14           VARCHAR(100);
  DECLARE _$CP14_N         VARCHAR(100);
  DECLARE _$CP15           VARCHAR(100);
  DECLARE _$CP15_N         VARCHAR(100);
  DECLARE _$CP16           VARCHAR(100);
  DECLARE _$CP16_N         VARCHAR(100);
  DECLARE _$CP17           VARCHAR(100);
  DECLARE _$CP17_N         VARCHAR(100);
  DECLARE _$CP18           VARCHAR(100);
  DECLARE _$CP18_N         VARCHAR(100);
  DECLARE _$CP19           VARCHAR(100);
  DECLARE _$CP19_N         VARCHAR(100);
  DECLARE _$CP20           VARCHAR(100);
  DECLARE _$CP20_N         VARCHAR(100);
  DECLARE _$CP21           VARCHAR(100);
  DECLARE _$CP21_N         VARCHAR(100);
  DECLARE _$CP22           VARCHAR(100);
  DECLARE _$CP22_N         VARCHAR(100);
  DECLARE _$CP23           VARCHAR(100);
  DECLARE _$CP23_N         VARCHAR(100);
  DECLARE _$CP24           VARCHAR(100);
  DECLARE _$CP24_N         VARCHAR(100);
  DECLARE _$CP25           VARCHAR(100);
  DECLARE _$CP25_N         VARCHAR(100);
  DECLARE _$CP26           VARCHAR(100);
  DECLARE _$CP26_N         VARCHAR(100);
  DECLARE _$CP27           VARCHAR(100);
  DECLARE _$CP27_N         VARCHAR(100);
  DECLARE _$CP28           VARCHAR(100);
  DECLARE _$CP28_N         VARCHAR(100);
  DECLARE _$CP29           VARCHAR(100);
  DECLARE _$CP29_N         VARCHAR(100);
  DECLARE _$CP30           VARCHAR(100);
  DECLARE _$CP30_N         VARCHAR(100);
  DECLARE _$CP31           VARCHAR(100);
  DECLARE _$CP31_N         VARCHAR(100);
  DECLARE _$CP32           VARCHAR(100);
  DECLARE _$CP32_N         VARCHAR(100);
  DECLARE _$TOTAL_NG       VARCHAR(100);
  DECLARE _$CHECK_M        VARCHAR(1000);
  DECLARE _$MD_NUM         VARCHAR(100);
  DECLARE _$MD_TYPE        VARCHAR(100);
  DECLARE _$AUTOTESTKEY    VARCHAR(100);
  DECLARE _$ITEMID         VARCHAR(100);
  DECLARE _$CNT            INT DEFAULT 0;   -- 새로 넣은 줄
  DECLARE _$SKIP           INT DEFAULT 0;   -- 이미 있어서 건너뛴 줄
-- *****************************************************************************

-- ****************************************************************************
CASE $CALLTYPE

-- ****************************************************************************
WHEN 'LIST_LAST' THEN -- 파일별 마지막으로 옮긴 원본 ID (최근 10일)

  IF IFNULL($EQMCD, '') = '' THEN
    CALL COMERR('라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      TQMAUTOTEST.FILENM
    , MAX(TQMAUTOTEST.SRCKEY) AS LASTKEY
  FROM TQMAUTOTEST
  WHERE TQMAUTOTEST.EQMCD = $EQMCD
    AND TQMAUTOTEST.DATENOW >= DATE_FORMAT(DATE_SUB(CALLTIME(), INTERVAL 10 DAY), '%Y-%m-%d')
  GROUP BY TQMAUTOTEST.FILENM;

-- ****************************************************************************
WHEN 'SAVE' THEN -- 여러 줄 저장

  IF IFNULL($LINECD, '') = '' OR IFNULL($PRCCD, '') = '' OR IFNULL($EQMCD, '') = '' THEN
    CALL COMERR('작업장·공정·라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT MSTLINE_EQM.EQMCD
                   FROM MSTLINE_EQM
                   WHERE MSTLINE_EQM.LINECD = $LINECD
                     AND MSTLINE_EQM.PRCCD = $PRCCD
                     AND MSTLINE_EQM.EQMCD = $EQMCD) THEN
    CALL COMERR(CONCAT('라인 기준정보에 없는 작업장·공정·라인입니다.'
                      , '\n- 작업장: ', $LINECD
                      , '\n- 공정: ', $PRCCD
                      , '\n- 라인: ', $EQMCD));
    LEAVE PROC;
  END IF;

  IF IFNULL($FILEDATE, '') = '' THEN
    CALL COMERR(CONCAT('파일일자가 없습니다.', '\n- 파일: ', IFNULL($FILENM, '')));
    LEAVE PROC;
  END IF;

  IF IFNULL($SRCKEY_LIST, '') = '' THEN
    CALL COMERR('저장할 검사결과가 없습니다.');
    LEAVE PROC;
  END IF;

  SET _$SRCKEY_LIST    = $SRCKEY_LIST;
  SET _$DATENOW_LIST   = $DATENOW_LIST;
  SET _$SERIAL_CODE_LIST = $SERIAL_CODE_LIST;
  SET _$WORKER_LIST    = $WORKER_LIST;
  SET _$CP01_LIST      = $CP01_LIST;
  SET _$CP01_N_LIST    = $CP01_N_LIST;
  SET _$CP02_LIST      = $CP02_LIST;
  SET _$CP02_N_LIST    = $CP02_N_LIST;
  SET _$CP03_LIST      = $CP03_LIST;
  SET _$CP03_N_LIST    = $CP03_N_LIST;
  SET _$CP04_LIST      = $CP04_LIST;
  SET _$CP04_N_LIST    = $CP04_N_LIST;
  SET _$CP05_LIST      = $CP05_LIST;
  SET _$CP05_N_LIST    = $CP05_N_LIST;
  SET _$CP06_LIST      = $CP06_LIST;
  SET _$CP06_N_LIST    = $CP06_N_LIST;
  SET _$CP07_LIST      = $CP07_LIST;
  SET _$CP07_N_LIST    = $CP07_N_LIST;
  SET _$CP08_LIST      = $CP08_LIST;
  SET _$CP08_N_LIST    = $CP08_N_LIST;
  SET _$CP09_LIST      = $CP09_LIST;
  SET _$CP09_N_LIST    = $CP09_N_LIST;
  SET _$CP10_LIST      = $CP10_LIST;
  SET _$CP10_N_LIST    = $CP10_N_LIST;
  SET _$CP11_LIST      = $CP11_LIST;
  SET _$CP11_N_LIST    = $CP11_N_LIST;
  SET _$CP12_LIST      = $CP12_LIST;
  SET _$CP12_N_LIST    = $CP12_N_LIST;
  SET _$CP13_LIST      = $CP13_LIST;
  SET _$CP13_N_LIST    = $CP13_N_LIST;
  SET _$CP14_LIST      = $CP14_LIST;
  SET _$CP14_N_LIST    = $CP14_N_LIST;
  SET _$CP15_LIST      = $CP15_LIST;
  SET _$CP15_N_LIST    = $CP15_N_LIST;
  SET _$CP16_LIST      = $CP16_LIST;
  SET _$CP16_N_LIST    = $CP16_N_LIST;
  SET _$CP17_LIST      = $CP17_LIST;
  SET _$CP17_N_LIST    = $CP17_N_LIST;
  SET _$CP18_LIST      = $CP18_LIST;
  SET _$CP18_N_LIST    = $CP18_N_LIST;
  SET _$CP19_LIST      = $CP19_LIST;
  SET _$CP19_N_LIST    = $CP19_N_LIST;
  SET _$CP20_LIST      = $CP20_LIST;
  SET _$CP20_N_LIST    = $CP20_N_LIST;
  SET _$CP21_LIST      = $CP21_LIST;
  SET _$CP21_N_LIST    = $CP21_N_LIST;
  SET _$CP22_LIST      = $CP22_LIST;
  SET _$CP22_N_LIST    = $CP22_N_LIST;
  SET _$CP23_LIST      = $CP23_LIST;
  SET _$CP23_N_LIST    = $CP23_N_LIST;
  SET _$CP24_LIST      = $CP24_LIST;
  SET _$CP24_N_LIST    = $CP24_N_LIST;
  SET _$CP25_LIST      = $CP25_LIST;
  SET _$CP25_N_LIST    = $CP25_N_LIST;
  SET _$CP26_LIST      = $CP26_LIST;
  SET _$CP26_N_LIST    = $CP26_N_LIST;
  SET _$CP27_LIST      = $CP27_LIST;
  SET _$CP27_N_LIST    = $CP27_N_LIST;
  SET _$CP28_LIST      = $CP28_LIST;
  SET _$CP28_N_LIST    = $CP28_N_LIST;
  SET _$CP29_LIST      = $CP29_LIST;
  SET _$CP29_N_LIST    = $CP29_N_LIST;
  SET _$CP30_LIST      = $CP30_LIST;
  SET _$CP30_N_LIST    = $CP30_N_LIST;
  SET _$CP31_LIST      = $CP31_LIST;
  SET _$CP31_N_LIST    = $CP31_N_LIST;
  SET _$CP32_LIST      = $CP32_LIST;
  SET _$CP32_N_LIST    = $CP32_N_LIST;
  SET _$TOTAL_NG_LIST  = $TOTAL_NG_LIST;
  SET _$CHECK_M_LIST   = $CHECK_M_LIST;
  SET _$MD_NUM_LIST    = $MD_NUM_LIST;
  SET _$MD_TYPE_LIST   = $MD_TYPE_LIST;

  WHILE LENGTH(_$SRCKEY_LIST) > 0 DO
    CALL COMSPLIT(_$SRCKEY_LIST, _$SRCKEY);
    CALL COMSPLIT(_$DATENOW_LIST, _$DATENOW);
    CALL COMSPLIT(_$SERIAL_CODE_LIST, _$SERIAL_CODE);
    CALL COMSPLIT(_$WORKER_LIST, _$WORKER);
    CALL COMSPLIT(_$CP01_LIST, _$CP01);
    CALL COMSPLIT(_$CP01_N_LIST, _$CP01_N);
    CALL COMSPLIT(_$CP02_LIST, _$CP02);
    CALL COMSPLIT(_$CP02_N_LIST, _$CP02_N);
    CALL COMSPLIT(_$CP03_LIST, _$CP03);
    CALL COMSPLIT(_$CP03_N_LIST, _$CP03_N);
    CALL COMSPLIT(_$CP04_LIST, _$CP04);
    CALL COMSPLIT(_$CP04_N_LIST, _$CP04_N);
    CALL COMSPLIT(_$CP05_LIST, _$CP05);
    CALL COMSPLIT(_$CP05_N_LIST, _$CP05_N);
    CALL COMSPLIT(_$CP06_LIST, _$CP06);
    CALL COMSPLIT(_$CP06_N_LIST, _$CP06_N);
    CALL COMSPLIT(_$CP07_LIST, _$CP07);
    CALL COMSPLIT(_$CP07_N_LIST, _$CP07_N);
    CALL COMSPLIT(_$CP08_LIST, _$CP08);
    CALL COMSPLIT(_$CP08_N_LIST, _$CP08_N);
    CALL COMSPLIT(_$CP09_LIST, _$CP09);
    CALL COMSPLIT(_$CP09_N_LIST, _$CP09_N);
    CALL COMSPLIT(_$CP10_LIST, _$CP10);
    CALL COMSPLIT(_$CP10_N_LIST, _$CP10_N);
    CALL COMSPLIT(_$CP11_LIST, _$CP11);
    CALL COMSPLIT(_$CP11_N_LIST, _$CP11_N);
    CALL COMSPLIT(_$CP12_LIST, _$CP12);
    CALL COMSPLIT(_$CP12_N_LIST, _$CP12_N);
    CALL COMSPLIT(_$CP13_LIST, _$CP13);
    CALL COMSPLIT(_$CP13_N_LIST, _$CP13_N);
    CALL COMSPLIT(_$CP14_LIST, _$CP14);
    CALL COMSPLIT(_$CP14_N_LIST, _$CP14_N);
    CALL COMSPLIT(_$CP15_LIST, _$CP15);
    CALL COMSPLIT(_$CP15_N_LIST, _$CP15_N);
    CALL COMSPLIT(_$CP16_LIST, _$CP16);
    CALL COMSPLIT(_$CP16_N_LIST, _$CP16_N);
    CALL COMSPLIT(_$CP17_LIST, _$CP17);
    CALL COMSPLIT(_$CP17_N_LIST, _$CP17_N);
    CALL COMSPLIT(_$CP18_LIST, _$CP18);
    CALL COMSPLIT(_$CP18_N_LIST, _$CP18_N);
    CALL COMSPLIT(_$CP19_LIST, _$CP19);
    CALL COMSPLIT(_$CP19_N_LIST, _$CP19_N);
    CALL COMSPLIT(_$CP20_LIST, _$CP20);
    CALL COMSPLIT(_$CP20_N_LIST, _$CP20_N);
    CALL COMSPLIT(_$CP21_LIST, _$CP21);
    CALL COMSPLIT(_$CP21_N_LIST, _$CP21_N);
    CALL COMSPLIT(_$CP22_LIST, _$CP22);
    CALL COMSPLIT(_$CP22_N_LIST, _$CP22_N);
    CALL COMSPLIT(_$CP23_LIST, _$CP23);
    CALL COMSPLIT(_$CP23_N_LIST, _$CP23_N);
    CALL COMSPLIT(_$CP24_LIST, _$CP24);
    CALL COMSPLIT(_$CP24_N_LIST, _$CP24_N);
    CALL COMSPLIT(_$CP25_LIST, _$CP25);
    CALL COMSPLIT(_$CP25_N_LIST, _$CP25_N);
    CALL COMSPLIT(_$CP26_LIST, _$CP26);
    CALL COMSPLIT(_$CP26_N_LIST, _$CP26_N);
    CALL COMSPLIT(_$CP27_LIST, _$CP27);
    CALL COMSPLIT(_$CP27_N_LIST, _$CP27_N);
    CALL COMSPLIT(_$CP28_LIST, _$CP28);
    CALL COMSPLIT(_$CP28_N_LIST, _$CP28_N);
    CALL COMSPLIT(_$CP29_LIST, _$CP29);
    CALL COMSPLIT(_$CP29_N_LIST, _$CP29_N);
    CALL COMSPLIT(_$CP30_LIST, _$CP30);
    CALL COMSPLIT(_$CP30_N_LIST, _$CP30_N);
    CALL COMSPLIT(_$CP31_LIST, _$CP31);
    CALL COMSPLIT(_$CP31_N_LIST, _$CP31_N);
    CALL COMSPLIT(_$CP32_LIST, _$CP32);
    CALL COMSPLIT(_$CP32_N_LIST, _$CP32_N);
    CALL COMSPLIT(_$TOTAL_NG_LIST, _$TOTAL_NG);
    CALL COMSPLIT(_$CHECK_M_LIST, _$CHECK_M);
    CALL COMSPLIT(_$MD_NUM_LIST, _$MD_NUM);
    CALL COMSPLIT(_$MD_TYPE_LIST, _$MD_TYPE);

    SET _$AUTOTESTKEY = CONCAT($EQMCD, '-', $FILEDATE, '-', _$SRCKEY);

    IF EXISTS (SELECT TQMAUTOTEST.AUTOTESTKEY FROM TQMAUTOTEST WHERE TQMAUTOTEST.AUTOTESTKEY = _$AUTOTESTKEY) THEN
      SET _$SKIP = _$SKIP + 1;
    ELSE
      -- 1. 지금 선택된 생산품 (검사 뒤에 고른 생산품이면 쓰지 않음)
      SET _$ITEMID = IFNULL((SELECT CAST(PRDLINEITEM.ITEMID AS CHAR)
                               FROM PRDLINEITEM
                               WHERE PRDLINEITEM.LINECD = $LINECD
                                 AND PRDLINEITEM.PRCCD = $PRCCD
                                 AND PRDLINEITEM.EQMCD = $EQMCD
                                 AND PRDLINEITEM.ITEMID <> 0
                                 AND PRDLINEITEM.INPUTTIME <= _$DATENOW
                               ORDER BY PRDLINEITEM.INPUTTIME DESC
                               LIMIT 1), '');

      -- 2. 없으면 검사 시각이 들어가는 작업이력
      IF _$ITEMID = '' THEN
        SET _$ITEMID = IFNULL((SELECT PRDWORK.ITEMID
                                 FROM PRDWORK
                                 WHERE PRDWORK.LINECD = $LINECD
                                   AND PRDWORK.PRCCD = $PRCCD
                                   AND PRDWORK.EQMCD = $EQMCD
                                   AND PRDWORK.WORKSTIME <> ''
                                   AND PRDWORK.WORKSTIME <= _$DATENOW
                                   AND (PRDWORK.WORKETIME = '' OR PRDWORK.WORKETIME >= _$DATENOW)
                                 ORDER BY PRDWORK.WORKSTIME DESC
                                 LIMIT 1), '');
      END IF;

      INSERT INTO TQMAUTOTEST (
          AUTOTESTKEY, FILENM, SRCKEY, LINECD, PRCCD, EQMCD, ITEMID, DATENOW,
          SERIAL_CODE, WORKER, CP01, CP01_N, CP02, CP02_N, CP03, CP03_N,
          CP04, CP04_N, CP05, CP05_N, CP06, CP06_N, CP07, CP07_N,
          CP08, CP08_N, CP09, CP09_N, CP10, CP10_N, CP11, CP11_N,
          CP12, CP12_N, CP13, CP13_N, CP14, CP14_N, CP15, CP15_N,
          CP16, CP16_N, CP17, CP17_N, CP18, CP18_N, CP19, CP19_N,
          CP20, CP20_N, CP21, CP21_N, CP22, CP22_N, CP23, CP23_N,
          CP24, CP24_N, CP25, CP25_N, CP26, CP26_N, CP27, CP27_N,
          CP28, CP28_N, CP29, CP29_N, CP30, CP30_N, CP31, CP31_N,
          CP32, CP32_N, TOTAL_NG, CHECK_M, MD_NUM, MD_TYPE, RTIME, REMP,
          RPRG, MTIME, MEMP, MPRG
      ) VALUES (
          _$AUTOTESTKEY
        , $FILENM
        , CAST(_$SRCKEY AS SIGNED)
        , $LINECD
        , $PRCCD
        , $EQMCD
        , _$ITEMID
        , IFNULL(_$DATENOW, '')
        , IFNULL(_$SERIAL_CODE, '')
        , IFNULL(_$WORKER, '')
        , IFNULL(_$CP01, '')
        , IFNULL(_$CP01_N, '')
        , IFNULL(_$CP02, '')
        , IFNULL(_$CP02_N, '')
        , IFNULL(_$CP03, '')
        , IFNULL(_$CP03_N, '')
        , IFNULL(_$CP04, '')
        , IFNULL(_$CP04_N, '')
        , IFNULL(_$CP05, '')
        , IFNULL(_$CP05_N, '')
        , IFNULL(_$CP06, '')
        , IFNULL(_$CP06_N, '')
        , IFNULL(_$CP07, '')
        , IFNULL(_$CP07_N, '')
        , IFNULL(_$CP08, '')
        , IFNULL(_$CP08_N, '')
        , IFNULL(_$CP09, '')
        , IFNULL(_$CP09_N, '')
        , IFNULL(_$CP10, '')
        , IFNULL(_$CP10_N, '')
        , IFNULL(_$CP11, '')
        , IFNULL(_$CP11_N, '')
        , IFNULL(_$CP12, '')
        , IFNULL(_$CP12_N, '')
        , IFNULL(_$CP13, '')
        , IFNULL(_$CP13_N, '')
        , IFNULL(_$CP14, '')
        , IFNULL(_$CP14_N, '')
        , IFNULL(_$CP15, '')
        , IFNULL(_$CP15_N, '')
        , IFNULL(_$CP16, '')
        , IFNULL(_$CP16_N, '')
        , IFNULL(_$CP17, '')
        , IFNULL(_$CP17_N, '')
        , IFNULL(_$CP18, '')
        , IFNULL(_$CP18_N, '')
        , IFNULL(_$CP19, '')
        , IFNULL(_$CP19_N, '')
        , IFNULL(_$CP20, '')
        , IFNULL(_$CP20_N, '')
        , IFNULL(_$CP21, '')
        , IFNULL(_$CP21_N, '')
        , IFNULL(_$CP22, '')
        , IFNULL(_$CP22_N, '')
        , IFNULL(_$CP23, '')
        , IFNULL(_$CP23_N, '')
        , IFNULL(_$CP24, '')
        , IFNULL(_$CP24_N, '')
        , IFNULL(_$CP25, '')
        , IFNULL(_$CP25_N, '')
        , IFNULL(_$CP26, '')
        , IFNULL(_$CP26_N, '')
        , IFNULL(_$CP27, '')
        , IFNULL(_$CP27_N, '')
        , IFNULL(_$CP28, '')
        , IFNULL(_$CP28_N, '')
        , IFNULL(_$CP29, '')
        , IFNULL(_$CP29_N, '')
        , IFNULL(_$CP30, '')
        , IFNULL(_$CP30_N, '')
        , IFNULL(_$CP31, '')
        , IFNULL(_$CP31_N, '')
        , IFNULL(_$CP32, '')
        , IFNULL(_$CP32_N, '')
        , IFNULL(_$TOTAL_NG, '')
        , IFNULL(_$CHECK_M, '')
        , CAST(IFNULL(NULLIF(_$MD_NUM, ''), '0') AS SIGNED)
        , CAST(IFNULL(NULLIF(_$MD_TYPE, ''), '0') AS SIGNED)
        , CALLTIME()
        , CALLEMP()
        , CALLPRG()
        , CALLTIME()
        , CALLEMP()
        , CALLPRG()
      );

      SET _$CNT = _$CNT + 1;
    END IF;
  END WHILE;

  SELECT _$CNT AS SAVECNT, _$SKIP AS SKIPCNT;

-- ****************************************************************************
END CASE; END
