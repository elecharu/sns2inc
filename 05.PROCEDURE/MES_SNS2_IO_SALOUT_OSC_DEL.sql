CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_SALOUT_OSC_DEL(
-- *****************************************************************************
-- Comment: 외주처 판매출고 출하취소 프로시저 (출고구분 31 확정 출하 1건)
-- Create: 2026-10-26 17:02:      TML5000_R02 DEL_SALOUT 에서 분리
-- Modify: 2026-12-10 김영철 예외처리 보강 - 출고구분 31(외주처 판매출고) 출하만 취소(다른 출하번호로 호출하면 재고·SALOUT 만 지워지던 문제), 출하 행 잠금,
--                           재고 복원을 출고 때 차감한 창고 행(COMOUTLOT.WARECD)으로 한정(전에는 LOT 가 있는 모든 창고에 복원), 재고 행이 없으면 차단. 파라미터 변경 없음
-- *****************************************************************************
  IN $SALOUTKEY  VARCHAR(20)      -- 출하번호 (확정 OUTYN = 'Y')
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$OUTKEY   VARCHAR(20);
  DECLARE _$LOCKKEY  VARCHAR(20);
-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************
-- <외주처 판매출고 취소 순서>
-- 1. 확정 출하 확인
-- 2. COMLOT 재고 복원
-- 3. COMOUTLOT / COMOUT 삭제
-- 4. SALOUT / SALOUTLOT 삭제
-- ****************************************************************************

  -- 1. 확정 출하 확인
  IF $SALOUTKEY = '' THEN
    CALL COMERR('출하번호가 없습니다. (IO_SALOUT_OSC_DEL)');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY AND SALOUT.OUTYN = 'Y') THEN
    CALL COMERR('취소할 출하가 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 출하 행을 잠그고(현재 읽기) 다시 확인 (동시 취소 방지)
  SELECT SALOUT.SALOUTKEY INTO _$LOCKKEY FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY AND SALOUT.OUTYN = 'Y' FOR UPDATE;

  SET _$OUTKEY = (SELECT COMOUT.OUTKEY FROM COMOUT
                  WHERE COMOUT.SALOUTKEY = $SALOUTKEY
                    AND COMOUT.OUTTP = '31'
                  LIMIT 1);

  -- 2026-12-10 외주처 판매출고(31) 출하만 취소 (다른 구분의 출하는 재고·출고이력이 맞지 않아 이 프로시저로 취소하지 않음)
  IF _$OUTKEY IS NULL THEN
    CALL COMERR('외주처 판매출고(출고구분 31) 출하가 아니어서 취소할 수 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2026-12-10 복원할 재고 행이 없으면(0 정리 등으로 삭제) 복원이 조용히 건너뛰어 재고가 사라지므로 막음
  IF EXISTS (SELECT 1 FROM COMOUTLOT
              WHERE COMOUTLOT.OUTKEY = _$OUTKEY
                AND NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = COMOUTLOT.LOTKEY AND COMLOT.WARECD = COMOUTLOT.WARECD)) THEN
    CALL COMERR('출고한 창고에 재고 행이 없어 출하취소할 수 없습니다.');
    LEAVE PROC;
  END IF;

  -- 2. 재고 복원 (출고 때 차감한 창고 행으로)
  UPDATE COMOUTLOT
  INNER JOIN COMLOT
    ON COMLOT.LOTKEY = COMOUTLOT.LOTKEY
   AND COMLOT.WARECD = COMOUTLOT.WARECD
  SET COMLOT.LOTQTY = COMLOT.LOTQTY + COMOUTLOT.OUTQTY
    , COMLOT.MTIME = CALLTIME()
    , COMLOT.MEMP = CALLEMP()
    , COMLOT.MPRG = CALLPRG()
  WHERE COMOUTLOT.OUTKEY = _$OUTKEY
  ;

  -- 3. 출고 이력 삭제
  DELETE FROM COMOUTLOT WHERE COMOUTLOT.OUTKEY = _$OUTKEY;
  DELETE FROM COMOUT WHERE COMOUT.OUTKEY = _$OUTKEY;

  -- 4. 출하 삭제
  DELETE FROM SALOUT WHERE SALOUT.SALOUTKEY = $SALOUTKEY;
  DELETE FROM SALOUTLOT WHERE SALOUTLOT.SALOUTKEY = $SALOUTKEY;

-- ****************************************************************************
END IF; END
