CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TQM2001_R01(
-- *****************************************************************************
-- Comment: 부적합 판정등록 (품질팀)
--          ) LIST_LOT    : 불량창고(재공 04S130_N, 제품 04S230_N) 현재고와 판정상태
--          ) LIST_JUDGE  : 판정기간의 판정이력 (TQMJUDGE, 로트 상관없이)
--          ) SAVE_JUDGE  : 판정 등록·수정. 판정 줄마다 로트가 다를 수 있다(여러 로트 일괄판정도 이것으로).
--                          한 로트를 수량 나눠 여러 건 판정할 수 있다 (로트마다 후처리 안 된 판정수량 합 <= 현재 재고수량)
--          ) DELETE_JUDGE: 판정 삭제. 후처리 안 된 판정은 누구나(삭제 권한이 있으면).
--                          2026-12-07 후처리 완료 판정(판정 때 이동한 양품·불량-2공장·불량-외주)도 삭제할 수 있다. 조건:
--                          삭제 권한자(SYSUSER.JUDGEDELYN = 'Y', 시스템관리 > 사용자ID관리에서 체크), 삭제 사유 필수,
--                          ERP 마감 안 된 판정일자, 확정 안 된 판정, 클레임 등록 안 된 귀책처·월.
--                          재고(창고이동)를 불량창고로 되돌리고 폐기 기타출고는 ERP D 로 취소, 삭제 이력은 TQMJUDGEDEL 에 보관
--          ) PRINT_MOVE  : 판정 1건의 공정이동표 (리포트 TQM2001.exe R01, 양식은 TML2010_R01 공정이동표와 같음)
--          ) SAVE_REWORK  : 2026-12-07 재작업 대상 지정 (재공불량창고 로트, 로트별 재작업수량). 판정이력은 만들지 않고 TQMREWORK 에 'R'
--          ) CANCEL_REWORK: 2026-12-07 재작업 지정 취소 (현장 완료 전 'R' 만, 행 삭제)
--          ) 판정이력만 만든다. 판정에 따른 후처리(이동·폐기·반출·양품전환)는 다른 화면에서 하고
--            그 화면이 TQMJUDGE.PROCYN 을 'Y' 로 바꾼다.
-- Create: 2026-11-09
-- Modify: 2026-11-09 판정상태를 공통코드(JUDGESTT)로 표시 (JUDGESTTNM 제거)
-- Modify: 2026-12-16 김영철 ERP 마감 테이블(MSTMAGAM_PRD) 법인 컬럼명 BDVCD → COMPANYCD 변경 반영. 마감 조회 값도 사업장코드 '71' 이 아니라 2공장이 속한 법인코드 '60' 으로 수정 (MSTMAGAM_PRD 는 법인 단위 마감)
--         2026-11-09 품목유형(ITEMCG, 공통코드 DM100) 조회조건·조회컬럼 추가 ($ITEMCG 파라미터 추가)
--         2026-11-09 여러 로트 일괄판정 SAVE_JUDGE_MULTI 추가 (파라미터 6개 추가)
--         2026-11-09 판정자를 화면에서 선택 (CALLEMP 대신 $EMPCD_LIST / $EMPCD, 파라미터 2개 추가)
--         2026-11-09 판정이력에 판정자명(EMPNM) 추가, 로그인 사원 이름 조회 INFO_EMP 추가
--         2026-11-09 공정이동표 출력 PRINT_MOVE 추가, SAVE_JUDGE·SAVE_JUDGE_MULTI 가 저장한 판정키(JUDGEKEYS) 반환
--         2026-11-10 발생내용(BADCD, MSTBAD 대분류 폐기 QM210I210N) 추가. 판정유형이 불량이면 필수
--                    (협력사 클레임등록 TQM3001_R01 에서 씀, 파라미터 $BADCD·$BADCD_LIST 2개 추가)
--         2026-11-12 조회조건 생산일자 삭제 (파라미터 $SDATE·$EDATE 삭제)
--         2026-11-18 불량구분이 외주(OSC)이면 외주처(OSCCUSTCD) 필수 (파라미터 $OSCCUSTCD·$OSCCUSTCD_LIST 2개 추가)
--         2026-12-01 신정수 판정이력을 로트별이 아니라 판정일자($JUDGEDATE)로 조회, 창고·로트·품목 컬럼 추가
--                    SAVE_JUDGE 가 판정 줄마다 로트($LOTKEY_LIST·$WARECD_LIST)를 받아 로트별로 수량 확인
--                    일괄판정 팝업 SAVE_JUDGE_MULTI 삭제 (파라미터는 그대로 둠 → SYSTEM_PARAMETERS 갱신 불필요)
--         2026-12-01 신정수 재작업(REWORK) 판정 신규 등록·변경 막음 (공통코드 JUDGETP REWORK 는 USEYN = 'N')
--         2026-12-01 신정수 판정이력을 판정일자 하루 → 판정기간으로 조회 ($JUDGEEDATE 파라미터 추가, SYSTEM_PARAMETERS 갱신 필요)
--         2026-12-02 김영철 판정을 저장하면 바로 재고를 옮긴다 (SAVE_JUDGE, 이동일자 = 판정일자, 출고·입고구분 OUTTP·INTP 026, ERP 창고이동은 송신하지 않음)
--                    양품       : 재공불량창고(04S130_N) → 재공품창고(04S131_N), 제품불량창고(04S230_N) → 제품창고(04S200_N)
--                    불량-2공장 : → 폐기창고(04U001_N) 로 옮긴 뒤 폐기창고에서 자동 기타출고 (ETCTP LE200901 불량폐기, ERP 기타출고 송신)
--                    불량-외주  : → 외주불량창고(04U030_N). 폐기는 부적합 판정조회(TQM2001_S01) 의 [확정] 에서 (폐기창고 이동 + 기타출고)
--                    불량-1공장 : 이동하지 않고 판정이력만 (이전과 같음, 후처리 화면에서)
--                    이동한 판정은 후처리 완료(PROCYN Y)가 되어 수정·삭제할 수 없다 (TQMJUDGE.GROUPKEY·ETCOUTKEY 에 이동 이력 기록)
--         2026-12-03 신정수 PRINT_MOVE 작업장: 원자재(DM100300)·상품(DM100200)이면 로트 거래처명(COMLOT.CUSTCD). 작업장 칸·로트추적 줄. 파라미터 변경 없음
--         2026-12-07 김영철 DELETE_JUDGE 에서 후처리 완료 판정 삭제 허용 (권한자·사유·ERP 마감·삭제 이력, $DELREASON 파라미터 추가, SYSTEM_PARAMETERS 갱신 필요)
--         2026-12-07 신정수 재작업 흐름 변경 (테이블 TQMREWORK, 공통코드 REWORKSTT, TQMJUDGE.REWORKKEY)
--                    품질팀 재작업 지정(SAVE_REWORK)·지정 취소(CANCEL_REWORK) → 현장 완료 표시(TML3001_R01) → 품질팀 판정
--                    LIST_LOT: 재작업상태·재작업수량·지정일·완료일·작업자 컬럼, 재작업상태 조회조건($REWORKSTT)
--                    SAVE_JUDGE: 재작업 대상(R) 로트는 새 판정 막음, 재작업 완료(D) 로트 판정은 REWORKKEY 기록,
--                                재작업수량만큼 판정되거나 재고가 0 이면 재작업 종료(E)
--         2026-12-08 김영철 SAVE_JUDGE 창고이동 ERP 송신 추가 (FAC2_ERP_IF_WORK I, 기타출고보다 먼저). 양품전환 반제품 WORK_60 / 제품 WORK_61, 외주불량·사내불량 WORK_50
--                    DELETE_JUDGE 는 기타출고 D → 창고이동 D (IO_MOVELOT_WARE_DEL 의 WORK_DEL, 등록 때와 같은 MOVENO·MOVESEQ) 순서. 파라미터 변경 없음
--                    DELETE_JUDGE: 재작업 후 판정을 지우면 종료(E) → 완료(D) 로 되돌림
--                    LIST_JUDGE: 재작업 후 판정 여부(REWORKYN)
--                    파라미터 5개 추가 ($REWORKSTT·$REWORKDATE·$REWORKDESC·$REWORKQTY_LIST·$REWORKKEY_LIST, SYSTEM_PARAMETERS 갱신 필요)
--         2026-12-10 김영철 예외처리 보강 - SAVE_JUDGE 판정일자 형식·미래일자·LOT 생산일자 이전 차단, 판정창고는 불량창고(04S130_N·04S230_N)만, 판정수량이 숫자가 아니면 안내 메시지,
--                    SAVE_REWORK 지정일자 형식·미래일자, 재작업수량이 숫자가 아니면 안내 메시지. 파라미터 변경 없음
--         2026-12-15 김영철 SAVE_JUDGE 판정일자가 불량 발생일(LOT 가 불량창고에 입고된 일자)보다 앞서면 차단. 파라미터 변경 없음
-- *****************************************************************************
  IN $WARECD VARCHAR(100),            -- 불량창고
  IN $ITEMCG VARCHAR(100),            -- 품목유형 (공통코드 DM100)
  IN $ITEMID VARCHAR(100),            -- 품목ID
  IN $JUDGESTT VARCHAR(10),           -- 판정상태 (공통코드 JUDGESTT: N 미판정 / P 일부판정 / Y 판정완료)
  IN $LOTKEY VARCHAR(100),            -- 로트번호 (미사용)
  IN $LOTKEY_LIST MEDIUMTEXT,         -- 판정 줄마다 로트번호 목록 (SAVE_JUDGE)
  IN $WARECD_LIST MEDIUMTEXT,         -- 판정 줄마다 창고 목록 (SAVE_JUDGE)
  IN $JUDGEDATE VARCHAR(10),          -- 판정기간 시작일 (LIST_JUDGE 조회 조건)
  IN $JUDGEEDATE VARCHAR(10),         -- 판정기간 종료일 (LIST_JUDGE 조회 조건)
  IN $JUDGETP VARCHAR(100),           -- (미사용, 2026-12-01 일괄판정 팝업 삭제)
  IN $JUDGEBADTP VARCHAR(100),        -- (미사용)
  IN $BADCD VARCHAR(100),             -- (미사용)
  IN $OSCCUSTCD VARCHAR(100),         -- (미사용)
  IN $REMARK VARCHAR(1000),           -- (미사용)
  IN $EMPCD VARCHAR(100),             -- 판정자 기본값 조회(INFO_EMP), 공정이동표 출력자
  IN $JUDGEKEY_LIST MEDIUMTEXT,       -- 판정키 목록 (신규는 ''), 공정이동표는 판정키 1개
  IN $JUDGEDATE_LIST MEDIUMTEXT,      -- 판정일자 목록
  IN $JUDGETP_LIST MEDIUMTEXT,        -- 판정유형 목록
  IN $JUDGEBADTP_LIST MEDIUMTEXT,     -- 불량구분 목록
  IN $BADCD_LIST MEDIUMTEXT,          -- 발생내용 목록
  IN $OSCCUSTCD_LIST MEDIUMTEXT,      -- 외주처 목록
  IN $JUDGEQTY_LIST MEDIUMTEXT,       -- 판정수량 목록
  IN $EMPCD_LIST MEDIUMTEXT,          -- 판정자 목록
  IN $REMARK_LIST MEDIUMTEXT,         -- 비고 목록
  IN $DELREASON VARCHAR(1000),        -- 삭제 사유 (DELETE_JUDGE, 후처리 완료 판정을 지울 때 필수)
  IN $REWORKSTT VARCHAR(10),          -- 재작업상태 조회조건 (공통코드 REWORKSTT: R 대상 / D 완료 / E 종료, LIST_LOT)
  IN $REWORKDATE VARCHAR(10),         -- 재작업 지정일자 (SAVE_REWORK)
  IN $REWORKDESC VARCHAR(1000),       -- 재작업 내용 (SAVE_REWORK)
  IN $REWORKQTY_LIST MEDIUMTEXT,      -- 로트별 재작업수량 목록 ($LOTKEY_LIST·$WARECD_LIST 와 짝, SAVE_REWORK)
  IN $REWORKKEY_LIST MEDIUMTEXT,      -- 재작업키 목록 (CANCEL_REWORK)
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$LOTKEY_LIST MEDIUMTEXT;
  DECLARE _$WARECD_LIST MEDIUMTEXT;
  DECLARE _$LOTKEY VARCHAR(100);
  DECLARE _$WARECD VARCHAR(100);
  DECLARE _$JUDGEKEY_LIST MEDIUMTEXT;
  DECLARE _$JUDGEDATE_LIST MEDIUMTEXT;
  DECLARE _$JUDGETP_LIST MEDIUMTEXT;
  DECLARE _$JUDGEBADTP_LIST MEDIUMTEXT;
  DECLARE _$BADCD_LIST MEDIUMTEXT;
  DECLARE _$OSCCUSTCD_LIST MEDIUMTEXT;
  DECLARE _$JUDGEQTY_LIST MEDIUMTEXT;
  DECLARE _$REMARK_LIST MEDIUMTEXT;
  DECLARE _$EMPCD_LIST MEDIUMTEXT;
  DECLARE _$EMPCD VARCHAR(100);
  DECLARE _$JUDGEKEY VARCHAR(100);
  DECLARE _$JUDGEDATE VARCHAR(10);
  DECLARE _$JUDGETP VARCHAR(100);
  DECLARE _$JUDGEBADTP VARCHAR(100);
  DECLARE _$BADCD VARCHAR(100);
  DECLARE _$OSCCUSTCD VARCHAR(100);
  DECLARE _$JUDGEQTY_TXT VARCHAR(100);
  DECLARE _$JUDGEQTY DECIMAL(20, 8);
  DECLARE _$REMARK VARCHAR(1000);
  DECLARE _$ITEMID INT(11);
  DECLARE _$LOTQTY DECIMAL(20, 8);
  DECLARE _$SUMQTY DECIMAL(20, 8);
  DECLARE _$OLDQTY DECIMAL(20, 8);
  DECLARE _$NEWQTY DECIMAL(20, 8);
  DECLARE _$PRINTKEYS MEDIUMTEXT;    -- 저장한 판정키 (쉼표 구분, 공정이동표 출력용)
  DECLARE _$LVL INT;
  DECLARE _$INWARE VARCHAR(100);       -- 판정 즉시 이동 입고창고
  DECLARE _$MOVEGROUP VARCHAR(100);    -- 이동 GROUPKEY
  DECLARE _$ETCOUTKEY VARCHAR(100);   -- 폐기 자동 기타출고 출고번호
  DECLARE _$PROCYN VARCHAR(1);         -- DELETE_JUDGE
  DECLARE _$GROUPKEY VARCHAR(100);
  DECLARE _$CONFIRMDATE VARCHAR(10);
  DECLARE _$CUSTCD VARCHAR(100);       -- 귀책처 (클레임 확인)
  DECLARE _$MOVEWARE VARCHAR(100);     -- 판정 때 이동한 창고
  DECLARE _$DELYN VARCHAR(1);          -- 삭제 권한자 여부
  DECLARE _$REWORKQTY_LIST MEDIUMTEXT; -- SAVE_REWORK
  DECLARE _$REWORKQTY_TXT VARCHAR(100);
  DECLARE _$REWORKQTY DECIMAL(20, 8);
  DECLARE _$REWORKKEY_LIST MEDIUMTEXT;
  DECLARE _$REWORKKEY VARCHAR(100);
  DECLARE _$REWORKSTT VARCHAR(10);
