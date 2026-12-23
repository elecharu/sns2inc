CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_PRDRST(
-- *****************************************************************************
-- Comment: 생산실적 등록 (작업지시·작업이력·생산실적·자재사용출고·실적로트 입고)
--          ) 투입로트별 사용량으로 PRDINS, PRDWORK, PRDWORK_EMP, PRDRST, PRDRSTUSE, PRDRSTBAD,
--            COMOUT, COMOUTLOT(현재고 차감), PRDRSTLOT, COMIN, COMINLOT, COMLOT 생성
--          ) 생산수량 = 사용량 합계, 불량수량 = 라인 불량(PRDLINEBAD) 합계, 양품수량 = 생산 - 불량 (실적로트는 양품수량)
--          ) 불량이 있으면 같은 로트번호로 불량창고(제품 04S230_N, 반제품 04S130_N)에 입고 (INTP 05)
--          ) 진행 중 비가동이 있으면 막고, 라인 비가동(PRDRSTNON)에 작업키 연결
--          ) 끝나면 라인 정보 중 다 쓴 투입로트(PRDLINESCAN)·라인 불량(PRDLINEBAD) 삭제 (2026-12-01, 생산품·작업자는 작업완료 때)
--          ) 결과: 실적로트번호(LOTKEY), 양품수량(GOODQTY)
-- Create: 2026-10-29
-- Modify: 2026-10-29 라인 불량을 실적 불량수량·PRDRSTBAD 로 반영
--         2026-10-30 진행 중 비가동 확인, 비가동 작업키 연결
--         2026-11-05 작업지시 주야구분(PRDINS.DNTP) 저장 (DAY/NIGHT)
--         2026-11-06 실적로트 불량수량(PRDRSTLOT.BADQTY), 불량재고 입고(COMIN·COMINLOT·COMLOT)
--         2026-11-11 ERP 인터페이스(PRDINS, PRDRST) 송신 추가
--         2026-11-19 17:40 신정수 실적로트 라벨번호(PRDRSTLOT.LABELKEY, 소라벨) 저장: 품목 PARTNO·INITCD 가 있으면 GETLABELKEY
--         2026-11-23 투입로트 창고 = 투입 목록(PRDLINESCAN.WARECD) 의 창고 (반제품 재공품창고 04S131_N / 그 외 자재투입창고 04S111_N)
--         2026-11-26 조립공정(I2M2000_N): 생산품 BOM 자품목이 모두 투입됐는지, 자품목별 사용량 합계 / BOM투입량이 모두 같은지 확인.
--           생산수량 = 그 값 (자품목 1개 기준, 다른 공정은 지금처럼 사용량 합계)
--         2026-12-22 김영철 피스 품목(생산품 CBYN 2 이상)은 생산수량 = 사용량 합계 × CBYN (외주 실적과 같은 방식)
--         2026-11-30 신정수 채번한 실적로트번호가 이미 재고(COMLOT)에 있으면 알아볼 수 있는 메시지로 막음 (DB 중복키 오류 대신)
--         2026-12-01 신정수 실적등록/작업완료 분리 (TML2010_R01 REG_RST 에서 호출, 한 작업조에 여러 번)
--           작업지시는 작업조(작업장 + 공정 + 라인 + 작업시작일 + 주야구분, 12-02 작업장·공정 추가)당 1건: 있으면 그 작업지시에 작업이력·실적만 추가(ERP 작업지시는 처음 만들 때만 I)
--             작업완료된 작업조(PRDLINEDONE)·다른 품목이면 막음. 새 작업지시 상태는 ING (작업완료 때 END)
--           양품 0 허용 (사용량 = 불량이면 불량로트만, 양품로트 입고·재고는 만들지 않음)
--           라인 정리: 다 쓴 투입로트(재고 0)·이번 불량만 지움. 남은 투입로트·생산품·작업자는 그대로 (작업완료 때 정리)
--         2026-12-02 신정수 한 작업조에서 생산품이 바뀔 수 있음 (사용자): 작업지시 = 작업조 + 품목
--           작업조의 진행 중(ING) 작업지시를 씀. 진행 중 작업지시가 다른 품목이면 막음 (이전 품목은 작업완료 후 바꿈)
--           진행 중 작업지시가 없으면(첫 실적, 또는 이전 품목 작업완료 뒤) 새로 만듦 → 작업조에 END 작업지시가 있어도 막지 않음
--         2026-12-10 김영철 예외처리 보강 - 작업시작·종료 일시 형식·미래·종료<시작 차단, 투입로트 제조일자가 작업종료일보다 늦으면 차단, 사용량 숫자·음수 확인, 같은 투입로트 중복 차단,
--           투입로트 재고 행 잠금(FOR UPDATE, 동시 등록 시 음수 재고 방지), 재고 차감 UPDATE 영향 행 확인. 파라미터 변경 없음
--         2026-12-11 김영철 임시 테이블 DROP 에 TEMPORARY 추가 (DROP TABLE 은 암묵적 COMMIT 이라 조립공정에서 재고 행 잠금이 풀리고 이후 오류 시 롤백이 안 됨)
--         2026-12-10 김영철 같은 작업조에서 두 단말이 동시에 첫 실적을 등록하면 작업지시(ING)가 2건 만들어지던 것을 방지
--           작업지시 조회 전에 PRDINSKEY 채번 행을 잠가 동시 등록을 한 건씩 처리하고, 잠근 뒤 최신 상태로 작업지시를 다시 읽음
--         2026-12-16 신정수 생산실적 생산일자(PRDRST.WORKDATE) 저장 = 작업이력 작업일자(PRDWORK.WORKDATE, 작업시작일)
--           야간조가 자정 넘어 등록해도 실적시간(RSTTIME)·등록시간(RTIME)과 따로 작업조 날짜로 조회하기 위함
--         2026-12-16 신정수 미래 일자 확인을 작업종료일 → 생산일(작업시작일) 기준으로 변경
--           야간조(16:00~02:00)는 작업종료일이 다음날이라 근무 중 실적등록이 막혔음. 파라미터 변경 없음
--         2026-12-21 신정수 조립공정 전공정 불량: 조립공정에서 전공정 반제품 불량이 발견되면 그 반제품만 사용량을 넣고 등록함 (2공장 결정: 불량재고는 조립품 품목)
--           BOM 자재 중 일부만 사용량이 있어도 양품 0(불량수량 = 생산수량)이면 허용 → 조립품 품목으로 불량로트, 자재는 사용량 넣은 로트만 차감
--           양품이 있으면 지금처럼 막음. 자품목별 수량 확인(사용량 / BOM투입량)은 사용량 있는 자품목끼리만. 파라미터 변경 없음
-- *****************************************************************************
  IN $LINECD VARCHAR(100),     -- 작업장
  IN $PRCCD VARCHAR(100),      -- 공정
  IN $EQMCD VARCHAR(100),      -- 라인
  IN $ITEMID INT(11),          -- 생산품목ID
  IN $DNTP VARCHAR(100),       -- 주야구분 (PP161)
  IN $WORKSDAY VARCHAR(10),    -- 작업시작일
  IN $WORKSTIME VARCHAR(8),    -- 작업시작시간
  IN $WORKEDAY VARCHAR(10),    -- 작업종료일
  IN $WORKETIME VARCHAR(8),    -- 작업종료시간
  IN $LOTKEY_LIST MEDIUMTEXT,  -- 투입로트 목록
  IN $USEQTY_LIST MEDIUMTEXT   -- 투입로트별 사용량 목록
)
PROC: BEGIN
-- *****************************************************************************
  DECLARE _$WARECD VARCHAR(100);
  DECLARE _$LOTKEY_LIST MEDIUMTEXT;
  DECLARE _$USEQTY_LIST MEDIUMTEXT;
  DECLARE _$LOTKEY VARCHAR(100);
  DECLARE _$USEQTY_TXT VARCHAR(100);
  DECLARE _$USEQTY DECIMAL(20, 8);
  DECLARE _$LOTQTY DECIMAL(20, 8);
  DECLARE _$PRODQTY DECIMAL(20, 8);
  DECLARE _$BADQTY DECIMAL(20, 8);
  DECLARE _$GOODQTY DECIMAL(20, 8);
  DECLARE _$INSQTY DECIMAL(20, 8);
  DECLARE _$STIME VARCHAR(19);
  DECLARE _$ETIME VARCHAR(19);
  DECLARE _$INWARECD VARCHAR(100);
  DECLARE _$BADWARECD VARCHAR(100);
  DECLARE _$PRDINSKEY VARCHAR(100);
  DECLARE _$PRDWORKKEY VARCHAR(100);
  DECLARE _$PRDRSTKEY VARCHAR(100);
  DECLARE _$INKEY VARCHAR(100);
  DECLARE _$OUTKEY VARCHAR(100);
  DECLARE _$USEITEMID VARCHAR(100);
  DECLARE _$RSTLOTKEY VARCHAR(100);
  DECLARE _$LABELKEY VARCHAR(20);
  DECLARE _$BASEITEMID INT;            -- 조립 체크: 기준 자품목 (BOM 첫 번째)
  DECLARE _$BASEQTY DECIMAL(20, 8);    -- 조립 체크: 기준 자품목의 생산품 기준 수량 (사용량 합계 / BOM투입량)
  DECLARE _$CBVAL DECIMAL(20, 8) DEFAULT 0;   -- 생산품 CBYN (0·공란 일반, 2 이상 피스수)
  DECLARE _$DIFFITEMID INT;            -- 조립 체크: 기준과 수량이 다른 자품목
  DECLARE _$BASERATE DECIMAL(20, 8);   -- 조립 체크 메시지: 기준 자품목 BOM투입량
  DECLARE _$BASEUSE DECIMAL(20, 8);    -- 조립 체크 메시지: 기준 자품목 입력수량
  DECLARE _$DIFFRATE DECIMAL(20, 8);   -- 조립 체크 메시지: 다른 자품목 BOM투입량
  DECLARE _$DIFFUSE DECIMAL(20, 8);    -- 조립 체크 메시지: 다른 자품목 입력수량
  DECLARE _$INSNEW CHAR(1) DEFAULT 'N';   -- 2026-12-01 이번에 작업지시를 새로 만들었는지 (ERP 작업지시 송신용)
  DECLARE _$LOCKCNT INT;                 -- 2026-12-10 작업지시 채번 행 잠금용
  DECLARE _$INSITEMID INT;                -- 2026-12-01 기존 작업지시의 품목
  DECLARE _$INSSTT VARCHAR(100);          -- 2026-12-01 기존 작업지시의 상태
  DECLARE _$SEENLOT MEDIUMTEXT;          -- 2026-12-10 같은 투입로트 중복 확인
