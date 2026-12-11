CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TQM2001_S01(
-- *****************************************************************************
-- Comment: 부적합 판정조회 (품질팀)
--          ) LIST: 판정일자 기준 부적합 판정이력(TQMJUDGE)과 후처리 여부
--          ) 후처리 후 재고가 불량창고에서 다른 창고로 옮겨지면 판정등록(TQM2001_R01)에서는 안 보이므로
--            판정이력 자체를 조회한다
--          ) 후처리 일시·화면은 따로 남기는 컬럼이 없어 후처리된 판정의 MTIME·MPRG 를 보여준다
--            (후처리된 판정은 수정·삭제가 막혀 있으므로 마지막 수정 = 후처리)
--            후처리화면은 SYSPRG.PRGNM, SYSPRG 에 없으면 화면코드 그대로
--          ) CONFIRM        : 외주불량 확정 (2026-12-02). 판정 때 외주불량창고(04U030_N)로 옮긴 재고를 폐기창고(04U001_N)로 옮기고
--                             폐기창고에서 자동 기타출고(불량폐기 LE200901, ERP 기타출고 송신) → 수량 0
--          ) CANCEL_CONFIRM : 확정취소. 기타출고(ERP 에는 D)와 폐기창고 이동을 되돌려 외주불량창고로 복원.
--                             ERP 마감된 일자면 기타출고 D 송신이 막혀 취소할 수 없다
-- Create: 2026-11-12
-- Modify: 2026-11-12 현재 재고위치(NOWWARE) 삭제, 후처리화면을 화면명(SYSPRG.PRGNM)으로 표시
--         2026-12-02 김영철 LIST 에 상태(STATUSNM)·현재창고(NOWWARENM)·확정일자·확정자·행 색 추가, CONFIRM·CANCEL_CONFIRM 추가
--                           (파라미터 $JUDGEKEY_LIST·$CONFIRMDATE·$EMPCD_CONFIRM 추가)
--         2026-12-03 김영철 CONFIRM: 폐기창고 이동 후 ERP 창고이동(WORK_50, MOV_BC LE300200 / ENT_BC LE920500) 송신 추가 (기타출고보다 먼저). 파라미터 변경 없음
--         2026-12-07 김영철 CANCEL_JUDGE(판정삭제) 추가했다가 같은 날 삭제 → 판정삭제는 판정등록(TQM2001_R01) DELETE_JUDGE 로 이동
--                           (삭제 권한자·사유·삭제 이력·ERP 마감 확인). 파라미터 변경 없음
--         2026-12-07 김영철 LIST 에 입고창고(INWARENM)·외주처코드(OSCCUSTCD)·거래처명(OSCCUSTNM) 추가. 파라미터 변경 없음
--         2026-12-10 김영철 예외처리 보강 - LIST 판정일자 형식 확인, CONFIRM 확정일자 형식·미래일자·판정일자 이전 차단, 확정자 존재 확인, 판정 행 잠금(FOR UPDATE)으로 동시 확정·같은 판정 중복 방지,
--                           CANCEL_CONFIRM 판정 행 잠금, 폐기창고 재고 행이 없으면 확정취소 차단. 파라미터 변경 없음
--         2026-12-11 김영철 CANCEL_CONFIRM 에 권한(SYSUSER.JUDGEDELYN 판정삭제권한자만)·취소 사유 필수·취소 이력(TQMJUDGECFCAN) 추가
--                           (파라미터 $CANCELREASON 추가, SYSTEM_PARAMETERS 갱신 필요)
-- *****************************************************************************
  IN $SDATE VARCHAR(10),          -- 판정일자 시작
  IN $EDATE VARCHAR(10),          -- 판정일자 종료
  IN $JUDGETP VARCHAR(100),       -- 판정유형 (공통코드 JUDGETP)
  IN $PROCYN VARCHAR(1),          -- 후처리여부 ('' 전체, N 미처리, Y 처리완료)
  IN $ITEMCG VARCHAR(100),        -- 품목유형 (공통코드 DM100)
  IN $ITEMID VARCHAR(100),        -- 품목ID
  IN $JUDGEKEY_LIST MEDIUMTEXT,   -- 확정·확정취소할 판정키 목록
  IN $CONFIRMDATE VARCHAR(10),    -- 확정일자
  IN $EMPCD_CONFIRM VARCHAR(100), -- 확정자
  IN $CANCELREASON VARCHAR(1000), -- 확정취소 사유
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$KEY_LIST MEDIUMTEXT;
  DECLARE _$JUDGEKEY VARCHAR(100);
  DECLARE _$LOTKEY VARCHAR(100);
  DECLARE _$ITEMID VARCHAR(100);
  DECLARE _$QTY DECIMAL(20, 8);
  DECLARE _$LOTQTY DECIMAL(20, 8);
  DECLARE _$GROUPKEY VARCHAR(100);
  DECLARE _$ETCOUTKEY VARCHAR(100);
  DECLARE _$CONFGROUPKEY VARCHAR(100);
  DECLARE _$WARECD VARCHAR(100);
  DECLARE _$JUDGEDATE VARCHAR(10);
  DECLARE _$JUDGETP VARCHAR(100);
  DECLARE _$JUDGEBADTP VARCHAR(100);
  DECLARE _$PROCYN VARCHAR(1);
  DECLARE _$CONFIRMDATE VARCHAR(10);
  DECLARE _$CUSTCD VARCHAR(100);
  DECLARE _$MOVEWARE VARCHAR(100);
  DECLARE _$DELYN VARCHAR(1);   -- 확정취소 권한자 여부
