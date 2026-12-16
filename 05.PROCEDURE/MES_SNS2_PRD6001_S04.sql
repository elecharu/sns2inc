CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD6001_S04(
-- *****************************************************************************
-- Comment: 설비 일상점검 결과 조회 (웹, 기간 전체를 한 번에)
--          ) LIST : 점검 1회 × 점검항목 = 1줄 (CHKRSTEQM × CHKRSTEQMKND, CHKTP = '01' 일상점검, 2공장 설비)
--          점검일자 = CHKRSTEQM.BASEDATE (작업일 기준)
--          근무조 = 점검시각(CHKTIME)이 주간시작(PP161100N.REF01) ~ 야간시작(PP161102N.REF01) 사이면 주간, 그 밖은 야간
--          판정 규칙은 PRD6001_S01 과 같다
--            NG = 점검값 NG, 또는 그 점검에 쓴 계획 REV 의 판정범위(MSTEQMREV_DETAIL.MINVAL ~ MAXVAL) 밖
--            점검값이 비어 있으면 판정 없음
-- Create: 2026-12-08 신정수
-- Modify: 2026-12-14 신정수 같은 점검코드를 판정범위만 달리해 여러 줄 (순번 CHKSEQ): 계획 판정범위 연결을 점검코드 + 순번으로. 파라미터 변경 없음
--         2026-12-16 신정수 저장된 판정(CHKRSTEQMKND.JUDGE Y/N, 자동판정·직접 판정)이 있으면 그 판정으로. 없는 예전 실적은 점검값으로 다시 판정하고,
--                            점검기준 해석 불가(판정방식 빈값) 숫자 항목은 판정 빈칸. 파라미터 변경 없음
-- *****************************************************************************
  IN $SDATE       VARCHAR(10),      -- 점검일자 시작
  IN $EDATE       VARCHAR(10),      -- 점검일자 종료
  IN $LINECD      VARCHAR(20),      -- 작업장
  IN $EQMTP       VARCHAR(50),      -- 공정 (MSTEQM.EQMTP, FM100)
  IN $EQMGROUP1   VARCHAR(50),      -- 라인 (MSTEQM.EQMGROUP1, FM113)
  IN $EQMCD       VARCHAR(20),      -- 설비코드
  IN $NGONLY      VARCHAR(1),       -- NG만 (Y = 판정 NG 항목만)
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$DAYST VARCHAR(5);       -- 주간 시작 (PP161100N.REF01)
  DECLARE _$NIGHTST VARCHAR(5);     -- 야간 시작 (PP161102N.REF01)
