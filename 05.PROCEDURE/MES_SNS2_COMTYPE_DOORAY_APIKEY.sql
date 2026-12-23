-- 2026-11-27 김영철 두레이 API 토큰 공통코드 등록 (TML2050 생산기술팀 호출 알림, 프로시저 TML2050_R01 LIST_NOTICE 가 읽음)
--   GPCD = DOORAY, TPCD = APIKEY, REF01 = 토큰 (두레이 연동 문서의 헤더 'Authorization : dooray-api <토큰>' 의 <토큰>, 'dooray-api ' 는 제외)
--   실행할 때 '<토큰>' 을 실제 값으로 바꿔서 실행한다. 토큰을 이 파일에 적어 커밋하지 말 것

INSERT INTO COMTYPE (GPCD, TPCD, TPNM, SORTNO, BASECD, USEYN, REF01, REMARK, RTIME, REMP, RPRG)
VALUES ('DOORAY', 'APIKEY', '두레이 API 키', 2, '', 'Y', '<토큰>',
        '두레이 API 호출 헤더(Authorization: dooray-api <토큰>)에 넣는 토큰. REF01 = 토큰. TML2050 생산기술팀 호출 알림',
        DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'), 'admin', 'TML2050_R01')
ON DUPLICATE KEY UPDATE REF01 = VALUES(REF01), USEYN = 'Y', MTIME = VALUES(RTIME), MEMP = 'admin', MPRG = 'TML2050_R01';

-- 확인 (토큰 값은 보이지 않게 길이만)
SELECT GPCD, TPCD, TPNM, USEYN, LENGTH(REF01) AS REF01_LEN FROM COMTYPE WHERE GPCD = 'DOORAY';