-- *****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST' THEN  -- 부적합 판정이력

  IF $SDATE = '' OR $EDATE = '' THEN
    CALL COMERR('판정일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 판정일자 형식 확인
  IF IFNULL(DATE_FORMAT(STR_TO_DATE($SDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $SDATE
     OR IFNULL(DATE_FORMAT(STR_TO_DATE($EDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $EDATE THEN
    CALL COMERR(CONCAT('판정일자 형식이 올바르지 않습니다. [', $SDATE, ' ~ ', $EDATE, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  SELECT
      TQMJUDGE.JUDGEDATE, TQMJUDGE.JUDGETP, TQMJUDGE.JUDGEBADTP, TQMJUDGE.BADCD
    , IFNULL(MSTBAD.BADNM, '') AS BADNM
    , TQMJUDGE.LOTKEY, MSTITEM.ITEMCG, MSTITEM.ITEMCD, MSTITEM.ITEMNM, MSTITEM.ITEMSPEC
    , IFNULL(MSTWARE.WARENM, TQMJUDGE.WARECD) AS WARENM
    , TQMJUDGE.JUDGEQTY
    , TQMJUDGE.EMPCD
    , IFNULL(MSTEMP.EMPNM, '') AS EMPNM
    , TQMJUDGE.REMARK
    , TQMJUDGE.PROCYN
    , IF(TQMJUDGE.PROCYN = 'Y', LEFT(TQMJUDGE.MTIME, 16), '') AS PROCTIME
    , IF(TQMJUDGE.PROCYN = 'Y'
       , IFNULL((SELECT SYSPRG.PRGNM FROM SYSPRG WHERE SYSPRG.PRGCD = TQMJUDGE.MPRG LIMIT 1), TQMJUDGE.MPRG)
       , '') AS PROCPRGNM
    -- 상태·현재창고 (2026-12-02 판정 즉시 창고이동)
    , CASE
        WHEN TQMJUDGE.PROCYN = 'N' THEN '미처리'
        WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'OSC' THEN IF(TQMJUDGE.CONFIRMDATE <> '', '확정(폐기)', '확정대기')
        WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'FAC2' THEN '폐기완료'
        WHEN TQMJUDGE.JUDGETP = 'GOOD' THEN '양품이동'
        ELSE '후처리완료'
      END AS STATUSNM
    , IFNULL((SELECT W.WARENM
                FROM MSTWARE AS W
               WHERE W.WARECD = CASE
                                  WHEN TQMJUDGE.PROCYN = 'N' THEN TQMJUDGE.WARECD
                                  WHEN TQMJUDGE.JUDGETP = 'GOOD' THEN IF(TQMJUDGE.WARECD = '04S230_N', '04S200_N', '04S131_N')
                                  WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'OSC' THEN IF(TQMJUDGE.CONFIRMDATE <> '', '04U001_N', '04U030_N')
                                  WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'FAC2' THEN '04U001_N'
                                  ELSE ''
                                END), '') AS NOWWARENM
    -- 2026-12-07 입고창고(판정 때 이동한 창고, 이동 없으면 빈칸)·외주처코드·거래처명(외주처명). 출고창고는 판정창고(WARENM)
    , IFNULL((SELECT W.WARENM
                FROM MSTWARE AS W
               WHERE W.WARECD = CASE
                                  WHEN TQMJUDGE.PROCYN = 'N' THEN ''
                                  WHEN TQMJUDGE.JUDGETP = 'GOOD' THEN IF(TQMJUDGE.WARECD = '04S230_N', '04S200_N', '04S131_N')
                                  WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'OSC' THEN '04U030_N'
                                  WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'FAC2' THEN '04U001_N'
                                  ELSE ''
                                END), '') AS INWARENM
    , IFNULL(TQMJUDGE.OSCCUSTCD, '') AS OSCCUSTCD
    , IFNULL(MSTCUST.CUSTNM, '') AS OSCCUSTNM
    , TQMJUDGE.CONFIRMDATE
    , IFNULL(MSTEMP_CONF.EMPNM, '') AS EMPNM_CONFIRM
    , IF(TQMJUDGE.CONFIRMDATE <> '', 'Y', 'N') AS CONFIRMYN
    , IF(TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'OSC' AND TQMJUDGE.PROCYN = 'Y', 'Y', 'N') AS OSCYN   -- 외주불량 확정 대상
    , CASE
        WHEN TQMJUDGE.PROCYN = 'N' THEN ''
        WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP = 'OSC' AND TQMJUDGE.CONFIRMDATE = '' THEN '#FFF2CC'   -- 확정대기 = 연노랑
        WHEN TQMJUDGE.JUDGETP = 'BAD' AND TQMJUDGE.JUDGEBADTP IN ('OSC', 'FAC2') THEN 'SKYBLUE'                        -- 폐기 = 하늘색
        WHEN TQMJUDGE.JUDGETP = 'GOOD' THEN '#E2F0D9'                                                                  -- 양품이동 = 연녹색
        ELSE ''
      END AS BACKGROUND
    , TQMJUDGE.JUDGEKEY
    , TQMJUDGE.WARECD
    , TQMJUDGE.ITEMID
  FROM TQMJUDGE
  LEFT JOIN MSTITEM
    ON MSTITEM.ITEMID = TQMJUDGE.ITEMID
  LEFT JOIN MSTBAD
    ON MSTBAD.BADCD = TQMJUDGE.BADCD
  LEFT JOIN MSTWARE
    ON MSTWARE.WARECD = TQMJUDGE.WARECD
  LEFT JOIN MSTEMP
    ON MSTEMP.EMPCD = TQMJUDGE.EMPCD
  LEFT JOIN MSTEMP AS MSTEMP_CONF
    ON MSTEMP_CONF.EMPCD = TQMJUDGE.EMPCD_CONFIRM
  LEFT JOIN MSTCUST
    ON MSTCUST.CUSTCD = TQMJUDGE.OSCCUSTCD
  WHERE TQMJUDGE.JUDGEDATE BETWEEN $SDATE AND $EDATE
    AND ($JUDGETP = '' OR TQMJUDGE.JUDGETP = $JUDGETP)
    AND ($PROCYN = '' OR TQMJUDGE.PROCYN = $PROCYN)
    AND ($ITEMCG = '' OR MSTITEM.ITEMCG = $ITEMCG)
    AND ($ITEMID = '' OR TQMJUDGE.ITEMID = $ITEMID)
  ORDER BY TQMJUDGE.JUDGEDATE, TQMJUDGE.LOTKEY, TQMJUDGE.JUDGEKEY;

-- ****************************************************************************
WHEN 'CONFIRM' THEN  -- 외주불량 확정 : 외주불량창고(04U030_N) → 폐기창고(04U001_N) 이동 + 폐기창고 자동 기타출고(불량폐기 LE200901)

  IF IFNULL($JUDGEKEY_LIST, '') = '' THEN
    CALL COMERR('확정할 판정을 체크하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($CONFIRMDATE, '') = '' THEN
    CALL COMERR('확정일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 확정일자는 YYYY-MM-DD 형식의 실제 날짜이고 오늘보다 미래일 수 없다 (확정일자가 이동일자·ERP 일자가 됨)
  IF IFNULL(DATE_FORMAT(STR_TO_DATE($CONFIRMDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $CONFIRMDATE THEN
    CALL COMERR(CONCAT('확정일자 형식이 올바르지 않습니다. [', $CONFIRMDATE, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  IF $CONFIRMDATE > GETDATE() THEN
    CALL COMERR(CONCAT('확정일자는 오늘보다 미래일 수 없습니다. [', $CONFIRMDATE, ']'));
    LEAVE PROC;
  END IF;

  IF IFNULL($EMPCD_CONFIRM, '') = '' THEN
    CALL COMERR('확정자를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTEMP WHERE MSTEMP.EMPCD = $EMPCD_CONFIRM) THEN
    CALL COMERR(CONCAT('존재하지 않는 확정자입니다. [', $EMPCD_CONFIRM, ']'));
    LEAVE PROC;
  END IF;

  -- 1. 먼저 전부 확인 (쓰기 전에)
  SET _$KEY_LIST = $JUDGEKEY_LIST;

  WHILE LENGTH(_$KEY_LIST) > 0 DO
    CALL COMSPLIT(_$KEY_LIST, _$JUDGEKEY);

    IF NOT EXISTS (SELECT 1 FROM TQMJUDGE WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY) THEN
      CALL COMERR(CONCAT('판정이력이 없습니다. 다시 조회하세요.', '\n- 판정키: ', _$JUDGEKEY));
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM TQMJUDGE
                    WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY
                      AND TQMJUDGE.JUDGETP = 'BAD'
                      AND TQMJUDGE.JUDGEBADTP = 'OSC'
                      AND TQMJUDGE.PROCYN = 'Y') THEN
      CALL COMERR(CONCAT('외주불량으로 판정·이동된 건만 확정할 수 있습니다.', '\n- 판정키: ', _$JUDGEKEY));
      LEAVE PROC;
    END IF;

    -- 2026-12-10 판정 행을 잠가(현재 읽기) 같은 판정을 동시에 확정하지 못하게 하고, 잠근 뒤 다시 확정 여부를 확인
    SELECT TQMJUDGE.CONFIRMDATE, TQMJUDGE.JUDGEDATE
      INTO _$CONFIRMDATE, _$JUDGEDATE
      FROM TQMJUDGE
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY
      FOR UPDATE;

    IF IFNULL(_$CONFIRMDATE, '') <> '' THEN
      CALL COMERR(CONCAT('이미 확정된 판정입니다.', '\n- 판정키: ', _$JUDGEKEY));
      LEAVE PROC;
    END IF;

    IF $CONFIRMDATE < _$JUDGEDATE THEN
      CALL COMERR(CONCAT('확정일자가 판정일자보다 앞설 수 없습니다.', '\n- 판정키: ', _$JUDGEKEY, '\n- 판정일자: ', _$JUDGEDATE, '\n- 확정일자: ', $CONFIRMDATE));
      LEAVE PROC;
    END IF;

    SELECT TQMJUDGE.LOTKEY, TQMJUDGE.JUDGEQTY
      INTO _$LOTKEY, _$QTY
      FROM TQMJUDGE
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;

    SET _$LOTQTY = IFNULL((SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = '04U030_N'), 0);

    IF _$LOTQTY < _$QTY THEN
      CALL COMERR(CONCAT('외주불량창고 재고가 판정수량보다 적어 확정할 수 없습니다.'
                        , '\n- 로트번호: ', _$LOTKEY
                        , '\n- 외주불량창고 재고: ', FORMAT(_$LOTQTY, 0)
                        , '\n- 판정수량: ', FORMAT(_$QTY, 0)));
      LEAVE PROC;
    END IF;
  END WHILE;

  -- 2. 확정 : 폐기창고로 이동 → 기타출고
  SET _$KEY_LIST = $JUDGEKEY_LIST;

  WHILE LENGTH(_$KEY_LIST) > 0 DO
    CALL COMSPLIT(_$KEY_LIST, _$JUDGEKEY);

    -- 2026-12-10 같은 판정이 목록에 두 번 들어 있으면(앞에서 이미 확정됨) 이중 이동하지 않도록 막는다
    SELECT TQMJUDGE.CONFIRMDATE
      INTO _$CONFIRMDATE
      FROM TQMJUDGE
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY
      FOR UPDATE;

    IF IFNULL(_$CONFIRMDATE, '') <> '' THEN
      CALL COMERR(CONCAT('같은 판정이 두 번 들어 있거나 이미 확정되었습니다.', '\n- 판정키: ', _$JUDGEKEY));
      LEAVE PROC;
    END IF;

    SELECT TQMJUDGE.LOTKEY, TQMJUDGE.JUDGEQTY, CAST(TQMJUDGE.ITEMID AS CHAR)
      INTO _$LOTKEY, _$QTY, _$ITEMID
      FROM TQMJUDGE
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;

    CALL IO_MOVELOT_WARE($CONFIRMDATE, '04U030_N', '04U001_N', '026', '026', CONCAT(_$LOTKEY, '»'), CONCAT(_$QTY, '»'));

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    SET _$CONFGROUPKEY = @MOVEGROUPKEY;

    -- ERP 인터페이스 (폐기창고 이동 : I). 기타출고보다 먼저 보냄
    CALL IO_ERP_INTERFACE('WORK_50', _$CONFGROUPKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    CALL IO_ETC_OUT_WARE(_$ITEMID, $CONFIRMDATE, 'LE200901', $EMPCD_CONFIRM, '부적합 판정 불량폐기(외주불량 확정)'
                       , '04U001_N', CONCAT(_$LOTKEY, '»'), CONCAT(_$QTY, '»'));

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    UPDATE TQMJUDGE
      SET CONFIRMDATE = $CONFIRMDATE
        , EMPCD_CONFIRM = $EMPCD_CONFIRM
        , CONFGROUPKEY = _$CONFGROUPKEY
        , ETCOUTKEY = IFNULL(@ETCOUTKEY, '')
        , MTIME = CALLTIME()
        , MEMP = CALLEMP()
        , MPRG = CALLPRG()
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;
  END WHILE;

-- ****************************************************************************
WHEN 'CANCEL_CONFIRM' THEN  -- 확정취소 : 기타출고(ERP D)·폐기창고 이동을 되돌려 외주불량창고로 복원 (ERP 마감 일자면 불가)

  IF IFNULL($JUDGEKEY_LIST, '') = '' THEN
    CALL COMERR('확정취소할 판정을 체크하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-11 확정취소 권한자 (시스템관리 > 사용자ID관리 '판정삭제권한', 로그인 ID 기준) + 취소 사유 필수
  SET _$DELYN = IFNULL((SELECT SYSUSER.JUDGEDELYN FROM SYSUSER WHERE SYSUSER.USERID = CALLEMP()), 'N');

  IF _$DELYN <> 'Y' THEN
    CALL COMERR(CONCAT('확정취소는 권한자만 할 수 있습니다.'
                      , '\n시스템관리 > 사용권한관리 > 사용자ID관리에서 판정삭제권한을 체크하세요.'));
    LEAVE PROC;
  END IF;

  IF TRIM(IFNULL($CANCELREASON, '')) = '' THEN
    CALL COMERR('확정취소 사유를 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 1. 먼저 전부 확인
  SET _$KEY_LIST = $JUDGEKEY_LIST;

  WHILE LENGTH(_$KEY_LIST) > 0 DO
    CALL COMSPLIT(_$KEY_LIST, _$JUDGEKEY);

    IF NOT EXISTS (SELECT 1 FROM TQMJUDGE WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY) THEN
      CALL COMERR(CONCAT('판정이력이 없습니다. 다시 조회하세요.', '\n- 판정키: ', _$JUDGEKEY));
      LEAVE PROC;
    END IF;

    -- 2026-12-10 판정 행을 잠근 뒤(현재 읽기) 확정 상태를 확인 (동시 확정취소 방지)
    SELECT TQMJUDGE.CONFIRMDATE INTO _$CONFIRMDATE FROM TQMJUDGE WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY FOR UPDATE;

    IF IFNULL(_$CONFIRMDATE, '') = '' THEN
      CALL COMERR(CONCAT('확정되지 않은 판정입니다.', '\n- 판정키: ', _$JUDGEKEY));
      LEAVE PROC;
    END IF;
  END WHILE;

  -- 2. 되돌림
  SET _$KEY_LIST = $JUDGEKEY_LIST;

  WHILE LENGTH(_$KEY_LIST) > 0 DO
    CALL COMSPLIT(_$KEY_LIST, _$JUDGEKEY);

    SELECT TQMJUDGE.LOTKEY, TQMJUDGE.ETCOUTKEY, TQMJUDGE.CONFGROUPKEY
      INTO _$LOTKEY, _$ETCOUTKEY, _$CONFGROUPKEY
      FROM TQMJUDGE
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;

    -- 2026-12-10 폐기창고 재고를 복원할 행이 없으면(0 정리로 삭제 등) 복원이 조용히 건너뛰어 재고가 사라지므로 먼저 막는다
    IF IFNULL(_$ETCOUTKEY, '') <> ''
       AND EXISTS (SELECT 1
                     FROM COMOUTLOT
                    WHERE COMOUTLOT.OUTKEY = _$ETCOUTKEY
                      AND NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = COMOUTLOT.LOTKEY AND COMLOT.WARECD = COMOUTLOT.WARECD)) THEN
      CALL COMERR(CONCAT('폐기창고 재고 행이 없어 확정취소할 수 없습니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 2-1. ERP 기타출고 취소(D) : 확정 때 I 를 보낸 건만, 출고이력을 지우기 전에 (마감된 일자면 여기서 막힘)
    IF IFNULL(_$ETCOUTKEY, '') <> '' THEN
      IF EXISTS (SELECT 1 FROM IF_MES_SNS_FAC2.FAC2_ERP_IF_ETC WHERE FLAG = 'OUT' AND (MESKEY = _$ETCOUTKEY OR (MESKEY = '' AND ETCNO = CONCAT('2MES', _$ETCOUTKEY))) AND IF_TYPE = 'I') THEN
        CALL IO_ERP_INTERFACE('ETC_OUT', _$ETCOUTKEY, 'D');

        IF IFNULL(@ERRMSG, '') <> '' THEN
          LEAVE PROC;
        END IF;
      END IF;

      -- 2-2. 기타출고 이력 삭제, 폐기창고 재고 복원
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

    -- 2-3. 폐기창고 이동 되돌림 (폐기창고 → 외주불량창고, ERP 마감 일자면 막힘)
    IF IFNULL(_$CONFGROUPKEY, '') <> '' THEN
      CALL IO_MOVELOT_WARE_DEL(CONCAT(_$CONFGROUPKEY, '»'));

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;
    END IF;

    -- 2026-12-11 확정취소 이력 보관 (되돌리기 전 확정 내용 + 사유)
    INSERT INTO TQMJUDGECFCAN (
        JUDGEKEY, JUDGEDATE, LOTKEY, WARECD, ITEMID, JUDGEQTY, CONFIRMDATE, EMPCD_CONFIRM, CONFGROUPKEY, ETCOUTKEY
      , CANCELREASON, RTIME, REMP, RPRG)
      SELECT
          TQMJUDGE.JUDGEKEY, TQMJUDGE.JUDGEDATE, TQMJUDGE.LOTKEY, TQMJUDGE.WARECD, TQMJUDGE.ITEMID, TQMJUDGE.JUDGEQTY
        , TQMJUDGE.CONFIRMDATE, TQMJUDGE.EMPCD_CONFIRM, TQMJUDGE.CONFGROUPKEY, TQMJUDGE.ETCOUTKEY
        , TRIM($CANCELREASON), CALLTIME(), CALLEMP(), CALLPRG()
        FROM TQMJUDGE
        WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;

    UPDATE TQMJUDGE
      SET CONFIRMDATE = ''
        , EMPCD_CONFIRM = ''
        , CONFGROUPKEY = ''
        , ETCOUTKEY = ''
        , MTIME = CALLTIME()
        , MEMP = CALLEMP()
        , MPRG = CALLPRG()
      WHERE TQMJUDGE.JUDGEKEY = _$JUDGEKEY;
  END WHILE;

-- ****************************************************************************
END CASE;  END
