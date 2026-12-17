using System;
using System.Drawing;
using System.Collections;
using System.Collections.Generic;
using System.ComponentModel;
using DevExpress.XtraReports.UI;
using DevExpress.XtraPrinting;
using System.Data;
using ITSLIB;

namespace TMLPRINT
{
    /// <summary>
    /// // 2026-11-06 [생산실적등록] 공정이동표 (A4). TML2010_R01 작업완료 후 양품로트·불량로트 각 1장 출력
    /// ds = TML2010_R01 PRINT_MOVE 결과
    ///      Tables[0] 생산품·생산정보·생산로트 (ITEMCD, ITEMNM, ITEMSPEC, HEATNO, HEATLOTKEY, PRDDATE, EMPNM, RSTTIME,
    ///                LOTKEY, LINENM, PRCNM, EQMNM, UNITNM, GOODQTY, BADQTY, BADTPNM, PRINTEMPNM, PRINTTIME)
    ///      Tables[1] 로트추적 (NO, ITEMCD, LINENM, PRCNM, LOTKEY) 현공정 생산로트 → 이전 공정 → 원소재 순
    /// isBad = true 면 불량로트: 수량은 불량수량, 제목 뒤에 "(불량 대분류)"
    /// 2026-12-02 불량은 불량유형(불량코드)별로 한 장씩 (PRINT_MOVE PRINTTP = BAD + BADCD), 맨 위 불량유형 줄 = BADTYPENM(불량명-중분류명)
    /// 2026-12-03 Tables[0] 에 TITLENOTE 가 있으면 제목 뒤에 괄호로 (잔량발행: 공 정 이 동 표 (잔량))
    /// </summary>
    public partial class PRD_1 : ITSLIB.ItsReport
    {
        public PRD_1()
        {
            InitializeComponent();
        }

        public PRD_1(DataSet ds, bool isBad)
        {
            InitializeComponent();

            SET_DATA(ds, isBad);
        }

        public void SET_DATA(DataSet ds, bool isBad)
        {
            DataTable head = ds.Tables[0];

            // 2026-12-16 병행가동 동안 제목 위 "( 테 스 트 용 )" (공통코드 GLOBAL/TESTPRINT REF01 = Y)
            TestMark.Apply(this);   // 2026-12-17 병행가동 동안 용지 전체에 "테 스 트 용" 워터마크 (공통코드 GLOBAL/TESTPRINT REF01 = Y)

            this.lbl_TITLE.Text = isBad ? "공 정 이 동 표 (" + ItsData.GetText(head, 0, "BADTPNM") + ")" : "공 정 이 동 표";

            // 2026-12-03 제목 뒤 괄호 글자 (TML2010_R01 잔량발행 = '잔량'). 이 열을 안 주는 화면은 그대로
            string titleNote = head.Columns.Contains("TITLENOTE") ? ItsData.GetText(head, 0, "TITLENOTE") : "";
            if (!isBad && titleNote != "") this.lbl_TITLE.Text = "공 정 이 동 표 (" + titleNote + ")";

            this.C_ITEMCD.Text = ItsData.GetText(head, 0, "ITEMCD");
            this.C_ITEMNM.Text = ItsData.GetText(head, 0, "ITEMNM");
            this.C_ITEMSPEC.Text = ItsData.GetText(head, 0, "ITEMSPEC");
            this.C_EMPNM.Text = ItsData.GetText(head, 0, "EMPNM");
            this.C_HEATNO.Text = ItsData.GetText(head, 0, "HEATNO");
            this.C_HEATLOTKEY.Text = ItsData.GetText(head, 0, "HEATLOTKEY");
            this.C_PRDDATE.Text = ItsData.GetText(head, 0, "PRDDATE");
            this.C_RSTTIME.Text = ItsData.GetText(head, 0, "RSTTIME");

            this.bar_LOTKEY.Text = ItsData.GetText(head, 0, "LOTKEY");

            this.C_LINENM.Text = ItsData.GetText(head, 0, "LINENM");
            this.C_PRCNM.Text = ItsData.GetText(head, 0, "PRCNM");
            this.C_EQMNM.Text = ItsData.GetText(head, 0, "EQMNM");
            this.C_LOTKEY.Text = ItsData.GetText(head, 0, "LOTKEY");
            this.C_UNITNM.Text = ItsData.GetText(head, 0, "UNITNM");
            this.C_QTY.Text = ItsData.GetText(head, 0, isBad ? "BADQTY" : "GOODQTY");

            // 2026-12-02 불량 공정이동표: 맨 위 불량유형 줄(불량명-중분류명), 수량 칸 제목 "불량수량"
            //   양품·잔량은 불량유형 줄을 숨기고 그 아래를 50 올림 (디자이너에서는 불량유형 줄이 있는 모양)
            //   불량유형 값이 없으면(다른 화면: TML6001 반입 등) 불량유형 줄도 숨김
            string badType = head.Columns.Contains("BADTYPENM") ? ItsData.GetText(head, 0, "BADTYPENM") : "";
            if (isBad) this.H_QTY.Text = "불량수량";

            if (isBad && badType != "")
            {
                this.C_BADTYPE.Text = badType;
            }
            else
            {
                const float badTypeHeight = 50F;
                this.tbl_BADTYPE.Visible = false;
                this.tbl_HEAD.TopF -= badTypeHeight;
                this.bar_LOTKEY.TopF -= badTypeHeight;
                this.tbl_LOT.TopF -= badTypeHeight;
                this.tbl_TRACE_HEAD.TopF -= badTypeHeight;
                this.ReportHeader.HeightF -= badTypeHeight;
            }

            this.lbl_PRINT.Text = ItsData.GetText(head, 0, "PRINTEMPNM") + " " + ItsData.GetText(head, 0, "PRINTTIME");

            // 로트추적 (현공정 생산로트가 첫 줄, 원소재가 마지막 줄)
            this.DataSource = ds.Tables[1];
        }

        // 확인창·미리보기 없이 지정한 프린터로 바로 인쇄 (현장 화면은 POP 에서 고른 프린터 ItsPrinter.BarcodePrintName 을 넘김)
        public void PrintDirect(string printerName)
        {
            this.ShowPrintMarginsWarning = false;
            this.ShowPrintStatusDialog = false;
            this.CreateDocument();
            PrintToolBase tool = new PrintToolBase(this.PrintingSystem);
            tool.Print(printerName);
        }

        // 2026-11-19 여러 장(로트·발행매수)을 문서 하나로 합쳐 한 번에 인쇄. 장마다 인쇄하면 인쇄작업이 여러 개라 PDF 로 출력 시 파일이 여러 개 생김
        public static void PrintDirect(List<PRD_1> reports, string printerName)
        {
            if (reports == null || reports.Count == 0)
            {
                return;
            }

            PRD_1 first = reports[0];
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
