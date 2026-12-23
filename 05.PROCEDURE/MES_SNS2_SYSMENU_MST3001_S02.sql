-- 2026-12-01 김영철 TMS 소모품 불출이력 (MST3001_S02) 메뉴 등록
--   SYS0001_R03 (메뉴관리) 의 화면추가(ADD_WEBPRG) + 저장(SAVE_WEBPRG) 과 같은 결과: SYSPRG, SYSAUTPRG(권한), SYSMENU
--   이미 등록돼 있으면 먼저 지우고 실행하거나 SYS0001_R03 화면에서 수정한다

CALL SYS0001_R03('PRD', '60', 'MST3001_S02', 'TMS 소모품 불출이력', '30', 0, '김영철', 'NEW', '', '', '', '', '', 'ADD_WEBPRG', '');
CALL SYS0001_R03('PRD', '60', 'MST3001_S02', 'TMS 소모품 불출이력', '30', 4, '김영철', 'NEW', '', '', '', '', '', 'SAVE_WEBPRG', '');
