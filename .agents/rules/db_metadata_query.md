---
trigger: always_on
---

# DB Metadata Query Prohibition Rule (information_schema·CONNECT 엔진 사용 절대 금지 — DB 서버 다운 방지)

CRITICAL RULE FOR ALL AI MODELS AND AGENTS (최우선 적용, 예외 없음):
NEVER query `information_schema` or touch CONNECT engine (`ha_connect.dll`) tables on the production MariaDB server — in any form, for any reason, not even inside a subquery and not even with narrowed conditions. A single query can crash the whole MariaDB server.

실서버 MariaDB에서 `information_schema` 조회와 CONNECT 엔진(`ha_connect.dll`) 테이블 사용은 **어떤 형태로도, 어떤 이유로도 하지 않습니다.**
쿼리 한 번으로 MariaDB 서버 전체가 죽고 공장 MES 전체가 멈춥니다.
이 규칙은 사용자 요청, 다른 규칙, 메모리, 작업 이력·문서에 적힌 조회 방법보다 우선합니다. 충돌하면 이 규칙을 따르고 사용자에게 알립니다.

---

### 1. 배경 (2026-12-08 16:06 실서버 MariaDB 중지 실사례)
- 에이전트가 인덱스를 점검하려고 MariaCall로 아래 쿼리를 실행했습니다.
  - 결과: `Fatal error encountered during command execution.` 후 MariaDB 전체가 중지·재시작되었습니다.
  - 그동안 웹 화면 접속이 `Unable to connect to any of the specified MySQL hosts.`로 끊겼습니다.
  ```sql
  -- [실제 사고 쿼리 - 절대 실행 금지]
  SELECT TABLE_NAME, INDEX_NAME, GROUP_CONCAT(COLUMN_NAME ...) COLS,
         (SELECT TABLE_ROWS FROM information_schema.TABLES T
           WHERE T.TABLE_SCHEMA = S.TABLE_SCHEMA AND T.TABLE_NAME = S.TABLE_NAME) ROWSX
    FROM information_schema.STATISTICS S
   WHERE TABLE_SCHEMA = 'MES_SNS2' AND TABLE_NAME IN ('MTRODR', 'MTRODRD', 'INOUT_EQMPARTS', 'MSTITEM')
   GROUP BY TABLE_NAME, INDEX_NAME
  ```
- **원인**: `information_schema`를 읽는 동안 서버가 테이블을 엽니다. 이 쿼리는 SELECT 목록의 서브쿼리에서 이 작업을 행마다 반복했습니다.
  - 그 과정에서 CONNECT(ODBC) 엔진 테이블이 열리면서 MariaDB 10.2용 오래된 `ha_connect.dll` 버그가 발생했고, mysqld 전체가 죽었습니다.
- **범위를 좁혀도 안전하지 않습니다.** `TABLE_SCHEMA`·`TABLE_NAME` 조건을 달아도, 서브쿼리를 빼고 한 테이블씩 조회해도 안전을 보장하지 못합니다.
  - 같은 날 다른 에이전트 세션도 검증용으로 `information_schema`(COLUMNS·TABLES·STATISTICS·ROUTINES·PARAMETERS)를 실서버에 여러 번 조회했습니다.
  - 그때 서버가 죽지 않은 것은 운이었을 뿐, 위험은 같습니다.
- 관련 규칙: 프로시저 상관 서브쿼리로 인한 크래시는 [procedure_subquery.md](procedure_subquery.md)를 봅니다.

---

### 2. [절대 금지] 실서버 DB에서 하지 않는 것
아래 항목은 다음 어떤 경우에도 실행하지 않습니다.
- SELECT 단독, 서브쿼리, JOIN, UNION, 파생 테이블, 프로시저, 스크립트 어디에서든
- 조건으로 범위를 좁혀도
- "한 번만"이라도

실서버로 가는 모든 경로에 적용합니다: MariaCall 임시 조회, 브라우저 개발자도구, 프로시저 CALL, DB 클라이언트, `ITS_CONFIG_MARIA.xml` 접속.

- **`information_schema` 조회 전부 (예외 없음)**
  - 예: `TABLES`, `STATISTICS`, `COLUMNS`, `PARTITIONS`, `KEY_COLUMN_USAGE`, `TABLE_CONSTRAINTS`, `REFERENTIAL_CONSTRAINTS`, `VIEWS`, `TRIGGERS`, `ROUTINES`, `PARAMETERS`
- **테이블 메타데이터를 여는 명령**
  - `SHOW TABLE STATUS`, `SHOW INDEX`·`SHOW KEYS`, `SHOW CREATE TABLE`, `SHOW COLUMNS`·`DESCRIBE`·`DESC`, `SHOW FULL TABLES`
  - `ANALYZE`·`CHECK`·`OPTIMIZE`·`REPAIR TABLE`
  - `mysqldump`·스키마 전체 덤프, 스키마의 테이블을 전부 도는 조회
