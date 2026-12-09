CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.SAL3002_S03(
-- *****************************************************************************
-- Comment: 재고 입출고 조회 (일일 마감) - 생산관리팀 "일일 마감 (2공장 - 외부 재고출고나 이동이력 조회)" 양식
--          2공장과 외부(1공장, 외주처, 고객사) 사이의 재고 입출고 이력. LOT 한 줄 = 한 행
--          ) 구분 (2026-12-01 공통코드 REF 대신 코드로, 사용자 지정)
--            정렬 (2026-12-02): 사업장간이동 → 구매 → 외주반출 → 외주간이동 → 외주입고 → 출하이동
--            외주반출       : 출고 OUTTP 021 (SNS → 협력사. 같은 이동의 입고 INTP 021 은 중복이라 안 봄)
--            외주간이동     : 출고 OUTTP 022 (외주처1 → 외주처2. 입고 INTP 022 는 안 봄)
--            외주입고       : 입고 INTP 82 (협력사 → 사내, 무상사급)
--            출하이동       : 출고 OUTTP 01 (제품출하)
--            사업장간이동   : 출고 OUTTP 03 중 2공장 창고(MSTWARE.FACTORYCD 07)에서 나간 것 (거래처 '2공장 → 1공장')
--                             입고 INTP 03 중 2공장 창고로 들어온 것 (거래처 '1공장 → 2공장')
--            구매           : 입고 INTP 01, 011 (유상사급 입고, 원소재, 상품)
--          ) 시편수량 = 거래명세서 상세(MTRCUST_INVOICE_DETAIL.TESTQTY, 명세서번호 + LOT). 없으면 빈칸
--          ) 거래처 = 사업장간이동은 방향 글자. 그 밖에는 아래 순서로 처음 나오는 거래처
--            출고 : 출하 거래처(SALOUT.CUSTCD) → 그 창고의 외주처 → 같은 이동(GROUPKEY) 입고창고의 외주처 → 거래명세서 공급받는자
--            입고 : (구매는 가입고 거래처 MTRIN.CUSTCD 먼저) 그 창고의 외주처 → 같은 이동(GROUPKEY) 출고창고의 외주처 → 거래명세서 공급자
--          ) 명세서번호 = 거래명세서키만. 없으면 빈칸
--            출고·사업장간이동 입고 : COMOUT·COMIN.INVOICEKEY
--            외주입고·구매          : 가입고의 거래명세서 번호 (COMIN.MTRINKEY → MTRIN.INVOICEKEY)
--            (출하는 TML5000_R01·R02 가 출하 거래명세서 SALINVOICE 를 만들 때 COMOUT.INVOICEKEY 에 넣는다)
--          ) LIST  : 화면 그리드 (LOT 한 줄 = 한 행)
--            PRINT : 리포트(SAL3002.exe S03). 결과셋 1 머리글(조회기간) 1행,
--                    결과셋 2 = LIST 를 인쇄 항목($PRINTCOLS, 2026-12-02)으로 묶은 목록 (비면 구분·일자·거래처·명세서번호·품목별)
-- Create: 2026-11-17
-- Modify: 2026-11-17 명세서번호는 거래명세서키만 (그룹키·입출고키로 대체하지 않음) (사용자 지시)
--         2026-11-18 외주입고 명세서번호·공급자를 COMIN.INVOICEKEY 대신 MTRIN.INVOICEKEY 로 (1->2 사업장은 그대로) (사용자 지시)
--         2026-12-01 신정수 구분을 공통코드 REF 대신 입출고유형 코드로 (외주반출 021, 외주간이동 022, 외주입고 82, 출하이동 01,
--                    사업장간이동 03, 구매 INTP 01·011 추가), 외주재작업반출 제외, 1->2·2->1 사업장 → 사업장간이동 한 구분,
--                    시편수량(TESTQTY) 열 추가 (사용자 지시)
--         2026-12-02 신정수 정렬 순서: 사업장간이동, 구매, 외주반출, 외주간이동, 외주입고, 출하이동 (사용자 지시)
--         2026-12-02 신정수 PRINT: 화면 [인쇄] 팝업에서 고른 항목($PRINTCOLS)만 기준으로 묶고 수량·시편수량 합계 (사용자 지시)
--                    로트번호를 고르면 로트별, 빼면 품목별. LOTKEY 열 추가. $PRINTCOLS 파라미터 추가 → SYSTEM_PARAMETERS 갱신 필요
--         2026-12-09 신정수 조회조건 구분($GUBUN = SORTNO), 품목($ITEMID), LOT번호($LOTKEY, 글자 포함 검색) 추가 - LIST·PRINT 모두 적용 (사용자 지시)
--                    파라미터 추가 → SYSTEM_PARAMETERS 갱신 필요
-- *****************************************************************************
  IN $SDATE VARCHAR(10),              -- 조회 시작일
  IN $EDATE VARCHAR(10),              -- 조회 종료일
  IN $PRINTCOLS VARCHAR(500),         -- 인쇄 항목 (쉼표 구분: IODATE,CUSTNM,DOCNO,ITEMCD,ITEMNM,ITEMSPEC,LOTKEY,TESTQTY. 비면 로트번호 뺀 전부, NONE 이면 구분만)
  IN $GUBUN VARCHAR(10),              -- 구분 (SORTNO 1~6, DC_COMBO INOUT_GUBUN_FAC2. 비면 전체)
  IN $ITEMID VARCHAR(20),             -- 품목ID (비면 전체)
  IN $LOTKEY VARCHAR(100),            -- LOT번호 (이 글자가 들어 있는 LOT. 비면 전체)
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$COLS VARCHAR(500);   -- 인쇄 항목 (2026-12-02)
-- *****************************************************************************
  IF IFNULL($SDATE, '') = '' OR IFNULL($EDATE, '') = '' THEN
    CALL COMERR('조회기간을 입력하세요.');
    LEAVE PROC;
  END IF;

  IF LEFT($SDATE, 10) > LEFT($EDATE, 10) THEN
    CALL COMERR('조회 시작일이 종료일보다 늦습니다.');
    LEAVE PROC;
  END IF;

  -- 출고 이력 (외주반출 021, 외주간이동 022, 출하이동 01, 사업장간이동 03 2공장 → 1공장)
  -- SORTNO (2026-12-02 순서 변경, 사용자 지정): 1 사업장간이동, 2 구매, 3 외주반출, 4 외주간이동, 5 외주입고, 6 출하이동
  DROP TEMPORARY TABLE IF EXISTS TEMP_INOUT;
  CREATE TEMPORARY TABLE TEMP_INOUT AS
    SELECT
        CASE COMOUT.OUTTP
          WHEN '021' THEN 3
          WHEN '022' THEN 4
          WHEN '01'  THEN 6
          ELSE 1
        END AS SORTNO
      , CASE COMOUT.OUTTP
          WHEN '021' THEN '외주반출'
          WHEN '022' THEN '외주간이동'
          WHEN '01'  THEN '출하이동'
          ELSE '사업장간이동'
        END AS GUBUN
      , COMOUT.OUTDATE AS IODATE
      , CASE
          WHEN COMOUT.OUTTP = '03' THEN '2공장 → 1공장'
          ELSE COALESCE(NULLIF(SALOUT.CUSTCD, ''),
                        NULLIF(MSTWARE.CUSTCD, ''),
                        (SELECT MSTWARE2.CUSTCD
                           FROM COMIN
                           INNER JOIN MSTWARE AS MSTWARE2 ON MSTWARE2.WARECD = COMIN.WARECD
                          WHERE COMOUT.GROUPKEY <> ''
                            AND COMIN.GROUPKEY = COMOUT.GROUPKEY
                            AND MSTWARE2.CUSTCD <> ''
                          LIMIT 1),
                        NULLIF(MTRCUST_INVOICE_HEADER.CUSTCD_RECIEVER, ''),
                        '')
        END AS CUSTCD
      , COMOUT.INVOICEKEY AS DOCNO
      , COMOUT.ITEMID
      , IFNULL(COMOUTLOT.LOTKEY, '') AS LOTKEY
      , IFNULL(COMOUTLOT.OUTQTY, COMOUT.OUTQTY) AS QTY
      , NULLIF(IFNULL(DTL.TESTQTY, 0), 0) AS TESTQTY   -- 시편수량 (없으면 빈칸)
      , COMOUT.RTIME
      FROM COMOUT
      LEFT JOIN COMOUTLOT
        ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
      LEFT JOIN MSTWARE
        ON MSTWARE.WARECD = COMOUT.WARECD
      LEFT JOIN SALOUT
        ON SALOUT.SALOUTKEY = COMOUT.SALOUTKEY
       AND COMOUT.SALOUTKEY <> ''
      LEFT JOIN MTRCUST_INVOICE_HEADER
        ON MTRCUST_INVOICE_HEADER.INVOICEKEY = COMOUT.INVOICEKEY
       AND COMOUT.INVOICEKEY <> ''
      LEFT JOIN MTRCUST_INVOICE_DETAIL AS DTL   -- 시편수량 (명세서번호 + LOT)
        ON DTL.INVOICEKEY = COMOUT.INVOICEKEY
       AND DTL.LOTKEY = COMOUTLOT.LOTKEY
       AND COMOUT.INVOICEKEY <> ''
     WHERE COMOUT.OUTDATE BETWEEN LEFT($SDATE, 10) AND LEFT($EDATE, 10)
       AND (COMOUT.OUTTP IN ('021', '022', '01')
         OR (COMOUT.OUTTP = '03' AND MSTWARE.FACTORYCD = '07'));

  -- 입고 이력 (외주입고 82, 사업장간이동 03 1공장 → 2공장, 구매 01·011)
  INSERT INTO TEMP_INOUT
    SELECT
        CASE WHEN COMIN.INTP = '82' THEN 5 WHEN COMIN.INTP = '03' THEN 1 ELSE 2 END AS SORTNO
      , CASE WHEN COMIN.INTP = '82' THEN '외주입고' WHEN COMIN.INTP = '03' THEN '사업장간이동' ELSE '구매' END AS GUBUN
      , COMIN.INDATE AS IODATE
      , CASE
          WHEN COMIN.INTP = '03' THEN '1공장 → 2공장'
          ELSE COALESCE(IF(COMIN.INTP IN ('01', '011'), NULLIF(MTRIN.CUSTCD, ''), NULL),  -- 구매: 가입고 거래처
                        NULLIF(MSTWARE.CUSTCD, ''),
                        (SELECT MSTWARE2.CUSTCD
                           FROM COMOUT
                           INNER JOIN MSTWARE AS MSTWARE2 ON MSTWARE2.WARECD = COMOUT.WARECD
                          WHERE COMIN.GROUPKEY <> ''
                            AND COMOUT.GROUPKEY = COMIN.GROUPKEY
                            AND MSTWARE2.CUSTCD <> ''
                          LIMIT 1),
                        NULLIF(MTRCUST_INVOICE_HEADER.CUSTCD_GIVER, ''),
                        '')
        END AS CUSTCD
      , CASE WHEN COMIN.INTP = '03' THEN COMIN.INVOICEKEY  -- 사업장간이동: 그대로
             ELSE IFNULL(MTRIN.INVOICEKEY, '')               -- 외주입고·구매: 가입고의 거래명세서 번호
        END AS DOCNO
      , COMIN.ITEMID
      , IFNULL(COMINLOT.LOTKEY, '') AS LOTKEY
      , IFNULL(COMINLOT.INQTY, COMIN.INQTY) AS QTY
      , NULLIF(IFNULL(DTL.TESTQTY, 0), 0) AS TESTQTY   -- 시편수량 (없으면 빈칸)
      , COMIN.RTIME
      FROM COMIN
      LEFT JOIN COMINLOT
        ON COMINLOT.INKEY = COMIN.INKEY
      LEFT JOIN MSTWARE
        ON MSTWARE.WARECD = COMIN.WARECD
      LEFT JOIN MTRIN
        ON MTRIN.MTRINKEY = COMIN.MTRINKEY
       AND COMIN.MTRINKEY <> ''
      LEFT JOIN MTRCUST_INVOICE_HEADER  -- 거래명세서 공급자 (외주입고 거래처에만 씀)
        ON MTRCUST_INVOICE_HEADER.INVOICEKEY = MTRIN.INVOICEKEY
       AND MTRIN.INVOICEKEY <> ''
      LEFT JOIN MTRCUST_INVOICE_DETAIL AS DTL   -- 시편수량 (명세서번호 + LOT)
        ON DTL.INVOICEKEY = IF(COMIN.INTP = '03', COMIN.INVOICEKEY, IFNULL(MTRIN.INVOICEKEY, ''))
       AND DTL.LOTKEY = COMINLOT.LOTKEY
     WHERE COMIN.INDATE BETWEEN LEFT($SDATE, 10) AND LEFT($EDATE, 10)
       AND (COMIN.INTP IN ('82', '01', '011')
         OR (COMIN.INTP = '03' AND MSTWARE.FACTORYCD = '07'));

  -- 2026-12-09 조회조건 (구분·품목·LOT번호). 비어 있으면 전체. 화면 목록과 인쇄 모두 적용
  DELETE FROM TEMP_INOUT
   WHERE (IFNULL($GUBUN, '') <> '' AND TEMP_INOUT.SORTNO <> $GUBUN)
      OR (IFNULL($ITEMID, '') <> '' AND TEMP_INOUT.ITEMID <> $ITEMID)
      OR (IFNULL($LOTKEY, '') <> '' AND TEMP_INOUT.LOTKEY NOT LIKE CONCAT('%', TRIM($LOTKEY), '%'));

