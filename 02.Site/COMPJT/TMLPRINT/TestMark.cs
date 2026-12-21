using System;
using System.Data;
using ITSLIB;
using DevExpress.XtraReports.UI;

namespace TMLPRINT
{
    /// <summary>
    /// 2026-12-16 병행가동(ERP·MES 같이 사용) 동안 MES 공정이동표에 "( 테 스 트 용 )" 표시
    ///   공통코드 GLOBAL / TESTPRINT 의 참조1(REF01) = 'Y' 이고 사용(USEYN) = 'Y' 이면 표시, 없거나 그 밖이면 안 함
    ///   2026-12-17 표시 방식을 제목 위 글씨(lbl_TEST)에서 용지 전체 대각선 워터마크로 바꿈 → Apply(this)
    ///   병행가동이 끝나면 REF01 을 'N' 으로 바꾸면 됨 (exe 재배포 필요 없음)
    ///   적용 양식: PRD_1(생산실적·불량), PRD_4(잔량), MTR_2(재고), MTR_3(외주입고), MTR_6(납품·유상사급 납품),
    ///             거래명세서 SAL_1(출하), MTR_1(유상사급 납품),
    ///             2026-12-21 MTR_4(외주반출증·발주서), MTR_5(사업장간이동 재고이동표). 각 양식 생성자에서 TestMark.Apply(this)
    ///   로트마다 양식을 만들므로 1분 동안은 읽은 값을 다시 씀
    /// </summary>
    public static class TestMark
    {
        private static bool _on;
        private static DateTime _readTime = DateTime.MinValue;

        /// <summary>병행가동 중이면 양식에 "테스트용" 워터마크(대각선, 연한 회색)를 넣는다. 양식 생성자에서 Apply(this)</summary>
        public static void Apply(XtraReport rpt)
        {
            if (!On()) return;
            rpt.Watermark.Text = "테 스 트 용";
            rpt.Watermark.Font = new System.Drawing.Font("맑은 고딕", 90F, System.Drawing.FontStyle.Bold);
            rpt.Watermark.ForeColor = System.Drawing.Color.Gray;
            rpt.Watermark.TextTransparency = 200;   // 0(진함) ~ 255(투명). 뒤의 글자·표가 읽히도록 연하게
            rpt.Watermark.TextDirection = DevExpress.XtraPrinting.Drawing.DirectionMode.ForwardDiagonal;
            rpt.Watermark.ShowBehind = false;
        }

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