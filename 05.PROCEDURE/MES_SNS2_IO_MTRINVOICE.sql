CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MTRINVOICE(
-- *****************************************************************************
-- Comment: 거래명세서 입고 등록
-- Create: 2026-10-08 김영철
-- Modify: 2026-11-09: 입고일자($INDATE) 추가 - 재고이력·입고이력·재고 생성일을 입고일자로 (비우면 오늘)
-- Modify: 2026-11-11: 입고 시 ERP 인터페이스(DLV) 송신 추가
-- Modify: 2026-11-12: 거래명세서의 시편수량은 입고 후 시편창고로 이동 (IO_MOVELOT_TEST)
-- Modify: 2026-11-12: 무상사급 납품(03) 은 외주이동 때 재고가 움직이지 않으므로, 입고 때 외주처 재고 차감 + 출고이력(COMOUT, 구분 82) 생성 추가
-- Modify: 2026-11-12: 거래명세서에 입고창고(INWARE, 외주이동 TML1010 R02 에서 선택)가 있으면 그 창고로 입고, 입고 후 ERP 인터페이스(WORK_21 외주입고) 송신 추가
-- Modify: 2026-11-19: 원자재·상품 구매(MM100910) 거래명세서 입고구분(INTP) 82 → 01 (구매입고)
-- Modify: 2026-11-19: 유상사급 구매(MM100900) 거래명세서 입고구분(INTP) 82 → 011 (구매입고(유상사급)). 입고는 유상사급 자재입고확인(TML1020_R07)에서 호출
-- Modify: 2026-12-02 김영철 LOT 단위 입고 : 세션변수 @MTRIN_LOTLIST('»' 구분 LOT 목록) 가 있으면 그 LOT 만 입고 (비우면 거래명세서 전체). 자재입고확인(TML1020_R09) 에서 사용
-- Modify: 2026-12-03 신정수 재고(COMLOT) 생성시간 CRTTIME = 등록 시각(CALLTIME), 제조일자 PRDDATE = 입고일자(구매일). 파라미터 변경 없음
-- Modify: 2026-12-10 김영철 예외처리 보강 - 입고일자 형식·미래일자·납품일자(MTRCUSTLOT.PRDDATE) 이전 차단, 같은 거래명세서 동시 입고 방지(헤더 행 잠금), LOT 단위 입고 목록에 거래명세서에 없는 LOT 가 있으면 막음, 입고창고 존재·사용중 확인, 거래명세서일자보다 앞선 입고일자 차단 (무상사급 포함)
-- Modify: 2026-12-11 김영철 시편 LOT(LOTTP 02)는 시편 입고창고($TESTWARECD)로 입고 - 입고를 품목 + LOT구분(LOTTP)별로 나눠 입고이력(COMIN·MTRIN)을 만듦 (기존은 품목별 1건이라 시편 LOT 도 일반 창고로 들어갔고 _$LOTTP 는 값이 없었음)
-- *****************************************************************************
  IN $INVOICEKEY      VARCHAR(50),
  IN $MATERWARECD     VARCHAR(20),
  IN $PRODUCTWARECD   VARCHAR(20),
  IN $GOODSWARECD     VARCHAR(20),
  IN $TESTWARECD      VARCHAR(20),
  IN $INDATE          VARCHAR(10)
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  DECLARE _$INDATE      VARCHAR(10);
  DECLARE _$INTIME      VARCHAR(19);
  DECLARE _$INKEY       VARCHAR(20);
  DECLARE _$MTRINKEY    VARCHAR(20);
  DECLARE _$INTP        VARCHAR(10);
  DECLARE _$ITEMID      VARCHAR(50);
  DECLARE _$ITEMTOK     VARCHAR(100);  -- 2026-12-11 품목¦LOT구분 한 건
  DECLARE _$ITEMCG      VARCHAR(20);
  DECLARE _$LOTTP       VARCHAR(10);
  DECLARE _$WARECD      VARCHAR(20);
  DECLARE _$HDRWARE     VARCHAR(20);   -- 거래명세서에 저장된 입고창고
  DECLARE _$HDRTP       VARCHAR(20);   -- 거래명세서 유형 (01 납품, 03 무상사급 납품)
  DECLARE _$OUTKEY      VARCHAR(20);
  DECLARE _$OUTWARE     VARCHAR(20);   -- 외주처 출고창고
  DECLARE _$OUTWARE_LIST MEDIUMTEXT;

  DECLARE _$ITEMID_LIST MEDIUMTEXT;
  DECLARE _$LOTLIST     MEDIUMTEXT;    -- LOT 단위 입고 대상 ('»LOT»LOT»' 형태, '»»' 이면 전체)
  DECLARE _$LOTCHK      MEDIUMTEXT;    -- LOT 단위 입고 대상 검증용 (하나씩 꺼내 확인)
  DECLARE _$LOTTOK      VARCHAR(100);
  DECLARE _$LOCKKEY     VARCHAR(50);

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  SET _$LOTLIST = CONCAT('»', IFNULL(@MTRIN_LOTLIST, ''), '»');

  -- 1. 입력값 검증
  IF IFNULL($INVOICEKEY, '') = '' THEN
    CALL COMERR('거래명세서 번호가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-11 입고 단위 = 품목 + LOT구분(LOTTP) ('품목¦LOT구분' 을 '»' 로 이음)
  SET _$ITEMID_LIST = IFNULL((SELECT GROUP_CONCAT(DISTINCT CONCAT(ITEMID, '¦', IFNULL(LOTTP, '')) ORDER BY ITEMID ASC, IFNULL(LOTTP, '') ASC SEPARATOR '»')
                                FROM MTRCUST_INVOICE_DETAIL
                                WHERE INVOICEKEY = $INVOICEKEY
                                  AND (_$LOTLIST = '»»' OR LOCATE(CONCAT('»', LOTKEY, '»'), _$LOTLIST) > 0)), '');

  IF IFNULL(_$ITEMID_LIST, '') = '' THEN
    CALL COMERR('입고할 품목이 없습니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($MATERWARECD, '') = '' THEN
    CALL COMERR('원자재 입고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($PRODUCTWARECD, '') = '' THEN
    CALL COMERR('반제품 입고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($GOODSWARECD, '') = '' THEN
    CALL COMERR('상품 입고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($TESTWARECD, '') = '' THEN
    CALL COMERR('시편 입고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_DETAIL WHERE INVOICEKEY = $INVOICEKEY) THEN
    CALL COMERR('거래명세서 상세가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 같은 거래명세서를 동시에 입고(더블클릭 등)하면 둘 다 '입고이력 없음'으로 보고 이중 입고되므로, 헤더 행을 잠가 순서대로 처리
  IF NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY) THEN
    CALL COMERR('거래명세서 헤더가 없습니다.');
    LEAVE PROC;
  END IF;

  SELECT INVOICEKEY INTO _$LOCKKEY FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY FOR UPDATE;

  IF _$LOTLIST = '»»' THEN
    IF EXISTS (SELECT 1 FROM MTRIN WHERE INVOICEKEY = $INVOICEKEY) THEN
      CALL COMERR('입고이력이 존재하는 거래명세서 입니다.');
      LEAVE PROC;
    END IF;
  ELSE
    -- 2026-12-10 LOT 단위 입고 : 목록의 LOT 가 모두 이 거래명세서에 있어야 함 (없는 LOT 가 조용히 빠지는 것 방지)
    SET _$LOTCHK = IFNULL(@MTRIN_LOTLIST, '');
    WHILE LENGTH(_$LOTCHK) > 0 DO
      CALL COMSPLIT(_$LOTCHK, _$LOTTOK);
      IF IFNULL(_$LOTTOK, '') <> '' AND NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_DETAIL WHERE INVOICEKEY = $INVOICEKEY AND LOTKEY = _$LOTTOK) THEN
        CALL COMERR(CONCAT('거래명세서에 없는 LOT 입니다. [', _$LOTTOK, ']'));
        LEAVE PROC;
      END IF;
    END WHILE;

    -- LOT 단위 입고 : 이미 입고된 LOT 이 있으면 불가
    IF EXISTS (SELECT 1
                 FROM MTRIN
                INNER JOIN MTRINLOT ON MTRINLOT.MTRINKEY = MTRIN.MTRINKEY
                WHERE MTRIN.INVOICEKEY = $INVOICEKEY
                  AND LOCATE(CONCAT('»', MTRINLOT.LOTKEY, '»'), _$LOTLIST) > 0) THEN
      CALL COMERR('이미 입고된 LOT 이 있습니다.');
      LEAVE PROC;
    END IF;
  END IF;

  -- 입고구분 : 원자재·상품 구매(MM100910, 자재입고확인 TML1020_R09) 는 01(구매입고), 유상사급 구매(MM100900, 자재입고확인 TML1020_R07) 는 011(구매입고(유상사급)),
  --           그 외 외주입고는 82(무상사급 납품입고)
  SET _$INTP = CASE
                 WHEN EXISTS (SELECT 1
                                FROM MTRCUST_INVOICE_DETAIL AS D
                               INNER JOIN MTRCUSTLOT AS L ON L.LOTKEY = D.LOTKEY
                               INNER JOIN MTRODR AS O ON O.MTRODRKEY = L.MTRODRKEY
                               WHERE D.INVOICEKEY = $INVOICEKEY
                                 AND O.ODRBC = 'MM100910') THEN '01'
                 WHEN EXISTS (SELECT 1
                                FROM MTRCUST_INVOICE_DETAIL AS D
                               INNER JOIN MTRCUSTLOT AS L ON L.LOTKEY = D.LOTKEY
                               INNER JOIN MTRODR AS O ON O.MTRODRKEY = L.MTRODRKEY
                               WHERE D.INVOICEKEY = $INVOICEKEY
                                 AND O.ODRBC = 'MM100900') THEN '011'
                 ELSE '82'
               END;
  SET _$HDRTP = IFNULL((SELECT MTRCUST_INVOICE_HEADER.INVOICETP FROM MTRCUST_INVOICE_HEADER WHERE MTRCUST_INVOICE_HEADER.INVOICEKEY = $INVOICEKEY), '');
  SET _$HDRWARE = IFNULL((SELECT MTRCUST_INVOICE_HEADER.INWARE FROM MTRCUST_INVOICE_HEADER WHERE MTRCUST_INVOICE_HEADER.INVOICEKEY = $INVOICEKEY), '');

  -- 입고일자 (수불일자). 시간은 등록 시각
  -- 2026-12-10 입고일자는 비우면 오늘, 넣으면 YYYY-MM-DD 형식의 실제 날짜여야 하고 오늘보다 미래일 수 없다
  IF IFNULL($INDATE, '') <> '' AND IFNULL(DATE_FORMAT(STR_TO_DATE($INDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $INDATE THEN
    CALL COMERR(CONCAT('입고일자 형식이 올바르지 않습니다. [', $INDATE, '] YYYY-MM-DD'));
    LEAVE PROC;
  END IF;

  SET _$INDATE = IF(IFNULL($INDATE, '') = '', GETDATE(), LEFT($INDATE, 10));

  IF _$INDATE > GETDATE() THEN
    CALL COMERR(CONCAT('입고일자는 오늘보다 미래일 수 없습니다. [', _$INDATE, ']'));
    LEAVE PROC;
  END IF;

  -- 입고할 LOT 의 납품일자(MTRCUSTLOT.PRDDATE)보다 앞선 일자로는 입고할 수 없다
  IF EXISTS (SELECT 1
               FROM MTRCUST_INVOICE_DETAIL AS D
              INNER JOIN MTRCUSTLOT AS L ON L.LOTKEY = D.LOTKEY
              WHERE D.INVOICEKEY = $INVOICEKEY
                AND (_$LOTLIST = '»»' OR LOCATE(CONCAT('»', D.LOTKEY, '»'), _$LOTLIST) > 0)
                AND L.PRDDATE <> ''
                AND L.PRDDATE > _$INDATE) THEN
    CALL COMERR(CONCAT('납품일자보다 앞선 일자로 입고할 수 없습니다. 입고일자=', _$INDATE));
    LEAVE PROC;
  END IF;

  -- 2026-12-10 거래명세서일자(납품·이동 일자)보다 앞선 일자로는 입고할 수 없다 (무상사급처럼 LOT 납품일자가 없는 거래명세서도 확인)
  IF EXISTS (SELECT 1
               FROM MTRCUST_INVOICE_HEADER AS H
              WHERE H.INVOICEKEY = $INVOICEKEY
                AND IFNULL(H.INVOICEDATE, '') <> ''
                AND H.INVOICEDATE > _$INDATE) THEN
    CALL COMERR(CONCAT('거래명세서일자보다 앞선 일자로 입고할 수 없습니다. 입고일자=', _$INDATE
                      , ', 거래명세서일자=', (SELECT H.INVOICEDATE FROM MTRCUST_INVOICE_HEADER AS H WHERE H.INVOICEKEY = $INVOICEKEY)));
    LEAVE PROC;
  END IF;
  SET _$INTIME = CONCAT(_$INDATE, ' ', RIGHT(GETTIME(), 8));

  WHILE LENGTH(IFNULL(_$ITEMID_LIST, '')) > 0 DO
    CALL COMSPLIT(_$ITEMID_LIST, _$ITEMTOK);
    SET _$ITEMID = SUBSTRING_INDEX(_$ITEMTOK, '¦', 1);
    SET _$LOTTP  = SUBSTRING(_$ITEMTOK, LOCATE('¦', _$ITEMTOK) + 1);

    IF IFNULL(_$ITEMID, '') = '' THEN
      CALL COMERR('품목 또는 구분 정보가 없습니다.');
      LEAVE PROC;
    END IF;

    SET _$ITEMCG = (SELECT ITEMCG FROM MSTITEM WHERE ITEMID = _$ITEMID);

    -- 입고창고 결정 (시편 우선: 시편 LOT 는 거래명세서 입고창고와 상관없이 시편 입고창고)
    SET _$WARECD = CASE
                     WHEN _$LOTTP  = '02'       THEN $TESTWARECD
                     WHEN _$HDRWARE <> ''       THEN _$HDRWARE   -- 거래명세서에 입고창고가 있으면 그 창고
                     WHEN _$ITEMCG = 'DM100300' THEN $MATERWARECD
                     WHEN _$ITEMCG = 'DM100150' THEN $PRODUCTWARECD
                     WHEN _$ITEMCG = 'DM100200' THEN $GOODSWARECD
                     ELSE ''
                   END;

    IF IFNULL(_$WARECD, '') = '' THEN
      CALL COMERR(CONCAT(_$ITEMID, ' 품목에 해당하는 입고창고가 없습니다.'));
      LEAVE PROC;
    END IF;

    -- 2026-12-10 입고창고는 존재하고 사용 중이어야 한다
    IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE MSTWARE.WARECD = _$WARECD AND MSTWARE.USEYN = 'Y') THEN
      CALL COMERR(CONCAT('존재하지 않거나 사용하지 않는 입고창고입니다. [', _$WARECD, '] 품목=', _$ITEMID));
      LEAVE PROC;
    END IF;

    -- 해당 품목+구분의 LOT이 상세에 실제로 있는지 확인
    IF NOT EXISTS (SELECT 1
                     FROM MTRCUST_INVOICE_DETAIL
                    WHERE INVOICEKEY = $INVOICEKEY
                      AND ITEMID = _$ITEMID
                      AND IFNULL(LOTTP, '') = _$LOTTP) THEN
      CALL COMERR(CONCAT(_$ITEMID, ' 품목이 없습니다.'));
      LEAVE PROC;
    END IF;

    SET _$MTRINKEY = GETKEY('MTRIN');
    SET _$INKEY    = GETKEY('INKEY');

    -- 재고이력
    INSERT INTO COMIN (
        INKEY, ITEMID, WARECD, INTP, INDATE, INQTY,
        EMPCD, MTRINKEY, RTIME, REMP, RPRG
    )
    SELECT _$INKEY, _$ITEMID, _$WARECD, _$INTP, _$INDATE, SUM(LOTQTY),
           CALLEMP(), _$MTRINKEY, CALLTIME(), CALLEMP(), CALLPRG()
      FROM MTRCUST_INVOICE_DETAIL
     WHERE INVOICEKEY = $INVOICEKEY
       AND ITEMID = _$ITEMID
       AND IFNULL(LOTTP, '') = _$LOTTP
       AND (_$LOTLIST = '»»' OR LOCATE(CONCAT('»', LOTKEY, '»'), _$LOTLIST) > 0)
    GROUP BY ITEMID;

    -- 재고상세이력
    INSERT INTO COMINLOT (
        INKEY, LOTKEY, WARECD, INTP, INDATE, INQTY, ITEMID,
        RTIME, REMP, RPRG
    )
    SELECT _$INKEY, LOTKEY, _$WARECD, _$INTP, _$INDATE, LOTQTY, ITEMID,
           CALLTIME(), CALLEMP(), CALLPRG()
      FROM MTRCUST_INVOICE_DETAIL
     WHERE INVOICEKEY = $INVOICEKEY
       AND ITEMID = _$ITEMID
       AND IFNULL(LOTTP, '') = _$LOTTP
       AND (_$LOTLIST = '»»' OR LOCATE(CONCAT('»', LOTKEY, '»'), _$LOTLIST) > 0);

    -- 입고이력
    INSERT INTO MTRIN (
        MTRINKEY, INVOICEKEY, MTRINTIME, MTRINTP, CUSTCD,
        ITEMID, WARECD, EMPCD, INDATE, INQTY,
        RTIME, REMP, RPRG
    )
    SELECT _$MTRINKEY, $INVOICEKEY, _$INTIME, _$INTP, A.CUSTCD_GIVER,
           _$ITEMID, _$WARECD, CALLEMP(), _$INDATE, SUM(B.LOTQTY),
           CALLTIME(), CALLEMP(), CALLPRG()
      FROM MTRCUST_INVOICE_HEADER AS A
     INNER JOIN MTRCUST_INVOICE_DETAIL AS B ON A.INVOICEKEY = B.INVOICEKEY
     WHERE A.INVOICEKEY = $INVOICEKEY
       AND B.ITEMID     = _$ITEMID
       AND IFNULL(B.LOTTP, '') = _$LOTTP
       AND (_$LOTLIST = '»»' OR LOCATE(CONCAT('»', B.LOTKEY, '»'), _$LOTLIST) > 0)
     GROUP BY B.ITEMID;

    -- 입고상세이력
    INSERT INTO MTRINLOT (
        MTRINKEY, LOTKEY, LOTQTY, MTRINTIME, RTIME, REMP, RPRG
    )
    SELECT _$MTRINKEY, LOTKEY, LOTQTY, _$INTIME,
           CALLTIME(), CALLEMP(), CALLPRG()
      FROM MTRCUST_INVOICE_DETAIL
     WHERE INVOICEKEY = $INVOICEKEY
       AND ITEMID = _$ITEMID
       AND IFNULL(LOTTP, '') = _$LOTTP
       AND (_$LOTLIST = '»»' OR LOCATE(CONCAT('»', LOTKEY, '»'), _$LOTLIST) > 0);

    -- ERP 인터페이스 (외주처 원자재 납품, 입고번호 기준)
    CALL IO_ERP_INTERFACE('DLV', _$MTRINKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    -- 무상사급 납품(03) : 외주이동 때는 재고가 움직이지 않으므로 입고 때 외주처 재고 차감 + 출고이력 생성
    --   (출고이력이 이미 있는 예전 거래명세서는 건너뜀)
    IF _$HDRTP = '03'
       AND NOT EXISTS (SELECT 1 FROM COMOUT WHERE COMOUT.INVOICEKEY = $INVOICEKEY AND COMOUT.ITEMID = _$ITEMID) THEN

      SET _$OUTWARE_LIST = IFNULL((SELECT GROUP_CONCAT(DISTINCT D.WARECD ORDER BY D.WARECD ASC SEPARATOR '»')
                                     FROM MTRCUST_INVOICE_DETAIL AS D
                                    WHERE D.INVOICEKEY = $INVOICEKEY
                                      AND D.ITEMID = _$ITEMID
                                      AND IFNULL(D.WARECD, '') <> ''), '');

      IF _$OUTWARE_LIST = '' THEN
        CALL COMERR('거래명세서에 외주처 출고창고 정보가 없습니다.');
        LEAVE PROC;
      END IF;

      WHILE LENGTH(IFNULL(_$OUTWARE_LIST, '')) > 0 DO
        CALL COMSPLIT(_$OUTWARE_LIST, _$OUTWARE);

        IF EXISTS (SELECT 1
                     FROM MTRCUST_INVOICE_DETAIL AS D
                     LEFT JOIN COMLOT AS L ON L.LOTKEY = D.LOTKEY AND L.WARECD = D.WARECD
                    WHERE D.INVOICEKEY = $INVOICEKEY
                      AND D.ITEMID = _$ITEMID
                      AND D.WARECD = _$OUTWARE
                      AND IFNULL(L.LOTQTY, 0) < D.LOTQTY) THEN
          CALL COMERR('외주처 재고가 입고수량보다 적어 입고할 수 없습니다.');
          LEAVE PROC;
        END IF;

        SET _$OUTKEY = GETKEY('OUTKEY');

        INSERT INTO COMOUT (
            OUTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, ITEMID,
            EMPCD, INVOICEKEY, RTIME, REMP, RPRG
        )
        SELECT _$OUTKEY, _$OUTWARE, '82', _$INDATE, SUM(D.LOTQTY), _$ITEMID,
               CALLEMP(), $INVOICEKEY, CALLTIME(), CALLEMP(), CALLPRG()
          FROM MTRCUST_INVOICE_DETAIL AS D
         WHERE D.INVOICEKEY = $INVOICEKEY
           AND D.ITEMID = _$ITEMID
           AND D.WARECD = _$OUTWARE;

        INSERT INTO COMOUTLOT (
            OUTKEY, LOTKEY, WARECD, OUTTP, OUTDATE, OUTQTY, ITEMID, OLDQTY,
            RTIME, REMP, RPRG
        )
        SELECT _$OUTKEY, D.LOTKEY, _$OUTWARE, '82', _$INDATE, D.LOTQTY, D.ITEMID, L.LOTQTY,
               CALLTIME(), CALLEMP(), CALLPRG()
          FROM MTRCUST_INVOICE_DETAIL AS D
         INNER JOIN COMLOT AS L ON L.LOTKEY = D.LOTKEY AND L.WARECD = D.WARECD
         WHERE D.INVOICEKEY = $INVOICEKEY
           AND D.ITEMID = _$ITEMID
           AND D.WARECD = _$OUTWARE;

        UPDATE COMLOT AS L
         INNER JOIN MTRCUST_INVOICE_DETAIL AS D ON D.LOTKEY = L.LOTKEY AND D.WARECD = L.WARECD
           SET L.LOTQTY = L.LOTQTY - D.LOTQTY,
               L.MTIME  = CALLTIME(),
               L.MEMP   = CALLEMP(),
               L.MPRG   = CALLPRG()
         WHERE D.INVOICEKEY = $INVOICEKEY
           AND D.ITEMID = _$ITEMID
           AND D.WARECD = _$OUTWARE;

      END WHILE;
    END IF;
    -- 재고 생성
    INSERT INTO COMLOT (
        LOTKEY, WARECD, LOTQTY, ITEMID, CRTTIME, CRTQTY, PRDDATE,
        CUSTCD, MTRINKEY, LOTTP, RTIME, REMP, RPRG
    )
    -- 2026-12-03 생성시간 = 등록 시각, 제조일자 = 입고일자(구매일)
    SELECT B.LOTKEY, _$WARECD, B.LOTQTY, B.ITEMID, CALLTIME(), B.LOTQTY, _$INDATE,
           A.CUSTCD_GIVER, _$MTRINKEY, B.LOTTP, CALLTIME(), CALLEMP(), CALLPRG()
      FROM MTRCUST_INVOICE_HEADER AS A
     INNER JOIN MTRCUST_INVOICE_DETAIL AS B ON A.INVOICEKEY = B.INVOICEKEY
     WHERE A.INVOICEKEY = $INVOICEKEY
       AND B.ITEMID = _$ITEMID
       AND IFNULL(B.LOTTP, '') = _$LOTTP
       AND (_$LOTLIST = '»»' OR LOCATE(CONCAT('»', B.LOTKEY, '»'), _$LOTLIST) > 0);

  END WHILE;

  -- 시편수량 : 입고창고에 들어온 LOT 의 시편수량을 시편창고로 이동
  CALL IO_MOVELOT_TEST($INVOICEKEY, '', _$INDATE);

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  -- ERP 인터페이스 (외주입고, 거래명세서 기준. 무상사급 납품(03) 거래명세서만 송신)
  CALL IO_ERP_INTERFACE('WORK_21', $INVOICEKEY, 'I');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

 -- ****************************************************************************
END IF; END
