-- 2026-11-30 김영철 ERP(MS-SQL) 접속 정보 공통코드 등록 (재고조회 PRD4001_S01·S02 의 공통매출 창고 조회, 웹 CONTROLLER\ErpWhStock 가 읽음)
--   GPCD = ERPDB, TPCD = STOCK
--   REF01 = 서버 주소, REF02 = 포트(기본 포트 1433 이면 빈칸), REF03 = DB명, REF04 = 계정, REF05 = 비밀번호
--   실행할 때 '<...>' 를 실제 값으로 바꿔서 실행한다. 비밀번호를 이 파일에 적어 커밋하지 말 것

INSERT INTO COMTYPE (GPCD, TPCD, TPNM, SORTNO, BASECD, USEYN, REF01, REF02, REF03, REF04, REF05, REMARK, RTIME, REMP, RPRG)
VALUES ('ERPDB', 'STOCK', 'ERP 재고조회 접속정보', 1, '', 'Y',
        '210.101.190.138', '', 'INTERFACE', '<계정>', '<비밀번호>',   -- 포트 빈칸 = 1433. DB명: 같은 프로시저가 INTERFACE·SNSERP 둘 다 있음
        'ERP MS-SQL 접속. REF01=서버, REF02=포트, REF03=DB명, REF04=계정, REF05=비밀번호. 재고조회 PRD4001 공통매출 창고',
        DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'), 'admin', 'PRD4001_S01')
ON DUPLICATE KEY UPDATE REF01 = VALUES(REF01), REF02 = VALUES(REF02), REF03 = VALUES(REF03), REF04 = VALUES(REF04), REF05 = VALUES(REF05),
                        USEYN = 'Y', MTIME = VALUES(RTIME), MEMP = 'admin', MPRG = 'PRD4001_S01';

-- 확인 (비밀번호는 보이지 않게 길이만)
SELECT GPCD, TPCD, TPNM, USEYN, REF01, REF02, REF03, REF04, LENGTH(REF05) AS REF05_LEN FROM COMTYPE WHERE GPCD = 'ERPDB';
