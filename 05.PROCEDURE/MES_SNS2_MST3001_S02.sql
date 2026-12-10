CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST3001_S02(
-- *****************************************************************************
-- Comment: 외주처 소모품 불출이력 조회 (불출증 OSCCONSUM_RELEASE_FORM 의 불출·수령·확정 이력을 소모품 단위로 한 번에)
--          불출 상태별 색: 불출 = 연노랑, 수령 = 초록·흰 글씨, 수령확정 = 하늘색 (MST3001_R06 수령확정 화면과 같은 수령·확정 색)
-- Create:  2026-12-01 : 김영철
-- *****************************************************************************
  IN $SDATE               VARCHAR(100),   -- 불출일자 시작
  IN $EDATE               VARCHAR(100),   -- 불출일자 끝
  IN $EQMCD               VARCHAR(100),   -- 라인 (빈 값 = 전체)
-- *****************************************************************************
  IN $CALLTYPE            VARCHAR(100)
)
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
  CASE $CALLTYPE
-- *****************************************************************************

  WHEN 'SEL_HISTORY' THEN -- 불출증 상세(소모품 단위) + 불출·수령·확정 정보

    SELECT CASE
             WHEN OSCCONSUM_RELEASE_FORM.CONFIRMDATE <> '' THEN '수령확정'
             WHEN OSCCONSUM_RELEASE_FORM.RECIEVEDATE <> '' THEN '수령'
             ELSE '불출'
           END AS STATUSNM,
           OSCCONSUM_RELEASE_FORM.RELEASEKEY,
           OSCCONSUM_RELEASE_FORM.RELEASEDATE,
           OSCCONSUM_RELEASE_FORM.EQMCD,
           IFNULL(MSTLINE_EQM.EQMNM, OSCCONSUM_RELEASE_FORM.EQMCD) AS EQMNM,
           MSTITEM.ITEMCD,
           MSTITEM.ITEMNM,
           MSTITEM.ITEMSPEC,
           OSCCONSUM_RELEASE_FORM_DETAIL.RELQTY,
           IF(OSCCONSUM_RELEASE_FORM.RECIEVEDATE = '', NULL, OSCCONSUM_RELEASE_FORM_DETAIL.RECQTY) AS RECQTY,   -- 수령 전이면 빈칸
           IFNULL(MSTEMP1.EMPNM, OSCCONSUM_RELEASE_FORM.EMPCD_RELEASE) AS EMPNM_RELEASE,
           IFNULL(MSTEMP2.EMPNM, OSCCONSUM_RELEASE_FORM.EMPCD_RECIEVE) AS EMPNM_RECIEVE,
           OSCCONSUM_RELEASE_FORM.RECIEVEDATE,
           IFNULL(MSTEMP3.EMPNM, OSCCONSUM_RELEASE_FORM.EMPCD_CONFIRM) AS EMPNM_CONFIRM,
           OSCCONSUM_RELEASE_FORM.CONFIRMDATE,
           CASE  -- 상태별 색 : 불출 = 연노랑, 수령 = 초록, 수령확정 = 하늘색
             WHEN OSCCONSUM_RELEASE_FORM.CONFIRMDATE <> '' THEN 'SKYBLUE'
             WHEN OSCCONSUM_RELEASE_FORM.RECIEVEDATE <> '' THEN 'GREEN'
             ELSE '#FFF2CC'
           END AS BACKGROUND,
           IF(OSCCONSUM_RELEASE_FORM.CONFIRMDATE = '' AND OSCCONSUM_RELEASE_FORM.RECIEVEDATE <> '', 'WHITE', '') AS FOREGROUND
    FROM OSCCONSUM_RELEASE_FORM
    INNER JOIN OSCCONSUM_RELEASE_FORM_DETAIL
            ON OSCCONSUM_RELEASE_FORM_DETAIL.RELEASEKEY = OSCCONSUM_RELEASE_FORM.RELEASEKEY
    LEFT JOIN MSTITEM
           ON MSTITEM.ITEMID = OSCCONSUM_RELEASE_FORM_DETAIL.ITEMID
    LEFT JOIN MSTLINE_EQM
           ON MSTLINE_EQM.EQMCD = OSCCONSUM_RELEASE_FORM.EQMCD
    LEFT JOIN MSTEMP AS MSTEMP1
           ON MSTEMP1.EMPCD = OSCCONSUM_RELEASE_FORM.EMPCD_RELEASE
    LEFT JOIN MSTEMP AS MSTEMP2
           ON MSTEMP2.EMPCD = OSCCONSUM_RELEASE_FORM.EMPCD_RECIEVE
    LEFT JOIN MSTEMP AS MSTEMP3
           ON MSTEMP3.EMPCD = OSCCONSUM_RELEASE_FORM.EMPCD_CONFIRM
    WHERE OSCCONSUM_RELEASE_FORM.RELEASEDATE BETWEEN $SDATE AND $EDATE
      AND (IFNULL($EQMCD, '') = '' OR OSCCONSUM_RELEASE_FORM.EQMCD = $EQMCD)
    ORDER BY OSCCONSUM_RELEASE_FORM.RELEASEDATE DESC,
             OSCCONSUM_RELEASE_FORM.RELEASEKEY DESC,
             MSTITEM.ITEMCD;

  -- *****************************************************************************

  END CASE;

END
