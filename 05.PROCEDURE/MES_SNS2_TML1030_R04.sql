CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TML1030_R04(
-- *****************************************************************************
-- Comment: 현장터미널 생산팀 소모품 출고등록
-- Create:  2026-12-01 김영철 TML1030_R01 (입출고 겸용) 에서 출고등록·출고이력 분리, 설비부품 출고(TML1010_R05) 형식
--                           재고조회 조건에 업체(CUSTCD)·소모품(ITEMID, FIND 컨트롤) 추가, 구매처(PURCUSTNM) 컬럼 추가
-- Modify:  2026-12-14 신정수 LIST_PRDCONSUM 품목공장·소모품재고를 2공장(07) 으로 한정 (다른 공장 재고가 보이거나 품목이 두 줄로 나오던 것)
--                           OUT_PRDCONSUM 출고일자 형식(YYYY-MM-DD)·미래일자 확인 추가
--                           출고취소(CANCEL_OUT_PRDCONSUM) 추가 : ERP D 송신 → 출고이력 삭제 → 재고 복원. 출고이력 조회에 INOUTKEY 추가
--                           파라미터 $INOUTKEY 추가 (SYSTEM_PARAMETERS 갱신 필요)
-- *****************************************************************************
  IN $SDATE      VARCHAR(10),
  IN $EDATE      VARCHAR(10),
  IN $ITEMID     VARCHAR(100),   -- 소모품 (조회조건 FIND 값 = 품목ID)
  IN $CUSTCD     VARCHAR(100),
  IN $OUTDATE    VARCHAR(10),
  IN $OUTTP      VARCHAR(100),
  IN $OUTQTY     DECIMAL(20, 8),
  IN $EMPCD      VARCHAR(100),
  IN $INOUTKEY   VARCHAR(100),   -- 2026-12-14 출고취소할 출고이력 번호
-- *****************************************************************************
  IN $CALLTYPE   VARCHAR(50)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  DECLARE _$OLDQTY   DECIMAL(20, 8);
  DECLARE _$INOUTKEY VARCHAR(100);
  DECLARE _$ITEMID   VARCHAR(100);     -- 2026-12-14 출고취소
  DECLARE _$CANQTY   DECIMAL(20, 8);

-- *****************************************************************************
  CASE $CALLTYPE
-- *****************************************************************************
  WHEN 'LIST_PRDCONSUM' THEN -- 소모품 재고 조회 (업체·소모품코드 조건)

    SET $ITEMID = TRIM(IFNULL($ITEMID, ''));
    SET $CUSTCD = TRIM(IFNULL($CUSTCD, ''));

    SELECT MSTITEM.ITEMCD
         , MSTITEM.ITEMNM
         , MSTITEM.ITEMSPEC
         , IFNULL(MSTITEM_PRDCONSUM.SAFEQTY, 0) AS SAFEQTY
         , IFNULL(MSTITEM_PRDCONSUM.LOTQTY, 0) AS LOTQTY
         , MSTITEM.ITEMUNIT
         , MSTITEM.ITEMID AS ITEMID
         , IFNULL(PUR.PURCUSTNM, '') AS PURCUSTNM
         , CASE
             WHEN MSTITEM_PRDCONSUM.LOTQTY < MSTITEM_PRDCONSUM.SAFEQTY THEN 'PINK'
             ELSE ''
           END AS BACKGROUND
      FROM MSTITEM
     INNER JOIN MSTITEM_FACTORY ON MSTITEM.ITEMID = MSTITEM_FACTORY.ITEMID
                               AND MSTITEM_FACTORY.FACTORYCD = '07'          -- 2026-12-14 2공장 품목만
      LEFT JOIN MSTITEM_PRDCONSUM ON MSTITEM_PRDCONSUM.ITEMID = MSTITEM.ITEMID
                                 AND MSTITEM_PRDCONSUM.FACTORYCD = '07'      -- 2026-12-14 2공장 재고 (출고와 같은 기준)
      -- 구매처: 이 품목으로 발주 입고(MES 소모품 입고이력·MTRIN)된 이력이 있는 거래처 (여럿이면 쉼표로)
      LEFT JOIN (SELECT VEND.ITEMID, GROUP_CONCAT(DISTINCT MSTCUST.CUSTNM ORDER BY MSTCUST.CUSTNM SEPARATOR ', ') AS PURCUSTNM
                   FROM (SELECT INOUT_PRDCONSUM.ITEMID, MTRODR.CUSTCD
                           FROM INOUT_PRDCONSUM
                          INNER JOIN MTRODR ON MTRODR.MTRODRKEY = INOUT_PRDCONSUM.MTRODRKEY
                          WHERE INOUT_PRDCONSUM.INOROUT = 'IN'
                          UNION
                         SELECT MTRIN.ITEMID, MTRIN.CUSTCD
                           FROM MTRIN
                          WHERE MTRIN.MTRODRKEY <> '') AS VEND
                  INNER JOIN MSTCUST ON MSTCUST.CUSTCD = VEND.CUSTCD
                  GROUP BY VEND.ITEMID) AS PUR ON PUR.ITEMID = MSTITEM.ITEMID
     WHERE MSTITEM.COMPANYCD = '60'
       AND MSTITEM.ITEMCG = 'DM100750'
       AND MSTITEM.ENDYN = 'N'
       AND ($ITEMID = '' OR MSTITEM.ITEMID = $ITEMID)   -- 소모품 FIND
       AND ($CUSTCD = ''
            OR EXISTS (SELECT 1
                         FROM INOUT_PRDCONSUM
                        INNER JOIN MTRODR ON MTRODR.MTRODRKEY = INOUT_PRDCONSUM.MTRODRKEY
                        WHERE INOUT_PRDCONSUM.ITEMID = MSTITEM.ITEMID
                          AND INOUT_PRDCONSUM.INOROUT = 'IN'
                          AND MTRODR.CUSTCD = $CUSTCD)
            OR EXISTS (SELECT 1
                         FROM MTRIN
                        WHERE MTRIN.ITEMID = MSTITEM.ITEMID
                          AND MTRIN.MTRODRKEY <> ''
                          AND MTRIN.CUSTCD = $CUSTCD))
     ORDER BY MSTITEM.ITEMCD, MSTITEM.ITEMID;

-- *****************************************************************************
  WHEN 'OUT_PRDCONSUM' THEN -- 소모품 출고등록

    SET $ITEMID = TRIM(IFNULL($ITEMID, ''));
    SET $EMPCD = TRIM(IFNULL($EMPCD, ''));

    IF $ITEMID = '' THEN
      CALL COMERR('소모품을 선택해주세요.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT 1
                     FROM MSTITEM
                    WHERE MSTITEM.ITEMID = $ITEMID
                      AND MSTITEM.COMPANYCD = '60'
                      AND MSTITEM.ITEMCG = 'DM100750') THEN
      CALL COMERR('소모자재 품목이 아닙니다.');
      LEAVE PROC;
    END IF;

    IF $EMPCD = '' THEN
      CALL COMERR('출고자를 선택해주세요.');
      LEAVE PROC;
    END IF;

    IF IFNULL($OUTDATE, '') = '' THEN
      CALL COMERR('출고일자를 입력하십시오.');
      LEAVE PROC;
    END IF;

    -- 2026-12-14 출고일자는 YYYY-MM-DD 형식의 실제 날짜, 오늘보다 미래일 수 없음
    IF IFNULL(DATE_FORMAT(STR_TO_DATE($OUTDATE, '%Y-%m-%d'), '%Y-%m-%d'), '') <> $OUTDATE THEN
      CALL COMERR(CONCAT('출고일자 형식이 올바르지 않습니다. [', $OUTDATE, '] YYYY-MM-DD'));
      LEAVE PROC;
    END IF;

    IF $OUTDATE > GETDATE() THEN
      CALL COMERR(CONCAT('출고일자는 오늘보다 미래일 수 없습니다. [', $OUTDATE, ']'));
      LEAVE PROC;
    END IF;

    IF IFNULL($OUTQTY, 0) <= 0 THEN
      CALL COMERR('출고수량을 0보다 크게 입력하십시오.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT 1
                     FROM COMTYPE
                    WHERE COMTYPE.GPCD = 'INOUTTP_PRDCONSUM'
                      AND COMTYPE.TPCD = $OUTTP
                      AND COMTYPE.TPCD LIKE 'OUT\_%') THEN
      CALL COMERR('출고구분을 선택해주세요.');
      LEAVE PROC;
    END IF;

    -- 기존 재고량
    SET _$OLDQTY = IFNULL((SELECT MSTITEM_PRDCONSUM.LOTQTY
                             FROM MSTITEM_PRDCONSUM
                            WHERE MSTITEM_PRDCONSUM.ITEMID = $ITEMID
                              AND MSTITEM_PRDCONSUM.FACTORYCD = '07'), 0);

    IF _$OLDQTY - $OUTQTY < 0 THEN
      CALL COMERR('현재고가 부족합니다.');
      LEAVE PROC;
    END IF;

    SET _$INOUTKEY = GETKEY('INOUTKEY');

    -- 입출고 이력 등록
    INSERT INTO INOUT_PRDCONSUM (
      INOUTKEY, INOROUT, INOUTDATE, INOUTTP_PRDCONSUM, INOUTQTY,
      OLDQTY, ITEMID, EMPCD, REMARK,
      RTIME, REMP, RPRG
    ) VALUES (
      _$INOUTKEY, 'OUT', $OUTDATE, $OUTTP, $OUTQTY,
      _$OLDQTY, $ITEMID, $EMPCD, '',
      CALLTIME(), CALLEMP(), CALLPRG()
    );

    -- ERP 인터페이스 (소모자재 입출내역 : 출고)
    CALL IO_ERP_INTERFACE('USEINOUT', _$INOUTKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    -- 소모품 재고 차감
    UPDATE MSTITEM_PRDCONSUM
       SET MSTITEM_PRDCONSUM.LOTQTY = MSTITEM_PRDCONSUM.LOTQTY - $OUTQTY,
           MSTITEM_PRDCONSUM.MTIME = CALLTIME(),
           MSTITEM_PRDCONSUM.MEMP = CALLEMP(),
           MSTITEM_PRDCONSUM.MPRG = CALLPRG()
     WHERE MSTITEM_PRDCONSUM.ITEMID = $ITEMID
       AND MSTITEM_PRDCONSUM.FACTORYCD = '07';

-- *****************************************************************************
  WHEN 'LIST_OUT_PRDCONSUM' THEN -- 소모품 출고 이력 조회 (출고만)

    SET $ITEMID = TRIM(IFNULL($ITEMID, ''));
    SET $SDATE = TRIM(IFNULL($SDATE, ''));
    SET $EDATE = TRIM(IFNULL($EDATE, ''));

    IF $ITEMID = '' THEN
      CALL COMERR('소모품을 선택해주세요.');
      LEAVE PROC;
    END IF;

    SELECT INOUT_PRDCONSUM.INOUTKEY,   -- 2026-12-14 출고취소용
           INOUT_PRDCONSUM.INOUTDATE,
           GPCD('INOUTTP_PRDCONSUM', INOUT_PRDCONSUM.INOUTTP_PRDCONSUM) AS INOUTTPNM,
           CAST(INOUT_PRDCONSUM.INOUTQTY AS DOUBLE) AS OUTQTY,
           GPCD('EMPCD', INOUT_PRDCONSUM.EMPCD) AS EMPNM
      FROM INOUT_PRDCONSUM
     WHERE INOUT_PRDCONSUM.ITEMID = $ITEMID
       AND INOUT_PRDCONSUM.INOROUT = 'OUT'
       AND ($SDATE = '' OR INOUT_PRDCONSUM.INOUTDATE >= $SDATE)
       AND ($EDATE = '' OR INOUT_PRDCONSUM.INOUTDATE <= $EDATE)
     ORDER BY INOUT_PRDCONSUM.RTIME, INOUT_PRDCONSUM.INOUTKEY;

-- *****************************************************************************
  WHEN 'CANCEL_OUT_PRDCONSUM' THEN -- 2026-12-14 소모품 출고취소 (ERP D 송신 → 출고이력 삭제 → 재고 복원)

    SET $INOUTKEY = TRIM(IFNULL($INOUTKEY, ''));

    -- 취소할 출고이력 잠금 (집계라 이력이 없어도 한 줄이 나와 NULL 로 받음)
    SELECT MAX(INOUT_PRDCONSUM.ITEMID), MAX(INOUT_PRDCONSUM.INOUTQTY)
      INTO _$ITEMID, _$CANQTY
      FROM INOUT_PRDCONSUM
     WHERE INOUT_PRDCONSUM.INOUTKEY = $INOUTKEY
       AND INOUT_PRDCONSUM.INOROUT = 'OUT'
       FOR UPDATE;

    IF _$ITEMID IS NULL THEN
      CALL COMERR('취소할 출고 이력이 없습니다. 다시 조회해주세요.');
      LEAVE PROC;
    END IF;

    -- ERP 인터페이스 (소모자재 입출내역 : 출고 취소 D). ERP 마감 일자면 여기서 막힘. 이력을 지우기 전에 보내야 함
    CALL IO_ERP_INTERFACE('USEINOUT', $INOUTKEY, 'D');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    -- 출고이력 삭제
    DELETE FROM INOUT_PRDCONSUM
     WHERE INOUT_PRDCONSUM.INOUTKEY = $INOUTKEY;

    -- 소모품 재고 복원 (2공장)
    UPDATE MSTITEM_PRDCONSUM
       SET MSTITEM_PRDCONSUM.LOTQTY = MSTITEM_PRDCONSUM.LOTQTY + _$CANQTY,
           MSTITEM_PRDCONSUM.MTIME = CALLTIME(),
           MSTITEM_PRDCONSUM.MEMP = CALLEMP(),
           MSTITEM_PRDCONSUM.MPRG = CALLPRG()
     WHERE MSTITEM_PRDCONSUM.ITEMID = _$ITEMID
       AND MSTITEM_PRDCONSUM.FACTORYCD = '07';

-- *****************************************************************************

  END CASE;

END