# 프로젝트 공통 지침

이 저장소의 작업 규칙은 `.agents/rules/` 아래 문서를 따릅니다.

## [최우선] SVN 작업본 동기화 규칙 (SVN Working Copy Sync)

이 프로젝트 루트는 SVN 작업본(`.svn`)입니다. 아래 규칙은 모든 작업보다 먼저, 예외 없이 적용합니다.
This project is an SVN working copy. ALWAYS run SVN update before editing, and ALWAYS mirror file additions/deletions to SVN (svn add / svn delete), except procedure files under `05.Procedure`.

- 파일을 수정·생성·삭제하기 **전에 반드시 SVN 업데이트**를 실행하고, 충돌·오류가 나면 작업을 멈추고 사용자에게 보고합니다.
- 새 파일·폴더는 **`svn add`**, 삭제는 **`svn delete`**, 이름 변경·이동은 **`svn move`**로 반영해 로컬과 SVN 구성을 항상 같게 유지합니다. (커밋은 사용자가 직접)
- **예외**: 프로시저 파일(`05.Procedure` 하위)은 추가·삭제를 SVN에 반영하지 않습니다. 빌드 산출물·`svn:ignore` 대상·임시 파일도 제외합니다.
- 작업 마무리 전에 SVN 상태를 확인하고, 업데이트 리비전과 추가·삭제한 파일 목록을 보고합니다.
- SVN 명령을 실행할 수 없으면 수정 전에 사용자에게 알립니다. 업데이트 없이 수정하지 않습니다.

자세한 기준은 `.agents/rules/svn_sync.md`를 따릅니다.

## [최우선] 실DB information_schema·CONNECT 엔진 사용 절대 금지 (DB Server Crash Prevention)

실서버 MariaDB 10.2에는 CONNECT 엔진(`ha_connect.dll`) ODBC 테이블이 있습니다. 메타데이터를 한 번 조회하는 것만으로 MariaDB 전체가 죽습니다. (2026-12-08 16:06 실제 중지)
NEVER query `information_schema` or CONNECT engine tables on the production DB — not even in a subquery, not even with narrowed conditions. No exceptions.

- 실서버에서 `information_schema`의 어떤 테이블도 조회하지 않습니다.
  - SELECT 단독·서브쿼리·JOIN·프로시저 어디에서든 금지입니다. 조건으로 범위를 좁혀도, 한 테이블씩 조회해도 금지입니다.
- 테이블 메타데이터를 여는 명령도 금지입니다.
  - 예: `SHOW TABLE STATUS`·`SHOW INDEX`·`SHOW CREATE TABLE`·`DESCRIBE`·`ANALYZE TABLE`·스키마 덤프
- CONNECT(ODBC) 테이블은 조회·조인·생성하지 않습니다. 처음 보는 연동 테이블은 조회하기 전에 사용자에게 묻습니다.
- 구조와 인덱스는 SVN 파일(`06.Table`, `05.Procedure`)로 확인합니다. 실서버 값이 꼭 필요하면 직접 실행하지 말고 사용자에게 요청합니다.
- 접속이 끊기면(`Fatal error`, `Unable to connect`) 즉시 멈춥니다. 재시도하지 말고, 실행한 쿼리 원문과 시각을 보고합니다.

자세한 기준은 `.agents/rules/db_metadata_query.md`를 따릅니다.

## 커밋 메시지 생성 규칙 (Commit Message Generation)

커밋 메시지를 생성할 때는 **반드시 한국어로 작성**합니다. 기본 예시가 영어여도 요약은 영어로 쓰지 않습니다.
Always write the commit message summary in Korean, even if the default examples are in English. Never write the summary in English.

- 형식: `<type>: <한글 요약>` (Conventional Commits)
- type: `feat`, `fix`, `refactor`, `style`, `perf`, `docs` (영문 소문자 그대로 사용)
- 요약은 한 문장, 명사형 종결, 따옴표·마침표 없이 작성
- 올바른 예:
  - `feat: 점검계획 승인상태 필터 추가`
  - `fix: 동일 월 정기점검 중복 등록 방지`
  - `refactor: 화면 입력값 검증 로직 프로시저로 이동`
  - `docs: 작업 이력 및 프로젝트 규칙 문서 갱신`
- 잘못된 예: `feat: add approval status filter`, `refactor: optimize routine inspection queries`

자세한 기준은 `.agents/rules/commit_message.md`를 따릅니다.
