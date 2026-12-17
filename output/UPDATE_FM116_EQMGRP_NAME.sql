-- *****************************************************************************
-- Comment: 설비그룹(공통코드 FM116) 이름을 정기점검 엑셀 설비그룹명으로 변경 (9건)
-- Create:  2026-12-17  한성수
-- *****************************************************************************
-- 바꾸는 값 (COMTYPE GPCD = FM116, 사용 Y 그룹, 이름 TPNM 과 수정시간·수정자·수정프로그램만)
--   FM116I210N  CNC → CNC 설비
--   FM116I220N  BROACH → 브로치 설비
--   FM116I230N  GRINDING → 그라인딩, 연마기
--   FM116I240N  세척기 → 세척기,건조기
--   FM116I260N  TAPPING → 태핑센터
--   FM116I280N  마킹기 → 레이저 마킹
--   FM116I2A0N  LAPPING → 랩핑기
--   FM116I2C0N  ROLLING → 롤링기
--   FM116I2D0N  방청기 → 방청 적재기
-- 그대로 두는 값 (이미 같은 이름)
--   FM116I250N  자동검사기
--   FM116I270N  비전홀검사기
--   FM116I290N  오일홀전용기
--   FM116I2B0N  PPG
--   FM116I2E0N  자동화
-- 주의
--   FM116 은 ERP 연동 코드(등록자 ERP, 등록프로그램 IF, 시스템코드라 공통코드 화면에서 수정 불가)
--   ERP 에서 해당 코드 수정(U) 연동이 오면 MES_IF_COMTYPE 이 이름을 ERP 값으로 다시 덮어씀 → ERP 에서도 같은 이름으로 바꿔야 유지
--   사용 안 함(N) 옛 코드(FM116I2100 CNC 등)는 바꾸지 않음
-- 실행 순서: 이 파일 → INSERT_EQM1001_R03_GRP_REV0.sql (그룹 계획 등록은 코드 기준이라 이름 변경과 무관하게 동작)
-- 1 → 2 → 3 순서로 실행 (되돌릴 때만 4)
-- *****************************************************************************
USE MES_SNS2;

-- 공통 함수 CALLEMP()·CALLPRG() 가 읽는 값 (화면 저장 때 COMCALLC 가 넣는 값과 같게)
SET @CALLEMP = '9999';
SET @CALLPRG = 'SYS0001_R01';

-- *****************************************************************************
-- 1. 반영 전 확인 (OK 열이 모두 Y 여야 함)
-- *****************************************************************************
-- 등록자 9999, 등록프로그램 SYS0001_R01, 등록시간 현재 시각이 나와야 함
SELECT CALLTIME() AS MTIME, CALLEMP() AS MEMP, CALLPRG() AS MPRG;

SELECT
  COMTYPE.TPCD,
  COMTYPE.TPNM AS NOW_TPNM,
  NAME_MAP.OLD_TPNM,
  NAME_MAP.NEW_TPNM,
  COMTYPE.USEYN,
  IF(COMTYPE.TPNM IN (NAME_MAP.OLD_TPNM, NAME_MAP.NEW_TPNM) AND COMTYPE.USEYN = 'Y', 'Y', 'N') AS OK
FROM (
  SELECT 'FM116I210N' AS TPCD, 'CNC' AS OLD_TPNM, 'CNC 설비' AS NEW_TPNM
  UNION ALL SELECT 'FM116I220N', 'BROACH', '브로치 설비'
  UNION ALL SELECT 'FM116I230N', 'GRINDING', '그라인딩, 연마기'
  UNION ALL SELECT 'FM116I240N', '세척기', '세척기,건조기'
  UNION ALL SELECT 'FM116I250N', '자동검사기', '자동검사기'
  UNION ALL SELECT 'FM116I260N', 'TAPPING', '태핑센터'
  UNION ALL SELECT 'FM116I270N', '비전홀검사기', '비전홀검사기'
  UNION ALL SELECT 'FM116I280N', '마킹기', '레이저 마킹'
  UNION ALL SELECT 'FM116I290N', '오일홀전용기', '오일홀전용기'
  UNION ALL SELECT 'FM116I2A0N', 'LAPPING', '랩핑기'
  UNION ALL SELECT 'FM116I2B0N', 'PPG', 'PPG'
  UNION ALL SELECT 'FM116I2C0N', 'ROLLING', '롤링기'
  UNION ALL SELECT 'FM116I2D0N', '방청기', '방청 적재기'
  UNION ALL SELECT 'FM116I2E0N', '자동화', '자동화'
) NAME_MAP
LEFT JOIN COMTYPE ON COMTYPE.GPCD = 'FM116' AND COMTYPE.TPCD = NAME_MAP.TPCD
ORDER BY NAME_MAP.TPCD;

