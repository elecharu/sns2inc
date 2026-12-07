// 2026-12-07 [출하검사 등록] 출하성적서 - 현대·기아 UF-PJ-00101 양식의 검사성적서(을지, 갑지에 다 못 담은 검사항목을 이어서). R03.Create 가 만든다.
// 양식은 R04.Designer.cs (받은자료 엑셀 '일상검사성적서_을'을 그대로 그림). 여기서는 C_ 칸에 이름으로 값만 넣는다.
// MES 에서 관리하지 않는 칸(관리구분·X/R/Cp·확인)은 빈칸
using System;
using System.Data;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    public partial class R04 : XtraReport
    {
        public const int ItemRowCount = 21;   // 을지의 검사항목 줄 수 (양식 줄 수)

        // 디자이너용 (빈 양식)
        public R04()
        {
            InitializeComponent();
            RptCommon.LockLabels(this);
        }

        /// offset: 이 장이 시작하는 검사항목 번호(0부터)
        public void SET_DATA(DataSet ds, int offset, int pageNo, int totalPages)
        {
            DataRow head = ds.Tables[0].Rows[0];
            RptCommon.SetCell(this, "C_DATE", RptCommon.DateText(head, "yyyy-MM-dd"));
            RptCommon.SetCell(this, "C_PAGE", "PAGE : " + pageNo + " / " + totalPages);

            DataTable items = ds.Tables[1];
            for (int i = 0; i < ItemRowCount; i++)
            {
                int idx = offset + i;
                if (idx >= items.Rows.Count)
                {
                    break;
                }

                DataRow r = items.Rows[idx];
                string row = "C_R" + (i + 1).ToString("00") + "_";
                RptCommon.SetCell(this, row + "NO", (idx + 1).ToString());
                RptCommon.SetCell(this, row + "STD", RptCommon.Value(r, "STDNM"));
                RptCommon.SetCell(this, row + "SPEC", RptCommon.Value(r, "STDJUDGE"));
                RptCommon.SetCell(this, row + "JUDGE", RptCommon.Value(r, "JUDGE"));
                RptCommon.FillX(this, row, RptCommon.XValues(r), RptCommon.MaxX);
            }
        }
    }
}
