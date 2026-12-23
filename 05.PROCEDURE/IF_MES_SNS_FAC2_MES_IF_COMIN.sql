CREATE DEFINER = 'root'@'%'
PROCEDURE IF_MES_SNS_FAC2.MES_IF_COMIN(
-- *****************************************************************************
-- Comment: 사업장이동정보 수신 (ERP FAC2_MES_LEM → 2공장 MES_SNS2 재고)
--          1공장 IF_MES_SNS.MES_IF_COMIN 과 같은 구조. 1공장 → 2공장 사업장이동(입고구분 INTP 03)
--          I : 입고창고에 같은 LOT 재고가 있으면 수량만 더하고, 없으면 새 재고를 만듦 (분할 안 함)
--          D : 이동입고 취소 (더한 수량을 빼고 이력 삭제)
-- Create: 2026-11-23
-- Modify:
-- *****************************************************************************
  IN $IF_KEY_LIST MEDIUMTEXT,
  IN $IF_TYPE_LIST MEDIUMTEXT,
  IN $OUT_FAC_LIST MEDIUMTEXT, -- 출고공장
  IN $IN_FAC_LIST MEDIUMTEXT, -- 입고공장
  IN $MOV_NO_LIST MEDIUMTEXT, -- 이동번호
  IN $MOV_SQ_LIST MEDIUMTEXT, -- 이동순번
  IN $OUT_DT_LIST MEDIUMTEXT, -- 이동일자
  IN $OUT_WH_LIST MEDIUMTEXT, -- 출고창고
  IN $IN_WH_LIST MEDIUMTEXT, -- 입고창고
  IN $ITM_ID_LIST MEDIUMTEXT, -- 품목ID
  IN $HEAT_NO_LIST MEDIUMTEXT, -- HEAT번호
  IN $PRC_CD_LIST MEDIUMTEXT, -- 공정코드
  IN $MNG_NO_LIST MEDIUMTEXT, -- LOTNO
  IN $UM_BC_LIST MEDIUMTEXT, -- 단위코드
  IN $MOV_QTY_LIST MEDIUMTEXT, -- 이동수량
  IN $EMP_NO_LIST MEDIUMTEXT -- 등록자ID
  )
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

  -- COMSPLIT 수신은 전부 VARCHAR
  DECLARE _$IFKEY     VARCHAR(50);
  DECLARE _$FIRSTKEY  INT DEFAULT 0;
  DECLARE _$IF_TYPE   VARCHAR(1);
  DECLARE _$OUT_FAC   VARCHAR(100);
  DECLARE _$IN_FAC    VARCHAR(100);
  DECLARE _$MOV_NO    VARCHAR(100);
  DECLARE _$MOV_SQ    VARCHAR(100);
  DECLARE _$OUT_DT    VARCHAR(100);
  DECLARE _$OUT_WH    VARCHAR(100);
  DECLARE _$IN_WH     VARCHAR(100);
  DECLARE _$ITM_ID    VARCHAR(100);
  DECLARE _$HEAT_NO   VARCHAR(100);
  DECLARE _$PRC_CD    VARCHAR(250);
  DECLARE _$MNG_NO    VARCHAR(250);
  DECLARE _$UM_BC     VARCHAR(250);
  DECLARE _$MOV_QTY   VARCHAR(250);
  DECLARE _$EMP_NO    VARCHAR(1000);

  DECLARE _$INKEY     VARCHAR(20);
  DECLARE _$GROUPKEY  VARCHAR(100);
  DECLARE _$WARECD    VARCHAR(20);
  DECLARE _$QTY       DECIMAL(20, 8);
  DECLARE _$LOTQTY    DECIMAL(20, 8);

-- *****************************************************************************
DECLARE CONTINUE HANDLER FOR SQLEXCEPTION

  BEGIN

  GET DIAGNOSTICS CONDITION 1 @sqlstate = RETURNED_SQLSTATE, @errno = MYSQL_ERRNO, @text = MESSAGE_TEXT;
  SET @full_error = CONCAT("ERROR ", @errno, " (", @sqlstate, "): ", @text);

  INSERT INTO IF_ERR_LOG (
    IFKEY, IFGB, IFNAME, IF_TYPE, READTIME, ERRMSG
    ) VALUES (
    CONVERT(_$IFKEY, SIGNED), 'ERP', 'MES_IF_COMIN_HIST', _$IF_TYPE, GETTIME(), @full_error
    );

  COMMIT;

  END;

