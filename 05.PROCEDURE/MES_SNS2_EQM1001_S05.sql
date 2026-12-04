CREATE DEFINER=`root`@`%`
PROCEDURE `MES_SNS2`.`EQM1001_S05`(
-- *****************************************************************************
-- Comment: 설비고장율 현황
-- Create: 	2026-11-25  	생성 			한성수
-- Modify: 	2026-11-26 					한성수	설비별 고장·부위 현황 추가, 목표관리 연동 및 기간 조회 적용
-- 			2026-11-27 					한성수	설비 막대 수리 이력 연동 및 쿼리 정리
-- 			2026-12-04 					한성수	고장건수 반환, 호출 수리 기준 통일 및 월별 라인 고장현황 추가
-- *****************************************************************************
  IN $SYEAR             VARCHAR(4),    -- 조회년도
  IN $LINECD            VARCHAR(10),   -- 작업장
  IN $EQMTP             VARCHAR(10),   -- 공정
  IN $EQMGROUP1         VARCHAR(10),   -- 라인
  IN $SDATE             VARCHAR(10),   -- 시작일
  IN $EDATE             VARCHAR(10),   -- 종료일

-- *****************************************************************************
  IN $CALLTYPE          VARCHAR(50),
  IN $KEYWORD           VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  DECLARE _$NOWYM       VARCHAR(7);     -- 현재 년월
  DECLARE _$LASTMM      INT;            -- 집계 마지막 월
  DECLARE _$LINETITLE   VARCHAR(200);   -- 라인 제목
  DECLARE _$SUMNON      DECIMAL(20, 2); -- 비가동 합계(분)
  DECLARE _$SUMWORK     DECIMAL(20, 2); -- 가동 합계(분)
  DECLARE _$MMCNT       INT;            -- 평균 대상 월 수
  DECLARE _$GOALRATE    DECIMAL(5, 2);  -- 라인 목표 점유율
  DECLARE _$GOALHR      DECIMAL(10, 1); -- 라인 목표 비가동시간
  DECLARE _$FROMDATE    VARCHAR(10);    -- 집계 시작일
  DECLARE _$TODATE      VARCHAR(10);    -- 집계 종료일
  DECLARE _$NEXTDATE    VARCHAR(10);    -- 종료일 다음 날
  DECLARE _$GOALYEAR    VARCHAR(4);     -- 목표 년도

  -- 공통 검증 및 집계 범위 설정
  IF $CALLTYPE IN ('LIST_CHART', 'LIST_EQM_FAIL', 'LIST_EQM_PART') THEN
    IF $CALLTYPE = 'LIST_CHART' THEN
      IF IFNULL($SYEAR, '') NOT REGEXP '^[0-9]{4}$' THEN  -- 조회년도가 4자리 숫자가 아니면 오류
        CALL COMERR('조회년도를 선택하세요.');
        LEAVE PROC;
      END IF;

      SET _$FROMDATE = CONCAT($SYEAR, '-01-01');
      SET _$TODATE = CONCAT($SYEAR, '-12-31');
    ELSE
      IF IFNULL($SDATE, '') NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' OR IFNULL($EDATE, '') NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN  -- 조회기간 시작일·종료일이 날짜 형식이 아니면 오류
        CALL COMERR('조회기간을 선택하세요.');
        LEAVE PROC;
      END IF;

      IF $SDATE > $EDATE THEN  -- 시작일이 종료일보다 늦으면 오류
        CALL COMERR('조회기간 시작일이 종료일보다 늦습니다.');
        LEAVE PROC;
      END IF;

      SET _$FROMDATE = $SDATE;
      SET _$TODATE = $EDATE;
    END IF;

    IF IFNULL($LINECD, '') = '' OR IFNULL($EQMTP, '') = '' OR IFNULL($EQMGROUP1, '') = '' THEN  -- 작업장·공정·라인 중 하나라도 없으면 오류
      CALL COMERR('작업장·공정·라인을 선택하세요.');
      LEAVE PROC;
    END IF;

    SET _$NEXTDATE = DATE_FORMAT(DATE_ADD(_$TODATE, INTERVAL 1 DAY), '%Y-%m-%d');
    SET _$GOALYEAR = LEFT(_$FROMDATE, 4);
    SET _$LINETITLE = CONCAT(IFNULL((SELECT LINENM FROM MSTLINE WHERE LINECD = $LINECD LIMIT 1), $LINECD), ' ',
                             GPCD('FM100', $EQMTP), ' ', GPCD('FM113', $EQMGROUP1));

    -- 선택 라인의 설비 (2공장 사용 설비)
    DROP TEMPORARY TABLE IF EXISTS TMP_EQM;
    CREATE TEMPORARY TABLE TMP_EQM (
      FANO     VARCHAR(50)  NOT NULL,
      PRIMARY KEY (FANO)
    );

    INSERT INTO TMP_EQM (FANO)
    SELECT FANO
    FROM MSTEQM
    WHERE FACTORYCD = '07'  -- 2공장 설비
      AND USEYN = 'Y'  -- 사용 설비
      AND LINECD = $LINECD  -- 선택 작업장
      AND EQMTP = $EQMTP  -- 선택 공정(설비구분)
      AND EQMGROUP1 = $EQMGROUP1;  -- 선택 라인(설비대분류)
  END IF;

  IF $CALLTYPE IN ('LIST_CHART', 'LIST_EQM_FAIL') THEN
    -- 라인 목표 (설비고장율 목표관리, 목표 없으면 NULL이고 화면에서 기본 목표 사용)
    SELECT MAX(GOALRATE), MAX(GOALHR)
      INTO _$GOALRATE, _$GOALHR
    FROM MSTEQM_FAILGOAL_LINE
    WHERE SYEAR = _$GOALYEAR  -- 목표 년도
      AND LINECD = $LINECD  -- 선택 작업장
      AND EQMTP = $EQMTP  -- 선택 공정(설비구분)
      AND EQMGROUP1 = $EQMGROUP1;  -- 선택 라인(설비대분류)

    -- 라인 월별 가동(분): 선택 라인 설비에 매칭된 생산라인(MSTEQM_MATCH)의 집계 기간 작업시작~작업종료, 같은 생산라인에서 겹치는 작업시간은 한 번만, 작업일자 월 기준
    DROP TEMPORARY TABLE IF EXISTS TMP_WORK;
    CREATE TEMPORARY TABLE TMP_WORK (
      MM       INT            NOT NULL,
      WORKMIN  DECIMAL(20, 2) NOT NULL,
      PRIMARY KEY (MM)
    );

    INSERT INTO TMP_WORK (MM, WORKMIN)
    SELECT MONTH(WORK_SPAN.WORKDATE),
           SUM(TIMESTAMPDIFF(MINUTE, WORK_SPAN.SPANSTIME, WORK_SPAN.SPANETIME))
    FROM (
      -- 겹치는 작업끼리 묶은 가동 구간 (첫 작업시작 ~ 가장 늦은 작업종료)
      SELECT WORK_GRP.EQMCD,
             WORK_GRP.GRPNO,
             MIN(WORK_GRP.WORKDATE) AS WORKDATE,
             MIN(WORK_GRP.WORKSTIME) AS SPANSTIME,
             MAX(WORK_GRP.WORKETIME) AS SPANETIME
      FROM (
        -- 앞 작업들의 가장 늦은 작업종료보다 늦게 시작하면 새 구간
        SELECT WORK_ORD.EQMCD,
               WORK_ORD.WORKDATE,
               WORK_ORD.WORKSTIME,
               WORK_ORD.WORKETIME,
               SUM(IF(WORK_ORD.PREVETIME IS NULL OR WORK_ORD.WORKSTIME > WORK_ORD.PREVETIME, 1, 0))
                 OVER (PARTITION BY WORK_ORD.EQMCD ORDER BY WORK_ORD.WORKSTIME, WORK_ORD.WORKETIME, WORK_ORD.PRDWORKKEY) AS GRPNO
        FROM (
          SELECT PRDWORK.EQMCD,
                 PRDWORK.PRDWORKKEY,
                 PRDWORK.WORKDATE,
                 PRDWORK.WORKSTIME,
                 PRDWORK.WORKETIME,
                 MAX(PRDWORK.WORKETIME) OVER (PARTITION BY PRDWORK.EQMCD ORDER BY PRDWORK.WORKSTIME, PRDWORK.WORKETIME, PRDWORK.PRDWORKKEY
                                             ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS PREVETIME
          FROM PRDWORK
          INNER JOIN (
            SELECT MSTEQM_MATCH.EQMCD
            FROM MSTEQM_MATCH
            INNER JOIN TMP_EQM
              ON TMP_EQM.FANO = MSTEQM_MATCH.FANO  -- 선택 라인 설비에 매칭된 생산라인만
            GROUP BY MSTEQM_MATCH.EQMCD
          ) PRD_LINE
            ON PRD_LINE.EQMCD = PRDWORK.EQMCD  -- 매칭 생산라인의 작업만
          WHERE PRDWORK.WORKDATE BETWEEN _$FROMDATE AND _$TODATE  -- 작업일자가 집계 기간 안
            AND PRDWORK.WORKETIME > PRDWORK.WORKSTIME  -- 작업종료가 작업시작보다 뒤인 작업만 (미종료·잘못된 시간 제외)
        ) WORK_ORD
      ) WORK_GRP
      GROUP BY WORK_GRP.EQMCD, WORK_GRP.GRPNO
    ) WORK_SPAN
    GROUP BY MONTH(WORK_SPAN.WORKDATE);
  END IF;

-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'LIST_CHART' THEN -- 탭1 연간 고장 목표대비 달성, 출력물 S0501 (비가동 = 호출 수리시작~수리종료, 가동 = 매칭 생산라인 작업시작~작업종료)

    SET _$NOWYM = LEFT(CALLTIME(), 7);
    SET _$LASTMM = CASE WHEN $SYEAR < LEFT(_$NOWYM, 4) THEN 12
                        WHEN $SYEAR = LEFT(_$NOWYM, 4) THEN CAST(RIGHT(_$NOWYM, 2) AS UNSIGNED)
                        ELSE 0 END;

    -- 차트 행 (0 목표, 1 평균, 2~13 = 1~12월, 목표 값은 화면에서 표시), 집계 마지막 월까지만 값 0부터 시작
    DROP TEMPORARY TABLE IF EXISTS TMP_MONTH;
    CREATE TEMPORARY TABLE TMP_MONTH (
      SORTNO   INT            NOT NULL,
      MM       INT            NOT NULL,
      GUBUN    VARCHAR(20)    NOT NULL,
      NONMIN   DECIMAL(20, 2) NULL,
      WORKMIN  DECIMAL(20, 2) NULL,
      FAILCNT  INT            NULL,
      PRIMARY KEY (SORTNO)
    );

    INSERT INTO TMP_MONTH (SORTNO, MM, GUBUN) VALUES
      (0, 0, CONCAT(RIGHT($SYEAR, 2), '년 목표')), (1, 0, CONCAT(RIGHT($SYEAR, 2), '년 평균')),
      (2, 1, '1월'), (3, 2, '2월'), (4, 3, '3월'), (5, 4, '4월'), (6, 5, '5월'), (7, 6, '6월'),
      (8, 7, '7월'), (9, 8, '8월'), (10, 9, '9월'), (11, 10, '10월'), (12, 11, '11월'), (13, 12, '12월');

    -- 월별 비가동(분)·고장건수 = 선택 라인 설비의 호출 수리 중 수리종료된 건(수리시작 월 기준), 월별 가동(분) = 라인 월별 가동시간, 없으면 0
    UPDATE TMP_MONTH
    LEFT JOIN (
      SELECT MONTH(EQMREP.REPSTIME) AS MM,
             SUM(TIMESTAMPDIFF(MINUTE, EQMREP.REPSTIME, EQMREP.REPETIME)) AS NONMIN,
             COUNT(*) AS FAILCNT
      FROM EQMREP
      INNER JOIN TMP_EQM
        ON TMP_EQM.FANO = EQMREP.EQMCD  -- 선택 라인 설비의 수리만
      WHERE EQMREP.EQMREPTP = 'EQM01'  -- 설비 수리
        AND EQMREP.EQMCALLKEY <> ''  -- 호출로 시작된 수리
        AND EQMREP.REPETIME >= EQMREP.REPSTIME  -- 수리종료된 건 (수리종료가 비었거나 수리시작보다 앞이면 제외)
        AND EQMREP.REPSTIME >= _$FROMDATE  -- 수리시작일이 집계 시작일부터
        AND EQMREP.REPSTIME < _$NEXTDATE  -- 수리시작일이 집계 종료일까지
      GROUP BY MONTH(EQMREP.REPSTIME)
    ) NON_SUM
      ON NON_SUM.MM = TMP_MONTH.MM  -- 같은 월
    LEFT JOIN TMP_WORK
      ON TMP_WORK.MM = TMP_MONTH.MM  -- 같은 월
    SET TMP_MONTH.NONMIN = IFNULL(NON_SUM.NONMIN, 0),
        TMP_MONTH.WORKMIN = IFNULL(TMP_WORK.WORKMIN, 0),
        TMP_MONTH.FAILCNT = IFNULL(NON_SUM.FAILCNT, 0)
    WHERE TMP_MONTH.SORTNO >= 2  -- 월 행만 (목표·평균 제외)
      AND TMP_MONTH.MM <= _$LASTMM;  -- 집계 마지막 월까지 (이후 달은 빈 값)

    -- 평균: 가동시간이 있는 달의 월 평균 (점유율 = 그 달들의 합계 비가동 / 합계 가동)
    SELECT SUM(NONMIN),
           SUM(WORKMIN),
           COUNT(*)
      INTO _$SUMNON, _$SUMWORK, _$MMCNT
    FROM TMP_MONTH
    WHERE SORTNO >= 2  -- 월 행만
      AND WORKMIN > 0;  -- 가동시간 있는 달만 (평균 대상)

    UPDATE TMP_MONTH
    SET NONMIN  = IF(_$MMCNT > 0, _$SUMNON / _$MMCNT, NULL),
        WORKMIN = IF(_$MMCNT > 0, _$SUMWORK / _$MMCNT, NULL)
    WHERE SORTNO = 1;  -- 평균 행

    -- 월 이름 아래 고장건수 (집계 마지막 월까지, 목표·평균은 이름만)
    SELECT IF(FAILCNT IS NULL, GUBUN, CONCAT(GUBUN, CHAR(10), '(', FAILCNT, '건)')) AS GUBUN,
           CAST(TRUNCATE(NONMIN / 60, 0) AS SIGNED) AS NONHR,
           CAST(IF(WORKMIN > 0, ROUND(NONMIN / WORKMIN * 100, 2), IF(SORTNO >= 2 AND NONMIN IS NULL, NULL, 0)) AS DOUBLE) AS NONRATE,  -- 가동시간 없으면 0% (집계 안 된 달만 빈 값)
           CAST(ROUND(WORKMIN / 60, 1) AS DOUBLE) AS WORKHR,
           CAST(_$GOALRATE AS DOUBLE) AS GOALRATE,
           CAST(TRUNCATE(_$GOALHR, 0) AS SIGNED) AS GOALHR,
           CONCAT($SYEAR, '년 ', _$LINETITLE, ' 설비 고장율 현황') AS TITLE
    FROM TMP_MONTH
    ORDER BY SORTNO;

    DROP TEMPORARY TABLE IF EXISTS TMP_MONTH;
    DROP TEMPORARY TABLE IF EXISTS TMP_WORK;
    DROP TEMPORARY TABLE IF EXISTS TMP_EQM;

-- *****************************************************************************

  WHEN 'LIST_EQM_FAIL' THEN -- 탭2 설비별 고장 현황, 출력물 S0502 (설비·총 라인 = 호출 수리, 점유율 = 조회기간 라인 총가동시간 대비)

    SET _$SUMWORK = (SELECT SUM(WORKMIN) FROM TMP_WORK);

    -- 총 라인 고장시간(분): 선택 라인 설비의 호출 수리 중 수리종료된 건
    SELECT IFNULL(SUM(TIMESTAMPDIFF(MINUTE, EQMREP.REPSTIME, EQMREP.REPETIME)), 0)
      INTO _$SUMNON
    FROM EQMREP
    INNER JOIN TMP_EQM
      ON TMP_EQM.FANO = EQMREP.EQMCD  -- 선택 라인 설비의 수리만
    WHERE EQMREP.EQMREPTP = 'EQM01'  -- 설비 수리
      AND EQMREP.EQMCALLKEY <> ''  -- 호출로 시작된 수리
      AND EQMREP.REPETIME >= EQMREP.REPSTIME  -- 수리종료된 건 (수리종료가 비었거나 수리시작보다 앞이면 제외)
      AND EQMREP.REPSTIME >= _$FROMDATE  -- 수리시작일이 집계 시작일부터
      AND EQMREP.REPSTIME < _$NEXTDATE;  -- 수리시작일이 집계 종료일까지

    -- 설비별 비가동(분)·고장건수: 호출 수리 중 수리종료된 건 (설비코드 옆 고장건수), 총 라인 값은 행마다 같이 반환
    SELECT MSTEQM.FANO,
           CONCAT(MSTEQM.EQMNM, CHAR(10), MSTEQM.FANO, ' (', IFNULL(EQM_SUM.FAILCNT, 0), '건)') AS GUBUN,
           CAST(TRUNCATE(IFNULL(EQM_SUM.NONMIN, 0) / 60, 0) AS SIGNED) AS NONHR,
           CAST(IF(_$SUMWORK > 0, ROUND(IFNULL(EQM_SUM.NONMIN, 0) / _$SUMWORK * 100, 2), 0) AS DOUBLE) AS NONRATE,  -- 가동시간 없으면 0%
           CAST(TRUNCATE(_$SUMNON / 60, 0) AS SIGNED) AS LINENONHR,
           CAST(IF(_$SUMWORK > 0, ROUND(_$SUMNON / _$SUMWORK * 100, 2), 0) AS DOUBLE) AS LINENONRATE,  -- 가동시간 없으면 0%
           CAST(ROUND(_$SUMWORK / 60, 1) AS DOUBLE) AS WORKHR,
           CAST(_$GOALRATE AS DOUBLE) AS LINEGOALRATE,
           CAST(IFNULL(MSTEQM_FAILGOAL.GOALRATE, _$GOALRATE) AS DOUBLE) AS GOALRATE,
           CONCAT(_$LINETITLE, ' 설비별 고장 현황') AS TITLE
    FROM MSTEQM
    LEFT JOIN (
      SELECT EQMREP.EQMCD,
             SUM(TIMESTAMPDIFF(MINUTE, EQMREP.REPSTIME, EQMREP.REPETIME)) AS NONMIN,
             COUNT(*) AS FAILCNT
      FROM EQMREP
      INNER JOIN TMP_EQM
        ON TMP_EQM.FANO = EQMREP.EQMCD  -- 선택 라인 설비의 수리만
      WHERE EQMREP.EQMREPTP = 'EQM01'  -- 설비 수리
        AND EQMREP.EQMCALLKEY <> ''  -- 호출로 시작된 수리
        AND EQMREP.REPETIME >= EQMREP.REPSTIME  -- 수리종료된 건 (수리종료가 비었거나 수리시작보다 앞이면 제외)
        AND EQMREP.REPSTIME >= _$FROMDATE  -- 수리시작일이 집계 시작일부터
        AND EQMREP.REPSTIME < _$NEXTDATE  -- 수리시작일이 집계 종료일까지
      GROUP BY EQMREP.EQMCD
    ) EQM_SUM
      ON EQM_SUM.EQMCD = MSTEQM.FANO  -- 설비별 수리시간·고장건수 (없으면 0)
    LEFT JOIN MSTEQM_FAILGOAL
      ON MSTEQM_FAILGOAL.SYEAR = _$GOALYEAR  -- 목표 년도 설비 목표
     AND MSTEQM_FAILGOAL.FANO = MSTEQM.FANO  -- 같은 설비 (없으면 라인 목표)
    WHERE MSTEQM.FACTORYCD = '07'  -- 2공장 설비
      AND MSTEQM.USEYN = 'Y'  -- 사용 설비
      AND MSTEQM.LINECD = $LINECD  -- 선택 작업장
      AND MSTEQM.EQMTP = $EQMTP  -- 선택 공정(설비구분)
      AND MSTEQM.EQMGROUP1 = $EQMGROUP1  -- 선택 라인(설비대분류)
    ORDER BY MSTEQM.FANO;

    DROP TEMPORARY TABLE IF EXISTS TMP_WORK;
    DROP TEMPORARY TABLE IF EXISTS TMP_EQM;

-- *****************************************************************************

  WHEN 'LIST_EQM_PART' THEN -- 탭3 설비별 고장부위 현황, 출력물 S0503 (공무작업일지 작성 수리의 고장부위별 수리시간, 비중 = 라인 또는 설비 고장시간 대비)

    -- 설비·고장부위별 수리시간(분): 공무작업일지를 작성한 수리(EQMREP.WORKTP 있음) 중 수리종료된 건, 고장부위 없으면 ''
    DROP TEMPORARY TABLE IF EXISTS TMP_PART;
    CREATE TEMPORARY TABLE TMP_PART (
      FANO     VARCHAR(50)    NOT NULL,
      FAILPART VARCHAR(20)    NOT NULL,
      PARTMIN  DECIMAL(20, 2) NOT NULL,
      PRIMARY KEY (FANO, FAILPART)
    );

    INSERT INTO TMP_PART (FANO, FAILPART, PARTMIN)
    SELECT EQMREP.EQMCD,
           EQMREP.FAILPART,
           SUM(TIMESTAMPDIFF(MINUTE, EQMREP.REPSTIME, EQMREP.REPETIME))
    FROM EQMREP
    INNER JOIN TMP_EQM
      ON TMP_EQM.FANO = EQMREP.EQMCD  -- 선택 라인 설비의 수리만
    WHERE EQMREP.EQMREPTP = 'EQM01'  -- 설비 수리
      AND EQMREP.WORKTP <> ''  -- 공무작업일지를 작성한 수리
      AND EQMREP.REPETIME >= EQMREP.REPSTIME  -- 수리종료된 건 (수리종료가 비었거나 수리시작보다 앞이면 제외)
      AND EQMREP.REPSTIME >= _$FROMDATE  -- 수리시작일이 집계 시작일부터
      AND EQMREP.REPSTIME < _$NEXTDATE  -- 수리시작일이 집계 종료일까지
    GROUP BY EQMREP.EQMCD, EQMREP.FAILPART;

    SET _$SUMNON = (SELECT SUM(PARTMIN) FROM TMP_PART);

    -- 1) 총 라인: 고장부위별 수리시간과 라인 고장시간 대비 비중(%)
    SELECT FAILPART,
           IF(FAILPART = '', '고장부위 미입력', GPCD('FM303', FAILPART)) AS FAILPARTNM,
           CAST(SUM(PARTMIN) AS SIGNED) AS PARTMIN,
           CAST(TRUNCATE(SUM(PARTMIN) / 60, 0) AS SIGNED) AS PARTHR,
           CAST(ROUND(SUM(PARTMIN) / _$SUMNON * 100, 1) AS DOUBLE) AS PARTRATE,
           CAST(TRUNCATE(_$SUMNON / 60, 0) AS SIGNED) AS TOTHR
    FROM TMP_PART
    WHERE PARTMIN > 0  -- 수리시간 있는 고장부위만
    GROUP BY FAILPART
    ORDER BY FAILPART = '', FAILPART;

    -- 2) 설비별: 고장부위 이력이 있는 설비만, 고장부위별 수리시간과 설비 고장시간 대비 비중(%)
    SELECT MSTEQM.FANO,
           MSTEQM.EQMNM,
           PART_SUM.FAILPART,
           IF(PART_SUM.FAILPART = '', '고장부위 미입력', GPCD('FM303', PART_SUM.FAILPART)) AS FAILPARTNM,
           CAST(PART_SUM.PARTMIN AS SIGNED) AS PARTMIN,
           CAST(TRUNCATE(PART_SUM.PARTMIN / 60, 0) AS SIGNED) AS PARTHR,
           CAST(ROUND(PART_SUM.PARTMIN / PART_SUM.EQMMIN * 100, 1) AS DOUBLE) AS PARTRATE,
           CAST(TRUNCATE(PART_SUM.EQMMIN / 60, 0) AS SIGNED) AS TOTHR,
           CONCAT(_$LINETITLE, ' 설비별 고장부위 현황') AS TITLE
    FROM MSTEQM
    INNER JOIN (
      SELECT FANO,
             FAILPART,
             PARTMIN,
             SUM(PARTMIN) OVER (PARTITION BY FANO) AS EQMMIN
      FROM TMP_PART
      WHERE PARTMIN > 0  -- 수리시간 있는 고장부위만
    ) PART_SUM
      ON PART_SUM.FANO = MSTEQM.FANO  -- 고장부위 이력 있는 설비만
    WHERE MSTEQM.FACTORYCD = '07'  -- 2공장 설비
      AND MSTEQM.USEYN = 'Y'  -- 사용 설비
      AND MSTEQM.LINECD = $LINECD  -- 선택 작업장
      AND MSTEQM.EQMTP = $EQMTP  -- 선택 공정(설비구분)
      AND MSTEQM.EQMGROUP1 = $EQMGROUP1  -- 선택 라인(설비대분류)
    ORDER BY MSTEQM.FANO, PART_SUM.FAILPART = '', PART_SUM.FAILPART;

    DROP TEMPORARY TABLE IF EXISTS TMP_PART;
    DROP TEMPORARY TABLE IF EXISTS TMP_EQM;

