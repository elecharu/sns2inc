CREATE DEFINER=`root`@`%` PROCEDURE `MES_SNS2`.`EQM1001_S01`(
-- *****************************************************************************
-- Comment: 이력카드 
-- Create: 	2025-07-04  	생성 			이대규
-- Modify: 	2026-09-16 		마이그레이션	한성수
-- 			2026-09-17 					한성수	설비이력카드(QSP-4111-03) 표준 양식 맞춤 데이터 컬럼 확장
-- 			2026-09-17 					한성수	수리시간(분) 계산 로직 변경 및 보전구분 기본값 공백 처리
-- 			2026-09-17 					한성수	컬럼 매핑 단순화(IFNULL/GPCD 통일) 및 구매가격 기본값(0(KRW)) 적용
-- 			2026-10-06 					한성수	구입금액·작업자·보전구분 매핑 보완 및 수리이력 정렬 안정화
-- 			2026-11-17 					한성수	설비 목록 공장·작업장·공정·라인 컬럼 및 검색조건 추가, EQM1001_R07과 같은 2공장 사용 설비만 조회
-- 			2026-12-07 					한성수	수리시간 0분 표시, 보전구분 작업구분(FM300) 기준 매핑(작업일지 미작성 호출 수리는 사후(돌발보전)), 구입금액 외화 없으면 원화 매입가 표시
-- *****************************************************************************
  IN $FACTORYCD        VARCHAR(20),     -- 공장
  IN $LINECD           VARCHAR(20),     -- 작업장
  IN $EQMTP            VARCHAR(20),     -- 공정 (MSTEQM.EQMTP, FM100)
  IN $EQMGROUP1        VARCHAR(20),     -- 라인 (MSTEQM.EQMGROUP1, FM113)
  IN $EQMCD            VARCHAR(20),     -- 설비코드

-- *****************************************************************************
  IN $CALLTYPE         VARCHAR(50),
  IN $KEYWORD          VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

CASE $CALLTYPE

-- *****************************************************************************
WHEN 'LIST_EQMCD' THEN  -- 설비 목록 조회 (EQM1001_R07과 같은 2공장 사용 설비, 작업장·공정·라인 조건)

  SET $FACTORYCD = '07';

  SELECT
    MSTEQM.FANO        AS EQMCD,
    MSTEQM.EQMNM,
    IFNULL(MSTEQM.FACTORYCD, '') AS FACTORYCD,
    IFNULL(MSTEQM.LINECD, '')    AS LINECD,
    IFNULL(MSTEQM.EQMTP, '')     AS EQMTP,
    IFNULL(MSTEQM.EQMGROUP1, '') AS EQMGROUP1
  FROM MSTEQM
  WHERE MSTEQM.FACTORYCD = $FACTORYCD
    AND MSTEQM.USEYN = 'Y'
    AND MSTEQM.FANO LIKE CONCAT('%', $EQMCD, '%')
    AND ($LINECD = '' OR MSTEQM.LINECD = $LINECD)
    AND ($EQMTP = '' OR MSTEQM.EQMTP = $EQMTP)
    AND ($EQMGROUP1 = '' OR MSTEQM.EQMGROUP1 = $EQMGROUP1)
  ORDER BY MSTEQM.FANO;

-- *****************************************************************************
WHEN 'CALL_RPT' THEN  -- 이력카드 출력 리포트 데이터 조회

  -- [0] 이력카드 상단 설비 마스터 정보 (QSP-4111-03 양식)
  SELECT 
    MSTEQM.FANO                                                    AS EQMCD,       -- 관리번호
    MSTEQM.EQMNM                                                   AS EQMNM,       -- 설비명
    IFNULL(MSTEQM.EQMNM_DETAIL, '')                                AS EQMSPEC,     -- 규격
    IFNULL(MSTEQM.SERNO, '')                                       AS SERNO,       -- 제조번호
    IFNULL(MSTEQM.MKCUST, '')                                      AS MKCUST,      -- 메이커 (제조사?)
    IFNULL(DATE_FORMAT(MSTEQM.MKDATE, '%Y년 %m월 %d일'), '')        AS MKDATE,      -- 제작일자
    IFNULL(MSTEQM.EPOWER, '')                                      AS EPOWER,      -- 사용전력(KVA)
    ''                                                             AS VOLT,        -- 전압(V)
    IFNULL(NULLIF(GPCD('FM110', MSTEQM.EQMGRADE), ''), MSTEQM.EQMGRADE)           AS EQMGRADE,    -- 설비등급
    COALESCE(NULLIF(MSTCUST.CUSTNM, ''), MSTEQM.OWNCUST, '') AS BUYCUST,     -- 구입회사  (소유회사?)
    IFNULL(DATE_FORMAT(MSTEQM.SETDATE, '%Y년 %m월 %d일'), '')       AS SETDATE,     -- 설치일자
    CASE WHEN IFNULL(MSTEQM.BUYFAMT, 0) > 0
      THEN CONCAT(FORMAT(MSTEQM.BUYFAMT, 0), '(', IFNULL(NULLIF(GPCD('BC400', MSTEQM.CURY_BC), ''), 'KRW'), ')')
      ELSE CONCAT(FORMAT(IFNULL(MSTEQM.BUYAMT, 0), 0), '(KRW)')
    END                                                            AS BUYAMT,      -- 구입금액 (구매가격 없으면 원화 매입가)
    IFNULL(NULLIF(GPCD('MD111', MSTEQM.OWN_DIV), ''), MSTEQM.OWN_DIV)             AS OWN_DIV,     -- 소유구분
    IFNULL(MSTEQM.USETYPE, '')                                     AS USETYPE,     -- 가공아이템
    IFNULL(NULLIF(GPCD('FM100', MSTEQM.EQMTP), ''), MSTEQM.EQMTP)                 AS EQMTP,       -- 공정구분
    IFNULL(NULLIF(GPCD('FM113', MSTEQM.EQMGROUP1), ''), MSTEQM.EQMGROUP1)         AS EQMGROUP1,   -- 설비대분류
    IFNULL(NULLIF(GPCD('FM114', MSTEQM.EQMGROUP2), ''), MSTEQM.EQMGROUP2)         AS EQMGROUP2,   -- 설비중분류
    IFNULL(NULLIF(GPCD('FM115', MSTEQM.EQMGROUP3), ''), MSTEQM.EQMGROUP3)         AS EQMGROUP3,   -- 설비소분류
    ''                                                             AS FILEPATH,    -- 도해사진1
    ''                                                             AS FILEPATH2    -- 도해사진2
  FROM MSTEQM
  LEFT JOIN MSTCUST ON MSTCUST.CUSTCD = MSTEQM.OWNCUST
  WHERE MSTEQM.FANO = $EQMCD
  LIMIT 1;

  -- [1] 이력카드 하단 검교정 및 수리현황 정보
  SELECT 
    ROW_NUMBER() OVER (ORDER BY EQMREP.REGTIME, EQMREP.EQMREPKEY)                                         AS NO,
    IFNULL(DATE_FORMAT(EQMREP.REGTIME, '%Y년 %m월'), '')            AS REPDATE,         -- 수리일
    COALESCE(NULLIF(EQMREP.HANDLE, ''), EQMREP.MALFUNCTION, '')          AS REPKND_CONTENTS, -- 교정 및 수리내용
    FORMAT(GREATEST(IFNULL(TIMESTAMPDIFF(MINUTE, EQMREP.REPSTIME, EQMREP.REPETIME), 0), 0), 0) AS REPTIME, -- 수리시간(분), 없으면 0
    COALESCE(REPEMP.EMPNM, MSTEMP.EMPNM, EQMREP.EMPCD, '')                                   AS EMPNAME,         -- 수리인원
    IFNULL(MAINT.TPNM, '')           AS MAINT_DIV,       -- 보전구분 (작업구분, 작업일지 미작성 호출 수리는 사후(돌발보전))
    IFNULL(EQMREP.REMARK, '')                                      AS REMARK           -- 비고
  FROM EQMREP
  LEFT JOIN (
    SELECT EQMREP_EMP.EQMREPKEY,
      GROUP_CONCAT(IFNULL(MSTEMP.EMPNM, EQMREP_EMP.EMPCD) ORDER BY EQMREP_EMP.EMPCD SEPARATOR ', ') AS EMPNM
    FROM EQMREP_EMP
    INNER JOIN EQMREP ON EQMREP.EQMREPKEY = EQMREP_EMP.EQMREPKEY AND EQMREP.EQMCD = $EQMCD
    LEFT JOIN MSTEMP ON MSTEMP.EMPCD = EQMREP_EMP.EMPCD
    GROUP BY EQMREP_EMP.EQMREPKEY
  ) REPEMP ON REPEMP.EQMREPKEY = EQMREP.EQMREPKEY
  LEFT JOIN MSTEMP ON MSTEMP.EMPCD = EQMREP.EMPCD
  LEFT JOIN COMTYPE MAINT ON MAINT.GPCD = 'FM300'
    AND MAINT.TPCD = IF(IFNULL(EQMREP.WORKTP, '') = '' AND IFNULL(EQMREP.EQMCALLKEY, '') <> '', 'FM300200', EQMREP.WORKTP)
  WHERE EQMREP.EQMCD = $EQMCD
    AND EQMREP.EQMREPTP = 'EQM01'
  ORDER BY EQMREP.REGTIME, EQMREP.EQMREPKEY;

-- *****************************************************************************
END CASE;

END
