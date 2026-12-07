// 2026-12-07 [출하검사 등록] 출하성적서 - 현대·기아 UF-PJ-00101 양식 (이원정공 HMC, 일진하이솔루스, 동희하이테크)의 검사성적서(갑지, 첫 장).
// 검사항목이 갑지 줄 수(ItemRowCount)보다 많으면 이어서 R04(을지)를 만든다. 쪽 번호는 'PAGE : n / 전체'.
// 양식은 R03.Designer.cs (받은자료 엑셀 '일상검사성적서_갑'을 그대로 그림). 여기서는 C_ 칸에 이름으로 값만 넣는다.
// MES 에서 관리하지 않는 칸(발행번호·검사목적 체크·CAVITY수·관리구분·X/R/Cp·확인)은 빈칸. 검사목적은 모두 □ 로 둔다.
// 프로시저 TQM1002_R01 PRINT 결과: Tables[0] 머리, Tables[1] 검사항목 (R01 과 같다)
using System;
using System.Collections.Generic;
using System.Data;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    public partial class R03 : XtraReport
    {
        public const int ItemRowCount = 15;   // 갑지의 검사항목 줄 수 (양식 줄 수)

        // 디자이너용 (빈 양식)
        public R03()
        {
            InitializeComponent();
            RptCommon.LockLabels(this);
        }

        /// 검사 1건의 장들: 갑지 1장 + (항목이 넘치면) 을지 여러 장
        public static List<XtraReport> Create(DataSet ds)
        {
            int count = ds.Tables[1].Rows.Count;
            int extra = Math.Max(0, count - ItemRowCount);
            int total = 1 + (extra + R04.ItemRowCount - 1) / R04.ItemRowCount;

            List<XtraReport> pages = new List<XtraReport>();
            R03 first = new R03();
            first.SET_DATA(ds, total);
            pages.Add(first);

            for (int p = 1; p < total; p++)
            {
                R04 next = new R04();
                next.SET_DATA(ds, ItemRowCount + (p - 1) * R04.ItemRowCount, p + 1, total);
                pages.Add(next);
            }
            return pages;
        }

        public void SET_DATA(DataSet ds, int totalPages)
        {
            DataRow head = ds.Tables[0].Rows[0];
            RptCommon.SetCell(this, "C_DATE", RptCommon.DateText(head, "yyyy-MM-dd"));
            RptCommon.SetCell(this, "C_MODELCD", RptCommon.Value(head, "MODELCD"));
            RptCommon.SetCell(this, "C_EONO", RptCommon.Value(head, "EONO"));
            RptCommon.SetCell(this, "C_ITEMCD", RptCommon.Value(head, "ITEMCD"));
            RptCommon.SetCell(this, "C_ITEMNM", RptCommon.Value(head, "ITEMNM"));
            RptCommon.SetCell(this, "C_EMPNM", RptCommon.Value(head, "EMPNM"));
            RptCommon.SetCell(this, "C_APRVEMPNM", RptCommon.Value(head, "APRVEMPNM"));
            RptCommon.SetCell(this, "C_NOTE", RptCommon.Value(head, "QTY_TXT"));
            RptCommon.SetCell(this, "C_PAGE", "PAGE : 1 / " + totalPages);
            // 종합판정 불합격이면 기각, 아니면 승인
            RptCommon.SetCell(this, "C_APRVMARK", RptCommon.Value(head, "FINALJUDGE") == "N"
                ? "□ 승인   ■ 기각   □ 기타 (          )"
                : "■ 승인   □ 기각   □ 기타 (          )");

            DataTable items = ds.Tables[1];
            for (int i = 0; i < ItemRowCount && i < items.Rows.Count; i++)
            {
                DataRow r = items.Rows[i];
                string row = "C_R" + (i + 1).ToString("00") + "_";
                RptCommon.SetCell(this, row + "NO", (i + 1).ToString());
                RptCommon.SetCell(this, row + "STD", RptCommon.Value(r, "STDNM"));
                RptCommon.SetCell(this, row + "SPEC", RptCommon.Value(r, "STDJUDGE"));
                RptCommon.SetCell(this, row + "JUDGE", RptCommon.Value(r, "JUDGE"));
                RptCommon.FillX(this, row, RptCommon.XValues(r), RptCommon.MaxX);
            }
        }
    }
}
