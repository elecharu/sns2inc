CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD4001_S02(
-- *****************************************************************************
-- Comment: 로트별 재고조회
-- Create: 2026-09-01 11:29 : 김영철 
-- Modify: 2026-11-30 신정수 LIST_COMLOT 에 LOT번호 조건 추가 (받기만 하고 안 쓰던 $LOTKEY). 파라미터 변경 없음
--         2026-12-02 신정수 키워드($KEYWORD) 조건: 관리번호(EONO) → 품목코드·품명·로트번호 포함. 파라미터 변경 없음
--         2026-12-03 신정수 창고 여러 개 선택 ($WARECD = '창고,창고', FIND_IN_SET). $WARECD VARCHAR(25) → VARCHAR(1000)
-- *****************************************************************************

 IN $COMPANYCD VARCHAR(20),   -- 법인
 IN $ITEMID VARCHAR(20),      -- 품목ID
 IN $WARECD VARCHAR(1000),    -- 창고코드 (2026-12-03 여러 개면 쉼표로 이음, '' = 전체)
 IN $PRCCD VARCHAR(25),       -- 공정코드
 IN $LOTKEY VARCHAR(20),      -- LOT번호
 IN $ITEMCG VARCHAR(10),      -- 품목유형
 IN $FACTORYCD VARCHAR(10),   -- 공장

-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC:  BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC  
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************
WHEN 'LIST_COMLOT' THEN

  SELECT 
      LOT.WARECD
    , GPCD('WARECD', LOT.WARECD) AS WARENM
    , ITEM.ITEMCG
    , ITEM.ITEMCD
    , ITEM.ITEMNM
    , ITEM.ITEMSPEC
    , LOT.LOTKEY
    , LOT.LOTQTY
    , ITEM.ITEMUNIT
    , MSTITEM_FACTORY.FACTORYCD
    FROM COMLOT AS LOT
    INNER JOIN MSTITEM AS ITEM ON LOT.ITEMID = ITEM.ITEMID
    INNER JOIN MSTITEM_FACTORY
      ON MSTITEM_FACTORY.ITEMID = ITEM.ITEMID
    INNER JOIN MSTWARE
      ON MSTWARE.WARECD = LOT.WARECD
     AND MSTWARE.USEYN = 'Y'
     AND MSTWARE.FACTORYCD = MSTITEM_FACTORY.FACTORYCD
    WHERE ($FACTORYCD = '' OR MSTITEM_FACTORY.FACTORYCD LIKE CONCAT('%', $FACTORYCD, '%'))
      AND ($ITEMCG    = '' OR ITEM.ITEMCG    LIKE CONCAT('%', $ITEMCG, '%'))
      AND ($KEYWORD   = '' OR ITEM.ITEMCD LIKE CONCAT('%', $KEYWORD, '%')   -- 2026-12-02 키워드: 품목코드·품명·로트번호에 포함
                           OR ITEM.ITEMNM LIKE CONCAT('%', $KEYWORD, '%')
                           OR LOT.LOTKEY  LIKE CONCAT('%', $KEYWORD, '%'))
      AND ($ITEMID    = '' OR ITEM.ITEMID    LIKE CONCAT('%', $ITEMID, '%'))
      AND ($WARECD    = '' OR FIND_IN_SET(LOT.WARECD, $WARECD) > 0)   -- 2026-12-03 창고 여러 개
      AND ($LOTKEY    = '' OR LOT.LOTKEY    LIKE CONCAT('%', $LOTKEY, '%'))   -- 2026-11-30 조회조건 LOT번호가 있으면 그 로트만
      AND ITEM.ENDYN = 'N'
      AND LOT.LOTQTY > 0
    ORDER BY LOT.WARECD, ITEM.ITEMCG, MSTITEM_FACTORY.FACTORYCD, ITEM.ITEMCD, LOT.LOTKEY;

-- *****************************************************************************
END CASE;  END