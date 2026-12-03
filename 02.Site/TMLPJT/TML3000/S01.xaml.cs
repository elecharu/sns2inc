using System;
using System.Collections.Generic;
using System.Data;
using System.Windows.Input;
using ITSLIB;

namespace TML3000
{
    /// <summary>
    /// // 2026-12-03 [로트별 재고조회] 웹 PRD4001_S02 와 같은 조회(창고·품목유형·키워드, 2공장 현재고 > 0) +
    /// 고른 로트(체크, 체크가 없으면 선택한 행)의 공정이동표·소라벨 출력. 출력은 생산실적등록(TML2010 R01)과 같은 방식
    /// - 공정이동표: 실적로트(사내·외주) → TMLPRINT.PRD_1 (PRINT_MOVE), 실적로트가 아닌 재고(구매입고 자재 등) → TMLPRINT.MTR_2 (PRINT_MTR, 원자재 납품등록과 같은 양식)
    /// - 소라벨: 사내 실적로트만 → TMLPRINT.PRD_2(MAGNA) / PRD_3(일반) 를 A4 라벨지 PRD_A4 로 (PRINT_LABEL)
    /// 프로시저 TML3000_S01
    /// </summary>
    public partial class S01 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();   // 조회조건·출력설정
        ItsModelGrid MODEL_G1 = new ItsModelGrid();     // 로트별 재고

        public S01()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.FieldType("PRINT", ItsEnums.FieldTypes.String);
            MODEL_S1.FieldType("LABELPRINT", ItsEnums.FieldTypes.String);
            MODEL_S1.InitData();

            MODEL_G1.Binding(GRID_G1);

            // 프린터 목록 (TMLMAIN 프린터 설정과 같은 방식)
            CMB_PRINT.ItemClear();
            CMB_LABELPRINT.ItemClear();
            foreach (string printer in ItsPrinter.GetPrinterList())
            {
                CMB_PRINT.AddItem(printer, printer);
                CMB_LABELPRINT.AddItem(printer, printer);
            }
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            MODEL_S1.SetValue("PRINTCNT", 1);
            MODEL_S1.SetValue("PRINT", ItsPrinter.BarcodePrintName);
            MODEL_S1.SetValue("LABELPRINT", ItsPrinter.BarcodePrintName);
            TXT_KEYWORD.SetFocus();
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            if (commandName == "SEARCH")
            {
                ItsMaria.Set("TML3000_S01", "LIST_COMLOT");
                ItsMaria.AddOne("WARECD", MODEL_S1.GetText("WARECD"));
                ItsMaria.AddOne("ITEMCG", MODEL_S1.GetText("ITEMCG"));
                ItsMaria.AddOne("KEYWORD", MODEL_S1.GetText("KEYWORD"));
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G1.SetData(ds.Tables[0]);
            }
            else if (commandName == "PRINT_MOVE")
            {   // 공정이동표: 실적로트는 PRD_1 (발행매수만큼), 그 밖의 재고는 MTR_2 (발행매수만큼)
                List<int> rows = TargetRows();
                if (rows.Count == 0)
                {
                    ShowMessageBox("", "공정이동표를 발행할 로트를 선택하세요.");
                    return;
                }

                int copies = (int)MODEL_S1.GetDecimal("PRINTCNT");
                if (copies < 1)
                {
                    ShowMessageBox("", "발행매수를 1 이상 입력하세요.");
                    return;
                }

                string printer = MODEL_S1.GetText("PRINT") != "" ? MODEL_S1.GetText("PRINT") : ItsPrinter.BarcodePrintName;
                List<TMLPRINT.PRD_1> reports = new List<TMLPRINT.PRD_1>(); // 모아서 한 번에 인쇄 (인쇄작업 1개)
                DataTable dtMtr = null;                                    // 실적로트가 아닌 재고 (MTR_2)
                int printed = 0;

                foreach (int row in rows)
                {
                    string lotKey = MODEL_G1.GetText(row, "LOTKEY");
                    bool isMtr = MODEL_G1.GetText(row, "RSTTP") == "";

                    ItsMaria.Set("TML3000_S01", isMtr ? "PRINT_MTR" : "PRINT_MOVE");
                    ItsMaria.AddOne("LOTKEY", lotKey);
                    ItsMaria.AddOne("WARECD", MODEL_G1.GetText(row, "WARECD"));
                    DataSet ds = ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", ItsMaria.ErrMessage);
                        return;
                    }

                    if (ds.Tables[0].Rows.Count == 0)
                    {
                        ShowMessageBox("", "공정이동표 정보가 없습니다.\n- 로트번호: " + lotKey);
                        return;
                    }

                    for (int i = 0; i < copies; i++)
                    {
                        if (isMtr)
                        {
                            if (dtMtr == null) dtMtr = ds.Tables[0].Clone();
                            dtMtr.ImportRow(ds.Tables[0].Rows[0]);
                        }
                        else
                        {
                            reports.Add(new TMLPRINT.PRD_1(ds, false));
                        }
                    }
                    printed++;
                }