-- *****************************************************************************

  -- 0. 입력 확인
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
    CALL COMERR('생산품목이 없습니다. 투입로트를 스캔하세요.');
    LEAVE PROC;
  END IF;

  IF $DNTP = '' THEN
    CALL COMERR('주야구분을 선택하세요.');
    LEAVE PROC;
  END IF;

  IF $WORKSDAY = '' OR $WORKSTIME = '' OR $WORKEDAY = '' OR $WORKETIME = '' THEN
    CALL COMERR('작업시작일, 시작시간, 작업종료일, 종료시간을 입력하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT PRDLINEEMP.EMPCD
                   FROM PRDLINEEMP
                   WHERE PRDLINEEMP.LINECD = $LINECD
                     AND PRDLINEEMP.PRCCD = $PRCCD
                     AND PRDLINEEMP.EQMCD = $EQMCD) THEN
    CALL COMERR('작업자를 선택하세요.');
    LEAVE PROC;
  END IF;

  -- 실적로트 입고창고: 작업장·공정 기준, 제품(DM100100)이면 제품입고창고, 아니면 반제품입고창고
  SET _$INWARECD = (SELECT IF(MSTITEM.ITEMCG = 'DM100100', MSTLINE_PRC.PROD_IN_WH, MSTLINE_PRC.SEMI_IN_WH)
                      FROM MSTLINE_PRC
                      INNER JOIN MSTITEM
                        ON MSTITEM.ITEMID = $ITEMID
                      WHERE MSTLINE_PRC.LINECD = $LINECD
                        AND MSTLINE_PRC.PRCCD = $PRCCD
                      LIMIT 1);

  IF IFNULL(_$INWARECD, '') = '' THEN
    CALL COMERR(CONCAT('실적로트 입고창고가 없습니다. 작업장 공정정보(MSTLINE_PRC)를 확인하세요.'
                      , '\n- 작업장: ', $LINECD
                      , '\n- 공정: ', $PRCCD
                      )
               );
    LEAVE PROC;
  END IF;

  -- 불량로트 입고창고: 제품(DM100100)이면 제품불량창고, 아니면 재공불량창고
  SET _$BADWARECD = (SELECT IF(MSTITEM.ITEMCG = 'DM100100', '04S230_N', '04S130_N')
                       FROM MSTITEM
                       WHERE MSTITEM.ITEMID = $ITEMID);

  -- 투입로트 창고는 로트마다 투입 목록(PRDLINESCAN.WARECD)에서 정함 (반제품 04S131_N / 그 외 04S111_N, 없으면 04S111_N)  2026-11-23

  -- 1. 투입로트별 사용량 확인 (쓰기 전에 전부 확인)
  SET _$LOTKEY_LIST = $LOTKEY_LIST;
  SET _$USEQTY_LIST = $USEQTY_LIST;
  SET _$PRODQTY = 0;

  -- 투입로트 품목별 사용량 (조립공정 체크용)  2026-11-26
  DROP TEMPORARY TABLE IF EXISTS TEMP_PRDRST_USE;   -- 2026-12-11 TEMPORARY 를 붙임 (없으면 암묵적 COMMIT 으로 재고 행 잠금이 풀림)
  CREATE TEMPORARY TABLE TEMP_PRDRST_USE (ITEMID INT NOT NULL, USEQTY DECIMAL(20, 8) NOT NULL);

  WHILE LENGTH(_$LOTKEY_LIST) > 0 DO
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT(_$USEQTY_LIST, _$USEQTY_TXT);
    -- 2026-12-10 사용량은 숫자(빈 값은 0), 음수 불가
    IF IFNULL(NULLIF(TRIM(_$USEQTY_TXT), ''), '0') NOT REGEXP '^[0-9]+(\\.[0-9]+)?$' THEN
      CALL COMERR(CONCAT('사용량은 숫자로 입력하세요.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;

    SET _$USEQTY = CAST(IF(IFNULL(_$USEQTY_TXT, '') = '', '0', _$USEQTY_TXT) AS DECIMAL(20, 8));

    IF _$USEQTY > 0 THEN
      -- 2026-12-10 같은 투입로트가 두 번 들어 있으면 막음 (각각 재고 확인을 통과해 합계가 재고를 넘는 것 방지)
      IF LOCATE(CONCAT('»', _$LOTKEY, '»'), IFNULL(_$SEENLOT, '»')) > 0 THEN
        CALL COMERR(CONCAT('같은 투입로트가 두 번 들어 있습니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;

      SET _$SEENLOT = CONCAT(IFNULL(_$SEENLOT, '»'), _$LOTKEY, '»');

      SET _$WARECD = IFNULL((SELECT PRDLINESCAN.WARECD
                               FROM PRDLINESCAN
                               WHERE PRDLINESCAN.LINECD = $LINECD
                                 AND PRDLINESCAN.PRCCD = $PRCCD
                                 AND PRDLINESCAN.EQMCD = $EQMCD
                                 AND PRDLINESCAN.LOTKEY = _$LOTKEY
                               LIMIT 1), '04S111_N');

      IF NOT EXISTS (SELECT COMLOT.LOTKEY FROM COMLOT WHERE COMLOT.WARECD = _$WARECD AND COMLOT.LOTKEY = _$LOTKEY) THEN
        CALL COMERR(CONCAT('해당 창고에 존재하지 않는 로트번호입니다.'
                          , '\n- 창고: ', (SELECT MSTWARE.WARENM FROM MSTWARE WHERE MSTWARE.WARECD = _$WARECD)
                          , '\n- 로트번호: ', _$LOTKEY
                          )
                   );
        LEAVE PROC;
      END IF;

      -- 2026-12-10 재고 행 잠금 후 재고 확인 (동시에 같은 LOT 를 쓰는 다른 등록과 겹쳐 음수가 되는 것 방지)
      SELECT COMLOT.LOTQTY INTO _$LOTQTY FROM COMLOT WHERE COMLOT.WARECD = _$WARECD AND COMLOT.LOTKEY = _$LOTKEY FOR UPDATE;

      IF EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.WARECD = _$WARECD AND COMLOT.LOTKEY = _$LOTKEY AND COMLOT.PRDDATE <> '' AND COMLOT.PRDDATE > $WORKEDAY) THEN
        CALL COMERR(CONCAT('투입로트의 제조일자가 작업종료일보다 늦습니다.', '\n- 로트번호: ', _$LOTKEY, '\n- 작업종료일: ', $WORKEDAY));
        LEAVE PROC;
      END IF;

      IF _$LOTQTY = 0 THEN
        CALL COMERR(CONCAT('재고수량이 0 입니다.'
                          , '\n- 로트번호: ', _$LOTKEY
                          )
                   );
        LEAVE PROC;
      END IF;

      IF _$LOTQTY < _$USEQTY THEN
        CALL COMERR(CONCAT('재고수량이 사용량보다 부족합니다.'
                          , '\n- 로트번호: ', _$LOTKEY
                          , '\n- 재고수량: ', FORMAT(_$LOTQTY, 0)
                          , '\n- 사용량: ', FORMAT(_$USEQTY, 0)
                          )
                   );
        LEAVE PROC;
      END IF;

      SET _$PRODQTY = _$PRODQTY + _$USEQTY;

      INSERT INTO TEMP_PRDRST_USE (ITEMID, USEQTY)
      SELECT COMLOT.ITEMID, _$USEQTY
      FROM COMLOT
      WHERE COMLOT.WARECD = _$WARECD
        AND COMLOT.LOTKEY = _$LOTKEY
      LIMIT 1;
    END IF;
  END WHILE;

  IF _$PRODQTY = 0 THEN
    CALL COMERR('투입로트의 사용량을 입력하세요.');
    LEAVE PROC;
  END IF;

  -- 조립공정: 투입자재가 2가지 이상일 수 있음 → 생산품 BOM 자품목이 모두 투입됐는지, 자품목별 사용량이 맞는지 확인  2026-11-26
  IF $PRCCD = 'I2M2000_N' THEN
    -- 생산품 BOM 자품목 (같은 자품목이 여러 줄이면 한 줄로). RATE = 생산품 1개당 투입량 (CUSAGE / MUSAGE, 비거나 0이면 1)
    DROP TEMPORARY TABLE IF EXISTS TEMP_PRDRST_BOM;   -- 2026-12-11 TEMPORARY 를 붙임 (위 재고 행 잠금이 풀리지 않게)
    CREATE TEMPORARY TABLE TEMP_PRDRST_BOM (ITEMID INT NOT NULL, SEQ INT, RATE DECIMAL(20, 8) NOT NULL, USEQTY DECIMAL(20, 8) NOT NULL, NORMQTY DECIMAL(20, 8) NOT NULL);

    INSERT INTO TEMP_PRDRST_BOM (ITEMID, SEQ, RATE, USEQTY, NORMQTY)
    SELECT
        MSTBOM.CITEMID
      , MIN(IFNULL(MSTBOM.PRCSEQ, 0))
      , MAX(IFNULL(NULLIF(MSTBOM.CUSAGE, 0), 1) / IFNULL(NULLIF(MSTBOM.MUSAGE, 0), 1))
      , 0
      , 0
    FROM MSTBOM
    WHERE MSTBOM.MITEMID = $ITEMID
      AND MSTBOM.USEYN = 'Y'
      AND (MSTBOM.USETODT IS NULL OR MSTBOM.USETODT = '' OR LEFT(MSTBOM.USETODT, 4) = '9999')
    GROUP BY MSTBOM.CITEMID;

    UPDATE TEMP_PRDRST_BOM
    SET USEQTY = IFNULL((SELECT SUM(TEMP_PRDRST_USE.USEQTY) FROM TEMP_PRDRST_USE WHERE TEMP_PRDRST_USE.ITEMID = TEMP_PRDRST_BOM.ITEMID), 0);

    UPDATE TEMP_PRDRST_BOM
    SET NORMQTY = ROUND(USEQTY / RATE, 4);

    -- 1) 투입 안 된 자재 (사용량 있는 투입로트가 없는 자품목)
    SET _$DIFFITEMID = (SELECT TEMP_PRDRST_BOM.ITEMID
                          FROM TEMP_PRDRST_BOM
                          INNER JOIN MSTITEM
                            ON MSTITEM.ITEMID = TEMP_PRDRST_BOM.ITEMID
                          WHERE TEMP_PRDRST_BOM.USEQTY = 0
                          ORDER BY TEMP_PRDRST_BOM.SEQ, MSTITEM.ITEMCD
                          LIMIT 1);

    IF _$DIFFITEMID IS NOT NULL THEN
      -- 2026-12-21 전공정 불량: 사용량 있는 자품목 기준 생산수량과 라인 불량수량이 같으면(양품 0) 일부 자재만으로 허용
      SET _$BADQTY = (SELECT IFNULL(SUM(PRDLINEBAD.BADQTY), 0)
                        FROM PRDLINEBAD
                        WHERE PRDLINEBAD.LINECD = $LINECD
                          AND PRDLINEBAD.PRCCD = $PRCCD
                          AND PRDLINEBAD.EQMCD = $EQMCD);

      SET _$BASEQTY = NULL;
      SELECT TEMP_PRDRST_BOM.NORMQTY
      INTO _$BASEQTY
      FROM TEMP_PRDRST_BOM
      INNER JOIN MSTITEM
        ON MSTITEM.ITEMID = TEMP_PRDRST_BOM.ITEMID
      WHERE TEMP_PRDRST_BOM.USEQTY > 0
      ORDER BY TEMP_PRDRST_BOM.SEQ, MSTITEM.ITEMCD
      LIMIT 1;

      IF _$BASEQTY IS NULL OR _$BADQTY = 0 OR _$BADQTY <> _$BASEQTY THEN
        CALL COMERR(CONCAT('품목코드 : ', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$DIFFITEMID)
                          , '\n품 목 명 : ', (SELECT MSTITEM.ITEMNM FROM MSTITEM WHERE MSTITEM.ITEMID = _$DIFFITEMID)
                          , '\n\n해당 품목코드를 투입해주세요'
                          , '\n(전공정 불량만 등록할 때는 불량수량을 생산수량과 같게 입력하세요)'
                          )
                   );
        LEAVE PROC;
      END IF;
    END IF;

    -- 2) 자품목별 사용량 합계 / BOM투입량 이 모두 같은지 (기준 = BOM 첫 번째 자품목)
    --    2026-12-21 사용량 있는 자품목끼리만 (전공정 불량은 일부 자재만 사용량이 있음)
    SELECT TEMP_PRDRST_BOM.ITEMID, TEMP_PRDRST_BOM.NORMQTY, TEMP_PRDRST_BOM.RATE, TEMP_PRDRST_BOM.USEQTY
    INTO _$BASEITEMID, _$BASEQTY, _$BASERATE, _$BASEUSE
    FROM TEMP_PRDRST_BOM
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = TEMP_PRDRST_BOM.ITEMID
    WHERE TEMP_PRDRST_BOM.USEQTY > 0
    ORDER BY TEMP_PRDRST_BOM.SEQ, MSTITEM.ITEMCD
    LIMIT 1;

    SET _$DIFFITEMID = (SELECT TEMP_PRDRST_BOM.ITEMID
                          FROM TEMP_PRDRST_BOM
                          INNER JOIN MSTITEM
                            ON MSTITEM.ITEMID = TEMP_PRDRST_BOM.ITEMID
                          WHERE TEMP_PRDRST_BOM.USEQTY > 0
                            AND TEMP_PRDRST_BOM.NORMQTY <> _$BASEQTY
                          ORDER BY TEMP_PRDRST_BOM.SEQ, MSTITEM.ITEMCD
                          LIMIT 1);

    IF _$DIFFITEMID IS NOT NULL THEN
      -- 임시테이블은 한 쿼리에서 두 번 열 수 없어서 값을 따로 읽음
      SELECT TEMP_PRDRST_BOM.RATE, TEMP_PRDRST_BOM.USEQTY
      INTO _$DIFFRATE, _$DIFFUSE
      FROM TEMP_PRDRST_BOM
      WHERE TEMP_PRDRST_BOM.ITEMID = _$DIFFITEMID;

      CALL COMERR(CONCAT('기준코드 : ', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$BASEITEMID)
                        , ' (BOM투입량 : ', TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(_$BASERATE AS CHAR)))
                        , ', 입력수량 : ', FORMAT(_$BASEUSE, 0), ')'
                        , '\n품목코드 : ', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$DIFFITEMID)
                        , ' (BOM투입량 : ', TRIM(TRAILING '.' FROM TRIM(TRAILING '0' FROM CAST(_$DIFFRATE AS CHAR)))
                        , ', 입력수량 : ', FORMAT(_$DIFFUSE, 0), ')'
                        , '\n\n품목코드 : ', (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$DIFFITEMID), '의 입력수량을 확인해주세요'
                        )
                 );
      LEAVE PROC;
    END IF;

    -- 생산수량 = 자품목 1개 기준 (생산품 기준 수량). BOM 이 없으면 지금처럼 사용량 합계
    IF _$BASEQTY IS NOT NULL THEN
      SET _$PRODQTY = _$BASEQTY;
    END IF;
  END IF;

  -- 2026-12-22 피스 품목(생산품 CBYN 2 이상) : 생산수량 = 투입 기준 수량 × CBYN (외주 실적 IO_PRDRST_OSC_LOT 과 같은 방식, ERP 양품수량 기준). 투입 LOT 차감은 입력한 사용량 그대로
  SET _$CBVAL = IFNULL((SELECT IF(MSTITEM.CBYN REGEXP '^[0-9]+$', CAST(MSTITEM.CBYN AS DECIMAL(20, 8)), 0)
                          FROM MSTITEM
                         WHERE MSTITEM.ITEMID = $ITEMID), 0);

  IF _$CBVAL >= 2 THEN
    SET _$PRODQTY = _$PRODQTY * _$CBVAL;
  END IF;

  -- 불량수량 = 라인 불량 합계, 양품수량 = 생산수량 - 불량수량
  SET _$BADQTY = (SELECT IFNULL(SUM(PRDLINEBAD.BADQTY), 0)
                    FROM PRDLINEBAD
                    WHERE PRDLINEBAD.LINECD = $LINECD
                      AND PRDLINEBAD.PRCCD = $PRCCD
                      AND PRDLINEBAD.EQMCD = $EQMCD);

  -- 2026-12-01 사용량 = 불량이면 양품 0 실적으로 등록 (불량수량이 더 많을 때만 막음)
  IF _$BADQTY > _$PRODQTY THEN
    CALL COMERR(CONCAT('불량수량이 사용량 합계보다 많습니다.'
                      , '\n- 사용량 합계: ', FORMAT(_$PRODQTY, 0)
                      , '\n- 불량수량: ', FORMAT(_$BADQTY, 0)
                      )
               );
    LEAVE PROC;
  END IF;

  SET _$GOODQTY = _$PRODQTY - _$BADQTY;

  -- 지시수량 = 작업시작일 주간생산계획 중 주야구분에 맞는 수량 (없으면 0)
  SET _$INSQTY = (SELECT IF($DNTP = 'PP161102N', MAX(PRDPLAN_W.PLANQTY_NIGHT), MAX(PRDPLAN_W.PLANQTY_DAY))
                    FROM PRDPLAN_W
                    WHERE PRDPLAN_W.PDATE = $WORKSDAY
                      AND PRDPLAN_W.ITEMID = $ITEMID
                      AND PRDPLAN_W.EQMCD = $EQMCD);

  -- 시간은 yyyy-MM-dd HH:mm:ss (화면 시간에 초가 없으면 :00)
  SET _$STIME = CONCAT($WORKSDAY, ' ', LEFT(CONCAT($WORKSTIME, ':00'), 8));
  SET _$ETIME = CONCAT($WORKEDAY, ' ', LEFT(CONCAT($WORKETIME, ':00'), 8));

  -- 2026-12-10 작업 일시 확인 : 형식, 미래 불가, 종료는 시작 이후
  IF IFNULL(DATE_FORMAT(STR_TO_DATE(_$STIME, '%Y-%m-%d %H:%i:%s'), '%Y-%m-%d %H:%i:%s'), '') <> _$STIME THEN
    CALL COMERR(CONCAT('작업시작 일시 형식이 올바르지 않습니다. [', _$STIME, ']'));
    LEAVE PROC;
  END IF;

  IF IFNULL(DATE_FORMAT(STR_TO_DATE(_$ETIME, '%Y-%m-%d %H:%i:%s'), '%Y-%m-%d %H:%i:%s'), '') <> _$ETIME THEN
    CALL COMERR(CONCAT('작업종료 일시 형식이 올바르지 않습니다. [', _$ETIME, ']'));
    LEAVE PROC;
  END IF;

  -- 2026-12-16 생산일(작업시작일) 기준. 야간조는 작업종료일이 다음날이어서 작업종료일로 보면 근무 중 등록이 막힘
  IF $WORKSDAY > GETDATE() THEN
    CALL COMERR(CONCAT('생산일은 오늘보다 미래일 수 없습니다. [', $WORKSDAY, ']'));
    LEAVE PROC;
  END IF;

  IF _$ETIME < _$STIME THEN
    CALL COMERR(CONCAT('작업종료 일시가 작업시작 일시보다 빠릅니다.', '\n- 시작: ', _$STIME, '\n- 종료: ', _$ETIME));
    LEAVE PROC;
  END IF;

  -- 작업시간(시작~종료) 안에 시작한 라인 비가동 중 끝나지 않은 것이 있으면 막음
  IF EXISTS (SELECT PRDRSTNON.PRDNONKEY
               FROM PRDRSTNON
               WHERE PRDRSTNON.EQMCD = $EQMCD
                 AND PRDRSTNON.NONSTIME BETWEEN _$STIME AND _$ETIME
                 AND PRDRSTNON.NONETIME = ''
                 AND PRDRSTNON.PRDWORKKEY = '') THEN
    CALL COMERR('진행 중인 비가동이 있습니다. 비가동을 종료한 후 실적등록하세요.');
    LEAVE PROC;
  END IF;

  -- 2026-12-01 작업지시는 작업조(라인 + 작업시작일 + 주야구분)당 1건: 이미 있으면 그 작업지시를 씀
  --   (SELECT … INTO 는 줄이 없으면 경고가 나서 SET = (SELECT …) 로 읽음)
  -- 2026-12-02 작업조 = 작업장 + 공정 + 라인 + 작업시작일 + 주야구분
  --   (GP-12·출하검사는 전공정 라인을 같이 써서, 라인만으로 찾으면 전공정 작업조가 잡혀 작업완료·다른 품목으로 막혔음)
  -- 2026-12-02 생산품이 바뀔 수 있어 작업지시 = 작업조 + 품목: 작업조의 진행 중(ING, 작업완료 안 된) 작업지시를 씀
  -- 2026-12-10 동시 첫 실적 방지: 작업지시 채번 행(COMKEY PRDINSKEY)을 잠가 같은 시각에 들어온 등록을 한 건씩 처리하고,
  --   잠금을 얻은 뒤 FOR UPDATE 로 최신 작업지시를 읽음 (잠그지 않고 읽으면 먼저 끝난 단말이 만든 작업지시가 안 보여 2건이 만들어짐)
  SELECT COUNT(*) INTO _$LOCKCNT FROM COMKEY WHERE COMKEY.KEYTYPE = 'PRDINSKEY' AND COMKEY.KEYDATE = GETDATE() FOR UPDATE;

  SELECT MAX(PRDINS.PRDINSKEY) INTO _$PRDINSKEY FROM PRDINS
   WHERE PRDINS.LINECD = $LINECD
     AND PRDINS.PRCCD = $PRCCD
     AND PRDINS.EQMCD = $EQMCD
     AND PRDINS.INSDATE = $WORKSDAY
     AND PRDINS.DNTP = IF($DNTP = 'PP161102N', 'NIGHT', 'DAY')
     AND PRDINS.WORKSTT <> 'END' FOR UPDATE;
  SET _$INSITEMID = (SELECT PRDINS.ITEMID FROM PRDINS WHERE PRDINS.PRDINSKEY = _$PRDINSKEY);

  -- 진행 중 작업지시가 다른 품목이면 막음 (이전 생산품 작업은 작업완료한 뒤 다른 품목 실적을 등록)
  IF IFNULL(_$PRDINSKEY, '') <> '' AND _$INSITEMID <> $ITEMID THEN
    CALL COMERR(CONCAT('이전 생산품 작업이 진행 중입니다. 이전 생산품을 작업완료한 뒤 실적등록하세요.'
                      , '\n- 진행 중 품목: ', IFNULL((SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$INSITEMID), _$INSITEMID)
                      , '\n- 이번 품목: ', IFNULL((SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = $ITEMID), $ITEMID)));
    LEAVE PROC;
  END IF;
  -- 진행 중 작업지시가 없으면 아래에서 새로 만듦 (작업조에 작업완료된 다른 품목 작업지시가 있어도 됨)

  -- 실적로트번호 (작업일 기준, 주간 D / 야간 N) - 실패하면 아무것도 쓰기 전에 끝냄
  SET _$RSTLOTKEY = GETLOTKEY_PRD($WORKSDAY, $PRCCD, IF($DNTP = 'PP161102N', 'N', 'D'));

  IF IFNULL(_$RSTLOTKEY, '') = '' THEN
    CALL COMERR(CONCAT('실적로트번호를 만들지 못했습니다.', '\n', IFNULL(@ERRMSG, '')));
    LEAVE PROC;
  END IF;

  -- 2026-11-30 채번한 로트번호가 이미 재고에 있으면 막음 (엑셀 재고이관 등으로 같은 번호가 먼저 들어온 경우, DB 중복키 오류 대신 알아볼 수 있게)
  IF EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = _$RSTLOTKEY) THEN
    CALL COMERR((SELECT CONCAT('실적로트번호 [', _$RSTLOTKEY, '] 이(가) 이미 재고에 있습니다.'
                             , '\n- 기존 로트: ', LEFT(COMLOT.RTIME, 16), ' 등록, ', COMLOT.RPRG, ' (창고 ', COMLOT.WARECD, ')'
                             , '\n로트 순번(같은 일자·공정기호·주야)을 관리자에게 확인 요청하세요.')
                   FROM COMLOT WHERE COMLOT.LOTKEY = _$RSTLOTKEY ORDER BY COMLOT.RTIME LIMIT 1));
    LEAVE PROC;
  END IF;

  -- 2. 작업지시 (2026-12-01 작업조에 아직 없을 때만 만듦, 상태 ING → 작업완료 때 END. 2026-12-02 진행 중 작업지시가 없을 때)
  IF IFNULL(_$PRDINSKEY, '') = '' THEN
  SET _$PRDINSKEY = GETKEY('PRDINSKEY');
  SET _$INSNEW = 'Y';

  INSERT INTO PRDINS (
      PRDINSKEY
    , INSDATE
    , INSSTIME
    , INSETIME
    , WORKSTT
    , INSTP
    , ITEMID
    , LINECD
    , PRCCD
    , EQMCD
    , INSQTY
    , DNTP
    , RTIME, REMP, RPRG)
  VALUES (
      _$PRDINSKEY
    , $WORKSDAY
    , _$STIME
    , _$ETIME
    , 'ING'
    , '01'
    , $ITEMID
    , $LINECD
    , $PRCCD
    , $EQMCD
    , IFNULL(_$INSQTY, 0)
    , IF($DNTP = 'PP161102N', 'NIGHT', 'DAY')  -- 주야구분: 야간이면 NIGHT, 주간이면 DAY
    , CALLTIME(), CALLEMP(), CALLPRG()
  );
  ELSE
    -- 기존 작업지시: 종료시각만 이번 실적 종료로 늘림
    UPDATE PRDINS
       SET PRDINS.INSETIME = GREATEST(IFNULL(PRDINS.INSETIME, ''), _$ETIME)
         , PRDINS.MTIME = CALLTIME()
         , PRDINS.MEMP = CALLEMP()
         , PRDINS.MPRG = CALLPRG()
     WHERE PRDINS.PRDINSKEY = _$PRDINSKEY;
  END IF;

  -- 3. 작업이력 (작업자는 사원코드 순 첫 번째)
  SET _$PRDWORKKEY = GETKEY('PRDWORKKEY');

  INSERT INTO PRDWORK (
      PRDWORKKEY
    , PRDINSKEY
    , WORKDATE
    , WORKSTIME
    , WORKETIME
    , WORKSTT
    , ITEMID
    , LINECD
    , PRCCD
    , EQMCD
    , EMPCD
    , RTIME, REMP, RPRG)
  VALUES (
      _$PRDWORKKEY
    , _$PRDINSKEY
    , $WORKSDAY
    , _$STIME
    , _$ETIME
    , 'END'
    , $ITEMID
    , $LINECD
    , $PRCCD
    , $EQMCD
    , (SELECT MIN(PRDLINEEMP.EMPCD)
         FROM PRDLINEEMP
         WHERE PRDLINEEMP.LINECD = $LINECD
           AND PRDLINEEMP.PRCCD = $PRCCD
           AND PRDLINEEMP.EQMCD = $EQMCD)
    , CALLTIME(), CALLEMP(), CALLPRG()
  );

  INSERT INTO PRDWORK_EMP (
      PRDWORKKEY
    , EMPCD
    , RTIME, REMP, RPRG)
  SELECT
      _$PRDWORKKEY
    , PRDLINEEMP.EMPCD
    , CALLTIME(), CALLEMP(), CALLPRG()
  FROM PRDLINEEMP
  WHERE PRDLINEEMP.LINECD = $LINECD
    AND PRDLINEEMP.PRCCD = $PRCCD
    AND PRDLINEEMP.EQMCD = $EQMCD
  ORDER BY PRDLINEEMP.EMPCD;

  -- 작업시간(시작~종료) 안에 시작한 라인 비가동에 작업키 연결 (아직 작업키가 없는 것)
  UPDATE PRDRSTNON
  SET PRDWORKKEY = _$PRDWORKKEY
    , MTIME = CALLTIME()
    , MEMP = CALLEMP()
    , MPRG = CALLPRG()
  WHERE PRDRSTNON.EQMCD = $EQMCD
    AND PRDRSTNON.NONSTIME BETWEEN _$STIME AND _$ETIME
    AND PRDRSTNON.PRDWORKKEY = '';

  -- 4. 생산실적
  SET _$PRDRSTKEY = GETKEY('PRDRSTKEY');

  INSERT INTO PRDRST (
      PRDRSTKEY
    , PRDWORKKEY
    , WORKDATE
    , RSTTIME
    , ITEMID
    , WARECD
    , EMPCD
    , LINECD
    , PRCCD
    , EQMCD
    , PRODQTY
    , GOODQTY
    , BADQTY
    , RTIME, REMP, RPRG)
  SELECT
      _$PRDRSTKEY
    , _$PRDWORKKEY
    , PRDWORK.WORKDATE   -- 2026-12-16 생산일자 = 작업이력 작업일자 (작업시작일)
    , CALLTIME()
    , $ITEMID
    , _$INWARECD
    , PRDWORK.EMPCD
    , $LINECD
    , $PRCCD
    , $EQMCD
    , _$PRODQTY
    , _$GOODQTY
    , _$BADQTY
    , CALLTIME(), CALLEMP(), CALLPRG()
  FROM PRDWORK
  WHERE PRDWORK.PRDWORKKEY = _$PRDWORKKEY;

  -- 실적 불량 (라인 불량 그대로)
  INSERT INTO PRDRSTBAD (
      PRDRSTKEY
    , BADCD
    , BADDETAIL
    , BADQTY
    , REMARK
    , RTIME, REMP, RPRG)
  SELECT
      _$PRDRSTKEY
    , PRDLINEBAD.BADCD
    , PRDLINEBAD.BADDETAIL
    , PRDLINEBAD.BADQTY
    , PRDLINEBAD.REMARK
    , CALLTIME(), CALLEMP(), CALLPRG()
  FROM PRDLINEBAD
  WHERE PRDLINEBAD.LINECD = $LINECD
    AND PRDLINEBAD.PRCCD = $PRCCD
    AND PRDLINEBAD.EQMCD = $EQMCD;

  -- 5. 투입로트별 사용 이력 + 자재사용 출고 + 현재고 차감
  SET _$LOTKEY_LIST = $LOTKEY_LIST;
  SET _$USEQTY_LIST = $USEQTY_LIST;

  WHILE LENGTH(_$LOTKEY_LIST) > 0 DO
    CALL COMSPLIT(_$LOTKEY_LIST, _$LOTKEY);
    CALL COMSPLIT(_$USEQTY_LIST, _$USEQTY_TXT);
    SET _$USEQTY = CAST(IF(IFNULL(_$USEQTY_TXT, '') = '', '0', _$USEQTY_TXT) AS DECIMAL(20, 8));

    IF _$USEQTY > 0 THEN
      SET _$WARECD = IFNULL((SELECT PRDLINESCAN.WARECD
                               FROM PRDLINESCAN
                               WHERE PRDLINESCAN.LINECD = $LINECD
                                 AND PRDLINESCAN.PRCCD = $PRCCD
                                 AND PRDLINESCAN.EQMCD = $EQMCD
                                 AND PRDLINESCAN.LOTKEY = _$LOTKEY
                               LIMIT 1), '04S111_N');

      SET _$LOTQTY = (SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.WARECD = _$WARECD AND COMLOT.LOTKEY = _$LOTKEY);

      INSERT INTO PRDRSTUSE (
          PRDRSTKEY
        , USELOTKEY
        , USEWARECD
        , USEITEMID
        , USEPRCCD
        , USEQTY
        , RTIME, REMP, RPRG)
      SELECT
          _$PRDRSTKEY
        , COMLOT.LOTKEY
        , COMLOT.WARECD
        , COMLOT.ITEMID
        , COMLOT.PRCCD
        , _$USEQTY
        , CALLTIME(), CALLEMP(), CALLPRG()
      FROM COMLOT
      WHERE COMLOT.WARECD = _$WARECD
        AND COMLOT.LOTKEY = _$LOTKEY;

      -- 출고는 품목별로 한 건 (같은 품목 로트는 같은 출고키에 수량을 더함)
      SET _$USEITEMID = (SELECT COMLOT.ITEMID FROM COMLOT WHERE COMLOT.WARECD = _$WARECD AND COMLOT.LOTKEY = _$LOTKEY);
      SET _$OUTKEY = (SELECT COMOUT.OUTKEY
                        FROM COMOUT
                        WHERE COMOUT.PRDRSTKEY = _$PRDRSTKEY
                          AND COMOUT.WARECD = _$WARECD
                          AND COMOUT.ITEMID = _$USEITEMID
                        LIMIT 1);

      IF _$OUTKEY IS NULL THEN
        SET _$OUTKEY = GETKEY('OUTKEY');

        INSERT INTO COMOUT (
            OUTKEY
          , WARECD
          , OUTTP
          , OUTDATE
          , OUTQTY
          , ITEMID
          , PRCCD
          , EMPCD
          , PRDRSTKEY
          , RTIME, REMP, RPRG)
        SELECT
            _$OUTKEY
          , COMLOT.WARECD
          , '04'
          , $WORKSDAY
          , _$USEQTY
          , COMLOT.ITEMID
          , COMLOT.PRCCD
          , CALLEMP()
          , _$PRDRSTKEY
          , CALLTIME(), CALLEMP(), CALLPRG()
        FROM COMLOT
        WHERE COMLOT.WARECD = _$WARECD
          AND COMLOT.LOTKEY = _$LOTKEY;
      ELSE
        UPDATE COMOUT
        SET OUTQTY = OUTQTY + _$USEQTY
          , MTIME = CALLTIME()
          , MEMP = CALLEMP()
          , MPRG = CALLPRG()
        WHERE COMOUT.OUTKEY = _$OUTKEY;
      END IF;

      INSERT INTO COMOUTLOT (
          OUTKEY
        , LOTKEY
        , WARECD
        , OUTTP
        , OUTDATE
        , OUTQTY
        , PRCCD
        , ITEMID
        , OLDQTY
        , RTIME, REMP, RPRG)
      SELECT
          _$OUTKEY
        , COMLOT.LOTKEY
        , COMLOT.WARECD
        , '04'
        , $WORKSDAY
        , _$USEQTY
        , COMLOT.PRCCD
        , COMLOT.ITEMID
        , _$LOTQTY
        , CALLTIME(), CALLEMP(), CALLPRG()
      FROM COMLOT
      WHERE COMLOT.WARECD = _$WARECD
        AND COMLOT.LOTKEY = _$LOTKEY;

      UPDATE COMLOT
      SET LOTQTY = LOTQTY - _$USEQTY
        , MTIME = CALLTIME()
        , MEMP = CALLEMP()
        , MPRG = CALLPRG()
      WHERE COMLOT.WARECD = _$WARECD
        AND COMLOT.LOTKEY = _$LOTKEY;

      -- 2026-12-10 재고가 실제로 줄었는지 확인 (0행이면 사용 이력만 남는 것 방지)
      IF ROW_COUNT() = 0 THEN
        CALL COMERR(CONCAT('투입로트 재고 차감에 실패했습니다.', '\n- 로트번호: ', _$LOTKEY));
        LEAVE PROC;
      END IF;
    END IF;
  END WHILE;

  -- 6. 실적로트 (양품수량, 불량수량, 라벨번호)
  --    라벨번호(소라벨): 품목 PARTNO·INITCD 가 둘 다 있으면 작업시작일 YYMMDD + INITCD + 순번3자리, 없으면 ''
  SET _$LABELKEY = IFNULL((SELECT IF(IFNULL(MSTITEM.PARTNO, '') <> '' AND IFNULL(MSTITEM.INITCD, '') <> ''
                                    , GETLABELKEY($WORKSDAY, MSTITEM.INITCD), '')
                             FROM MSTITEM
                             WHERE MSTITEM.ITEMID = $ITEMID), '');

  INSERT INTO PRDRSTLOT (
      PRDRSTKEY
    , LOTKEY
    , LOTTIME
    , LOTQTY
    , BADQTY
    , LABELKEY
    , RTIME, REMP, RPRG)
  VALUES (
      _$PRDRSTKEY
    , _$RSTLOTKEY
    , CALLTIME()
    , _$GOODQTY
    , _$BADQTY
    , _$LABELKEY
    , CALLTIME(), CALLEMP(), CALLPRG()
  );

  -- 7. 실적로트 입고 + 현재고 생성 (2026-12-01 양품이 0 이면 양품로트는 만들지 않음, 불량로트만 아래 7-1)
  IF _$GOODQTY > 0 THEN
  SET _$INKEY = GETKEY('INKEY');

  INSERT INTO COMIN (
      INKEY
    , WARECD
    , INTP
    , INDATE
    , INQTY
    , ITEMID
    , PRCCD
    , EMPCD
    , PRDRSTKEY
    , RTIME, REMP, RPRG)
  VALUES (
      _$INKEY
    , _$INWARECD
    , '04'
    , $WORKSDAY
    , _$GOODQTY
    , $ITEMID
    , $PRCCD
    , CALLEMP()
    , _$PRDRSTKEY
    , CALLTIME(), CALLEMP(), CALLPRG()
  );

  INSERT INTO COMINLOT (
      INKEY
    , LOTKEY
    , WARECD
    , INTP
    , INDATE
    , INQTY
    , PRCCD
    , ITEMID
    , OLDQTY
    , RTIME, REMP, RPRG)
  VALUES (
      _$INKEY
    , _$RSTLOTKEY
    , _$INWARECD
    , '04'
    , $WORKSDAY
    , _$GOODQTY
    , $PRCCD
    , $ITEMID
    , 0
    , CALLTIME(), CALLEMP(), CALLPRG()
  );

  INSERT INTO COMLOT (
      LOTKEY
    , WARECD
    , LABELCD
    , LOTQTY
    , ITEMID
    , PRCCD
    , EQMCD
    , CRTTIME
    , CRTQTY
    , PRDDATE
    , PRDRSTKEY
    , RTIME, REMP, RPRG)
  VALUES (
      _$RSTLOTKEY
    , _$INWARECD
    , 'PRD01'
    , _$GOODQTY
    , $ITEMID
    , $PRCCD
    , $EQMCD
    , CALLTIME()
    , _$GOODQTY
    , $WORKSDAY
    , _$PRDRSTKEY
    , CALLTIME(), CALLEMP(), CALLPRG()
  );
  END IF;   -- 양품로트 (2026-12-01)

  -- 7-1. 불량로트 입고 + 현재고 생성 (불량이 있을 때, 로트번호는 양품로트와 같음, 입고유형 05 생산불량등록)
  IF _$BADQTY > 0 THEN
    SET _$INKEY = GETKEY('INKEY');

    INSERT INTO COMIN (
        INKEY
      , WARECD
      , INTP
      , INDATE
      , INQTY
      , ITEMID
      , PRCCD
      , EMPCD
      , PRDRSTKEY
      , RTIME, REMP, RPRG)
    VALUES (
        _$INKEY
      , _$BADWARECD
      , '05'
      , $WORKSDAY
      , _$BADQTY
      , $ITEMID
      , $PRCCD
      , CALLEMP()
      , _$PRDRSTKEY
      , CALLTIME(), CALLEMP(), CALLPRG()
    );

    INSERT INTO COMINLOT (
        INKEY
      , LOTKEY
      , WARECD
      , INTP
      , INDATE
      , INQTY
      , PRCCD
      , ITEMID
      , OLDQTY
      , RTIME, REMP, RPRG)
    VALUES (
        _$INKEY
      , _$RSTLOTKEY
      , _$BADWARECD
      , '05'
      , $WORKSDAY
      , _$BADQTY
      , $PRCCD
      , $ITEMID
      , 0
      , CALLTIME(), CALLEMP(), CALLPRG()
    );

    INSERT INTO COMLOT (
        LOTKEY
      , WARECD
      , LABELCD
      , LOTQTY
      , ITEMID
      , PRCCD
      , EQMCD
      , CRTTIME
      , CRTQTY
      , PRDDATE
      , PRDRSTKEY
      , RTIME, REMP, RPRG)
    VALUES (
        _$RSTLOTKEY
      , _$BADWARECD
      , 'PRD01'
      , _$BADQTY
      , $ITEMID
      , $PRCCD
      , $EQMCD
      , CALLTIME()
      , _$BADQTY
      , $WORKSDAY
      , _$PRDRSTKEY
      , CALLTIME(), CALLEMP(), CALLPRG()
    );
  END IF;

  -- ERP 인터페이스 (작업지시 → 생산실적·실적LOT·소요자재·작업자·불량)
  --   2026-12-01 작업지시는 이번에 새로 만들었을 때만 I (작업조의 두 번째 실적부터는 생산실적만)
  IF _$INSNEW = 'Y' THEN
    CALL IO_ERP_INTERFACE('PRDINS', _$PRDINSKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;
  END IF;

  CALL IO_ERP_INTERFACE('PRDRST', _$PRDRSTKEY, 'I');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  -- 8. 라인 정보 정리 (2026-12-01 다 쓴 투입로트와 이번 불량만. 남은 투입로트·생산품·작업자는 작업조 안에서 이어서 씀 → 작업완료 때 정리)
  DELETE
    FROM PRDLINESCAN
    WHERE PRDLINESCAN.LINECD = $LINECD
      AND PRDLINESCAN.PRCCD = $PRCCD
      AND PRDLINESCAN.EQMCD = $EQMCD
      AND NOT EXISTS (SELECT 1 FROM COMLOT
                       WHERE COMLOT.LOTKEY = PRDLINESCAN.LOTKEY
                         AND COMLOT.WARECD = PRDLINESCAN.WARECD
                         AND COMLOT.LOTQTY > 0);

  DELETE
    FROM PRDLINEBAD
    WHERE PRDLINEBAD.LINECD = $LINECD
      AND PRDLINEBAD.PRCCD = $PRCCD
      AND PRDLINEBAD.EQMCD = $EQMCD;

  -- 결과: 실적로트번호
  SELECT _$RSTLOTKEY AS LOTKEY, _$GOODQTY AS GOODQTY, _$LABELKEY AS LABELKEY;
-- *****************************************************************************
END