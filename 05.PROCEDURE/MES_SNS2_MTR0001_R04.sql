CREATE DEFINER=`root`@`%` 
PROCEDURE `MES_SNS2`.`MTR0001_R04`(
-- *****************************************************************************
-- Comment: 설비부품 발주관리 (발주헤더·상세 조회)
-- Create:  2026-10-12  생성    한성수
-- Modify:  2026-10-14          한성수  발주헤더·상세 분리 조회 및 발주서 출력(CALL_RPT) 추가
--          2026-10-15          한성수  발주서 출력 부서명·직위 보완 및 사원 조인 오류 방지
--          2026-12-02          한성수  2공장(07)·생기팀(44F30) 발주 기준 고정 및 총금액 추가
--          2026-12-09          한성수  입고상태(미납·분납·완납)·입고수량·입고부족 색상 추가, 미사용 파라미터 정리
--          2026-12-11          한성수  발주서 출력·총금액에서 취소 품목 제외
--          2026-12-21          한성수  전체 취소 발주 입고상태 '취소' 구분 및 취소 발주·품목 회색 배경 표시
--          2026-12-31          한성수  발주 테이블 MTRREQ·MTRREQD 전환, 승인자·승인일시 추가, 발주서 거래처별 출력 및 납기·비고 ERP 발주 연결, 미등록 품목 표시
-- *****************************************************************************
  IN $SDATE           VARCHAR(10),
  IN $EDATE           VARCHAR(10),
  IN $CUSTCD          VARCHAR(20),
  IN $REQNO           VARCHAR(20),

-- *****************************************************************************
  IN $CALLTYPE        VARCHAR(50),
  IN $KEYWORD         VARCHAR(1000)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************

  CASE $CALLTYPE
  -- *****************************************************************************

  WHEN 'LIST_MTRREQ' THEN -- 생기팀 발주헤더 목록 조회 (INC 2공장)

    SELECT LEFT(MTRREQ.REQDATE, 10) AS REQDATE,
           MTRREQ.REQNO,
           CASE
             WHEN ODR_AMT.REMAINCNT = 0 THEN '완납'  -- 미입고 잔량 남은 품목 없음
             WHEN COALESCE(ODR_AMT.SUMINQTY, 0) = 0 THEN '미납'
             ELSE '분납'
           END AS INSTTNM,
           CONCAT(COALESCE(MSTCUST.CUSTNM, ODR_AMT.CUSTCD, ''),
                  IF(ODR_AMT.CUSTCNT > 1, CONCAT(' 외 ', ODR_AMT.CUSTCNT - 1, '곳'), '')) AS CUSTNM,  -- 거래처는 품목별 지정
           COALESCE(REQEMP.EMPNM, NULLIF(CAST(MTRREQ.REQEMPID AS CHAR), '0'), '') AS REQEMPNM,
           COALESCE(ADMEMP.EMPNM, NULLIF(CAST(MTRREQ.ADMID AS CHAR), '0'), '') AS ADMEMPNM,
           COALESCE(LEFT(MTRREQ.ADMDT, 19), '') AS ADMDT,
           COALESCE(ODR_AMT.TOTAMT, 0) AS TOTAMT
    FROM MTRREQ
    LEFT JOIN (
      SELECT MTRREQD.REQNO,
             MIN(CASE WHEN COALESCE($CUSTCD, '') = '' OR MTRREQD.CUSTCD = $CUSTCD THEN MTRREQD.CUSTCD END) AS CUSTCD,  -- 대표 거래처 (거래처 조회 시 그 거래처)
             COUNT(DISTINCT MTRREQD.CUSTCD) AS CUSTCNT,  -- 거래처 수
             SUM(MTRREQD.REQAMT) AS TOTAMT,
             SUM(INSUM.INQTY) AS SUMINQTY,  -- MES 입고수량 합
             SUM(COALESCE(MTRREQD.REQQTY, 0) > COALESCE(INSUM.INQTY, 0)) AS REMAINCNT  -- 미입고 잔량 남은 품목 수
      FROM MTRREQD
      LEFT JOIN (
        SELECT INOUT_EQMPARTS.MTRODRKEY,
               INOUT_EQMPARTS.MTRODRSEQ,
               SUM(INOUT_EQMPARTS.INOUTQTY) AS INQTY
        FROM INOUT_EQMPARTS
        WHERE INOUT_EQMPARTS.INOROUT = 'IN'
        GROUP BY INOUT_EQMPARTS.MTRODRKEY, INOUT_EQMPARTS.MTRODRSEQ
      ) INSUM ON INSUM.MTRODRKEY = MTRREQD.REQNO  -- 입고이력의 발주번호·순번 = REQNO·REQSEQ
             AND INSUM.MTRODRSEQ = MTRREQD.REQSEQ
      GROUP BY MTRREQD.REQNO
    ) ODR_AMT ON ODR_AMT.REQNO = MTRREQ.REQNO
    LEFT JOIN MSTCUST ON MSTCUST.CUSTCD = ODR_AMT.CUSTCD
    LEFT JOIN MSTEMP REQEMP ON REQEMP.EMPID = CAST(MTRREQ.REQEMPID AS CHAR)
    LEFT JOIN MSTEMP ADMEMP ON ADMEMP.EMPID = CAST(MTRREQ.ADMID AS CHAR)
    WHERE MTRREQ.FACTORYCD = '07'  -- INC 2공장 고정
      AND MTRREQ.REQDEPT = '44F30'  -- 생산기술보전팀 발주만
      AND (COALESCE($SDATE, '') = '' OR MTRREQ.REQDATE >= $SDATE)
      AND (COALESCE($EDATE, '') = '' OR MTRREQ.REQDATE < DATE_ADD($EDATE, INTERVAL 1 DAY))
      AND (COALESCE($CUSTCD, '') = '' OR ODR_AMT.CUSTCD IS NOT NULL)
    ORDER BY MTRREQ.REQDATE DESC, MTRREQ.REQNO DESC;

  -- *****************************************************************************

  WHEN 'LIST_MTRREQD' THEN -- 선택된 발주헤더의 발주상세 목록 조회

    SELECT MTRREQD.REQSEQ,
           COALESCE(MSTCUST.CUSTNM, MTRREQD.CUSTCD) AS CUSTNM,
           COALESCE(MSTITEM.ITEMCG, '') AS ITEMCG,
           COALESCE(MSTITEM.ITEMCD, CAST(MTRREQD.ITEMID AS CHAR), '') AS ITEMCD,  -- 품목마스터에 없으면 품목ID
           IF(MSTITEM.ITEMID IS NULL, '미등록 품목', COALESCE(MSTITEM.ITEMNM, '')) AS ITEMNM,
           COALESCE(MSTITEM.ITEMSPEC, '') AS ITEMSPEC,
           MTRREQD.REQQTY,
           COALESCE(INSUM.INQTY, 0) AS MESINQTY,  -- MES 입고수량 합 (입고상태 판정 근거)
           MTRREQD.REQUP,
           MTRREQD.REQAMT,
           IF(COALESCE(MTRREQD.REQQTY, 0) > COALESCE(INSUM.INQTY, 0), '#FFC7CE', '') AS BACKGROUND  -- 입고 부족 행 빨강 (선택 행 연분홍과 구분)
    FROM MTRREQD
    LEFT JOIN MSTITEM ON MSTITEM.ITEMID = MTRREQD.ITEMID
    LEFT JOIN MSTCUST ON MSTCUST.CUSTCD = MTRREQD.CUSTCD
    LEFT JOIN (
      SELECT INOUT_EQMPARTS.MTRODRSEQ,
             SUM(INOUT_EQMPARTS.INOUTQTY) AS INQTY
      FROM INOUT_EQMPARTS
      WHERE INOUT_EQMPARTS.MTRODRKEY = $REQNO
        AND INOUT_EQMPARTS.INOROUT = 'IN'
      GROUP BY INOUT_EQMPARTS.MTRODRSEQ
    ) INSUM ON INSUM.MTRODRSEQ = MTRREQD.REQSEQ
    WHERE MTRREQD.REQNO = $REQNO
    ORDER BY MTRREQD.REQSEQ ASC;

  -- *****************************************************************************

  WHEN 'CALL_RPT' THEN -- 발주서 출력 리포트 데이터 조회 (거래처별 한 부)

    IF COALESCE($REQNO, '') = '' THEN
      CALL COMERR('출력할 발주를 선택해주세요.');
      LEAVE PROC;
    END IF;

    -- Table 0: 거래처별 발주 헤더 및 공급자(자사)·공급받는자(거래처) 정보
    SELECT MTRREQ.REQNO,
           LEFT(MTRREQ.REQDATE, 10) AS REQDATE,
           COALESCE(LEFT(MTRREQ.ADMDT, 16), '') AS ADMDT, -- 최종 승인일시
           REQCUST.CUSTCD,
           COALESCE(MSTCUST.CUSTNM, REQCUST.CUSTCD) AS CUSTNM, -- 거래처 이름
           MSTCUST.REPRETEL AS CUSTTEL, -- 거래처 전화번호
           MSTCUST.CUSTFAX, -- 거래처 팩스번호
           MSTCUST.REGBUSSNUM AS CUSTBIZNO, -- 거래처 사업자번호
           MSTBDV.BDVBNM_PRT AS COMPANYNM, -- 사업장명 (인쇄용)
           MSTBDV.BDVREGNO AS COMPANYBIZNO, -- 사업장 사업자 번호
           MSTBDV.BDVNMENG AS PRESIDENT, -- 사업장 대표자명 (PRESIDENT 컬럼과 값이 서로 바뀐거 같지만 우선 데이터 상 BDVNMENG로 진행)
           MSTBDV.ADDR_PRT AS COMPANYADDR, -- 사업장 주소(인쇄용)
           MSTBDV.REPRETEL AS COMPANYTEL, -- 사업장 대표전화
           MSTBDV.FAXNO AS COMPANYFAX, -- 사업장 대표Fax
           IF(MSTEMP.EMPNM IS NULL,
              COALESCE(NULLIF(CAST(MTRREQ.REQEMPID AS CHAR), '0'), ''),
              CONCAT_WS(' ', MSTDEPT.DEPTNM,
                CONCAT('(', CONCAT_WS(' ', MSTEMP.EMPNM, NULLIF(GPCD('HR151', MSTEMP.POSBC), ''), NULLIF(TRIM(MSTEMP.MOBILE), '')), ')'))) AS EMPINFO, -- 부서명 (사원명 직위 휴대폰)
           COALESCE(REQCUST.EXPDATE, '') AS EXPDATE, -- 납기일자 (거래처 품목 중 가장 빠른 날짜)
           COALESCE(REQCUST.REMARK, '') AS REMARK -- 업체 요청 사항
    FROM MTRREQ
    INNER JOIN (
      SELECT COALESCE(MTRREQD.CUSTCD, '') AS CUSTCD,
             MIN(MTRREQD.REQSEQ) AS MINSEQ,
             MIN(LEFT(MTRODRD.EXPDATE, 10)) AS EXPDATE,
             GROUP_CONCAT(DISTINCT NULLIF(TRIM(MTRODR.REMARK), '') SEPARATOR ', ') AS REMARK
      FROM MTRREQD
      LEFT JOIN MTRODRD ON MTRODRD.REQNO = MTRREQD.REQNO  -- 납기·비고는 요청번호·순번이 같은 ERP 발주에서 (취소 제외)
                       AND MTRODRD.REQSEQ = MTRREQD.REQSEQ
                       AND COALESCE(MTRODRD.MTRODRSTT, '') <> 'MM110900'
      LEFT JOIN MTRODR ON MTRODR.MTRODRKEY = MTRODRD.MTRODRKEY
      WHERE MTRREQD.REQNO = $REQNO
      GROUP BY COALESCE(MTRREQD.CUSTCD, '')
    ) REQCUST
    LEFT JOIN MSTCUST ON MSTCUST.CUSTCD = REQCUST.CUSTCD
    LEFT JOIN MSTFACTORY ON MSTFACTORY.FACTORYCD = MTRREQ.FACTORYCD
    LEFT JOIN MSTBDV ON MSTBDV.BDVCD = MSTFACTORY.BDVCD
    LEFT JOIN MSTEMP ON MSTEMP.EMPID = CAST(MTRREQ.REQEMPID AS CHAR)
    LEFT JOIN MSTDEPT ON MSTDEPT.DEPTCD = MSTEMP.DEPTCD
    WHERE MTRREQ.REQNO = $REQNO
    ORDER BY REQCUST.MINSEQ;

    -- Table 1: 발주 품목 디테일 목록 (CUSTCD로 거래처별 발주서에 나눔)
    SELECT COALESCE(MTRREQD.CUSTCD, '') AS CUSTCD,
           IF(MSTITEM.ITEMID IS NULL, CONCAT('미등록 품목 (', COALESCE(MTRREQD.ITEMID, ''), ')'), MSTITEM.ITEMNM) AS ITEMNM,
           MSTITEM.ITEMSPEC,
           COALESCE(NULLIF(GPCD('DM150', MTRREQD.UMCD), ''), GPCD('DM150', MSTITEM.ITEMUNIT), 'EA') AS ITEMUNIT,
           MTRREQD.REQUP AS PRICE,
           MTRREQD.REQQTY AS QTY,
           MTRREQD.REQAMT AS AMT,
           COALESCE(ODRD.REMARK, '') AS REMARK
    FROM MTRREQD
    LEFT JOIN MSTITEM ON MSTITEM.ITEMID = MTRREQD.ITEMID
    LEFT JOIN (
      SELECT MTRODRD.REQSEQ,
             GROUP_CONCAT(DISTINCT NULLIF(TRIM(MTRODRD.REMARK), '') SEPARATOR ', ') AS REMARK
      FROM MTRODRD
      WHERE MTRODRD.REQNO = $REQNO
        AND COALESCE(MTRODRD.MTRODRSTT, '') <> 'MM110900'
      GROUP BY MTRODRD.REQSEQ
    ) ODRD ON ODRD.REQSEQ = MTRREQD.REQSEQ
    WHERE MTRREQD.REQNO = $REQNO
    ORDER BY MTRREQD.REQSEQ ASC;

  -- *****************************************************************************
  ELSE
    CALL COMERR('파라미터값을 확인해주세요.');
    LEAVE PROC;
  -- *****************************************************************************
  END CASE;

END