                try
                {
                    if (reports.Count > 0) TMLPRINT.PRD_1.PrintDirect(reports, printer);
                    if (dtMtr != null) new TMLPRINT.MTR_2(dtMtr).PrintDirect(printer);
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "공정이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
                    return;
                }

                ShowMessageBox("", "공정이동표 " + printed + "건을 발행했습니다.");
            }
            else if (commandName == "PRINT_LABEL")
            {   // 소라벨(해외 수출): 사내 실적로트만. 양식은 프로시저가 정함 (MAGNA → PRD_2, 일반 → PRD_3), A4 라벨지 4칸 PRD_A4
                List<int> rows = TargetRows();
                if (rows.Count == 0)
                {
                    ShowMessageBox("", "소라벨을 발행할 로트를 선택하세요.");
                    return;
                }

                int copies = (int)MODEL_S1.GetDecimal("PRINTCNT");
                if (copies < 1)
                {
                    ShowMessageBox("", "발행매수를 1 이상 입력하세요.");
                    return;
                }

                string printer = MODEL_S1.GetText("LABELPRINT") != "" ? MODEL_S1.GetText("LABELPRINT") : ItsPrinter.BarcodePrintName;
                List<ItsReport> reports = new List<ItsReport>(); // 모아서 한 번에 인쇄 (인쇄작업 1개)
                int printed = 0;
                int skipped = 0;
                foreach (int row in rows)
                {
                    if (MODEL_G1.GetText(row, "RSTTP") != "P")
                    {
                        skipped++;   // 사내 실적로트가 아니면 소라벨 대상 아님
                        continue;
                    }

                    ItsMaria.Set("TML3000_S01", "PRINT_LABEL");
                    ItsMaria.AddOne("LOTKEY", MODEL_G1.GetText(row, "LOTKEY"));
                    DataSet ds = ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", ItsMaria.ErrMessage);
                        return;
                    }

                    // 로트 하나 = 한 열(같은 라벨 위·아래 2장), 발행매수만큼 열을 반복 (PRD_A4)
                    for (int i = 0; i < copies; i++)
                    {
                        if (ItsData.GetText(ds.Tables[0], 0, "LABELTP") == "MAGNA")
                        {
                            reports.Add(new TMLPRINT.PRD_2(ds.Tables[0]));
                        }
                        else
                        {
                            reports.Add(new TMLPRINT.PRD_3(ds.Tables[0]));
                        }
                    }
                    printed++;
                }

                if (printed == 0)
                {
                    ShowMessageBox("", "소라벨은 사내 생산실적 로트만 출력할 수 있습니다.\n(구분이 '사내생산'인 로트를 선택하세요.)");
                    return;
                }

                try
                {
                    TMLPRINT.PRD_A4.PrintDirect(reports, printer);
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "소라벨 출력에 실패했습니다. 라벨프린터를 확인해주세요.\n" + ex.Message);
                    return;
                }

                ShowMessageBox("", "소라벨 " + printed + "건을 발행했습니다." + (skipped > 0 ? "\n(사내 실적로트가 아닌 " + skipped + "건은 제외)" : ""));
            }
        }

        // 발행 대상 행: 체크한 행(화면 순서대로), 체크한 행이 없으면 선택한 행
        private List<int> TargetRows()
        {
            List<int> rows = new List<int>();
            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                if (MODEL_G1.IsChecked(i)) rows.Add(i);
            }

            if (rows.Count == 0 && MODEL_G1.Rows.Count > 0 && MODEL_G1.CurrentIndex >= 0)
            {
                rows.Add(MODEL_G1.CurrentIndex);
            }
            return rows;
        }
    }
}
