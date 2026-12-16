using System;
using System.Data;
using ITSLIB;

namespace TMLPRINT
{
    /// <summary>
    /// 2026-12-16 병행가동(ERP·MES 같이 사용) 동안 MES 공정이동표에 "( 테 스 트 용 )" 표시
    ///   공통코드 GLOBAL / TESTPRINT 의 참조1(REF01) = 'Y' 이고 사용(USEYN) = 'Y' 이면 표시, 없거나 그 밖이면 안 함
    ///   병행가동이 끝나면 REF01 을 'N' 으로 바꾸면 됨 (exe 재배포 필요 없음)
    ///   적용 양식: PRD_1(생산실적·불량), PRD_4(잔량), MTR_2(재고), MTR_3(외주입고), MTR_6(납품·유상사급 납품),
    ///             거래명세서 SAL_1(출하, 제목 칸 안), MTR_1(유상사급 납품, 위 여백). 각 양식 위 여백(TopMargin)의 lbl_TEST
    ///   로트마다 양식을 만들므로 1분 동안은 읽은 값을 다시 씀
    /// </summary>
    public static class TestMark
    {
        private static bool _on;
        private static DateTime _readTime = DateTime.MinValue;

        public static bool On()
        {
            if ((DateTime.Now - _readTime).TotalSeconds < 60) return _on;

            try
            {
                DataSet ds = ItsMaria.Query("SELECT REF01 FROM COMTYPE WHERE GPCD = 'GLOBAL' AND TPCD = 'TESTPRINT' AND USEYN = 'Y';");
                _on = ds != null && ds.Tables.Count > 0 && ItsData.GetText(ds.Tables[0], 0, "REF01").Trim().ToUpper() == "Y";
            }
            catch
            {
                _on = false;
            }
            _readTime = DateTime.Now;
            return _on;
        }
    }
}