CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.PRD4001_S01(
-- *****************************************************************************
-- Comment: 재고조회
-- Create: 2026-08-31 13:56 : 김영철 
-- Modify: 2026-11-30 신정수 INFO_COMLOT(오른쪽 로트 목록)에 LOT번호 조건 추가. 파라미터 변경 없음
--         2026-12-02 신정수 키워드($KEYWORD) 조건: 관리번호(EONO) → 품목코드·품명·로트번호 포함 (LIST_COMLOT·INFO_COMLOT). 파라미터 변경 없음
--         2026-12-03 신정수 LIST_COMLOT 창고 여러 개 선택 ($WARECD = '창고,창고', FIND_IN_SET). $WARECD VARCHAR(25) → VARCHAR(1000)
--                    INFO_COMLOT 은 고른 줄의 창고 하나(그리드 값)라 그대로
--         2026-12-07 신정수 LIST_COMLOT: 사용중(MSTWARE.USEYN = 'Y')이고 품목 공장과 같은 공장(MSTWARE.FACTORYCD) 창고 재고만. 파라미터 변경 없음
--         2026-12-20 신정수 LIST_COMLOT: 공장 조건을 품목 공장 → 창고 공장(MSTWARE.FACTORYCD) 기준으로. 2공장 창고에 있는 1공장(유상사급) 품목 재고도 보이게
--                    안전·적정재고는 창고 공장의 품목 공장 정보(MSTITEM_FACTORY)에서, 없으면 0
--                    $ENDYN 추가 (사용여부 콤보): '' 전체, 'N' 사용중 품목 재고만, 'Y' 사용종료 품목 재고만. SYSTEM_PARAMETERS 갱신 필요
--         2026-12-29 한성수 키워드($KEYWORD) 조건에 규격 추가 (LIST_COMLOT·INFO_COMLOT). 파라미터 변경 없음
-- *****************************************************************************

 IN $COMPANYCD VARCHAR(20),   -- 법인
 IN $ITEMID VARCHAR(20),      -- 품목ID
 IN $WARECD VARCHAR(1000),    -- 창고코드 (2026-12-03 여러 개면 쉼표로 이음, '' = 전체)
 IN $PRCCD VARCHAR(25),       -- 공정코드
 IN $LOTKEY VARCHAR(20),      -- LOT번호
 IN $ITEMCG VARCHAR(10),      -- 품목유형
 IN $FACTORYCD VARCHAR(10),   -- 공장
 IN $CONDITION VARCHAR(1),    -- 안전재고확인
 IN $ENDYN VARCHAR(10),       -- 2026-12-20 사용여부 ('' 전체, 'N' 사용중, 'Y' 사용종료)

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
    , ITEM.ITEMID
    , ITEM.ITEMCG
    , MSTWARE.FACTORYCD                   -- 2026-12-20 창고 공장
    , ITEM.ITEMCD
    , ITEM.ITEMNM
    , ITEM.ITEMUNIT
    , ITEM.ITEMSPEC
    , IFNULL(LOT.LOTQTY, 0)               AS LOTQTY
    , IFNULL(SAFT.SAFEQTY, 0)             AS SAFEQTY
    , IFNULL(SAFT.STDQTY, 0)              AS STDQTY
    , CASE
        WHEN IFNULL(LOT.LOTQTY, 0) < IFNULL(SAFT.SAFEQTY, 0)
         AND IFNULL(SAFT.SAFEQTY, 0) <> 0
        THEN 'PINK'
        ELSE ''
      END                                 AS BACKGROUND
  FROM MSTITEM AS ITEM
  INNER JOIN (
          SELECT
                WARECD
              , ITEMID
              , SUM(LOTQTY) AS LOTQTY
          FROM COMLOT
          WHERE ($WARECD = '' OR FIND_IN_SET(WARECD, $WARECD) > 0)   -- 2026-12-03 창고 여러 개
            AND ($LOTKEY = '' OR LOTKEY LIKE CONCAT('%', $LOTKEY, '%'))
            -- 2026-12-02 키워드: 품목코드·품명·규격이 맞으면 그 품목 로트 전부, 로트번호만 맞으면 그 로트만 합산
            AND ($KEYWORD = '' OR LOTKEY LIKE CONCAT('%', $KEYWORD, '%')
                 OR ITEMID IN (SELECT KW.ITEMID FROM MSTITEM AS KW
                                WHERE KW.ITEMCD LIKE CONCAT('%', $KEYWORD, '%')
                                   OR KW.ITEMNM LIKE CONCAT('%', $KEYWORD, '%')
                                   OR KW.ITEMSPEC LIKE CONCAT('%', $KEYWORD, '%')))
          GROUP BY WARECD, ITEMID
  ) AS LOT
          ON LOT.ITEMID = ITEM.ITEMID
  INNER JOIN MSTWARE   -- 2026-12-07 사용중인 창고만
          ON MSTWARE.WARECD = LOT.WARECD
         AND MSTWARE.USEYN = 'Y'
  LEFT JOIN MSTITEM_FACTORY AS SAFT   -- 2026-12-20 창고 공장의 품목 공장 정보(안전·적정재고). 1공장 품목이 2공장 창고에 있으면 없음 → 0
          ON SAFT.ITEMID = ITEM.ITEMID
         AND SAFT.FACTORYCD = MSTWARE.FACTORYCD
  WHERE ($FACTORYCD = '' OR MSTWARE.FACTORYCD LIKE CONCAT('%', $FACTORYCD, '%'))   -- 2026-12-20 창고 공장 기준
    AND ($ITEMCG    = '' OR ITEM.ITEMCG    LIKE CONCAT('%', $ITEMCG, '%'))
    AND ($ITEMID    = '' OR ITEM.ITEMID    LIKE CONCAT('%', $ITEMID, '%'))
    AND (
          $CONDITION <> 'Y'
          OR (
                IFNULL(LOT.LOTQTY, 0) < IFNULL(SAFT.SAFEQTY, 0)
            AND IFNULL(SAFT.SAFEQTY, 0) <> 0
          )
        )
    AND ($ENDYN = '' OR ITEM.ENDYN = $ENDYN)   -- 2026-12-20 사용여부 ('' 전체)
    AND IFNULL(LOT.LOTQTY, 0) > 0
  ORDER BY LOT.WARECD
         , ITEM.ITEMCG
         , MSTWARE.FACTORYCD
         , ITEM.ITEMCD
   ;
      
-- -- *****************************************************************************
WHEN 'INFO_COMLOT' THEN

  SELECT 
      COMLOT.LOTKEY
    , COMLOT.LOTQTY
    , MSTWARE.WARENM AS WARECD
    , COMLOT.RTIME
    FROM COMLOT
    LEFT JOIN MSTWARE
      ON MSTWARE.WARECD = COMLOT.WARECD
    LEFT JOIN MSTITEM
      ON MSTITEM.ITEMID = COMLOT.ITEMID
    WHERE COMLOT.ITEMID = $ITEMID
      AND COMLOT.WARECD = $WARECD
      AND ($LOTKEY = '' OR COMLOT.LOTKEY LIKE CONCAT('%', $LOTKEY, '%'))   -- 2026-11-30 조회조건 LOT번호가 있으면 그 로트만 (LIST_COMLOT 과 같은 조건)
      -- 2026-12-02 키워드 (LIST_COMLOT 과 같은 조건)
      AND ($KEYWORD = '' OR COMLOT.LOTKEY LIKE CONCAT('%', $KEYWORD, '%')
           OR MSTITEM.ITEMCD LIKE CONCAT('%', $KEYWORD, '%')
           OR MSTITEM.ITEMNM LIKE CONCAT('%', $KEYWORD, '%')
           OR MSTITEM.ITEMSPEC LIKE CONCAT('%', $KEYWORD, '%'))
      AND COMLOT.LOTQTY > 0;

-- *****************************************************************************
END CASE;  END