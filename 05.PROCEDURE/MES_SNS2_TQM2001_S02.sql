CREATE DEFINER = 'root'@'%'
PROCEDURE MES_SNS2.TQM2001_S02(
-- *****************************************************************************
-- Comment: 부적합 폐기출고 조회 (품질팀)
--          ) LIST: 부적합 판정(TQM2001_R01 사내불량 폐기, TQM2001_S01 외주불량 확정)이 자동으로 만든 기타출고(불량폐기, COMOUT.OUTTP 99)
--            기타출고 메뉴(LOT1002_S01)는 기타출고 화면(LOT1002_R02)에서 등록한 것만 보여주므로 부적합 판정이 만든 출고는 여기서 본다
--            부적합 판정과의 연결은 TQMJUDGE.ETCOUTKEY = COMOUT.OUTKEY
-- Create: 2026-12-09 김영철
-- *****************************************************************************
  IN $SDATE VARCHAR(10),          -- 출고일자 시작
  IN $EDATE VARCHAR(10),          -- 출고일자 종료
  IN $ITEMCG VARCHAR(100),        -- 품목유형 (공통코드 DM100)
  IN $ITEMID VARCHAR(100),        -- 품목ID
-- *****************************************************************************
  IN $CALLTYPE VARCHAR(50), IN $KEYWORD VARCHAR(1000))
PROC: BEGIN -- @CALLEMP, @CALLPRG, @CALLHOST, @CALLIP, @CALLMAC
-- *****************************************************************************
CASE $CALLTYPE
-- ****************************************************************************
WHEN 'LIST' THEN  -- 부적합 판정이 만든 불량폐기 출고

  IF IFNULL($SDATE, '') = '' OR IFNULL($EDATE, '') = '' THEN
    CALL COMERR('출고일자를 입력하세요.');
    LEAVE PROC;
  END IF;

  SELECT
      COMOUT.OUTKEY                                            -- 출고키
    , COMOUT.OUTDATE                                           -- 출고일자
    , COMOUT.RTIME                                             -- 등록일시
    , COMOUT.WARECD                                            -- 출고창고코드
    , IFNULL(MSTWARE.WARENM, COMOUT.WARECD) AS WARENM          -- 출고창고
    , COMOUTLOT.ETCTP                                          -- 출고구분 (공통코드 ETCTP)
    , TQMJUDGE.JUDGEDATE                                       -- 판정일자
    , TQMJUDGE.JUDGETP                                         -- 판정유형 (공통코드 JUDGETP)
    , TQMJUDGE.JUDGEBADTP                                      -- 불량구분 (공통코드 JUDGEBADTP)
    , IFNULL(MSTBAD.BADNM, '') AS BADNM                        -- 불량명
    , IFNULL(TQMJUDGE.OSCCUSTCD, '') AS OSCCUSTCD              -- 외주처코드
    , IFNULL(MSTCUST.CUSTNM, '') AS OSCCUSTNM                  -- 외주처명
    , MSTITEM.ITEMCG                                           -- 품목유형
    , MSTITEM.ITEMCD                                           -- 품목코드
    , MSTITEM.ITEMNM                                           -- 품명
    , MSTITEM.ITEMSPEC                                         -- 규격
    , COMOUTLOT.LOTKEY                                         -- 로트번호
    , COMOUTLOT.OUTQTY                                         -- 출고수량
    , IFNULL(MSTEMP.EMPNM, '') AS EMPNM                        -- 처리자
    , COMOUT.REMARK                                            -- 사유
    , TQMJUDGE.JUDGEKEY                                        -- 판정키
  FROM COMOUT
  INNER JOIN COMOUTLOT
          ON COMOUTLOT.OUTKEY = COMOUT.OUTKEY
  INNER JOIN TQMJUDGE
          ON TQMJUDGE.ETCOUTKEY = COMOUT.OUTKEY
  LEFT JOIN MSTITEM
         ON MSTITEM.ITEMID = COMOUT.ITEMID
  LEFT JOIN MSTWARE
         ON MSTWARE.WARECD = COMOUT.WARECD
  LEFT JOIN MSTBAD
         ON MSTBAD.BADCD = TQMJUDGE.BADCD
  LEFT JOIN MSTCUST
         ON MSTCUST.CUSTCD = TQMJUDGE.OSCCUSTCD
  LEFT JOIN MSTEMP
         ON MSTEMP.EMPCD = COMOUT.EMPCD
  WHERE COMOUT.OUTTP = '99'
    AND COMOUT.OUTDATE BETWEEN $SDATE AND $EDATE
    AND MSTITEM.ITEMCG LIKE CONCAT(IFNULL($ITEMCG, ''), '%')
    AND COMOUT.ITEMID LIKE CONCAT(IFNULL($ITEMID, ''), '%')
  ORDER BY COMOUT.OUTDATE, COMOUT.OUTKEY, COMOUTLOT.LOTKEY;

-- ****************************************************************************
END CASE;  END