-- ****************************************************************************

  WHILE LENGTH($OUT_FAC_LIST) > 0 DO
    CALL COMSPLIT($IF_KEY_LIST, _$IFKEY);
    CALL COMSPLIT($IF_TYPE_LIST, _$IF_TYPE);
    CALL COMSPLIT($OUT_FAC_LIST, _$OUT_FAC);
    CALL COMSPLIT($IN_FAC_LIST, _$IN_FAC);
    CALL COMSPLIT($MOV_NO_LIST, _$MOV_NO);
    CALL COMSPLIT($MOV_SQ_LIST, _$MOV_SQ);
    CALL COMSPLIT($OUT_DT_LIST, _$OUT_DT);
    CALL COMSPLIT($OUT_WH_LIST, _$OUT_WH);
    CALL COMSPLIT($IN_WH_LIST, _$IN_WH);
    CALL COMSPLIT($ITM_ID_LIST, _$ITM_ID);
    CALL COMSPLIT($HEAT_NO_LIST, _$HEAT_NO);
    CALL COMSPLIT($PRC_CD_LIST, _$PRC_CD);
    CALL COMSPLIT($MNG_NO_LIST, _$MNG_NO);
    CALL COMSPLIT($UM_BC_LIST, _$UM_BC);
    CALL COMSPLIT($MOV_QTY_LIST, _$MOV_QTY);
    CALL COMSPLIT($EMP_NO_LIST, _$EMP_NO);

    SET _$IFKEY = NULLIF(TRIM(_$IFKEY), '');
    SET _$QTY   = IFNULL(NULLIF(TRIM(_$MOV_QTY), ''), 0);

    IF _$FIRSTKEY = 0 THEN
      SET _$FIRSTKEY = IFNULL(CONVERT(_$IFKEY, SIGNED), 0);
    END IF;

    SET _$INKEY = '';

    IF _$IF_TYPE = 'I' THEN
    -- 사업장이동 입고 ---------------------------------------------------------------
      SET _$GROUPKEY = MES_SNS2.GETKEY('GETGROUPKEY');
      SET _$INKEY    = MES_SNS2.GETKEY('INKEY');

      -- 입고창고의 현재 LOT 재고 (없으면 0)
      SET _$LOTQTY = IFNULL((SELECT MES_SNS2.COMLOT.LOTQTY FROM MES_SNS2.COMLOT
                              WHERE MES_SNS2.COMLOT.LOTKEY = _$MNG_NO AND MES_SNS2.COMLOT.WARECD = _$IN_WH), 0);

      INSERT INTO MES_SNS2.COMIN (
        INKEY, WARECD, INTP, INDATE, INQTY, ITEMID, PRCCD, EMPCD, GROUPKEY, REMARK, RTIME, REMP, RPRG)
      VALUES (
        _$INKEY, _$IN_WH, '03', GETDATE(), _$QTY, _$ITM_ID, TRIM(_$PRC_CD), _$EMP_NO, _$GROUPKEY,
        CONCAT('1공장->2공장 사업장이동 ', _$MOV_NO), GETTIME(), _$EMP_NO, 'IF');

      INSERT INTO MES_SNS2.COMINLOT (
        INKEY, LOTKEY, WARECD, INTP, INDATE, INQTY, PRCCD, ITEMID, OLDQTY, REMARK, RTIME, REMP, RPRG)
      VALUES (
        _$INKEY, _$MNG_NO, _$IN_WH, '03', GETDATE(), _$QTY, TRIM(_$PRC_CD), _$ITM_ID, _$LOTQTY,
        '1공장->2공장 사업장이동', GETTIME(), _$EMP_NO, 'IF');

      IF EXISTS (SELECT 1 FROM MES_SNS2.COMLOT WHERE LOTKEY = _$MNG_NO AND WARECD = _$IN_WH) THEN
        -- 입고창고에 이 LOT 재고가 있으면 수량만 더함
        UPDATE MES_SNS2.COMLOT
           SET LOTQTY = LOTQTY + _$QTY, CRTQTY = CRTQTY + _$QTY, MTIME = GETTIME(), MEMP = _$EMP_NO, MPRG = 'IF'
         WHERE LOTKEY = _$MNG_NO AND WARECD = _$IN_WH;
      ELSE
        -- 없으면 새 재고
        INSERT INTO MES_SNS2.COMLOT (
          LOTKEY, WARECD, LOTQTY, HEATNO, ITEMID, PRCCD, CRTTIME, CRTQTY, PRDDATE, GROUPKEY, LOTTP, RTIME, REMP, RPRG)
        VALUES (
          _$MNG_NO, _$IN_WH, _$QTY, _$HEAT_NO, _$ITM_ID, TRIM(_$PRC_CD), GETTIME(), _$QTY, GETDATE(), _$GROUPKEY, '01',
          GETTIME(), _$EMP_NO, 'IF');
      END IF;

    -- 사업장이동 입고 취소 : 입고 때 더한 수량을 빼고 이력 삭제 ------------------------
    ELSEIF _$IF_TYPE = 'D' THEN

      SET _$INKEY = NULL;
      SET _$WARECD = NULL;

      SELECT A.INKEY, A.WARECD
        INTO _$INKEY, _$WARECD
        FROM MES_SNS2.COMINLOT AS A
       WHERE A.LOTKEY = _$MNG_NO
         AND A.INTP = '03'
         AND A.INQTY = _$QTY
       ORDER BY A.RTIME DESC
       LIMIT 1;

      IF _$INKEY IS NOT NULL THEN
        UPDATE MES_SNS2.COMLOT
           SET LOTQTY = LOTQTY - _$QTY, CRTQTY = CRTQTY - _$QTY, MTIME = GETTIME(), MEMP = _$EMP_NO, MPRG = 'IF'
         WHERE LOTKEY = _$MNG_NO AND WARECD = _$WARECD;

        DELETE FROM MES_SNS2.COMLOT WHERE LOTKEY = _$MNG_NO AND WARECD = _$WARECD AND LOTQTY <= 0 AND CRTQTY <= 0;
        DELETE FROM MES_SNS2.COMINLOT WHERE INKEY = _$INKEY AND LOTKEY = _$MNG_NO;
        DELETE FROM MES_SNS2.COMIN WHERE INKEY = _$INKEY;
      END IF;

    END IF;
  END WHILE;

  UPDATE IFSTD SET LASTTIME = GETTIME() WHERE PROCNAME = 'MES_IF_COMIN';

  SELECT IFKEY FROM IF_ERR_LOG WHERE IFKEY >= _$FIRSTKEY AND IFNAME = 'MES_IF_COMIN_HIST';

-- *****************************************************************************
END