-- *****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST' THEN  -- 화면 그리드

  SELECT
      TEMP_INOUT.GUBUN, TEMP_INOUT.IODATE,
      IFNULL(NULLIF(MSTCUST.CUSTNM, ''), TEMP_INOUT.CUSTCD) AS CUSTNM,
      TEMP_INOUT.DOCNO, MSTITEM.ITEMCD,
      MSTITEM.ITEMNM, MSTITEM.ITEMSPEC, TEMP_INOUT.QTY, TEMP_INOUT.LOTKEY, TEMP_INOUT.TESTQTY
    FROM TEMP_INOUT
    LEFT JOIN MSTCUST
      ON MSTCUST.CUSTCD = TEMP_INOUT.CUSTCD
    LEFT JOIN MSTITEM
      ON MSTITEM.ITEMID = TEMP_INOUT.ITEMID
    ORDER BY TEMP_INOUT.SORTNO, TEMP_INOUT.IODATE, CUSTNM, TEMP_INOUT.DOCNO, MSTITEM.ITEMCD, TEMP_INOUT.RTIME, TEMP_INOUT.LOTKEY;

-- ****************************************************************************
WHEN 'PRINT' THEN  -- 리포트 (SAL3002.exe S03)

  SELECT CONCAT('조회기간: ', LEFT($SDATE, 10), ' ~ ', LEFT($EDATE, 10)) AS PERIOD;

  -- 2026-12-02 화면 [인쇄] 팝업에서 고른 항목만 기준으로 묶음 (구분은 늘 기준, 수량·시편수량은 합계)
  --   품목코드·품목명·규격 중 하나라도 고르면 품목(ITEMID)으로 묶음. 고르지 않은 항목은 빈칸
  --   비면 예전과 같음: 로트번호만 뺀 전부 (구분·일자·거래처·명세서번호·품목별 합계)
  --   화면 미리보기(SAL3002_S03.js PrintPreviewRows)도 같은 규칙으로 묶음 - 바꾸면 같이 바꿀 것
  SET _$COLS = IF(IFNULL($PRINTCOLS, '') = '', 'IODATE,CUSTNM,DOCNO,ITEMCD,ITEMNM,ITEMSPEC,TESTQTY', $PRINTCOLS);

  SELECT
      MAX(TEMP_INOUT.GUBUN) AS GUBUN
    , MAX(IF(FIND_IN_SET('IODATE', _$COLS) > 0, TEMP_INOUT.IODATE, '')) AS IODATE
    , MAX(IF(FIND_IN_SET('CUSTNM', _$COLS) > 0, IFNULL(NULLIF(MSTCUST.CUSTNM, ''), TEMP_INOUT.CUSTCD), '')) AS CUSTNM
    , MAX(IF(FIND_IN_SET('DOCNO', _$COLS) > 0, TEMP_INOUT.DOCNO, '')) AS DOCNO
    , MAX(IF(FIND_IN_SET('ITEMCD', _$COLS) > 0, MSTITEM.ITEMCD, '')) AS ITEMCD
    , MAX(IF(FIND_IN_SET('ITEMNM', _$COLS) > 0, MSTITEM.ITEMNM, '')) AS ITEMNM
    , MAX(IF(FIND_IN_SET('ITEMSPEC', _$COLS) > 0, MSTITEM.ITEMSPEC, '')) AS ITEMSPEC
    , MAX(IF(FIND_IN_SET('LOTKEY', _$COLS) > 0, TEMP_INOUT.LOTKEY, '')) AS LOTKEY
    , SUM(TEMP_INOUT.QTY) AS QTY
    , NULLIF(SUM(IFNULL(TEMP_INOUT.TESTQTY, 0)), 0) AS TESTQTY
    , MIN(TEMP_INOUT.SORTNO) AS SORTNO
    FROM TEMP_INOUT
    LEFT JOIN MSTCUST
      ON MSTCUST.CUSTCD = TEMP_INOUT.CUSTCD
    LEFT JOIN MSTITEM
      ON MSTITEM.ITEMID = TEMP_INOUT.ITEMID
    GROUP BY TEMP_INOUT.SORTNO
           , IF(FIND_IN_SET('IODATE', _$COLS) > 0, TEMP_INOUT.IODATE, '')
           , IF(FIND_IN_SET('CUSTNM', _$COLS) > 0, TEMP_INOUT.CUSTCD, '')
           , IF(FIND_IN_SET('DOCNO', _$COLS) > 0, TEMP_INOUT.DOCNO, '')
           , IF(FIND_IN_SET('ITEMCD', _$COLS) + FIND_IN_SET('ITEMNM', _$COLS) + FIND_IN_SET('ITEMSPEC', _$COLS) > 0, TEMP_INOUT.ITEMID, 0)
           , IF(FIND_IN_SET('LOTKEY', _$COLS) > 0, TEMP_INOUT.LOTKEY, '')
    ORDER BY SORTNO, IODATE, CUSTNM, DOCNO, ITEMCD, ITEMNM, LOTKEY;

-- ****************************************************************************
END CASE;

  DROP TEMPORARY TABLE IF EXISTS TEMP_INOUT;
END
