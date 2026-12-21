CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TML1010_S02(
-- *****************************************************************************
-- Comment: 생산실적조회
-- Create: 2026-09-08 김영철
-- Modify: 2026-12-15 김영철 외주 실적 삭제(DEL_RSTLOT·DEL_RSTTEST) 시 ERP 마감 확인(작업일·실적LOT 매입마감 PPJ)과 ERP D 송신(OSCRST·OSCINS, 실적이 전부 지워질 때) 추가
-- Modify: 2026-12-16 김영철 ERP 마감 테이블(MSTMAGAM_PRD) 법인 컬럼명 BDVCD → COMPANYCD 변경 반영. 마감 조회 값도 사업장코드 '71' 이 아니라 2공장이 속한 법인코드 '60' 으로 수정 (MSTMAGAM_PRD 는 법인 단위 마감)
-- *****************************************************************************

  IN $SDATE         VARCHAR(100),
  IN $EDATE         VARCHAR(100),
  IN $ITEMID        VARCHAR(100),
  IN $CUSTCD        VARCHAR(100),
  IN $OSCRSTKEY     VARCHAR(100),
  IN $GOODQTY       VARCHAR(100),
  IN $TESTQTY       VARCHAR(100),
  IN $LOTKEY        VARCHAR(100),
  
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC:  BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC  
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  DECLARE _$LABELCD VARCHAR(20);
  DECLARE _$INKEY VARCHAR(20);
  DECLARE _$OUTKEY VARCHAR(20);
  DECLARE _$USELOTKEY VARCHAR(20);
  DECLARE _$MAGAMDT VARCHAR(10);
  DECLARE _$OSCINSKEY VARCHAR(20);

-- ****************************************************************************
CASE $CALLTYPE
-- * ***************************************************************************
WHEN 'LIST_RST' THEN  -- 실적 조회

  SELECT 
      A.OSCRSTKEY, A.RSTTIME, A.ITEMID, B.ITEMCD,
      B.ITEMNM, B.ITEMUNIT, A.GOODQTY, A.TESTQTY
  FROM OSCRST AS A
  INNER JOIN MSTITEM AS B ON A.ITEMID = B.ITEMID
  WHERE A.RSTTIME >= $SDATE
    AND A.RSTTIME < DATE_ADD($EDATE, INTERVAL 1 DAY)
    AND A.CUSTCD LIKE CONCAT('%', $CUSTCD, '%')
    AND A.ITEMID LIKE CONCAT('%', $ITEMID, '%');

-- * ***************************************************************************
WHEN 'LIST_RST_DETAIL' THEN  -- 실적 상세 조회

  -- [0] 실적 조회
  SELECT OSCRSTKEY, ITEMID, RSTTIME, GOODQTY  
    FROM OSCRST 
    WHERE OSCRSTKEY = $OSCRSTKEY;

  -- [1] 실적 로트
  SELECT 
    A.LOTKEY, B.HEATNO, C.ITEMCD, C.ITEMNM,
    A.LOTQTY AS GOODQTY
    FROM OSCRSTLOT AS A
    INNER JOIN COMLOT AS B ON A.LOTKEY = B.LOTKEY
    INNER JOIN MSTITEM AS C ON B.ITEMID = C.ITEMID
    WHERE A.OSCRSTKEY = $OSCRSTKEY
      AND A.LOTTP = '01';

  -- [2] 시편 실적
  SELECT 
    A.LOTKEY, C.ITEMCD, C.ITEMNM, A.LOTQTY AS TESTQTY
    FROM OSCRSTLOT AS A
    INNER JOIN COMLOT AS B ON A.LOTKEY = B.LOTKEY
    INNER JOIN MSTITEM AS C ON B.ITEMID = C.ITEMID
    WHERE A.OSCRSTKEY = $OSCRSTKEY
      AND A.LOTTP = '02';

-- * ***************************************************************************
WHEN 'DEL_RSTLOT' THEN  -- 실적 로트 삭제

    IF $OSCRSTKEY = '' OR $OSCRSTKEY IS NULL THEN
      CALL COMERR('실적번호가 없습니다.');
      LEAVE PROC;
    END IF;

    IF $LOTKEY = '' OR $LOTKEY IS NULL THEN
      CALL COMERR('로트번호가 없습니다.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS(
      SELECT 1 
        FROM OSCRST
        WHERE OSCRSTKEY = $OSCRSTKEY
        ) THEN
        CALL COMERR('이미 삭제된 실적입니다.');
        LEAVE PROC;
    END IF;

    -- 2026-12-15 ERP 마감 확인 (작업일, 삭제할 실적 LOT 의 매입 마감 PPJ)
    SET _$MAGAMDT = (SELECT LEFT(OSCRST.WORKSTIME, 10) FROM OSCRST WHERE OSCRST.OSCRSTKEY = $OSCRSTKEY);

    IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = _$MAGAMDT) THEN
      CALL COMERR(CONCAT('ERP에서 마감된 실적입니다. (', _$MAGAMDT, ')'));
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT 1
                 FROM OSCRSTLOT
                INNER JOIN MSTMAGAM_MON ON MSTMAGAM_MON.LOTEKEY = OSCRSTLOT.LOTKEY
                                       AND MSTMAGAM_MON.MAGAMTP = 'PPJ'
                WHERE OSCRSTLOT.OSCRSTKEY = $OSCRSTKEY
                  AND OSCRSTLOT.LOTKEY = $LOTKEY) THEN
      CALL COMERR('ERP에서 마감된 실적입니다.');
      LEAVE PROC;
    END IF;

    -- 2026-12-15 이 삭제로 실적이 전부 지워지면 ERP 에 송신한 외주 생산실적·작업지시 삭제(D) : 삭제 전에 송신 (TML1010_R03 DEL_RST 와 같음)
    IF IFNULL((SELECT OSCRST.PRODQTY FROM OSCRST WHERE OSCRST.OSCRSTKEY = $OSCRSTKEY), 0) - IFNULL($GOODQTY, 0) = 0 THEN
      SET _$OSCINSKEY = IFNULL((SELECT OSCRST.OSCINSKEY FROM OSCRST WHERE OSCRST.OSCRSTKEY = $OSCRSTKEY), '');

      IF _$OSCINSKEY <> '' THEN
        CALL IO_ERP_INTERFACE('OSCRST', $OSCRSTKEY, 'D');

        IF IFNULL(@ERRMSG, '') <> '' THEN
          LEAVE PROC;
        END IF;

        CALL IO_ERP_INTERFACE('OSCINS', _$OSCINSKEY, 'D');

        IF IFNULL(@ERRMSG, '') <> '' THEN
          LEAVE PROC;
        END IF;
      END IF;
    END IF;

    -- *************************************************************************
    -- 0. 생산 수량 차감
    -- *************************************************************************

    UPDATE OSCRST 
      SET PRODQTY = PRODQTY - $GOODQTY, 
          GOODQTY = 0
      WHERE OSCRSTKEY = $OSCRSTKEY;

    IF (SELECT PRODQTY FROM OSCRST WHERE OSCRSTKEY = $OSCRSTKEY) = 0 THEN
      DELETE FROM OSCRST WHERE OSCRSTKEY = $OSCRSTKEY;
    END IF;

    -- *************************************************************************
    -- 1. 양품 생산 LOT 이력 삭제
    -- *************************************************************************

    DELETE FROM OSCRSTLOT
    WHERE OSCRSTKEY = $OSCRSTKEY
      AND LOTKEY = $LOTKEY;

    -- *************************************************************************
    -- 2. 양품 사용 이력 수정
    -- *************************************************************************

    SELECT USELOTKEY INTO _$USELOTKEY
    FROM OSCRSTUSE 
    WHERE OSCRSTKEY = $OSCRSTKEY 
    ORDER BY USELOTKEY;

    UPDATE OSCRSTUSE
    SET USEQTY = USEQTY - $GOODQTY
    WHERE OSCRSTKEY = $OSCRSTKEY;

    UPDATE COMLOT 
      SET LOTQTY = LOTQTY + $GOODQTY 
    WHERE LOTKEY = _$USELOTKEY;
    
    IF (SELECT USEQTY FROM OSCRSTUSE WHERE OSCRSTKEY = $OSCRSTKEY) = 0 THEN
      DELETE FROM OSCRSTUSE WHERE OSCRSTKEY = $OSCRSTKEY;
    END IF;

    -- *************************************************************************
    -- 3. 양품 입고 LOT 삭제
    -- *************************************************************************

    SELECT INKEY INTO _$INKEY FROM COMIN WHERE OSCRSTKEY = $OSCRSTKEY AND INTP = '80' LIMIT 1;

    DELETE FROM COMINLOT
    WHERE INKEY = _$INKEY
      AND LOTKEY = $LOTKEY;


    -- *************************************************************************
    -- 4. 양품 입고 Header 삭제
    -- *************************************************************************

    DELETE FROM COMIN
    WHERE OSCRSTKEY = $OSCRSTKEY
      AND INTP = '80';

    -- *************************************************************************
    -- 5. 양품 출고 LOT 삭제
    -- *************************************************************************

    SELECT OUTKEY INTO _$OUTKEY FROM COMOUT WHERE OSCRSTKEY = $OSCRSTKEY LIMIT 1;

    UPDATE COMOUTLOT SET OUTQTY = OUTQTY - $GOODQTY WHERE OUTKEY = _$OUTKEY AND LOTKEY = _$USELOTKEY;
    
    IF(SELECT OUTQTY FROM COMOUTLOT WHERE OUTKEY = _$OUTKEY AND LOTKEY = _$USELOTKEY) = 0 THEN
      DELETE FROM COMOUTLOT
      WHERE OUTKEY = _$OUTKEY
        AND LOTKEY = _$USELOTKEY;
    END IF;

    -- *************************************************************************
    -- 6. 양품 출고 Header 삭제
    -- *************************************************************************

    UPDATE COMOUT SET OUTQTY = OUTQTY - $GOODQTY WHERE OUTKEY = _$OUTKEY;

    IF(SELECT OUTQTY FROM COMOUT WHERE OUTKEY = _$OUTKEY) = 0 THEN
      DELETE FROM COMOUT
      WHERE OSCRSTKEY = $OSCRSTKEY;
    END IF;

    -- *************************************************************************
    -- 7. 재고 삭제
    -- *************************************************************************

    DELETE FROM COMLOT
      WHERE LOTKEY = $LOTKEY
        AND LOTTP = '01';

