---
trigger: always_on
---

# SVN Working Copy Sync Rule (SVN 작업본 동기화 강제 규칙)

CRITICAL RULE FOR ALL AI MODELS AND AGENTS (최우선 적용, 예외 없음):
`.svn` 폴더가 있는 프로젝트(SVN 작업본)에서는 **작업 전 업데이트**와 **파일 추가·삭제의 SVN 반영**을 반드시 수행합니다.
로컬 파일 구성과 SVN에 올라가는 파일 구성은 항상 같은 형태여야 합니다. 이 규칙을 지키지 못하는 상황이면 수정을 시작하지 말고 먼저 사용자에게 알립니다.

---

### 1. 적용 대상
- **SVN 작업본**: 프로젝트 루트(또는 상위 폴더)에 `.svn` 폴더가 있는 경우 모두 적용합니다.
  - 현재 프로젝트: `D:\ITS_MES_SNSINC_FAC2_VA.1.0` (루트에 `.svn` 존재)
- **SVN 관리 폴더**: `01.Office`, `02.Site`, `03.Pda`, `04.Report`, `05.Procedure`, `06.Table`, `07.function`, `바코드디자인`
- **SVN 밖(대상 아님)**: `.agents`, `.git`, `.vscode`, `docs`, `output`, `AGENTS.md`, `WORK_HISTORY.md` 등 루트의 비관리 항목

---

### 2. [필수] 작업 전 SVN 업데이트
- 파일을 **수정·생성·삭제하기 전에** 반드시 작업본 루트에서 SVN 업데이트를 먼저 실행합니다.
  - 세션(대화)에서 첫 수정 직전에 1회 실행합니다.
  - 한 작업이 오래 걸렸거나 사용자가 커밋·업데이트를 했다고 알린 뒤 다시 수정할 때는 다시 실행합니다.
- 업데이트 결과(받은 리비전, 갱신된 파일)를 확인한 뒤에 수정을 시작합니다. **업데이트 없이 수정 진행 금지.**
- 충돌(`C`)·트리 충돌·잠금(locked)·인증 오류가 나면 **즉시 작업을 멈추고** 사용자에게 상황을 보고합니다. 충돌 해결(resolve)·되돌리기(revert)·정리(cleanup)는 사용자 확인 없이 하지 않습니다.
- 로컬 수정이 있는 파일은 업데이트 시 병합되며 덮어쓰이지 않습니다. 로컬 수정을 지우는 명령(`revert` 등)은 절대 임의로 실행하지 않습니다.

---

### 3. [필수] 파일 추가·삭제·이름 변경의 SVN 반영
- **새 파일·새 폴더 생성** → 생성 직후 `svn add`로 버전 관리에 추가합니다 (상위 폴더가 미등록이면 `--parents`).
- **파일·폴더 삭제** → 로컬 삭제만 하지 말고 `svn delete`로 삭제합니다. 이미 로컬에서 지워져 `!`(누락)로 보이면 `svn delete <경로>`로 삭제를 예약합니다.
- **이름 변경·이동** → `svn move`(또는 TortoiseSVN rename)로 처리해 이력이 이어지게 합니다. 삭제 후 새로 추가하는 방식은 쓰지 않습니다.
- 커밋은 하지 않습니다. 추가·삭제를 **예약(스케줄)**만 해 두어, 사용자가 커밋하면 로컬과 같은 구성으로 올라가게 합니다.

---

### 4. [예외] 추가·삭제 동기화 제외 대상
- **프로시저 파일 (`05.Procedure` 하위)**: 새 파일을 만들거나 지워도 `svn add` / `svn delete` 하지 않습니다. (업데이트는 작업본 전체에 적용됩니다.)
- **일회성 DB 스크립트**: 폴더와 관계없이 파일 이름에 `SYSTEM_PARAMETERS`, `ALTER`, `MENU_INSERT`, `TEST_DATA`가 들어간 파일은 `svn add` 하지 않습니다.
- **SVN 무시·빌드 산출물**: `svn:ignore` 대상, `.vs`, `obj`, 각 프로젝트의 `bin\Release`·`bin\Debug` 중간 산출물, `04.Report\bin`(미관리), `01.Office\PrecompiledWeb`(게시 산출물), `01.Office\Reports\tempFiles\` 아래 생성 파일(레포트 PDF·HTML 등).
- **임시·검증용 파일**: 테스트 쿼리, 백업 파일 등 작업 중에만 쓰는 파일은 프로젝트 폴더에 남기지 않고(스크래치 폴더 사용) SVN에도 추가하지 않습니다. 부득이 프로젝트 폴더에 만들었다면 작업 끝에 삭제합니다.
- 이미 버전 관리 중인 배포 파일(예: `01.Office\Reports\*.exe`)은 덮어쓴 수정 상태로 두고, 추가·삭제 대상으로 다루지 않습니다.

---

### 5. [필수] 작업 마무리 확인 및 보고
- 작업을 마치기 전에 SVN 상태(`svn status`)를 확인합니다.
  - 이번 작업에서 만든 파일이 `?`(미등록)로, 지운 파일이 `!`(누락)로 남아 있으면 안 됩니다. (4번 예외 대상 제외)
- 사용자에게 다음을 보고합니다: 업데이트한 리비전, `svn add` / `svn delete` / `svn move` 한 파일 목록, 충돌·오류 여부.

---

### 6. 실행 방법
- **SVN 명령줄(우선)**:
  ```
  svn update "<작업본 루트>"
  svn add --parents "<새 파일 경로>"
  svn delete "<지울 파일 경로>"
  svn move "<기존 경로>" "<새 경로>"
  svn status "<작업본 루트>"
  ```
- **명령줄이 없을 때 (TortoiseSVN)**: `C:\Program Files\TortoiseSVN\bin\TortoiseProc.exe`
  ```
  TortoiseProc.exe /command:update /path:"<작업본 루트>" /closeonend:2
  TortoiseProc.exe /command:add /path:"<경로1>*<경로2>" /closeonend:2
  TortoiseProc.exe /command:remove /path:"<경로1>*<경로2>" /closeonend:2
  TortoiseProc.exe /command:rename /path:"<기존 경로>"
  ```
  - 상태 확인은 `SubWCRev.exe "<작업본 루트>"`(로컬 수정·미등록 존재 여부)로 대신할 수 있습니다.
- **명령을 실행할 수 없는 경우** (도구 없음, 인증 필요, 권한 거부 등): 수정을 시작하기 전에 사용자에게 알리고, 사용자가 직접 업데이트·추가·삭제를 하도록 정확한 경로 목록과 함께 요청합니다. 실행하지 못한 SVN 작업을 했다고 보고하지 않습니다.
- 참고: TortoiseSVN 설치 시 "command line client tools"를 함께 설치하면 `svn` 명령을 사용할 수 있습니다.
