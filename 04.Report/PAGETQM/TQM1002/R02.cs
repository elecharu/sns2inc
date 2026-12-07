// 2026-12-07 [출하검사 등록] 출하성적서 - 영문 단일 표 양식 (STELLANTIS, BPC). 출하검사 1건 = 1장 이상 (검사항목이 ItemRowCount 보다 많으면 장을 늘린다)
// 양식은 R02.Designer.cs (받은자료 STELLANTIS/BPC 엑셀 출하성적서를 그대로 그림). 여기서는 C_ 칸에 이름으로 값만 넣는다.
// MES 에서 관리하지 않는 칸(No 풍선번호·SC 특별특성·Revision Number·Remark)은 빈칸
// 프로시저 TQM1002_R01 PRINT 결과: Tables[0] 머리, Tables[1] 검사항목 (R01 과 같다)
using System;
using System.Collections.Generic;
using System.Data;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    public partial class R02 : XtraReport
    {
        public const int ItemRowCount = 17;   // 한 장의 검사항목 줄 수 (양식 줄 수)
        private const int TemplateX = 5;      // 양식의 측정치 칸 수 (X 1~5)

        // 디자이너용 (빈 양식)
        public R02()
        {
            InitializeComponent();
            RptCommon.LockLabels(this);
        }

        /// 검사 1건의 장들 (검사항목이 많으면 여러 장)
        public static List<XtraReport> Create(DataSet ds)
        {
            List<XtraReport> pages = new List<XtraReport>();
            int count = ds.Tables[1].Rows.Count;
            int offset = 0;
            do
            {
                R02 page = new R02();
                page.SET_DATA(ds, offset);
                pages.Add(page);
                offset += ItemRowCount;
            } while (offset < count);
            return pages;
        }

        public void SET_DATA(DataSet ds, int offset)
        {
            DataRow head = ds.Tables[0].Rows[0];
            RptCommon.SetCell(this, "C_DATE", RptCommon.DateText(head, "yyyy-MM-dd"));
            RptCommon.SetCell(this, "C_ITEMNM", "Part Name : " + RptCommon.Value(head, "ITEMNM"));
            RptCommon.SetCell(this, "C_ITEMCD", "Part Number : " + RptCommon.Value(head, "ITEMCD"));
            RptCommon.SetCell(this, "C_REVNUM", "Revision Number : ");   // 고객 도면 리비전은 MES 에서 관리하지 않아 빈칸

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
                string row = "C_R" + (i + 1).ToString("00") + "_";
                int idx = offset + i;
                if (idx >= items.Rows.Count)
                {
                    break;
                }

                DataRow r = items.Rows[idx];
                string std = RptCommon.Value(r, "STDNM");
                string spec = RptCommon.Value(r, "STDJUDGE");
                RptCommon.SetCell(this, row + "STD", spec == "" ? std : (std == "" ? spec : std + "\n" + spec));

                string judge = RptCommon.Value(r, "JUDGE");
                RptCommon.SetCell(this, row + "OK", judge == "OK" ? "OK" : "");
                RptCommon.SetCell(this, row + "NOK", judge == "NG" ? "NOK" : "");

                RptCommon.FillX(this, row, RptCommon.XValues(r), sampleCount);
            }
        }
    }
}
