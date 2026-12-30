CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TML2010_R01(
-- *****************************************************************************
-- Comment: 생산실적등록 (현장)
-- Create: 2026-10-26 신정수
-- Modify: 2026-12-28 김영철 SAVE_LINEBAD 불량내용(PRDLINEBAD.REMARK) 저장 - 같은 불량코드·불량상세면 수량 합산 + 비고는 화면에서 불러와 이어 쓴 내용으로 바꿈(비면 기존 유지), 불량 목록(LIST_INPUT 3번·SAVE_LINEBAD·DEL_LINEBAD)에 REMARK 추가. 파라미터 변경 없음
-- Modify: 2026-12-23 김영철 SCAN_LOT 선택한 라인과 로트를 생산한 라인이 다르면 오류로 막지 않고 알림 후 확인(OK)하면 로트의 라인으로 생산라인 자동 변경(CHANGE_EQM). 파라미터 변경 없음
-- Modify: 2026-12-23 김영철 LIST_INPUT 1번(생산품)에 CBVAL(생산품 CBYN) 추가 - 피스 품목 양품수량 화면 표시를 IO_PRDRST 와 같게(사용량×CBYN). 파라미터 변경 없음
-- Modify: 2026-12-21 신정수 DEL_RST 작업완료(PRDINS.WORKSTT END)된 작업조의 실적도 삭제 허용 (실적삭제 버튼은 admin 계정만). 파라미터 변경 없음
-- Modify: 2026-12-21 김영철 REG_RST·SAVE_LINEBAD 에서 라인 작업자가 없으면 로그인 사원(개인 아이디)을 작업자로 자동 등록 (작업자 재선택 없이 실적·불량 등록). 파라미터 변경 없음
-- Modify: 2026-12-18 신정수 WORK_DONE 일상점검 미점검 확인에 점검주기 04 1회/Month(그 달)·05 2회/주 (월,수)(월·수요일만) 추가, 이력 기간 8일 → 32일. 파라미터 변경 없음
-- Modify: 2026-12-07 신정수 LIST_FANO 에 LINENM(라인명)·EQMGROUP2NM(설비중분류명) 추가 (일상점검 설비 버튼). 파라미터 변경 없음
-- Modify: 2026-11-19 16:36 신정수 공정이동표 발행 팝업: 실적로트 조회(LIST_MOVE), 잔량 자재로트(LIST_REMAIN),
--           PRINT_MOVE 에 $PRINTTP = 'REMAIN'(자재로트 현재고로 출력) 추가
--         2026-11-19 17:40 신정수 소라벨(해외 수출) 출력 PRINT_LABEL (MAGNA / 일반), LIST_MOVE 라벨번호
--         2026-11-23 투입창고: 투입로트 품목이 반제품(ITEMCG DM100150)이면 재공품창고(04S131_N), 아니면 자재투입창고(04S111_N)
--           SCAN_LOT·ADD_INPUT 은 품목유형으로, DEL_INPUT 은 투입 목록(PRDLINESCAN.WARECD)으로, PRINT_MOVE 잔량은 두 창고에서 찾음
--         2026-11-23 실적삭제: LIST_RST(최근 실적 어제·오늘), DEL_RST(실적로트 미사용일 때 IO_PRDRST 되돌림 + ERP D 송신)
--         2026-11-24 비가동 탭(LIST_INPUT 5번, LIST_NON): 당일(작업일) 비가동만. 작업일 야간 종료시간(PP161102N.REF02)부터
--           다음날 그 시각 전까지 시작한 것 + 진행 중(종료시간 없음)인 것
--         2026-11-26 LIST_INPUT 0번(투입로트)에 BOMRATE(생산품 1개당 투입량) 추가 - 조립공정 양품수량 계산용
--         2026-11-26 SCAN_LOT: 조립공정은 라인 생산품이 있으면 그 BOM 에 없는 자재 스캔 막음, 생산품 목록도 그 품목만
--         2026-11-26 WORK_DONE: 라인 설비(MSTEQM_MATCH)의 승인된 일상점검 계획 항목 중 이번 작업(작업시작일·주야구분)에
--           점검주기상 등록해야 하는데 이력이 없으면 작업완료 막음 (01 1회/Shift 작업조, 03 1회/Day 작업일, 02 1회/Week 월~일 주)
--         2026-11-26 WORK_DONE: 생산품의 사용중인 자주검사 리비전 항목 중 이번 작업에 검사주기상 해야 할 횟수보다 적으면 작업완료 막음
--           5 1회/shift·1 3회/shift = 작업조 1·3번, 6 1회/1일 = 작업일 1번, 4 1회/1hr = 작업시간(시간) 번, 2 1회/2hr = 작업시간÷2 번 (최소 1)
--           시업시(8)·공구교환(7)·그 밖은 확인 안 함
--         2026-11-27 SAVE_LINEBAD: 검사항목이 연결된 불량코드(MSTBAD_STD)는 불량상세를 생산품 자주검사 기준 줄에서 고른 값만 저장
--           (품목 없음·기준 없음·미선택이면 막음). 파라미터 변경 없음
--         2026-12-01 신정수 실적등록/작업완료 분리 (파라미터 변경 없음)
--           REG_RST  : 실적등록 (IO_PRDRST, 한 작업조에 여러 번, 작업지시는 작업조당 1건)
--           CHK_DONE : 작업완료 전 확인. 자주검사·설비일상점검 미등록, 진행 중 비가동은 막지 않고 DONEMSG 로 돌려줌 (화면에서 예/아니오)
--                      실적 없음·이미 작업완료·실적에 반영 안 된 라인 불량은 막음
--           WORK_DONE: 작업완료. 작업지시 END·종료시각 + ERP 작업지시 U, 라인 정보(투입로트·생산품·작업자) 정리. 진행 중 비가동은 그대로
--           DEL_RST  : 작업완료된 작업조 실적은 삭제 막음, 작업지시는 그 작업조 마지막 실적일 때만 삭제
--         2026-12-01 신정수 LIST_SHIFT: 작업조 총 양품·불량수량, 실적 불량 목록 (불량실적 탭)
--         2026-12-01 신정수 CHK_DUE: 자주검사 등록 알림 (한 작업조에 여러 번 하는 3회/shift·1회/1hr·1회/2hr 만)
--           지금 시각의 작업조 기준, 지금까지 해야 할 횟수보다 적게 한 항목 (화면이 1분마다 호출)
--         2026-12-01 신정수 SCAN_LOT: 라인 기준정보 없는 공정(GP-12·출하검사)은 로트 생산 라인으로 자동선택, 다르면 막음
--         2026-12-02 신정수 작업조 = 작업장 + 공정 + 라인 + 작업시작일 + 주야 (CHK_DONE·WORK_DONE·LIST_SHIFT)
--           GP-12 가 전공정 라인을 같이 쓰면서 전공정 작업조의 작업완료에 막히던 문제 (IO_PRDRST 도 같이)
--         2026-12-02 신정수 한 작업조에서 생산품이 바뀔 수 있음 (사용자): 작업지시 = 작업조 + 품목. 파라미터 변경 없음
--           생산품을 바꿀 때는 이전 생산품을 [작업완료] 한 뒤 새 품목 실적등록 (IO_PRDRST 가 진행 중 작업지시가 다른 품목이면 막음)
--           CHK_DONE·WORK_DONE: 작업조의 진행 중(ING) 작업지시를 완료. LIST_SHIFT: 작업조의 작업지시 전부로 집계
--         2026-12-02 신정수 불량 공정이동표를 불량유형(불량코드)별로 한 장씩: LIST_MOVE_BAD 추가,
--           PRINT_MOVE 에 $PRINTTP = 'BAD' + $BADCD → 그 유형 불량수량·대분류, BADTYPENM(불량명-중분류명) 열 추가. 파라미터 변경 없음
--         2026-12-03 신정수 CHK_DONE: 출하검사공정(I2M1400_N)은 일상점검·자주검사 확인 안 함 (화면은 작업완료만 사용). 파라미터 변경 없음
--         2026-12-03 신정수 PRINT_MOVE 작업장: 원자재(DM100300)·상품(DM100200)이면 로트 거래처명(COMLOT.CUSTCD)
--           잔량발행(REMAIN) 작업장 칸, 로트추적 줄. 파라미터 변경 없음
--         2026-12-03 신정수 PRINT_MOVE 잔량발행(REMAIN): TITLENOTE '잔량' 열 추가 → 공정이동표 제목 '공 정 이 동 표 (잔량)'. 파라미터 변경 없음
--         2026-12-04 김영철 PRINT_LABEL 일반 라벨 SHIP TO 주소를 영문주소(MSTCUST.CUSTADDR2_EN, 없으면 CUSTADDR2)로. 파라미터 변경 없음
--         2026-12-04 신정수 PRINT_LABEL 영문주소가 비면 CUSTADDR2 대신 빈칸 (사용자 지시). 파라미터 변경 없음
--         2026-12-10 김영철 DEL_RST 예외처리 보강 - 작업일이 어제·오늘인 실적만 삭제(LIST_RST 와 같은 기준), 부적합 판정(TQMJUDGE)·재작업(TQMREWORK) 이력이 있는 실적로트 삭제 차단,
--           실적 행 잠금(FOR UPDATE, 동시 삭제 방지), 투입로트 재고 행이 없으면 복원이 조용히 건너뛰어 재고가 사라지므로 차단. 파라미터 변경 없음
--         2026-12-14 신정수 CHK_DONE: 일상점검 미점검 확인을 점검코드 + 순번(CHKSEQ)으로 (같은 점검코드 여러 줄). 파라미터 변경 없음
--         2026-12-16 신정수 LIST_EMP: 이 라인에 등록된 작업자는 생산팀·근무 조건에 안 맞아도 목록에 보이고 체크 (저장 때 빠지지 않게). 파라미터 변경 없음
--         2026-12-16 신정수 SAVE_LINEBAD: 불량상세 확인 글자를 검사항목명 + 세부공정명 + 세부항목 + (판정기준) 으로 (DC_COMBO BADDETAIL 과 같게). 파라미터 변경 없음
--         2026-12-16 신정수 자주검사 3회/shift(1) 를 작업조 3구간으로 확인 (TAL2001_R01 LIST_STD 와 같은 기준): 근무시간(주간 06~16, 야간 16~02)을 3등분,
--           앞 두 구간 = 근무시간 ÷ 3 버림, 마지막 = 나머지 (10시간이면 3·3·4). CHK_DONE 한 횟수 = 검사한 구간 수(해야 할 3),
--           CHK_DUE 해야 할 횟수 = 끝난 구간 수, 한 횟수 = 끝난 구간 중 검사한 구간 수 (야간을 14시간으로 나누던 것도 근무시간 기준으로). 파라미터 변경 없음
--         2026-12-21 신정수 SCAN_LOT: 작업장만 고르고 스캔하면 공정 자동선택
--           투입로트 품목 → BOM 모품목 → 모품목 기본 라우팅 중 고른 작업장의 공정이 1개면 RESULT = 'NO_BOM' + AUTOPRC = 'Y' 로 돌려줌
--           (새 화면은 메시지 없이 공정을 넣고 다시 스캔, 예전 화면은 기존 NO_BOM 처리대로 메시지 → 확인 → 다시 스캔). 0개·여러 개면 막음
--           라인을 안 골랐는데 작업장·공정의 라인이 1개면 RESULT = 'SET_EQM' 으로 그 라인을 돌려줌 (화면이 넣고 다시 스캔). 파라미터 변경 없음
--         2026-12-21 신정수 ADD_INPUT: 투입로트 등록 때 그 라인에 작업자가 없으면 로그인 사원(CALLEMP())을 작업자로 등록. 파라미터 변경 없음
--         2026-12-21 신정수 SCAN_LOT: 작업장도 안 골랐으면 작업장 자동선택 - 투입로트 품목 → BOM 모품목 → 기본 라우팅의 2공장 사내 작업장(작업장 콤보와 같은 조건)이
--           1개면 RESULT = 'NO_BOM' + AUTOPRC = 'Y' 로 작업장(공정 빈값)을 돌려줌 → 화면이 넣고 다시 스캔하면 공정·라인 자동선택이 이어짐. 0개·여러 개면 막음. 파라미터 변경 없음
-- *****************************************************************************
  IN $LINECD VARCHAR(100),     -- 작업장
  IN $PRCCD VARCHAR(100),       -- 공정
  IN $EQMCD VARCHAR(100),      -- 라인
  IN $SCANLOT VARCHAR(100),
  IN $ITEMID INT(11),          -- 생산품목ID
  IN $EMPCD_LIST MEDIUMTEXT,   -- 라인 작업자 사원코드 목록
  IN $DNTP VARCHAR(100),       -- 주야구분 (PP161)
  IN $WORKSDAY VARCHAR(10),    -- 작업시작일
  IN $WORKSTIME VARCHAR(8),    -- 작업시작시간
  IN $WORKEDAY VARCHAR(10),    -- 작업종료일
  IN $WORKETIME VARCHAR(8),    -- 작업종료시간
  IN $LOTKEY_LIST MEDIUMTEXT,  -- 투입로트 목록
  IN $USEQTY_LIST MEDIUMTEXT,  -- 투입로트별 사용량 목록
  IN $BADCD VARCHAR(100),      -- 불량코드
  IN $BADDETAIL VARCHAR(100),  -- 불량상세
  IN $BADQTY DECIMAL(20, 0),   -- 불량수량
  IN $NONTP VARCHAR(20),       -- 비가동유형 (PP409)
  IN $NONCD VARCHAR(20),       -- 비가동코드
  IN $NONSTIME VARCHAR(19),    -- 비가동 시작시간
  IN $NONETIME VARCHAR(19),    -- 비가동 종료시간
  IN $REMARK VARCHAR(1000),    -- 비고
  IN $LOTKEY VARCHAR(100),     -- 실적로트번호 (공정이동표 출력)
  IN $SDATE VARCHAR(10),       -- 공정이동표 발행: 생산일자 시작일
  IN $EDATE VARCHAR(10),       -- 공정이동표 발행: 생산일자 종료일
  IN $ALLYN VARCHAR(1),        -- 공정이동표 발행: 실적 조회 (Y 면 현재고 없는 로트까지)
  IN $PRINTTP VARCHAR(10),     -- 공정이동표 출력 구분 ('' 실적로트, REMAIN 자재로트 잔량, BAD 불량유형별 = $BADCD)
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
  -- *****************************************************************************
-- SET @DEBUGLOGYN = 'Y';
  DECLARE _$WARECD VARCHAR(100);
  DECLARE _$ITEMID INT(11);
  DECLARE _$LINEITEMID INT(11);    -- 조립공정 스캔: 라인에 이미 정해진 생산품 (없으면 NULL)
  DECLARE _$PDATE VARCHAR(10);
  DECLARE _$NIGHTEND VARCHAR(5);   -- 야간 종료시간 (PP161102N.REF02, 작업일 경계 / 2026-12-16 CHK_DONE·CHK_DUE 3회/shift 구간 계산에도 씀)
  DECLARE _$EMPCD VARCHAR(100);
  DECLARE _$PRDNONKEY VARCHAR(20);
  DECLARE _$LVL INT;
  DECLARE _$LABELTP VARCHAR(10);   -- 소라벨 양식 (MAGNA / NORMAL)
  DECLARE _$LABELKEY VARCHAR(20);  -- 라벨번호 (PRDRSTLOT.LABELKEY)
  DECLARE _$PRDRSTKEY VARCHAR(100);  -- 실적삭제
  DECLARE _$PRDWORKKEY VARCHAR(100);
  DECLARE _$PRDINSKEY VARCHAR(100);
  DECLARE _$GOODWARE VARCHAR(100);
  DECLARE _$BADWARE VARCHAR(100);
  DECLARE _$DAYSTART VARCHAR(5);     -- 2026-11-26 작업완료 일상점검 확인: 주간 시작 (PP161100N.REF01)
  DECLARE _$NIGHTSTART VARCHAR(5);   -- 야간 시작 (PP161102N.REF01)
  DECLARE _$CHKWD VARCHAR(10);       -- 이번 작업의 작업일 (작업시작일)
  DECLARE _$CHKSHIFT CHAR(1);        -- 이번 작업의 작업조 (D 주간 / N 야간, 주야구분)
  DECLARE _$CHKYW INT;               -- 이번 작업일의 주 (월~일)
  DECLARE _$CHKMISSCNT INT;          -- 등록 안 된 점검항목 수
  DECLARE _$CHKMISS MEDIUMTEXT;      -- 등록 안 된 점검항목 목록 (메시지용)
  DECLARE _$PRCREVCD VARCHAR(100);   -- 2026-11-26 작업완료 자주검사 확인: 생산품의 사용중인 자주검사 리비전
  DECLARE _$PRCSHIFTST VARCHAR(19);  -- 이번 작업조 시작·끝 (yyyy-MM-dd HH:mm:ss)
  DECLARE _$PRCSHIFTED VARCHAR(19);
  DECLARE _$PRCDAYST VARCHAR(19);    -- 이번 작업일 시작·끝
  DECLARE _$PRCDAYED VARCHAR(19);
  DECLARE _$PRCHRS INT;              -- 작업시간 (시간, 최소 1)
  DECLARE _$DONEMSG MEDIUMTEXT;      -- 2026-12-01 작업완료 확인 메시지 (미등록 점검·검사, 진행 중 비가동)
  DECLARE _$USEROWS INT;                -- 2026-12-10 실적삭제 투입로트 재고 행 잠금용
DECLARE _$DONEINSKEY VARCHAR(100); -- 2026-12-01 작업완료할 작업조의 작업지시
  DECLARE _$NOWHM VARCHAR(5);        -- 2026-12-01 자주검사 알림(CHK_DUE): 지금 시각 HH:mm
  DECLARE _$ELAPSED INT;             -- 작업조 시작부터 지난 분
  DECLARE _$SHIFTMIN INT;            -- 작업조 길이 (분)
  DECLARE _$SLOTHRS INT;             -- 2026-12-16 3회/shift 앞 두 구간 길이 (근무시간 ÷ 3 버림, 시간)
  DECLARE _$SLOTB1 VARCHAR(19);      -- 2026-12-16 3회/shift 구간 경계: ①②, ②③ 사이
  DECLARE _$SLOTB2 VARCHAR(19);
  DECLARE _$SLOTEND VARCHAR(19);     -- 2026-12-16 3회/shift 마지막 구간이 끝나야 하는 시각 (근무 종료, 알림용)
  DECLARE _$SLOTDUE INT;             -- 2026-12-16 지금까지 끝난 구간 수 (알림용)
  DECLARE _$LOTEQMCD VARCHAR(50);    -- 2026-12-01 투입로트 스캔(SCAN_LOT): 스캔한 로트를 생산한 라인
  DECLARE _$AUTOPRCCNT INT;          -- 2026-12-21 SCAN_LOT 공정 자동선택: 후보 공정 수
  DECLARE _$AUTOPRCCD VARCHAR(100);  --   후보 공정 (1개일 때)
  DECLARE _$AUTOPRCNM VARCHAR(1000); --   후보 공정명 목록 (메시지용)
  DECLARE _$AUTOEQMCD VARCHAR(100);  -- 2026-12-21 SCAN_LOT 라인 자동선택: 작업장·공정의 라인 (1개일 때)
  DECLARE _$AUTOLINECNT INT;          -- 2026-12-21 SCAN_LOT 작업장 자동선택: 후보 작업장 수
  DECLARE _$AUTOLINECD VARCHAR(100);  --   후보 작업장 (1개일 때)
  DECLARE _$AUTOLINENM VARCHAR(1000); --   후보 작업장명 목록 (메시지용)
-- *****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'SCAN_LOT' THEN  -- 투입로트 스캔
  IF $SCANLOT = '' THEN
    CALL COMERR('로트번호가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-21 작업장을 안 골랐으면 자동선택: 투입로트 품목 → BOM 모품목 → 모품목 기본 라우팅의 2공장 사내 작업장
  --   (작업장 콤보 DC_COMBO LINECD REF01 07 과 같은 조건). 1개면 작업장만 돌려주고, 다시 스캔하면 아래 공정 자동선택이 이어짐
  IF $LINECD = '' THEN
    SET _$ITEMID = (SELECT COMLOT.ITEMID
                      FROM COMLOT
                      WHERE COMLOT.LOTKEY = $SCANLOT
                      ORDER BY (COMLOT.LOTQTY > 0) DESC
                      LIMIT 1);

    IF _$ITEMID IS NULL THEN
      CALL COMERR(CONCAT('재고에 없는 로트번호입니다.'
                        , '\n- 로트번호: ', $SCANLOT
                        )
                 );
      LEAVE PROC;
    END IF;

    SELECT COUNT(DISTINCT MSTLINE.LINECD)
         , MIN(MSTLINE.LINECD)
         , GROUP_CONCAT(DISTINCT MSTLINE.LINENM ORDER BY MSTLINE.LINECD SEPARATOR ', ')
      INTO _$AUTOLINECNT, _$AUTOLINECD, _$AUTOLINENM
      FROM MSTBOM
      INNER JOIN MSTROUT_MATCH
        ON MSTROUT_MATCH.ITEMID = MSTBOM.MITEMID
       AND MSTROUT_MATCH.BASEYN = 'Y'
      INNER JOIN MSTROUT
        ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
       AND MSTROUT.USEYN = 'Y'
      INNER JOIN MSTROUT_DETAIL
        ON MSTROUT_DETAIL.ROUTCD = MSTROUT_MATCH.ROUTCD
      INNER JOIN MSTLINE
        ON MSTLINE.LINECD = MSTROUT_DETAIL.LINCD
       AND MSTLINE.USEYN = 'Y'
       AND MSTLINE.EDT = ''
       AND MSTLINE.FACTORYCD LIKE '%07%'
       AND MSTLINE.OSCCUSTCD = ''
      WHERE MSTBOM.CITEMID = _$ITEMID
        AND MSTBOM.USEYN = 'Y'
        AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999');

    IF _$AUTOLINECNT = 0 THEN
      CALL COMERR(CONCAT('이 투입품목으로 생산하는 작업장이 없습니다.'
                        , '\n생산작업장을 선택하세요.'
                        , '\n- 품목: ', IFNULL((SELECT CONCAT(MSTITEM.ITEMCD, ' ', MSTITEM.ITEMNM) FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID), '')
                        )
                 );
      LEAVE PROC;
    END IF;

    IF _$AUTOLINECNT > 1 THEN
      CALL COMERR(CONCAT('이 투입품목을 쓰는 작업장이 여러 개입니다.'
                        , '\n생산작업장을 선택하세요.'
                        , '\n- 작업장: ', _$AUTOLINENM
                        , '\n- 품목: ', IFNULL((SELECT CONCAT(MSTITEM.ITEMCD, ' ', MSTITEM.ITEMNM) FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID), '')
                        )
                 );
      LEAVE PROC;
    END IF;

    -- 작업장 1개: 화면의 NO_BOM 처리로 작업장을 넣게 함 (공정은 빈값 → 다시 스캔하면 공정 자동선택)
    SELECT
        'NO_BOM' AS RESULT
      , _$AUTOLINECD AS LINECD
      , '' AS PRCCD
      , 'Y' AS AUTOPRC
      , CONCAT('생산작업장을 [', _$AUTOLINENM, '] (으)로 선택합니다.'
              , '\n스캔을 다시 진행해주세요.'
              ) AS MSG;
    LEAVE PROC;
  END IF;

  -- 2026-12-21 공정을 안 골랐으면 자동선택: 투입로트 품목 → BOM 모품목 → 모품목 기본 라우팅 중 고른 작업장의 공정
  --   (아래 2번 확인과 같은 조건이라, 고른 공정으로 다시 스캔하면 그대로 통과)
  IF $PRCCD = '' THEN
    SET _$ITEMID = (SELECT COMLOT.ITEMID
                      FROM COMLOT
                      WHERE COMLOT.LOTKEY = $SCANLOT
                      ORDER BY (COMLOT.LOTQTY > 0) DESC
                      LIMIT 1);

    IF _$ITEMID IS NULL THEN
      CALL COMERR(CONCAT('재고에 없는 로트번호입니다.'
                        , '\n- 로트번호: ', $SCANLOT
                        )
                 );
      LEAVE PROC;
    END IF;

    SELECT COUNT(DISTINCT MSTROUT_DETAIL.PRCCD)
         , MIN(MSTROUT_DETAIL.PRCCD)
         , GROUP_CONCAT(DISTINCT IFNULL(MSTPRC.PRCNM, MSTROUT_DETAIL.PRCCD) ORDER BY MSTROUT_DETAIL.PRCCD SEPARATOR ', ')
      INTO _$AUTOPRCCNT, _$AUTOPRCCD, _$AUTOPRCNM
      FROM MSTBOM
      INNER JOIN MSTROUT_MATCH
        ON MSTROUT_MATCH.ITEMID = MSTBOM.MITEMID
       AND MSTROUT_MATCH.BASEYN = 'Y'
      INNER JOIN MSTROUT
        ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
       AND MSTROUT.USEYN = 'Y'
      INNER JOIN MSTROUT_DETAIL
        ON MSTROUT_DETAIL.ROUTCD = MSTROUT_MATCH.ROUTCD
       AND MSTROUT_DETAIL.LINCD = $LINECD
      LEFT JOIN MSTPRC
        ON MSTPRC.PRCCD = MSTROUT_DETAIL.PRCCD
      WHERE MSTBOM.CITEMID = _$ITEMID
        AND MSTBOM.USEYN = 'Y'
        AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999');

    IF _$AUTOPRCCNT = 0 THEN
      CALL COMERR(CONCAT('선택한 작업장에서 이 투입품목으로 생산하는 공정이 없습니다.'
                        , '\n생산공정을 직접 선택하세요.'
                        , '\n- 작업장: ', IFNULL((SELECT MSTLINE.LINENM FROM MSTLINE WHERE MSTLINE.LINECD = $LINECD), $LINECD)
                        , '\n- 품목: ', IFNULL((SELECT CONCAT(MSTITEM.ITEMCD, ' ', MSTITEM.ITEMNM) FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID), '')
                        )
                 );
      LEAVE PROC;
    END IF;

    IF _$AUTOPRCCNT > 1 THEN
      CALL COMERR(CONCAT('이 투입품목을 쓰는 공정이 여러 개입니다.'
                        , '\n생산공정을 선택하세요.'
                        , '\n- 공정: ', _$AUTOPRCNM
                        , '\n- 품목: ', IFNULL((SELECT CONCAT(MSTITEM.ITEMCD, ' ', MSTITEM.ITEMNM) FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID), '')
                        )
                 );
      LEAVE PROC;
    END IF;

    -- 공정 1개: 화면의 NO_BOM 처리로 공정을 넣게 함 (AUTOPRC = Y 면 새 화면은 메시지 없이 바로 다시 스캔)
    SELECT
        'NO_BOM' AS RESULT
      , $LINECD AS LINECD
      , _$AUTOPRCCD AS PRCCD
      , 'Y' AS AUTOPRC
      , CONCAT('생산공정을 [', _$AUTOPRCNM, '] (으)로 선택합니다.'
              , '\n스캔을 다시 진행해주세요.'
              ) AS MSG;
    LEAVE PROC;
  END IF;

  -- 2026-12-01 라인 기준정보(MSTLINE_EQM)가 없는 공정(GP-12, 출하검사 등): 생산라인 = 스캔한 로트를 생산한 라인
  --   라인이 비었으면 그 라인을 돌려줌(RESULT = SET_EQM) → 화면이 생산라인 콤보에 넣고 다시 스캔
  --   라인을 골라 두었는데 로트의 라인과 다르면 막음 (사용자 지시). 로트의 라인을 못 찾으면 고른 라인 그대로
  IF NOT EXISTS (SELECT MSTLINE_EQM.EQMCD
                   FROM MSTLINE_EQM
                   INNER JOIN MSTLINE
                     ON MSTLINE.LINECD = MSTLINE_EQM.LINECD
                   WHERE MSTLINE_EQM.USEYN = 'Y'
                     AND MSTLINE.FACTORYCD = '07'
                     AND MSTLINE_EQM.LINECD = $LINECD
                     AND MSTLINE_EQM.PRCCD = $PRCCD) THEN

    -- 로트를 만든 생산실적의 라인 (가장 최근), 없으면 로트에 적힌 라인 (재고 있는 것 먼저)
    SET _$LOTEQMCD = (SELECT PRDRST.EQMCD
                        FROM PRDRSTLOT
                        INNER JOIN PRDRST
                          ON PRDRST.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
                        WHERE PRDRSTLOT.LOTKEY = $SCANLOT
                          AND IFNULL(PRDRST.EQMCD, '') <> ''
                        ORDER BY PRDRST.RSTTIME DESC
                        LIMIT 1);

    IF IFNULL(_$LOTEQMCD, '') = '' THEN
      SET _$LOTEQMCD = (SELECT COMLOT.EQMCD
                          FROM COMLOT
                          WHERE COMLOT.LOTKEY = $SCANLOT
                            AND IFNULL(COMLOT.EQMCD, '') <> ''
                          ORDER BY (COMLOT.LOTQTY > 0) DESC
                          LIMIT 1);
    END IF;

    IF $EQMCD = '' THEN
      IF IFNULL(_$LOTEQMCD, '') = '' THEN
        CALL COMERR(CONCAT('생산라인을 선택하세요.'
                          , '\n(스캔한 로트를 생산한 라인을 찾지 못했습니다)'
                          , '\n- 로트번호: ', $SCANLOT
                          )
                   );
        LEAVE PROC;
      END IF;

      SELECT
          'SET_EQM' AS RESULT
        , _$LOTEQMCD AS EQMCD
        , IFNULL((SELECT MSTLINE_EQM.EQMNM FROM MSTLINE_EQM WHERE MSTLINE_EQM.EQMCD = _$LOTEQMCD LIMIT 1), _$LOTEQMCD) AS EQMNM;
      LEAVE PROC;
    END IF;

    IF IFNULL(_$LOTEQMCD, '') <> '' AND _$LOTEQMCD <> $EQMCD THEN
      -- 2026-12-23 오류로 막지 않고 알림(MSG)을 띄운 뒤 확인(OK)하면 화면이 생산라인을 로트를 생산한 라인(EQMCD)으로 바꾸고 같은 로트로 다시 스캔 (CHANGE_EQM)
      SELECT
          'CHANGE_EQM' AS RESULT
        , _$LOTEQMCD AS EQMCD
        , CONCAT('선택한 생산라인과 로트를 생산한 라인이 다릅니다.'
                , '\n- 선택한 라인: ', IFNULL((SELECT MSTLINE_EQM.EQMNM FROM MSTLINE_EQM WHERE MSTLINE_EQM.EQMCD = $EQMCD LIMIT 1), $EQMCD)
                , '\n- 로트 생산 라인: ', IFNULL((SELECT MSTLINE_EQM.EQMNM FROM MSTLINE_EQM WHERE MSTLINE_EQM.EQMCD = _$LOTEQMCD LIMIT 1), _$LOTEQMCD)
                , '\n- 로트번호: ', $SCANLOT
                , '\n\n확인을 누르면 생산라인이 로트를 생산한 라인으로 변경됩니다.'
                ) AS MSG;
      LEAVE PROC;
    END IF;
  END IF;

  IF $EQMCD = '' THEN
    -- 2026-12-21 작업장·공정의 라인이 1개면 그 라인을 돌려줌 → 화면이 생산라인 콤보에 넣고 다시 스캔 (SET_EQM 처리 그대로)
    IF (SELECT COUNT(*)
          FROM MSTLINE_EQM
          INNER JOIN MSTLINE
            ON MSTLINE.LINECD = MSTLINE_EQM.LINECD
          WHERE MSTLINE_EQM.USEYN = 'Y'
            AND MSTLINE.FACTORYCD = '07'
            AND MSTLINE_EQM.LINECD = $LINECD
            AND MSTLINE_EQM.PRCCD = $PRCCD) = 1 THEN
      SELECT MSTLINE_EQM.EQMCD
        INTO _$AUTOEQMCD
        FROM MSTLINE_EQM
        INNER JOIN MSTLINE
          ON MSTLINE.LINECD = MSTLINE_EQM.LINECD
        WHERE MSTLINE_EQM.USEYN = 'Y'
          AND MSTLINE.FACTORYCD = '07'
          AND MSTLINE_EQM.LINECD = $LINECD
          AND MSTLINE_EQM.PRCCD = $PRCCD
        LIMIT 1;

      SELECT
          'SET_EQM' AS RESULT
        , _$AUTOEQMCD AS EQMCD
        , IFNULL((SELECT MSTLINE_EQM.EQMNM FROM MSTLINE_EQM WHERE MSTLINE_EQM.EQMCD = _$AUTOEQMCD LIMIT 1), _$AUTOEQMCD) AS EQMNM;
      LEAVE PROC;
    END IF;

    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 투입창고: 투입로트 품목이 반제품(DM100150)이면 재공품창고(04S131_N), 아니면 자재투입창고(04S111_N)  2026-11-23
  SET _$WARECD = IF(IFNULL((SELECT MSTITEM.ITEMCG
                              FROM COMLOT
                              INNER JOIN MSTITEM
                                ON MSTITEM.ITEMID = COMLOT.ITEMID
                              WHERE COMLOT.LOTKEY = $SCANLOT
                              LIMIT 1), '') = 'DM100150', '04S131_N', '04S111_N');

  IF NOT EXISTS (SELECT LOTKEY FROM COMLOT WHERE WARECD = _$WARECD AND LOTKEY = $SCANLOT) THEN
    CALL COMERR(CONCAT('해당 창고에 존재하지 않는 로트번호입니다.'
                      , '\n- 창고: ', (SELECT WARENM FROM MSTWARE WHERE WARECD = _$WARECD)
                      , '\n- 로트번호: ', $SCANLOT
                      )
               );
    LEAVE PROC;
  END IF;

  IF (SELECT LOTQTY FROM COMLOT WHERE WARECD = _$WARECD AND LOTKEY = $SCANLOT) = 0 THEN
    CALL COMERR(CONCAT('재고수량이 0 입니다.'
                      , '\n- 창고: ', (SELECT WARENM FROM MSTWARE WHERE WARECD = _$WARECD)
                      , '\n- 로트번호: ', $SCANLOT
                      )
               );
    LEAVE PROC;
  END IF;

  
  -- 1. BOM으로 모품목 찾기
  -- 2. 생산품이 작업장, 공정, 라인에서 작업가능한지 확인
  --    작업안되면 가능한 작업장, 공정 리턴 
  --    작업되면 투입추가
  -- 3. 생산품 리턴
  --    생산품이 2개이상이면 팝업창에서 선택

  -- 투입로트 품목
  SELECT COMLOT.ITEMID
  INTO _$ITEMID
  FROM COMLOT
  WHERE COMLOT.WARECD = _$WARECD
    AND COMLOT.LOTKEY = $SCANLOT
  LIMIT 1;

  -- 조립공정: 라인에 생산품이 정해져 있으면(투입로트가 있으면) 그 생산품 BOM 에 없는 자재는 스캔 못 함  2026-11-26
  --           생산품 목록도 지금 생산품 하나만 돌려줌 (스캔으로 생산품이 바뀌지 않게)
  IF $PRCCD = 'I2M2000_N' THEN
    SET _$LINEITEMID = (SELECT PRDLINEITEM.ITEMID
                          FROM PRDLINEITEM
                          WHERE PRDLINEITEM.LINECD = $LINECD
                            AND PRDLINEITEM.PRCCD = $PRCCD
                            AND PRDLINEITEM.EQMCD = $EQMCD
                            AND EXISTS (SELECT 1
                                          FROM PRDLINESCAN
                                          WHERE PRDLINESCAN.LINECD = $LINECD
                                            AND PRDLINESCAN.PRCCD = $PRCCD
                                            AND PRDLINESCAN.EQMCD = $EQMCD)
                          LIMIT 1);

    IF _$LINEITEMID IS NOT NULL
       AND NOT EXISTS (SELECT 1
                         FROM MSTBOM
                         WHERE MSTBOM.MITEMID = _$LINEITEMID
                           AND MSTBOM.CITEMID = _$ITEMID
                           AND MSTBOM.USEYN = 'Y'
                           AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')) THEN
      CALL COMERR(CONCAT('조립품 BOM 에 없는 자재입니다.'
                        , '\n- 생산품목: ', (SELECT CONCAT(MSTITEM.ITEMCD, ' ', MSTITEM.ITEMNM) FROM MSTITEM WHERE MSTITEM.ITEMID = _$LINEITEMID)
                        , '\n- 스캔품목: ', (SELECT CONCAT(MSTITEM.ITEMCD, ' ', MSTITEM.ITEMNM) FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID)
                        , '\n- 로트번호: ', $SCANLOT
                        )
                 );
      LEAVE PROC;
    END IF;
  END IF;

  -- 1. BOM으로 모품목 찾기
  IF NOT EXISTS (SELECT MSTBOM.MITEMID
                   FROM MSTBOM
                   WHERE MSTBOM.CITEMID = _$ITEMID
                     AND MSTBOM.USEYN = 'Y'
                     AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')) THEN
    CALL COMERR(CONCAT('BOM에 등록된 모품목이 없습니다.'
                      , '\n- 품목코드: ', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID)
                      , '\n- 품명: ', (SELECT MSTITEM.ITEMNM FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID)
                      )
               );
    LEAVE PROC;
  END IF;

  -- 2. 모품목 중 선택한 작업장, 공정에서 생산하는 품목이 있는지 확인 (기본 라우팅)
  IF NOT EXISTS (SELECT MSTBOM.MITEMID
                   FROM MSTBOM
                   INNER JOIN MSTROUT_MATCH
                     ON MSTROUT_MATCH.ITEMID = MSTBOM.MITEMID                    
                   INNER JOIN MSTROUT_DETAIL
                     ON MSTROUT_DETAIL.ROUTCD = MSTROUT_MATCH.ROUTCD
                    AND MSTROUT_DETAIL.LINCD = $LINECD
                    AND MSTROUT_DETAIL.PRCCD = $PRCCD
                   INNER JOIN MSTROUT
                     ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
                   WHERE MSTBOM.CITEMID = _$ITEMID
                     AND MSTBOM.USEYN = 'Y'
                     AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')
                     AND MSTROUT_MATCH.BASEYN = 'Y'
                     AND MSTROUT.USEYN = 'Y') THEN
    IF NOT EXISTS (SELECT MSTBOM.MITEMID
                     FROM MSTBOM
                     INNER JOIN MSTROUT_MATCH
                       ON MSTROUT_MATCH.ITEMID = MSTBOM.MITEMID                    
                     INNER JOIN MSTROUT_DETAIL
                       ON MSTROUT_DETAIL.ROUTCD = MSTROUT_MATCH.ROUTCD
                      AND MSTROUT_DETAIL.LINCD != $LINECD
                     INNER JOIN MSTROUT
                       ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
                     WHERE MSTBOM.CITEMID = _$ITEMID
                       AND MSTBOM.USEYN = 'Y'
                       AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')
                       AND MSTROUT_MATCH.BASEYN = 'Y'
                       AND MSTROUT.USEYN = 'Y') THEN
        CALL COMERR(CONCAT('스캔한 투입품목으로 생산하는 모품목이 없습니다.'
                          , '\n- 품목코드: ', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID)
                          , '\n- 품명: ', (SELECT MSTITEM.ITEMNM FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID)
                          )
                   );
        LEAVE PROC;
    ELSE
      SELECT
          'NO_BOM' AS RESULT
        , MSTROUT_DETAIL.LINCD AS LINECD
        , MSTROUT_DETAIL.PRCCD
        , CONCAT('품목 :', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID)
                ,'\n작업장 :', (SELECT LINENM FROM MSTLINE WHERE LINECD = $LINECD), ', 공정: ', (SELECT PRCNM FROM MSTPRC WHERE PRCCD = $PRCCD)             
                ,'\n선택한 작업장 및 공정으로 지정된 라우팅이 없습니다.\n'
                ,'\n기본작업장 :', MSTLINE.LINENM, ', 기본공정: ', MSTPRC.PRCNM                
                ,'\n해당 작업장 및 기본공정으로 자동변경됩니다.\n스캔을 다시 진행해주세요.'
                )
          AS MSG
      FROM MSTBOM
      INNER JOIN MSTITEM
        ON MSTITEM.ITEMID = MSTBOM.MITEMID
      INNER JOIN MSTROUT_MATCH
        ON MSTROUT_MATCH.ITEMID = MSTBOM.MITEMID   
      INNER JOIN MSTROUT_DETAIL
        ON MSTROUT_DETAIL.ROUTCD = MSTROUT_MATCH.ROUTCD
       AND MSTROUT_DETAIL.LINCD != $LINECD 
      INNER JOIN MSTROUT
       ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
      LEFT JOIN MSTLINE
        ON MSTLINE.LINECD = MSTROUT_DETAIL.LINCD
      LEFT JOIN MSTPRC
        ON MSTPRC.PRCCD = MSTROUT_DETAIL.PRCCD
      WHERE MSTBOM.CITEMID = _$ITEMID
        AND MSTBOM.USEYN = 'Y'
        AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')
        AND MSTROUT_MATCH.BASEYN = 'Y'   
        AND MSTROUT.USEYN = 'Y'
      ORDER BY MSTROUT.ROUTCD
      LIMIT 1
      ;
    END IF;
  ELSE

  
    -- 3. 모품목 리스트 출력 (선택한 작업장, 공정에서 생산하는 품목만, 기본 라우팅)
    SELECT
        'YES_BOM' AS RESULT
      , CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID
      , MSTITEM.ITEMCD
      , MSTITEM.ITEMNM
      , MSTITEM.ITEMSPEC
      , $SCANLOT AS LOTKEY
    FROM MSTBOM
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = MSTBOM.MITEMID
    INNER JOIN MSTROUT_MATCH
      ON MSTROUT_MATCH.ITEMID = MSTBOM.MITEMID   
    INNER JOIN MSTROUT_DETAIL
      ON MSTROUT_DETAIL.ROUTCD = MSTROUT_MATCH.ROUTCD
     AND MSTROUT_DETAIL.LINCD = $LINECD
     AND MSTROUT_DETAIL.PRCCD = $PRCCD   
    INNER JOIN MSTROUT
     ON MSTROUT.ROUTCD = MSTROUT_MATCH.ROUTCD
    WHERE MSTBOM.CITEMID = _$ITEMID
      AND MSTBOM.USEYN = 'Y'
      AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')
      AND MSTROUT_MATCH.BASEYN = 'Y'
      AND MSTROUT.USEYN = 'Y'
      AND (_$LINEITEMID IS NULL OR MSTITEM.ITEMID = _$LINEITEMID)  -- 2026-11-26 조립: 라인 생산품이 있으면 그 품목만
    GROUP BY MSTITEM.ITEMID
    ORDER BY MSTITEM.ITEMCD
    ;
  END IF;

-- ****************************************************************************
WHEN 'LIST_INPUT' THEN  -- 투입로트 조회, 생산품 조회 

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 0. 투입로트 조회
  SELECT
      MSTITEM.ITEMID
    , MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , GPCD('DM100', MSTITEM.ITEMCG) AS ITEMCG
    , GPCD('DM150', MSTITEM.ITEMUNIT) AS ITEMUNIT
    , COMLOT.LOTKEY
    , COMLOT.LOTQTY
    , COMLOT.WARECD
    , MSTWARE.WARENM
    -- 2026-11-26 생산품 1개당 투입량 (BOM CUSAGE / MUSAGE, 없으면 1). 조립공정 양품수량 계산용 (화면 CalcGoodQty)
    , IFNULL((SELECT MAX(IFNULL(NULLIF(MSTBOM.CUSAGE, 0), 1) / IFNULL(NULLIF(MSTBOM.MUSAGE, 0), 1))
                FROM PRDLINEITEM
                INNER JOIN MSTBOM
                  ON MSTBOM.MITEMID = PRDLINEITEM.ITEMID
                WHERE PRDLINEITEM.LINECD = $LINECD
                  AND PRDLINEITEM.PRCCD = $PRCCD
                  AND PRDLINEITEM.EQMCD = $EQMCD
                  AND MSTBOM.CITEMID = COMLOT.ITEMID  -- 바깥 쿼리 열은 ON 이 아니라 WHERE 에서 (MariaDB 는 ON 절에서 못 찾음)
                  AND MSTBOM.USEYN = 'Y'
                  AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')), 1) AS BOMRATE
  FROM PRDLINESCAN
  INNER JOIN COMLOT
    ON COMLOT.WARECD = PRDLINESCAN.WARECD
   AND COMLOT.LOTKEY = PRDLINESCAN.LOTKEY
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = COMLOT.ITEMID
  INNER JOIN MSTWARE
    ON MSTWARE.WARECD = COMLOT.WARECD
  WHERE PRDLINESCAN.LINECD = $LINECD
    AND PRDLINESCAN.PRCCD = $PRCCD    
    AND PRDLINESCAN.EQMCD = $EQMCD
  ORDER BY PRDLINESCAN.SCANTIME
  ;

  -- 계획일자: 자정 이후 야간(00:00 ~ 야간 종료시간 PP161102N.REF02)이면 어제, 아니면 오늘
  SET _$NIGHTEND = (SELECT COMTYPE.REF02 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N');
  IF SUBSTRING(CALLTIME(), 12, 5) < _$NIGHTEND THEN
    SET _$PDATE = DATE_FORMAT(DATE_SUB(GETDATE(), INTERVAL 1 DAY), '%Y-%m-%d');
  ELSE
    SET _$PDATE = GETDATE();
  END IF;

  -- 1. 생산품 조회 (계획일자 주간생산계획 수량 포함, 없거나 0이면 빈칸)
  SELECT
      CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID
    , MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , IF(IFNULL(PLAN_TODAY.PLANQTY_DAY, 0) = 0, '', FORMAT(PLAN_TODAY.PLANQTY_DAY, 0)) AS PLANQTY_DAY
    , IF(IFNULL(PLAN_TODAY.PLANQTY_NIGHT, 0) = 0, '', FORMAT(PLAN_TODAY.PLANQTY_NIGHT, 0)) AS PLANQTY_NIGHT
    , IF(MSTITEM.CBYN REGEXP '^[0-9]+$', CAST(MSTITEM.CBYN AS UNSIGNED), 0) AS CBVAL   -- 2026-12-23 피스 배수 (2 이상이면 양품수량 = 사용량 × 배수, 화면 CalcGoodQty)
  FROM PRDLINEITEM
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = PRDLINEITEM.ITEMID
  LEFT JOIN (
              -- 같은 날짜가 계획월(PMONTH)별로 두 줄일 수 있어 한 줄로 묶음
              SELECT
                  PRDPLAN_W.ITEMID
                , PRDPLAN_W.EQMCD
                , MAX(PRDPLAN_W.PLANQTY_DAY) AS PLANQTY_DAY
                , MAX(PRDPLAN_W.PLANQTY_NIGHT) AS PLANQTY_NIGHT
              FROM PRDPLAN_W
              WHERE PRDPLAN_W.PDATE = _$PDATE
              GROUP BY PRDPLAN_W.ITEMID
                     , PRDPLAN_W.EQMCD
            ) AS PLAN_TODAY
    ON PLAN_TODAY.ITEMID = PRDLINEITEM.ITEMID
   AND PLAN_TODAY.EQMCD = PRDLINEITEM.EQMCD
  WHERE PRDLINEITEM.LINECD = $LINECD
    AND PRDLINEITEM.PRCCD = $PRCCD
    AND PRDLINEITEM.EQMCD = $EQMCD
  ;

  -- 2. 라인 작업자 조회
  SELECT
      PRDLINEEMP.EMPCD
    , IFNULL(MSTEMP.EMPNM, '') AS EMPNM
  FROM PRDLINEEMP
  LEFT JOIN MSTEMP
    ON MSTEMP.EMPCD = PRDLINEEMP.EMPCD
  WHERE PRDLINEEMP.LINECD = $LINECD
    AND PRDLINEEMP.PRCCD = $PRCCD
    AND PRDLINEEMP.EQMCD = $EQMCD
  ORDER BY MSTEMP.EMPNM
  ;

  -- 3. 라인 불량 목록
  SELECT
      PRDLINEBAD.RTIME AS BADTIME
    , IFNULL(MSTBAD.BADNM, '') AS BADNM
    , PRDLINEBAD.BADDETAIL
    , PRDLINEBAD.BADQTY
    , GPCD('QM210', MSTBAD.BADTP1) AS BADTP1NM
    , GPCD('QM220', MSTBAD.BADTP2) AS BADTP2NM
    , PRDLINEBAD.BADCD
    , PRDLINEBAD.REMARK
  FROM PRDLINEBAD
  LEFT JOIN MSTBAD
    ON MSTBAD.BADCD = PRDLINEBAD.BADCD
  WHERE PRDLINEBAD.LINECD = $LINECD
    AND PRDLINEBAD.PRCCD = $PRCCD
    AND PRDLINEBAD.EQMCD = $EQMCD
  ORDER BY PRDLINEBAD.RTIME
  ;

  -- 4. 라인 불량수량 합계
  SELECT IFNULL(SUM(PRDLINEBAD.BADQTY), 0) AS BADQTY
  FROM PRDLINEBAD
  WHERE PRDLINEBAD.LINECD = $LINECD
    AND PRDLINEBAD.PRCCD = $PRCCD
    AND PRDLINEBAD.EQMCD = $EQMCD
  ;

  -- 5. 라인 비가동 목록 (이번 작업분: 작업완료 전이라 작업키가 빈 것, LIST_NON 과 같음)
  --    2026-11-24 당일(작업일 _$PDATE) 시작분 + 진행 중인 것만
  SELECT
      IFNULL(GPCD('PP409', MSTNON.NONGROUPCD1), '') AS NONTPNM
    , IFNULL(MSTNON.NONNM, '') AS NONNM
    , PRDRSTNON.NONSTIME
    , PRDRSTNON.NONETIME
    , IF(PRDRSTNON.NONETIME = '', NULL, TIMESTAMPDIFF(MINUTE, PRDRSTNON.NONSTIME, PRDRSTNON.NONETIME)) AS NONMIN
  FROM PRDRSTNON
  LEFT JOIN MSTNON
    ON MSTNON.LINECD = PRDRSTNON.LINECD
   AND MSTNON.NONCD = PRDRSTNON.NONCD
  WHERE PRDRSTNON.EQMCD = $EQMCD
    AND PRDRSTNON.PRDWORKKEY = ''
    AND (PRDRSTNON.NONETIME = ''
         OR (PRDRSTNON.NONSTIME >= CONCAT(_$PDATE, ' ', _$NIGHTEND)
             AND PRDRSTNON.NONSTIME < CONCAT(DATE_FORMAT(DATE_ADD(_$PDATE, INTERVAL 1 DAY), '%Y-%m-%d'), ' ', _$NIGHTEND)))
  ORDER BY PRDRSTNON.NONSTIME
  ;

-- ****************************************************************************
WHEN 'ADD_INPUT' THEN  -- 투입로트 등록

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $SCANLOT = '' THEN
    CALL COMERR('로트번호가 없습니다.');
    LEAVE PROC;
  END IF;  

  -- 투입창고: 투입로트 품목이 반제품(DM100150)이면 재공품창고(04S131_N), 아니면 자재투입창고(04S111_N)  2026-11-23
  SET _$WARECD = IF(IFNULL((SELECT MSTITEM.ITEMCG
                              FROM COMLOT
                              INNER JOIN MSTITEM
                                ON MSTITEM.ITEMID = COMLOT.ITEMID
                              WHERE COMLOT.LOTKEY = $SCANLOT
                              LIMIT 1), '') = 'DM100150', '04S131_N', '04S111_N');

  IF NOT EXISTS (SELECT LOTKEY FROM COMLOT WHERE WARECD = _$WARECD AND LOTKEY = $SCANLOT) THEN
    CALL COMERR(CONCAT('해당 창고에 존재하지 않는 로트번호입니다.'
                      , '\n- 창고: ', (SELECT WARENM FROM MSTWARE WHERE WARECD = _$WARECD)
                      , '\n- 로트번호: ', $SCANLOT
                      )
               );
    LEAVE PROC;
  END IF;

  IF (SELECT LOTQTY FROM COMLOT WHERE WARECD = _$WARECD AND LOTKEY = $SCANLOT) = 0 THEN
    CALL COMERR(CONCAT('재고수량이 0 입니다.'
                      , '\n- 창고: ', (SELECT WARENM FROM MSTWARE WHERE WARECD = _$WARECD)
                      , '\n- 로트번호: ', $SCANLOT
                      )
               );
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT LOTKEY FROM PRDLINESCAN WHERE LINECD = $LINECD AND PRCCD = $PRCCD AND WARECD = _$WARECD AND LOTKEY = $SCANLOT) THEN
    CALL COMERR(CONCAT('이미 투입된 로트입니다.'
                      , '\n- 창고: ', (SELECT WARENM FROM MSTWARE WHERE WARECD = _$WARECD)
                      , '\n- 로트번호: ', $SCANLOT
                      )
               );
    LEAVE PROC;
  END IF;
  
  -- 3. 자재투입등록
  INSERT INTO PRDLINESCAN (
      LINECD
    , PRCCD
    , EQMCD
    , WARECD
    , LOTKEY
    , SCANTIME
    , RTIME, REMP, RPRG)
  VALUES (
      $LINECD
    , $PRCCD
    , $EQMCD
    , _$WARECD
    , $SCANLOT
    , CALLTIME()
    , CALLTIME(), CALLEMP(), CALLPRG()
  );

  -- 2026-12-21 그 라인에 작업자가 없으면 로그인 사원을 작업자로 등록
  IF IFNULL(CALLEMP(), '') <> ''
     AND NOT EXISTS (SELECT 1
                       FROM PRDLINEEMP
                       WHERE PRDLINEEMP.LINECD = $LINECD
                         AND PRDLINEEMP.PRCCD = $PRCCD
                         AND PRDLINEEMP.EQMCD = $EQMCD) THEN
    INSERT INTO PRDLINEEMP (
        LINECD
      , PRCCD
      , EQMCD
      , EMPCD
      , RTIME, REMP, RPRG)
    VALUES (
        $LINECD
      , $PRCCD
      , $EQMCD
      , CALLEMP()
      , CALLTIME(), CALLEMP(), CALLPRG()
    );
  END IF;
-- ****************************************************************************
WHEN 'DEL_INPUT' THEN  -- 투입로트 삭제

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $SCANLOT = '' THEN
    CALL COMERR('로트번호가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 투입창고: 투입 목록(PRDLINESCAN)에 저장된 창고 (반제품 04S131_N / 그 외 04S111_N)  2026-11-23
  SET _$WARECD = IFNULL((SELECT PRDLINESCAN.WARECD
                           FROM PRDLINESCAN
                           WHERE PRDLINESCAN.LINECD = $LINECD
                             AND PRDLINESCAN.PRCCD = $PRCCD
                             AND PRDLINESCAN.EQMCD = $EQMCD
                             AND PRDLINESCAN.LOTKEY = $SCANLOT
                           LIMIT 1), '04S111_N');

  IF NOT EXISTS (SELECT LOTKEY FROM PRDLINESCAN WHERE LINECD = $LINECD AND PRCCD = $PRCCD AND WARECD = _$WARECD AND LOTKEY = $SCANLOT) THEN
    CALL COMERR(CONCAT('투입되지 않은 로트번호입니다.'
                      , '\n- 로트번호: ', $SCANLOT
                      )
               );
    LEAVE PROC;
  END IF;

  DELETE
  FROM PRDLINESCAN
  WHERE PRDLINESCAN.LINECD = $LINECD
    AND PRDLINESCAN.PRCCD = $PRCCD
    AND PRDLINESCAN.EQMCD = $EQMCD
    AND PRDLINESCAN.WARECD = _$WARECD
    AND PRDLINESCAN.LOTKEY = $SCANLOT;

  -- 라인에 남은 투입로트가 없으면 라인 생산품 정보도 삭제
  IF NOT EXISTS (SELECT PRDLINESCAN.LOTKEY
                   FROM PRDLINESCAN
                   WHERE PRDLINESCAN.LINECD = $LINECD
                     AND PRDLINESCAN.PRCCD = $PRCCD
                     AND PRDLINESCAN.EQMCD = $EQMCD) THEN
    DELETE
    FROM PRDLINEITEM
    WHERE PRDLINEITEM.LINECD = $LINECD
      AND PRDLINEITEM.PRCCD = $PRCCD
      AND PRDLINEITEM.EQMCD = $EQMCD;

    -- 2026-11-26 라인 작업자도 삭제 (사용자 요청: 투입 자재가 없는데 작업자만 남지 않게)
    DELETE
    FROM PRDLINEEMP
    WHERE PRDLINEEMP.LINECD = $LINECD
      AND PRDLINEEMP.PRCCD = $PRCCD
      AND PRDLINEEMP.EQMCD = $EQMCD;
  END IF;
-- ****************************************************************************
WHEN 'SET_LINEITEM' THEN  -- 생산품 선택

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($ITEMID, 0) = 0 THEN
    CALL COMERR('생산품목을 선택하세요.');
    LEAVE PROC;
  END IF;

  INSERT INTO PRDLINEITEM (
      LINECD
    , PRCCD
    , EQMCD
    , ITEMID
    , INPUTTIME
    , RTIME, REMP, RPRG)
  VALUES (
      $LINECD
    , $PRCCD
    , $EQMCD
    , $ITEMID
    , CALLTIME()
    , CALLTIME(), CALLEMP(), CALLPRG()
  )
  ON DUPLICATE KEY UPDATE
      ITEMID    = $ITEMID
    , INPUTTIME = CALLTIME()
    , MTIME     = CALLTIME()
    , MEMP      = CALLEMP()
    , MPRG      = CALLPRG()
  ;
-- ****************************************************************************
WHEN 'LIST_EMP' THEN  -- 작업자 선택용 사원 목록 (이 라인 작업자는 체크)

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      IF(PRDLINEEMP.EMPCD IS NULL, 'N', 'Y') AS ISCHECKED
    , MSTEMP.EMPCD
    , MSTEMP.EMPNM
  FROM MSTEMP
  LEFT JOIN PRDLINEEMP
    ON PRDLINEEMP.EMPCD = MSTEMP.EMPCD
   AND PRDLINEEMP.LINECD = $LINECD
   AND PRDLINEEMP.PRCCD = $PRCCD
   AND PRDLINEEMP.EQMCD = $EQMCD
  WHERE (MSTEMP.FACTORYCD = '07'    -- 2공장
         AND MSTEMP.DEPTCD = '44F20'    -- 생산팀
         AND MSTEMP.STATBC = 'HR125100') -- 근무
     OR PRDLINEEMP.EMPCD IS NOT NULL   -- 2026-12-16 이 라인에 등록된 작업자는 조건과 상관없이 표시 (예: 로그인 사원 관리자)

  UNION ALL

  -- 2026-12-16 사원정보(MSTEMP)에 없는 등록 작업자도 표시 (이름 자리에 사원코드)
  SELECT
      'Y' AS ISCHECKED
    , PRDLINEEMP.EMPCD
    , PRDLINEEMP.EMPCD AS EMPNM
  FROM PRDLINEEMP
  WHERE PRDLINEEMP.LINECD = $LINECD
    AND PRDLINEEMP.PRCCD = $PRCCD
    AND PRDLINEEMP.EQMCD = $EQMCD
    AND NOT EXISTS (SELECT 1 FROM MSTEMP WHERE MSTEMP.EMPCD = PRDLINEEMP.EMPCD)

  ORDER BY EMPNM
  ;
-- ****************************************************************************
WHEN 'SAVE_LINEEMP' THEN  -- 라인 작업자 저장 (체크한 사원으로 교체)

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  DELETE
    FROM PRDLINEEMP
    WHERE PRDLINEEMP.LINECD = $LINECD
      AND PRDLINEEMP.PRCCD = $PRCCD
      AND PRDLINEEMP.EQMCD = $EQMCD;

  WHILE LENGTH($EMPCD_LIST) > 0 DO
    CALL COMSPLIT($EMPCD_LIST, _$EMPCD);

    INSERT INTO PRDLINEEMP (
        LINECD
      , PRCCD
      , EQMCD
      , EMPCD
      , RTIME, REMP, RPRG)
    VALUES (
        $LINECD
      , $PRCCD
      , $EQMCD
      , _$EMPCD
      , CALLTIME(), CALLEMP(), CALLPRG()
    );
  END WHILE;
-- ****************************************************************************
WHEN 'CHK_DONE' THEN  -- 2026-12-01 작업완료 전 확인 (원래 WORK_DONE 의 점검·검사 확인을 막지 않고 메시지로 돌려줌)

  IF $LINECD = '' OR $PRCCD = '' OR $EQMCD = '' THEN
    CALL COMERR('생산작업장, 생산공정, 생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($WORKSDAY, '') = '' OR IFNULL($DNTP, '') = '' THEN
    CALL COMERR('작업시작일과 주야구분을 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 이 작업조(작업장 + 공정 + 라인 + 작업시작일 + 주야구분, 2026-12-02 작업장·공정 추가)의 진행 중 작업지시
  -- 2026-12-02 작업지시 = 작업조 + 품목 (생산품이 바뀌면 이전 품목을 작업완료하고 새 작업지시) → 진행 중(ING) 작업지시를 완료
  SET _$DONEINSKEY = (SELECT PRDINS.PRDINSKEY FROM PRDINS
                       WHERE PRDINS.LINECD = $LINECD
                         AND PRDINS.PRCCD = $PRCCD
                         AND PRDINS.EQMCD = $EQMCD
                         AND PRDINS.INSDATE = $WORKSDAY
                         AND PRDINS.DNTP = IF($DNTP = 'PP161102N', 'NIGHT', 'DAY')
                         AND PRDINS.WORKSTT <> 'END'
                       ORDER BY PRDINS.PRDINSKEY DESC LIMIT 1);

  IF IFNULL(_$DONEINSKEY, '') = '' THEN
    IF EXISTS (SELECT 1 FROM PRDINS
                WHERE PRDINS.LINECD = $LINECD AND PRDINS.PRCCD = $PRCCD AND PRDINS.EQMCD = $EQMCD
                  AND PRDINS.INSDATE = $WORKSDAY AND PRDINS.DNTP = IF($DNTP = 'PP161102N', 'NIGHT', 'DAY')) THEN
      CALL COMERR(CONCAT('이미 작업완료되었습니다. 새 생산품은 실적등록 후 작업완료하세요.'
                        , '\n- 작업일: ', $WORKSDAY, ' ', IF($DNTP = 'PP161102N', '야간', '주간')));
    ELSE
      CALL COMERR(CONCAT('이 작업조에 등록된 실적이 없습니다. 실적등록 후 작업완료하세요.'
                        , '\n- 작업일: ', $WORKSDAY, ' ', IF($DNTP = 'PP161102N', '야간', '주간')));
    END IF;
    LEAVE PROC;
  END IF;

  -- 불량등록만 하고 실적에 반영 안 된 불량이 있으면 막음 (작업완료하면 어느 실적에도 안 들어감)
  IF EXISTS (SELECT 1 FROM PRDLINEBAD
              WHERE PRDLINEBAD.LINECD = $LINECD AND PRDLINEBAD.PRCCD = $PRCCD AND PRDLINEBAD.EQMCD = $EQMCD) THEN
    CALL COMERR('실적에 반영되지 않은 불량이 있습니다. 실적등록을 먼저 하세요.\n(불량만 있으면 사용량을 불량수량과 같게 입력하면 양품 0 실적으로 등록됩니다)');
    LEAVE PROC;
  END IF;

  SET _$DONEMSG = '';

  -- 2026-11-26 설비 일상점검 등록 확인
  --   대상: 이 라인에 매칭된 설비(MSTEQM_MATCH) 중 승인된 일상점검 계획(설비 E / 설비그룹 G, 최신 승인 REV)이 있는 설비의 점검항목
  --   이번 작업 = 작업시작일 + 주야구분. 점검주기 01 1회/Shift = 그 작업일·작업조, 03 1회/Day = 그 작업일, 02 1회/Week = 그 주(월~일)
  --   등록 이력의 작업일·작업조는 등록일시(CHKTIME)로 계산 (주간 시작~야간 시작 전 = 주간, 야간 시작 이후 = 야간, 자정~주간 시작 전 = 전날 야간)
  --   2026-12-18 04 1회/Month = 그 달, 05 2회/주 (월,수) = 월·수요일 작업일에만 그 작업일. 06 1회/공구교환시는 확인 안 함
  --   점검주기가 비었거나 그 밖의 값인 항목은 확인 안 함
  --   2026-12-03 출하검사공정(I2M1400_N)은 일상점검·자주검사 확인 안 함 (전공정 라인을 같이 써서 전공정 설비 점검이 잡힘, 앞공정 실적이 올 때만 작업)
  IF IFNULL($WORKSDAY, '') <> '' AND IFNULL($EQMCD, '') <> '' AND $PRCCD <> 'I2M1400_N' THEN
    SET _$DAYSTART   = IFNULL((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161100N' LIMIT 1), '06:00');
    SET _$NIGHTSTART = IFNULL((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N' LIMIT 1), '16:00');
    SET _$CHKWD      = $WORKSDAY;
    SET _$CHKSHIFT   = IF($DNTP = 'PP161102N', 'N', 'D');
    SET _$CHKYW      = YEARWEEK(_$CHKWD, 3);

    SELECT COUNT(*)
         , GROUP_CONCAT(CONCAT('- ', MISS.FANO, ' ', MISS.EQMNM, ' : ', MISS.CHKKNDNM, ' (', MISS.CHKCYCLENM, ')')
                        ORDER BY MISS.FANO, MISS.PLANTP DESC, MISS.SORTNO, MISS.CHKKNDCD SEPARATOR '\n')
      INTO _$CHKMISSCNT, _$CHKMISS
    FROM (
          SELECT
              MSTEQM.FANO
            , MSTEQM.EQMNM
            , MSTEQMREV_HEADER.PLANTP
            , MSTEQMREV_DETAIL.CHKKNDCD
            , MSTEQMREV_DETAIL.CHKKNDNM
            , MSTEQMREV_DETAIL.SORTNO
            , COALESCE(NULLIF(GPCD('CHKCYCLE', MSTEQMREV_DETAIL.CHKCYCLE), ''), MSTEQMREV_DETAIL.CHKCYCLE) AS CHKCYCLENM
          FROM MSTEQM_MATCH
          INNER JOIN MSTEQM
            ON MSTEQM.FANO = MSTEQM_MATCH.FANO
           AND MSTEQM.FACTORYCD = '07'
           AND MSTEQM.USEYN = 'Y'
          INNER JOIN MSTEQMREV_HEADER
            ON MSTEQMREV_HEADER.CHKTP = '01'
           AND MSTEQMREV_HEADER.APRVSTT = 'A'
           AND (   (MSTEQMREV_HEADER.PLANTP = 'E' AND MSTEQMREV_HEADER.PLANCD = MSTEQM.FANO)
                OR (MSTEQMREV_HEADER.PLANTP = 'G' AND MSTEQMREV_HEADER.PLANCD = MSTEQM.EQMGUBUN))
           AND MSTEQMREV_HEADER.REVNUM = (SELECT MAX(APRV_H.REVNUM)
                                            FROM MSTEQMREV_HEADER AS APRV_H
                                            WHERE APRV_H.CHKTP = '01'
                                              AND APRV_H.APRVSTT = 'A'
                                              AND APRV_H.PLANTP = MSTEQMREV_HEADER.PLANTP
                                              AND APRV_H.PLANCD = MSTEQMREV_HEADER.PLANCD)
          INNER JOIN MSTEQMREV_DETAIL
            ON MSTEQMREV_DETAIL.REVCD = MSTEQMREV_HEADER.REVCD
           AND (   MSTEQMREV_DETAIL.CHKCYCLE IN ('01', '02', '03', '04')   -- 2026-12-18 04 1회/Month 추가
                OR (MSTEQMREV_DETAIL.CHKCYCLE = '05' AND DAYOFWEEK(_$CHKWD) IN (2, 4)))   -- 2026-12-18 05 2회/주 (월,수): 월·수요일 작업일만
          WHERE MSTEQM_MATCH.EQMCD = $EQMCD
            AND NOT EXISTS (SELECT 1
                              FROM CHKRSTEQM AS DONE_H
                              INNER JOIN CHKRSTEQMKND AS DONE_K
                                ON DONE_K.CHKRSTKEY = DONE_H.CHKRSTKEY
                              WHERE DONE_H.EQMCD = MSTEQM.FANO
                                AND DONE_H.CHKTP = '01'
                                AND DONE_H.CHKTIME >= DATE_FORMAT(DATE_SUB(_$CHKWD, INTERVAL 32 DAY), '%Y-%m-%d')   -- 2026-12-18 8일 → 32일 (1회/Month)
                                AND DONE_K.PLANTP = MSTEQMREV_HEADER.PLANTP
                                AND DONE_K.CHKKNDCD = MSTEQMREV_DETAIL.CHKKNDCD
                                AND DONE_K.CHKSEQ = MSTEQMREV_DETAIL.CHKSEQ   -- 2026-12-14 같은 점검코드 여러 줄
                                AND TRIM(DONE_K.CHKVALUE) <> ''
                                AND (   (MSTEQMREV_DETAIL.CHKCYCLE = '01'
                                         AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$CHKWD
                                         AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) >= _$DAYSTART AND SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$NIGHTSTART, 'D', 'N') = _$CHKSHIFT)
                                     OR (MSTEQMREV_DETAIL.CHKCYCLE = '03'
                                         AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$CHKWD)
                                     OR (MSTEQMREV_DETAIL.CHKCYCLE = '02'
                                         AND YEARWEEK(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 3) = _$CHKYW)
                                     OR (MSTEQMREV_DETAIL.CHKCYCLE = '04'   -- 2026-12-18 1회/Month: 같은 달
                                         AND LEFT(IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)), 7) = LEFT(_$CHKWD, 7))
                                     OR (MSTEQMREV_DETAIL.CHKCYCLE = '05'   -- 2026-12-18 2회/주 (월,수): 같은 작업일
                                         AND IF(SUBSTRING(DONE_H.CHKTIME, 12, 5) < _$DAYSTART, DATE_FORMAT(DATE_SUB(LEFT(DONE_H.CHKTIME, 10), INTERVAL 1 DAY), '%Y-%m-%d'), LEFT(DONE_H.CHKTIME, 10)) = _$CHKWD)))
         ) AS MISS;

    IF IFNULL(_$CHKMISSCNT, 0) > 0 THEN   -- 2026-12-01 막지 않고 확인 메시지에 담음
      SET _$DONEMSG = CONCAT(_$DONEMSG, IF(_$DONEMSG = '', '', '\n\n')
                        , '[설비 일상점검 미등록 ', _$CHKMISSCNT, '건]'
                        , '\n', SUBSTRING_INDEX(_$CHKMISS, '\n', 10)
                        , IF(_$CHKMISSCNT > 10, CONCAT('\n외 ', _$CHKMISSCNT - 10, '건'), ''));
    END IF;

    -- 2026-11-26 자주검사 등록 확인 (자주검사 등록 TAL2001_R01 / 이 화면 자주검사 팝업과 같은 기록 TQMRST·TQMRSTKND)
    --   대상: 생산품의 사용중인 자주검사 리비전(PRCTEST, USEYN = Y, 최신 REVNUM) 항목. 리비전이 없으면 확인 안 함
    --   이번 작업조·작업일은 위 일상점검과 같은 기준 (작업시작일 + 주야구분)
    --   이 라인(TQMRST.LINECD = 라인)에서 그 항목을 검사한 횟수가 해야 할 횟수보다 적으면 막음
    SET _$PRCREVCD = IFNULL((SELECT MSTRPTREV_HEADER.REVCD
                               FROM MSTRPTREV_ITEM
                               INNER JOIN MSTRPTREV_HEADER
                                 ON MSTRPTREV_HEADER.REVCD = MSTRPTREV_ITEM.REVCD
                              WHERE MSTRPTREV_ITEM.ITEMID = $ITEMID
                                AND MSTRPTREV_HEADER.STDTP = 'PRCTEST'
                                AND MSTRPTREV_HEADER.USEYN = 'Y'
                              ORDER BY MSTRPTREV_HEADER.REVNUM DESC
                              LIMIT 1), '');

    IF _$PRCREVCD <> '' THEN
      SET _$PRCDAYST = CONCAT(_$CHKWD, ' ', _$DAYSTART, ':00');
      SET _$PRCDAYED = CONCAT(DATE_FORMAT(DATE_ADD(_$CHKWD, INTERVAL 1 DAY), '%Y-%m-%d'), ' ', _$DAYSTART, ':00');
      IF _$CHKSHIFT = 'D' THEN
        SET _$PRCSHIFTST = _$PRCDAYST;
        SET _$PRCSHIFTED = CONCAT(_$CHKWD, ' ', _$NIGHTSTART, ':00');
      ELSE
        SET _$PRCSHIFTST = CONCAT(_$CHKWD, ' ', _$NIGHTSTART, ':00');
        SET _$PRCSHIFTED = _$PRCDAYED;
      END IF;

      -- 2026-12-16 3회/shift 구간: 근무시간(주간 = 주간시작~야간시작, 야간 = 야간시작~야간종료 REF02)을 3등분
      --   앞 두 구간 = 근무시간 ÷ 3 (시간 버림, 최소 1), 마지막 = 나머지 ~ 작업조 끝 (10시간이면 3·3·4)
      SET _$NIGHTEND = IFNULL(NULLIF((SELECT COMTYPE.REF02 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N' LIMIT 1), ''), '02:00');
      SET _$SLOTHRS = GREATEST(1, FLOOR(FLOOR(MOD(IF(_$CHKSHIFT = 'D'
                                                     , TIME_TO_SEC(CONCAT(_$NIGHTSTART, ':00')) - TIME_TO_SEC(CONCAT(_$DAYSTART, ':00'))
                                                     , TIME_TO_SEC(CONCAT(_$NIGHTEND, ':00')) - TIME_TO_SEC(CONCAT(_$NIGHTSTART, ':00'))) + 86400, 86400) / 3600) / 3));
      SET _$SLOTB1 = DATE_FORMAT(DATE_ADD(STR_TO_DATE(_$PRCSHIFTST, '%Y-%m-%d %H:%i:%s'), INTERVAL _$SLOTHRS HOUR), '%Y-%m-%d %H:%i:%s');
      SET _$SLOTB2 = DATE_FORMAT(DATE_ADD(STR_TO_DATE(_$PRCSHIFTST, '%Y-%m-%d %H:%i:%s'), INTERVAL _$SLOTHRS * 2 HOUR), '%Y-%m-%d %H:%i:%s');

      -- 작업시간 (작업시작~작업종료, 시간 단위 버림, 최소 1)
      SET _$PRCHRS = GREATEST(1, IFNULL(FLOOR(TIMESTAMPDIFF(MINUTE
                         , STR_TO_DATE(CONCAT($WORKSDAY, ' ', LEFT($WORKSTIME, 5)), '%Y-%m-%d %H:%i')
                         , STR_TO_DATE(CONCAT($WORKEDAY, ' ', LEFT($WORKETIME, 5)), '%Y-%m-%d %H:%i')) / 60), 1));

      SELECT COUNT(*)
           , GROUP_CONCAT(CONCAT('- ', NEED.STDNM, IF(NEED.STDPART <> '', CONCAT(' ', NEED.STDPART), '')
                                , ' (', NEED.STDCYCLENM, ' ', NEED.DONECNT, '/', NEED.NEEDCNT, ')')
                          ORDER BY NEED.SORTNO, NEED.STDCD SEPARATOR '\n')
        INTO _$CHKMISSCNT, _$CHKMISS
      FROM (
            SELECT
                MSTRPTREV_DETAIL.STDCD
              , MSTRPTREV_DETAIL.STDNM
              , MSTRPTREV_DETAIL.STDPART
              , MSTRPTREV_DETAIL.SORTNO
              , COALESCE(NULLIF(GPCD('STDCYCLE', MSTRPTREV_DETAIL.STDCYCLE), ''), MSTRPTREV_DETAIL.STDCYCLE) AS STDCYCLENM
              , CASE MSTRPTREV_DETAIL.STDCYCLE
                  WHEN '5' THEN 1                               -- 1회/shift
                  WHEN '1' THEN 3                               -- 3회/shift
                  WHEN '6' THEN 1                               -- 1회/1일
                  WHEN '4' THEN _$PRCHRS                        -- 1회/1hr
                  WHEN '2' THEN GREATEST(1, FLOOR(_$PRCHRS / 2)) -- 1회/2hr
                ELSE 0 END AS NEEDCNT
              -- 2026-12-16 3회/shift(1) 는 검사한 구간 수 (작업조 3구간, 한 구간에 여러 번 해도 1)
              , (SELECT IF(MSTRPTREV_DETAIL.STDCYCLE = '1'
                         , COUNT(DISTINCT CASE WHEN H.FIXTIME < _$SLOTB1 THEN 1 WHEN H.FIXTIME < _$SLOTB2 THEN 2 ELSE 3 END)
                         , COUNT(*))
                   FROM TQMRSTKND K
                   INNER JOIN TQMRST H
                     ON H.TQMRSTKEY = K.TQMRSTKEY
                  WHERE H.LINECD = $EQMCD
                    AND H.FIXTIME >= IF(MSTRPTREV_DETAIL.STDCYCLE = '6', _$PRCDAYST, _$PRCSHIFTST)
                    AND H.FIXTIME <  IF(MSTRPTREV_DETAIL.STDCYCLE = '6', _$PRCDAYED, _$PRCSHIFTED)
                    AND K.STDCD = MSTRPTREV_DETAIL.STDCD
                    AND K.PRCCD = $PRCCD
                    AND K.STDPART = MSTRPTREV_DETAIL.STDPART
                    AND K.PRCDETAIL = MSTRPTREV_DETAIL.PRCDETAIL) AS DONECNT
            FROM MSTRPTREV_DETAIL
            WHERE MSTRPTREV_DETAIL.REVCD = _$PRCREVCD
              AND MSTRPTREV_DETAIL.STDCYCLE IN ('5', '1', '6', '4', '2')
           ) AS NEED
      WHERE NEED.DONECNT < NEED.NEEDCNT;

      IF IFNULL(_$CHKMISSCNT, 0) > 0 THEN   -- 2026-12-01 막지 않고 확인 메시지에 담음
        SET _$DONEMSG = CONCAT(_$DONEMSG, IF(_$DONEMSG = '', '', '\n\n')
                          , '[자주검사 미등록 ', _$CHKMISSCNT, '건] (한 횟수/해야 할 횟수)'
                          , '\n', SUBSTRING_INDEX(_$CHKMISS, '\n', 10)
                          , IF(_$CHKMISSCNT > 10, CONCAT('\n외 ', _$CHKMISSCNT - 10, '건'), ''));
      END IF;
    END IF;
  END IF;

  -- 2026-12-01 종료되지 않은 비가동 (막지 않고 확인 메시지에 담음, 작업완료 후에도 그대로 진행)
  SELECT COUNT(*)
       , GROUP_CONCAT(CONCAT('- ', IFNULL((SELECT MSTNON.NONNM FROM MSTNON WHERE MSTNON.NONCD = PRDRSTNON.NONCD LIMIT 1), PRDRSTNON.NONCD)
                            , ' (', LEFT(PRDRSTNON.NONSTIME, 16), ' 시작, 진행 중)')
                     ORDER BY PRDRSTNON.NONSTIME SEPARATOR '\n')
    INTO _$CHKMISSCNT, _$CHKMISS
    FROM PRDRSTNON
   WHERE PRDRSTNON.EQMCD = $EQMCD
     AND PRDRSTNON.NONETIME = '';

  IF IFNULL(_$CHKMISSCNT, 0) > 0 THEN
    SET _$DONEMSG = CONCAT(_$DONEMSG, IF(_$DONEMSG = '', '', '\n\n')
                      , '[종료되지 않은 비가동 ', _$CHKMISSCNT, '건]'
                      , '\n', SUBSTRING_INDEX(_$CHKMISS, '\n', 10)
                      , IF(_$CHKMISSCNT > 10, CONCAT('\n외 ', _$CHKMISSCNT - 10, '건'), ''));
  END IF;

  -- 화면: DONEMSG 가 비면 바로 작업완료 확인, 있으면 내용을 보여주고 "그래도 작업완료 하시겠습니까?"
  SELECT _$DONEMSG AS DONEMSG;

-- ****************************************************************************
WHEN 'LIST_SHIFT' THEN  -- 2026-12-01 이 작업조(라인 + 작업시작일 + 주야구분)에 등록된 실적의 총 양품·불량수량, 실적 불량 목록 (불량실적 탭)

  -- 2026-12-02 작업지시 = 작업조 + 품목 (생산품이 바뀌면 작업지시가 여러 건) → 작업조의 작업지시 전부로 집계
  DROP TEMPORARY TABLE IF EXISTS TEMP_SHIFTINS;
  CREATE TEMPORARY TABLE TEMP_SHIFTINS AS
    SELECT PRDINS.PRDINSKEY, PRDINS.WORKSTT
      FROM PRDINS
     WHERE PRDINS.LINECD = $LINECD   -- 2026-12-02 작업조에 작업장·공정 추가
       AND PRDINS.PRCCD = $PRCCD
       AND PRDINS.EQMCD = $EQMCD
       AND PRDINS.INSDATE = $WORKSDAY
       AND PRDINS.DNTP = IF($DNTP = 'PP161102N', 'NIGHT', 'DAY');

  -- 작업완료 여부: 진행 중 작업지시가 있으면 ING, 모두 완료면 END, 없으면 ''
  SET _$DONEINSKEY = IFNULL((SELECT IF(SUM(TEMP_SHIFTINS.WORKSTT <> 'END') > 0, 'ING', 'END') FROM TEMP_SHIFTINS
                              HAVING COUNT(*) > 0), '');

  -- 0. 총 양품·불량수량, 실적 건수, 작업완료 여부
  SELECT IFNULL(SUM(PRDRST.GOODQTY), 0) AS SUMGOOD
       , IFNULL(SUM(PRDRST.BADQTY), 0) AS SUMBAD
       , COUNT(PRDRST.PRDRSTKEY) AS RSTCNT
       , _$DONEINSKEY AS WORKSTT
    FROM PRDRST
   INNER JOIN PRDWORK ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
   INNER JOIN TEMP_SHIFTINS ON TEMP_SHIFTINS.PRDINSKEY = PRDWORK.PRDINSKEY;

  -- 1. 실적 불량 목록 (실적에 반영된 불량)
  SELECT IFNULL(PRDRSTLOT.LOTKEY, '') AS LOTKEY
       , PRDRST.RSTTIME
       , IFNULL(MSTBAD.BADNM, PRDRSTBAD.BADCD) AS BADNM
       , PRDRSTBAD.BADDETAIL
       , PRDRSTBAD.BADQTY
       , GPCD('QM210', MSTBAD.BADTP1) AS BADTP1NM
       , GPCD('QM220', MSTBAD.BADTP2) AS BADTP2NM
    FROM PRDRSTBAD
   INNER JOIN PRDRST ON PRDRST.PRDRSTKEY = PRDRSTBAD.PRDRSTKEY
   INNER JOIN PRDWORK ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
   INNER JOIN TEMP_SHIFTINS ON TEMP_SHIFTINS.PRDINSKEY = PRDWORK.PRDINSKEY   -- 2026-12-02 작업조의 작업지시 전부
    LEFT JOIN PRDRSTLOT ON PRDRSTLOT.PRDRSTKEY = PRDRST.PRDRSTKEY
    LEFT JOIN MSTBAD ON MSTBAD.BADCD = PRDRSTBAD.BADCD
   ORDER BY PRDRST.RSTTIME, PRDRSTBAD.BADCD, PRDRSTBAD.BADDETAIL;

  DROP TEMPORARY TABLE IF EXISTS TEMP_SHIFTINS;

-- ****************************************************************************
WHEN 'CHK_DUE' THEN  -- 2026-12-01 자주검사 등록 알림: 선택된 라인·생산품의 자주검사 중 한 작업조에 여러 번 하는 항목의 미등록
  --   작업조는 지금 시각으로 정함 (주간 시작 PP161100N.REF01 ~ 야간 시작 PP161102N.REF01 = 주간, 그 밖 = 야간, 자정~주간 시작 전 = 전날 야간)
  --   지금까지 해야 할 횟수: 3회/shift(1) = 작업조를 3등분해 구간이 끝날 때마다 1회 / 1회/1hr(4) = 지난 시간 / 1회/2hr(2) = 지난 시간 ÷ 2
  --   한 횟수: 이 라인(TQMRST.LINECD)에서 작업조 시작 ~ 지금 검사한 횟수 (CHK_DONE 과 같은 기록)
  --   라인·생산품이 없거나 자주검사 리비전이 없으면 빈 결과

  SET _$PRCREVCD = IFNULL((SELECT MSTRPTREV_HEADER.REVCD
                             FROM MSTRPTREV_ITEM
                             INNER JOIN MSTRPTREV_HEADER
                               ON MSTRPTREV_HEADER.REVCD = MSTRPTREV_ITEM.REVCD
                            WHERE MSTRPTREV_ITEM.ITEMID = IFNULL($ITEMID, 0)
                              AND MSTRPTREV_HEADER.STDTP = 'PRCTEST'
                              AND MSTRPTREV_HEADER.USEYN = 'Y'
                            ORDER BY MSTRPTREV_HEADER.REVNUM DESC
                            LIMIT 1), '');

  SET _$DAYSTART   = IFNULL((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161100N' LIMIT 1), '06:00');
  SET _$NIGHTSTART = IFNULL((SELECT COMTYPE.REF01 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N' LIMIT 1), '16:00');
  SET _$NOWHM = DATE_FORMAT(NOW(), '%H:%i');
  SET _$CHKWD = DATE_FORMAT(NOW(), '%Y-%m-%d');

  IF _$NOWHM >= _$DAYSTART AND _$NOWHM < _$NIGHTSTART THEN       -- 주간
    SET _$CHKSHIFT = 'D';
    SET _$PRCSHIFTST = CONCAT(_$CHKWD, ' ', _$DAYSTART, ':00');
    SET _$PRCSHIFTED = CONCAT(_$CHKWD, ' ', _$NIGHTSTART, ':00');
  ELSEIF _$NOWHM >= _$NIGHTSTART THEN                             -- 야간 (오늘 밤)
    SET _$CHKSHIFT = 'N';
    SET _$PRCSHIFTST = CONCAT(_$CHKWD, ' ', _$NIGHTSTART, ':00');
    SET _$PRCSHIFTED = CONCAT(DATE_FORMAT(DATE_ADD(_$CHKWD, INTERVAL 1 DAY), '%Y-%m-%d'), ' ', _$DAYSTART, ':00');
  ELSE                                                            -- 야간 (자정 지나 주간 시작 전 = 전날 야간)
    SET _$CHKSHIFT = 'N';
    SET _$CHKWD = DATE_FORMAT(DATE_SUB(_$CHKWD, INTERVAL 1 DAY), '%Y-%m-%d');
    SET _$PRCSHIFTST = CONCAT(_$CHKWD, ' ', _$NIGHTSTART, ':00');
    SET _$PRCSHIFTED = CONCAT(DATE_FORMAT(DATE_ADD(_$CHKWD, INTERVAL 1 DAY), '%Y-%m-%d'), ' ', _$DAYSTART, ':00');
  END IF;

  SET _$ELAPSED  = GREATEST(0, TIMESTAMPDIFF(MINUTE, STR_TO_DATE(_$PRCSHIFTST, '%Y-%m-%d %H:%i:%s'), NOW()));
  SET _$SHIFTMIN = GREATEST(1, TIMESTAMPDIFF(MINUTE, STR_TO_DATE(_$PRCSHIFTST, '%Y-%m-%d %H:%i:%s'), STR_TO_DATE(_$PRCSHIFTED, '%Y-%m-%d %H:%i:%s')));

  -- 2026-12-16 3회/shift 구간 (CHK_DONE·TAL2001_R01 LIST_STD 와 같은 기준): 근무시간을 3등분, 앞 두 구간 = 근무시간 ÷ 3 버림, 마지막 = 나머지
  --   지금까지 해야 할 횟수 = 끝난 구간 수 (①② 경계, ②③ 경계, 근무 종료 시각을 지날 때마다 1)
  SET _$NIGHTEND = IFNULL(NULLIF((SELECT COMTYPE.REF02 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N' LIMIT 1), ''), '02:00');
  SET _$SHIFTMIN = GREATEST(60, MOD(IF(_$CHKSHIFT = 'D'
                                      , TIME_TO_SEC(CONCAT(_$NIGHTSTART, ':00')) - TIME_TO_SEC(CONCAT(_$DAYSTART, ':00'))
                                      , TIME_TO_SEC(CONCAT(_$NIGHTEND, ':00')) - TIME_TO_SEC(CONCAT(_$NIGHTSTART, ':00'))) + 86400, 86400) DIV 60);   -- 근무시간 (분)
  SET _$SLOTHRS = GREATEST(1, FLOOR(FLOOR(_$SHIFTMIN / 60) / 3));
  SET _$SLOTB1 = DATE_FORMAT(DATE_ADD(STR_TO_DATE(_$PRCSHIFTST, '%Y-%m-%d %H:%i:%s'), INTERVAL _$SLOTHRS HOUR), '%Y-%m-%d %H:%i:%s');
  SET _$SLOTB2 = DATE_FORMAT(DATE_ADD(STR_TO_DATE(_$PRCSHIFTST, '%Y-%m-%d %H:%i:%s'), INTERVAL _$SLOTHRS * 2 HOUR), '%Y-%m-%d %H:%i:%s');
  SET _$SLOTEND = DATE_FORMAT(DATE_ADD(STR_TO_DATE(_$PRCSHIFTST, '%Y-%m-%d %H:%i:%s'), INTERVAL _$SHIFTMIN MINUTE), '%Y-%m-%d %H:%i:%s');
  SET _$SLOTDUE = (DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s') >= _$SLOTB1)
                + (DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s') >= _$SLOTB2)
                + (DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s') >= _$SLOTEND);

  SELECT
      DUE.STDCD
    , DUE.STDNM
    , DUE.STDPART
    , DUE.PRCDETAIL
    , DUE.STDCYCLENM
    , DUE.DONECNT
    , DUE.NEEDCNT
    , _$CHKWD AS WORKDATE
    , IF(_$CHKSHIFT = 'N', '야간', '주간') AS SHIFTNM
  FROM (
        SELECT
            MSTRPTREV_DETAIL.STDCD
          , MSTRPTREV_DETAIL.STDNM
          , MSTRPTREV_DETAIL.STDPART
          , MSTRPTREV_DETAIL.PRCDETAIL
          , MSTRPTREV_DETAIL.SORTNO
          , COALESCE(NULLIF(GPCD('STDCYCLE', MSTRPTREV_DETAIL.STDCYCLE), ''), MSTRPTREV_DETAIL.STDCYCLE) AS STDCYCLENM
          , CASE MSTRPTREV_DETAIL.STDCYCLE
              WHEN '1' THEN _$SLOTDUE                                     -- 3회/shift (2026-12-16 끝난 구간 수)
              WHEN '4' THEN FLOOR(_$ELAPSED / 60)                         -- 1회/1hr
              WHEN '2' THEN FLOOR(_$ELAPSED / 120)                        -- 1회/2hr
            ELSE 0 END AS NEEDCNT
          -- 2026-12-16 3회/shift(1) 는 끝난 구간 중 검사한 구간 수 (지금 진행 중인 구간의 검사는 세지 않음)
          , (SELECT IF(MSTRPTREV_DETAIL.STDCYCLE = '1'
                     , COUNT(DISTINCT CASE WHEN H.FIXTIME < _$SLOTB1 THEN 1
                                           WHEN H.FIXTIME < _$SLOTB2 AND _$SLOTDUE >= 2 THEN 2
                                           WHEN H.FIXTIME >= _$SLOTB2 AND _$SLOTDUE >= 3 THEN 3 END)
                     , COUNT(*))
               FROM TQMRSTKND K
               INNER JOIN TQMRST H
                 ON H.TQMRSTKEY = K.TQMRSTKEY
              WHERE H.LINECD = $EQMCD
                AND H.FIXTIME >= _$PRCSHIFTST
                AND H.FIXTIME <  _$PRCSHIFTED
                AND K.STDCD = MSTRPTREV_DETAIL.STDCD
                AND K.PRCCD = $PRCCD
                AND K.STDPART = MSTRPTREV_DETAIL.STDPART
                AND K.PRCDETAIL = MSTRPTREV_DETAIL.PRCDETAIL) AS DONECNT
        FROM MSTRPTREV_DETAIL
        WHERE MSTRPTREV_DETAIL.REVCD = _$PRCREVCD
          AND _$PRCREVCD <> ''
          AND IFNULL($EQMCD, '') <> ''
          AND MSTRPTREV_DETAIL.STDCYCLE IN ('1', '4', '2')
       ) AS DUE
  WHERE DUE.DONECNT < DUE.NEEDCNT
  ORDER BY DUE.SORTNO, DUE.STDCD;

-- ****************************************************************************
WHEN 'REG_RST' THEN  -- 2026-12-01 실적등록 (작업지시·작업이력·생산실적·자재출고·실적로트 입고, 한 작업조에 여러 번)
  --   작업완료된 작업조·다른 품목은 IO_PRDRST 에서 막음

  -- 2026-12-21 라인 작업자가 없으면 로그인한 사원(개인 아이디)을 작업자로 자동 등록 (실적 발행 때 작업자 재선택 안 해도 됨)
  IF NOT EXISTS (SELECT 1 FROM PRDLINEEMP
                  WHERE PRDLINEEMP.LINECD = $LINECD AND PRDLINEEMP.PRCCD = $PRCCD AND PRDLINEEMP.EQMCD = $EQMCD)
     AND EXISTS (SELECT 1 FROM MSTEMP WHERE MSTEMP.EMPCD = CALLEMP()) THEN
    INSERT INTO PRDLINEEMP (LINECD, PRCCD, EQMCD, EMPCD, RTIME, REMP, RPRG)
    VALUES ($LINECD, $PRCCD, $EQMCD, CALLEMP(), CALLTIME(), CALLEMP(), CALLPRG());
  END IF;

  CALL IO_PRDRST($LINECD, $PRCCD, $EQMCD, $ITEMID, $DNTP
                , $WORKSDAY, $WORKSTIME, $WORKEDAY, $WORKETIME
                , $LOTKEY_LIST, $USEQTY_LIST);

-- ****************************************************************************
WHEN 'WORK_DONE' THEN  -- 2026-12-01 작업완료 (CHK_DONE 확인 뒤 호출): 작업지시 END + ERP 작업지시 U, 라인 정보 정리

  IF $LINECD = '' OR $PRCCD = '' OR $EQMCD = '' THEN
    CALL COMERR('생산작업장, 생산공정, 생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-02 작업조의 진행 중(ING) 작업지시 (작업지시 = 작업조 + 품목, 생산품이 바뀌면 이전 품목을 작업완료)
  SET _$DONEINSKEY = (SELECT PRDINS.PRDINSKEY FROM PRDINS
                       WHERE PRDINS.LINECD = $LINECD   -- 2026-12-02 작업조에 작업장·공정 추가
                         AND PRDINS.PRCCD = $PRCCD
                         AND PRDINS.EQMCD = $EQMCD
                         AND PRDINS.INSDATE = $WORKSDAY
                         AND PRDINS.DNTP = IF($DNTP = 'PP161102N', 'NIGHT', 'DAY')
                         AND PRDINS.WORKSTT <> 'END'
                       ORDER BY PRDINS.PRDINSKEY DESC LIMIT 1);

  IF IFNULL(_$DONEINSKEY, '') = '' THEN
    CALL COMERR('진행 중인 작업이 없습니다. 실적등록 후 작업완료하세요. (이미 작업완료했을 수 있습니다)');
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT 1 FROM PRDLINEBAD
              WHERE PRDLINEBAD.LINECD = $LINECD AND PRDLINEBAD.PRCCD = $PRCCD AND PRDLINEBAD.EQMCD = $EQMCD) THEN
    CALL COMERR('실적에 반영되지 않은 불량이 있습니다. 실적등록을 먼저 하세요.');
    LEAVE PROC;
  END IF;

  -- 작업지시 완료 (완료 이력: WORKSTT END, INSETIME 완료시각, MEMP·MTIME 완료자·시각)
  UPDATE PRDINS
     SET PRDINS.WORKSTT = 'END'
       , PRDINS.INSETIME = CALLTIME()
       , PRDINS.MTIME = CALLTIME()
       , PRDINS.MEMP = CALLEMP()
       , PRDINS.MPRG = CALLPRG()
   WHERE PRDINS.PRDINSKEY = _$DONEINSKEY;

  CALL IO_ERP_INTERFACE('PRDINS', _$DONEINSKEY, 'U');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  -- 라인 정보 정리 (남은 투입로트는 라인 목록에서만 비움, 재고는 그대로. 진행 중 비가동은 그대로)
  DELETE FROM PRDLINESCAN WHERE PRDLINESCAN.LINECD = $LINECD AND PRDLINESCAN.PRCCD = $PRCCD AND PRDLINESCAN.EQMCD = $EQMCD;
  DELETE FROM PRDLINEITEM WHERE PRDLINEITEM.LINECD = $LINECD AND PRDLINEITEM.PRCCD = $PRCCD AND PRDLINEITEM.EQMCD = $EQMCD;
  DELETE FROM PRDLINEEMP WHERE PRDLINEEMP.LINECD = $LINECD AND PRDLINEEMP.PRCCD = $PRCCD AND PRDLINEEMP.EQMCD = $EQMCD;

-- ****************************************************************************
WHEN 'SAVE_LINEBAD' THEN  -- 라인 불량정보 저장 (같은 불량코드·불량상세면 수량 합산)

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $BADCD = '' THEN
    CALL COMERR('불량코드를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($BADQTY, 0) <= 0 THEN
    CALL COMERR('불량수량을 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-28 불량내용(PRDLINEBAD.REMARK VARCHAR 1000) 길이 확인
  IF CHAR_LENGTH(IFNULL($REMARK, '')) > 1000 THEN
    CALL COMERR('불량내용은 1000자까지 입력할 수 있습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-11-27 불량상세: 검사항목이 연결된 불량코드(MSTBAD_STD, 외경·내경 같은 치수 불량)는
  --   생산품의 자주검사 기준 줄(DC_COMBO 'BADDETAIL' 목록)에서 고른 값만 저장. 연결이 없는 불량코드는 불량상세 없이 저장
  --   목록 글자 식(검사항목명 + 세부공정명 + 세부항목 + (판정기준), 2026-12-16)은 DC_COMBO 'BADDETAIL' 과 같게 유지할 것
  IF EXISTS (SELECT 1 FROM MSTBAD_STD WHERE MSTBAD_STD.BADCD = $BADCD) THEN

    IF IFNULL($ITEMID, 0) = 0 THEN
      CALL COMERR('투입 바코드를 먼저 스캔하세요.\n(이 불량의 불량상세는 생산품의 자주검사 기준에서 고릅니다)');
      LEAVE PROC;
    END IF;

    SET _$PRCREVCD = IFNULL((SELECT MSTRPTREV_HEADER.REVCD
                               FROM MSTRPTREV_ITEM
                               INNER JOIN MSTRPTREV_HEADER
                                 ON MSTRPTREV_HEADER.REVCD = MSTRPTREV_ITEM.REVCD
                              WHERE MSTRPTREV_ITEM.ITEMID = $ITEMID
                                AND MSTRPTREV_HEADER.STDTP = 'PRCTEST'
                                AND MSTRPTREV_HEADER.USEYN = 'Y'
                              ORDER BY MSTRPTREV_HEADER.REVNUM DESC
                              LIMIT 1), '');

    IF NOT EXISTS (SELECT 1
                     FROM MSTRPTREV_DETAIL
                     INNER JOIN MSTBAD_STD
                             ON MSTBAD_STD.BADCD = $BADCD
                            AND MSTBAD_STD.STDCD = MSTRPTREV_DETAIL.STDCD
                    WHERE MSTRPTREV_DETAIL.REVCD = _$PRCREVCD) THEN
      CALL COMERR('생산품의 자주검사 기준에 이 불량의 검사항목이 없습니다.\n자주검사 기준을 먼저 등록하세요.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT 1
                     FROM MSTRPTREV_DETAIL
                     INNER JOIN MSTBAD_STD
                             ON MSTBAD_STD.BADCD = $BADCD
                            AND MSTBAD_STD.STDCD = MSTRPTREV_DETAIL.STDCD
                    WHERE MSTRPTREV_DETAIL.REVCD = _$PRCREVCD
                      -- 2026-12-16 글자 = 검사항목명 + 세부공정명 + 세부항목 + (판정기준) (DC_COMBO 'BADDETAIL' 과 같게)
                      AND LEFT(CONCAT(MSTRPTREV_DETAIL.STDNM
                                    , IF(IFNULL(MSTRPTREV_DETAIL.PRCDETAIL, '') <> ''
                                       , CONCAT(' ', COALESCE(NULLIF(GPCD('PRCDETAIL', MSTRPTREV_DETAIL.PRCDETAIL), ''), MSTRPTREV_DETAIL.PRCDETAIL)), '')
                                    , IF(MSTRPTREV_DETAIL.STDPART <> '', CONCAT(' ', MSTRPTREV_DETAIL.STDPART), '')
                                    , IF(TRIM(IFNULL(MSTRPTREV_DETAIL.STDJUDGE, '')) <> ''
                                       , CONCAT(' (', TRIM(REPLACE(REPLACE(MSTRPTREV_DETAIL.STDJUDGE, '\r', ''), '\n', ' ')), ')'), '')), 100)
                          = IFNULL($BADDETAIL, '')) THEN
      CALL COMERR('불량상세를 선택하세요.');
      LEAVE PROC;
    END IF;
  END IF;

  -- 2026-12-21 라인 작업자가 없으면 로그인한 사원(개인 아이디)을 작업자로 자동 등록
  IF NOT EXISTS (SELECT 1 FROM PRDLINEEMP
                  WHERE PRDLINEEMP.LINECD = $LINECD AND PRDLINEEMP.PRCCD = $PRCCD AND PRDLINEEMP.EQMCD = $EQMCD)
     AND EXISTS (SELECT 1 FROM MSTEMP WHERE MSTEMP.EMPCD = CALLEMP()) THEN
    INSERT INTO PRDLINEEMP (LINECD, PRCCD, EQMCD, EMPCD, RTIME, REMP, RPRG)
    VALUES ($LINECD, $PRCCD, $EQMCD, CALLEMP(), CALLTIME(), CALLEMP(), CALLPRG());
  END IF;

  -- 라인 작업자 중 사원코드가 가장 작은 사람 (IO_PRDRST 의 PRDWORK.EMPCD 와 같은 기준)
  SELECT MIN(PRDLINEEMP.EMPCD) INTO _$EMPCD
    FROM PRDLINEEMP
    WHERE PRDLINEEMP.LINECD = $LINECD
      AND PRDLINEEMP.PRCCD = $PRCCD
      AND PRDLINEEMP.EQMCD = $EQMCD;

  IF IFNULL(_$EMPCD, '') = '' THEN
    CALL COMERR('작업자를 선택하세요.');
    LEAVE PROC;
  END IF;

  INSERT INTO PRDLINEBAD (
      LINECD
    , PRCCD
    , EQMCD
    , BADCD
    , BADDETAIL
    , BADQTY
    , EMPCD
    , REMARK
    , RTIME, REMP, RPRG)
  VALUES (
      $LINECD
    , $PRCCD
    , $EQMCD
    , $BADCD
    , $BADDETAIL
    , $BADQTY
    , _$EMPCD
    , IFNULL($REMARK, '')
    , CALLTIME(), CALLEMP(), CALLPRG()
  )
  ON DUPLICATE KEY UPDATE
      BADQTY = PRDLINEBAD.BADQTY + $BADQTY
    , REMARK = IF(IFNULL($REMARK, '') = '', PRDLINEBAD.REMARK, $REMARK)   -- 2026-12-28 화면이 앞 등록 내용을 불러와 이어 쓴 전체 내용 (비어 있으면 기존 유지)
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG();

  -- 화면 불량 탭·불량수량 갱신용 (LIST_INPUT 3, 4번과 같음)
  SELECT
      PRDLINEBAD.RTIME AS BADTIME
    , IFNULL(MSTBAD.BADNM, '') AS BADNM
    , PRDLINEBAD.BADDETAIL
    , PRDLINEBAD.BADQTY
    , GPCD('QM210', MSTBAD.BADTP1) AS BADTP1NM
    , GPCD('QM220', MSTBAD.BADTP2) AS BADTP2NM
    , PRDLINEBAD.BADCD
    , PRDLINEBAD.REMARK
  FROM PRDLINEBAD
  LEFT JOIN MSTBAD
    ON MSTBAD.BADCD = PRDLINEBAD.BADCD
  WHERE PRDLINEBAD.LINECD = $LINECD
    AND PRDLINEBAD.PRCCD = $PRCCD
    AND PRDLINEBAD.EQMCD = $EQMCD
  ORDER BY PRDLINEBAD.RTIME
  ;

  SELECT IFNULL(SUM(PRDLINEBAD.BADQTY), 0) AS BADQTY
  FROM PRDLINEBAD
  WHERE PRDLINEBAD.LINECD = $LINECD
    AND PRDLINEBAD.PRCCD = $PRCCD
    AND PRDLINEBAD.EQMCD = $EQMCD
  ;

-- ****************************************************************************
WHEN 'DEL_LINEBAD' THEN  -- 라인 불량정보 삭제

  IF $LINECD = '' OR $PRCCD = '' OR $EQMCD = '' THEN
    CALL COMERR('생산작업장, 생산공정, 생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $BADCD = '' THEN
    CALL COMERR('삭제할 불량을 선택하세요.');
    LEAVE PROC;
  END IF;

  DELETE
    FROM PRDLINEBAD
    WHERE PRDLINEBAD.LINECD = $LINECD
      AND PRDLINEBAD.PRCCD = $PRCCD
      AND PRDLINEBAD.EQMCD = $EQMCD
      AND PRDLINEBAD.BADCD = $BADCD
      AND PRDLINEBAD.BADDETAIL = $BADDETAIL;

  -- 화면 불량 탭·불량수량 갱신용 (LIST_INPUT 3, 4번과 같음)
  SELECT
      PRDLINEBAD.RTIME AS BADTIME
    , IFNULL(MSTBAD.BADNM, '') AS BADNM
    , PRDLINEBAD.BADDETAIL
    , PRDLINEBAD.BADQTY
    , GPCD('QM210', MSTBAD.BADTP1) AS BADTP1NM
    , GPCD('QM220', MSTBAD.BADTP2) AS BADTP2NM
    , PRDLINEBAD.BADCD
    , PRDLINEBAD.REMARK
  FROM PRDLINEBAD
  LEFT JOIN MSTBAD
    ON MSTBAD.BADCD = PRDLINEBAD.BADCD
  WHERE PRDLINEBAD.LINECD = $LINECD
    AND PRDLINEBAD.PRCCD = $PRCCD
    AND PRDLINEBAD.EQMCD = $EQMCD
  ORDER BY PRDLINEBAD.RTIME
  ;

  SELECT IFNULL(SUM(PRDLINEBAD.BADQTY), 0) AS BADQTY
  FROM PRDLINEBAD
  WHERE PRDLINEBAD.LINECD = $LINECD
    AND PRDLINEBAD.PRCCD = $PRCCD
    AND PRDLINEBAD.EQMCD = $EQMCD
  ;

-- ****************************************************************************
-- 비가동 (TML2040_R01 참고, 설비 대신 라인 기준. 작업키·실적키는 작업완료 전이라 빈값)
-- ****************************************************************************
WHEN 'CHK_NON' THEN  -- 라인에 진행 중(종료 안 된) 비가동 확인

  IF EXISTS (SELECT PRDRSTNON.PRDNONKEY
               FROM PRDRSTNON
               WHERE PRDRSTNON.EQMCD = $EQMCD
                 AND PRDRSTNON.NONETIME = ''
                 AND PRDRSTNON.PRDWORKKEY = '') THEN
    SELECT
        'Y' AS CHK
      , PRDRSTNON.NONSTIME
      , IFNULL(MSTNON.NONGROUPCD1, '') AS NONTP -- 유형은 저장하지 않고 MSTNON(LINECD, NONCD)에서 가져옴
      , PRDRSTNON.NONCD
      , PRDRSTNON.REMARK
    FROM PRDRSTNON
    LEFT JOIN MSTNON ON MSTNON.LINECD = PRDRSTNON.LINECD AND MSTNON.NONCD = PRDRSTNON.NONCD
    WHERE PRDRSTNON.EQMCD = $EQMCD
      AND PRDRSTNON.NONETIME = ''
      AND PRDRSTNON.PRDWORKKEY = ''
    ORDER BY PRDRSTNON.NONSTIME DESC
    LIMIT 1;
  ELSE
    SELECT 'N' AS CHK;
  END IF;

-- ****************************************************************************
WHEN 'LIST_NON' THEN  -- 라인 비가동 목록 (비가동 시작·종료 후 비가동 탭 갱신, LIST_INPUT 5번과 같음)

  -- 2026-11-24 작업일: 자정 이후 야간(00:00 ~ 야간 종료시간 PP161102N.REF02)이면 어제, 아니면 오늘 (LIST_INPUT 계획일자와 같음)
  SET _$NIGHTEND = (SELECT COMTYPE.REF02 FROM COMTYPE WHERE COMTYPE.GPCD = 'PP161' AND COMTYPE.TPCD = 'PP161102N');
  IF SUBSTRING(CALLTIME(), 12, 5) < _$NIGHTEND THEN
    SET _$PDATE = DATE_FORMAT(DATE_SUB(GETDATE(), INTERVAL 1 DAY), '%Y-%m-%d');
  ELSE
    SET _$PDATE = GETDATE();
  END IF;

  SELECT
      IFNULL(GPCD('PP409', MSTNON.NONGROUPCD1), '') AS NONTPNM
    , IFNULL(MSTNON.NONNM, '') AS NONNM
    , PRDRSTNON.NONSTIME
    , PRDRSTNON.NONETIME
    , IF(PRDRSTNON.NONETIME = '', NULL, TIMESTAMPDIFF(MINUTE, PRDRSTNON.NONSTIME, PRDRSTNON.NONETIME)) AS NONMIN
  FROM PRDRSTNON
  LEFT JOIN MSTNON
    ON MSTNON.LINECD = PRDRSTNON.LINECD
   AND MSTNON.NONCD = PRDRSTNON.NONCD
  WHERE PRDRSTNON.EQMCD = $EQMCD
    AND PRDRSTNON.PRDWORKKEY = ''
    AND (PRDRSTNON.NONETIME = ''
         OR (PRDRSTNON.NONSTIME >= CONCAT(_$PDATE, ' ', _$NIGHTEND)
             AND PRDRSTNON.NONSTIME < CONCAT(DATE_FORMAT(DATE_ADD(_$PDATE, INTERVAL 1 DAY), '%Y-%m-%d'), ' ', _$NIGHTEND)))
  ORDER BY PRDRSTNON.NONSTIME
  ;

-- ****************************************************************************
WHEN 'LIST_NONTP' THEN  -- 비가동 유형 (작업장 기준)

  SELECT MSTNON.NONGROUPCD1 AS NONTP, NON_HEAD.TPNM AS TPNM
    FROM MSTNON
    INNER JOIN (
      SELECT TPCD, TPNM
        FROM COMTYPE
        WHERE GPCD = 'PP409'
      ) AS NON_HEAD ON MSTNON.NONGROUPCD1 = NON_HEAD.TPCD
    WHERE MSTNON.LINECD = $LINECD
      AND MSTNON.FACTORYCD = '07' -- 2공장
      AND MSTNON.USEYN = 'Y'
    GROUP BY MSTNON.NONGROUPCD1;

-- ****************************************************************************
WHEN 'LIST_MSTNON' THEN  -- 비가동 코드 (유형·작업장 기준)

  SELECT MSTNON.NONCD, MSTNON.NONNM
    FROM MSTNON
    WHERE MSTNON.NONGROUPCD1 = $NONTP
      AND MSTNON.LINECD = $LINECD;

-- ****************************************************************************
WHEN 'START_NON' THEN  -- 비가동 시작 (비가동코드는 종료 때 골라도 됨)

  IF $LINECD = '' OR $PRCCD = '' OR $EQMCD = '' THEN
    CALL COMERR('생산작업장, 생산공정, 생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $NONSTIME = '' THEN
    CALL COMERR('비가동 시작시간을 입력하세요.');
    LEAVE PROC;
  END IF;

  IF EXISTS (SELECT PRDRSTNON.PRDNONKEY
               FROM PRDRSTNON
               WHERE PRDRSTNON.EQMCD = $EQMCD
                 AND PRDRSTNON.NONETIME = ''
                 AND PRDRSTNON.PRDWORKKEY = '') THEN
    CALL COMERR('이미 진행 중인 비가동이 있습니다. 종료 후 시작하세요.');
    LEAVE PROC;
  END IF;

  SET _$PRDNONKEY = GETKEY('PRDRSTNON'); -- TML2040 과 같은 키 (중복 방지)

  INSERT INTO PRDRSTNON (
      PRDNONKEY
    , PRDWORKKEY
    , PRDRSTKEY
    , LINECD
    , EQMCD
    , NONCD
    , NONSTIME
    , NONETIME
    , AUTOYN
    , REMARK
    , RTIME, REMP, RPRG)
  VALUES (
      _$PRDNONKEY
    , ''
    , ''
    , $LINECD
    , $EQMCD
    , $NONCD
    , $NONSTIME
    , ''
    , 'N'
    , $REMARK
    , CALLTIME(), CALLEMP(), CALLPRG()
  );

-- ****************************************************************************
WHEN 'END_NON' THEN  -- 비가동 종료 (설비수리 EQMREP 연동은 하지 않음, 시작 때 비운 코드는 여기서 받음)

  IF $EQMCD = '' THEN
    CALL COMERR('생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $NONETIME = '' THEN
    CALL COMERR('비가동 종료시간을 입력하세요.');
    LEAVE PROC;
  END IF;

  -- SELECT INTO 는 행이 없으면 NOT FOUND 로 COMCALLC 가 롤백하므로 SET = (SELECT) 사용
  SET _$PRDNONKEY = (SELECT PRDRSTNON.PRDNONKEY
                       FROM PRDRSTNON
                       WHERE PRDRSTNON.EQMCD = $EQMCD
                         AND PRDRSTNON.NONETIME = ''
                         AND PRDRSTNON.PRDWORKKEY = ''
                       ORDER BY PRDRSTNON.NONSTIME DESC
                       LIMIT 1);

  IF IFNULL(_$PRDNONKEY, '') = '' THEN
    CALL COMERR('진행 중인 비가동이 없습니다.');
    LEAVE PROC;
  END IF;

--   IF (SELECT PRDRSTNON.AUTOYN FROM PRDRSTNON WHERE PRDRSTNON.PRDNONKEY = _$PRDNONKEY) = 'Y' THEN
--     CALL COMERR('자동생성 비가동은 수동처리 불가');
--     LEAVE PROC;
--   END IF;

  IF $NONETIME <= (SELECT PRDRSTNON.NONSTIME FROM PRDRSTNON WHERE PRDRSTNON.PRDNONKEY = _$PRDNONKEY) THEN
    CALL COMERR('비가동 종료시간이 시작시간보다 늦어야 합니다.');
    LEAVE PROC;
  END IF;

  -- 종료 때 고른 코드가 없으면 시작 때 저장된 코드를 쓰고, 둘 다 없으면 막음
  IF $NONCD = '' AND (SELECT PRDRSTNON.NONCD FROM PRDRSTNON WHERE PRDRSTNON.PRDNONKEY = _$PRDNONKEY) = '' THEN
    CALL COMERR('비가동코드를 선택하세요.');
    LEAVE PROC;
  END IF;

  UPDATE PRDRSTNON
  SET NONETIME = $NONETIME
    , NONCD = IF($NONCD = '', PRDRSTNON.NONCD, $NONCD)
    , REMARK = $REMARK
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG()
  WHERE PRDRSTNON.PRDNONKEY = _$PRDNONKEY;

  -- ERP 인터페이스 (비가동 종료 : I)
  CALL IO_ERP_INTERFACE('PRDRSTNON', _$PRDNONKEY, 'I');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

-- ****************************************************************************
-- 설비 일상점검 (TAL0001_R05 참고, 설비는 선택한 라인에 매칭된 설비 MSTEQM_MATCH)
-- ****************************************************************************
WHEN 'LIST_FANO' THEN  -- 라인 설비 목록

  IF $LINECD = '' OR $PRCCD = '' OR $EQMCD = '' THEN
    CALL COMERR('생산작업장, 생산공정, 생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      MSTEQM.FANO
    , MSTEQM.EQMNM
    -- 2026-12-07 설비 버튼 글자 라인명 / 설비중분류명 / 설비명, 일상점검 팝업 점검라인
    , IFNULL(MSTLINE_EQM.EQMNM, '') AS LINENM
    , COALESCE(NULLIF(GPCD('FM114', MSTEQM.EQMGROUP2), ''), IFNULL(MSTEQM.EQMGROUP2, '')) AS EQMGROUP2NM   -- 설비중분류
  FROM MSTEQM_MATCH
  INNER JOIN MSTEQM
    ON MSTEQM.FANO = MSTEQM_MATCH.FANO
  LEFT JOIN MSTLINE_EQM
    ON MSTLINE_EQM.EQMCD = MSTEQM_MATCH.EQMCD
  WHERE MSTEQM_MATCH.EQMCD = $EQMCD
    AND MSTEQM.FACTORYCD = '07' -- 2공장
    AND MSTEQM.USEYN = 'Y'
  ORDER BY MSTEQM_MATCH.SEQ, MSTEQM.FANO
  ;

-- ****************************************************************************
WHEN 'LIST_MOVE' THEN  -- 공정이동표 발행: 작업장·공정의 생산일자(작업일 PRDWORK.WORKDATE) 기간 실적로트 (양품·불량 현재고 포함)
  -- 생산일자는 작업시작일 기준이라 자정 넘어 등록한 야간 실적도 작업일로 잡힘 (RSTTIME 은 등록 시각)
  -- 양품재고 = 실적 입고창고(PRDRST.WARECD), 불량재고 = 불량창고(제품 04S230_N, 반제품 04S130_N) 의 같은 로트 현재고 (IO_PRDRST 와 같음)
  -- 실적 조회($ALLYN = 'Y')가 아니면 양품·불량 현재고가 하나라도 있는 로트만

  IF $LINECD = '' THEN
    CALL COMERR('생산작업장을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $PRCCD = '' THEN
    CALL COMERR('생산공정을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $SDATE = '' OR $EDATE = '' THEN
    CALL COMERR('생산일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      IFNULL(MSTEMP.EMPNM, PRDRST.EMPCD) AS EMPNM
    , PRDWORK.WORKDATE
    , CASE PRDINS.DNTP WHEN 'DAY' THEN '주간' WHEN 'NIGHT' THEN '야간' ELSE '' END AS DNTPNM  -- 작업지시 주야구분 (IO_PRDRST 가 DAY/NIGHT 로 저장)
    , PRDRSTLOT.LOTKEY
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , MSTITEM.ITEMCD
    , '' AS HEATNO       -- 아직 빈값 (PRINT_MOVE 와 같음)
    , PRDRSTLOT.LOTQTY AS GOODQTY
    , PRDRSTLOT.BADQTY
    , IFNULL(COMLOT1.LOTQTY, 0) AS GOODSTOCKQTY
    , IFNULL(COMLOT2.LOTQTY, 0) AS BADSTOCKQTY
    , PRDRST.PRDRSTKEY
    , PRDRSTLOT.LABELKEY -- 라벨번호 (소라벨)
  FROM PRDRST
  INNER JOIN PRDRSTLOT
    ON PRDRSTLOT.PRDRSTKEY = PRDRST.PRDRSTKEY
  INNER JOIN PRDWORK
    ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
  LEFT JOIN PRDINS
    ON PRDINS.PRDINSKEY = PRDWORK.PRDINSKEY
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = PRDRST.ITEMID
  LEFT JOIN MSTEMP
    ON MSTEMP.EMPCD = PRDRST.EMPCD
  LEFT JOIN COMLOT AS COMLOT1  -- 양품 현재고
    ON COMLOT1.LOTKEY = PRDRSTLOT.LOTKEY
   AND COMLOT1.WARECD = PRDRST.WARECD
  LEFT JOIN COMLOT AS COMLOT2  -- 불량 현재고
    ON COMLOT2.LOTKEY = PRDRSTLOT.LOTKEY
   AND COMLOT2.WARECD = IF(MSTITEM.ITEMCG = 'DM100100', '04S230_N', '04S130_N')
  WHERE PRDRST.LINECD = $LINECD
    AND PRDRST.PRCCD = $PRCCD
    AND PRDWORK.WORKDATE BETWEEN $SDATE AND $EDATE
    AND ($ALLYN = 'Y' OR IFNULL(COMLOT1.LOTQTY, 0) > 0 OR IFNULL(COMLOT2.LOTQTY, 0) > 0)
  ORDER BY PRDWORK.WORKDATE DESC, PRDRST.RSTTIME DESC, PRDRSTLOT.LOTKEY DESC
  ;

-- ****************************************************************************
WHEN 'PRINT_LABEL' THEN  -- 소라벨(해외 수출) 출력 데이터: 실적로트 1건
  -- 양식: 이 품목의 매출처 단가(MSTITEM_SDV, 거래종료 제외)에 MAGNA(9054740899)가 있으면 MAGNA 라벨(TMLPRINT.PRD_2),  (2026-11-23 당월 수주 SALODR → MSTITEM_SDV)
  --       아니고 품목 PARTNO·INITCD 가 둘 다 있으면 일반 라벨(TMLPRINT.PRD_3), 둘 다 아니면 오류
  -- 일반 라벨인데 라벨번호가 없으면(라벨번호 생기기 전 실적) 여기서 채번해 저장
  -- 결과: LABELTP(MAGNA/NORMAL), PARTNO, ITEMNM, CUSTADDR, LOTKEY, LOTQTY(양품수량), PRDRSTKEY, PRDDATE(작업일), LABELKEY

  IF $LOTKEY = '' THEN
    CALL COMERR('실적로트번호가 없습니다.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT PRDRSTLOT.LOTKEY FROM PRDRSTLOT WHERE PRDRSTLOT.LOTKEY = $LOTKEY) THEN
    CALL COMERR(CONCAT('실적로트가 없습니다.', '\n- 로트번호: ', $LOTKEY));
    LEAVE PROC;
  END IF;

  SET _$ITEMID = (SELECT PRDRST.ITEMID
                    FROM PRDRSTLOT
                    INNER JOIN PRDRST
                      ON PRDRST.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
                    WHERE PRDRSTLOT.LOTKEY = $LOTKEY
                    LIMIT 1);

  IF EXISTS (SELECT MSTITEM_SDV.ITEMID
               FROM MSTITEM_SDV
               WHERE MSTITEM_SDV.ITEMID = _$ITEMID
                 AND MSTITEM_SDV.CUSTCD = '9054740899'  -- MAGNA
                 AND IFNULL(MSTITEM_SDV.ENDYN, '') <> 'Y') THEN
    SET _$LABELTP = 'MAGNA';
  ELSEIF EXISTS (SELECT MSTITEM.ITEMID
                   FROM MSTITEM
                   WHERE MSTITEM.ITEMID = _$ITEMID
                     AND IFNULL(MSTITEM.PARTNO, '') <> ''
                     AND IFNULL(MSTITEM.INITCD, '') <> '') THEN
    SET _$LABELTP = 'NORMAL';
  ELSE
    CALL COMERR(CONCAT('소라벨 출력 대상 품목이 아닙니다.'
                      , '\n(매출처 단가에 MAGNA 가 없고, 품목의 PART NO·INITIAL 이 없습니다.)'
                      , '\n- 품목코드: ', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID)
                      , '\n- 로트번호: ', $LOTKEY
                      )
               );
    LEAVE PROC;
  END IF;

  -- 일반 라벨인데 라벨번호가 없으면 생산일자(작업일) 기준으로 채번
  IF _$LABELTP = 'NORMAL'
     AND (SELECT PRDRSTLOT.LABELKEY FROM PRDRSTLOT WHERE PRDRSTLOT.LOTKEY = $LOTKEY LIMIT 1) = '' THEN
    SET _$LABELKEY = (SELECT GETLABELKEY(PRDWORK.WORKDATE, MSTITEM.INITCD)
                        FROM PRDRSTLOT
                        INNER JOIN PRDRST
                          ON PRDRST.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
                        INNER JOIN PRDWORK
                          ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
                        INNER JOIN MSTITEM
                          ON MSTITEM.ITEMID = PRDRST.ITEMID
                        WHERE PRDRSTLOT.LOTKEY = $LOTKEY
                        LIMIT 1);

    IF IFNULL(_$LABELKEY, '') = '' THEN
      CALL COMERR(CONCAT('라벨번호를 만들지 못했습니다. 생산일자를 확인하세요.', '\n- 로트번호: ', $LOTKEY));
      LEAVE PROC;
    END IF;

    UPDATE PRDRSTLOT
    SET LABELKEY = _$LABELKEY
      , MTIME = CALLTIME()
      , MEMP = CALLEMP()
      , MPRG = CALLPRG()
    WHERE PRDRSTLOT.LOTKEY = $LOTKEY
      AND PRDRSTLOT.LABELKEY = '';
  END IF;

  SELECT
      _$LABELTP AS LABELTP
    , IFNULL(MSTITEM.PARTNO, '') AS PARTNO
    , MSTITEM.ITEMNM
    , IFNULL((SELECT MSTCUST.CUSTADDR2_EN  -- 매출처 단가(MSTITEM_SDV) 거래처 영문주소, 비면 빈칸 (2026-12-04 사용자 지시: CUSTADDR2 로 대신하지 않음), 거래종료 제외·기본업체 우선·최근 적용
                FROM MSTITEM_SDV
                INNER JOIN MSTCUST
                  ON MSTCUST.CUSTCD = MSTITEM_SDV.CUSTCD
                WHERE MSTITEM_SDV.ITEMID = PRDRST.ITEMID
                  AND IFNULL(MSTITEM_SDV.ENDYN, '') <> 'Y'
                ORDER BY IF(MSTITEM_SDV.MAINYN = 'Y', 0, 1), MSTITEM_SDV.SDT DESC
                LIMIT 1), '') AS CUSTADDR
    , PRDRSTLOT.LOTKEY
    , FORMAT(PRDRSTLOT.LOTQTY, 0) AS LOTQTY
    , PRDRSTLOT.PRDRSTKEY
    , PRDWORK.WORKDATE AS PRDDATE
    , PRDRSTLOT.LABELKEY
  FROM PRDRSTLOT
  INNER JOIN PRDRST
    ON PRDRST.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
  INNER JOIN PRDWORK
    ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = PRDRST.ITEMID
  WHERE PRDRSTLOT.LOTKEY = $LOTKEY
  LIMIT 1
  ;

-- ****************************************************************************
WHEN 'LIST_REMAIN' THEN  -- 공정이동표 잔량발행: 실적로트가 사용한 자재로트 중 현재고가 남은 것

  IF $LOTKEY = '' THEN
    CALL COMERR('실적로트번호가 없습니다.');
    LEAVE PROC;
  END IF;

  SELECT
      PRDRSTUSE.USELOTKEY AS LOTKEY
    , MAX(COMLOT.LOTQTY) AS LOTQTY
  FROM PRDRSTLOT
  INNER JOIN PRDRSTUSE
    ON PRDRSTUSE.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
  INNER JOIN COMLOT
    ON COMLOT.LOTKEY = PRDRSTUSE.USELOTKEY
   AND COMLOT.WARECD = PRDRSTUSE.USEWARECD
  WHERE PRDRSTLOT.LOTKEY = $LOTKEY
    AND COMLOT.LOTQTY > 0
  GROUP BY PRDRSTUSE.USELOTKEY
  ORDER BY PRDRSTUSE.USELOTKEY
  ;

-- ****************************************************************************
-- 공정이동표 (작업완료 후 양품로트·불량로트 각 1장, 양식 TMLPRINT.PRD_1)
--   $PRINTTP = 'REMAIN' 이면 자재투입창고(04S111_N)·재공품창고(04S131_N, 반제품) 자재로트의 현재고로 출력 (공정이동표 발행 팝업의 잔량발행)
-- ****************************************************************************
WHEN 'LIST_MOVE_BAD' THEN  -- 2026-12-02 실적로트의 불량유형(불량코드)별 불량수량 (불량 공정이동표를 유형별로 한 장씩)
  --   불량유형 = 불량명-중분류명. 불량상세가 달라도 같은 불량코드면 한 줄
  SELECT
      PRDRSTBAD.BADCD
    , CONCAT(IFNULL(MSTBAD.BADNM, PRDRSTBAD.BADCD), IFNULL(CONCAT('-', NULLIF(GPCD('QM220', MSTBAD.BADTP2), '')), '')) AS BADTYPENM
    , SUM(PRDRSTBAD.BADQTY) AS BADQTY
  FROM PRDRSTLOT
  INNER JOIN PRDRSTBAD
    ON PRDRSTBAD.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
  LEFT JOIN MSTBAD
    ON MSTBAD.BADCD = PRDRSTBAD.BADCD
  WHERE PRDRSTLOT.LOTKEY = $LOTKEY
  GROUP BY PRDRSTBAD.BADCD, MSTBAD.BADNM, MSTBAD.BADTP2
  HAVING SUM(PRDRSTBAD.BADQTY) > 0
  ORDER BY PRDRSTBAD.BADCD;

-- ****************************************************************************
WHEN 'PRINT_MOVE' THEN  -- 실적로트 공정이동표 (2026-12-02 $PRINTTP = 'BAD' + $BADCD 면 그 불량유형의 불량 공정이동표)

  IF $LOTKEY = '' THEN
    CALL COMERR('실적로트번호가 없습니다.');
    LEAVE PROC;
  END IF;

  IF $PRINTTP = 'REMAIN' THEN
    IF NOT EXISTS (SELECT COMLOT.LOTKEY FROM COMLOT WHERE COMLOT.LOTKEY = $LOTKEY AND COMLOT.WARECD IN ('04S111_N', '04S131_N')) THEN
      CALL COMERR(CONCAT('자재투입창고·재공품창고에 없는 로트번호입니다.', '\n- 로트번호: ', $LOTKEY));
      LEAVE PROC;
    END IF;

    -- 0. 자재로트 품목·현재고 (이 로트를 만든 사내 실적이 있으면 그 생산정보, 없으면 빈값)
    SELECT
        MSTITEM.ITEMCD
      , MSTITEM.ITEMNM
      , MSTITEM.ITEMSPEC
      , '' AS HEATNO
      , '' AS HEATLOTKEY
      , IFNULL(PRDWORK.WORKDATE, IFNULL(COMLOT.PRDDATE, '')) AS PRDDATE
      , IFNULL(MSTEMP.EMPNM, IFNULL(PRDRST.EMPCD, '')) AS EMPNM
      , IFNULL(LEFT(PRDRST.RSTTIME, 16), '') AS RSTTIME
      , COMLOT.LOTKEY
      , IF(MSTITEM.ITEMCG IN ('DM100300', 'DM100200')   -- 2026-12-03 원자재·상품은 거래처명
         , IFNULL(GPCD('CUSTCD', (SELECT C.CUSTCD FROM COMLOT AS C WHERE C.LOTKEY = COMLOT.LOTKEY AND IFNULL(C.CUSTCD, '') <> '' ORDER BY C.CRTTIME LIMIT 1)), '')
         , IFNULL(MSTLINE.LINENM, IFNULL(PRDRST.LINECD, ''))) AS LINENM
      , IFNULL(MSTPRC.PRCNM, '') AS PRCNM
      , IFNULL(MSTLINE_EQM.EQMNM, '') AS EQMNM
      , IFNULL(GPCD('DM150', MSTITEM.ITEMUNIT), '') AS UNITNM
      , FORMAT(COMLOT.LOTQTY, 0) AS GOODQTY
      , '0' AS BADQTY
      , '' AS BADTPNM
      , '' AS BADTYPENM
      , '잔량' AS TITLENOTE   -- 2026-12-03 제목 뒤 괄호 글자: 공 정 이 동 표 (잔량)
      , IFNULL((SELECT MSTEMP.EMPNM FROM MSTEMP WHERE MSTEMP.EMPCD = CALLEMP() LIMIT 1), CALLEMP()) AS PRINTEMPNM
      , CALLTIME() AS PRINTTIME
    FROM COMLOT
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = COMLOT.ITEMID
    LEFT JOIN PRDRST
      ON PRDRST.PRDRSTKEY = (SELECT PRDRSTLOT.PRDRSTKEY FROM PRDRSTLOT WHERE PRDRSTLOT.LOTKEY = COMLOT.LOTKEY LIMIT 1)
    LEFT JOIN PRDWORK
      ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
    LEFT JOIN MSTEMP
      ON MSTEMP.EMPCD = PRDRST.EMPCD
    LEFT JOIN MSTLINE
      ON MSTLINE.LINECD = PRDRST.LINECD
    LEFT JOIN MSTPRC
      ON MSTPRC.PRCCD = IFNULL(PRDRST.PRCCD, COMLOT.PRCCD)
    LEFT JOIN MSTLINE_EQM
      ON MSTLINE_EQM.EQMCD = PRDRST.EQMCD
    WHERE COMLOT.LOTKEY = $LOTKEY
      AND COMLOT.WARECD IN ('04S111_N', '04S131_N')
    ORDER BY COMLOT.LOTQTY DESC
    LIMIT 1
    ;
  ELSE
  -- 0. 생산품·생산정보·생산로트 (양품수량·불량수량, 불량 대분류는 불량코드가 여러 개면 모두)
  SELECT
      MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , '' AS HEATNO       -- 아직 빈값 (2026-11-06 사용자 지시)
    , '' AS HEATLOTKEY
    , IFNULL(PRDWORK.WORKDATE, '') AS PRDDATE
    , IFNULL(MSTEMP.EMPNM, PRDRST.EMPCD) AS EMPNM
    , LEFT(PRDRST.RSTTIME, 16) AS RSTTIME
    , PRDRSTLOT.LOTKEY
    , IFNULL(MSTLINE.LINENM, PRDRST.LINECD) AS LINENM
    , IFNULL(MSTPRC.PRCNM, PRDRST.PRCCD) AS PRCNM
    , IFNULL(MSTLINE_EQM.EQMNM, '') AS EQMNM
    , IFNULL(GPCD('DM150', MSTITEM.ITEMUNIT), '') AS UNITNM
    , FORMAT(PRDRSTLOT.LOTQTY, 0) AS GOODQTY
    -- 2026-12-02 불량유형별 출력($PRINTTP = 'BAD', $BADCD): 그 불량코드의 불량수량·대분류, 불량유형 = 불량명-중분류명
    , IF($PRINTTP = 'BAD' AND IFNULL($BADCD, '') <> ''
       , FORMAT(IFNULL((SELECT SUM(PRDRSTBAD.BADQTY) FROM PRDRSTBAD
                         WHERE PRDRSTBAD.PRDRSTKEY = PRDRST.PRDRSTKEY AND PRDRSTBAD.BADCD = $BADCD), 0), 0)
       , FORMAT(PRDRSTLOT.BADQTY, 0)) AS BADQTY
    , IFNULL((SELECT GROUP_CONCAT(DISTINCT GPCD('QM210', MSTBAD.BADTP1) ORDER BY MSTBAD.BADTP1 SEPARATOR ', ')
                FROM PRDRSTBAD
                INNER JOIN MSTBAD
                  ON MSTBAD.BADCD = PRDRSTBAD.BADCD
                WHERE PRDRSTBAD.PRDRSTKEY = PRDRST.PRDRSTKEY
                  AND ($PRINTTP <> 'BAD' OR IFNULL($BADCD, '') = '' OR PRDRSTBAD.BADCD = $BADCD)), '') AS BADTPNM
    , IF($PRINTTP = 'BAD' AND IFNULL($BADCD, '') <> ''
       , IFNULL((SELECT CONCAT(MSTBAD.BADNM, IFNULL(CONCAT('-', NULLIF(GPCD('QM220', MSTBAD.BADTP2), '')), ''))
                   FROM MSTBAD WHERE MSTBAD.BADCD = $BADCD), $BADCD)
       , '') AS BADTYPENM
    , IFNULL((SELECT MSTEMP.EMPNM FROM MSTEMP WHERE MSTEMP.EMPCD = CALLEMP() LIMIT 1), CALLEMP()) AS PRINTEMPNM
    , CALLTIME() AS PRINTTIME
  FROM PRDRSTLOT
  INNER JOIN PRDRST
    ON PRDRST.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = PRDRST.ITEMID
  LEFT JOIN PRDWORK
    ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
  LEFT JOIN MSTEMP
    ON MSTEMP.EMPCD = PRDRST.EMPCD
  LEFT JOIN MSTLINE
    ON MSTLINE.LINECD = PRDRST.LINECD
  LEFT JOIN MSTPRC
    ON MSTPRC.PRCCD = PRDRST.PRCCD
  LEFT JOIN MSTLINE_EQM
    ON MSTLINE_EQM.EQMCD = PRDRST.EQMCD
  WHERE PRDRSTLOT.LOTKEY = $LOTKEY
  LIMIT 1
  ;
  END IF;

  -- 1. 로트추적: 현공정 생산로트부터 투입로트를 거슬러 원소재까지
  --    사내 실적(PRDRSTLOT → PRDRSTUSE), 외주 실적(OSCRSTLOT → OSCRSTUSE), 둘 다 없으면 원소재
  --    투입로트가 여러 개면 모두 표시 (같은 단계 안은 로트번호 순)
  DROP TABLE IF EXISTS TEMP_TRACE;
  CREATE TEMPORARY TABLE TEMP_TRACE (
    SEQ    INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    LVL    INT NOT NULL,
    LOTKEY VARCHAR(100) NOT NULL,
    RSTTP  VARCHAR(1) NOT NULL,     -- P 사내, O 외주, '' 원소재
    RSTKEY VARCHAR(100) NOT NULL
  );

  DROP TABLE IF EXISTS TEMP_CUR;
  CREATE TEMPORARY TABLE TEMP_CUR (
    LOTKEY VARCHAR(100) NOT NULL,
    RSTTP  VARCHAR(1) NOT NULL,
    RSTKEY VARCHAR(100) NOT NULL
  );

  DROP TABLE IF EXISTS TEMP_NEXT;
  CREATE TEMPORARY TABLE TEMP_NEXT (
    LOTKEY VARCHAR(100) NOT NULL
  );

  -- 시작 로트를 만든 실적 (사내 → 외주 → 원소재 순, 잔량발행 자재로트는 원소재일 수 있음)
  INSERT INTO TEMP_CUR (LOTKEY, RSTTP, RSTKEY)
  SELECT
      $LOTKEY
    , IF(STARTLOT.PRDRSTKEY <> '', 'P', IF(STARTLOT.OSCRSTKEY <> '', 'O', ''))
    , IF(STARTLOT.PRDRSTKEY <> '', STARTLOT.PRDRSTKEY, STARTLOT.OSCRSTKEY)
  FROM (SELECT
            IFNULL((SELECT PRDRSTLOT.PRDRSTKEY FROM PRDRSTLOT WHERE PRDRSTLOT.LOTKEY = $LOTKEY LIMIT 1), '') AS PRDRSTKEY
          , IFNULL((SELECT OSCRSTLOT.OSCRSTKEY FROM OSCRSTLOT WHERE OSCRSTLOT.LOTKEY = $LOTKEY LIMIT 1), '') AS OSCRSTKEY
       ) AS STARTLOT;

  SET _$LVL = 0;
  WHILE _$LVL < 30 AND EXISTS (SELECT TEMP_CUR.LOTKEY FROM TEMP_CUR) DO  -- 30단계 넘으면 끊음 (잘못된 순환 방지)
    INSERT INTO TEMP_TRACE (LVL, LOTKEY, RSTTP, RSTKEY)
    SELECT _$LVL, TEMP_CUR.LOTKEY, TEMP_CUR.RSTTP, TEMP_CUR.RSTKEY
    FROM TEMP_CUR
    ORDER BY TEMP_CUR.LOTKEY;

    -- 이번 단계 로트를 만든 실적의 투입로트
    DELETE FROM TEMP_NEXT;

    INSERT INTO TEMP_NEXT (LOTKEY)
    SELECT PRDRSTUSE.USELOTKEY
    FROM PRDRSTUSE
    INNER JOIN TEMP_CUR
      ON TEMP_CUR.RSTTP = 'P'
     AND TEMP_CUR.RSTKEY = PRDRSTUSE.PRDRSTKEY;

    INSERT INTO TEMP_NEXT (LOTKEY)
    SELECT OSCRSTUSE.USELOTKEY
    FROM OSCRSTUSE
    INNER JOIN TEMP_CUR
      ON TEMP_CUR.RSTTP = 'O'
     AND TEMP_CUR.RSTKEY = OSCRSTUSE.OSCRSTKEY;

    -- 다음 단계: 투입로트마다 그 로트를 만든 실적 (사내 → 외주 → 원소재 순으로 찾음)
    DELETE FROM TEMP_CUR;

    INSERT INTO TEMP_CUR (LOTKEY, RSTTP, RSTKEY)
    SELECT
        NEXTLOT.LOTKEY
      , IF(NEXTLOT.PRDRSTKEY <> '', 'P', IF(NEXTLOT.OSCRSTKEY <> '', 'O', ''))
      , IF(NEXTLOT.PRDRSTKEY <> '', NEXTLOT.PRDRSTKEY, NEXTLOT.OSCRSTKEY)
    FROM (SELECT DISTINCT
              TEMP_NEXT.LOTKEY
            , IFNULL((SELECT PRDRSTLOT.PRDRSTKEY FROM PRDRSTLOT WHERE PRDRSTLOT.LOTKEY = TEMP_NEXT.LOTKEY LIMIT 1), '') AS PRDRSTKEY
            , IFNULL((SELECT OSCRSTLOT.OSCRSTKEY FROM OSCRSTLOT WHERE OSCRSTLOT.LOTKEY = TEMP_NEXT.LOTKEY LIMIT 1), '') AS OSCRSTKEY
          FROM TEMP_NEXT) AS NEXTLOT;

    SET _$LVL = _$LVL + 1;
  END WHILE;

  -- 품번, 작업장(사내 = 작업장명, 외주 = 외주처명), 공정(사내 = 실적공정, 외주 = 로트의 공정), 원소재는 품번·로트번호만
  SELECT
      TEMP_TRACE.SEQ AS NO
    , IFNULL(MSTITEM.ITEMCD, '') AS ITEMCD
    , CASE
        WHEN MSTITEM.ITEMCG IN ('DM100300', 'DM100200')   -- 2026-12-03 원자재·상품은 거래처명
          THEN IFNULL(GPCD('CUSTCD', (SELECT C.CUSTCD FROM COMLOT AS C WHERE C.LOTKEY = TEMP_TRACE.LOTKEY AND IFNULL(C.CUSTCD, '') <> '' ORDER BY C.CRTTIME LIMIT 1)), '')
        WHEN TEMP_TRACE.RSTTP = 'P' THEN IFNULL(MSTLINE.LINENM, PRDRST.LINECD)
        WHEN TEMP_TRACE.RSTTP = 'O' THEN IFNULL(MSTCUST.CUSTNM, OSCRST.CUSTCD)
      ELSE '' END AS LINENM
    , IF(TEMP_TRACE.RSTTP = '', '', IFNULL(MSTPRC.PRCNM, '')) AS PRCNM
    , TEMP_TRACE.LOTKEY
  FROM TEMP_TRACE
  LEFT JOIN PRDRST
    ON TEMP_TRACE.RSTTP = 'P'
   AND PRDRST.PRDRSTKEY = TEMP_TRACE.RSTKEY
  LEFT JOIN OSCRST
    ON TEMP_TRACE.RSTTP = 'O'
   AND OSCRST.OSCRSTKEY = TEMP_TRACE.RSTKEY
  LEFT JOIN MSTITEM
    ON MSTITEM.ITEMID = COALESCE(PRDRST.ITEMID, OSCRST.ITEMID, (SELECT COMLOT.ITEMID FROM COMLOT WHERE COMLOT.LOTKEY = TEMP_TRACE.LOTKEY LIMIT 1))
  LEFT JOIN MSTLINE
    ON MSTLINE.LINECD = PRDRST.LINECD
  LEFT JOIN MSTCUST
    ON MSTCUST.CUSTCD = OSCRST.CUSTCD
  LEFT JOIN MSTPRC
    ON MSTPRC.PRCCD = IF(TEMP_TRACE.RSTTP = 'P', PRDRST.PRCCD, (SELECT COMLOT.PRCCD FROM COMLOT WHERE COMLOT.LOTKEY = TEMP_TRACE.LOTKEY LIMIT 1))
  ORDER BY TEMP_TRACE.SEQ
  ;

  DROP TABLE IF EXISTS TEMP_TRACE;
  DROP TABLE IF EXISTS TEMP_CUR;
  DROP TABLE IF EXISTS TEMP_NEXT;

-- ****************************************************************************
WHEN 'LIST_RST' THEN  -- 실적삭제 팝업: 이 작업장·공정·라인의 최근 실적 (작업일 어제·오늘)  2026-11-23

  IF $LINECD = '' OR $PRCCD = '' OR $EQMCD = '' THEN
    CALL COMERR('생산작업장, 생산공정, 생산라인을 선택하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      PRDRST.PRDRSTKEY
    , PRDWORK.WORKDATE
    , CASE PRDINS.DNTP WHEN 'DAY' THEN '주간' WHEN 'NIGHT' THEN '야간' ELSE '' END AS DNTPNM
    , LEFT(PRDRST.RSTTIME, 16) AS RSTTIME
    , PRDRSTLOT.LOTKEY
    , MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , PRDRST.PRODQTY
    , PRDRST.GOODQTY
    , PRDRST.BADQTY
    , IFNULL(MSTEMP.EMPNM, PRDRST.EMPCD) AS EMPNM
  FROM PRDRST
  INNER JOIN PRDRSTLOT
    ON PRDRSTLOT.PRDRSTKEY = PRDRST.PRDRSTKEY
  INNER JOIN PRDWORK
    ON PRDWORK.PRDWORKKEY = PRDRST.PRDWORKKEY
  LEFT JOIN PRDINS
    ON PRDINS.PRDINSKEY = PRDWORK.PRDINSKEY
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = PRDRST.ITEMID
  LEFT JOIN MSTEMP
    ON MSTEMP.EMPCD = PRDRST.EMPCD
  WHERE PRDRST.LINECD = $LINECD
    AND PRDRST.PRCCD = $PRCCD
    AND PRDRST.EQMCD = $EQMCD
    AND PRDWORK.WORKDATE >= DATE_FORMAT(DATE_SUB(GETDATE(), INTERVAL 1 DAY), '%Y-%m-%d')
  ORDER BY PRDRST.RSTTIME DESC
  ;

-- ****************************************************************************
WHEN 'DEL_RST' THEN  -- 실적삭제 (실적로트 = $LOTKEY). 실적로트(양품·불량)를 아직 쓰지 않았을 때만  2026-11-23
  -- IO_PRDRST 가 만든 것을 되돌림: 투입로트 재고 원복, 자재사용 출고, 실적로트 입고·현재고, 실적·작업이력·작업지시 삭제
  -- ERP 에 생산실적·작업지시 삭제(D) 송신 (ERP 마감된 실적이면 IO_ERP_INTERFACE 가 막음). 라인 비가동(PRDRSTNON)은 그대로 둠

  IF IFNULL($LOTKEY, '') = '' THEN
    CALL COMERR('삭제할 실적을 선택하세요.');
    LEAVE PROC;
  END IF;

  SET _$PRDRSTKEY = (SELECT PRDRSTLOT.PRDRSTKEY FROM PRDRSTLOT WHERE PRDRSTLOT.LOTKEY = $LOTKEY LIMIT 1);

  IF _$PRDRSTKEY IS NULL OR NOT EXISTS (SELECT PRDRST.PRDRSTKEY FROM PRDRST WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY) THEN
    CALL COMERR(CONCAT('생산실적이 없습니다.', '\n- 실적로트: ', $LOTKEY));
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT PRDRST.PRDRSTKEY FROM PRDRST
                   WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY
                     AND PRDRST.LINECD = $LINECD
                     AND PRDRST.PRCCD = $PRCCD) THEN
    CALL COMERR('선택한 작업장·공정의 실적이 아닙니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 실적 행을 잠그고(현재 읽기) 다시 확인 (같은 실적을 동시에 삭제하는 것 방지)
  SELECT PRDRST.PRDRSTKEY INTO _$PRDRSTKEY FROM PRDRST WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY FOR UPDATE;

  SET _$PRDWORKKEY = (SELECT PRDRST.PRDWORKKEY FROM PRDRST WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY);
  SET _$PRDINSKEY = (SELECT PRDWORK.PRDINSKEY FROM PRDWORK WHERE PRDWORK.PRDWORKKEY = _$PRDWORKKEY);

  -- 2026-12-10 작업일이 어제·오늘인 실적만 삭제 (LIST_RST 목록과 같은 기준, 화면 밖 호출로 오래된 실적을 지우는 것 방지)
  IF IFNULL((SELECT PRDWORK.WORKDATE FROM PRDWORK WHERE PRDWORK.PRDWORKKEY = _$PRDWORKKEY), '') < DATE_FORMAT(DATE_SUB(GETDATE(), INTERVAL 1 DAY), '%Y-%m-%d') THEN
    CALL COMERR(CONCAT('작업일이 어제·오늘인 실적만 삭제할 수 있습니다.', '\n- 실적로트: ', $LOTKEY));
    LEAVE PROC;
  END IF;

  -- 2026-12-10 실적로트(양품·불량)에 부적합 판정·재작업 지정 이력이 있으면 삭제 불가 (판정·재작업이 고아가 됨)
  IF EXISTS (SELECT 1 FROM TQMJUDGE WHERE TQMJUDGE.LOTKEY = $LOTKEY)
     OR EXISTS (SELECT 1 FROM TQMREWORK WHERE TQMREWORK.LOTKEY = $LOTKEY) THEN
    CALL COMERR(CONCAT('부적합 판정 또는 재작업 이력이 있는 실적로트는 삭제할 수 없습니다.', '\n- 실적로트: ', $LOTKEY));
    LEAVE PROC;
  END IF;

  -- 2026-12-01 작업완료된 작업조의 실적은 삭제 막음
  -- 2026-12-21 작업완료여도 삭제 허용 (사용자 지시). 마지막 실적이면 작업지시도 삭제·ERP D, 아니면 작업지시는 완료 상태 그대로

  -- 2026-12-01 작업지시는 작업조당 1건이라, 이 작업지시에 다른 실적(작업이력)이 없을 때만 같이 지움 (아니면 '')
  --   (2026-12-02 작업지시 = 작업조 + 품목이 되어도 그대로: 이 실적의 작업지시(그 품목)에 남은 실적이 없을 때만)
  SET _$DONEINSKEY = IF(EXISTS (SELECT 1 FROM PRDWORK
                                 WHERE PRDWORK.PRDINSKEY = _$PRDINSKEY
                                   AND PRDWORK.PRDWORKKEY <> _$PRDWORKKEY), '', _$PRDINSKEY);
  SET _$GOODWARE = (SELECT PRDRST.WARECD FROM PRDRST WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY);
  SET _$BADWARE = (SELECT IF(MSTITEM.ITEMCG = 'DM100100', '04S230_N', '04S130_N')   -- 불량창고 (IO_PRDRST 와 같음)
                     FROM PRDRST
                     INNER JOIN MSTITEM ON MSTITEM.ITEMID = PRDRST.ITEMID
                     WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY);

  -- 실적로트를 이동·투입·출고했으면 삭제 불가 (출고 이력이 있거나, 현재고가 생산수량과 다르거나, 다른 창고에 있음)
  IF EXISTS (SELECT COMOUTLOT.LOTKEY FROM COMOUTLOT WHERE COMOUTLOT.LOTKEY = $LOTKEY)
     OR EXISTS (SELECT COMLOT.LOTKEY FROM COMLOT
                  WHERE COMLOT.LOTKEY = $LOTKEY
                    AND (COMLOT.WARECD NOT IN (_$GOODWARE, _$BADWARE) OR COMLOT.LOTQTY <> COMLOT.CRTQTY))
     OR ((SELECT PRDRST.GOODQTY FROM PRDRST WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY) > 0
         AND NOT EXISTS (SELECT COMLOT.LOTKEY FROM COMLOT WHERE COMLOT.LOTKEY = $LOTKEY AND COMLOT.WARECD = _$GOODWARE))
     OR ((SELECT PRDRST.BADQTY FROM PRDRST WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY) > 0
         AND NOT EXISTS (SELECT COMLOT.LOTKEY FROM COMLOT WHERE COMLOT.LOTKEY = $LOTKEY AND COMLOT.WARECD = _$BADWARE)) THEN
    CALL COMERR(CONCAT('실적로트를 이미 사용(이동·투입·출고)하여 삭제할 수 없습니다.', '\n- 실적로트: ', $LOTKEY));
    LEAVE PROC;
  END IF;

  -- 2026-12-10 투입로트 재고 행이 없으면(다른 곳에서 0 정리로 삭제 등) 원복이 조용히 건너뛰어 재고가 사라지므로 먼저 막음. 있으면 잠금
  IF EXISTS (SELECT 1 FROM PRDRSTUSE
              WHERE PRDRSTUSE.PRDRSTKEY = _$PRDRSTKEY
                AND NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = PRDRSTUSE.USELOTKEY AND COMLOT.WARECD = PRDRSTUSE.USEWARECD)) THEN
    CALL COMERR(CONCAT('투입로트의 재고 행이 없어 삭제할 수 없습니다.', '\n- 투입로트: '
                      , (SELECT GROUP_CONCAT(PRDRSTUSE.USELOTKEY SEPARATOR ', ')
                           FROM PRDRSTUSE
                          WHERE PRDRSTUSE.PRDRSTKEY = _$PRDRSTKEY
                            AND NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = PRDRSTUSE.USELOTKEY AND COMLOT.WARECD = PRDRSTUSE.USEWARECD))));
    LEAVE PROC;
  END IF;

  SELECT COUNT(*) INTO _$USEROWS
    FROM COMLOT
   INNER JOIN PRDRSTUSE ON PRDRSTUSE.USELOTKEY = COMLOT.LOTKEY AND PRDRSTUSE.USEWARECD = COMLOT.WARECD
   WHERE PRDRSTUSE.PRDRSTKEY = _$PRDRSTKEY
     FOR UPDATE;

  -- ERP 삭제 송신 (지우기 전에, 생산실적 → 작업지시 순서)
  CALL IO_ERP_INTERFACE('PRDRST', _$PRDRSTKEY, 'D');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  IF _$DONEINSKEY <> '' THEN   -- 2026-12-01 작업조의 마지막 실적일 때만 작업지시 삭제 송신
    CALL IO_ERP_INTERFACE('PRDINS', _$PRDINSKEY, 'D');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;
  END IF;

  -- 1. 투입로트 재고 원복
  UPDATE COMLOT
   INNER JOIN PRDRSTUSE
      ON PRDRSTUSE.USELOTKEY = COMLOT.LOTKEY
     AND PRDRSTUSE.USEWARECD = COMLOT.WARECD
     SET COMLOT.LOTQTY = COMLOT.LOTQTY + PRDRSTUSE.USEQTY
       , COMLOT.MTIME = CALLTIME()
       , COMLOT.MEMP = CALLEMP()
       , COMLOT.MPRG = CALLPRG()
   WHERE PRDRSTUSE.PRDRSTKEY = _$PRDRSTKEY;

  -- 2. 자재사용 출고 이력
  DELETE FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY IN (SELECT COMOUT.OUTKEY FROM COMOUT WHERE COMOUT.PRDRSTKEY = _$PRDRSTKEY);
  DELETE FROM COMOUT WHERE COMOUT.PRDRSTKEY = _$PRDRSTKEY;

  -- 3. 실적로트 입고 이력 + 현재고 (양품·불량)
  DELETE FROM COMINLOT WHERE COMINLOT.INKEY IN (SELECT COMIN.INKEY FROM COMIN WHERE COMIN.PRDRSTKEY = _$PRDRSTKEY);
  DELETE FROM COMIN WHERE COMIN.PRDRSTKEY = _$PRDRSTKEY;
  DELETE FROM COMLOT WHERE COMLOT.LOTKEY = $LOTKEY AND COMLOT.PRDRSTKEY = _$PRDRSTKEY;

  -- 4. 생산실적
  DELETE FROM PRDRSTUSE WHERE PRDRSTUSE.PRDRSTKEY = _$PRDRSTKEY;
  DELETE FROM PRDRSTBAD WHERE PRDRSTBAD.PRDRSTKEY = _$PRDRSTKEY;
  DELETE FROM PRDRSTLOT WHERE PRDRSTLOT.PRDRSTKEY = _$PRDRSTKEY;
  DELETE FROM PRDRST WHERE PRDRST.PRDRSTKEY = _$PRDRSTKEY;

  -- 5. 작업이력·작업지시
  DELETE FROM PRDWORK_EMP WHERE PRDWORK_EMP.PRDWORKKEY = _$PRDWORKKEY;
  DELETE FROM PRDWORK WHERE PRDWORK.PRDWORKKEY = _$PRDWORKKEY;
  DELETE FROM PRDINS WHERE PRDINS.PRDINSKEY = _$DONEINSKEY;   -- 2026-12-01 마지막 실적일 때만 ('' 면 지우지 않음)

-- ****************************************************************************
END CASE;
-- ****************************************************************************
END