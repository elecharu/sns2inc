// 2026-12-07 [출하검사 등록] 출하성적서 - GM 양식 DIMENSIONAL REPORT (검사항목). R05(갑지) 다음 장으로 R05.Create 가 만든다.
// 양식은 R06.Designer.cs (받은자료 GM 엑셀 '1723을지(1)'을 그대로 그림). 여기서는 C_ 칸에 이름으로 값만 넣는다.
// MES 에서 관리하지 않는 칸(ITEM 도면 풍선번호·MATH DATA·EWO/ECL·도면일자·CAVITY·제조일·서명일)은 빈칸
using System;
using System.Collections.Generic;
using System.Data;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    public partial class R06 : XtraReport
    {
        public const int ItemRowCount = 18;   // 한 장의 검사항목 줄 수 (양식 줄 수)
        private const int TemplateX = 5;      // 양식의 측정치 칸 수 (1~5)

        // 디자이너용 (빈 양식)
        public R06()
        {
            InitializeComponent();
            RptCommon.LockLabels(this);
        }

        /// offset: 이 장이 시작하는 검사항목 번호(0부터)
        public void SET_DATA(DataSet ds, int offset, int pageNo, int totalPages)
        {
            DataRow head = ds.Tables[0].Rows[0];
            RptCommon.SetCell(this, "C_PAGE", pageNo + " of " + totalPages);
            RptCommon.SetCell(this, "C_DATE", "DATE OF STUDY: " + RptCommon.DateText(head, "MMM dd, yyyy"));
            RptCommon.SetCell(this, "C_ITEMCD", "PART NUMBER: " + RptCommon.Value(head, "ITEMCD"));
            RptCommon.SetCell(this, "C_ITEMNM", "PART NAME: " + RptCommon.Value(head, "ITEMNM"));

            DataTable items = ds.Tables[1];
            int sampleCount = RptCommon.SampleCount(items, TemplateX);
            List<string> prefixes = new List<string>();
            prefixes.Add("C_HX");
            for (int i = 1; i <= ItemRowCount; i++)
            {
                prefixes.Add("C_R" + i.ToString("00") + "_X");
            }
            RptCommon.LayoutX(this, prefixes, TemplateX, sampleCount);

            for (int i = 0; i < ItemRowCount; i++)
            {
                int idx = offset + i;
                if (idx >= items.Rows.Count)
                {
                    break;
                }

                DataRow r = items.Rows[idx];
                string row = "C_R" + (i + 1).ToString("00") + "_";
                RptCommon.SetCell(this, row + "STD", RptCommon.Value(r, "STDNM"));
                RptCommon.SetCell(this, row + "SPEC", RptCommon.Value(r, "STDJUDGE"));
                RptCommon.FitFont(RptCommon.Find(this, row + "SPEC"));

                string judge = RptCommon.Value(r, "JUDGE");
                RptCommon.SetCell(this, row + "OK", judge == "OK" ? "OK" : "");
                RptCommon.SetCell(this, row + "NOK", judge == "NG" ? "NOT OK" : "");

                RptCommon.FillX(this, row, RptCommon.XValues(r), sampleCount);
            }
        }
    }
}
