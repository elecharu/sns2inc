-- *****************************************************************************
-- Comment: 2공장(MSTEMP.BDVCD = '71') 재직 사원 로그인 계정 일괄 생성
--          USERID = 사번(MSTEMP.EMPCD, 사원정보 화면의 '사번'), 사원명은 SYSUSER.EMPCD 로 MSTEMP 와 연결
--          권한 = 개발자(AUTCD 'ALL'), 초기 비밀번호는 전원 동일 (첫 로그인 후 각자 변경)
--          이미 있는 USERID 는 건너뜀 (다시 실행해도 안전)
-- Create: 2026-12-16 김영철
-- *****************************************************************************
INSERT INTO SYSUSER (USERID, USERPASS, WEBUSERPASS, EMPCD, CUSTCD, LOCKYN, JUDGEDELYN, AUTCD, LANGUAGE, REMARK,
                     RTIME, REMP, RPRG, MTIME, MEMP, MPRG)
SELECT MSTEMP.EMPCD, '', SHA2(CONCAT('SB', 'sns2123!@#'), 256), MSTEMP.EMPCD, '', 'N', 'Y', 'ALL', '', '사원ID 일괄 생성',
       GETTIME(), 'admin', 'SYSUSER_INSERT', GETTIME(), 'admin', 'SYSUSER_INSERT'
  FROM MSTEMP
 WHERE MSTEMP.BDVCD = '71'
   AND MSTEMP.EMPCD <> ''
   AND MSTEMP.LEAVEDATE = ''
   AND NOT EXISTS (SELECT 1 FROM SYSUSER WHERE SYSUSER.USERID = MSTEMP.EMPCD);

INSERT INTO SYSAUTUSER (USERID, AUTCD, USEYN, REMARK, RTIME, REMP, RPRG, MTIME, MEMP, MPRG)
SELECT SYSUSER.USERID, 'ALL', 'Y', '', GETTIME(), 'admin', 'SYSUSER_INSERT', GETTIME(), 'admin', 'SYSUSER_INSERT'
  FROM SYSUSER
 WHERE SYSUSER.RPRG = 'SYSUSER_INSERT'
   AND NOT EXISTS (SELECT 1 FROM SYSAUTUSER WHERE SYSAUTUSER.USERID = SYSUSER.USERID AND SYSAUTUSER.AUTCD = 'ALL');