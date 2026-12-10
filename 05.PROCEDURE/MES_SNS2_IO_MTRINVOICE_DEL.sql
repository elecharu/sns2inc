CREATE DEFINER=`root`@`%` PROCEDURE `IO_MTRINVOICE_DEL`(
-- *****************************************************************************
-- Comment: 거래명세서 입고 취소
-- Create: 2026-10-08 : 김영철
-- Modify: 2026-11-11 : 입고 취소 시 ERP 인터페이스(DLV, D) 송신 추가
-- Modify: 2026-12-10 김영철 사용 판정 보강 - 입고 LOT 재고 행이 없거나, 입고 이후 그 LOT 의 출고·입고(이동 등) 이력이 있으면 취소 불가 (수량을 되채워 LOTQTY=CRTQTY 로 보이는 경우 포함). 같은 입고를 동시에 취소하지 못하게 입고 행 잠금
-- *****************************************************************************
  IN $MTRINKEY        VARCHAR(20)
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  DECLARE _$LOCKKEY VARCHAR(20);

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  -- 1. 입력값 검증
  IF IFNULL($MTRINKEY, '') = '' THEN
    CALL COMERR('입고번호가 없습니다.');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM MTRIN WHERE MTRINKEY = $MTRINKEY) THEN
    CALL COMERR('존재하지 않는 입고이력입니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 같은 입고를 동시에 취소(더블클릭 등)하면 둘 다 통과하므로 입고 행을 잠가 순서대로 처리
  SELECT MTRINKEY INTO _$LOCKKEY FROM MTRIN WHERE MTRINKEY = $MTRINKEY FOR UPDATE;

  -- 2. 이미 사용된 재고가 있으면 취소 불가
  IF EXISTS (SELECT 1
               FROM COMLOT
              WHERE MTRINKEY = $MTRINKEY
                AND LOTQTY <> CRTQTY) THEN
    CALL COMERR('이미 사용된 재고가 있어 입고 취소할 수 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 입고한 LOT 의 재고 행이 없으면(모두 쓰고 정리되었거나 삭제됨) 위 비교가 비어 통과하므로 따로 막는다
  IF EXISTS (SELECT 1
               FROM MTRINLOT
              WHERE MTRINLOT.MTRINKEY = $MTRINKEY
                AND NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = MTRINLOT.LOTKEY AND COMLOT.MTRINKEY = $MTRINKEY)) THEN
    CALL COMERR('입고한 LOT 의 재고가 없어 입고 취소할 수 없습니다. (이미 사용되었거나 삭제됨)');
    LEAVE PROC;
  END IF;

  -- 입고 이후 그 LOT 를 출고·이동했거나 다른 입고가 더해진 이력이 있으면 수량이 맞아 보여도 취소 불가
  IF EXISTS (SELECT 1
               FROM COMLOT
              INNER JOIN COMOUTLOT ON COMOUTLOT.LOTKEY = COMLOT.LOTKEY AND COMOUTLOT.WARECD = COMLOT.WARECD
              WHERE COMLOT.MTRINKEY = $MTRINKEY)
     OR EXISTS (SELECT 1
                  FROM COMLOT
                 INNER JOIN COMINLOT ON COMINLOT.LOTKEY = COMLOT.LOTKEY AND COMINLOT.WARECD = COMLOT.WARECD
                 WHERE COMLOT.MTRINKEY = $MTRINKEY
                   AND COMINLOT.INKEY NOT IN (SELECT COMIN.INKEY FROM COMIN WHERE COMIN.MTRINKEY = $MTRINKEY)) THEN
    CALL COMERR('입고 이후 출고·이동 이력이 있는 재고가 있어 입고 취소할 수 없습니다.');
    LEAVE PROC;
  END IF;

  -- ERP 인터페이스 (외주처 원자재 납품 취소) : 입고이력 삭제 전에 송신
  CALL IO_ERP_INTERFACE('DLV', $MTRINKEY, 'D');

  IF IFNULL(@ERRMSG, '') <> '' THEN
    LEAVE PROC;
  END IF;

  -- *******************
  -- 1. 재고 삭제
  -- 2. 입고상세이력 삭제
  -- 3. 입고이력 삭제
  -- 4. 재고상세이력 삭제
  -- 5. 재고이력 삭제
  -- *******************

  -- 재고 삭제
  DELETE COMLOT
    FROM COMLOT
    INNER JOIN COMINLOT
       ON COMLOT.LOTKEY  = COMINLOT.LOTKEY
      AND COMLOT.WARECD  = COMINLOT.WARECD
    INNER JOIN COMIN
       ON COMINLOT.INKEY = COMIN.INKEY
    WHERE COMIN.MTRINKEY = $MTRINKEY;

  -- 재고상세이력 삭제
  DELETE COMINLOT
    FROM COMINLOT
    INNER JOIN COMIN ON COMINLOT.INKEY = COMIN.INKEY
    WHERE COMIN.MTRINKEY = $MTRINKEY;

  -- 재고이력 삭제
  DELETE FROM COMIN
    WHERE MTRINKEY = $MTRINKEY;

  -- 입고상세이력 삭제
  DELETE FROM MTRINLOT
    WHERE MTRINKEY = $MTRINKEY;

  -- 입고이력 삭제
  DELETE FROM MTRIN
    WHERE MTRINKEY = $MTRINKEY;

 -- ****************************************************************************
END IF; END