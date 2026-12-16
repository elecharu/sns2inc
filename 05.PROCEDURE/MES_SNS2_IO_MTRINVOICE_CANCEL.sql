CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_MTRINVOICE_CANCEL(
-- *****************************************************************************
-- Comment: 거래명세서 입고 취소 (외주입고 TML1020_R01 [입고취소] 탭) - 거래명세서 단위
--          입고이력(MTRIN) 별로 IO_MTRINVOICE_DEL 을 부르고, 무상사급 납품(03) 은 먼저 외주처 재고 차감·출고이력(구분 82)을 되돌림
--          거래명세서는 남기고 입고대기 상태로 돌아감
--          무상사급 납품(03) : ERP 로는 WORK_21 I 를 D 로 다시 송신. 시편수량은 IO_MOVELOT_TEST_DEL 로 시편창고에서 되돌림 (시편을 이미 썼으면 취소 불가)
-- Create: 2026-11-12
-- Modify: 2026-11-23: 시편수량이 있는 입고도 취소 가능
-- Modify: 2026-11-27 김영철 무상사급 납품(03) 입고 취소 시 ERP 전송 여부와 상관없이 취소 가능, WORK_21 D 송신 (기존: 미전송 행 삭제, 전송된 입고는 취소 불가)
-- Modify: 2026-12-10 김영철 같은 거래명세서를 동시에 취소하지 못하게 헤더 행 잠금, 무상사급(03) 외주처 재고 복원 대상 행이 없으면 막음 (조용히 건너뛰어 재고가 사라지는 것 방지)
-- Modify: 2026-12-15 김영철 세션변수 @ERP_WORK_LOTKEY 초기화 (남은 값 때문에 입고취소 ERP 송신이 일부 LOT 만 가지 않게)
-- Modify: 2026-12-15 김영철 외주입고 취소 시 입고 LOT 의 ERP 매입 마감(PPJ) 확인 추가
-- Modify: 2026-12-16 김영철 ERP 마감 테이블(MSTMAGAM_PRD) 법인 컬럼명 BDVCD → COMPANYCD 변경 반영. 마감 조회 값도 사업장코드 '71' 이 아니라 2공장이 속한 법인코드 '60' 으로 수정 (MSTMAGAM_PRD 는 법인 단위 마감)
-- *****************************************************************************
  IN $INVOICEKEY      VARCHAR(50)
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  DECLARE _$TP        VARCHAR(20);
  DECLARE _$MAGAMDT   VARCHAR(10);
  DECLARE _$MTRINKEY  VARCHAR(20);
  DECLARE _$LIST     MEDIUMTEXT;
  DECLARE _$LOCKKEY  VARCHAR(50);

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  -- 2026-12-10 같은 거래명세서를 동시에 취소하지 않도록 헤더 행을 잠그고 처리
  IF NOT EXISTS (SELECT 1 FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY) THEN
    CALL COMERR('거래명세서가 없습니다.');
    LEAVE PROC;
  END IF;

  SELECT INVOICEKEY INTO _$LOCKKEY FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY FOR UPDATE;

  IF NOT EXISTS (SELECT 1 FROM MTRIN WHERE INVOICEKEY = $INVOICEKEY) THEN
    CALL COMERR('입고이력이 없는 거래명세서입니다.');
    LEAVE PROC;
  END IF;

  SET _$TP = IFNULL((SELECT INVOICETP FROM MTRCUST_INVOICE_HEADER WHERE INVOICEKEY = $INVOICEKEY), '');

  IF _$TP = '03' THEN

    -- ERP 마감 / 전송 확인
    SET _$MAGAMDT = (SELECT MIN(MTRIN.INDATE) FROM MTRIN WHERE MTRIN.INVOICEKEY = $INVOICEKEY);

    IF EXISTS (SELECT 1 FROM MSTMAGAM_PRD WHERE MSTMAGAM_PRD.COMPANYCD = '60' AND MSTMAGAM_PRD.EDT = _$MAGAMDT) THEN
      CALL COMERR(CONCAT('ERP에서 마감된 일자 입니다. (', _$MAGAMDT, ')'));
      LEAVE PROC;
    END IF;

    -- 2026-12-15 입고한 LOT 가 ERP 에서 매입 마감(PPJ)되었으면 취소 불가
    IF EXISTS (SELECT 1
                 FROM MTRIN
                INNER JOIN MTRINLOT ON MTRINLOT.MTRINKEY = MTRIN.MTRINKEY
                INNER JOIN MSTMAGAM_MON ON MSTMAGAM_MON.LOTEKEY = MTRINLOT.LOTKEY
                                       AND MSTMAGAM_MON.MAGAMTP = 'PPJ'
                WHERE MTRIN.INVOICEKEY = $INVOICEKEY) THEN
      CALL COMERR('ERP에서 매입 마감된 외주입고 LOT 가 있어 입고 취소할 수 없습니다.');
      LEAVE PROC;
    END IF;

    -- 입고창고 재고를 이미 썼으면 취소 불가 (IO_MTRINVOICE_DEL 과 같은 기준을, 외주 재고를 건드리기 전에 확인)
    --   (시편수량은 입고창고에서 시편창고로 옮겨져 있으므로 그만큼은 사용한 것으로 보지 않음)
    IF EXISTS (SELECT 1 FROM COMLOT
                INNER JOIN MTRIN ON MTRIN.MTRINKEY = COMLOT.MTRINKEY
                LEFT JOIN MTRCUST_INVOICE_DETAIL AS D ON D.INVOICEKEY = MTRIN.INVOICEKEY AND D.LOTKEY = COMLOT.LOTKEY
                WHERE MTRIN.INVOICEKEY = $INVOICEKEY AND COMLOT.LOTQTY + IFNULL(D.TESTQTY, 0) <> COMLOT.CRTQTY) THEN
      CALL COMERR('이미 사용된 재고가 있어 입고 취소할 수 없습니다.');
      LEAVE PROC;
    END IF;

    -- 시편창고로 옮긴 시편수량 되돌림 (시편을 이미 썼으면 여기서 오류, 아무것도 바뀌지 않음)
    CALL IO_MOVELOT_TEST_DEL($INVOICEKEY);

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    -- 외주처 재고 복원 (입고 때 차감한 출고이력 구분 82)
    --   2026-12-10 복원할 외주처 재고 행이 없으면 UPDATE 가 조용히 건너뛰고 이력만 지워져 재고가 사라지므로 먼저 막는다
    IF EXISTS (SELECT 1
                 FROM COMOUTLOT
                INNER JOIN COMOUT ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY
                WHERE COMOUT.INVOICEKEY = $INVOICEKEY
                  AND COMOUT.OUTTP = '82'
                  AND NOT EXISTS (SELECT 1 FROM COMLOT WHERE COMLOT.LOTKEY = COMOUTLOT.LOTKEY AND COMLOT.WARECD = COMOUTLOT.WARECD)) THEN
      CALL COMERR('외주처 재고 행이 없어 입고 취소할 수 없습니다.');
      LEAVE PROC;
    END IF;

    UPDATE COMLOT
     INNER JOIN COMOUTLOT ON COMOUTLOT.LOTKEY = COMLOT.LOTKEY AND COMOUTLOT.WARECD = COMLOT.WARECD
     INNER JOIN COMOUT ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY
       SET COMLOT.LOTQTY = COMLOT.LOTQTY + COMOUTLOT.OUTQTY,
           COMLOT.MTIME  = CALLTIME(),
           COMLOT.MEMP   = CALLEMP(),
           COMLOT.MPRG   = CALLPRG()
     WHERE COMOUT.INVOICEKEY = $INVOICEKEY
       AND COMOUT.OUTTP = '82';

    DELETE COMOUTLOT FROM COMOUTLOT
     INNER JOIN COMOUT ON COMOUT.OUTKEY = COMOUTLOT.OUTKEY
     WHERE COMOUT.INVOICEKEY = $INVOICEKEY AND COMOUT.OUTTP = '82';

    DELETE FROM COMOUT WHERE INVOICEKEY = $INVOICEKEY AND OUTTP = '82';

    -- ERP 인터페이스 (외주입고 WORK_21 취소 : 송신한 I 를 D 로 다시 송신)
    SET @ERP_WORK_LOTKEY = '';   -- 2026-12-15 LOT 단위 삭제에서 남은 세션변수가 있으면 일부 LOT 만 송신되므로 초기화
    CALL IO_ERP_INTERFACE('WORK_DEL_INV', $INVOICEKEY, 'D');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;
  END IF;

  -- 입고이력 별 취소 (입고창고 재고·입고이력 삭제, 유상사급 01 은 ERP DLV 취소 포함)
  SET _$LIST = IFNULL((SELECT GROUP_CONCAT(MTRINKEY ORDER BY MTRINKEY SEPARATOR '»') FROM MTRIN WHERE INVOICEKEY = $INVOICEKEY), '');

  WHILE LENGTH(IFNULL(_$LIST, '')) > 0 DO
    CALL COMSPLIT(_$LIST, _$MTRINKEY);

    IF IFNULL(_$MTRINKEY, '') <> '' THEN
      CALL IO_MTRINVOICE_DEL(_$MTRINKEY);

      IF IFNULL(@ERRMSG, '') <> '' THEN
        LEAVE PROC;
      END IF;
    END IF;
  END WHILE;

-- ****************************************************************************
END IF; END
