-- *****************************************************************************
-- Comment: MST3001_S03 설비부품 사용이력 조회 호출 파라미터 등록
-- Create:  2026-12-09  한성수  신규 프로시저 (6건)
-- Modify:  2026-12-09  한성수  품목유형(ITEMCG) 파라미터 추가 (7건)
-- *****************************************************************************
-- MST3001_S03 프로시저 저장 후 아래 트랜잭션을 실행
START TRANSACTION;
DELETE FROM MES_SNS2.SYSTEM_PARAMETERS
WHERE SPECIFIC_SCHEMA = 'MES_SNS2'
  AND SPECIFIC_NAME = 'MST3001_S03';

INSERT INTO MES_SNS2.SYSTEM_PARAMETERS
SELECT * FROM information_schema.PARAMETERS
WHERE SPECIFIC_SCHEMA = 'MES_SNS2'
  AND SPECIFIC_NAME = 'MST3001_S03';
COMMIT;

-- 정상 7건: SDATE 1번, EDATE 2번, ITEMID 3번, ITEMCG 4번, OUTDATE 5번, CALLTYPE 6번, KEYWORD 7번
SELECT ORDINAL_POSITION, PARAMETER_NAME, DATA_TYPE
FROM MES_SNS2.SYSTEM_PARAMETERS
WHERE SPECIFIC_SCHEMA = 'MES_SNS2'
  AND SPECIFIC_NAME = 'MST3001_S03'
ORDER BY ORDINAL_POSITION;
