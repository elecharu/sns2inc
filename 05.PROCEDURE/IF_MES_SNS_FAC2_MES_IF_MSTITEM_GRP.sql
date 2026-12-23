CREATE DEFINER = 'root'@'%'
PROCEDURE IF_MES_SNS_FAC2.MES_IF_MSTITEM_GRP(
  IN $IF_KEY_LIST   MEDIUMTEXT,   -- 인터페이스 KEY
  IN $IF_TYPE_LIST  MEDIUMTEXT,   -- 인터페이스 구분(I/U/D)

  IN $GRP_CD_LIST   MEDIUMTEXT,   -- 분류그룹코드 (PK)
  IN $GRP_SQ_LIST   MEDIUMTEXT,   -- 정렬순번
  IN $GRP_NM_LIST   MEDIUMTEXT,   -- 분류그룹명
  IN $FR_DT_LIST    MEDIUMTEXT,   -- 시작일
  IN $TO_DT_LIST    MEDIUMTEXT,   -- 종료일
  IN $ITM_YN_LIST   MEDIUMTEXT,   -- 품목 적용여부
  IN $MDL_YN_LIST   MEDIUMTEXT,   -- 모델 적용여부
  IN $RMKS_LIST     MEDIUMTEXT    -- 비고
)
PROC: BEGIN
-- *****************************************************************************
-- Comment: 품목 분류그룹 수신 (ERP FAC2_MES_ITEM_GRP → MES_SNS2.MSTITEM_GRP)
--          품목그룹 세부(FAC2_MES_ITEM_GRP_DTL → MSTITEM_GRP_DTL) 의 GRPCD 가 이 그룹의 GRPCD
--          I : 신규등록 (이미 있으면 무시) / U : 수정 (없으면 등록) / D : 삭제 (그룹만 삭제, 세부는 그대로)
-- Create: 2026-12-01 김영철
-- *****************************************************************************

  DECLARE _$IFKEY     VARCHAR(50);
  DECLARE _$FIRSTKEY  INT DEFAULT 0;
  DECLARE _$IF_TYPE   VARCHAR(1);

  DECLARE _$GRP_CD    VARCHAR(10);
  DECLARE _$GRP_SQ    VARCHAR(20);
  DECLARE _$GRP_NM    VARCHAR(50);
  DECLARE _$FR_DT     VARCHAR(30);
  DECLARE _$TO_DT     VARCHAR(30);
  DECLARE _$ITM_YN    VARCHAR(1);
  DECLARE _$MDL_YN    VARCHAR(1);
  DECLARE _$RMKS      VARCHAR(50);

  DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1
      @sqlstate = RETURNED_SQLSTATE,
      @errno    = MYSQL_ERRNO,
      @text     = MESSAGE_TEXT;

    INSERT INTO IF_ERR_LOG (IFKEY, IFGB, IFNAME, IF_TYPE, READTIME, ERRMSG)
    VALUES (
      CONVERT(_$IFKEY, SIGNED),
      'ERP',
      'MES_IF_MSTITEM_GRP',
      _$IF_TYPE,
      GETTIME(),
      CONCAT('ERROR ', @errno, ' (', @sqlstate, '): ', @text)
    );

    COMMIT;
  END;

  WHILE LENGTH($GRP_CD_LIST) > 0 DO

    CALL COMSPLIT($IF_KEY_LIST,  _$IFKEY);
    CALL COMSPLIT($IF_TYPE_LIST, _$IF_TYPE);

    CALL COMSPLIT($GRP_CD_LIST,  _$GRP_CD);
    CALL COMSPLIT($GRP_SQ_LIST,  _$GRP_SQ);
    CALL COMSPLIT($GRP_NM_LIST,  _$GRP_NM);
    CALL COMSPLIT($FR_DT_LIST,   _$FR_DT);
    CALL COMSPLIT($TO_DT_LIST,   _$TO_DT);
    CALL COMSPLIT($ITM_YN_LIST,  _$ITM_YN);
    CALL COMSPLIT($MDL_YN_LIST,  _$MDL_YN);
    CALL COMSPLIT($RMKS_LIST,    _$RMKS);

    IF _$FIRSTKEY = 0 THEN
      SET _$FIRSTKEY = CONVERT(IFNULL(NULLIF(TRIM(_$IFKEY), ''), '0'), SIGNED);
    END IF;

    -- 정렬순번은 숫자만, 아니면 0
    SET _$GRP_SQ = IF(TRIM(IFNULL(_$GRP_SQ, '')) REGEXP '^-?[0-9]+$', TRIM(_$GRP_SQ), '0');

    -- I : 신규등록 (이미 있으면 무시)
    IF _$IF_TYPE = 'I' THEN

      INSERT IGNORE INTO MES_SNS2.MSTITEM_GRP (
        GRPCD, GRPSQ, GRPNM, FRDT, TODT, ITMYN, MDLYN, RMKS,
        RTIME, REMP, RPRG
      ) VALUES (
        _$GRP_CD, CONVERT(_$GRP_SQ, SIGNED), _$GRP_NM,
        LEFT(_$FR_DT, 10), LEFT(_$TO_DT, 10), _$ITM_YN, _$MDL_YN, _$RMKS,
        GETTIME(), 'ERP', 'IF'
      );

    -- U : 수정 (없으면 등록)
    ELSEIF _$IF_TYPE = 'U' THEN

      INSERT INTO MES_SNS2.MSTITEM_GRP (
        GRPCD, GRPSQ, GRPNM, FRDT, TODT, ITMYN, MDLYN, RMKS,
        RTIME, REMP, RPRG
      ) VALUES (
        _$GRP_CD, CONVERT(_$GRP_SQ, SIGNED), _$GRP_NM,
        LEFT(_$FR_DT, 10), LEFT(_$TO_DT, 10), _$ITM_YN, _$MDL_YN, _$RMKS,
        GETTIME(), 'ERP', 'IF'
      )
      ON DUPLICATE KEY UPDATE
        GRPSQ = CONVERT(_$GRP_SQ, SIGNED),
        GRPNM = IF(_$GRP_NM <> '', _$GRP_NM, GRPNM),
        FRDT  = IF(_$FR_DT  <> '', LEFT(_$FR_DT, 10), FRDT),
        TODT  = LEFT(_$TO_DT, 10),
        ITMYN = IF(_$ITM_YN <> '', _$ITM_YN, ITMYN),
        MDLYN = IF(_$MDL_YN <> '', _$MDL_YN, MDLYN),
        RMKS  = IF(_$RMKS   <> '', _$RMKS, RMKS),
        MTIME = GETTIME(),
        MEMP  = 'ERP',
        MPRG  = 'IF';

    -- D : 삭제
    ELSEIF _$IF_TYPE = 'D' THEN

      DELETE FROM MES_SNS2.MSTITEM_GRP WHERE GRPCD = _$GRP_CD;

    END IF;

  END WHILE;

  UPDATE IFSTD
     SET LASTTIME = GETTIME()
   WHERE PROCNAME = 'MES_IF_MSTITEM_GRP';

  IF _$FIRSTKEY > 0 THEN
    SELECT IFKEY
      FROM IF_ERR_LOG
     WHERE IFKEY >= _$FIRSTKEY
       AND IFNAME = 'MES_IF_MSTITEM_GRP';
  END IF;

END
