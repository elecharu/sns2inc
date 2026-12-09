CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.IO_ETC_OUT_WARE(
-- *****************************************************************************
-- Comment: 기타 출고 프로시저 (창고 지정) - IO_ETC_OUT 은 LOT 번호만으로 창고를 찾아 같은 LOT 가 여러 창고에 있으면 못 쓰므로
--          창고를 직접 받는다. 부적합 판정 불량폐기(TQM2001_R01·S01) 에서 폐기창고(04U001_N) 기타출고에 씀
--          IO_ETC_OUT 과 같은 이력(COMOUTLOT·COMOUT)·ERP 인터페이스(ETC_OUT I) 를 만들되 LOT 생성량(CRTQTY·CRTTIME)은 건드리지 않는다
--          (이동으로 들어온 LOT 의 이동 삭제가 CRTQTY 로 새로 만든 LOT 를 판단하기 때문)
--          마지막으로 만든 출고번호를 @ETCOUTKEY 로 남김
-- Create: 2026-12-02 김영철
-- *****************************************************************************
 IN $ITEMID         VARCHAR(50),
 IN $OUTDATE        VARCHAR(10),
 IN $ETCTP          VARCHAR(20),   -- 출고구분 (공통코드 ETCTP, 불량폐기 LE200901)
 IN $EMPCD          VARCHAR(20),
 IN $REMARK         VARCHAR(100),
 IN $WARECD         VARCHAR(20),   -- 출고창고
 IN $LOTKEYLIST     MEDIUMTEXT,
 IN $OUTQTYLIST     MEDIUMTEXT
-- *****************************************************************************
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

 DECLARE _$LOTKEY   VARCHAR(100);
 DECLARE _$OUTQTY   DECIMAL(20, 8);
 DECLARE _$LOTQTY   DECIMAL(20, 8);
 DECLARE _$OUTKEY   VARCHAR(100);

-- ****************************************************************************
IF IFNULL(@ERRMSG, '') = '' THEN
-- ****************************************************************************

  SET @ETCOUTKEY = '';

  IF IFNULL($ITEMID, '') = '' THEN
    CALL COMERR('품목ID가 없습니다. (IO_ETC_OUT_WARE)');
    LEAVE PROC;
  END IF;

  IF IFNULL($OUTDATE, '') = '' THEN
    CALL COMERR('출고일자가 없습니다. (IO_ETC_OUT_WARE)');
    LEAVE PROC;
  END IF;

  IF IFNULL($ETCTP, '') = '' THEN
    CALL COMERR('출고구분이 없습니다. (IO_ETC_OUT_WARE)');
    LEAVE PROC;
  END IF;

  IF IFNULL($WARECD, '') = '' THEN
    CALL COMERR('출고창고가 없습니다. (IO_ETC_OUT_WARE)');
    LEAVE PROC;
  END IF;

  IF NOT EXISTS (SELECT EMPCD FROM MSTEMP WHERE EMPCD = $EMPCD) THEN
    CALL COMERR('존재하지 않는 사원입니다. (IO_ETC_OUT_WARE)');
    LEAVE PROC;
  END IF;

  IF IFNULL($REMARK, '') = '' THEN
    CALL COMERR('사유가 없습니다. (IO_ETC_OUT_WARE)');
    LEAVE PROC;
  END IF;

  IF IFNULL($LOTKEYLIST, '') = '' OR IFNULL($OUTQTYLIST, '') = '' THEN
    CALL COMERR('로트·출고수량 목록이 없습니다. (IO_ETC_OUT_WARE)');
    LEAVE PROC;
  END IF;

  WHILE LENGTH($LOTKEYLIST) > 0 DO

    CALL COMSPLIT($LOTKEYLIST, _$LOTKEY);
    CALL COMSPLIT($OUTQTYLIST, _$OUTQTY);

    IF IFNULL(_$OUTQTY, 0) <= 0 THEN
      CALL COMERR('출고수량을 확인바랍니다. (IO_ETC_OUT_WARE)');
      LEAVE PROC;
    END IF;

    SET _$LOTQTY = NULL;
    SET _$LOTQTY = (SELECT COMLOT.LOTQTY FROM COMLOT WHERE COMLOT.LOTKEY = _$LOTKEY AND COMLOT.WARECD = $WARECD);

    IF _$LOTQTY IS NULL OR _$LOTQTY < _$OUTQTY THEN
      CALL COMERR(CONCAT('출고창고 재고가 출고수량보다 적습니다. (IO_ETC_OUT_WARE)'
                        , '\n- 창고: ', IFNULL((SELECT MSTWARE.WARENM FROM MSTWARE WHERE MSTWARE.WARECD = $WARECD), $WARECD)
                        , '\n- 로트번호: ', _$LOTKEY
                        , '\n- 재고량: ', FORMAT(IFNULL(_$LOTQTY, 0), 0)
                        , '\n- 출고수량: ', FORMAT(_$OUTQTY, 0)));
      LEAVE PROC;
    END IF;

    SET _$OUTKEY = GETKEY('OUTKEY');

    INSERT INTO COMOUTLOT
      (OUTKEY, LOTKEY, WARECD, OUTTP, ETCTP, OUTDATE, OUTQTY, ITEMID, OLDQTY, RTIME, REMP, RPRG)
      VALUES
      (_$OUTKEY, _$LOTKEY, $WARECD, '99', $ETCTP, $OUTDATE, _$OUTQTY, $ITEMID, _$LOTQTY, CALLTIME(), CALLEMP(), CALLPRG());   -- OUTTP 99 고정 (기타출고)

    INSERT INTO COMOUT
      (OUTKEY, WARECD, OUTTP, ETCTP, OUTDATE,
       OUTQTY, ITEMID, EMPCD, REMARK,
       RTIME, REMP, RPRG)
      VALUES
      (_$OUTKEY, $WARECD, '99', $ETCTP, $OUTDATE,
       _$OUTQTY, $ITEMID, $EMPCD, $REMARK,
       CALLTIME(), CALLEMP(), CALLPRG());

    UPDATE COMLOT
      SET COMLOT.LOTQTY = COMLOT.LOTQTY - _$OUTQTY,
          COMLOT.MTIME = CALLTIME(),
          COMLOT.MEMP = CALLEMP(),
          COMLOT.MPRG = CALLPRG()
      WHERE COMLOT.LOTKEY = _$LOTKEY
        AND COMLOT.WARECD = $WARECD;

    -- ERP 인터페이스 (기타출고 : I, LOT 별 출고번호 OUTKEY)
    CALL IO_ERP_INTERFACE('ETC_OUT', _$OUTKEY, 'I');

    IF IFNULL(@ERRMSG, '') <> '' THEN
      LEAVE PROC;
    END IF;

    SET @ETCOUTKEY = _$OUTKEY;

  END WHILE;

-- ****************************************************************************
END IF; END
