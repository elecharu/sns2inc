CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.LOT1002_R02(
-- *****************************************************************************
-- Comment: 재고 기타출고 등록
-- Create: 2026-09-02 : 11:47 : 김영철
-- Modify: 2026-11-19: 출고구분을 ETCTP 공통코드로 변경 (파라미터 $ETCTP 추가, OUTTP 는 IO_ETC_OUT 에서 99 고정)
-- Modify: 2026-12-09 김영철 로트리스트에 창고(WARECD·WARENM) 추가, 기타출고 때 로트별 창고($WARECDLIST)를 넘김 (같은 로트가 두 창고에 있으면 오류나던 것 수정)
-- Modify: 2026-12-10 신정수 LIST_COMLOT_ITEM: 품목만으로 묶어 창고명이 아무 창고로 나오던 것 → 품목+창고별 한 줄, 조회조건 창고($WARECD) 추가. LIST_COMLOT_LOTLIST: 고른 줄의 창고 로트만. 파라미터 변경 없음
-- *****************************************************************************
  IN $WARECD       VARCHAR(20),
  IN $ITEMCG       VARCHAR(20),
  IN $ITEMID       VARCHAR(50),
  IN $OUTDATE      VARCHAR(10),
  IN $OUTTP        VARCHAR(20),
  IN $ETCTP        VARCHAR(20),   -- 출고구분 (공통코드 ETCTP)
  IN $EMPCD        VARCHAR(20),
  IN $REMARK       VARCHAR(100), 
  
  IN $LOTKEYLIST   MEDIUMTEXT,
  IN $OUTQTYLIST   MEDIUMTEXT,
  IN $WARECDLIST   MEDIUMTEXT,   -- 로트별 출고창고

  IN $SDATE       VARCHAR(10),
  IN $EDATE       VARCHAR(10),
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC:  BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC  
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************  

-- ****************************************************************************
CASE $CALLTYPE
-- * ***************************************************************************
WHEN 'LIST_COMLOT_ITEM' THEN 

  SELECT 
    MSTITEM.ITEMID,
    COMLOT.WARECD,                              -- 창고코드
    GPCD('WARECD', COMLOT.WARECD) AS WARENM,    -- 창고명
    MSTITEM.ITEMCG,                             -- 품목유형   
    MSTITEM.ITEMCD,                             -- 품목코드
    MSTITEM.ITEMNM,                             -- 품번
    SUM(COMLOT.LOTQTY) AS LOTQTY                -- 재고 
  FROM COMLOT
  INNER JOIN MSTITEM ON MSTITEM.ITEMID = COMLOT.ITEMID
  INNER JOIN MSTITEM_FACTORY ON MSTITEM.ITEMID = MSTITEM_FACTORY.ITEMID
  WHERE MSTITEM.ITEMID   LIKE CONCAT($ITEMID, '%')
    AND IF($ITEMCG= '', 1=1, MSTITEM.ITEMCG = $ITEMCG)
    AND (IFNULL($WARECD, '') = '' OR COMLOT.WARECD = $WARECD)   -- 조회조건 창고
    AND MSTITEM_FACTORY.FACTORYCD = '07'
  GROUP BY MSTITEM.ITEMID, COMLOT.WARECD          -- 창고별 한 줄
  ORDER BY COMLOT.WARECD, MSTITEM.ITEMCG, MSTITEM.ITEMCD;

-- * ***************************************************************************
WHEN 'LIST_COMLOT_LOTLIST' THEN   
  -- 품목별 로트리스트 조회 
   SELECT                                        -- 생산일자 부분 정확한 컬럼 필요
    LOTKEY,                         -- 로트번호
    COMLOT.WARECD,                  -- 창고코드
    GPCD('WARECD', COMLOT.WARECD) AS WARENM,   -- 창고명
    LOTQTY                          -- 로트수량    
  FROM COMLOT 
  WHERE ITEMID = $ITEMID
    AND (IFNULL($WARECD, '') = '' OR COMLOT.WARECD = $WARECD)   -- 위 품목 목록에서 고른 줄의 창고
    AND LOTQTY > 0                           -- 로트수량이 하나 이상인것만 조회되도록.
  ORDER BY RTIME;

-- * ***************************************************************************
WHEN 'ETC_OUT' THEN  

  CALL IO_ETC_OUT($ITEMID, $OUTDATE, $ETCTP, $EMPCD, $REMARK, $LOTKEYLIST, $OUTQTYLIST, $WARECDLIST);   

-- * ***************************************************************************
END CASE;  END