-- *****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST_LOT' THEN  -- 불량재고 목록 (grid1)

  SELECT
      BAD_LOT.WARECD, BAD_LOT.WARENM, BAD_LOT.LOTKEY, BAD_LOT.ITEMCG, BAD_LOT.ITEMCD, BAD_LOT.ITEMNM
    , BAD_LOT.ITEMSPEC, BAD_LOT.PRCNM, BAD_LOT.PRDDATE
    , BAD_LOT.LOTQTY, BAD_LOT.JUDGEQTY, BAD_LOT.LOTQTY - BAD_LOT.JUDGEQTY AS REMAINQTY
    , BAD_LOT.JUDGESTT
    , BAD_LOT.ITEMID
    , IFNULL(TQMREWORK.REWORKKEY, '') AS REWORKKEY        -- 2026-12-07 로트의 마지막 재작업
    , IFNULL(TQMREWORK.REWORKSTT, '') AS REWORKSTT
    , IFNULL(TQMREWORK.REWORKQTY, 0) AS REWORKQTY
    , IFNULL(TQMREWORK.REWORKDATE, '') AS REWORKDATE
    , IFNULL(TQMREWORK.DONEDATE, '') AS DONEDATE
    , IFNULL(EMP_DONE.EMPNM, IFNULL(TQMREWORK.EMPCD_DONE, '')) AS EMPNM_DONE
    , IFNULL(TQMREWORK.REWORKDESC, '') AS REWORKDESC
  FROM (
          SELECT
              COMLOT.WARECD
            , IFNULL(MSTWARE.WARENM, COMLOT.WARECD) AS WARENM
            , COMLOT.LOTKEY
            , MSTITEM.ITEMCG
            , MSTITEM.ITEMCD
            , MSTITEM.ITEMNM
            , MSTITEM.ITEMSPEC
            , IFNULL(MSTPRC.PRCNM, COMLOT.PRCCD) AS PRCNM
            , COMLOT.PRDDATE
            , COMLOT.LOTQTY
            , IFNULL(LOT_JUDGE.JUDGEQTY, 0) AS JUDGEQTY
            , CASE -- 판정상태 (공통코드 JUDGESTT)
                WHEN IFNULL(LOT_JUDGE.JUDGEQTY, 0) = 0 THEN 'N'
                WHEN LOT_JUDGE.JUDGEQTY < COMLOT.LOTQTY THEN 'P'
                ELSE 'Y'
              END AS JUDGESTT
            , COMLOT.ITEMID
          FROM COMLOT
          LEFT JOIN MSTWARE
            ON MSTWARE.WARECD = COMLOT.WARECD
          LEFT JOIN MSTITEM
            ON MSTITEM.ITEMID = COMLOT.ITEMID
          LEFT JOIN MSTPRC
            ON MSTPRC.PRCCD = COMLOT.PRCCD
          LEFT JOIN (
                      -- 후처리 안 된 판정수량 합계
                      SELECT
                          TQMJUDGE.LOTKEY
                        , TQMJUDGE.WARECD
                        , SUM(TQMJUDGE.JUDGEQTY) AS JUDGEQTY
                      FROM TQMJUDGE
                      WHERE TQMJUDGE.PROCYN = 'N'
                      GROUP BY TQMJUDGE.LOTKEY, TQMJUDGE.WARECD
                    ) AS LOT_JUDGE
            ON LOT_JUDGE.LOTKEY = COMLOT.LOTKEY
           AND LOT_JUDGE.WARECD = COMLOT.WARECD
          WHERE COMLOT.WARECD IN ('04S130_N', '04S230_N') -- 재공 불량창고, 제품 불량창고
            AND COMLOT.LOTQTY > 0
            AND ($WARECD = '' OR COMLOT.WARECD = $WARECD)
            AND ($ITEMCG = '' OR MSTITEM.ITEMCG = $ITEMCG)
            AND ($ITEMID = '' OR COMLOT.ITEMID = $ITEMID)
       ) AS BAD_LOT
  LEFT JOIN TQMREWORK
    ON TQMREWORK.REWORKKEY = (SELECT R.REWORKKEY
                                FROM TQMREWORK AS R
                               WHERE R.LOTKEY = BAD_LOT.LOTKEY
                                 AND R.WARECD = BAD_LOT.WARECD
                               ORDER BY R.RTIME DESC, R.REWORKKEY DESC
                               LIMIT 1)
  LEFT JOIN MSTEMP AS EMP_DONE
    ON EMP_DONE.EMPCD = TQMREWORK.EMPCD_DONE
  WHERE ($JUDGESTT = '' OR BAD_LOT.JUDGESTT = $JUDGESTT)
    AND (IFNULL($REWORKSTT, '') = '' OR IFNULL(TQMREWORK.REWORKSTT, '') = $REWORKSTT)
  ORDER BY BAD_LOT.WARECD, BAD_LOT.LOTKEY;

