CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TQC1001_CODE(
-- *****************************************************************************
-- Comment: 검사기준 목록 관리 (자주검사 기준관리 TQC1001_R02 · 출하검사 기준관리 TQC1001_R03 공용 팝업)
--          검사기준 그리드 콤보 칸의 공통코드(COMTYPE)를 화면에서 바로 추가·수정·삭제
--          대상 : STDCHKTP 검사방법, STDMACHINE 측정기기, STDPOINT 측정부위, STDCYCLE 검사주기, STDUNIT 단위
--          검사방법·검사주기는 코드가 판정 방식·검사 횟수 계산(TML2010_R01, TAL2001_R01 등)에 쓰여서 이름·순서만 바꿈 (추가·삭제·사용 해제 막음)
--          코드(TPCD)는 저장할 때 자동으로 붙임 (그 목록의 숫자 코드 중 가장 큰 값 + 1, 자릿수는 기존 코드와 같게)
--          검사기준(MSTRPTREV_DETAIL)·검사항목(MSTSTD)에서 쓰는 값은 삭제 불가 → 사용 해제(USEYN = N, 목록에서만 숨김)
-- Create: 2026-12-17 신정수
-- *****************************************************************************
  IN $GPCD        VARCHAR(20),   -- 목록 종류 (공통코드 그룹)
  IN $TPCD_LIST   MEDIUMTEXT,    -- 코드 (새 줄은 빈값)
  IN $TPNM_LIST   MEDIUMTEXT,    -- 이름
  IN $SORTNO_LIST MEDIUMTEXT,    -- 순서
  IN $USEYN_LIST  MEDIUMTEXT,    -- 사용 (Y/N)
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$TPCD   VARCHAR(100);
  DECLARE _$TPNM   VARCHAR(1000);
  DECLARE _$SORTNO VARCHAR(100);
  DECLARE _$USEYN  VARCHAR(10);
  DECLARE _$LOCKYN CHAR(1) DEFAULT 'N';   -- Y = 이름·순서만 바꿀 수 있는 목록
  DECLARE _$GPNM   VARCHAR(100) DEFAULT '';
  DECLARE _$NO     INT;
  DECLARE _$LEN    INT;
  DECLARE _$CNT    INT;
  DECLARE _$L_TPCD  MEDIUMTEXT;   -- 검사용 사본 (COMSPLIT 이 목록을 줄여 나가서)
  DECLARE _$L_TPNM  MEDIUMTEXT;
  DECLARE _$L_USEYN MEDIUMTEXT;
  DECLARE _$NAMES   MEDIUMTEXT;   -- 이번에 저장하는 이름들 '|이름|이름|' (공백 뺌)

  SET _$GPNM = CASE $GPCD
                 WHEN 'STDCHKTP'   THEN '검사방법'
                 WHEN 'STDMACHINE' THEN '측정기기'
                 WHEN 'STDPOINT'   THEN '측정부위'
                 WHEN 'STDCYCLE'   THEN '검사주기'
                 WHEN 'STDUNIT'    THEN '단위'
                 ELSE '' END;
  SET _$LOCKYN = IF($GPCD IN ('STDCHKTP', 'STDCYCLE'), 'Y', 'N');

-- ****************************************************************************
CASE $CALLTYPE
-- * ***************************************************************************
-- 화면을 열 때·저장 후 : 다섯 목록 전체 (사용 해제한 값도 줌. 그리드에 예전 값 이름을 보여주려고. 드롭다운에는 USEYN = Y 만)
WHEN 'LIST_ALL' THEN

  SELECT COMTYPE.GPCD, COMTYPE.TPNM AS Label, COMTYPE.TPCD AS Value, COMTYPE.USEYN
    FROM COMTYPE
   WHERE COMTYPE.GPCD IN ('STDCHKTP', 'STDMACHINE', 'STDPOINT', 'STDCYCLE', 'STDUNIT')
   ORDER BY COMTYPE.GPCD, COMTYPE.SORTNO, COMTYPE.TPCD;

-- * ***************************************************************************
-- 팝업 : 한 목록 + 쓰는 곳 건수 (검사기준 줄 + 검사항목)
WHEN 'LIST_CODE' THEN

  IF _$GPNM = '' THEN
    CALL COMERR('관리할 수 없는 목록입니다.');
    LEAVE PROC;
  END IF;

  SELECT COMTYPE.TPCD, COMTYPE.TPNM, COMTYPE.SORTNO, COMTYPE.USEYN,
         _$LOCKYN AS LOCKYN,
         (SELECT COUNT(*) FROM MSTRPTREV_DETAIL
           WHERE CASE $GPCD
                   WHEN 'STDCHKTP'   THEN MSTRPTREV_DETAIL.STDCHKTP
                   WHEN 'STDMACHINE' THEN MSTRPTREV_DETAIL.STDMACHINE
                   WHEN 'STDPOINT'   THEN MSTRPTREV_DETAIL.STDPOINT
                   WHEN 'STDCYCLE'   THEN MSTRPTREV_DETAIL.STDCYCLE
                   WHEN 'STDUNIT'    THEN MSTRPTREV_DETAIL.STDUNIT
                 END = COMTYPE.TPCD)
       + (SELECT COUNT(*) FROM MSTSTD
           WHERE CASE $GPCD
                   WHEN 'STDCHKTP'   THEN MSTSTD.STDCHKTP
                   WHEN 'STDMACHINE' THEN MSTSTD.STDMACHINE
                   WHEN 'STDPOINT'   THEN MSTSTD.STDPOINT
                   WHEN 'STDCYCLE'   THEN MSTSTD.STDCYCLE
                   WHEN 'STDUNIT'    THEN MSTSTD.STDUNIT
                 END = COMTYPE.TPCD) AS USECNT
    FROM COMTYPE
   WHERE COMTYPE.GPCD = $GPCD
   ORDER BY COMTYPE.SORTNO, COMTYPE.TPCD;

-- * ***************************************************************************
-- 팝업 [저장] : 새 줄은 코드를 붙여 추가, 있던 줄은 이름·순서·사용 수정
WHEN 'SAVE_CODE' THEN

  IF _$GPNM = '' THEN
    CALL COMERR('관리할 수 없는 목록입니다.');
    LEAVE PROC;
  END IF;

  -- 1) 먼저 전체를 검사 (중간에 막히면 일부만 저장되는 일이 없게. 트랜잭션 없음)
  SET _$L_TPCD = $TPCD_LIST;
  SET _$L_TPNM = $TPNM_LIST;
  SET _$L_USEYN = $USEYN_LIST;
  SET _$NAMES = '|';

  WHILE LENGTH(_$L_USEYN) > 0 DO
    CALL COMSPLIT(_$L_TPCD, _$TPCD);
    CALL COMSPLIT(_$L_TPNM, _$TPNM);
    CALL COMSPLIT(_$L_USEYN, _$USEYN);

    SET _$TPCD = TRIM(IFNULL(_$TPCD, ''));
    SET _$TPNM = TRIM(IFNULL(_$TPNM, ''));

    IF _$TPNM = '' THEN
      CALL COMERR(CONCAT(_$GPNM, ' 이름이 비어 있는 줄이 있습니다.'));
      LEAVE PROC;
    END IF;

    IF _$TPCD = '' AND _$LOCKYN = 'Y' THEN
      CALL COMERR(CONCAT(_$GPNM, '은(는) 판정·검사 횟수 계산에 쓰여서 새 값을 추가할 수 없습니다. 이름·순서만 바꿀 수 있습니다.'));
      LEAVE PROC;
    END IF;

    -- 같은 목록에 같은 이름 (공백 무시) 이 있으면 막음 : 저장된 다른 값, 이번에 같이 저장하는 줄
    IF EXISTS (SELECT 1 FROM COMTYPE
                WHERE COMTYPE.GPCD = $GPCD
                  AND COMTYPE.TPCD <> _$TPCD
                  AND REPLACE(COMTYPE.TPNM, ' ', '') = REPLACE(_$TPNM, ' ', ''))
       OR LOCATE(CONCAT('|', REPLACE(_$TPNM, ' ', ''), '|'), _$NAMES) > 0 THEN
      CALL COMERR(CONCAT(_$GPNM, ' 목록에 같은 이름이 이미 있습니다 : ', _$TPNM));
      LEAVE PROC;
    END IF;
    SET _$NAMES = CONCAT(_$NAMES, REPLACE(_$TPNM, ' ', ''), '|');
  END WHILE;

  -- 2) 저장
  WHILE LENGTH($USEYN_LIST) > 0 DO
    CALL COMSPLIT($TPCD_LIST, _$TPCD);
    CALL COMSPLIT($TPNM_LIST, _$TPNM);
    CALL COMSPLIT($SORTNO_LIST, _$SORTNO);
    CALL COMSPLIT($USEYN_LIST, _$USEYN);

    SET _$TPCD = TRIM(IFNULL(_$TPCD, ''));
    SET _$TPNM = TRIM(IFNULL(_$TPNM, ''));
    SET _$USEYN = IF(_$USEYN = 'Y', 'Y', 'N');
    SET _$SORTNO = IF(TRIM(IFNULL(_$SORTNO, '')) REGEXP '^[0-9]+$', TRIM(_$SORTNO), '0');

    IF _$TPCD = '' THEN
      -- 새 값
      SELECT IFNULL(MAX(CAST(COMTYPE.TPCD AS UNSIGNED)), 0) + 1, IFNULL(MAX(LENGTH(COMTYPE.TPCD)), 2)
        INTO _$NO, _$LEN
        FROM COMTYPE
       WHERE COMTYPE.GPCD = $GPCD
         AND COMTYPE.TPCD REGEXP '^[0-9]+$';

      SET _$TPCD = LPAD(_$NO, GREATEST(_$LEN, LENGTH(_$NO)), '0');

      INSERT INTO COMTYPE (
        GPCD, TPCD, TPNM, SORTNO, USEYN,
        REF01, REF02, REF03, REF04, REF05,
        REF06, REF07, REF08, REF09, REF10,
        REF11, REF12, REF13, REF14, REF15,
        REF16, REF17, REF18, REF19, REF20,
        REMARK, RTIME, REMP, RPRG
      ) VALUES (
        $GPCD, _$TPCD, _$TPNM, _$SORTNO, _$USEYN,
        '', '', '', '', '',
        '', '', '', '', '',
        '', '', '', '', '',
        '', '', '', '', '',
        '', CALLTIME(), CALLEMP(), CALLPRG()
      );
    ELSE
      -- 있던 값 : 이름·순서 (잠긴 목록은 사용 여부는 그대로)
      UPDATE COMTYPE SET
             COMTYPE.TPNM   = _$TPNM,
             COMTYPE.SORTNO = _$SORTNO,
             COMTYPE.USEYN  = IF(_$LOCKYN = 'Y', COMTYPE.USEYN, _$USEYN),
             COMTYPE.MTIME  = CALLTIME(),
             COMTYPE.MEMP   = CALLEMP(),
             COMTYPE.MPRG   = CALLPRG()
       WHERE COMTYPE.GPCD = $GPCD
         AND COMTYPE.TPCD = _$TPCD;
    END IF;
  END WHILE;

