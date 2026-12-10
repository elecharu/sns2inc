CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_ETC_OUT_DEL(
-- *****************************************************************************
-- Comment: 기타출고이력 삭제 프로시저
-- Create: 2024-11-21: 이대규
-- Modify: 2026-12-10 김영철 예외처리 보강 - 기타출고 화면(LOT1002_R02)에서 등록한 기타출고만 삭제, 출고·재고 행 잠금(FOR UPDATE), 한 출고에 LOT 여러 건이면 차단,
--                           ERP 에 기타출고 I 를 보낸 건은 삭제 전에 D 송신(ERP 마감 일자면 삭제 불가), 재고 복원 영향 행 수 확인. 파라미터 변경 없음
-- ***************************************************************************** 
 IN $LOTKEYLIST     MEDIUMTEXT,
 IN $OUTKEYLIST      MEDIUMTEXT
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
 DECLARE _$LOTKEY  VARCHAR(100);   
 DECLARE _$OUTKEY   VARCHAR(100);  
 DECLARE _$WARECD  VARCHAR(100);   
 DECLARE _$OUTQTY   DECIMAL(20,8);
 DECLARE _$ITEMID  VARCHAR(100);
 DECLARE _$OUTDATE   VARCHAR(100);    
 DECLARE _$ITEMCG   VARCHAR(100); 
 DECLARE _$SUM_OUTQTY   DECIMAL(20,8);  
 DECLARE _$OUTTP   VARCHAR(100);
 DECLARE _$RPRG    VARCHAR(100);
 DECLARE _$CHKKEY  VARCHAR(100);
-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************
-- <기타입고 이력삭제 순서 > 
-- 1. 기타입고이력 삭제 
-- 1_1. COMLOT 원복
-- 1_2. COMOUTLOT 삭제
-- 1_3. COMOUT 수정 or 삭제
-- ****************************************************************************
  
  IF $LOTKEYLIST = '' THEN
    CALL COMERR('삭제할 이력을 선택하세요.');
    LEAVE PROC;
  END IF;

  WHILE LENGTH($LOTKEYLIST) > 0 DO
    CALL COMSPLIT($LOTKEYLIST, _$LOTKEY);
    CALL COMSPLIT($OUTKEYLIST, _$OUTKEY);
  
    IF _$LOTKEY = '' THEN
      CALL COMERR('로트번호가 없습니다.');
      LEAVE PROC;
    END IF;

    IF _$OUTKEY = '' THEN
      CALL COMERR('출고키가 없습니다.');
      LEAVE PROC;
    END IF;

    -- 2026-12-10 출고 헤더를 잠그고(현재 읽기), 기타출고 화면에서 등록한 기타출고인지 확인 (출하·실사출고·부적합 폐기 등 다른 출고 삭제 방지)
    IF NOT EXISTS (SELECT 1 FROM COMOUT WHERE COMOUT.OUTKEY = _$OUTKEY) THEN
      CALL COMERR(CONCAT('출고이력이 없습니다. 다시 조회하세요.\n', _$OUTKEY));
      LEAVE PROC;
    END IF;

    SELECT COMOUT.OUTTP, IFNULL(COMOUT.RPRG, ''), IFNULL(COMOUT.CHKKEY, '')
      INTO _$OUTTP, _$RPRG, _$CHKKEY
      FROM COMOUT
     WHERE COMOUT.OUTKEY = _$OUTKEY
       FOR UPDATE;

    IF _$OUTTP <> '99' OR _$RPRG <> 'LOT1002_R02' OR _$CHKKEY <> '' THEN
      CALL COMERR(CONCAT('기타출고로 등록한 이력만 삭제할 수 있습니다.\n', _$OUTKEY));
      LEAVE PROC;
    END IF;

    IF (SELECT COUNT(*) FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY) > 1 THEN
      CALL COMERR(CONCAT('한 출고에 LOT 가 여러 건이라 삭제할 수 없습니다. 관리자에게 문의하세요.\n', _$OUTKEY));
      LEAVE PROC;
    END IF;

    SET _$WARECD = IFNULL((SELECT COMOUT.WARECD FROM COMOUT INNER JOIN COMOUTLOT ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY
                                                            WHERE COMOUT.OUTKEY = _$OUTKEY AND COMOUTLOT.LOTKEY = _$LOTKEY), '');
    SET _$OUTQTY  = IFNULL((SELECT OUTQTY FROM COMOUTLOT WHERE OUTKEY = _$OUTKEY AND LOTKEY = _$LOTKEY), 0);
    SET _$ITEMID = IFNULL((SELECT COMOUT.ITEMID FROM COMOUT INNER JOIN COMOUTLOT ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY 
                                                            WHERE COMOUT.OUTKEY = _$OUTKEY AND COMOUTLOT.LOTKEY = _$LOTKEY), '');
    SET _$ITEMCG = IFNULL((SELECT ITEMCG FROM MSTITEM WHERE ITEMID = _$ITEMID), '');
    SET _$OUTDATE = IFNULL((SELECT OUTDATE FROM COMOUT WHERE OUTKEY = _$OUTKEY), '');

    IF _$WARECD = '' THEN
      CALL COMERR('출고창고가 없습니다.');
      LEAVE PROC;
    END IF;

    IF _$ITEMID = '' THEN
      CALL COMERR('품목코드가 없습니다.');
      LEAVE PROC;
    END IF;

    IF NOT EXISTS (SELECT LOTKEY FROM COMLOT WHERE WARECD = _$WARECD AND LOTKEY = _$LOTKEY) THEN
      CALL COMERR(CONCAT('창고에 로트가 없습니다.\n', GPCD('WARECD', _$WARECD), '\n', _$LOTKEY));
      LEAVE PROC;
    END IF;

    -- 2026-12-10 재고 행 잠금
    SELECT COMLOT.LOTKEY INTO _$LOTKEY FROM COMLOT WHERE COMLOT.WARECD = _$WARECD AND COMLOT.LOTKEY = _$LOTKEY FOR UPDATE;

    -- 2026-12-10 ERP D 송신 : 등록 때 ERP 로 I 를 보낸 건만, 이력을 지우기 전에 (ERP 마감 일자면 여기서 막힘)
    IF EXISTS (SELECT 1 FROM IF_MES_SNS_FAC2.FAC2_ERP_IF_ETC WHERE FLAG = 'OUT' AND (MESKEY = _$OUTKEY OR (MESKEY = '' AND ETCNO = CONCAT('2MES', _$OUTKEY))) AND IF_TYPE = 'I') THEN
      CALL IO_ERP_INTERFACE('ETC_OUT', _$OUTKEY, 'D');

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;
    END IF;

-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------   
-- 1-1. COMLOT 원복
    UPDATE COMLOT 
    SET LOTQTY = LOTQTY + _$OUTQTY
      , MTIME  = CALLTIME()
      , MEMP   = CALLEMP()
      , MPRG   = CALLPRG()
    WHERE WARECD = _$WARECD 
      AND LOTKEY = _$LOTKEY;

    IF ROW_COUNT() = 0 THEN
      CALL COMERR(CONCAT('재고 복원에 실패했습니다.\n', GPCD('WARECD', _$WARECD), '\n', _$LOTKEY));
      LEAVE PROC;
    END IF;
-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------   
-- 1-2. COMOUTLOT 삭제
    DELETE FROM COMOUTLOT WHERE OUTKEY = _$OUTKEY AND LOTKEY = _$LOTKEY;

-- ------------------------------------------------------------------------------------------------------------------------------------------------------------------   
-- 1-3. COMOUT 수정 or 삭제

    DELETE FROM COMOUT WHERE OUTKEY = _$OUTKEY;

  END WHILE;

-- ****************************************************************************
END IF; END