-- ****************************************************************************
WHEN 'LIST_JUDGE' THEN  -- 판정기간의 판정이력 (grid2, 로트 상관없이)

  IF IFNULL($JUDGEDATE, '') = '' OR IFNULL($JUDGEEDATE, '') = '' THEN
    CALL COMERR('판정기간을 입력하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      TQMJUDGE.JUDGEKEY
    , TQMJUDGE.WARECD
    , IFNULL(MSTWARE.WARENM, TQMJUDGE.WARECD) AS WARENM
    , TQMJUDGE.LOTKEY
    , TQMJUDGE.ITEMID
    , IFNULL(MSTITEM.ITEMCD, '') AS ITEMCD
    , IFNULL(MSTITEM.ITEMNM, '') AS ITEMNM
    , IFNULL(MSTITEM.ITEMSPEC, '') AS ITEMSPEC
    , TQMJUDGE.JUDGEDATE
    , TQMJUDGE.JUDGETP
    , TQMJUDGE.JUDGEBADTP
    , TQMJUDGE.OSCCUSTCD
    , IFNULL(MSTCUST.CUSTNM, '') AS OSCCUSTNM
    , TQMJUDGE.BADCD
    , IFNULL(MSTBAD.BADNM, '') AS BADNM
    , TQMJUDGE.JUDGEQTY
    , TQMJUDGE.EMPCD
    , IFNULL(MSTEMP.EMPNM, '') AS EMPNM
    , TQMJUDGE.REMARK
    , TQMJUDGE.PROCYN
    , IF(IFNULL(TQMJUDGE.REWORKKEY, '') <> '', 'Y', 'N') AS REWORKYN   -- 2026-12-07 재작업 후 판정
  FROM TQMJUDGE
  LEFT JOIN MSTWARE
    ON MSTWARE.WARECD = TQMJUDGE.WARECD
  LEFT JOIN MSTITEM
    ON MSTITEM.ITEMID = TQMJUDGE.ITEMID
  LEFT JOIN MSTEMP
    ON MSTEMP.EMPCD = TQMJUDGE.EMPCD
  LEFT JOIN MSTBAD
    ON MSTBAD.BADCD = TQMJUDGE.BADCD
  LEFT JOIN MSTCUST
    ON MSTCUST.CUSTCD = TQMJUDGE.OSCCUSTCD
  WHERE TQMJUDGE.JUDGEDATE BETWEEN $JUDGEDATE AND $JUDGEEDATE
  ORDER BY TQMJUDGE.JUDGEDATE, TQMJUDGE.WARECD, TQMJUDGE.LOTKEY, TQMJUDGE.JUDGEKEY;

-- ****************************************************************************
WHEN 'INFO_EMP' THEN  -- 판정자 기본값(로그인 사원) 이름

  SELECT
      MSTEMP.EMPCD
    , MSTEMP.EMPNM
  FROM MSTEMP
  WHERE MSTEMP.EMPCD = $EMPCD;

-- ****************************************************************************
WHEN 'SAVE_JUDGE' THEN  -- 판정 등록·수정 (판정 줄마다 로트가 다를 수 있다)

  -- 신규 판정은 판정키가 '' 라서 판정키 목록만으로는 건수를 알 수 없다
  IF LENGTH(CONCAT(IFNULL($LOTKEY_LIST, ''), IFNULL($JUDGEKEY_LIST, ''), IFNULL($JUDGEDATE_LIST, '')
                 , IFNULL($JUDGETP_LIST, ''), IFNULL($JUDGEQTY_LIST, ''))) = 0 THEN
    CALL COMERR('저장할 판정이 없습니다.');
    LEAVE PROC;
  END IF;

  -- 로트별 수량 확인용: 판정 줄마다 로트, 저장할 수량, 수정 전 수량(신규는 0)
  DROP TEMPORARY TABLE IF EXISTS TEMP_JUDGE;
  CREATE TEMPORARY TABLE TEMP_JUDGE (
    LOTKEY VARCHAR(100) NOT NULL,
    WARECD VARCHAR(100) NOT NULL,
    NEWQTY DECIMAL(20, 8) NOT NULL,
    OLDQTY DECIMAL(20, 8) NOT NULL
  );

  -- 1. 판정 확인 (쓰기 전에 전부 확인)
  SET _$LOTKEY_LIST = $LOTKEY_LIST;
  SET _$WARECD_LIST = $WARECD_LIST;
  SET _$JUDGEKEY_LIST = $JUDGEKEY_LIST;
  SET _$JUDGEDATE_LIST = $JUDGEDATE_LIST;
  SET _$JUDGETP_LIST = $JUDGETP_LIST;
  SET _$JUDGEBADTP_LIST = $JUDGEBADTP_LIST;
  SET _$BADCD_LIST = $BADCD_LIST;
  SET _$OSCCUSTCD_LIST = $OSCCUSTCD_LIST;
  SET _$JUDGEQTY_LIST = $JUDGEQTY_LIST;
  SET _$EMPCD_LIST = $EMPCD_LIST;

  WHILE LENGTH(CONCAT(_$LOTKEY_LIST, _$JUDGEKEY_LIST, _$JUDGEDATE_LIST, _$JUDGETP_LIST, _$JUDGEQTY_LIST)) > 0 DO
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT(_$WARECD_LIST, _$WARECD);
    CALL COMSPLIT(_$JUDGEKEY_LIST, _$JUDGEKEY);
    CALL COMSPLIT(_$JUDGEDATE_LIST, _$JUDGEDATE);
    CALL COMSPLIT(_$JUDGETP_LIST, _$JUDGETP);
    CALL COMSPLIT(_$JUDGEBADTP_LIST, _$JUDGEBADTP);
    CALL COMSPLIT(_$BADCD_LIST, _$BADCD);
    CALL COMSPLIT(_$OSCCUSTCD_LIST, _$OSCCUSTCD);
    CALL COMSPLIT(_$JUDGEQTY_LIST, _$JUDGEQTY_TXT);
    CALL COMSPLIT(_$EMPCD_LIST, _$EMPCD);
    -- 2026-12-10 판정수량이 숫자가 아니면 DB 오류 대신 안내 (빈값은 아래 '판정수량을 입력하세요' 에서)
    IF IFNULL(_$JUDGEQTY_TXT, '') <> '' AND _$JUDGEQTY_TXT NOT REGEXP '^[0-9]+(\\.[0-9]+)?$' THEN
      CALL COMERR(CONCAT('판정수량이 올바르지 않습니다. [', _$JUDGEQTY_TXT, ']'));
      LEAVE PROC;
    END IF;

    SET _$JUDGEQTY = CAST(IF(IFNULL(_$JUDGEQTY_TXT, '') = '', '0', _$JUDGEQTY_TXT) AS DECIMAL(20, 8));

    IF IFNULL(_$LOTKEY, '') = '' OR IFNULL(_$WARECD, '') = '' THEN
      CALL COMERR('로트번호가 없는 판정이 있습니다. 다시 조회하세요.');
      LEAVE PROC;
    END IF;

    -- 2026-12-10 판정은 불량창고(재공 04S130_N, 제품 04S230_N)의 로트만
    IF _$WARECD NOT IN ('04S130_N', '04S230_N') THEN
      CALL COMERR(CONCAT('판정은 불량창고(재공불량·제품불량)의 로트만 할 수 있습니다.', '\n- 로트번호: ', _$LOTKEY, '\n- 창고: ', _$WARECD));
      LEAVE PROC;
    END IF;

    IF IFNULL(_$JUDGEDATE, '') = '' THEN
      CALL COMERR('판정일자를 입력하세요.');
      LEAVE PROC;
    END IF;

    -- 2026-12-10 판정일자는 YYYY-MM-DD 형식의 실제 날짜, 오늘보다 미래 불가, LOT 생산일자보다 앞설 수 없다 (판정일자가 이동일자·ERP 일자가 됨)
    IF IFNULL(DATE_FORMAT(STR_TO_DATE(_$JUDGEDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> _$JUDGEDATE THEN
      CALL COMERR(CONCAT('판정일자 형식이 올바르지 않습니다. [', _$JUDGEDATE, '] YYYY-MM-DD'));
      LEAVE PROC;
    END IF;

    IF _$JUDGEDATE > GETDATE() THEN
      CALL COMERR(CONCAT('판정일자는 오늘보다 미래일 수 없습니다. [', _$JUDGEDATE, ']'));
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT 1 FROM COMLOT
                WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = _$WARECD
                  AND COMLOT.PRDDATE <> '' AND COMLOT.PRDDATE > _$JUDGEDATE) THEN
      CALL COMERR(CONCAT('LOT 생산일자보다 앞선 일자로 판정할 수 없습니다. 판정일자=', _$JUDGEDATE, '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 2026-12-15 불량 발생일(LOT 가 불량창고에 입고된 일자)보다 앞선 일자로 판정할 수 없다
    IF EXISTS (SELECT 1
                 FROM COMIN
                INNER JOIN COMINLOT ON COMINLOT.INKEY = COMIN.INKEY
                WHERE COMINLOT.LOTKEY = _$LOTKEY
                  AND COMIN.WARECD = _$WARECD
                  AND COMIN.INDATE > _$JUDGEDATE) THEN
      CALL COMERR(CONCAT('불량 발생일(불량창고 입고일)보다 앞선 일자로 판정할 수 없습니다. 판정일자=', _$JUDGEDATE, '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF IFNULL(_$EMPCD, '') = '' THEN
      CALL COMERR('판정자를 선택하세요.');
      LEAVE PROC;
    END IF;

    IF IFNULL(_$JUDGETP, '') = '' THEN
      CALL COMERR('판정유형을 선택하세요.');
      LEAVE PROC;
    END IF;

    -- 2026-12-01 재작업 판정은 새로 만들지 않는다 (이미 재작업인 판정을 그대로 다시 저장하는 것만 허용)
    -- ) 남은 재작업 판정은 불량 양품전환(TML3001_R01)에서 처리
    IF _$JUDGETP = 'REWORK'
       AND NOT EXISTS (SELECT TQMJUDGE.JUDGEKEY
                         FROM TQMJUDGE
                         WHERE TQMJUDGE.JUDGEKEY = IFNULL(_$JUDGEKEY, '')
                           AND TQMJUDGE.JUDGETP = 'REWORK') THEN
      CALL COMERR('재작업 판정은 더 이상 등록할 수 없습니다. 양품 또는 불량으로 판정하세요.');
      LEAVE PROC;
    END IF;

    -- 2026-12-07 재작업 대상으로 지정된 로트는 현장 재작업 완료 전에 새로 판정하지 않는다
    IF IFNULL(_$JUDGEKEY, '') = ''
       AND EXISTS (SELECT 1
                     FROM TQMREWORK
                    WHERE TQMREWORK.LOTKEY = _$LOTKEY
                      AND TQMREWORK.WARECD = _$WARECD
                      AND TQMREWORK.REWORKSTT = 'R') THEN
      CALL COMERR(CONCAT('재작업 대상 로트는 판정할 수 없습니다.'
                        , '\n현장에서 재작업 완료한 뒤 판정하거나, [지정 취소] 를 먼저 하세요.'
                        , '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF _$JUDGETP = 'BAD' AND IFNULL(_$JUDGEBADTP, '') = '' THEN
      CALL COMERR('판정유형이 불량이면 불량구분(1공장/2공장/외주)을 선택하세요.');
      LEAVE PROC;
    END IF;

    IF _$JUDGETP = 'BAD' AND _$JUDGEBADTP = 'OSC' AND IFNULL(_$OSCCUSTCD, '') = '' THEN
      CALL COMERR('불량구분이 외주이면 외주처를 선택하세요.');
      LEAVE PROC;
    END IF;

    IF _$JUDGETP = 'BAD' AND IFNULL(_$BADCD, '') = '' THEN
      CALL COMERR('판정유형이 불량이면 발생내용을 선택하세요.');
      LEAVE PROC;
    END IF;

    -- 발생내용은 대분류 폐기(QM210I210N) 불량코드만
    IF _$JUDGETP = 'BAD' AND NOT EXISTS (SELECT MSTBAD.BADCD
                                           FROM MSTBAD
                                           WHERE MSTBAD.BADCD = _$BADCD
                                             AND MSTBAD.BADTP1 = 'QM210I210N') THEN
      CALL COMERR(CONCAT('발생내용은 대분류가 폐기인 불량코드만 고를 수 있습니다.', '\n- 불량코드: ', _$BADCD));
      LEAVE PROC;
    END IF;

    IF _$JUDGEQTY <= 0 THEN
      CALL COMERR('판정수량을 입력하세요.');
      LEAVE PROC;
    END IF;

    SET _$OLDQTY = 0;   -- 수정하는 판정의 기존 수량 (신규는 0)

    IF IFNULL(_$JUDGEKEY, '') <> '' THEN
      IF NOT EXISTS (SELECT TQMJUDGE.JUDGEKEY
                       FROM TQMJUDGE
                       WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY
                         AND TQMJUDGE.LOTKEY = _$LOTKEY
                         AND TQMJUDGE.WARECD = _$WARECD) THEN
        CALL COMERR(CONCAT('판정이력이 없습니다. 다시 조회하세요.', '\n- 판정키: ', _$JUDGEKEY));
        LEAVE PROC;
      END IF;

      IF EXISTS (SELECT TQMJUDGE.JUDGEKEY
                   FROM TQMJUDGE
                   WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY
                     AND TQMJUDGE.PROCYN = 'Y') THEN
        CALL COMERR(CONCAT('후처리된 판정은 수정할 수 없습니다.', '\n- 판정일자: ', _$JUDGEDATE));
        LEAVE PROC;
      END IF;

      SET _$OLDQTY = (SELECT TQMJUDGE.JUDGEQTY
                        FROM TQMJUDGE
                        WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY);
    END IF;

    INSERT INTO TEMP_JUDGE (LOTKEY, WARECD, NEWQTY, OLDQTY)
    VALUES (_$LOTKEY, _$WARECD, _$JUDGEQTY, _$OLDQTY);
  END WHILE;

  -- 로트마다: 재고가 있어야 하고, 후처리 안 된 판정수량 합(수정분은 새 수량으로) <= 현재 재고수량
  -- ) 걸리는 로트 하나만 찾아 알린다 (SELECT INTO 가 0건이면 값이 안 바뀌므로 먼저 비운다)
  SET _$LOTKEY = '';
  SET _$LOTQTY = 0;
  SET _$SUMQTY = 0;

  SELECT
      LOT_CHK.LOTKEY
    , LOT_CHK.LOTQTY
    , LOT_CHK.SUMQTY
    INTO _$LOTKEY, _$LOTQTY, _$SUMQTY
    FROM (
            SELECT
                TEMP_JUDGE.LOTKEY
              , MAX(IFNULL(COMLOT.LOTQTY, 0)) AS LOTQTY
              , MAX(IFNULL(LOT_JUDGE.JUDGEQTY, 0)) - SUM(TEMP_JUDGE.OLDQTY) + SUM(TEMP_JUDGE.NEWQTY) AS SUMQTY
            FROM TEMP_JUDGE
            LEFT JOIN COMLOT
              ON COMLOT.LOTKEY = TEMP_JUDGE.LOTKEY
             AND COMLOT.WARECD = TEMP_JUDGE.WARECD
            LEFT JOIN (
                        -- 후처리 안 된 판정수량 합계
                        SELECT
                            TQMJUDGE.LOTKEY
                          , TQMJUDGE.WARECD
                          , SUM(TQMJUDGE.JUDGEQTY) AS JUDGEQTY
                        FROM TQMJUDGE
                        WHERE TQMJUDGE.PROCYN = 'N'
                        GROUP BY TQMJUDGE.LOTKEY, TQMJUDGE.WARECD
                      ) AS LOT_JUDGE
              ON LOT_JUDGE.LOTKEY = TEMP_JUDGE.LOTKEY
             AND LOT_JUDGE.WARECD = TEMP_JUDGE.WARECD
            GROUP BY TEMP_JUDGE.LOTKEY, TEMP_JUDGE.WARECD
         ) AS LOT_CHK
    WHERE LOT_CHK.LOTQTY <= 0
       OR LOT_CHK.SUMQTY > LOT_CHK.LOTQTY
    ORDER BY LOT_CHK.LOTKEY
    LIMIT 1;

  DROP TEMPORARY TABLE IF EXISTS TEMP_JUDGE;

  IF IFNULL(_$LOTKEY, '') <> '' THEN
    IF _$LOTQTY <= 0 THEN
      CALL COMERR(CONCAT('불량재고가 없습니다. 이미 후처리되었을 수 있습니다.'
                        , '\n- 로트번호: ', _$LOTKEY
                        )
                 );
    ELSE
      CALL COMERR(CONCAT('판정수량 합계가 재고수량을 넘습니다.'
                        , '\n- 로트번호: ', _$LOTKEY
                        , '\n- 재고수량: ', FORMAT(_$LOTQTY, 0)
                        , '\n- 판정수량 합계: ', FORMAT(_$SUMQTY, 0)
                        )
                 );
    END IF;
    LEAVE PROC;
  END IF;

  -- 2. 저장
  SET _$LOTKEY_LIST = $LOTKEY_LIST;
  SET _$WARECD_LIST = $WARECD_LIST;
  SET _$JUDGEKEY_LIST = $JUDGEKEY_LIST;
  SET _$JUDGEDATE_LIST = $JUDGEDATE_LIST;
  SET _$JUDGETP_LIST = $JUDGETP_LIST;
  SET _$JUDGEBADTP_LIST = $JUDGEBADTP_LIST;
  SET _$BADCD_LIST = $BADCD_LIST;
  SET _$OSCCUSTCD_LIST = $OSCCUSTCD_LIST;
  SET _$JUDGEQTY_LIST = $JUDGEQTY_LIST;
  SET _$REMARK_LIST = $REMARK_LIST;
  SET _$EMPCD_LIST = $EMPCD_LIST;
  SET _$PRINTKEYS = '';

  WHILE LENGTH(CONCAT(_$LOTKEY_LIST, _$JUDGEKEY_LIST, _$JUDGEDATE_LIST, _$JUDGETP_LIST, _$JUDGEQTY_LIST)) > 0 DO
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT(_$WARECD_LIST, _$WARECD);
    CALL COMSPLIT(_$JUDGEKEY_LIST, _$JUDGEKEY);
    CALL COMSPLIT(_$JUDGEDATE_LIST, _$JUDGEDATE);
    CALL COMSPLIT(_$JUDGETP_LIST, _$JUDGETP);
    CALL COMSPLIT(_$JUDGEBADTP_LIST, _$JUDGEBADTP);
    CALL COMSPLIT(_$BADCD_LIST, _$BADCD);
    CALL COMSPLIT(_$OSCCUSTCD_LIST, _$OSCCUSTCD);
    CALL COMSPLIT(_$JUDGEQTY_LIST, _$JUDGEQTY_TXT);
    CALL COMSPLIT(_$REMARK_LIST, _$REMARK);
    CALL COMSPLIT(_$EMPCD_LIST, _$EMPCD);
    SET _$JUDGEQTY = CAST(_$JUDGEQTY_TXT AS DECIMAL(20, 8));

    -- 불량이 아니면 불량구분·발생내용을 비운다
    IF _$JUDGETP <> 'BAD' THEN
      SET _$JUDGEBADTP = '';
      SET _$BADCD = '';
    END IF;

    -- 불량구분이 외주가 아니면 외주처를 비운다
    IF IFNULL(_$JUDGEBADTP, '') <> 'OSC' THEN
      SET _$OSCCUSTCD = '';
    END IF;

    IF IFNULL(_$JUDGEKEY, '') = '' THEN
      SET _$ITEMID = (SELECT COMLOT.ITEMID
                        FROM COMLOT
                        WHERE COMLOT.LOTKEY = _$LOTKEY
                          AND COMLOT.WARECD = _$WARECD
                        LIMIT 1);

      SET _$JUDGEKEY = GETKEY('JUDGEKEY');  -- 공정이동표 출력에 쓰려고 먼저 채번

      -- 2026-12-07 재작업 완료(D) 로트를 판정하면 그 재작업키를 남긴다 (재작업 후 판정)
      SET _$REWORKKEY = IFNULL((SELECT TQMREWORK.REWORKKEY
                                  FROM TQMREWORK
                                 WHERE TQMREWORK.LOTKEY = _$LOTKEY
                                   AND TQMREWORK.WARECD = _$WARECD
                                   AND TQMREWORK.REWORKSTT = 'D'
                                 ORDER BY TQMREWORK.RTIME DESC
                                 LIMIT 1), '');

      INSERT INTO TQMJUDGE (
          JUDGEKEY
        , JUDGEDATE
        , LOTKEY
        , WARECD
        , ITEMID
        , JUDGETP
        , JUDGEBADTP
        , OSCCUSTCD
        , BADCD
        , JUDGEQTY
        , EMPCD
        , PROCYN
        , REWORKKEY
        , REMARK
        , RTIME, REMP, RPRG)
      VALUES (
          _$JUDGEKEY
        , _$JUDGEDATE
        , _$LOTKEY
        , _$WARECD
        , _$ITEMID
        , _$JUDGETP
        , _$JUDGEBADTP
        , _$OSCCUSTCD
        , IFNULL(_$BADCD, '')
        , _$JUDGEQTY
        , _$EMPCD
        , 'N'
        , _$REWORKKEY
        , IFNULL(_$REMARK, '')
        , CALLTIME(), CALLEMP(), CALLPRG()
      );
    ELSE
      UPDATE TQMJUDGE
        SET JUDGEDATE = _$JUDGEDATE
          , JUDGETP = _$JUDGETP
          , JUDGEBADTP = _$JUDGEBADTP
          , OSCCUSTCD = _$OSCCUSTCD
          , BADCD = IFNULL(_$BADCD, '')
          , JUDGEQTY = _$JUDGEQTY
          , EMPCD = _$EMPCD
          , REMARK = IFNULL(_$REMARK, '')
          , MTIME = CALLTIME()
          , MEMP = CALLEMP()
          , MPRG = CALLPRG()
        WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;
    END IF;

    -- 2026-12-02 판정 즉시 창고이동 (양품 / 불량-2공장 / 불량-외주). 재작업·불량-1공장은 이동하지 않는다
    SET _$INWARE = '';

    IF _$JUDGETP = 'GOOD' THEN
      SET _$INWARE = IF(_$WARECD = '04S230_N', '04S200_N', '04S131_N');   -- 제품불량창고 → 제품창고, 그 외 → 재공품창고
    ELSEIF _$JUDGETP = 'BAD' AND _$JUDGEBADTP = 'OSC' THEN
      SET _$INWARE = '04U030_N';                                          -- 외주불량창고
    ELSEIF _$JUDGETP = 'BAD' AND _$JUDGEBADTP = 'FAC2' THEN
      SET _$INWARE = '04U001_N';                                          -- 폐기창고
    END IF;

    IF _$INWARE <> '' THEN
      CALL IO_MOVELOT_WARE(_$JUDGEDATE, _$WARECD, _$INWARE, '026', '026', CONCAT(_$LOTKEY, '»'), CONCAT(_$JUDGEQTY, '»'));

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;

      SET _$MOVEGROUP = @MOVEGROUPKEY;
      SET _$ETCOUTKEY = '';

      -- 2026-12-08 ERP 창고이동(WORK) I 송신 (기타출고보다 먼저). 양품전환 반제품 WORK_60 / 제품 WORK_61, 외주불량·사내불량 WORK_50
      CALL IO_ERP_INTERFACE(IF(_$JUDGETP = 'GOOD', IF(_$WARECD = '04S230_N', 'WORK_61', 'WORK_60'), 'WORK_50'), _$MOVEGROUP, 'I');

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;

      -- 불량-2공장 : 폐기창고에서 바로 기타출고 (불량폐기) → 수량 0
      IF _$INWARE = '04U001_N' THEN
        SET _$ITEMID = (SELECT COMLOT.ITEMID FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = _$WARECD LIMIT 1);

        CALL IO_ETC_OUT_WARE(_$ITEMID, _$JUDGEDATE, 'LE200901', _$EMPCD, '부적합 판정 불량폐기(사내불량)'
                           , '04U001_N', CONCAT(_$LOTKEY, '»'), CONCAT(_$JUDGEQTY, '»'));

        IF IFNULL(@ERRMSG, '') <> '' THEN
          LEAVE PROC;
        END IF;

        SET _$ETCOUTKEY = IFNULL(@ETCOUTKEY, '');
      END IF;

      UPDATE TQMJUDGE
        SET PROCYN = 'Y'
          , GROUPKEY = _$MOVEGROUP
          , ETCOUTKEY = _$ETCOUTKEY
          , MTIME = CALLTIME()
          , MEMP = CALLEMP()
          , MPRG = CALLPRG()
        WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;
    END IF;
    SET _$PRINTKEYS = CONCAT(_$PRINTKEYS, IF(_$PRINTKEYS = '', '', ','), _$JUDGEKEY);
  END WHILE;

  -- 2026-12-07 재작업 종료: 재작업 후 판정수량 합이 재작업수량 이상이거나 불량재고가 0 이면 종료(E)
  UPDATE TQMREWORK
     SET TQMREWORK.REWORKSTT = 'E'
       , TQMREWORK.MTIME = CALLTIME()
       , TQMREWORK.MEMP = CALLEMP()
       , TQMREWORK.MPRG = CALLPRG()
   WHERE TQMREWORK.REWORKSTT = 'D'
     AND FIND_IN_SET(TQMREWORK.LOTKEY, REPLACE($LOTKEY_LIST, '»', ',')) > 0
     AND (   IFNULL((SELECT SUM(TQMJUDGE.JUDGEQTY) FROM TQMJUDGE WHERE TQMJUDGE.REWORKKEY = TQMREWORK.REWORKKEY), 0) >= TQMREWORK.REWORKQTY
          OR IFNULL((SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = TQMREWORK.LOTKEY AND COMLOT.WARECD = TQMREWORK.WARECD), 0) <= 0);

  -- 저장한 판정키 (화면에서 공정이동표 출력에 씀)
  SELECT _$PRINTKEYS AS JUDGEKEYS;

-- ****************************************************************************
WHEN 'DELETE_JUDGE' THEN  -- 판정 삭제

  IF IFNULL($JUDGEKEY_LIST, '') = '' THEN
    CALL COMERR('삭제할 판정을 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 삭제 권한자 (시스템관리 > 사용자ID관리 '판정삭제권한', 로그인 ID 기준)
  SET _$DELYN = IFNULL((SELECT SYSUSER.JUDGEDELYN FROM SYSUSER WHERE SYSUSER.USERID = CALLEMP()), 'N');

  -- 1. 먼저 전부 확인 (쓰기 전에)
  SET _$JUDGEKEY_LIST = $JUDGEKEY_LIST;

  WHILE LENGTH(_$JUDGEKEY_LIST) > 0 DO
    CALL COMSPLIT(_$JUDGEKEY_LIST, _$JUDGEKEY);

    IF NOT EXISTS (SELECT 1 FROM TQMJUDGE WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY) THEN
      CALL COMERR(CONCAT('판정이력이 없습니다. 다시 조회하세요.', '\n- 판정키: ', _$JUDGEKEY));
      LEAVE PROC;
    END IF;

    SELECT TQMJUDGE.LOTKEY, TQMJUDGE.WARECD, TQMJUDGE.JUDGEDATE, TQMJUDGE.JUDGETP, TQMJUDGE.JUDGEBADTP
         , TQMJUDGE.PROCYN, TQMJUDGE.GROUPKEY, TQMJUDGE.JUDGEQTY, TQMJUDGE.CONFIRMDATE
         , IF(TQMJUDGE.JUDGEBADTP = 'OSC' AND IFNULL(TQMJUDGE.OSCCUSTCD, '') <> '', TQMJUDGE.OSCCUSTCD
             , IFNULL((SELECT MAX(OSCRST.CUSTCD)
                         FROM OSCRSTLOT
                         INNER JOIN OSCRST ON OSCRST.OSCRSTKEY = OSCRSTLOT.OSCRSTKEY
                        WHERE OSCRSTLOT.LOTKEY = TQMJUDGE.LOTKEY), TQMJUDGE.JUDGEBADTP))
      INTO _$LOTKEY, _$WARECD, _$JUDGEDATE, _$JUDGETP, _$JUDGEBADTP, _$PROCYN, _$GROUPKEY, _$JUDGEQTY, _$CONFIRMDATE, _$CUSTCD
      FROM TQMJUDGE
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;

    -- 후처리 안 된 판정은 예전처럼 바로 삭제할 수 있다
    IF _$PROCYN = 'Y' THEN
      -- 판정 때 이동한 그대로(양품·불량-2공장·불량-외주)인 판정만. 다른 화면에서 후처리한 판정은 되돌릴 수 없다
      IF IFNULL(_$GROUPKEY, '') = ''
         OR NOT (_$JUDGETP = 'GOOD' OR (_$JUDGETP = 'BAD' AND _$JUDGEBADTP IN ('OSC', 'FAC2'))) THEN
        CALL COMERR(CONCAT('다른 화면에서 후처리된 판정은 삭제할 수 없습니다.', '\n- 판정일자: ', _$JUDGEDATE, '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      IF _$DELYN <> 'Y' THEN
        CALL COMERR(CONCAT('후처리된 판정은 삭제 권한자만 삭제할 수 있습니다.'
                          , '\n시스템관리 > 사용권한관리 > 사용자ID관리에서 판정삭제권한을 체크하세요.'));
        LEAVE PROC;
      END IF;

      IF TRIM(IFNULL($DELREASON, '')) = '' THEN
        CALL COMERR('후처리된 판정을 삭제하려면 삭제 사유를 입력하세요.');
        LEAVE PROC;
      END IF;

      -- 기간: ERP 마감된 판정일자는 삭제할 수 없다 (판정 때 이동·기타출고 일자 = 판정일자)
      IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = _$JUDGEDATE) THEN
        CALL COMERR(CONCAT('ERP에서 마감된 일자의 판정은 삭제할 수 없습니다. (', _$JUDGEDATE, ')', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      IF IFNULL(_$CONFIRMDATE, '') <> '' THEN
        CALL COMERR(CONCAT('확정된 판정입니다. 부적합 판정조회에서 확정취소를 먼저 하세요.', '\n- 판정일자: ', _$JUDGEDATE, '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      -- 클레임이 등록된 귀책처·발생월이면 막는다 (클레임 수량이 어긋남)
      IF _$JUDGETP = 'BAD' AND _$JUDGEBADTP IN ('FAC1', 'OSC')
         AND EXISTS (SELECT 1 FROM TQMCLAIM WHERE TQMCLAIM.CLAIMMONTH = LEFT(_$JUDGEDATE, 7) AND TQMCLAIM.CUSTCD = _$CUSTCD) THEN
        CALL COMERR(CONCAT('이미 클레임이 등록된 판정입니다. 협력사 클레임등록(TQM3001_R01)을 먼저 확인하세요.'
                          , '\n- 판정일자: ', _$JUDGEDATE, '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      -- 이동한 재고가 그대로 있어야 되돌릴 수 있다 (폐기는 기타출고를 되돌린 뒤 복원되므로 제외)
      IF NOT (_$JUDGETP = 'BAD' AND _$JUDGEBADTP = 'FAC2') THEN
        SET _$MOVEWARE = IF(_$JUDGETP = 'GOOD', IF(_$WARECD = '04S230_N', '04S200_N', '04S131_N'), '04U030_N');   -- 판정 때 이동한 창고
        SET _$LOTQTY = IFNULL((SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = _$MOVEWARE), 0);

        IF _$LOTQTY < _$JUDGEQTY THEN
          CALL COMERR(CONCAT('이동한 재고가 판정수량보다 적어 되돌릴 수 없습니다. 이미 사용·이동되었을 수 있습니다.'
                            , '\n- 로트번호: ', _$LOTKEY
                            , '\n- 이동창고 재고: ', FORMAT(_$LOTQTY, 0)
                            , '\n- 판정수량: ', FORMAT(_$JUDGEQTY, 0)));
          LEAVE PROC;
        END IF;
      END IF;
    END IF;
  END WHILE;

  -- 2. 삭제
  SET _$JUDGEKEY_LIST = $JUDGEKEY_LIST;

  WHILE LENGTH(_$JUDGEKEY_LIST) > 0 DO
    CALL COMSPLIT(_$JUDGEKEY_LIST, _$JUDGEKEY);

    SELECT TQMJUDGE.PROCYN, TQMJUDGE.GROUPKEY, TQMJUDGE.ETCOUTKEY, IFNULL(TQMJUDGE.REWORKKEY, '')
      INTO _$PROCYN, _$GROUPKEY, _$ETCOUTKEY, _$REWORKKEY
      FROM TQMJUDGE
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;

    IF _$PROCYN = 'Y' THEN
      -- 2-1. 폐기 기타출고 취소 : ERP 에 I 를 보낸 건만 D, 출고이력 삭제, 폐기창고 재고 복원
      IF IFNULL(_$ETCOUTKEY, '') <> '' THEN
        IF EXISTS (SELECT 1 FROM IF_MES_SNS_FAC2.FAC2_ERP_IF_ETC WHERE FLAG = 'OUT' AND (MESKEY = _$ETCOUTKEY OR (MESKEY = '' AND ETCNO = CONCAT('2MES', _$ETCOUTKEY))) AND IF_TYPE = 'I') THEN
          CALL IO_ERP_INTERFACE('ETC_OUT', _$ETCOUTKEY, 'D');

          IF IFNULL(@ERRMSG, '') <> '' THEN
            LEAVE PROC;
          END IF;
        END IF;

        UPDATE COMLOT
          INNER JOIN COMOUTLOT ON COMOUTLOT.LOTKEY = COMLOT.LOTKEY AND COMOUTLOT.WARECD = COMLOT.WARECD
           SET COMLOT.LOTQTY = COMLOT.LOTQTY + COMOUTLOT.OUTQTY
             , COMLOT.MTIME = CALLTIME()
             , COMLOT.MEMP = CALLEMP()
             , COMLOT.MPRG = CALLPRG()
         WHERE COMOUTLOT.OUTKEY = _$ETCOUTKEY;

        DELETE FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$ETCOUTKEY;
        DELETE FROM COMOUT WHERE COMOUT.OUTKEY = _$ETCOUTKEY;
      END IF;

      -- 2-2. 판정 때 한 창고이동 되돌림 (이동창고 → 불량창고)
      IF IFNULL(_$GROUPKEY, '') <> '' THEN
        CALL IO_MOVELOT_WARE_DEL(CONCAT(_$GROUPKEY, '»'));

        IF IFNULL(@ERRMSG, '') <> '' THEN
          LEAVE PROC;
        END IF;
      END IF;

      -- 2-3. 삭제 이력 보관 (판정 내용 + 사유)
      INSERT INTO TQMJUDGEDEL (
          JUDGEKEY, JUDGEDATE, LOTKEY, WARECD, ITEMID, JUDGETP, JUDGEBADTP, OSCCUSTCD, BADCD, JUDGEQTY, EMPCD
        , PROCYN, GROUPKEY, ETCOUTKEY, REMARK, JRTIME, JREMP, DELREASON, RTIME, REMP, RPRG)
        SELECT
            TQMJUDGE.JUDGEKEY, TQMJUDGE.JUDGEDATE, TQMJUDGE.LOTKEY, TQMJUDGE.WARECD, TQMJUDGE.ITEMID, TQMJUDGE.JUDGETP
          , TQMJUDGE.JUDGEBADTP, TQMJUDGE.OSCCUSTCD, TQMJUDGE.BADCD, TQMJUDGE.JUDGEQTY, TQMJUDGE.EMPCD
          , TQMJUDGE.PROCYN, TQMJUDGE.GROUPKEY, TQMJUDGE.ETCOUTKEY, TQMJUDGE.REMARK, TQMJUDGE.RTIME, TQMJUDGE.REMP
          , TRIM($DELREASON), CALLTIME(), CALLEMP(), CALLPRG()
          FROM TQMJUDGE
          WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;
    END IF;

    -- 2-4. 판정이력 삭제 (불량창고 재고가 돌아오고 이력이 없어져 미판정수량이 복원된다)
    DELETE FROM TQMJUDGE WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;

    -- 2-5. 2026-12-07 재작업 후 판정이었으면 재작업 종료(E)를 완료(D)로 되돌린다 (다시 판정할 수 있게)
    IF _$REWORKKEY <> '' THEN
      UPDATE TQMREWORK
         SET TQMREWORK.REWORKSTT = 'D'
           , TQMREWORK.MTIME = CALLTIME()
           , TQMREWORK.MEMP = CALLEMP()
           , TQMREWORK.MPRG = CALLPRG()
       WHERE TQMREWORK.REWORKKEY = _$REWORKKEY
         AND TQMREWORK.REWORKSTT = 'E';
    END IF;
  END WHILE;

-- ****************************************************************************
WHEN 'SAVE_REWORK' THEN  -- 2026-12-07 재작업 대상 지정 (판정이력은 만들지 않는다)

  IF IFNULL($LOTKEY_LIST, '') = '' THEN
    CALL COMERR('재작업할 로트를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($REWORKDATE, '') = '' THEN
    CALL COMERR('지정일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 지정일자는 YYYY-MM-DD 형식의 실제 날짜이고 오늘보다 미래일 수 없다
  IF IFNULL(DATE_FORMAT(STR_TO_DATE($REWORKDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $REWORKDATE THEN
    CALL COMERR(CONCAT('지정일자 형식이 올바르지 않습니다. [', $REWORKDATE, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  IF $REWORKDATE > GETDATE() THEN
    CALL COMERR(CONCAT('지정일자는 오늘보다 미래일 수 없습니다. [', $REWORKDATE, ']'));
    LEAVE PROC;
  END IF;

  IF IFNULL($EMPCD, '') = '' THEN
    CALL COMERR('지정자를 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 1. 로트마다 확인 (쓰기 전에 전부)
  SET _$LOTKEY_LIST = $LOTKEY_LIST;
  SET _$WARECD_LIST = $WARECD_LIST;
  SET _$REWORKQTY_LIST = $REWORKQTY_LIST;

  WHILE LENGTH(_$LOTKEY_LIST) > 0 DO
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT(_$WARECD_LIST, _$WARECD);
    CALL COMSPLIT(_$REWORKQTY_LIST, _$REWORKQTY_TXT);
    -- 2026-12-10 재작업수량이 숫자가 아니면 DB 오류 대신 안내 (빈값은 아래 '재작업수량을 입력하세요' 에서)
    IF IFNULL(_$REWORKQTY_TXT, '') <> '' AND _$REWORKQTY_TXT NOT REGEXP '^[0-9]+(\\.[0-9]+)?$' THEN
      CALL COMERR(CONCAT('재작업수량이 올바르지 않습니다. [', _$REWORKQTY_TXT, ']'));
      LEAVE PROC;
    END IF;

    SET _$REWORKQTY = CAST(IF(IFNULL(_$REWORKQTY_TXT, '') = '', '0', _$REWORKQTY_TXT) AS DECIMAL(20, 8));

    IF IFNULL(_$LOTKEY, '') = '' OR IFNULL(_$WARECD, '') = '' THEN
      CALL COMERR('로트번호가 없는 줄이 있습니다. 다시 조회하세요.');
      LEAVE PROC;
    END IF;

    -- 현장 화면(TML3001_R01)이 재공불량창고만 보므로 재공불량창고 로트만 지정한다
    IF _$WARECD <> '04S130_N' THEN
      CALL COMERR(CONCAT('재작업은 재공불량창고 로트만 지정할 수 있습니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF _$REWORKQTY <= 0 THEN
      CALL COMERR(CONCAT('재작업수량을 입력하세요.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT 1
                 FROM TQMREWORK
                WHERE TQMREWORK.LOTKEY = _$LOTKEY
                  AND TQMREWORK.WARECD = _$WARECD
                  AND TQMREWORK.REWORKSTT IN ('R', 'D')) THEN
      CALL COMERR(CONCAT('이미 재작업 중(대상·완료)인 로트입니다. 판정이 끝난 뒤 다시 지정하세요.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 미판정수량 = 재고 - 후처리 안 된 판정수량
    SET _$LOTQTY = IFNULL((SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = _$WARECD), 0);
    SET _$SUMQTY = IFNULL((SELECT SUM(TQMJUDGE.JUDGEQTY)
                             FROM TQMJUDGE
                            WHERE TQMJUDGE.LOTKEY = _$LOTKEY
                              AND TQMJUDGE.WARECD = _$WARECD
                              AND TQMJUDGE.PROCYN = 'N'), 0);

    IF _$REWORKQTY > _$LOTQTY - _$SUMQTY THEN
      CALL COMERR(CONCAT('재작업수량이 미판정수량을 넘습니다.'
                        , '\n- 로트번호: ', _$LOTKEY
                        , '\n- 미판정수량: ', FORMAT(_$LOTQTY - _$SUMQTY, 0)
                        , '\n- 재작업수량: ', FORMAT(_$REWORKQTY, 0)));
      LEAVE PROC;
    END IF;
  END WHILE;

  -- 2. 저장
  SET _$LOTKEY_LIST = $LOTKEY_LIST;
  SET _$WARECD_LIST = $WARECD_LIST;
  SET _$REWORKQTY_LIST = $REWORKQTY_LIST;

  WHILE LENGTH(_$LOTKEY_LIST) > 0 DO
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT(_$WARECD_LIST, _$WARECD);
    CALL COMSPLIT(_$REWORKQTY_LIST, _$REWORKQTY_TXT);

    INSERT INTO TQMREWORK (
        REWORKKEY, LOTKEY, WARECD, ITEMID, REWORKQTY
      , REWORKDATE, EMPCD, REWORKDESC, REWORKSTT
      , RTIME, REMP, RPRG)
    SELECT
        GETKEY('REWORKKEY'), COMLOT.LOTKEY, COMLOT.WARECD, COMLOT.ITEMID, CAST(_$REWORKQTY_TXT AS DECIMAL(20, 8))
      , $REWORKDATE, $EMPCD, TRIM(IFNULL($REWORKDESC, '')), 'R'
      , CALLTIME(), CALLEMP(), CALLPRG()
    FROM COMLOT
    WHERE COMLOT.LOTKEY = _$LOTKEY
      AND COMLOT.WARECD = _$WARECD
    LIMIT 1;
  END WHILE;

-- ****************************************************************************
WHEN 'CANCEL_REWORK' THEN  -- 2026-12-07 재작업 지정 취소 (현장 완료 전만)

  IF IFNULL($REWORKKEY_LIST, '') = '' THEN
    CALL COMERR('지정 취소할 재작업 로트를 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 1. 확인
  SET _$REWORKKEY_LIST = $REWORKKEY_LIST;

  WHILE LENGTH(_$REWORKKEY_LIST) > 0 DO
    CALL COMSPLIT(_$REWORKKEY_LIST, _$REWORKKEY);

    SET _$REWORKSTT = NULL;
    SELECT TQMREWORK.REWORKSTT, TQMREWORK.LOTKEY
      INTO _$REWORKSTT, _$LOTKEY
      FROM TQMREWORK
     WHERE TQMREWORK.REWORKKEY = _$REWORKKEY;

    IF _$REWORKSTT IS NULL THEN
      CALL COMERR('재작업 지정 이력이 없습니다. 다시 조회하세요.');
      LEAVE PROC;
    END IF;

    IF _$REWORKSTT <> 'R' THEN
      CALL COMERR(CONCAT('현장에서 재작업 완료한 로트는 지정 취소할 수 없습니다.'
                        , '\n현장 불량 양품전환 화면의 [완료 취소] 를 먼저 하세요.'
                        , '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;
  END WHILE;

  -- 2. 삭제
  SET _$REWORKKEY_LIST = $REWORKKEY_LIST;

  WHILE LENGTH(_$REWORKKEY_LIST) > 0 DO
    CALL COMSPLIT(_$REWORKKEY_LIST, _$REWORKKEY);

    DELETE FROM TQMREWORK
     WHERE TQMREWORK.REWORKKEY = _$REWORKKEY
       AND TQMREWORK.REWORKSTT = 'R';
  END WHILE;

-- ****************************************************************************
-- 공정이동표 (판정 1건에 1장, 리포트 TQM2001.exe R01)
-- 양식·로트추적은 TML2010_R01 PRINT_MOVE 와 같고, 수량은 판정수량, 로트추적 첫 줄은 판정이력
-- ****************************************************************************
WHEN 'PRINT_MOVE' THEN  -- 판정 공정이동표

  IF IFNULL($JUDGEKEY_LIST, '') = '' THEN
    CALL COMERR('판정키가 없습니다.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT TQMJUDGE.JUDGEKEY
                   FROM TQMJUDGE
                   WHERE TQMJUDGE.JUDGEKEY = $JUDGEKEY_LIST) THEN
    CALL COMERR(CONCAT('판정이력이 없습니다.', '\n- 판정키: ', $JUDGEKEY_LIST));
    LEAVE PROC;
  END IF;

  -- 0. 생산품·생산정보·로트 (수량은 판정수량)
  SELECT
      MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , '' AS HEATNO       -- TML2010_R01 과 같이 아직 빈값
    , '' AS HEATLOTKEY
    , IFNULL(PRDWORK.WORKDATE, IFNULL(COMLOT.PRDDATE, '')) AS PRDDATE
    , IFNULL(MSTEMP.EMPNM, IFNULL(PRDRST.EMPCD, '')) AS EMPNM
    , IFNULL(LEFT(PRDRST.RSTTIME, 16), '') AS RSTTIME
    , TQMJUDGE.LOTKEY
    , IF(MSTITEM.ITEMCG IN ('DM100300', 'DM100200')   -- 2026-12-03 원자재·상품은 거래처명
       , IFNULL(GPCD('CUSTCD', (SELECT C.CUSTCD FROM COMLOT AS C WHERE C.LOTKEY = TQMJUDGE.LOTKEY AND IFNULL(C.CUSTCD, '') <> '' ORDER BY C.CRTTIME LIMIT 1)), '')
       , IFNULL(MSTLINE.LINENM, IFNULL(PRDRST.LINECD, ''))) AS LINENM
    , IFNULL(MSTPRC.PRCNM, '') AS PRCNM
    , IFNULL(MSTLINE_EQM.EQMNM, '') AS EQMNM
    , IFNULL(GPCD('DM150', MSTITEM.ITEMUNIT), '') AS UNITNM
    , FORMAT(TQMJUDGE.JUDGEQTY, 0) AS QTY
    , IFNULL((SELECT MSTEMP.EMPNM FROM MSTEMP WHERE MSTEMP.EMPCD = $EMPCD LIMIT 1), $EMPCD) AS PRINTEMPNM
    , CALLTIME() AS PRINTTIME
  FROM TQMJUDGE
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = TQMJUDGE.ITEMID
  LEFT JOIN COMLOT
    ON COMLOT.LOTKEY = TQMJUDGE.LOTKEY
   AND COMLOT.WARECD = TQMJUDGE.WARECD
  LEFT JOIN PRDRSTLOT
    ON PRDRSTLOT.LOTKEY = TQMJUDGE.LOTKEY
  LEFT JOIN PRDRST
    ON PRDRST.PRDRSTKEY = PRDRSTLOT.PRDRSTKEY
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
  WHERE TQMJUDGE.JUDGEKEY = $JUDGEKEY_LIST
  LIMIT 1
  ;

  -- 1. 로트추적: 첫 줄은 판정이력, 그 다음 판정한 로트부터 투입로트를 거슬러 원소재까지
  --    (TML2010_R01 PRINT_MOVE 와 같은 방식: 사내 실적 PRDRSTLOT → PRDRSTUSE, 외주 실적 OSCRSTLOT → OSCRSTUSE, 둘 다 없으면 원소재)
  DROP TABLE IF EXISTS TEMP_TRACE;
  CREATE TEMPORARY TABLE TEMP_TRACE (
    SEQ    INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    LVL    INT NOT NULL,
    LOTKEY VARCHAR(100) NOT NULL,
    RSTTP  VARCHAR(1) NOT NULL,     -- J 판정, P 사내, O 외주, '' 원소재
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

  -- 판정이력 (첫 줄)
  INSERT INTO TEMP_TRACE (LVL, LOTKEY, RSTTP, RSTKEY)
  SELECT -1, TQMJUDGE.LOTKEY, 'J', TQMJUDGE.JUDGEKEY
  FROM TQMJUDGE
  WHERE TQMJUDGE.JUDGEKEY = $JUDGEKEY_LIST;

  -- 판정한 로트를 만든 실적 (사내 → 외주 → 원소재 순으로 찾음)
  INSERT INTO TEMP_CUR (LOTKEY, RSTTP, RSTKEY)
  SELECT
      JUDGELOT.LOTKEY
    , IF(JUDGELOT.PRDRSTKEY <> '', 'P', IF(JUDGELOT.OSCRSTKEY <> '', 'O', ''))
    , IF(JUDGELOT.PRDRSTKEY <> '', JUDGELOT.PRDRSTKEY, JUDGELOT.OSCRSTKEY)
  FROM (SELECT
            TQMJUDGE.LOTKEY
          , IFNULL((SELECT PRDRSTLOT.PRDRSTKEY FROM PRDRSTLOT WHERE PRDRSTLOT.LOTKEY = TQMJUDGE.LOTKEY LIMIT 1), '') AS PRDRSTKEY
          , IFNULL((SELECT OSCRSTLOT.OSCRSTKEY FROM OSCRSTLOT WHERE OSCRSTLOT.LOTKEY = TQMJUDGE.LOTKEY LIMIT 1), '') AS OSCRSTKEY
        FROM TQMJUDGE
        WHERE TQMJUDGE.JUDGEKEY = $JUDGEKEY_LIST) AS JUDGELOT;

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

  -- 품번, 작업장(판정 = 품질판정, 사내 = 작업장명, 외주 = 외주처명), 공정(판정 = 판정유형(불량구분), 사내 = 실적공정, 외주 = 로트의 공정)
  -- 원소재는 품번·로트번호만
  SELECT
      TEMP_TRACE.SEQ AS NO
    , IFNULL(MSTITEM.ITEMCD, '') AS ITEMCD
    , CASE
        WHEN TEMP_TRACE.RSTTP = 'J' THEN '품질판정'
        WHEN MSTITEM.ITEMCG IN ('DM100300', 'DM100200')   -- 2026-12-03 원자재·상품은 거래처명
          THEN IFNULL(GPCD('CUSTCD', (SELECT C.CUSTCD FROM COMLOT AS C WHERE C.LOTKEY = TEMP_TRACE.LOTKEY AND IFNULL(C.CUSTCD, '') <> '' ORDER BY C.CRTTIME LIMIT 1)), '')
        WHEN TEMP_TRACE.RSTTP = 'P' THEN IFNULL(MSTLINE.LINENM, PRDRST.LINECD)
        WHEN TEMP_TRACE.RSTTP = 'O' THEN IFNULL(MSTCUST.CUSTNM, OSCRST.CUSTCD)
      ELSE '' END AS LINENM
    , CASE
        WHEN TEMP_TRACE.RSTTP = 'J' THEN CONCAT(IFNULL(GPCD('JUDGETP', TQMJUDGE.JUDGETP), TQMJUDGE.JUDGETP)
                                               , IF(TQMJUDGE.JUDGEBADTP = '', ''
                                                   , CONCAT('(', IFNULL(GPCD('JUDGEBADTP', TQMJUDGE.JUDGEBADTP), TQMJUDGE.JUDGEBADTP), ')')))
        WHEN TEMP_TRACE.RSTTP = '' THEN ''
      ELSE IFNULL(MSTPRC.PRCNM, '') END AS PRCNM
    , TEMP_TRACE.LOTKEY
  FROM TEMP_TRACE
  LEFT JOIN TQMJUDGE
    ON TEMP_TRACE.RSTTP = 'J'
   AND TQMJUDGE.JUDGEKEY = TEMP_TRACE.RSTKEY
  LEFT JOIN PRDRST
    ON TEMP_TRACE.RSTTP = 'P'
   AND PRDRST.PRDRSTKEY = TEMP_TRACE.RSTKEY
  LEFT JOIN OSCRST
    ON TEMP_TRACE.RSTTP = 'O'
   AND OSCRST.OSCRSTKEY = TEMP_TRACE.RSTKEY
  LEFT JOIN MSTITEM
    ON MSTITEM.ITEMID = COALESCE(TQMJUDGE.ITEMID, PRDRST.ITEMID, OSCRST.ITEMID, (SELECT COMLOT.ITEMID FROM COMLOT WHERE COMLOT.LOTKEY = TEMP_TRACE.LOTKEY LIMIT 1))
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
END CASE;  END