-- * ***************************************************************************
WHEN 'DEL_RSTTEST' THEN  -- 시편 실적 삭제

    IF $OSCRSTKEY = '' OR $OSCRSTKEY IS NULL THEN
      CALL COMERR('실적번호가 없습니다.');
      LEAVE PROC;
    END IF;

    IF $LOTKEY = '' OR $LOTKEY IS NULL THEN
      CALL COMERR('로트번호가 없습니다.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS(
      SELECT 1 
        FROM OSCRST
        WHERE OSCRSTKEY = $OSCRSTKEY
        ) THEN
        CALL COMERR('이미 삭제된 실적입니다.');
        LEAVE PROC;
    END IF;

    -- 2026-12-15 ERP 마감 확인 (작업일, 삭제할 실적 LOT 의 매입 마감 PPJ)
    SET _$MAGAMDT = (SELECT LEFT(OSCRST.WORKSTIME, 10) FROM OSCRST WHERE OSCRST.OSCRSTKEY = $OSCRSTKEY);

    IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = _$MAGAMDT) THEN
      CALL COMERR(CONCAT('ERP에서 마감된 실적입니다. (', _$MAGAMDT, ')'));
      LEAVE PROC;
    END IF;

    IF EXISTS (SELECT 1
                 FROM OSCRSTLOT
                INNER JOIN MSTMAGAM_MON ON MSTMAGAM_MON.LOTEKEY = OSCRSTLOT.LOTKEY
                                       AND MSTMAGAM_MON.MAGAMTP = 'PPJ'
                WHERE OSCRSTLOT.OSCRSTKEY = $OSCRSTKEY
                  AND OSCRSTLOT.LOTKEY = $LOTKEY) THEN
      CALL COMERR('ERP에서 마감된 실적입니다.');
      LEAVE PROC;
    END IF;

    -- 2026-12-15 이 삭제로 실적이 전부 지워지면 ERP 에 송신한 외주 생산실적·작업지시 삭제(D) : 삭제 전에 송신 (TML1010_R03 DEL_RST 와 같음)
    IF IFNULL((SELECT OSCRST.PRODQTY FROM OSCRST WHERE OSCRST.OSCRSTKEY = $OSCRSTKEY), 0) - IFNULL($TESTQTY, 0) = 0 THEN
      SET _$OSCINSKEY = IFNULL((SELECT OSCRST.OSCINSKEY FROM OSCRST WHERE OSCRST.OSCRSTKEY = $OSCRSTKEY), '');

      IF _$OSCINSKEY <> '' THEN
        CALL IO_ERP_INTERFACE('OSCRST', $OSCRSTKEY, 'D');

        IF IFNULL(@ERRMSG, '') <> '' THEN
          LEAVE PROC;
        END IF;

        CALL IO_ERP_INTERFACE('OSCINS', _$OSCINSKEY, 'D');

        IF IFNULL(@ERRMSG, '') <> '' THEN
          LEAVE PROC;
        END IF;
      END IF;
    END IF;

    -- *************************************************************************
    -- 0. 시편 수량 차감
    -- *************************************************************************

    UPDATE OSCRST
    SET PRODQTY = PRODQTY - $TESTQTY,
        TESTQTY = 0
    WHERE OSCRSTKEY = $OSCRSTKEY;
    
    IF (SELECT PRODQTY FROM OSCRST WHERE OSCRSTKEY = $OSCRSTKEY) = 0 THEN
      DELETE FROM OSCRST WHERE OSCRSTKEY = $OSCRSTKEY;
    END IF;

    -- *************************************************************************
    -- 1. 시편 생산 LOT 이력 삭제
    -- *************************************************************************

    DELETE FROM OSCRSTLOT
    WHERE OSCRSTKEY = $OSCRSTKEY
      AND LOTKEY = $LOTKEY;

    -- *************************************************************************
    -- 2. 시편 사용 이력 수정
    -- *************************************************************************

    SELECT USELOTKEY INTO _$USELOTKEY
    FROM OSCRSTUSE 
    WHERE OSCRSTKEY = $OSCRSTKEY 
    ORDER BY USELOTKEY;

    UPDATE OSCRSTUSE
    SET USEQTY = USEQTY - $TESTQTY
    WHERE OSCRSTKEY = $OSCRSTKEY;

    UPDATE COMLOT 
      SET LOTQTY = LOTQTY + $TESTQTY 
    WHERE LOTKEY = _$USELOTKEY;
    
    IF (SELECT USEQTY FROM OSCRSTUSE WHERE OSCRSTKEY = $OSCRSTKEY) = 0 THEN
      DELETE FROM OSCRSTUSE WHERE OSCRSTKEY = $OSCRSTKEY;
    END IF;

    -- *************************************************************************
    -- 3. 시편 입고 LOT 삭제
    -- *************************************************************************

    SELECT INKEY INTO _$INKEY FROM COMIN WHERE OSCRSTKEY = $OSCRSTKEY AND INTP = '81' LIMIT 1;

    DELETE FROM COMINLOT
    WHERE INKEY = _$INKEY
      AND LOTKEY = $LOTKEY;

    -- *************************************************************************
    -- 4. 시편 입고 Header 삭제
    -- *************************************************************************

    DELETE FROM COMIN
    WHERE OSCRSTKEY = $OSCRSTKEY
      AND INTP = '81';

    -- *************************************************************************
    -- 5. 시편 출고 LOT 삭제
    -- *************************************************************************

    SELECT OUTKEY INTO _$OUTKEY FROM COMOUT WHERE OSCRSTKEY = $OSCRSTKEY LIMIT 1;

    UPDATE COMOUTLOT SET OUTQTY = OUTQTY - $TESTQTY WHERE OUTKEY = _$OUTKEY AND LOTKEY = _$USELOTKEY;
    
    IF(SELECT OUTQTY FROM COMOUTLOT WHERE OUTKEY = _$OUTKEY AND LOTKEY = _$USELOTKEY) = 0 THEN
      DELETE FROM COMOUTLOT
      WHERE OUTKEY = _$OUTKEY
        AND LOTKEY = _$USELOTKEY;
    END IF;

    -- *************************************************************************
    -- 6. 시편 출고 Header 삭제
    -- *************************************************************************

    UPDATE COMOUT SET OUTQTY = OUTQTY - $TESTQTY WHERE OUTKEY = _$OUTKEY;

    IF(SELECT OUTQTY FROM COMOUT WHERE OUTKEY = _$OUTKEY) = 0 THEN
      DELETE FROM COMOUT
      WHERE OSCRSTKEY = $OSCRSTKEY;
    END IF;

    -- *************************************************************************
    -- 7. 재고 삭제
    -- *************************************************************************

    DELETE FROM COMLOT
      WHERE LOTKEY = $LOTKEY
        AND LOTTP = '02';

-- * ***************************************************************************
WHEN 'PRINT' THEN

  IF $LOTKEYLIST = '' THEN 
    CALL COMERR('발행할 로트를 선택해주세요');
    LEAVE PROC;
  END IF;

--   SELECT _$ITEMTP AS LABELCD;
     
--   IF _$ITEMTP = 'PRODUCT01'  AND (_$IT = '20' OR _$ITEMCG1 = '99') THEN -- 전자 제품
--     CALL DC_LOTPRINT('LIST_RST_EMPRODUCT', $LOTKEYLIST, $WARECDLIST, '', '' );
-- 
--   ELSEIF _$ITEMTP = 'MTR01' THEN
--     CALL DC_LOTPRINT('LIST_MTR01', $LOTKEYLIST, $WARECDLIST, '', '' );
--    
--   ELSEIF _$ITEMTP = 'PRD01' THEN  -- 전자 외 제품
--     CALL DC_LOTPRINT('LIST_PRD01', $LOTKEYLIST, $WARECDLIST, '', '' );
--   
--   END IF;

-- * ***************************************************************************

END CASE;  END