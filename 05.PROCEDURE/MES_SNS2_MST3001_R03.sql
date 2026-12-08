CREATE DEFINER=`root`@`%` 
PROCEDURE `MES_SNS2`.`MST3001_R03`(
-- *****************************************************************************
-- Comment: 설비부품정보 마스터관리
-- Create:  2024-02-22  13:50   김영철
-- Modify:  2026-10-13          한성수  부품재고·로케이션 최적화 조회/저장, 안전재고 부족 시 핑크색(BACKGROUND) 표기, 로케이션 코드 수정 및 중복 검증·SQL 튜닝
--          2026-10-14          한성수  로케이션 연동·초기화 및 비움 삭제 처리, 중요도등급(GRADE) 저장 및 공통 감사함수 적용
--          2026-11-13          한성수  INC 2공장(법인 60·공장 07) 고정 조회·저장, 로케이션 지정·기준정보 관리 주석처리
--          2026-11-19          한성수  미사용 파라미터·지역변수·컬럼 및 주석처리된 로케이션 분기 삭제, SAVE_ITEM 선택 공장 반영
--          2026-12-02          한성수  품목유형 설비자재·소모자재·준공구 선택 조회, 최근 출고 설비 평가 리비전·공장 발주 최신단가(취소·반려·0원 제외)·총금액 추가 및 SQL 튜닝
--          2026-12-08          한성수  재고관리여부(STOCKYN) 조회·저장 추가
-- *****************************************************************************
  IN $COMPANYCD       VARCHAR(100),
  IN $FACTORYCD       VARCHAR(100),
  IN $ITEMCG          VARCHAR(100),
  IN $ITEMID          VARCHAR(100),
  IN $ENDYN           VARCHAR(1),
  IN $ITEMID_LIST     MEDIUMTEXT,
  IN $GRADE_LIST      MEDIUMTEXT,
  IN $SAFEQTY_LIST    MEDIUMTEXT,
  IN $STOCKYN_LIST    MEDIUMTEXT,
-- *****************************************************************************
  IN $CALLTYPE        VARCHAR(100)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$ITEMID    VARCHAR(100);
  DECLARE _$GRADE     VARCHAR(100);
  DECLARE _$SAFEQTY   VARCHAR(100);
  DECLARE _$STOCKYN   VARCHAR(100);

-- *****************************************************************************
  CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'SEL_ITEM' THEN -- 설비부품 품목 마스터 및 재고·로케이션·평가 리비전·최신단가 조회

    SET $ITEMID = TRIM(COALESCE($ITEMID, ''));
    SET $ITEMCG = TRIM(COALESCE($ITEMCG, ''));

    SELECT CAST(MSTITEM.ITEMID AS CHAR) AS ITEMID,
           MSTITEM.ITEMCD,
           MSTITEM.COMPANYCD,
           MSTITEM.ITEMCG,
           MSTITEM.ITEMNM,
           MSTITEM.ITEMSPEC,
           MSTITEM.ITEM_LVL1,
           MSTITEM.ITEM_LVL2,
           MSTITEM.ITEM_LVL3,
           MSTITEM.ITEM_LVL4,
           MSTITEM.ITEMUNIT,
           MSTITEM.ITEMSRC,
           MSTITEM.ENDYN,
           COALESCE(MSTITEM_EQMPARTS.GRADE, MSTITEM.GRADE, '') AS GRADE,
           COALESCE(CAST(MSTEQM_GRADEREV.REVNUM AS CHAR), '') AS EVALREV,
           COALESCE(MSTITEM_EQMPARTS.SAFEQTY, 0) AS SAFEQTY,
           COALESCE(MSTITEM_EQMPARTS.LOTQTY, 0) AS LOTQTY,
           COALESCE(LAST_ODR.MTRODRPRICE, 0) AS LASTPRICE,
           COALESCE(LAST_ODR.MTRODRPRICE, 0) * COALESCE(MSTITEM_EQMPARTS.LOTQTY, 0) AS TOTAMT,
           COALESCE(MSTITEM_EQMPARTS.LOCACD, '') AS LOCACD,
           COALESCE(MSTLOCA_EQMPARTS.LOCANM, '') AS LOCANM,
           COALESCE(MSTITEM_EQMPARTS.STOCKYN, 'Y') AS STOCKYN,
           CASE WHEN COALESCE(MSTITEM_EQMPARTS.LOTQTY, 0) < COALESCE(MSTITEM_EQMPARTS.SAFEQTY, 0)
                THEN 'PINK'
                ELSE ''
           END AS BACKGROUND
    FROM MSTITEM
    INNER JOIN MSTITEM_FACTORY
      ON MSTITEM_FACTORY.ITEMID = MSTITEM.ITEMID
    LEFT JOIN MSTITEM_EQMPARTS
      ON MSTITEM_EQMPARTS.ITEMID = MSTITEM.ITEMID
     AND MSTITEM_EQMPARTS.FACTORYCD = $FACTORYCD
    LEFT JOIN MSTLOCA_EQMPARTS
      ON MSTLOCA_EQMPARTS.LOCACD = MSTITEM_EQMPARTS.LOCACD
    LEFT JOIN ( -- 품목별 최신 발주단가 순번 (공장 발주, 취소·반려·취소일자·0원 제외, 발주일자→발주번호→순번)
      SELECT MTRODRD.ITEMID,
             MTRODRD.MTRODRPRICE,
             ROW_NUMBER() OVER (PARTITION BY MTRODRD.ITEMID
                                ORDER BY MTRODR.MTRODRDATE DESC, MTRODR.MTRODRKEY DESC, MTRODRD.MTRODRSEQ DESC) AS ODR_RN
      FROM MTRODRD
      INNER JOIN MTRODR
        ON MTRODR.MTRODRKEY = MTRODRD.MTRODRKEY
      WHERE MTRODR.ODRFACTORY = $FACTORYCD
        AND MTRODRD.MTRODRSTT NOT IN ('MM110250', 'MM110251', 'MM110900')
        AND COALESCE(MTRODRD.ODRDELDT, '') = ''
        AND MTRODRD.MTRODRPRICE > 0
    ) LAST_ODR
      ON LAST_ODR.ITEMID = MSTITEM.ITEMID
     AND LAST_ODR.ODR_RN = 1
    LEFT JOIN ( -- 품목별 출고 설비 순번 (출고일자→출고키)
      SELECT INOUT_EQMPARTS.ITEMID,
             INOUT_EQMPARTS.EQMCD,
             ROW_NUMBER() OVER (PARTITION BY INOUT_EQMPARTS.ITEMID
                                ORDER BY INOUT_EQMPARTS.INOUTDATE DESC, INOUT_EQMPARTS.INOUTKEY DESC) AS OUT_RN
      FROM INOUT_EQMPARTS
      WHERE INOUT_EQMPARTS.INOROUT = 'OUT'
        AND INOUT_EQMPARTS.EQMCD <> ''
    ) LAST_OUT
      ON LAST_OUT.ITEMID = CAST(MSTITEM.ITEMID AS CHAR)
     AND LAST_OUT.OUT_RN = 1
    LEFT JOIN ( -- 설비별 승인 평가 순번 (평가일자→평가키)
      SELECT EQMGRADEEVAL.FANO,
             EQMGRADEEVAL.REVCD,
             ROW_NUMBER() OVER (PARTITION BY EQMGRADEEVAL.FANO
                                ORDER BY EQMGRADEEVAL.EVALDATE DESC, EQMGRADEEVAL.EQMGRADEEVALKEY DESC) AS EVAL_RN
      FROM EQMGRADEEVAL
      WHERE EQMGRADEEVAL.APRVTIME <> ''
    ) LAST_EVAL
      ON LAST_EVAL.FANO = LAST_OUT.EQMCD
     AND LAST_EVAL.EVAL_RN = 1
    LEFT JOIN MSTEQM_GRADEREV
      ON MSTEQM_GRADEREV.REVCD = LAST_EVAL.REVCD
    WHERE MSTITEM.COMPANYCD = $COMPANYCD
      AND MSTITEM_FACTORY.FACTORYCD = $FACTORYCD
      AND MSTITEM.ITEMCG IN ('DM100700', 'DM100750', 'DM100760')
      AND (   $ITEMCG IN ('', '*')
           OR MSTITEM.ITEMCG = $ITEMCG
          )
      AND MSTITEM.ENDYN = $ENDYN
      AND (   $ITEMID = ''
           OR MSTITEM.ITEMID LIKE CONCAT('%', $ITEMID, '%')
           OR MSTITEM.ITEMCD LIKE CONCAT('%', $ITEMID, '%')
           OR MSTITEM.ITEMNM LIKE CONCAT('%', $ITEMID, '%')
          )
    ORDER BY MSTITEM.ITEMCD;

-- *****************************************************************************

  WHEN 'SAVE_ITEM' THEN -- 설비부품 등급·안전재고·재고관리여부 저장

    IF TRIM(COALESCE($FACTORYCD, '')) = '' THEN
      CALL COMERR('공장을 선택해주세요.');
      LEAVE PROC;
    END IF;

    IF TRIM(COALESCE($ITEMID_LIST, '')) = '' THEN
      CALL COMERR('저장할 품목을 선택해주세요.');
      LEAVE PROC;
    END IF;

    WHILE LENGTH($ITEMID_LIST) > 0 DO
      CALL COMSPLIT($ITEMID_LIST, _$ITEMID);
      CALL COMSPLIT($GRADE_LIST, _$GRADE);
      CALL COMSPLIT($SAFEQTY_LIST, _$SAFEQTY);
      CALL COMSPLIT($STOCKYN_LIST, _$STOCKYN);

      SET _$ITEMID  = TRIM(COALESCE(_$ITEMID, ''));
      SET _$GRADE   = TRIM(COALESCE(_$GRADE, ''));
      SET _$SAFEQTY = TRIM(COALESCE(_$SAFEQTY, '0'));
      SET _$STOCKYN = IF(_$STOCKYN = 'N', 'N', 'Y');

      IF _$ITEMID <> '' THEN
        IF EXISTS (SELECT 1 FROM MSTITEM_EQMPARTS WHERE FACTORYCD = $FACTORYCD AND ITEMID = CAST(_$ITEMID AS UNSIGNED) LIMIT 1) THEN
          UPDATE MSTITEM_EQMPARTS
          SET GRADE   = _$GRADE,
              SAFEQTY = CAST(_$SAFEQTY AS DECIMAL(20, 8)),
              STOCKYN = _$STOCKYN,
              MTIME   = CALLTIME(),
              MEMP    = CALLEMP(),
              MPRG    = CALLPRG()
          WHERE FACTORYCD = $FACTORYCD
            AND ITEMID = CAST(_$ITEMID AS UNSIGNED);
        ELSE
          INSERT INTO MSTITEM_EQMPARTS (
            FACTORYCD, ITEMID, GRADE, SAFEQTY, LOCACD, STOCKYN,
            RTIME, REMP, RPRG, MTIME, MEMP, MPRG
          ) VALUES (
            $FACTORYCD, CAST(_$ITEMID AS UNSIGNED), _$GRADE,
            CAST(_$SAFEQTY AS DECIMAL(20, 8)), '', _$STOCKYN,
            CALLTIME(), CALLEMP(), CALLPRG(), '', '', ''
          );
        END IF;
      END IF;
    END WHILE;
  -- *****************************************************************************

  /* 로케이션 기준정보 관리 주석처리 (SEL_LOCA·SAVE_LOCA·DEL_LOCA)
  WHEN 'SEL_LOCA' THEN -- 설비부품 로케이션 기준정보 조회
    
    SET $KEYWORD = TRIM(COALESCE($KEYWORD, ''));

    SELECT MSTLOCA_EQMPARTS.LOCACD,
           COALESCE(MSTLOCA_EQMPARTS.LOCANM, '') AS LOCANM
    FROM MSTLOCA_EQMPARTS
    WHERE (   $KEYWORD = ''
           OR MSTLOCA_EQMPARTS.LOCACD LIKE CONCAT('%', $KEYWORD, '%')
           OR MSTLOCA_EQMPARTS.LOCANM LIKE CONCAT('%', $KEYWORD, '%')
          )
    ORDER BY MSTLOCA_EQMPARTS.LOCACD;

  -- *****************************************************************************

  WHEN 'SAVE_LOCA' THEN -- 설비부품 로케이션 기준정보 저장 (중복 검증 및 신규 INSERT / 수정 UPDATE)
    
    IF TRIM(COALESCE($LOCANM_LIST, '')) = '' THEN
      CALL COMERR('저장할 로케이션 데이터를 입력해주세요.');
      LEAVE PROC;
    END IF;

    WHILE LENGTH($LOCANM_LIST) > 0 DO
      CALL COMSPLIT($LOCACD_LIST, _$LOCACD);
      CALL COMSPLIT($LOCANM_LIST, _$LOCANM);
      CALL COMSPLIT($OLD_LOCACD_LIST, _$OLD_LOCACD);

      SET _$LOCACD     = TRIM(COALESCE(_$LOCACD, ''));
      SET _$LOCANM     = TRIM(COALESCE(_$LOCANM, ''));
      SET _$OLD_LOCACD = TRIM(COALESCE(_$OLD_LOCACD, ''));

      IF _$LOCACD = '' THEN
        CALL COMERR('로케이션 코드를 입력해주세요.');
        LEAVE PROC;
      END IF;

      IF _$LOCANM = '' THEN
        CALL COMERR('로케이션 명을 입력해주세요.');
        LEAVE PROC;
      END IF;

      -- 로케이션 코드 중복 검사 (신규 등록 시 기존 코드 중복 또는 수정 시 타 행 코드와의 중복 방지)
      IF EXISTS (
        SELECT 1
        FROM MSTLOCA_EQMPARTS
        WHERE LOCACD = _$LOCACD
          AND LOCACD <> _$OLD_LOCACD
        LIMIT 1
      ) THEN
        CALL COMERR(CONCAT('이미 등록된 로케이션 코드입니다. [', _$LOCACD, ']'));
        LEAVE PROC;
      END IF;

      -- 1) 수정: 기존 로케이션 코드가 있는 경우 UPDATE
      IF _$OLD_LOCACD <> '' THEN
        UPDATE MSTLOCA_EQMPARTS
        SET LOCACD = _$LOCACD,
            LOCANM = _$LOCANM,
            MTIME  = CALLTIME(),
            MEMP   = CALLEMP(),
            MPRG   = CALLPRG()
        WHERE LOCACD = _$OLD_LOCACD;

        -- 코드가 변경된 경우 부품 재고 테이블의 로케이션 코드도 연쇄 갱신
        IF _$OLD_LOCACD <> _$LOCACD THEN
          UPDATE MSTITEM_EQMPARTS
          SET LOCACD = _$LOCACD,
              MTIME  = CALLTIME(),
              MEMP   = CALLEMP(),
              MPRG   = CALLPRG()
          WHERE LOCACD = _$OLD_LOCACD;
        END IF;

      -- 2) 신규: 기존 로케이션 코드가 없는 경우 INSERT
      ELSE
        INSERT INTO MSTLOCA_EQMPARTS (
          LOCACD,
          LOCANM,
          RTIME,
          REMP,
          RPRG,
          MTIME,
          MEMP,
          MPRG
        ) VALUES (
          _$LOCACD,
          _$LOCANM,
          CALLTIME(),
          CALLEMP(),
          CALLPRG(),
          '',
          '',
          ''
        );
      END IF;
    END WHILE;

  -- *****************************************************************************

  WHEN 'DEL_LOCA' THEN -- 설비부품 로케이션 기준정보 삭제
    
    IF TRIM(COALESCE($LOCACD_LIST, '')) = '' THEN
      CALL COMERR('삭제할 로케이션을 선택해주세요.');
      LEAVE PROC;
    END IF;

    WHILE LENGTH($LOCACD_LIST) > 0 DO
      CALL COMSPLIT($LOCACD_LIST, _$LOCACD);
      SET _$LOCACD = TRIM(COALESCE(_$LOCACD, ''));

      IF _$LOCACD <> '' THEN
        -- 설비부품 현재고 테이블에 지정되어 사용 중인지 확인
        IF EXISTS (SELECT 1 FROM MSTITEM_EQMPARTS WHERE LOCACD = _$LOCACD LIMIT 1) THEN
          CALL COMERR(CONCAT('로케이션 [', _$LOCACD, ']은 현재 설비부품 재고에 지정되어 있어 삭제할 수 없습니다.'));
          LEAVE PROC;
        END IF;

        DELETE FROM MSTLOCA_EQMPARTS
        WHERE LOCACD = _$LOCACD;
      END IF;
    END WHILE;
  */

  -- *****************************************************************************

  END CASE;
END