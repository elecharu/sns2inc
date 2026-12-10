CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_ETC_IN_DEL(
-- *****************************************************************************
-- Comment: 기타입고이력 삭제 프로시저
-- Create: 2024-11-21: 이대규
-- Modify: 2026-12-10 김영철 예외처리 보강 - 기타입고 화면(LOT1002_R01)에서 등록한 기타입고만 삭제, 입고·재고 행 잠금(FOR UPDATE), 한 입고에 LOT 여러 건이면 차단,
--                           ERP 에 기타입고 I 를 보낸 건은 삭제 전에 D 송신(ERP 마감 일자면 삭제 불가), 재고 원복 영향 행 수 확인. 파라미터 변경 없음
-- Modify: 2026-12-10 김영철 재고 원복 시 최초수량(CRTQTY)도 같이 차감 (기타입고가 기존 재고에 CRTQTY 를 가산하도록 바뀜). 예전 입고분처럼 CRTQTY 가 덜 가산된 로트는 현재고 아래로 내려가지 않게 보정
-- ***************************************************************************** 
 IN $LOTKEYLIST     MEDIUMTEXT,
 IN $INKEYLIST      MEDIUMTEXT
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
 DECLARE _$LOTKEY  VARCHAR(100);   
 DECLARE _$INKEY   VARCHAR(100);  
 DECLARE _$WARECD  VARCHAR(100);   
 DECLARE _$WARENM  VARCHAR(1000);   
 DECLARE _$INQTY   DECIMAL(20,8);
 DECLARE _$ITEMID  VARCHAR(100);
 DECLARE _$INDATE   VARCHAR(100);    
 DECLARE _$ITEMCG   VARCHAR(100); 
 DECLARE _$SUM_INQTY   DECIMAL(20,8);  
 DECLARE _$INTP    VARCHAR(100);
 DECLARE _$RPRG    VARCHAR(100);
 DECLARE _$CHKKEY  VARCHAR(100);
 DECLARE _$LOTQTY  DECIMAL(20,8);
-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************
-- <기타입고 이력삭제 순서 > 
-- 1. 기타입고이력 삭제 
-- 1_1. COMLOT 원복
-- 1_2. COMINLOT 삭제
-- 1_3. COMIN 수정 or 삭제
-- ****************************************************************************

  IF $LOTKEYLIST = '' THEN
    CALL COMERR('삭제할 이력을 선택하세요.');
    LEAVE PROC;
  END IF;

  WHILE LENGTH($LOTKEYLIST) > 0 DO
    CALL COMSPLIT($LOTKEYLIST, _$LOTKEY);
    CALL COMSPLIT($INKEYLIST, _$INKEY);
  
    IF _$LOTKEY = '' THEN
      CALL COMERR('로트번호가 없습니다.');
      LEAVE PROC;
    END IF;

    IF _$INKEY = '' THEN
      CALL COMERR('입고키가 없습니다.');
      LEAVE PROC;
    END IF;

    -- 2026-12-10 입고 헤더를 잠그고(현재 읽기), 기타입고 화면에서 등록한 기타입고인지 확인 (생산입고·실사입고 등 다른 입고 삭제 방지)
    IF NOT EXISTS (SELECT 1 FROM COMIN WHERE COMIN.INKEY = _$INKEY) THEN
      CALL COMERR(CONCAT('입고이력이 없습니다. 다시 조회하세요.\n', _$INKEY));
      LEAVE PROC;
    END IF;

    SELECT COMIN.INTP, IFNULL(COMIN.RPRG, ''), IFNULL(COMIN.CHKKEY, '')
      INTO _$INTP, _$RPRG, _$CHKKEY
      FROM COMIN
     WHERE COMIN.INKEY = _$INKEY
       FOR UPDATE;

    IF _$INTP <> '99' OR _$RPRG <> 'LOT1002_R01' OR _$CHKKEY <> '' THEN
      CALL COMERR(CONCAT('기타입고로 등록한 이력만 삭제할 수 있습니다.\n', _$INKEY));
      LEAVE PROC;
    END IF;

    IF (SELECT COUNT(*) FROM COMINLOT WHERE COMINLOT.INKEY = _$INKEY) > 1 THEN
      CALL COMERR(CONCAT('한 입고에 LOT 가 여러 건이라 삭제할 수 없습니다. 관리자에게 문의하세요.\n', _$INKEY));
      LEAVE PROC;
    END IF;

    SET _$WARECD = IFNULL((SELECT COMIN.WARECD FROM COMIN INNER JOIN COMINLOT ON COMIN.INKEY = COMINLOT.INKEY 
                                                          WHERE COMIN.INKEY = _$INKEY AND COMINLOT.LOTKEY = _$LOTKEY), '');
   
    SET _$INQTY  = IFNULL((SELECT INQTY FROM COMINLOT WHERE INKEY = _$INKEY AND LOTKEY = _$LOTKEY), 0);
    SET _$ITEMID = IFNULL((SELECT COMIN.ITEMID FROM COMIN INNER JOIN COMINLOT ON COMIN.INKEY = COMINLOT.INKEY 
                                                          WHERE COMIN.INKEY = _$INKEY AND COMINLOT.LOTKEY = _$LOTKEY), '');
    SET _$ITEMCG = IFNULL((SELECT ITEMCG FROM MSTITEM WHERE ITEMID = _$ITEMID), '');
    SET _$INDATE = IFNULL((SELECT INDATE FROM COMIN WHERE INKEY = _$INKEY), '');

    SET _$WARENM  = IFNULL((SELECT WARENM FROM MSTWARE WHERE WARECD = _$WARECD), '');

    IF _$WARECD = '' THEN
      CALL COMERR('입고창고가 없습니다.');
      LEAVE PROC;
    END IF;

    IF _$ITEMID = '' THEN
      CALL COMERR('품목ID가 없습니다.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT LOTKEY FROM COMLOT WHERE WARECD = _$WARECD AND LOTKEY = _$LOTKEY) THEN
      CALL COMERR(CONCAT('창고에 로트가 없습니다.\n', _$WARENM, '\n', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 2026-12-10 재고 행 잠금 후 재고 확인 (입고 이후 다른 출고·이동으로 수량이 줄었으면 삭제 불가)
    SELECT COMLOT.LOTQTY INTO _$LOTQTY FROM COMLOT WHERE COMLOT.WARECD = _$WARECD AND COMLOT.LOTKEY = _$LOTKEY FOR UPDATE;

    IF _$LOTQTY < _$INQTY  THEN
      CALL COMERR(CONCAT('재고수량이 부족합니다.\n', _$WARENM, '\n', _$LOTKEY));
      LEAVE PROC;
    END IF;    

    -- 2026-12-10 ERP D 송신 : 등록 때 ERP 로 I 를 보낸 건만, 이력을 지우기 전에 (ERP 마감 일자면 여기서 막힘)
    IF EXISTS (SELECT 1 FROM IF_MES_SNS_FAC2.FAC2_ERP_IF_ETC WHERE FLAG = 'IN' AND (MESKEY = _$INKEY OR (MESKEY = '' AND ETCNO = CONCAT('2MES', _$INKEY))) AND IF_TYPE = 'I') THEN
      CALL IO_ERP_INTERFACE('ETC_IN', _$INKEY, 'D');

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;
    END IF;

-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------   
-- 1-1. COMLOT 원복
    UPDATE COMLOT 
    SET CRTQTY = GREATEST(CRTQTY - _$INQTY, LOTQTY - _$INQTY)   -- 2026-12-10 (아래 LOTQTY 차감보다 먼저 계산해야 차감 전 현재고 기준)
      , LOTQTY = LOTQTY - _$INQTY
      , MTIME  = CALLTIME()
      , MEMP   = CALLEMP()
      , MPRG   = CALLPRG()
    WHERE WARECD = _$WARECD 
      AND LOTKEY = _$LOTKEY;

    IF ROW_COUNT() = 0 THEN
      CALL COMERR(CONCAT('재고 원복에 실패했습니다.\n', _$WARENM, '\n', _$LOTKEY));
      LEAVE PROC;
    END IF;

    IF (SELECT LOTQTY FROM COMLOT WHERE WARECD = _$WARECD AND LOTKEY = _$LOTKEY) = 0 THEN
      DELETE FROM COMLOT WHERE LOTKEY = _$LOTKEY AND WARECD = _$WARECD;
    END IF;
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------   
-- 1-2. COMINLOT 삭제
    DELETE FROM COMINLOT WHERE INKEY = _$INKEY AND LOTKEY = _$LOTKEY;

-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------   
-- 1-3. COMIN 삭제
    DELETE FROM COMIN WHERE INKEY = _$INKEY;
  END WHILE;

-- ****************************************************************************
END IF; END