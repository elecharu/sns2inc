CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TML1030_R01(
-- *****************************************************************************
-- Comment: 현장터미널 생산팀 소모품 입고등록
-- Create:  2026-10-27 17:36 : 김영철
-- Modify: 2026-11-11: 입고/출고 등록 시 ERP 인터페이스(USEINOUT) 송신 추가
-- Modify: 2026-12-16 김영철 입고일자 형식·미래일자 차단
--         2026-12-01 김영철 입고등록 전용으로 분리(출고·출고이력은 TML1030_R04), 설비부품 입고(TML1010_R08) 형식으로 변경
--                           발주 목록(업체·소모품 FIND 조건)·발주 품목(단가) 조회, 발주 품목별 일괄 입고, 입고 이력 조회
--         2026-12-14 신정수 입고취소(CANCEL_IN_PRDCONSUM) 추가 : 현재고 확인 → ERP D 송신 → 입고이력 삭제 → 재고 차감 (발주 미입고량은 이력 합계라 자동 복원)
--                           파라미터 $INOUTKEY 추가 (SYSTEM_PARAMETERS 갱신 필요)
-- *****************************************************************************
  IN $SDATE          VARCHAR(10),
  IN $EDATE          VARCHAR(10),
  IN $CUSTCD         VARCHAR(100),
  IN $ITEMID         VARCHAR(100),   -- 소모품 (조회조건 FIND 값 = 품목ID)
  IN $INDATE         VARCHAR(10),
  IN $MTRODRKEY      VARCHAR(100),
  IN $MTRODRSEQ_LIST MEDIUMTEXT,
  IN $INQTY_LIST     MEDIUMTEXT,
  IN $EMPCD          VARCHAR(100),
  IN $INOUTKEY       VARCHAR(100),   -- 2026-12-14 입고취소할 입고이력 번호
-- *****************************************************************************
  IN $CALLTYPE       VARCHAR(50)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  DECLARE _$OLDQTY    DECIMAL(20, 8);
  DECLARE _$INQTY     DECIMAL(20, 8);
  DECLARE _$MTRODRSEQ VARCHAR(100);
  DECLARE _$ITEMID    VARCHAR(100);
  DECLARE _$ITEMCD    VARCHAR(100);
  DECLARE _$SEQ       INT;
  DECLARE _$INOUTKEY  VARCHAR(100);

-- *****************************************************************************
  SET $SDATE  = TRIM(IFNULL($SDATE, ''));
  SET $EDATE  = TRIM(IFNULL($EDATE, ''));
  SET $CUSTCD = TRIM(IFNULL($CUSTCD, ''));
  SET $ITEMID = TRIM(IFNULL($ITEMID, ''));

  CASE $CALLTYPE
-- *****************************************************************************
  WHEN 'LIST_MTRODR' THEN -- 입고 가능 소모품 발주 목록 (소모품코드·명 조건은 그 품목이 든 발주만)

    SELECT MTRODR.MTRODRKEY, MTRODR.MTRODRDATE,
           GPCD('MM110', MTRODR.MTRODRSTT) AS MTRODRSTTNM,
           IFNULL(MSTCUST.CUSTNM, MTRODR.CUSTCD) AS CUSTNM
      FROM MTRODR
     INNER JOIN (SELECT MTRODRD.MTRODRKEY
                   FROM MTRODRD
                  INNER JOIN MSTITEM ON MSTITEM.ITEMID = MTRODRD.ITEMID
                   LEFT JOIN (SELECT MTRODRKEY, MTRODRSEQ, SUM(INOUTQTY) AS INQTY
                                FROM INOUT_PRDCONSUM
                               WHERE INOROUT = 'IN'
                                 AND MTRODRKEY <> ''
                               GROUP BY MTRODRKEY, MTRODRSEQ) AS INSUM
                     ON INSUM.MTRODRKEY = MTRODRD.MTRODRKEY
                    AND INSUM.MTRODRSEQ = MTRODRD.MTRODRSEQ
                  WHERE MSTITEM.COMPANYCD = '60'
                    AND MSTITEM.ITEMCG = 'DM100750'
                    AND MTRODRD.MTRODRSTT IN ('MM110201', 'MM110300')
                    AND IFNULL(MTRODRD.ODRQTY, 0) > IFNULL(INSUM.INQTY, 0)
                    AND ($ITEMID = '' OR MSTITEM.ITEMID = $ITEMID)   -- 소모품 FIND
                  GROUP BY MTRODRD.MTRODRKEY) AS ODRD
        ON ODRD.MTRODRKEY = MTRODR.MTRODRKEY
      LEFT JOIN MSTCUST ON MSTCUST.CUSTCD = MTRODR.CUSTCD
     WHERE ($SDATE = '' OR MTRODR.MTRODRDATE >= $SDATE)
       AND ($EDATE = '' OR MTRODR.MTRODRDATE <= $EDATE)
       AND ($CUSTCD = '' OR MTRODR.CUSTCD = $CUSTCD)
     ORDER BY MTRODR.MTRODRDATE DESC, MTRODR.MTRODRKEY DESC;

-- *****************************************************************************
  WHEN 'LIST_MTRODRD' THEN -- 선택 발주의 입고 가능 소모품 (입고수량 기본값 = 미입고량)

    SELECT MTRODRD.MTRODRKEY, MTRODRD.MTRODRSEQ,
           CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID,
           MSTITEM.ITEMCD, MSTITEM.ITEMNM, MSTITEM.ITEMSPEC,
           CAST(IFNULL(MTRODRD.MTRODRPRICE, 0) AS DOUBLE) AS MTRODRPRICE,
           CAST(IFNULL(MTRODRD.ODRQTY, 0) AS DOUBLE) AS ODRQTY,
           CAST(IFNULL(MTRODRD.ODRQTY, 0) - IFNULL(INSUM.INQTY, 0) AS DOUBLE) AS REMAINQTY,
           CAST(IFNULL(MTRODRD.ODRQTY, 0) - IFNULL(INSUM.INQTY, 0) AS DOUBLE) AS INQTY
      FROM MTRODRD
     INNER JOIN MSTITEM ON MSTITEM.ITEMID = MTRODRD.ITEMID
      LEFT JOIN (SELECT MTRODRSEQ, SUM(INOUTQTY) AS INQTY
                   FROM INOUT_PRDCONSUM
                  WHERE MTRODRKEY = $MTRODRKEY
                    AND INOROUT = 'IN'
                  GROUP BY MTRODRSEQ) AS INSUM
        ON INSUM.MTRODRSEQ = MTRODRD.MTRODRSEQ
     WHERE MTRODRD.MTRODRKEY = $MTRODRKEY
       AND MSTITEM.COMPANYCD = '60'
       AND MSTITEM.ITEMCG = 'DM100750'
       AND MTRODRD.MTRODRSTT IN ('MM110201', 'MM110300')
       AND IFNULL(MTRODRD.ODRQTY, 0) > IFNULL(INSUM.INQTY, 0)
     ORDER BY MTRODRD.MTRODRSEQ;

-- *****************************************************************************
  WHEN 'IN_PRDCONSUM' THEN -- 발주 품목별 일괄 입고등록 (입고이력 + ERP 인터페이스 + 재고 증가)

    SET $EMPCD = TRIM(IFNULL($EMPCD, ''));
    SET $MTRODRKEY = TRIM(IFNULL($MTRODRKEY, ''));

    IF $MTRODRKEY = '' THEN
      CALL COMERR('입고할 발주를 선택해주세요.');
      LEAVE PROC;
    END IF;

    IF $EMPCD = '' THEN
      CALL COMERR('입고자를 선택해주세요.');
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

    -- 품목별 입고수량
    DROP TEMPORARY TABLE IF EXISTS TEMP_IN;
    CREATE TEMPORARY TABLE TEMP_IN (
        SEQ       INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
        MTRODRSEQ INT,
        INQTY     DECIMAL(20, 8),
        ITEMID    VARCHAR(100) DEFAULT '',
        DONEYN    VARCHAR(1) DEFAULT 'N'
    );

    SET $MTRODRSEQ_LIST = IFNULL($MTRODRSEQ_LIST, '');
    SET $INQTY_LIST     = IFNULL($INQTY_LIST, '');

    WHILE LENGTH($MTRODRSEQ_LIST) > 0 DO
      CALL COMSPLIT($MTRODRSEQ_LIST, _$MTRODRSEQ);
      CALL COMSPLIT($INQTY_LIST, _$INQTY);

      IF IFNULL(_$INQTY, 0) < 0 THEN
        CALL COMERR('입고수량은 0보다 작을 수 없습니다.');
        LEAVE PROC;
      END IF;

      IF IFNULL(_$MTRODRSEQ, '') <> '' AND IFNULL(_$INQTY, 0) > 0 THEN
        INSERT INTO TEMP_IN (MTRODRSEQ, INQTY)
        VALUES (_$MTRODRSEQ, _$INQTY);
      END IF;
    END WHILE;

    IF NOT EXISTS (SELECT 1 FROM TEMP_IN) THEN
      CALL COMERR('입고수량을 0보다 크게 입력하십시오.');
      LEAVE PROC;
    END IF;

    -- 같은 발주 동시 입고 잠금
    IF NOT EXISTS (SELECT 1 FROM MTRODR WHERE MTRODRKEY = $MTRODRKEY FOR UPDATE) THEN
      CALL COMERR('입고할 발주 정보가 없습니다.');
      LEAVE PROC;
    END IF;

    -- 입고 가능 품목 확인 (소모자재·발주확정/입고중 상태)
    SET _$ITEMCD = (SELECT IFNULL(MSTITEM.ITEMCD, CAST(TEMP_IN.MTRODRSEQ AS CHAR))
                      FROM TEMP_IN
                      LEFT JOIN MTRODRD ON MTRODRD.MTRODRKEY = $MTRODRKEY
                                       AND MTRODRD.MTRODRSEQ = TEMP_IN.MTRODRSEQ
                      LEFT JOIN MSTITEM ON MSTITEM.ITEMID = MTRODRD.ITEMID
                     WHERE MTRODRD.MTRODRKEY IS NULL
                        OR IFNULL(MSTITEM.ITEMCG, '') <> 'DM100750'
                        OR IFNULL(MTRODRD.MTRODRSTT, '') NOT IN ('MM110201', 'MM110300')
                     LIMIT 1);

    IF _$ITEMCD IS NOT NULL THEN
      CALL COMERR(CONCAT('입고할 수 없는 발주 품목입니다. (', _$ITEMCD, ')'));
      LEAVE PROC;
    END IF;

    -- 미입고량 초과 확인 (발주량 - MES 입고 이력 합계)
    SET _$ITEMCD = (SELECT MSTITEM.ITEMCD
                      FROM TEMP_IN
                     INNER JOIN MTRODRD ON MTRODRD.MTRODRKEY = $MTRODRKEY
                                       AND MTRODRD.MTRODRSEQ = TEMP_IN.MTRODRSEQ
                     INNER JOIN MSTITEM ON MSTITEM.ITEMID = MTRODRD.ITEMID
                      LEFT JOIN (SELECT MTRODRSEQ, SUM(INOUTQTY) AS INQTY
                                   FROM INOUT_PRDCONSUM
                                  WHERE MTRODRKEY = $MTRODRKEY
                                    AND INOROUT = 'IN'
                                  GROUP BY MTRODRSEQ) AS INSUM
                        ON INSUM.MTRODRSEQ = TEMP_IN.MTRODRSEQ
                     WHERE TEMP_IN.INQTY > IFNULL(MTRODRD.ODRQTY, 0) - IFNULL(INSUM.INQTY, 0)
                     LIMIT 1);

    IF _$ITEMCD IS NOT NULL THEN
      CALL COMERR(CONCAT('입고수량이 미입고량보다 많습니다. (', _$ITEMCD, ')'));
      LEAVE PROC;
    END IF;

    -- 입고 품목ID 반영
    UPDATE TEMP_IN
     INNER JOIN MTRODRD ON MTRODRD.MTRODRKEY = $MTRODRKEY
                       AND MTRODRD.MTRODRSEQ = TEMP_IN.MTRODRSEQ
       SET TEMP_IN.ITEMID = MTRODRD.ITEMID;

    -- 품목별 입고 이력 등록 → ERP 인터페이스 → 재고 증가
    WHILE EXISTS (SELECT 1 FROM TEMP_IN WHERE DONEYN = 'N') DO
      SET _$SEQ = (SELECT MIN(SEQ) FROM TEMP_IN WHERE DONEYN = 'N');

      SELECT MTRODRSEQ, INQTY, ITEMID
        INTO _$MTRODRSEQ, _$INQTY, _$ITEMID
        FROM TEMP_IN
       WHERE SEQ = _$SEQ;

      -- 기존 재고량
      SET _$OLDQTY = IFNULL((SELECT MSTITEM_PRDCONSUM.LOTQTY
                               FROM MSTITEM_PRDCONSUM
                              WHERE MSTITEM_PRDCONSUM.ITEMID = _$ITEMID
                                AND MSTITEM_PRDCONSUM.FACTORYCD = '07'), 0);

      SET _$INOUTKEY = GETKEY('INOUTKEY');

      INSERT INTO INOUT_PRDCONSUM (
        INOUTKEY, INOROUT, INOUTDATE, INOUTTP_PRDCONSUM, INOUTQTY,
        OLDQTY, ITEMID, EMPCD, MTRODRKEY, MTRODRSEQ,
        REMARK, RTIME, REMP, RPRG
      ) VALUES (
        _$INOUTKEY, 'IN', $INDATE, 'IN_01', _$INQTY,
        _$OLDQTY, _$ITEMID, $EMPCD, $MTRODRKEY, _$MTRODRSEQ,
        '', CALLTIME(), CALLEMP(), CALLPRG()
      );

      -- ERP 인터페이스 (소모자재 입출내역 : 입고)
      CALL IO_ERP_INTERFACE('USEINOUT', _$INOUTKEY, 'I');

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;

      -- 소모품 재고 반영 (없으면 등록, 있으면 누적)
      IF EXISTS (SELECT 1
                   FROM MSTITEM_PRDCONSUM
                  WHERE MSTITEM_PRDCONSUM.FACTORYCD = '07'
                    AND MSTITEM_PRDCONSUM.ITEMID = _$ITEMID) THEN
        UPDATE MSTITEM_PRDCONSUM
           SET MSTITEM_PRDCONSUM.LOTQTY = MSTITEM_PRDCONSUM.LOTQTY + _$INQTY,
               MSTITEM_PRDCONSUM.MTIME = CALLTIME(),
               MSTITEM_PRDCONSUM.MEMP = CALLEMP(),
               MSTITEM_PRDCONSUM.MPRG = CALLPRG()
         WHERE MSTITEM_PRDCONSUM.FACTORYCD = '07'
           AND MSTITEM_PRDCONSUM.ITEMID = _$ITEMID;
      ELSE
        INSERT INTO MSTITEM_PRDCONSUM (
          FACTORYCD, ITEMID, SAFEQTY, LOTQTY,
          RTIME, REMP, RPRG
        ) VALUES (
          '07', _$ITEMID, 0, _$INQTY,
          CALLTIME(), CALLEMP(), CALLPRG()
        );
      END IF;

      UPDATE TEMP_IN SET DONEYN = 'Y' WHERE SEQ = _$SEQ;
    END WHILE;

-- *****************************************************************************
  WHEN 'LIST_IN_PRDCONSUM' THEN -- 소모품 입고 이력 조회 (입고만: 입고일자·업체·소모품코드 조건)

    SELECT INOUT_PRDCONSUM.INOUTKEY,
           INOUT_PRDCONSUM.INOUTDATE,
           IFNULL(INOUT_PRDCONSUM.MTRODRKEY, '') AS MTRODRKEY,
           IFNULL(MSTCUST.CUSTNM, '') AS CUSTNM,
           MSTITEM.ITEMCD,
           MSTITEM.ITEMNM,
           CAST(INOUT_PRDCONSUM.INOUTQTY AS DOUBLE) AS INQTY,
           GPCD('EMPCD', INOUT_PRDCONSUM.EMPCD) AS EMPNM,
           INOUT_PRDCONSUM.RTIME
      FROM INOUT_PRDCONSUM
     INNER JOIN MSTITEM ON MSTITEM.ITEMID = INOUT_PRDCONSUM.ITEMID
      LEFT JOIN MTRODR ON MTRODR.MTRODRKEY = INOUT_PRDCONSUM.MTRODRKEY
      LEFT JOIN MSTCUST ON MSTCUST.CUSTCD = MTRODR.CUSTCD
     WHERE INOUT_PRDCONSUM.INOROUT = 'IN'
       AND ($SDATE = '' OR INOUT_PRDCONSUM.INOUTDATE >= $SDATE)
       AND ($EDATE = '' OR INOUT_PRDCONSUM.INOUTDATE <= $EDATE)
       AND ($CUSTCD = '' OR MTRODR.CUSTCD = $CUSTCD)
       AND ($ITEMID = '' OR MSTITEM.ITEMID = $ITEMID)   -- 소모품 FIND
     ORDER BY INOUT_PRDCONSUM.INOUTDATE DESC, INOUT_PRDCONSUM.RTIME DESC, INOUT_PRDCONSUM.INOUTKEY DESC;

-- *****************************************************************************
  WHEN 'CANCEL_IN_PRDCONSUM' THEN -- 2026-12-14 소모품 입고취소 (현재고 확인 → ERP D 송신 → 입고이력 삭제 → 재고 차감)

    SET $INOUTKEY = TRIM(IFNULL($INOUTKEY, ''));

    -- 취소할 입고이력 잠금 (집계라 이력이 없어도 한 줄이 나와 NULL 로 받음)
    SELECT MAX(INOUT_PRDCONSUM.ITEMID), MAX(INOUT_PRDCONSUM.INOUTQTY)
      INTO _$ITEMID, _$INQTY
      FROM INOUT_PRDCONSUM
     WHERE INOUT_PRDCONSUM.INOUTKEY = $INOUTKEY
       AND INOUT_PRDCONSUM.INOROUT = 'IN'
       FOR UPDATE;

    IF _$ITEMID IS NULL THEN
      CALL COMERR('취소할 입고 이력이 없습니다. 다시 조회해주세요.');
      LEAVE PROC;
    END IF;

    -- 입고 후 출고되어 현재고가 입고수량보다 적으면 취소 불가 (재고 행 잠금)
    SET _$OLDQTY = IFNULL((SELECT MSTITEM_PRDCONSUM.LOTQTY
                             FROM MSTITEM_PRDCONSUM
                            WHERE MSTITEM_PRDCONSUM.ITEMID = _$ITEMID
                              AND MSTITEM_PRDCONSUM.FACTORYCD = '07'
                              FOR UPDATE), 0);

    IF _$OLDQTY < _$INQTY THEN
      SET _$ITEMCD = (SELECT MSTITEM.ITEMCD FROM MSTITEM WHERE MSTITEM.ITEMID = _$ITEMID);
      CALL COMERR(CONCAT('현재고가 입고수량보다 적어 입고를 취소할 수 없습니다. (', IFNULL(_$ITEMCD, _$ITEMID), ')'));
      LEAVE PROC;
    END IF;

    -- ERP 인터페이스 (소모자재 입출내역 : 입고 취소 D). ERP 마감 일자면 여기서 막힘. 이력을 지우기 전에 보내야 함
    CALL IO_ERP_INTERFACE('USEINOUT', $INOUTKEY, 'D');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    -- 입고이력 삭제
    DELETE FROM INOUT_PRDCONSUM
     WHERE INOUT_PRDCONSUM.INOUTKEY = $INOUTKEY;

    -- 소모품 재고 차감 (2공장)
    UPDATE MSTITEM_PRDCONSUM
       SET MSTITEM_PRDCONSUM.LOTQTY = MSTITEM_PRDCONSUM.LOTQTY - _$INQTY,
           MSTITEM_PRDCONSUM.MTIME = CALLTIME(),
           MSTITEM_PRDCONSUM.MEMP = CALLEMP(),
           MSTITEM_PRDCONSUM.MPRG = CALLPRG()
     WHERE MSTITEM_PRDCONSUM.ITEMID = _$ITEMID
       AND MSTITEM_PRDCONSUM.FACTORYCD = '07';

-- *****************************************************************************

  END CASE;

END