-- *****************************************************************************
-- 2. 이름 변경 (현재 이름이 예전 이름일 때만 바뀜)
-- *****************************************************************************
START TRANSACTION;

UPDATE COMTYPE
SET TPNM = 'CNC 설비',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I210N'
  AND TPNM = 'CNC';

UPDATE COMTYPE
SET TPNM = '브로치 설비',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I220N'
  AND TPNM = 'BROACH';

UPDATE COMTYPE
SET TPNM = '그라인딩, 연마기',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I230N'
  AND TPNM = 'GRINDING';

UPDATE COMTYPE
SET TPNM = '세척기,건조기',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I240N'
  AND TPNM = '세척기';

UPDATE COMTYPE
SET TPNM = '태핑센터',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I260N'
  AND TPNM = 'TAPPING';

UPDATE COMTYPE
SET TPNM = '레이저 마킹',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I280N'
  AND TPNM = '마킹기';

UPDATE COMTYPE
SET TPNM = '랩핑기',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I2A0N'
  AND TPNM = 'LAPPING';

UPDATE COMTYPE
SET TPNM = '롤링기',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I2C0N'
  AND TPNM = 'ROLLING';

UPDATE COMTYPE
SET TPNM = '방청 적재기',
    MTIME = CALLTIME(),
    MEMP = CALLEMP(),
    MPRG = CALLPRG()
WHERE GPCD = 'FM116'
  AND TPCD = 'FM116I2D0N'
  AND TPNM = '방청기';

COMMIT;

-- *****************************************************************************
-- 3. 반영 후 확인 (CNT 와 OKCNT 가 같아야 함, 아래 목록이 R03 설비그룹 점검계획 목록 이름)
-- *****************************************************************************
SELECT '엑셀 이름과 같은 설비그룹' AS GUBUN, COUNT(*) AS CNT, 14 AS OKCNT
FROM COMTYPE
WHERE GPCD = 'FM116'
  AND USEYN = 'Y'
  AND (TPCD, TPNM) IN (
    ('FM116I210N', 'CNC 설비'),
    ('FM116I220N', '브로치 설비'),
    ('FM116I230N', '그라인딩, 연마기'),
    ('FM116I240N', '세척기,건조기'),
    ('FM116I250N', '자동검사기'),
    ('FM116I260N', '태핑센터'),
    ('FM116I270N', '비전홀검사기'),
    ('FM116I280N', '레이저 마킹'),
    ('FM116I290N', '오일홀전용기'),
    ('FM116I2A0N', '랩핑기'),
    ('FM116I2B0N', 'PPG'),
    ('FM116I2C0N', '롤링기'),
    ('FM116I2D0N', '방청 적재기'),
    ('FM116I2E0N', '자동화')
  );

SELECT TPCD, TPNM, USEYN, MTIME, MEMP, MPRG
FROM COMTYPE
WHERE GPCD = 'FM116'
  AND TPCD IN ('FM116I210N', 'FM116I220N', 'FM116I230N', 'FM116I240N', 'FM116I250N', 'FM116I260N', 'FM116I270N', 'FM116I280N', 'FM116I290N', 'FM116I2A0N', 'FM116I2B0N', 'FM116I2C0N', 'FM116I2D0N', 'FM116I2E0N')
ORDER BY TPCD;

-- *****************************************************************************
-- 4. 되돌리기 (필요할 때만 주석 풀고 실행)
-- *****************************************************************************
-- START TRANSACTION;
-- UPDATE COMTYPE SET TPNM = 'CNC', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I210N' AND TPNM = 'CNC 설비';
-- UPDATE COMTYPE SET TPNM = 'BROACH', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I220N' AND TPNM = '브로치 설비';
-- UPDATE COMTYPE SET TPNM = 'GRINDING', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I230N' AND TPNM = '그라인딩, 연마기';
-- UPDATE COMTYPE SET TPNM = '세척기', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I240N' AND TPNM = '세척기,건조기';
-- UPDATE COMTYPE SET TPNM = 'TAPPING', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I260N' AND TPNM = '태핑센터';
-- UPDATE COMTYPE SET TPNM = '마킹기', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I280N' AND TPNM = '레이저 마킹';
-- UPDATE COMTYPE SET TPNM = 'LAPPING', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I2A0N' AND TPNM = '랩핑기';
-- UPDATE COMTYPE SET TPNM = 'ROLLING', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I2C0N' AND TPNM = '롤링기';
-- UPDATE COMTYPE SET TPNM = '방청기', MTIME = CALLTIME(), MEMP = CALLEMP(), MPRG = CALLPRG() WHERE GPCD = 'FM116' AND TPCD = 'FM116I2D0N' AND TPNM = '방청 적재기';
-- COMMIT;
