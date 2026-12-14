CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.SYS0001_R05(
-- *****************************************************************************
-- Comment: 권한코드관리
-- Create: 2025-03-27 이대규
-- *****************************************************************************
 IN $AUTCD VARCHAR(10),     -- 권한코드
 IN $AUTNM VARCHAR(100),    -- 권한명
 IN $SORTNO DECIMAL(20, 0), -- 정렬순서
 IN $BDVYN VARCHAR(1),      -- 사업장변경
 IN $DEPYN VARCHAR(1),      -- 부서변경
 IN $REMARK VARCHAR(1000),  -- 비고
-- *****************************************************************************
 IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- SET @DEBUGLOGYN = 'Y';
-- *****************************************************************************

-- DECLARE _$V01 VARCHAR(1000);

-- ****************************************************************************
CASE $CALLTYPE
-- * ***************************************************************************
WHEN 'LIST_SYSAUT' THEN

  SELECT SYSAUT.AUTCD, 
    SYSAUT.AUTNM, 
--     SYSAUT.BDVYN,
    SYSAUT.SORTNO, 
--     SYSAUT.DEPYN, 
    SYSAUT.REMARK
    FROM SYSAUT
    WHERE (SYSAUT.AUTCD LIKE CONCAT('%', $AUTCD, '%')
      AND SYSAUT.AUTNM LIKE CONCAT('%', $KEYWORD, '%')
      OR SYSAUT.BDVYN LIKE CONCAT('%', $KEYWORD, '%')
      OR SYSAUT.DEPYN LIKE CONCAT('%', $KEYWORD, '%')
      OR SYSAUT.REMARK LIKE CONCAT('%', $KEYWORD, '%')
      )
    ORDER BY SORTNO;

-- * ***************************************************************************
WHEN 'ADD_SYSAUT' THEN

  IF EXISTS ( SELECT AUTCD FROM SYSAUT WHERE AUTCD = $AUTCD ) THEN
    CALL COMERR('이미 추가된 권한코드입니다.');
    LEAVE PROC;
  END IF;

  INSERT INTO SYSAUT (
    AUTCD, AUTNM, SORTNO, -- BDVYN, DEPYN, 
    REMARK
    ) 
  VALUES (
    $AUTCD, $AUTNM, $SORTNO, -- $BDVYN, $DEPYN, 
    $REMARK
  );

-- ****************************************************************************
WHEN 'DEL_SYSAUT' THEN

  IF $AUTCD = 'ALL' THEN
    CALL COMERR('ALL 권한은 삭제할 수 없습니다.');
    LEAVE PROC;
  END IF;

  DELETE SYSAUT
    FROM SYSAUT
    WHERE SYSAUT.AUTCD = $AUTCD;

-- ****************************************************************************
WHEN 'UP_SYSAUT' THEN

  UPDATE SYSAUT SET 
    SYSAUT.AUTCD  = $AUTCD, 
    SYSAUT.AUTNM  = $AUTNM,
    SYSAUT.SORTNO = $SORTNO,
--     SYSAUT.BDVYN  = $BDVYN, 
--     SYSAUT.DEPYN  = $DEPYN, 
    SYSAUT.REMARK = $REMARK
    WHERE SYSAUT.AUTCD = $AUTCD;

-- ****************************************************************************
END CASE;  END