CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.MST0001_R07(
-- *****************************************************************************
-- Comment: 사원관리
-- Create: 2026-08-31 13:00 : 김영철
-- Modify:
-- *****************************************************************************

  IN $BDVCD                    VARCHAR(20),      -- 사업장
  IN $FACTORYCD               VARCHAR(20),      -- 공장
  IN $EMPNM                   VARCHAR(20),      -- 사원명
  IN $DEPTCD                  VARCHAR(20),      -- 부서
  IN $STATBC                  VARCHAR(20),      -- 진행상태

 -- *****************************************************************************

 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************\
  DECLARE _$EMPCD         VARCHAR(20);
-- *****************************************************************************
CASE $CALLTYPE
-- *****************************************************************************
-- 사원명부 조회
WHEN 'LIST_EMP' THEN

  SELECT
    EMPID
    , EMPCD
    , EMPNM
    , EMPTP
    , BIRTHDT
    , GENDERTP
    , A.BDVCD
    , A.FACTORYCD
    , DEPTCD
    , WORKTP
    , POSBC
    , DUTYBC
    , STATBC
    , EMAIL
    , MOBILE
    , DEPTTEL
    , OLDEMPCD
    , LEAVEDATE
    , EMPSTT
  FROM MSTEMP AS A
  LEFT JOIN MSTFACTORY AS B ON A.FACTORYCD = B.FACTORYCD
  LEFT JOIN MSTCOMPANY AS C ON B.COMPANYCD = C.COMPANYCD
  WHERE A.FACTORYCD LIKE CONCAT('%', $FACTORYCD, '%')
    AND A.BDVCD LIKE CONCAT('%', $BDVCD, '%')
    AND A.DEPTCD LIKE CONCAT('%', $DEPTCD, '%')
    AND A.STATBC LIKE CONCAT('%', $STATBC, '%')
    AND A.EMPNM LIKE CONCAT('%', $EMPNM, '%')
  ORDER BY A.EMPCD, A.BDVCD, A.FACTORYCD, A.DEPTCD, A.STATBC;

-- ****************************************************************************
END CASE;  END