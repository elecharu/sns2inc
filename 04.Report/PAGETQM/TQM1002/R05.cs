// 2026-12-07 [출하검사 등록] 출하성적서 - GM 양식 INSPECTION REPORT (A) 갑지(첫 장). 이어서 R06(DIMENSIONAL REPORT, 검사항목)을 만든다.
// 양식은 R05.Designer.cs (받은자료 GM 엑셀 '1723갑지'를 그대로 그림). 여기서는 C_ 칸에 이름으로 값만 넣는다.
// MES 에서 관리하지 않는 칸(LOT No·LOT Size·Sample Size·구분 체크·검토 서명)은 빈칸 (구분은 모두 □)
// 프로시저 TQM1002_R01 PRINT 결과: Tables[0] 머리, Tables[1] 검사항목 (R01 과 같다)
using System;
using System.Collections.Generic;
using System.Data;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    public partial class R05 : XtraReport
    {
        // 디자이너용 (빈 양식)
        public R05()
        {
            InitializeComponent();
            RptCommon.LockLabels(this);
        }

        /// 검사 1건의 장들: 갑지 1장 + 을지(검사항목) 1장 이상
        public static List<XtraReport> Create(DataSet ds)
        {
            int count = ds.Tables[1].Rows.Count;
            int total = 1 + Math.Max(1, (count + R06.ItemRowCount - 1) / R06.ItemRowCount);

            List<XtraReport> pages = new List<XtraReport>();
            R05 first = new R05();
            first.SET_DATA(ds, total);
            pages.Add(first);

            for (int p = 1; p < total; p++)
            {
                R06 next = new R06();
                next.SET_DATA(ds, (p - 1) * R06.ItemRowCount, p + 1, total);
                pages.Add(next);
            }
            return pages;
        }

        public void SET_DATA(DataSet ds, int totalPages)
        {
            DataRow head = ds.Tables[0].Rows[0];
            RptCommon.SetCell(this, "C_DATE", RptCommon.DateText(head, "MMM dd, yyyy"));
            RptCommon.SetCell(this, "C_PAGE", "  Page No.  1 of " + totalPages);
            RptCommon.SetCell(this, "C_EMPNM", RptCommon.Value(head, "EMPNM"));
            RptCommon.SetCell(this, "C_WRITER", RptCommon.Value(head, "EMPNM"));
            RptCommon.SetCell(this, "C_APRVEMPNM", RptCommon.Value(head, "APRVEMPNM"));
            RptCommon.SetCell(this, "C_MODELCD", RptCommon.Value(head, "MODELCD"));
            RptCommon.SetCell(this, "C_ITEMNM", RptCommon.Value(head, "ITEMNM"));
            RptCommon.SetCell(this, "C_ITEMCD", RptCommon.Value(head, "ITEMCD"));

            // 종합판정 불합격이면 NOK, 아니면 OK
            bool nok = RptCommon.Value(head, "FINALJUDGE") == "N";
            RptCommon.SetCell(this, "C_OK", (nok ? "□" : "■") + " 합   격 OK");
            RptCommon.SetCell(this, "C_NOK", (nok ? "■" : "□") + " 불합격 NOK");
        }
    }
}
