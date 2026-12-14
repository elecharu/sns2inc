CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.LOT3001_R01(
-- *****************************************************************************
-- Comment: 품목이동 (웹 창고이동) - 행추가 → 품목 선택 → 출고창고 재고 LOT 선택 → 이동등록, 이동내역 조회·LOT 개별 취소
--          등록 IO_MOVELOT_ITEM / 취소 IO_MOVELOT_ITEM_DEL (출고·입고구분 027 창고이동(Web품목이동화면) 고정)
-- Create: 2026-12-14 11:55: 신정수
-- *****************************************************************************
  IN $SDATE         VARCHAR(10),    -- [이동내역] 이동일자 시작
  IN $EDATE         VARCHAR(10),    -- [이동내역] 이동일자 끝
  IN $SOUTWARE      VARCHAR(20),    -- [이동내역] 출고창고 ('' = 전체)
  IN $SINWARE       VARCHAR(20),    -- [이동내역] 입고창고 ('' = 전체)
  IN $ITEMID        VARCHAR(50),    -- [이동내역] 품목 / [재고 LOT 선택] 품목

  IN $MOVEDATE      VARCHAR(10),    -- [이동등록] 이동일자
  IN $OUTWARE       VARCHAR(20),    -- [이동등록] 출고창고
  IN $INWARE        VARCHAR(20),    -- [이동등록] 입고창고

  IN $LOTKEYLIST    MEDIUMTEXT,     -- [이동등록·이동취소] LOT
  IN $MOVEQTYLIST   MEDIUMTEXT,     -- [이동등록] LOT 별 이동량
  IN $OUTKEYLIST    MEDIUMTEXT,     -- [이동취소] 출고키 ($LOTKEYLIST 와 같은 순서의 쌍)

-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC:  BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- ****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST_LOT' THEN -- 재고 LOT 선택 팝업 : 출고창고에 있는 그 품목의 재고 LOT (재고 > 0)

  IF IFNULL($OUTWARE, '') = '' THEN
    CALL COMERR('출고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      COMLOT.LOTKEY
    , COMLOT.PRDDATE
    , COMLOT.LOTQTY
    , CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID
    , MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , MSTITEM.ITEMUNIT
    FROM COMLOT
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = COMLOT.ITEMID
    WHERE COMLOT.WARECD = $OUTWARE
      AND COMLOT.ITEMID = $ITEMID
      AND COMLOT.LOTQTY > 0
    ORDER BY COMLOT.PRDDATE, COMLOT.LOTKEY;

-- ****************************************************************************
WHEN 'ADD_MOVE' THEN -- 이동등록

  CALL IO_MOVELOT_ITEM($MOVEDATE, $OUTWARE, $INWARE, $LOTKEYLIST, $MOVEQTYLIST);

-- ****************************************************************************
WHEN 'LIST_MOVE' THEN -- 이동내역 : 이 화면(027)으로 이동한 LOT, LOT 한 줄

  SELECT
      COMOUT.OUTDATE AS MOVEDATE
    , MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , MSTITEM.ITEMSPEC
    , COMOUTLOT.LOTKEY
    , IFNULL(MSTWARE1.WARENM, COMOUTLOT.WARECD) AS OUTWARENM
    , IFNULL(MSTWARE2.WARENM, COMINLOT.WARECD) AS INWARENM
    , COMOUTLOT.OUTQTY AS MOVEQTY
    , IFNULL(COMLOT.LOTQTY, 0) AS INLOTQTY   -- 입고창고 현재고 (이동량보다 적으면 취소 불가)
    , GPCD('EMPCD', COMOUT.EMPCD) AS EMPNM
    , COMOUT.RTIME
    , COMOUTLOT.OUTKEY
    , CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID
    FROM COMOUT
    INNER JOIN COMOUTLOT
      ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
    INNER JOIN COMIN
      ON COMIN.GROUPKEY = COMOUT.GROUPKEY
     AND COMIN.ITEMID = COMOUT.ITEMID
     AND COMIN.INTP = '027'
    INNER JOIN COMINLOT
      ON COMINLOT.INKEY = COMIN.INKEY
     AND COMINLOT.LOTKEY = COMOUTLOT.LOTKEY
    INNER JOIN MSTITEM
      ON MSTITEM.ITEMID = COMOUTLOT.ITEMID
    LEFT JOIN MSTWARE AS MSTWARE1
      ON MSTWARE1.WARECD = COMOUTLOT.WARECD
    LEFT JOIN MSTWARE AS MSTWARE2
      ON MSTWARE2.WARECD = COMINLOT.WARECD
    LEFT JOIN COMLOT
      ON COMLOT.LOTKEY = COMINLOT.LOTKEY
     AND COMLOT.WARECD = COMINLOT.WARECD
    WHERE COMOUT.OUTTP = '027'
      AND COMOUT.OUTDATE BETWEEN LEFT($SDATE, 10) AND LEFT($EDATE, 10)
      AND ($SOUTWARE = '' OR COMOUTLOT.WARECD = $SOUTWARE)
      AND ($SINWARE = '' OR COMINLOT.WARECD = $SINWARE)
      AND ($ITEMID = '' OR COMOUTLOT.ITEMID = $ITEMID)
    ORDER BY COMOUT.RTIME DESC, COMOUTLOT.LOTKEY;

-- ****************************************************************************
WHEN 'DEL_MOVE' THEN -- 이동취소 (체크한 LOT 만, 재고 원복)

  CALL IO_MOVELOT_ITEM_DEL($OUTKEYLIST, $LOTKEYLIST);

-- ****************************************************************************
END CASE;  END