-- *****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST' THEN  -- 점검 1회 × 점검항목 줄

  IF IFNULL($SDATE, '') = '' OR IFNULL($EDATE, '') = '' THEN
    CALL COMERR('점검일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  SET _$DAYST = IFNULL(NULLIF((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161100N'), ''), '06:00');
  SET _$NIGHTST = IFNULL(NULLIF((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N'), ''), '16:00');

  SELECT
      RST.BASEDATE
    , RST.CHKTIME
    , IF(RST.CHKTIME >= _$DAYST AND RST.CHKTIME < _$NIGHTST, '주간', '야간') AS DNTPNM
    , RST.LINENM
    , RST.EQMTPNM
    , RST.EQMGROUP1NM
    , RST.FANO
    , RST.EQMNM
    , RST.CHKKNDNM
    , RST.CHKLOCNM
    , RST.CHKMTHNM
    , RST.CHKSTD
    , RST.CHKVALUE
    , CASE
        WHEN RST.CHKVALUE = '' THEN ''
        WHEN RST.NGYN = '-' THEN ''   -- 2026-12-16 해석 불가 항목인데 판정을 안 고른 예전 실적
        WHEN RST.NGYN = 'Y' THEN 'NG'
      ELSE 'OK' END AS JUDGENM
    , RST.ITEMREMARK
    , RST.EMPNM
    , RST.PROBLEM
    , RST.SOLUTION
    , RST.REVNM
    , RST.CHKRSTKEY
  FROM (
        SELECT
            CHKRSTEQM.BASEDATE
          , SUBSTRING(CHKRSTEQM.CHKTIME, 12, 5) AS CHKTIME
          , IFNULL(MSTLINE.LINENM, '') AS LINENM
          , IFNULL(GPCD('FM100', MSTEQM.EQMTP), '') AS EQMTPNM
          , IFNULL(GPCD('FM113', MSTEQM.EQMGROUP1), '') AS EQMGROUP1NM
          , MSTEQM.FANO
          , MSTEQM.EQMNM
          , CHKRSTEQMKND.CHKKNDNM
          , COALESCE(NULLIF(GPCD('CHKLOC', CHKRSTEQMKND.CHKLOC), ''), CHKRSTEQMKND.CHKLOC) AS CHKLOCNM
          , COALESCE(NULLIF(GPCD('CHKMTH', CHKRSTEQMKND.CHKMTH), ''), CHKRSTEQMKND.CHKMTH) AS CHKMTHNM
          , IFNULL(MSTEQMREV_DETAIL.CHKSTD, '') AS CHKSTD
          , TRIM(CHKRSTEQMKND.CHKVALUE) AS CHKVALUE
          , CASE
              WHEN CHKRSTEQMKND.JUDGE IN ('Y', 'N') THEN IF(CHKRSTEQMKND.JUDGE = 'N', 'Y', 'N')   -- 2026-12-16 저장된 판정 우선 (자동판정·직접 판정)
              -- 아래는 판정을 저장하기 전 예전 실적: 점검값으로 다시 판정
              WHEN UPPER(TRIM(CHKRSTEQMKND.CHKVALUE)) IN ('OK', 'NG') THEN IF(UPPER(TRIM(CHKRSTEQMKND.CHKVALUE)) = 'NG', 'Y', 'N')
              -- 2026-12-16 점검기준 해석 불가(판정방식 빈값) 항목은 작업자가 고른 판정 (안 고른 예전 실적은 판정 없음 '-')
              WHEN IFNULL(MSTEQMREV_DETAIL.STDTP, '') = '' AND IFNULL(MSTEQMREV_DETAIL.CHKSTD, '') <> '' THEN
                CASE CHKRSTEQMKND.JUDGE WHEN 'N' THEN 'Y' WHEN 'Y' THEN 'N' ELSE '-' END
              WHEN MSTEQMREV_DETAIL.STDTP = 'RANGE'
               AND TRIM(CHKRSTEQMKND.CHKVALUE) REGEXP '^-?[0-9]+(\\.[0-9]+)?$'
               AND (   (MSTEQMREV_DETAIL.MINVAL IS NOT NULL AND CAST(TRIM(CHKRSTEQMKND.CHKVALUE) AS DECIMAL(20, 6)) < MSTEQMREV_DETAIL.MINVAL)
                    OR (MSTEQMREV_DETAIL.MAXVAL IS NOT NULL AND CAST(TRIM(CHKRSTEQMKND.CHKVALUE) AS DECIMAL(20, 6)) > MSTEQMREV_DETAIL.MAXVAL)) THEN 'Y'
            ELSE 'N' END AS NGYN
          , CHKRSTEQMKND.REMARK AS ITEMREMARK
          , IFNULL(MSTEMP.EMPNM, CHKRSTEQM.EMPCD) AS EMPNM
          , CHKRSTEQM.PROBLEM
          , CHKRSTEQM.SOLUTION
          , IFNULL(CONCAT('REV.', MSTEQMREV_HEADER.REVNUM), '') AS REVNM
          , CHKRSTEQM.CHKRSTKEY
          , CHKRSTEQM.CHKTIME AS CHKTIME_FULL
          , MSTEQM.LINECD
          , MSTEQM.EQMTP
          , MSTEQM.EQMGROUP1
          , CHKRSTEQMKND.PLANTP
          , CHKRSTEQMKND.SORTNO
          , CHKRSTEQMKND.CHKKNDCD
          , CHKRSTEQMKND.CHKSEQ   -- 2026-12-14
        FROM CHKRSTEQM
        INNER JOIN CHKRSTEQMKND
          ON CHKRSTEQMKND.CHKRSTKEY = CHKRSTEQM.CHKRSTKEY
        INNER JOIN MSTEQM
          ON MSTEQM.FANO = CHKRSTEQM.EQMCD
         AND MSTEQM.FACTORYCD = '07'
        LEFT JOIN MSTLINE
          ON MSTLINE.LINECD = MSTEQM.LINECD
        LEFT JOIN MSTEQMREV_HEADER   -- 그 점검에 쓴 설비 계획 REV
          ON MSTEQMREV_HEADER.REVCD = CHKRSTEQM.REVCD
        LEFT JOIN MSTEQMREV_DETAIL   -- 그 점검에 쓴 계획 REV 의 점검기준·판정범위
          ON MSTEQMREV_DETAIL.REVCD = IF(CHKRSTEQMKND.PLANTP = 'G', CHKRSTEQM.GRPREVCD, CHKRSTEQM.REVCD)
         AND MSTEQMREV_DETAIL.CHKKNDCD = CHKRSTEQMKND.CHKKNDCD
         AND MSTEQMREV_DETAIL.CHKSEQ = CHKRSTEQMKND.CHKSEQ   -- 2026-12-14
        LEFT JOIN MSTEMP
          ON MSTEMP.EMPCD = CHKRSTEQM.EMPCD
        WHERE CHKRSTEQM.CHKTP = '01'
          AND CHKRSTEQM.BASEDATE BETWEEN $SDATE AND $EDATE
          AND (IFNULL($EQMCD, '') = '' OR CHKRSTEQM.EQMCD = $EQMCD)
          AND (IFNULL($LINECD, '') = '' OR MSTEQM.LINECD = $LINECD)
          AND (IFNULL($EQMTP, '') = '' OR MSTEQM.EQMTP = $EQMTP)
          AND (IFNULL($EQMGROUP1, '') = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
       ) AS RST
  WHERE (IFNULL($NGONLY, '') <> 'Y' OR RST.NGYN = 'Y')
  ORDER BY RST.BASEDATE, RST.CHKTIME_FULL, RST.LINECD, RST.EQMTP, RST.EQMGROUP1, RST.FANO, RST.CHKRSTKEY,
           (RST.PLANTP = 'G') DESC, RST.SORTNO, RST.CHKKNDCD, RST.CHKSEQ
  ;

END CASE;
-- *****************************************************************************
END