-- *****************************************************************************

  WHEN 'LIST_LINE_FAIL' THEN -- 탭4 월별 라인 고장현황, 출력물 S0504 (조회년월 1일~말일, 라인 = 작업장·공정·라인, 비가동·고장건수 = 호출 수리, 가동 = 매칭 생산라인 작업시작~작업종료)

    IF IFNULL($SDATE, '') NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' OR IFNULL($EDATE, '') NOT REGEXP '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' THEN  -- 조회년월 시작일·종료일이 날짜 형식이 아니면 오류
      CALL COMERR('조회년월을 선택하세요.');
      LEAVE PROC;
    END IF;

    IF $SDATE > $EDATE THEN  -- 시작일이 종료일보다 늦으면 오류
      CALL COMERR('조회년월 시작일이 종료일보다 늦습니다.');
      LEAVE PROC;
    END IF;

    SET _$NEXTDATE = DATE_FORMAT(DATE_ADD($EDATE, INTERVAL 1 DAY), '%Y-%m-%d');

    -- 2공장 사용 설비가 있는 라인별 비가동시간·고장건수·가동시간·목표 (작업장 없는 설비·외주처 작업장 제외)
    SELECT LINE.LINECD,
           LINE.EQMTP,
           LINE.EQMGROUP1,
           CONCAT(MSTLINE.LINENM, CHAR(10),
                  GPCD('FM100', LINE.EQMTP), ' ', GPCD('FM113', LINE.EQMGROUP1), CHAR(10),
                  '(', LINE.FAILCNT, '건)') AS GUBUN,
           CAST(TRUNCATE(LINE.NONMIN / 60, 0) AS SIGNED) AS NONHR,
           CAST(IF(LINE_WORK.WORKMIN > 0, ROUND(LINE.NONMIN / LINE_WORK.WORKMIN * 100, 2), 0) AS DOUBLE) AS NONRATE,  -- 가동시간 없으면 0% (전 라인 점유율 선 연결)
           CAST(ROUND(LINE_WORK.WORKMIN / 60, 1) AS DOUBLE) AS WORKHR,
           CAST(MSTEQM_FAILGOAL_LINE.GOALRATE AS DOUBLE) AS GOALRATE,
           CONCAT(LEFT($SDATE, 4), '년 ', CAST(SUBSTRING($SDATE, 6, 2) AS UNSIGNED), '월 월별 라인 설비 고장율 현황') AS TITLE
    FROM (
      -- 라인별 비가동(분)·고장건수: 라인 설비의 호출 수리 중 수리종료된 건 (수리시작일 기준, 없으면 0)
      SELECT MSTEQM.LINECD,
             MSTEQM.EQMTP,
             MSTEQM.EQMGROUP1,
             IFNULL(SUM(TIMESTAMPDIFF(MINUTE, EQMREP.REPSTIME, EQMREP.REPETIME)), 0) AS NONMIN,
             COUNT(EQMREP.EQMREPKEY) AS FAILCNT
      FROM MSTEQM
      LEFT JOIN EQMREP
        ON EQMREP.EQMCD = MSTEQM.FANO  -- 설비 수리
       AND EQMREP.EQMREPTP = 'EQM01'  -- 설비 수리
       AND EQMREP.EQMCALLKEY <> ''  -- 호출로 시작된 수리
       AND EQMREP.REPETIME >= EQMREP.REPSTIME  -- 수리종료된 건 (수리종료가 비었거나 수리시작보다 앞이면 제외)
       AND EQMREP.REPSTIME >= $SDATE  -- 수리시작일이 조회년월 1일부터
       AND EQMREP.REPSTIME < _$NEXTDATE  -- 수리시작일이 조회년월 말일까지
      WHERE MSTEQM.FACTORYCD = '07'  -- 2공장 설비
        AND MSTEQM.USEYN = 'Y'  -- 사용 설비
        AND MSTEQM.LINECD <> ''  -- 작업장 있는 설비
      GROUP BY MSTEQM.LINECD, MSTEQM.EQMTP, MSTEQM.EQMGROUP1
    ) LINE
    LEFT JOIN (
      -- 라인별 가동(분) = 라인 설비에 매칭된 생산라인들의 가동시간 합
      SELECT PRD_LINE.LINECD,
             PRD_LINE.EQMTP,
             PRD_LINE.EQMGROUP1,
             SUM(PRD_WORK.WORKMIN) AS WORKMIN
      FROM (
        -- 라인별 매칭 생산라인 (같은 생산라인은 한 번만)
        SELECT DISTINCT MSTEQM.LINECD,
               MSTEQM.EQMTP,
               MSTEQM.EQMGROUP1,
               MSTEQM_MATCH.EQMCD
        FROM MSTEQM_MATCH
        INNER JOIN MSTEQM
          ON MSTEQM.FANO = MSTEQM_MATCH.FANO  -- 매칭 설비
        WHERE MSTEQM.FACTORYCD = '07'  -- 2공장 설비
          AND MSTEQM.USEYN = 'Y'  -- 사용 설비
          AND MSTEQM.LINECD <> ''  -- 작업장 있는 설비
      ) PRD_LINE
      INNER JOIN (
        -- 생산라인별 가동(분): 작업시작 순으로 앞 작업들의 가장 늦은 작업종료 이후 시간만 더함 (겹치는 작업시간은 한 번만)
        SELECT WORK_ORD.EQMCD,
               SUM(TIMESTAMPDIFF(MINUTE, GREATEST(WORK_ORD.WORKSTIME, IFNULL(WORK_ORD.PREVETIME, WORK_ORD.WORKSTIME)),
                                         GREATEST(WORK_ORD.WORKETIME, IFNULL(WORK_ORD.PREVETIME, WORK_ORD.WORKETIME)))) AS WORKMIN
        FROM (
          SELECT PRDWORK.EQMCD,
                 PRDWORK.WORKSTIME,
                 PRDWORK.WORKETIME,
                 MAX(PRDWORK.WORKETIME) OVER (PARTITION BY PRDWORK.EQMCD
                                             ORDER BY PRDWORK.WORKSTIME, PRDWORK.WORKETIME, PRDWORK.PRDWORKKEY
                                             ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS PREVETIME
          FROM PRDWORK
          WHERE PRDWORK.WORKDATE BETWEEN $SDATE AND $EDATE  -- 작업일자가 조회년월 안
            AND PRDWORK.WORKETIME > PRDWORK.WORKSTIME  -- 작업종료가 작업시작보다 뒤인 작업만 (미종료·잘못된 시간 제외)
            AND PRDWORK.EQMCD IN (SELECT EQMCD FROM MSTEQM_MATCH)  -- 설비와 매칭된 생산라인만
        ) WORK_ORD
        GROUP BY WORK_ORD.EQMCD
      ) PRD_WORK
        ON PRD_WORK.EQMCD = PRD_LINE.EQMCD  -- 매칭 생산라인 가동시간
      GROUP BY PRD_LINE.LINECD, PRD_LINE.EQMTP, PRD_LINE.EQMGROUP1
    ) LINE_WORK
      ON LINE_WORK.LINECD = LINE.LINECD  -- 같은 작업장
     AND LINE_WORK.EQMTP = LINE.EQMTP  -- 같은 공정
     AND LINE_WORK.EQMGROUP1 = LINE.EQMGROUP1  -- 같은 라인
    LEFT JOIN MSTEQM_FAILGOAL_LINE
      ON MSTEQM_FAILGOAL_LINE.SYEAR = LEFT($SDATE, 4)  -- 조회년도 라인 목표 (없으면 화면 기본 목표)
     AND MSTEQM_FAILGOAL_LINE.LINECD = LINE.LINECD  -- 같은 작업장
     AND MSTEQM_FAILGOAL_LINE.EQMTP = LINE.EQMTP  -- 같은 공정
     AND MSTEQM_FAILGOAL_LINE.EQMGROUP1 = LINE.EQMGROUP1  -- 같은 라인
    INNER JOIN MSTLINE
      ON MSTLINE.LINECD = LINE.LINECD  -- 작업장 (작업장 콤보와 같은 2공장 사내 사용 작업장만)
     AND MSTLINE.FACTORYCD = '07'  -- 2공장 작업장
     AND MSTLINE.USEYN = 'Y'  -- 사용 작업장
     AND MSTLINE.EDT = ''  -- 종료 안 된 작업장
     AND MSTLINE.OSCCUSTCD = ''  -- 외주처 작업장 제외
    ORDER BY LINE.LINECD, LINE.EQMTP, LINE.EQMGROUP1;

-- *****************************************************************************
END CASE;

END
