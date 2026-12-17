using System;
using System.Collections.Generic;
using System.Data;
using DevExpress.XtraReports.UI;
using DevExpress.XtraPrinting;
using ITSLIB;

namespace TMLPRINT
{
    /// <summary>
    /// // 2026-12-04 잔량 공정이동표 (A4 세로). 재고 LOT 1개당 1장. 생산실적등록(TML2010_R01)·외주 콤비 실적 등록(TML1010_R03) 잔량발행, 로트별 재고조회(TML3000_S01)
    /// ds = TML3000_S01 PRINT_REMAIN 결과
    ///      Tables[0] 머리 (ITEMCD, ITEMNM, ITEMSPEC, HEATNO, HEATLOTKEY, WARENM, PRINTEMPNM, PRINTTIME, LOTKEY, UNITNM, INQTY, OUTQTY, STOCKQTY)
    ///      Tables[1] 최근 20건 상세정보 (IOTPNM, DETAILNM, IODATE, INQTY, OUTQTY, BALQTY, RELNM, EMPNM) 최근 것이 위
    /// 양식은 PRD_4.Designer.cs
    /// </summary>
    public partial class PRD_4 : ITSLIB.ItsReport
    {
        public PRD_4()
        {
            InitializeComponent();
        }

        public PRD_4(DataSet ds) : this()
        {
            DataTable head = ds.Tables[0];

            // 2026-12-16 병행가동 동안 제목 위 "( 테 스 트 용 )" (공통코드 GLOBAL/TESTPRINT REF01 = Y)
            TestMark.Apply(this);   // 2026-12-17 병행가동 동안 용지 전체에 "테 스 트 용" 워터마크 (공통코드 GLOBAL/TESTPRINT REF01 = Y)

            this.C_ITEMCD.Text = ItsData.GetText(head, 0, "ITEMCD");
            this.C_ITEMNM.Text = ItsData.GetText(head, 0, "ITEMNM");
            this.C_ITEMSPEC.Text = ItsData.GetText(head, 0, "ITEMSPEC");
            this.C_HEATNO.Text = ItsData.GetText(head, 0, "HEATNO");
            this.C_HEATLOTKEY.Text = ItsData.GetText(head, 0, "HEATLOTKEY");
            this.C_WARENM.Text = ItsData.GetText(head, 0, "WARENM");
            this.C_PRINTEMPNM.Text = ItsData.GetText(head, 0, "PRINTEMPNM");
            this.C_PRINTTIME.Text = ItsData.GetText(head, 0, "PRINTTIME");

            this.bar_LOTKEY.Text = ItsData.GetText(head, 0, "LOTKEY");
            this.C_LOTKEY.Text = ItsData.GetText(head, 0, "LOTKEY");
            this.C_UNITNM.Text = ItsData.GetText(head, 0, "UNITNM");
            this.C_INQTY.Text = ItsData.GetText(head, 0, "INQTY");
            this.C_OUTQTY.Text = ItsData.GetText(head, 0, "OUTQTY");
            this.C_STOCKQTY.Text = ItsData.GetText(head, 0, "STOCKQTY");

            this.lbl_PRINT.Text = (ItsData.GetText(head, 0, "PRINTEMPNM") + " " + ItsData.GetText(head, 0, "PRINTTIME")).Trim();

            // 상세정보가 하나도 없으면 머리가 안 찍히므로 빈 줄 1개를 둔다
            DataTable detail = ds.Tables[1].Copy();
            if (detail.Rows.Count == 0) detail.Rows.Add(detail.NewRow());
            this.DataSource = detail;
        }

        // 확인창·미리보기 없이 지정한 프린터로 바로 인쇄
        public void PrintDirect(string printerName)
        {
            this.ShowPrintMarginsWarning = false;
            this.ShowPrintStatusDialog = false;
            this.CreateDocument();
            PrintToolBase tool = new PrintToolBase(this.PrintingSystem);
            tool.Print(printerName);
        }

        // 여러 장을 문서 하나로 합쳐 한 번에 인쇄 (인쇄작업 1개)
        public static void PrintDirect(List<PRD_4> reports, string printerName)
        {
            if (reports == null || reports.Count == 0)
            {
                return;
            }

            PRD_4 first = reports[0];
            first.ShowPrintMarginsWarning = false;
            first.ShowPrintStatusDialog = false;
            first.CreateDocument();
            for (int i = 1; i < reports.Count; i++)
            {
                reports[i].CreateDocument();
                first.Pages.AddRange(reports[i].Pages);
            }

            PrintToolBase tool = new PrintToolBase(first.PrintingSystem);
            tool.Print(printerName);
        }
    }
}
