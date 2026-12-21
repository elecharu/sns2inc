CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TML1010_R10(
-- *****************************************************************************
-- Comment: 외주재작업이동 (외주처 창고 → S&S 2공장 사내 창고, 재작업 후 이동 등록)
--          외주이동(TML1010_R02)과 같은 방식 - 등록하면 거래명세서(INVOICETP 06)만 만들고 재고는 움직이지 않는다.
--          S&S 2공장이 외주재작업입고(TML1020_R05)에서 입고 처리할 때 재고가 움직인다 (입고 여부 = 거래명세서 헤더 MOVEGROUPKEY).
-- Create: 2026-12-18 김영철
-- *****************************************************************************
  IN $CUSTCD            VARCHAR(100),
  IN $MOVEDATE          VARCHAR(100),
  IN $INWARE            VARCHAR(100),
  IN $OUTWARE           VARCHAR(100),
  IN $SCANLOT           VARCHAR(100),
  IN $INVOICEKEY        VARCHAR(100),
  IN $SDATE              VARCHAR(100),
  IN $EDATE              VARCHAR(100),

  IN $WARECD_LIST       MEDIUMTEXT,
  IN $LOTKEY_LIST       MEDIUMTEXT,
  IN $LOTQTY_LIST       MEDIUMTEXT,
  IN $TESTQTY_LIST      MEDIUMTEXT,

-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC:  BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$INVOICEKEY   VARCHAR(100);
  DECLARE _$LOTLIST      MEDIUMTEXT;
  DECLARE _$LOTKEY       VARCHAR(100);

-- ****************************************************************************
CASE $CALLTYPE
-- * ***************************************************************************
WHEN 'SCAN_LOT' THEN -- LOT 바코드 스캔 : 로그인한 외주처 창고에 재고가 있으면 그리드에 추가할 행

  IF IFNULL($CUSTCD, '') = '' THEN
    CALL COMERR('거래처 정보가 없습니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($OUTWARE, '') = '' THEN
    CALL COMERR('출고창고가 없습니다. 외주처 창고 설정을 확인하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE MSTWARE.WARECD = $OUTWARE AND MSTWARE.CUSTCD = $CUSTCD) THEN
    CALL COMERR('출고창고가 로그인한 외주처 창고가 아닙니다.');
    LEAVE PROC;
  END IF;

  IF IFNULL($SCANLOT, '') = '' THEN
    CALL COMERR('로트번호가 없습니다.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = $SCANLOT AND COMLOT.WARECD = $OUTWARE) THEN
    CALL COMERR(CONCAT('출고창고에 없는 로트번호입니다.'
                      , '\n- 창고: ', IFNULL((SELECT MSTWARE.WARENM FROM MSTWARE WHERE MSTWARE.WARECD = $OUTWARE), $OUTWARE)
                      , '\n- 로트번호: ', $SCANLOT));
    LEAVE PROC;
  END IF;

  IF (SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = $SCANLOT AND COMLOT.WARECD = $OUTWARE) <= 0 THEN
    CALL COMERR(CONCAT('재고수량이 0 입니다.', '\n- 로트번호: ', $SCANLOT));
    LEAVE PROC;
  END IF;

  -- 입고 전 이동(무상사급 03, 재작업 06) 거래명세서에 이미 올라간 LOT 는 다시 올릴 수 없음
  IF EXISTS (SELECT 1
               FROM MTRCUST_INVOICE_DETAIL AS PD
              INNER JOIN MTRCUST_INVOICE_HEADER AS PH ON PH.INVOICEKEY = PD.INVOICEKEY AND PH.INVOICETP IN ('03', '06')
              WHERE PD.LOTKEY = $SCANLOT
                AND PD.WARECD = $OUTWARE
                AND NOT EXISTS (SELECT 1 FROM MTRIN WHERE MTRIN.INVOICEKEY = PH.INVOICEKEY)
                AND IFNULL(PH.MOVEGROUPKEY, '') = '') THEN
    CALL COMERR(CONCAT('입고 전 거래명세서에 이미 등록된 LOT 입니다.', '\n- 로트번호: ', $SCANLOT));
    LEAVE PROC;
  END IF;

  SELECT
      COMLOT.LOTKEY
    , COMLOT.WARECD
    , CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID
    , MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , IFNULL(COMLOT.HEATNO, '') AS HEATNO
    , IFNULL(GPCD('DM150', MSTITEM.ITEMUNIT), '') AS UNITNM
    , COMLOT.LOTTP
    , COMLOT.LOTQTY AS MOVEQTY   -- 이동량 기본 = 현재고
    , COMLOT.LOTQTY              -- 잔여재고량
    , '' AS REMARK
  FROM COMLOT
  INNER JOIN MSTITEM ON MSTITEM.ITEMID = COMLOT.ITEMID
  WHERE COMLOT.LOTKEY = $SCANLOT
    AND COMLOT.WARECD = $OUTWARE;

-- ****************************************************************************
WHEN 'MOVE_LOT' THEN  -- 재작업이동 등록 : 거래명세서(INVOICETP 06) 만 만들고 재고는 움직이지 않음

  CALL IO_MOVELOT($CUSTCD, $MOVEDATE, $INWARE, $WARECD_LIST, $LOTKEY_LIST, $LOTQTY_LIST, $TESTQTY_LIST);

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  -- 재작업 이동 거래명세서로 구분 (IO_MOVELOT 는 03 으로 만듦). 외주입고(TML1020_R01)는 03 만 받으므로 재작업 건은 외주재작업입고에서만 입고된다
  UPDATE MTRCUST_INVOICE_HEADER
     SET MTRCUST_INVOICE_HEADER.INVOICETP = '06'
   WHERE MTRCUST_INVOICE_HEADER.INVOICEKEY = @INVOICEKEY;

  -- 결과셋 [0] 등록한 거래명세서
  SELECT D.INVOICEKEY
       , I.ITEMCD
       , I.ITEMNM
       , D.LOTKEY
       , D.LOTQTY
       , H.INVOICEDATE  AS MOVEDATE
    FROM MTRCUST_INVOICE_DETAIL AS D
   INNER JOIN MTRCUST_INVOICE_HEADER AS H ON D.INVOICEKEY = H.INVOICEKEY
   INNER JOIN MSTITEM AS I ON D.ITEMID = I.ITEMID
   WHERE D.INVOICEKEY = @INVOICEKEY
   ORDER BY D.LOTKEY;

-- ****************************************************************************
WHEN 'PRINT_MOVE' THEN -- 공정이동표(외주선별) 출력 데이터 (TMLPRINT.MTR_3) : LOT 1개당 1장. 등록 직후와 [거래명세서 발행] 탭 재출력에 씀
                       --   양품수량 = 이동량, 시편수량 = 0. 출고창고 = 외주처 창고, 입고창고 = 거래명세서 입고창고, 입고일 = 이동일자, 발행자 = 이동 등록자

  SELECT I.ITEMCD
       , I.ITEMNM
       , I.ITEMSPEC
       , IFNULL(MTRCUSTLOT.HEATNO, '') AS HEATNO
       , IFNULL(NULLIF(OUTWARE.WARENM, ''), GPCD('CUSTCD', H.CUSTCD_GIVER)) AS OUTWARENM
       , IFNULL(INWARE.WARENM, H.INWARE) AS INWARENM
       , IFNULL(INWARE.WARENM, H.INWARE) AS TESTWARENM
       , IFNULL(NULLIF(GPCD('EMPCD', H.EMPCD), ''), H.EMPCD) AS EMPNM
       , LEFT(H.INVOICEDATE, 10) AS INDATE
       , LEFT(H.RTIME, 16) AS REGTIME
       , H.RTIME AS PRINTTIME
       , D.LOTKEY
       , IFNULL(GPCD('DM150', I.ITEMUNIT), '') AS UNITNM
       , D.LOTQTY AS GOODQTY
       , 0 AS TESTQTY
    FROM MTRCUST_INVOICE_DETAIL AS D
   INNER JOIN MTRCUST_INVOICE_HEADER AS H ON H.INVOICEKEY = D.INVOICEKEY
   INNER JOIN MSTITEM AS I ON I.ITEMID = D.ITEMID
    LEFT JOIN MTRCUSTLOT ON MTRCUSTLOT.LOTKEY = D.LOTKEY
    LEFT JOIN MSTWARE AS OUTWARE ON OUTWARE.WARECD = D.WARECD
    LEFT JOIN MSTWARE AS INWARE ON INWARE.WARECD = H.INWARE
   WHERE D.INVOICEKEY = $INVOICEKEY
   ORDER BY D.LOTKEY;

-- ****************************************************************************
WHEN 'LIST_INVOICE' THEN -- 재작업이동 거래명세서 조회 (이동일자 기간, 출고처가 비어 있으면 전체) - [거래명세서 발행]·[이동내역삭제] 탭

  SELECT H.INVOICEKEY
       , H.INVOICEDATE AS MOVEDATE
       , GPCD('CUSTCD', H.CUSTCD_GIVER) AS OUTCUSTNM
       , IFNULL((SELECT MSTWARE.WARENM FROM MSTWARE WHERE MSTWARE.WARECD = H.INWARE), '') AS INNM
       , COUNT(D.LOTKEY) AS LOTCNT
       , SUM(D.LOTQTY) AS TOTQTY
       , IF(IFNULL(H.MOVEGROUPKEY, '') <> '', '입고완료', '입고대기') AS STATUSNM
       , GPCD('EMPCD', H.EMPCD) AS EMPNM
       , H.RTIME
    FROM MTRCUST_INVOICE_HEADER AS H
   INNER JOIN MTRCUST_INVOICE_DETAIL AS D ON D.INVOICEKEY = H.INVOICEKEY
   WHERE H.INVOICETP = '06'
     AND (IFNULL($CUSTCD, '') = '' OR H.CUSTCD_GIVER = $CUSTCD)
     AND LEFT(H.INVOICEDATE, 10) BETWEEN LEFT($SDATE, 10) AND LEFT($EDATE, 10)
   GROUP BY H.INVOICEKEY, H.INVOICEDATE, H.CUSTCD_GIVER, H.INWARE, H.MOVEGROUPKEY, H.EMPCD, H.RTIME
   ORDER BY H.RTIME DESC;

-- ****************************************************************************
WHEN 'LIST_INVOICE_LOT' THEN -- 거래명세서의 LOT 목록 - [이동내역삭제] 탭에서 고른 거래명세서의 LOT 별 삭제용

  SELECT D.LOTKEY
       , I.ITEMCD
       , I.ITEMNM
       , I.ITEMSPEC
       , D.LOTQTY
       , GPCD('LOTTP', D.LOTTP) AS LOTTP
    FROM MTRCUST_INVOICE_DETAIL AS D
   INNER JOIN MSTITEM AS I ON I.ITEMID = D.ITEMID
   WHERE D.INVOICEKEY = $INVOICEKEY
   ORDER BY D.LOTKEY;

-- ****************************************************************************
WHEN 'DEL_INVOICE_LOT' THEN -- LOT 단위 삭제 (체크한 LOT 만, 거래명세서 전체가 아니라)

  IF EXISTS (SELECT 1 FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY AND IFNULL(MOVEGROUPKEY, '') <> '') THEN
    CALL COMERR('이미 입고된 재작업이동은 삭제할 수 없습니다. (외주재작업입고에서 입고 취소 후 삭제)');
    LEAVE PROC;
  END IF;

  CALL IO_MOVELOT_DEL_LOT($INVOICEKEY, $LOTKEY_LIST);

-- ****************************************************************************
WHEN 'DEL_MOVE_LOT' THEN -- 거래명세서 전체 삭제

  IF EXISTS (SELECT 1 FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY AND IFNULL(MOVEGROUPKEY, '') <> '') THEN
    CALL COMERR('이미 입고된 재작업이동은 삭제할 수 없습니다. (외주재작업입고에서 입고 취소 후 삭제)');
    LEAVE PROC;
  END IF;

  CALL IO_MOVELOT_DEL($INVOICEKEY);

-- * ***************************************************************************
END CASE; END
