-- *****************************************************************************
-- 재작업 지정·완료 이력 (2026-12-07 신정수)
-- 1. 품질팀이 부적합 판정등록(TQM2001_R01)에서 재공불량창고(04S130_N) 로트를 재작업 대상으로 지정 (REWORKSTT 'R', 판정이력은 안 만듦)
-- 2. 현장이 불량 양품전환(TML3001_R01)에서 재작업 완료 표시 (REWORKSTT 'D', 재고이동 없음)
-- 3. 품질팀이 재작업 완료 로트를 판정하면 TQMJUDGE.REWORKKEY 에 이 키를 남기고,
--    재작업수량만큼 판정되거나 로트 재고가 0 이 되면 종료 (REWORKSTT 'E')
-- 실행 순서: 이 파일 전체 → 프로시저 TQM2001_R01·TML3001_R01 → SYSTEM_PARAMETERS 갱신
-- *****************************************************************************
CREATE TABLE MES_SNS2.TQMREWORK (
  REWORKKEY VARCHAR(100) NOT NULL DEFAULT '' COMMENT '재작업키 (GETKEY(''REWORKKEY''))',
  LOTKEY VARCHAR(100) NOT NULL DEFAULT '' COMMENT '로트번호 (COMLOT.LOTKEY)',
  WARECD VARCHAR(100) NOT NULL DEFAULT '' COMMENT '불량창고 (COMLOT.WARECD, 재공불량창고 04S130_N)',
  ITEMID INT(11) NOT NULL DEFAULT 0 COMMENT '품목ID',
  REWORKQTY DECIMAL(20, 8) NOT NULL DEFAULT 0.00000000 COMMENT '재작업수량',
  REWORKDATE VARCHAR(10) NOT NULL DEFAULT '' COMMENT '지정일자',
  EMPCD VARCHAR(100) NOT NULL DEFAULT '' COMMENT '지정자',
  REWORKDESC VARCHAR(1000) NOT NULL DEFAULT '' COMMENT '재작업 내용',
  REWORKSTT VARCHAR(10) NOT NULL DEFAULT 'R' COMMENT '재작업상태 (공통코드 REWORKSTT: R 재작업 대상 / D 재작업 완료 / E 종료)',
  DONEDATE VARCHAR(10) NOT NULL DEFAULT '' COMMENT '완료일자 (현장 작업일자)',
  EMPCD_DONE VARCHAR(100) NOT NULL DEFAULT '' COMMENT '작업자 (현장)',
  DONEREMARK VARCHAR(1000) NOT NULL DEFAULT '' COMMENT '현장 비고',
  RTIME VARCHAR(19) NOT NULL DEFAULT '' COMMENT '등록시간',
  REMP VARCHAR(20) NOT NULL DEFAULT '' COMMENT '등록자',
  RPRG VARCHAR(100) NOT NULL DEFAULT '' COMMENT '등록프로그램',
  MTIME VARCHAR(19) NOT NULL DEFAULT '' COMMENT '수정시간',
  MEMP VARCHAR(20) NOT NULL DEFAULT '' COMMENT '수정자',
  MPRG VARCHAR(100) NOT NULL DEFAULT '' COMMENT '수정프로그램',
  PRIMARY KEY (REWORKKEY),
  INDEX IDX_TQMREWORK_LOT (LOTKEY, WARECD),
  INDEX IDX_TQMREWORK_STT (REWORKSTT)
)
ENGINE = INNODB
AVG_ROW_LENGTH = 16384
CHARACTER SET utf8
COLLATE utf8_general_ci
COMMENT = '재작업 지정·완료 이력'
ROW_FORMAT = DYNAMIC;

-- *****************************************************************************
-- 판정이력에 재작업 키 (재작업 완료 로트를 판정한 것이면 그 재작업키, 아니면 '')
-- *****************************************************************************
ALTER TABLE MES_SNS2.TQMJUDGE
  ADD COLUMN REWORKKEY VARCHAR(100) NOT NULL DEFAULT '' COMMENT '재작업키 (TQMREWORK, 재작업 완료 후 판정이면)' AFTER ETCOUTKEY,
  ADD INDEX IDX_TQMJUDGE_REWORK (REWORKKEY);

-- *****************************************************************************
-- 공통코드 REWORKSTT (재작업상태). COMTYPEGP 를 먼저 넣어야 콤보가 오류 나지 않는다
-- *****************************************************************************
INSERT INTO MES_SNS2.COMTYPEGP (
    GPCD, GPNM, SYSYN, MESCOLUMN,
    REF01NM, REF02NM, REF03NM, REF04NM, REF05NM,
    REF06NM, REF07NM, REF08NM, REF09NM, REF10NM,
    REF11NM, REF12NM, REF13NM, REF14NM, REF15NM,
    REF16NM, REF17NM, REF18NM, REF19NM, REF20NM,
    REMARK, RTIME, REMP, RPRG)
VALUES (
    'REWORKSTT', '재작업상태', 'N', 'REWORKSTT',
    '', '', '', '', '',
    '', '', '', '', '',
    '', '', '', '', '',
    '', '', '', '', '',
    'TQM2001_R01 부적합 판정등록, TML3001_R01 불량 양품전환', DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'), 'admin', 'TQM2001_R01');

INSERT INTO MES_SNS2.COMTYPE (
    GPCD, TPCD, TPNM, SORTNO, USEYN,
    REF01, REF02, REF03, REF04, REF05,
    REF06, REF07, REF08, REF09, REF10,
    REF11, REF12, REF13, REF14, REF15,
    REF16, REF17, REF18, REF19, REF20,
    REMARK, RTIME, REMP, RPRG)
SELECT 'REWORKSTT', CODE.TPCD, CODE.TPNM, CODE.SORTNO, 'Y',
       '', '', '', '', '',
       '', '', '', '', '',
       '', '', '', '', '',
       '', '', '', '', '',
       '', DATE_FORMAT(NOW(), '%Y-%m-%d %H:%i:%s'), 'admin', 'TQM2001_R01'
  FROM (SELECT 'R' AS TPCD, '재작업 대상' AS TPNM, 1 AS SORTNO
        UNION ALL SELECT 'D', '재작업 완료', 2
        UNION ALL SELECT 'E', '종료', 3) AS CODE;

-- *****************************************************************************
-- (확인용) 예전 방식의 재작업(REWORK) 판정 중 아직 양품전환 안 된 것
-- 불량 양품전환 화면이 바뀌면 이것들을 처리할 화면이 없다. 건수가 있으면 먼저 정리할 것
-- *****************************************************************************
-- SELECT TQMJUDGE.JUDGEKEY, TQMJUDGE.JUDGEDATE, TQMJUDGE.LOTKEY, TQMJUDGE.WARECD, TQMJUDGE.JUDGEQTY
--   FROM MES_SNS2.TQMJUDGE
--  WHERE TQMJUDGE.JUDGETP = 'REWORK'
--    AND TQMJUDGE.PROCYN = 'N';
