CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.LOT1002_R03(
-- *****************************************************************************
-- Comment: 품목이동등록 (현재고에서 LOT 를 골라 2공장 창고 → 창고로 이동, ERP 품목이동등록 연동) + 수불내역 조회·삭제 (이 화면 등록분만)
--          이동은 IO_MOVELOT_WARE (같은 LOT 번호로 창고별 재고 관리), ERP 송신은 IO_ERP_INTERFACE WORK_70 (I) / WORK_DEL (D 삭제)
-- Create: 2026-12-22 김영철
-- Modify: 2026-12-22 김영철 출고·입고창고를 2공장 모든 창고(사내 + 외주처 창고)로 확대 (ERP 품목이동등록 요구)
-- Modify: 2026-12-22 김영철 수불내역 조회(LIST_MOVE)·삭제(DEL_LOT, ERP D) 추가
-- Modify: 2026-12-23 김영철 비고(REMARKLIST) 추가 - LOT 별 비고를 출고·입고 LOT 이력(COMOUTLOT·COMINLOT REMARK)에 저장, ERP 송신(WORK_70 REMARK), 수불내역에 비고 표시
-- *****************************************************************************
  IN $WARECD       VARCHAR(20),     -- 출고창고 (조회조건·재고 목록에서 고른 줄의 창고)
  IN $ITEMCG       VARCHAR(20),
  IN $ITEMID       VARCHAR(50),
  IN $MOVEDATE     VARCHAR(10),     -- 이동일자
  IN $INWARE       VARCHAR(20),     -- 입고창고
  IN $SDATE        VARCHAR(10),     -- 수불내역 조회 시작일
  IN $EDATE        VARCHAR(10),     -- 수불내역 조회 종료일

  IN $LOTKEYLIST   MEDIUMTEXT,      -- 이동 LOT
  IN $MOVEQTYLIST  MEDIUMTEXT,      -- LOT 별 이동량
  IN $GROUPKEYLIST MEDIUMTEXT,      -- 수정·삭제할 이동 GROUPKEY (LOTKEYLIST 와 같은 순서의 쌍)
  IN $REMARKLIST   MEDIUMTEXT,      -- LOT 별 비고 (LOTKEYLIST 와 같은 순서)
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$GROUPKEYLIST MEDIUMTEXT;
  DECLARE _$LOTKEYLIST   MEDIUMTEXT;
  DECLARE _$GROUPKEY  VARCHAR(100);
  DECLARE _$LOTKEY    VARCHAR(100);
  DECLARE _$CNT       INT DEFAULT 0;
  DECLARE _$MOVEGROUPKEY VARCHAR(100);
  DECLARE _$LOTLIST2  MEDIUMTEXT;
  DECLARE _$REMLIST2  MEDIUMTEXT;
  DECLARE _$REMARK    VARCHAR(1000);

-- ****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST_COMLOT_ITEM' THEN  -- 현재고 : 창고·품목별 한 줄

  SELECT
      MSTITEM.ITEMID
    , COMLOT.WARECD                               -- 창고코드
    , GPCD('WARECD', COMLOT.WARECD) AS WARENM     -- 창고명
    , MSTITEM.ITEMCG                              -- 품목유형
    , MSTITEM.ITEMCD                              -- 품목코드
    , MSTITEM.ITEMNM                              -- 품명
    , SUM(COMLOT.LOTQTY) AS LOTQTY                -- 재고
  FROM COMLOT
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = COMLOT.ITEMID
  INNER JOIN MSTITEM_FACTORY
    ON MSTITEM_FACTORY.ITEMID = MSTITEM.ITEMID
  INNER JOIN MSTWARE
    ON MSTWARE.WARECD = COMLOT.WARECD
  WHERE MSTITEM.ITEMID LIKE CONCAT($ITEMID, '%')
    AND (IFNULL($ITEMCG, '') = '' OR MSTITEM.ITEMCG = $ITEMCG)
    AND (IFNULL($WARECD, '') = '' OR COMLOT.WARECD = $WARECD)
    AND MSTITEM_FACTORY.FACTORYCD = '07'
    AND MSTWARE.FACTORYCD = '07'                  -- 2공장 창고 재고만 (사내·외주처 창고 모두, 1공장 창고 재고는 관리하지 않음)
  GROUP BY MSTITEM.ITEMID, COMLOT.WARECD
  HAVING SUM(COMLOT.LOTQTY) > 0
  ORDER BY COMLOT.WARECD, MSTITEM.ITEMCG, MSTITEM.ITEMCD;

-- ****************************************************************************
WHEN 'LIST_COMLOT_LOTLIST' THEN  -- 고른 줄(품목·창고)의 LOT 목록

  SELECT
      COMLOT.LOTKEY                               -- 로트번호
    , COMLOT.WARECD                               -- 창고코드
    , GPCD('WARECD', COMLOT.WARECD) AS WARENM     -- 창고명
    , COMLOT.LOTQTY                               -- 로트수량
    , COMLOT.LOTQTY AS MOVEQTY                    -- 이동수량 기본 = 로트수량
    , '' AS REMARK                                -- 비고 (입력)
  FROM COMLOT
  WHERE COMLOT.ITEMID = $ITEMID
    AND COMLOT.WARECD = $WARECD
    AND COMLOT.LOTQTY > 0
  ORDER BY COMLOT.RTIME;

-- ****************************************************************************
WHEN 'MOVE_LOT' THEN  -- 창고이동 등록

  IF IFNULL($WARECD, '') = '' THEN
    CALL COMERR('출고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($INWARE, '') = '' THEN
    CALL COMERR('입고창고를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF IFNULL($LOTKEYLIST, '') = '' THEN
    CALL COMERR('이동할 LOT 를 선택하세요.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE MSTWARE.WARECD = $WARECD AND MSTWARE.FACTORYCD = '07' AND MSTWARE.USEYN = 'Y') THEN
    CALL COMERR(CONCAT('출고창고는 2공장 창고만 선택할 수 있습니다. [', $WARECD, ']'));
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MSTWARE WHERE MSTWARE.WARECD = $INWARE AND MSTWARE.FACTORYCD = '07' AND MSTWARE.USEYN = 'Y') THEN
    CALL COMERR(CONCAT('입고창고는 2공장 창고만 선택할 수 있습니다.', '\n(다른 사업장으로 보내는 이동은 사업장 간 이동 메뉴를 사용하세요.) [', $INWARE, ']'));
    LEAVE PROC;
  END IF;

  -- ERP 마감 확인 (이동일자) : 이동 처리 전에 먼저 확인
  IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = $MOVEDATE) THEN
    CALL COMERR(CONCAT('ERP에서 마감된 일자 입니다. (', $MOVEDATE, ')'));
    LEAVE PROC;
  END IF;

  -- 같은 LOT 번호로 입고창고에 더하고, LOT 마다 출고·입고 이력 남김
  CALL IO_MOVELOT_WARE($MOVEDATE, $WARECD, $INWARE, '02', '02', $LOTKEYLIST, $MOVEQTYLIST);

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  -- 비고 : LOT 별로 출고·입고 LOT 이력에 저장 (ERP 송신 REMARK 로 나감)
  SET _$MOVEGROUPKEY = @MOVEGROUPKEY;
  SET _$LOTLIST2 = $LOTKEYLIST;
  SET _$REMLIST2 = IFNULL($REMARKLIST, '');

  WHILE IFNULL(_$LOTLIST2, '') <> '' DO
    CALL COMSPLIT(_$LOTLIST2, _$LOTKEY);
    CALL COMSPLIT(_$REMLIST2, _$REMARK);
    SET _$REMARK = TRIM(IFNULL(_$REMARK, ''));

    IF CHAR_LENGTH(_$REMARK) > 100 THEN
      CALL COMERR(CONCAT('비고는 100자까지 입력할 수 있습니다. (로트번호: ', _$LOTKEY, ')'));
      LEAVE PROC;
    END IF;

    IF _$REMARK <> '' THEN
      UPDATE COMOUTLOT
      INNER JOIN COMOUT
        ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY
         SET COMOUTLOT.REMARK = _$REMARK
       WHERE COMOUT.GROUPKEY = _$MOVEGROUPKEY
         AND COMOUTLOT.LOTKEY = _$LOTKEY;

      UPDATE COMINLOT
      INNER JOIN COMIN
        ON COMIN.INKEY = COMINLOT.INKEY
         SET COMINLOT.REMARK = _$REMARK
       WHERE COMIN.GROUPKEY = _$MOVEGROUPKEY
         AND COMINLOT.LOTKEY = _$LOTKEY;
    END IF;
  END WHILE;

  -- ERP 인터페이스 (품목이동등록 : 일반이동 MOV_BC LE300200 / ENT_BC LE920500)
  CALL IO_ERP_INTERFACE('WORK_70', @MOVEGROUPKEY, 'I');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

-- ****************************************************************************
WHEN 'LIST_MOVE' THEN  -- 수불내역 : 이 화면(품목이동등록)으로 등록한 창고이동 (LOT 한 줄)

  SELECT
      COMOUT.GROUPKEY                               -- 이동 GROUPKEY
    , COMOUTLOT.LOTKEY                              -- 로트번호
    , COMOUT.OUTDATE AS MOVEDATE                    -- 이동일자
    , COMOUTLOT.WARECD AS OUTWARE                   -- 출고창고
    , MSTWARE_OUT.WARENM AS OUTWARENM
    , COMINLOT.WARECD AS INWARE                     -- 입고창고
    , MSTWARE_IN.WARENM AS INWARENM
    , MSTITEM.ITEMID
    , MSTITEM.ITEMCG
    , MSTITEM.ITEMCD
    , MSTITEM.ITEMNM
    , COMOUTLOT.OUTQTY AS MOVEQTY                   -- 이동수량
    , COMOUTLOT.REMARK                              -- 비고
    , COMOUTLOT.RTIME
  FROM COMOUT
  INNER JOIN COMOUTLOT
    ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
  INNER JOIN COMIN
    ON COMIN.GROUPKEY = COMOUT.GROUPKEY
  INNER JOIN COMINLOT
    ON COMINLOT.INKEY = COMIN.INKEY
   AND COMINLOT.LOTKEY = COMOUTLOT.LOTKEY
  INNER JOIN MSTITEM
    ON MSTITEM.ITEMID = COMOUTLOT.ITEMID
  LEFT JOIN MSTWARE AS MSTWARE_OUT
    ON MSTWARE_OUT.WARECD = COMOUTLOT.WARECD
  LEFT JOIN MSTWARE AS MSTWARE_IN
    ON MSTWARE_IN.WARECD = COMINLOT.WARECD
  WHERE COMOUT.OUTTP = '02'
    AND COMOUT.RPRG = CALLPRG()                     -- 이 화면 등록분만
    AND COMOUT.OUTDATE BETWEEN $SDATE AND $EDATE
    AND (IFNULL($WARECD, '') = '' OR COMOUTLOT.WARECD = $WARECD)
    AND (IFNULL($INWARE, '') = '' OR COMINLOT.WARECD = $INWARE)
    AND (IFNULL($ITEMCG, '') = '' OR MSTITEM.ITEMCG = $ITEMCG)
    AND MSTITEM.ITEMID LIKE CONCAT($ITEMID, '%')
  ORDER BY COMOUT.OUTDATE DESC, COMOUT.GROUPKEY DESC, COMOUTLOT.LOTKEY;

-- ****************************************************************************
WHEN 'DEL_LOT' THEN  -- 수불내역 삭제 (GROUPKEYLIST·LOTKEYLIST 는 같은 순서의 쌍) : 이 화면 등록분만, 재고 원복·ERP D 송신은 IO_MOVELOT_WARE_DEL_LOT

  IF IFNULL($GROUPKEYLIST, '') = '' OR IFNULL($LOTKEYLIST, '') = '' THEN
    CALL COMERR('삭제할 이동 이력이 없습니다.');
    LEAVE PROC;
  END IF;

  SET _$GROUPKEYLIST = $GROUPKEYLIST;
  SET _$LOTKEYLIST = $LOTKEYLIST;

  WHILE LENGTH(_$GROUPKEYLIST) > 0 DO
    CALL COMSPLIT(_$GROUPKEYLIST, _$GROUPKEY);
    CALL COMSPLIT(_$LOTKEYLIST, _$LOTKEY);

    IF NOT EXISTS (SELECT 1
                     FROM COMOUT
                    INNER JOIN COMOUTLOT ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
                    WHERE COMOUT.GROUPKEY = _$GROUPKEY
                      AND COMOUTLOT.LOTKEY = _$LOTKEY
                      AND COMOUT.OUTTP = '02'
                      AND COMOUT.RPRG = CALLPRG()) THEN
      CALL COMERR(CONCAT('이미 삭제되었거나 이 화면에서 등록한 이동이 아닙니다.', '\n- 로트번호: ', _$LOTKEY));
      LEAVE PROC;
    END IF;
  END WHILE;

  CALL IO_MOVELOT_WARE_DEL_LOT($GROUPKEYLIST, $LOTKEYLIST);

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

-- ****************************************************************************
END CASE; END