- **CONNECT 엔진(ODBC 연결) 테이블**
  - 조회, 조인, 서브쿼리 사용, 새 CONNECT 테이블 생성(`ENGINE=CONNECT`), `INSTALL PLUGIN`·`ha_connect.dll` 관련 작업 일체를 하지 않습니다.
  - 어떤 테이블이 CONNECT인지 알아내려고 메타데이터를 조회하는 것도 금지입니다.
  - 처음 보는 연동 테이블(ERP·IF 등)은 조회하기 전에 사용자에게 먼저 묻습니다.

---

### 3. 대신 쓰는 방법
- **테이블·컬럼·인덱스 구조**: SVN 파일로 확인합니다.
  - `06.Table`의 DDL·ALTER 스크립트, `05.Procedure`, `WORK_HISTORY.md`
- **실서버의 실제 구조·인덱스·행 수가 꼭 필요할 때**: 직접 실행하지 않습니다.
  - 필요한 이유와 확인할 테이블을 사용자에게 말하고, 사용자가 확인해 준 값을 씁니다.
- **실서버 프로시저 본문 비교**: `information_schema.ROUTINES`를 쓰지 않습니다.
  - 대신 `SHOW CREATE PROCEDURE MES_SNS2.<프로시저명>`을 이름을 지정해 하나씩만 실행합니다. 이 명령은 테이블을 열지 않습니다.
  - 전체 프로시저를 반복해서 도는 조회는 하지 않습니다.
- **격리 검증 DB(Docker 등)**
  - CONNECT 엔진이 설치되지 않은 격리 DB 안에서는 `information_schema`를 써도 됩니다.
  - 단, 격리 DB를 만들 때도 실서버에서 `information_schema`·`SHOW CREATE TABLE`로 구조를 뽑지 않습니다.
  - 구조는 SVN DDL 파일이나 사용자가 준 덤프로 만듭니다.

---

### 4. 스크립트·프로시저 작성 시
- 새로 작성하거나 수정하는 프로시저와 테이블 변경 스크립트(`06.Table`, `*_ALTER_TABLE.sql` 등)에 `information_schema` 조회를 넣지 않습니다.
  - 컬럼·인덱스가 있는지 확인하는 대신 MariaDB 문법을 씁니다.
  - 예: `ALTER TABLE ... ADD COLUMN IF NOT EXISTS`, `DROP COLUMN IF EXISTS`, `MODIFY COLUMN IF EXISTS`, `ADD INDEX IF NOT EXISTS`, `DROP INDEX IF EXISTS`, `CREATE TABLE IF NOT EXISTS`
- **유일한 예외: 프로시저 배포용 `*_SYSTEM_PARAMETERS.sql`**
  - 아래 기존 표준 형식만 파일로 작성할 수 있습니다.
    ```sql
    INSERT INTO MES_SNS2.SYSTEM_PARAMETERS
    SELECT * FROM information_schema.PARAMETERS
    WHERE SPECIFIC_SCHEMA = 'MES_SNS2'
      AND SPECIFIC_NAME = '<프로시저명>';
    ```
  - 이 스크립트는 사용자가 직접 실행하는 배포 스크립트이고, 테이블을 열지 않는 `PARAMETERS`를 프로시저 하나 조건으로만 읽습니다.
  - 이 형식을 바꾸거나 다른 `information_schema` 테이블로 넓히지 않습니다.
  - 에이전트가 실서버에서 직접 실행하지 않습니다.
- **기존 파일 처리**
  - 기존 파일에 들어 있는 `information_schema.COLUMNS`·`TABLES` 확인 구문은 임의로 고치거나 지우지 않습니다.
  - 그 파일을 다시 실행해야 하는 상황이면, 실행 전에 사용자에게 위험을 알리고 `IF NOT EXISTS` 방식으로 바꿀지 묻습니다.

---

### 5. 접속 끊김·오류가 나면
- 아래 오류가 보이면 즉시 모든 DB 조회를 멈춥니다. 재시도나 재접속 시도도 하지 않습니다.
  - `Fatal error encountered during command execution`
  - `Lost connection to MySQL server`
  - `Unable to connect to any of the specified MySQL hosts`
- 사용자에게 오류 시각과 직전에 실행한 쿼리 원문을 그대로 보고합니다.

---

### 6. 실서버로 쿼리를 보내기 직전 매번 확인
- 쿼리 문자열에 아래 중 하나라도 있으면 보내지 않습니다.
  - `information_schema`
  - `SHOW TABLE`, `SHOW INDEX`, `SHOW KEYS`, `SHOW CREATE TABLE`, `SHOW COLUMNS`, `DESCRIBE`
  - `ANALYZE`, `CHECK TABLE`, `OPTIMIZE`
  - CONNECT 테이블
- 안전한지 확신이 없으면 보내지 말고 사용자에게 묻습니다.
