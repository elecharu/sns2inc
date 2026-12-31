CREATE DEFINER=`root`@`%` 
PROCEDURE `MES_SNS2`.`TML1010_R08`(
-- *****************************************************************************
-- Comment: 현장터미널 설비부품 입고등록
-- Create:  2026-11-17  생성    한성수  TML1010_R05에서 입고등록·이력·라벨출력 분리
-- Modify:  2026-11-18          한성수  입고취소 추가, MES 기준 발주 잔량 계산 및 입고공장 발주 조회
--          2026-11-24          한성수  발주 품목 일괄 입고·취소 및 라벨 재발행 추가, 재고조회 삭제
--          2026-12-02          한성수  입고 가능 발주상태에 발주(MM110100) 추가
--          2026-12-08          한성수  재고미관리 품목 자동출고(OUT_99) 연동 및 생기팀(44F30) 발주 필터
-- Modify: 2026-12-15 김영철 설비부품 입고일자가 발주일자보다 앞서면 차단
-- Modify: 2026-12-16 김영철 입고일자 형식·미래일자 차단
--         2026-12-21 한성수 입고 가능 발주상태에 납품진행(MM110300) 추가
--         2026-12-30 한성수 입고 가능 발주상태에서 발주(MM110100) 제외, 품목구분에 소모자재(DM100750) 추가
--         2026-12-31 한성수 발주 테이블 MTRREQ·MTRREQD 전환, 입고 가능 기준을 발주상태에서 최종 승인일시(ADMDT)로 변경
-- *****************************************************************************
  IN $SDATE          VARCHAR(10),
  IN $EDATE          VARCHAR(10),
  IN $FACTORYCD      VARCHAR(100),
  IN $CUSTCD         VARCHAR(100),
  IN $INDATE         VARCHAR(10),
  IN $INTP           VARCHAR(100),
  IN $REQNO          VARCHAR(100),
  IN $REQSEQ_LIST    MEDIUMTEXT,
  IN $INQTY_LIST     MEDIUMTEXT,
  IN $EMPCD          VARCHAR(100),
  IN $INOUTKEY_LIST  MEDIUMTEXT,
-- *****************************************************************************
  IN $CALLTYPE       VARCHAR(50)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$OLDQTY    DECIMAL(20, 8);
  DECLARE _$ITEMID    VARCHAR(100);
  DECLARE _$CANQTY    DECIMAL(20, 8);
  DECLARE _$FACTORYCD VARCHAR(10);
  DECLARE _$REQSEQ    VARCHAR(100);
  DECLARE _$ADMDT     VARCHAR(30);
  DECLARE _$INQTY     DECIMAL(20, 8);
  DECLARE _$ITEMCD    VARCHAR(100);
  DECLARE _$SEQ       INT;
  DECLARE _$INOUTKEY  VARCHAR(100);
  DECLARE _$STOCKYN   VARCHAR(1);
  DECLARE _$GROUPKEY  VARCHAR(100);

-- *****************************************************************************
  SET $SDATE     = IFNULL($SDATE, '');
  SET $EDATE     = IFNULL($EDATE, '');
  SET $FACTORYCD = IFNULL($FACTORYCD, '');
  SET $CUSTCD    = IFNULL($CUSTCD, '');

  -- 입고자 입력 확인
  IF $CALLTYPE = 'IN_EQMPARTS' THEN
    IF IFNULL(TRIM($EMPCD), '') = '' THEN
      CALL COMERR('입고자를 선택해주세요.');
      LEAVE PROC;
    END IF;
  END IF;

  CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'LIST_MTRREQ' THEN -- 입고 가능 발주 목록 (최종 승인된 발주)

    SELECT MTRREQ.REQNO,
           LEFT(MTRREQ.REQDATE, 10) AS REQDATE,
           CONCAT(COALESCE(MSTCUST.CUSTNM, REQD.CUSTCD, ''),
                  IF(REQD.CUSTCNT > 1, CONCAT(' 외 ', REQD.CUSTCNT - 1, '곳'), '')) AS CUSTNM,  -- 거래처는 품목별 지정
           CASE
             WHEN MSTEMP.EMPNM IS NOT NULL THEN MSTEMP.EMPNM
             WHEN COALESCE(MTRREQ.ADMID, '') IN ('', '0') THEN ''
             ELSE CAST(MTRREQ.ADMID AS CHAR)
           END AS ADMEMPNM,
           LEFT(MTRREQ.ADMDT, 16) AS ADMDT
    FROM MTRREQ
    INNER JOIN (SELECT MTRREQD.REQNO,
                       MIN(CASE WHEN $CUSTCD = '' OR MTRREQD.CUSTCD = $CUSTCD THEN MTRREQD.CUSTCD END) AS CUSTCD,
                       COUNT(DISTINCT MTRREQD.CUSTCD) AS CUSTCNT
                FROM MTRREQD
                INNER JOIN MSTITEM
                  ON MSTITEM.ITEMID = MTRREQD.ITEMID
                LEFT JOIN (SELECT MTRODRKEY, MTRODRSEQ, SUM(INOUTQTY) AS INQTY
                           FROM INOUT_EQMPARTS
                           WHERE INOROUT = 'IN'
                             AND MTRODRKEY <> ''
                           GROUP BY MTRODRKEY, MTRODRSEQ) INSUM
                  ON INSUM.MTRODRKEY = MTRREQD.REQNO  -- 입고이력의 발주번호·순번 = REQNO·REQSEQ
                 AND INSUM.MTRODRSEQ = MTRREQD.REQSEQ
                WHERE MSTITEM.COMPANYCD = '60'
                  AND MSTITEM.ITEMCG IN ('DM100700', 'DM100750')
                  AND IFNULL(MTRREQD.REQQTY, 0) > IFNULL(INSUM.INQTY, 0)
                GROUP BY MTRREQD.REQNO) REQD
      ON REQD.REQNO = MTRREQ.REQNO
    LEFT JOIN MSTCUST
      ON MSTCUST.CUSTCD = REQD.CUSTCD
    LEFT JOIN MSTEMP
      ON MSTEMP.EMPID = CAST(MTRREQ.ADMID AS CHAR)
    WHERE MTRREQ.REQDEPT = '44F30'  -- 생산기술보전팀 발주만
      AND COALESCE(MTRREQ.ADMDT, '') <> ''  -- 최종 승인된 발주만
      AND ($FACTORYCD = '' OR MTRREQ.FACTORYCD = $FACTORYCD)
      AND ($SDATE = '' OR MTRREQ.REQDATE >= $SDATE)
      AND ($EDATE = '' OR MTRREQ.REQDATE < DATE_ADD($EDATE, INTERVAL 1 DAY))
      AND ($CUSTCD = '' OR REQD.CUSTCD IS NOT NULL)
    ORDER BY MTRREQ.REQDATE DESC, MTRREQ.REQNO DESC;

-- *****************************************************************************

  WHEN 'LIST_MTRREQD' THEN -- 선택 발주 입고 가능 품목

    SELECT MTRREQD.REQNO,
           MTRREQD.REQSEQ,
           CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID,
           IFNULL(MSTCUST.CUSTNM, MTRREQD.CUSTCD) AS CUSTNM,
           MSTITEM.ITEMCD,
           MSTITEM.ITEMNM,
           MSTITEM.ITEMSPEC,
           CAST(IFNULL(MTRREQD.REQQTY, 0) AS DOUBLE) AS REQQTY,
           CAST(IFNULL(MTRREQD.REQQTY, 0) - IFNULL(INSUM.INQTY, 0) AS DOUBLE) AS REMAINQTY,
           CAST(IFNULL(MTRREQD.REQQTY, 0) - IFNULL(INSUM.INQTY, 0) AS DOUBLE) AS INQTY
    FROM MTRREQD
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = MTRREQD.ITEMID
    LEFT JOIN MSTCUST
      ON MSTCUST.CUSTCD = MTRREQD.CUSTCD
    LEFT JOIN (SELECT MTRODRSEQ, SUM(INOUTQTY) AS INQTY
               FROM INOUT_EQMPARTS
               WHERE MTRODRKEY = $REQNO
                 AND INOROUT = 'IN'
               GROUP BY MTRODRSEQ) INSUM
      ON INSUM.MTRODRSEQ = MTRREQD.REQSEQ
    WHERE MTRREQD.REQNO = $REQNO
      AND MSTITEM.COMPANYCD = '60'
      AND MSTITEM.ITEMCG IN ('DM100700', 'DM100750')
      AND IFNULL(MTRREQD.REQQTY, 0) > IFNULL(INSUM.INQTY, 0)
    ORDER BY MTRREQD.REQSEQ;

-- *****************************************************************************

  WHEN 'IN_EQMPARTS' THEN -- 발주 품목별 일괄 입고등록

    IF IFNULL($REQNO, '') = '' THEN
      CALL COMERR('입고할 발주를 선택해주세요.');
      LEAVE PROC;
    END IF;

    IF IFNULL($INDATE, '') = '' THEN
      CALL COMERR('입고일자를 입력하십시오.');
      LEAVE PROC;
    END IF;

    -- 2026-12-16 입고일자는 YYYY-MM-DD 형식의 실제 날짜여야 하고, 오늘보다 미래일 수 없다
    IF IFNULL(DATE_FORMAT(STR_TO_DATE($INDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $INDATE THEN
      CALL COMERR(CONCAT('입고일자 형식이 올바르지 않습니다. [', $INDATE, '] YYYY-MM-DD'));
      LEAVE PROC;
    END IF;

    IF $INDATE > GETDATE() THEN
      CALL COMERR(CONCAT('입고일자는 오늘보다 미래일 수 없습니다. [', $INDATE, ']'));
      LEAVE PROC;
    END IF;

    -- 2026-12-15 입고일자가 발주일자보다 앞서면 입고할 수 없다
    IF EXISTS (SELECT 1 FROM MTRREQ WHERE MTRREQ.REQNO = $REQNO AND LEFT(MTRREQ.REQDATE, 10) > $INDATE) THEN
      CALL COMERR(CONCAT('발주일자보다 앞선 일자로 입고할 수 없습니다.', '\n- 입고일자: ', $INDATE));
      LEAVE PROC;
    END IF;

    IF IFNULL($INTP, '') = '' THEN
      CALL COMERR('입고구분을 선택해주세요.');
      LEAVE PROC;
    END IF;

    -- 품목별 입고수량
    DROP TEMPORARY TABLE IF EXISTS TEMP_IN;
    CREATE TEMPORARY TABLE TEMP_IN (
        SEQ       INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
        REQSEQ    INT,
        INQTY     DECIMAL(20, 8),
        ITEMID    VARCHAR(100) DEFAULT '',
        DONEYN    VARCHAR(1) DEFAULT 'N'
    );

    SET $REQSEQ_LIST = IFNULL($REQSEQ_LIST, '');
    SET $INQTY_LIST  = IFNULL($INQTY_LIST, '');

    WHILE LENGTH($REQSEQ_LIST) > 0 DO
      CALL COMSPLIT($REQSEQ_LIST, _$REQSEQ);
      CALL COMSPLIT($INQTY_LIST, _$INQTY);

      IF IFNULL(_$INQTY, 0) < 0 THEN
        CALL COMERR('입고수량은 0보다 작을 수 없습니다.');
        LEAVE PROC;
      END IF;

      IF IFNULL(_$REQSEQ, '') <> '' AND IFNULL(_$INQTY, 0) > 0 THEN
        INSERT INTO TEMP_IN (REQSEQ, INQTY)
        VALUES (_$REQSEQ, _$INQTY);
      END IF;
    END WHILE;

    IF NOT EXISTS (SELECT 1 FROM TEMP_IN) THEN
      CALL COMERR('입고수량을 0보다 크게 입력하십시오.');
      LEAVE PROC;
    END IF;

    -- 발주 공장·최종 승인일시 취득 (동시 입고 잠금)
    SELECT MAX(FACTORYCD), MAX(ADMDT)
      INTO _$FACTORYCD, _$ADMDT
    FROM MTRREQ
    WHERE REQNO = $REQNO
    FOR UPDATE;

    IF IFNULL(_$FACTORYCD, '') = '' THEN
      CALL COMERR('입고할 발주 정보가 없습니다.');
      LEAVE PROC;
    END IF;

    IF IFNULL(_$ADMDT, '') = '' THEN
      CALL COMERR('승인되지 않은 발주는 입고할 수 없습니다.');
      LEAVE PROC;
    END IF;

    -- 입고 가능 품목 확인 (설비자재·소모자재)
    SET _$ITEMCD = (SELECT IFNULL(MSTITEM.ITEMCD, CAST(TEMP_IN.REQSEQ AS CHAR))
                    FROM TEMP_IN
                    LEFT JOIN MTRREQD
                      ON MTRREQD.REQNO = $REQNO
                     AND MTRREQD.REQSEQ = TEMP_IN.REQSEQ
                    LEFT JOIN MSTITEM
                      ON MSTITEM.ITEMID = MTRREQD.ITEMID
                    WHERE MTRREQD.REQNO IS NULL
                       OR IFNULL(MSTITEM.ITEMCG, '') NOT IN ('DM100700', 'DM100750')
                    LIMIT 1);

    IF _$ITEMCD IS NOT NULL THEN
      CALL COMERR(CONCAT('입고할 수 없는 발주 품목입니다. (', _$ITEMCD, ')'));
      LEAVE PROC;
    END IF;

    -- 미입고량 초과 확인 (발주량 - MES 입고 이력 합계)
    SET _$ITEMCD = (SELECT MSTITEM.ITEMCD
                    FROM TEMP_IN
                    INNER JOIN MTRREQD
                      ON MTRREQD.REQNO = $REQNO
                     AND MTRREQD.REQSEQ = TEMP_IN.REQSEQ
                    INNER JOIN MSTITEM
                      ON MSTITEM.ITEMID = MTRREQD.ITEMID
                    LEFT JOIN (SELECT MTRODRSEQ, SUM(INOUTQTY) AS INQTY
                               FROM INOUT_EQMPARTS
                               WHERE MTRODRKEY = $REQNO
                                 AND INOROUT = 'IN'
                               GROUP BY MTRODRSEQ) INSUM
                      ON INSUM.MTRODRSEQ = TEMP_IN.REQSEQ
                    WHERE TEMP_IN.INQTY > IFNULL(MTRREQD.REQQTY, 0) - IFNULL(INSUM.INQTY, 0)
                    LIMIT 1);

    IF _$ITEMCD IS NOT NULL THEN
      CALL COMERR(CONCAT('입고수량이 미입고량보다 많습니다. (', _$ITEMCD, ')'));
      LEAVE PROC;
    END IF;

    -- 입고 품목ID 반영
    UPDATE TEMP_IN
    INNER JOIN MTRREQD
      ON MTRREQD.REQNO = $REQNO
     AND MTRREQD.REQSEQ = TEMP_IN.REQSEQ
    SET TEMP_IN.ITEMID = MTRREQD.ITEMID;

    -- 발주 입고공장 설비부품 재고 정보 확인
    SET _$ITEMCD = (SELECT MSTITEM.ITEMCD
                    FROM TEMP_IN
                    INNER JOIN MSTITEM
                      ON MSTITEM.ITEMID = TEMP_IN.ITEMID
                    LEFT JOIN MSTITEM_EQMPARTS
                      ON MSTITEM_EQMPARTS.ITEMID = TEMP_IN.ITEMID
                     AND MSTITEM_EQMPARTS.FACTORYCD = _$FACTORYCD
                    WHERE MSTITEM_EQMPARTS.ITEMID IS NULL
                    LIMIT 1);

    IF _$ITEMCD IS NOT NULL THEN
      CALL COMERR(CONCAT('입고공장 설비부품 재고 정보가 없습니다. (', _$ITEMCD, ')'));
      LEAVE PROC;
    END IF;

    -- 품목별 입고 이력 등록 및 재고 증가 (재고미관리 품목은 즉시 출고)
    WHILE EXISTS (SELECT 1 FROM TEMP_IN WHERE DONEYN = 'N') DO
      SET _$SEQ = (SELECT MIN(SEQ) FROM TEMP_IN WHERE DONEYN = 'N');

      SELECT REQSEQ, INQTY, ITEMID
        INTO _$REQSEQ, _$INQTY, _$ITEMID
      FROM TEMP_IN
      WHERE SEQ = _$SEQ;

      SELECT LOTQTY, STOCKYN
        INTO _$OLDQTY, _$STOCKYN
      FROM MSTITEM_EQMPARTS
      WHERE ITEMID = _$ITEMID
        AND FACTORYCD = _$FACTORYCD
      LIMIT 1
      FOR UPDATE;

      -- 재고미관리 품목은 입고·자동출고를 같은 그룹키로 연결
      SET _$GROUPKEY = IF(_$STOCKYN = 'N', GETKEY('GETGROUPKEY'), '');

      INSERT INTO INOUT_EQMPARTS (
          INOUTKEY, INOROUT, INOUTDATE, INOUTTP_EQMPARTS, INOUTQTY, OLDQTY,
          ITEMID, EMPCD, MTRODRKEY, MTRODRSEQ, GROUPKEY, REMARK,
          RTIME, REMP, RPRG
      ) VALUES (
          GETKEY('INOUTKEY'), 'IN', $INDATE, $INTP, _$INQTY, _$OLDQTY,
          _$ITEMID, $EMPCD, $REQNO, _$REQSEQ, _$GROUPKEY, '',
          CALLTIME(), CALLEMP(), CALLPRG()
      );

      IF _$STOCKYN = 'N' THEN
        -- 입고수량 즉시 출고 (설비·라인 없이 OUT_99, 재고 변동 없음)
        INSERT INTO INOUT_EQMPARTS (
            INOUTKEY, INOROUT, INOUTDATE, INOUTTP_EQMPARTS, INOUTQTY, OLDQTY,
            ITEMID, EMPCD, GROUPKEY, REMARK,
            RTIME, REMP, RPRG
        ) VALUES (
            GETKEY('INOUTKEY'), 'OUT', $INDATE, 'OUT_99', _$INQTY, _$OLDQTY + _$INQTY,
            _$ITEMID, $EMPCD, _$GROUPKEY, '',
            CALLTIME(), CALLEMP(), CALLPRG()
        );
      ELSE
        UPDATE MSTITEM_EQMPARTS
        SET LOTQTY = LOTQTY + _$INQTY,
            MTIME  = CALLTIME(),
            MEMP   = CALLEMP(),
            MPRG   = CALLPRG()
        WHERE ITEMID = _$ITEMID
          AND FACTORYCD = _$FACTORYCD;
      END IF;

      UPDATE TEMP_IN
      SET DONEYN = 'Y'
      WHERE SEQ = _$SEQ;
    END WHILE;

    -- 입고 품목 라벨 출력 데이터 반환
    SELECT 'EQMPARTS' AS LABELCD;

    SELECT MSTITEM.ITEMNM, MSTITEM.ITEMCD, MSTITEM.ITEMID
    FROM TEMP_IN
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = TEMP_IN.ITEMID
    ORDER BY TEMP_IN.SEQ;

-- *****************************************************************************

  WHEN 'LIST_IN_EQMPARTS' THEN -- 입고 이력 조회

    SELECT INOUT_EQMPARTS.INOUTKEY, INOUT_EQMPARTS.INOUTDATE,
           INOUT_EQMPARTS.MTRODRKEY AS REQNO,
           IFNULL(MSTCUST.CUSTNM, IFNULL(MTRREQD.CUSTCD, '')) AS CUSTNM,
           MSTITEM.ITEMCD, MSTITEM.ITEMNM,
           CAST(INOUT_EQMPARTS.INOUTQTY AS DOUBLE) AS INQTY,
           GPCD('EMPCD', INOUT_EQMPARTS.EMPCD) AS EMPNM,
           INOUT_EQMPARTS.RTIME
    FROM INOUT_EQMPARTS
    LEFT JOIN MSTITEM
      ON MSTITEM.ITEMID = INOUT_EQMPARTS.ITEMID
    LEFT JOIN MTRREQ
      ON MTRREQ.REQNO = INOUT_EQMPARTS.MTRODRKEY
    LEFT JOIN MTRREQD
      ON MTRREQD.REQNO = INOUT_EQMPARTS.MTRODRKEY
     AND MTRREQD.REQSEQ = INOUT_EQMPARTS.MTRODRSEQ
    LEFT JOIN MSTCUST
      ON MSTCUST.CUSTCD = MTRREQD.CUSTCD
    WHERE INOUT_EQMPARTS.INOROUT = 'IN'
      AND INOUT_EQMPARTS.GROUPKEY = ''   -- 재고미관리 자동출고된 입고 제외
      AND ($FACTORYCD = '' OR IFNULL(MTRREQ.FACTORYCD, '07') = $FACTORYCD)
      AND ($CUSTCD = '' OR MTRREQD.CUSTCD = $CUSTCD)
      AND ($SDATE = '' OR INOUT_EQMPARTS.INOUTDATE >= $SDATE)
      AND ($EDATE = '' OR INOUT_EQMPARTS.INOUTDATE <= $EDATE)
    ORDER BY INOUT_EQMPARTS.RTIME DESC;

-- *****************************************************************************

  WHEN 'CANCEL_IN_EQMPARTS' THEN -- 입고 이력 일괄 취소

    IF IFNULL($INOUTKEY_LIST, '') = '' THEN
      CALL COMERR('입고 취소할 이력을 체크해주세요.');
      LEAVE PROC;
    END IF;

    WHILE LENGTH($INOUTKEY_LIST) > 0 DO
      CALL COMSPLIT($INOUTKEY_LIST, _$INOUTKEY);

      IF IFNULL(_$INOUTKEY, '') <> '' THEN
        -- 취소할 입고 이력·입고공장 취득 (발주 없는 입고는 2공장, 재고미관리 자동출고된 입고 제외)
        SELECT MAX(INOUT_EQMPARTS.ITEMID), MAX(INOUT_EQMPARTS.INOUTQTY), MAX(IFNULL(MTRREQ.FACTORYCD, '07'))
          INTO _$ITEMID, _$CANQTY, _$FACTORYCD
        FROM INOUT_EQMPARTS
        LEFT JOIN MTRREQ
          ON MTRREQ.REQNO = INOUT_EQMPARTS.MTRODRKEY
        WHERE INOUT_EQMPARTS.INOUTKEY = _$INOUTKEY
          AND INOUT_EQMPARTS.INOROUT = 'IN'
          AND INOUT_EQMPARTS.GROUPKEY = ''
        FOR UPDATE;

        IF _$ITEMID IS NULL THEN
          CALL COMERR('취소할 입고 이력이 없습니다. 다시 조회해주세요.');
          LEAVE PROC;
        END IF;

        -- 입고 후 출고되어 현재고가 부족하면 취소 불가
        SET _$OLDQTY = IFNULL((SELECT LOTQTY FROM MSTITEM_EQMPARTS WHERE ITEMID = _$ITEMID AND FACTORYCD = _$FACTORYCD LIMIT 1 FOR UPDATE), 0);
        IF _$OLDQTY < _$CANQTY THEN
          SET _$ITEMCD = (SELECT ITEMCD FROM MSTITEM WHERE ITEMID = _$ITEMID);
          CALL COMERR(CONCAT('현재고가 입고수량보다 적어 입고를 취소할 수 없습니다. (', IFNULL(_$ITEMCD, _$ITEMID), ')'));
          LEAVE PROC;
        END IF;

        -- 입고 이력 삭제
        DELETE FROM INOUT_EQMPARTS
        WHERE INOUTKEY = _$INOUTKEY;

        -- 설비부품 재고 차감
        UPDATE MSTITEM_EQMPARTS
        SET LOTQTY = LOTQTY - _$CANQTY,
            MTIME  = CALLTIME(),
            MEMP   = CALLEMP(),
            MPRG   = CALLPRG()
        WHERE ITEMID = _$ITEMID
          AND FACTORYCD = _$FACTORYCD;
      END IF;
    END WHILE;

-- *****************************************************************************

  WHEN 'LABEL_REPRINT' THEN -- 입고 이력 라벨 재발행

    IF IFNULL($INOUTKEY_LIST, '') = '' THEN
      CALL COMERR('라벨을 재발행할 이력을 체크해주세요.');
      LEAVE PROC;
    END IF;

    DROP TEMPORARY TABLE IF EXISTS TEMP_LABEL;
    CREATE TEMPORARY TABLE TEMP_LABEL (
        SEQ      INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
        INOUTKEY VARCHAR(100)
    );

    WHILE LENGTH($INOUTKEY_LIST) > 0 DO
      CALL COMSPLIT($INOUTKEY_LIST, _$INOUTKEY);

      IF IFNULL(_$INOUTKEY, '') <> '' THEN
        INSERT INTO TEMP_LABEL (INOUTKEY)
        VALUES (_$INOUTKEY);
      END IF;
    END WHILE;

    SELECT 'EQMPARTS' AS LABELCD;

    SELECT MSTITEM.ITEMNM, MSTITEM.ITEMCD, MSTITEM.ITEMID
    FROM TEMP_LABEL
    INNER JOIN INOUT_EQMPARTS
      ON INOUT_EQMPARTS.INOUTKEY = TEMP_LABEL.INOUTKEY
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = INOUT_EQMPARTS.ITEMID
    ORDER BY TEMP_LABEL.SEQ;

-- *****************************************************************************

  END CASE;

END