-- * ***************************************************************************
-- 팝업 [삭제] : 아무 데서도 안 쓰는 값만 지움
WHEN 'DEL_CODE' THEN

  IF _$GPNM = '' THEN
    CALL COMERR('관리할 수 없는 목록입니다.');
    LEAVE PROC;
  END IF;

  IF _$LOCKYN = 'Y' THEN
    CALL COMERR(CONCAT(_$GPNM, '은(는) 판정·검사 횟수 계산에 쓰여서 삭제할 수 없습니다.'));
    LEAVE PROC;
  END IF;

  -- 1) 먼저 쓰는 곳이 있는지 전부 검사 (하나라도 있으면 아무것도 안 지움)
  SET _$L_TPCD = $TPCD_LIST;
  WHILE LENGTH(_$L_TPCD) > 0 DO
    CALL COMSPLIT(_$L_TPCD, _$TPCD);
    SET _$TPCD = TRIM(IFNULL(_$TPCD, ''));

    IF _$TPCD <> '' THEN
      SELECT (SELECT COUNT(*) FROM MSTRPTREV_DETAIL
               WHERE CASE $GPCD
                       WHEN 'STDMACHINE' THEN MSTRPTREV_DETAIL.STDMACHINE
                       WHEN 'STDPOINT'   THEN MSTRPTREV_DETAIL.STDPOINT
                       WHEN 'STDUNIT'    THEN MSTRPTREV_DETAIL.STDUNIT
                     END = _$TPCD)
           + (SELECT COUNT(*) FROM MSTSTD
               WHERE CASE $GPCD
                       WHEN 'STDMACHINE' THEN MSTSTD.STDMACHINE
                       WHEN 'STDPOINT'   THEN MSTSTD.STDPOINT
                       WHEN 'STDUNIT'    THEN MSTSTD.STDUNIT
                     END = _$TPCD)
        INTO _$CNT;

      IF _$CNT > 0 THEN
        CALL COMERR(CONCAT('[', IFNULL((SELECT COMTYPE.TPNM FROM COMTYPE WHERE COMTYPE.GPCD = $GPCD AND COMTYPE.TPCD = _$TPCD), _$TPCD), '] 은(는) 검사기준 ', _$CNT,
                           '건에서 쓰고 있어 삭제할 수 없습니다. 사용 체크를 풀고 저장하면 목록에서만 숨겨집니다.'));
        LEAVE PROC;
      END IF;
    END IF;
  END WHILE;

  -- 2) 삭제
  WHILE LENGTH($TPCD_LIST) > 0 DO
    CALL COMSPLIT($TPCD_LIST, _$TPCD);
    DELETE FROM COMTYPE
     WHERE COMTYPE.GPCD = $GPCD
       AND COMTYPE.TPCD = TRIM(IFNULL(_$TPCD, ''));
  END WHILE;

-- * ***************************************************************************
END CASE; END
