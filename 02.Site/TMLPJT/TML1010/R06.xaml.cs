using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Data;
using ITSLIB;
using DevExpress.Xpf.Grid;

namespace TML1010
{
    /// <summary>
    /// 2026-11-16 [유상사급 자재이동] 외주처가 납품등록(R01)한 유상사급 LOT → S&S 사내 이동. 재고 변동 없음 (이동 이력·거래명세서 INVOICETP 05 만)
    /// 이동일자 / 입고창고(사내창고 고정, 표시만) / 바코드 스캔 → 수량 수정 불가 → [등록] [취소], 등록 직후 거래명세서 2장 출력
    /// 프로시저 TML1010_R06 (SCAN_LOT, MOVE_LOT, LIST_INVOICE, DEL_MOVE_LOT). 입고확인은 사내 TML1020 R07
    /// </summary>
    public partial class R06 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();

        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelPanel MODEL_S2 = new ItsModelPanel();   // [거래명세서 발행] 탭 조회조건
        ItsModelGrid MODEL_G3 = new ItsModelGrid();     // [거래명세서 발행] 탭 거래명세서 목록
        ItsModelPanel MODEL_S3 = new ItsModelPanel();   // [이동내역삭제] 탭 조회조건
        ItsModelGrid MODEL_G4 = new ItsModelGrid();     // [이동내역삭제] 탭 이동 목록
        ItsModelGrid MODEL_G5 = new ItsModelGrid();     // [이동내역삭제] 탭 고른 거래명세서의 LOT 목록 (2026-12-02, 체크한 LOT 만 삭제)

        private bool inHouse = false;   // 사내 계정 (외주처를 직접 선택)

        // 생성자
        public R06()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.InitData();
            MODEL_S1.EventValueChanged += MODEL_S1_EventValueChanged;

            MODEL_G1.Binding(GRID_G1);
            MODEL_G1.InitData();

            MODEL_S2.Binding(PANEL_S2);
            MODEL_S2.InitData();
            MODEL_G3.Binding(GRID_G3);
            MODEL_G3.InitData();

            MODEL_S3.Binding(PANEL_S3);
            MODEL_S3.InitData();
            MODEL_G4.Binding(GRID_G4);
            MODEL_G4.InitData();
            MODEL_G4.EventRowChanged += MODEL_G4_EventRowChanged;
            MODEL_G5.Binding(GRID_G5);
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            if (ItsLocalInfo.TMLCUSTCD != "")
            {
                cb_CUSTCD.Value = ItsLocalInfo.TMLCUSTCD.ToString();
                cb_CUSTCD.ReadOnly = true;
            }
            else
            {
                // 2026-11-16 사내 계정: 외주처를 직접 선택
                inHouse = true;
                cb_CUSTCD.ReadOnly = false;
                cb_CUSTCD.Visibility = Visibility.Visible;
            }

            // 출고창고(= 발주입고창고)·입고창고는 첫 바코드 스캔 때 정해짐 (표시만)
            ResetWare();

            MODEL_S1.SetValue("MOVEDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S3.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S3.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            // 2026-12-09 [거래명세서 발행]·[이동내역삭제] 탭 출고처: 로그인 계정에 거래처가 있으면 그 거래처로 고정(수정 불가), 없으면 선택 (비우면 전체 출고처)
            InitSearchCust(pop_CUSTCD_S2);
            InitSearchCust(pop_CUSTCD_S3);

            MODEL_S1.SetValue("SCANLOT", "");

            txt_BARCODE.Focus();
        }

        // 출고창고·입고창고 비움 (스캔한 LOT 가 없을 때. 다음 첫 스캔 때 다시 정함)
        private void ResetWare()
        {
            MODEL_S1.SetValue("OUTWARE", "");
            MODEL_S1.SetValue("INWARE", "");
        }

        // ===== [거래명세서 발행]·[이동내역삭제] 탭 : 자재이동 거래명세서 조회 / 발행 / 삭제 (프로시저 TML1010_R06 LIST_INVOICE, DEL_MOVE_LOT) =====
        // 2026-12-09 발행·삭제 탭 출고처 기본값. Pop 은 탭을 처음 열 때 Loaded 되므로 그 뒤에 값을 넣는다 (먼저 넣으면 'SetPopInfo GPCD is empty')
        private void InitSearchCust(Pop pop)
        {
            if (ItsLocalInfo.TMLCUSTCD == "")
            {
                pop.ReadOnly = false;
                return;
            }

            pop.ReadOnly = true;
            if (pop.FieldName != "")
            {
                SetSearchCust(pop, null);
            }
            else
            {
                pop.Loaded += SetSearchCust;
            }
        }

        private void SetSearchCust(object sender, RoutedEventArgs e)
        {
            Pop pop = sender as Pop;
            pop.Loaded -= SetSearchCust;

            ItsModelPanel modelS = pop == pop_CUSTCD_S2 ? MODEL_S2 : MODEL_S3;
            modelS.SetValue("CUSTCD", ItsLocalInfo.TMLCUSTCD.ToString());
        }

        private void SearchInvoice(ItsModelPanel modelS, ItsModelGrid modelG)
        {
            ItsMaria.Set("TML1010_R06", "LIST_INVOICE");
            ItsMaria.AddOne("CUSTCD", modelS.GetText("CUSTCD"));   // 2026-12-09 탭의 출고처 (비우면 전체)
            ItsMaria.AddOne("SDATE", modelS.GetText("SDATE"));
            ItsMaria.AddOne("EDATE", modelS.GetText("EDATE"));
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            modelG.SetData(ds.Tables[0]);

            // 2026-12-02 [이동내역삭제] 탭 : 아래 LOT 목록도 다시 채움
            if (modelG == MODEL_G4)
            {
                MODEL_G5.Clear();
                if (MODEL_G4.ModelCount > 0)
                {
                    MODEL_G4_EventRowChanged(MODEL_G4.CurrentIndex < 0 ? 0 : MODEL_G4.CurrentIndex);
                }
            }
        }

        // [이동내역삭제] 거래명세서 선택 → 그 거래명세서의 LOT 목록 (2026-12-02)
        private void MODEL_G4_EventRowChanged(int rowIndex)
        {
            MODEL_G5.Clear();
            if (rowIndex < 0 || rowIndex >= MODEL_G4.ModelCount) return;

            ItsMaria.Set("TML1010_R06", "LIST_INVOICE_LOT");
            ItsMaria.AddOne("INVOICEKEY", MODEL_G4.GetText(rowIndex, "INVOICEKEY"));
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            MODEL_G5.SetData(ds.Tables[0]);
        }

        // 조회·발행·삭제 버튼 처리. 처리했으면 true
        private bool EventCommandHistory(string commandName)
        {
            if (commandName == "SEARCH_INVOICE")
            {
                // 현재 보이는 탭 기준으로 조회 (거래명세서 발행 탭 = 1, 이동내역삭제 탭 = 2)
                ItsModelPanel modelS = TAB_MAIN.SelectedIndex == 2 ? MODEL_S3 : MODEL_S2;
                ItsModelGrid modelG = TAB_MAIN.SelectedIndex == 2 ? MODEL_G4 : MODEL_G3;

                if (modelS.GetText("SDATE") == "" || modelS.GetText("EDATE") == "")
                {
                    ShowMessageBox("", "이동일자를 선택하세요.");
                    return true;
                }

                SearchInvoice(modelS, modelG);
                return true;
            }
            else if (commandName == "PRINT_INVOICE_TAB")
            {
                if (MODEL_G3.ModelCount <= 0 || MODEL_G3.CurrentIndex < 0)
                {
                    ShowMessageBox("", "발행할 거래명세서를 선택하세요.");
                    return true;
                }

                PrintInvoice(MODEL_G3.GetText(MODEL_G3.CurrentIndex, "INVOICEKEY"));
                return true;
            }
            else if (commandName == "DEL_INVOICE")
            {
                int cnt = 0;
                for (int i = 0; i < MODEL_G4.ModelCount; i++)
                {
                    if (MODEL_G4.IsChecked(i)) cnt++;
                }
                if (cnt == 0)
                {
                    ShowMessageBox("", "삭제할 이동내역을 체크하세요.");
                    return true;
                }

                ShowMessageBox(commandName, "체크한 이동 " + cnt + "건을 삭제하시겠습니까?");
                return true;
            }
            else if (commandName == "DEL_INVOICE_LOT")
            {
                if (MODEL_G4.ModelCount <= 0 || MODEL_G4.CurrentIndex < 0)
                {
                    ShowMessageBox("", "거래명세서를 선택하세요.");
                    return true;
                }

                int lotCnt = 0;
                decimal lotQty = 0;
                for (int i = 0; i < MODEL_G5.ModelCount; i++)
                {
                    if (!MODEL_G5.IsChecked(i)) continue;
                    lotCnt++;
                    lotQty += MODEL_G5.GetDecimal(i, "LOTQTY");
                }
                if (lotCnt == 0)
                {
                    ShowMessageBox("", "삭제할 LOT 을 체크하세요.");
                    return true;
                }

                ShowMessageBox(commandName, "거래명세번호 " + MODEL_G4.GetText(MODEL_G4.CurrentIndex, "INVOICEKEY") + " 의 LOT " + lotCnt + "개, 총 " + lotQty.ToString("#,0") + " 을(를) 삭제하시겠습니까?");
                return true;
            }

            return false;
        }

        // 삭제 확인 후 처리. 처리했으면 true
        private bool EventMessageHistory(string commandName)
        {
            if (commandName == "DEL_INVOICE_LOT")
            {
                ItsMaria.Set("TML1010_R06", "DEL_INVOICE_LOT");
                ItsMaria.AddOne("INVOICEKEY", MODEL_G4.GetText(MODEL_G4.CurrentIndex, "INVOICEKEY"));
                for (int i = 0; i < MODEL_G5.ModelCount; i++)
                {
                    if (MODEL_G5.IsChecked(i)) ItsMaria.AddList("LOTKEY_LIST", MODEL_G5.GetText(i, "LOTKEY"));
                }
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    SearchInvoice(MODEL_S3, MODEL_G4);
                    return true;
                }

                ShowMessageBox("", "삭제되었습니다.");
                SearchInvoice(MODEL_S3, MODEL_G4);
                return true;
            }

            if (commandName != "DEL_INVOICE") return false;

            int delCnt = 0;
            for (int i = 0; i < MODEL_G4.ModelCount; i++)
            {
                if (!MODEL_G4.IsChecked(i)) continue;

                ItsMaria.Set("TML1010_R06", "DEL_MOVE_LOT");
                ItsMaria.AddOne("INVOICEKEY", MODEL_G4.GetText(i, "INVOICEKEY"));
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage + "\n- 거래명세번호: " + MODEL_G4.GetText(i, "INVOICEKEY"));
                    SearchInvoice(MODEL_S3, MODEL_G4);
                    return true;
                }
                delCnt++;
            }

            ShowMessageBox("", "삭제되었습니다. (" + delCnt + "건)");
            SearchInvoice(MODEL_S3, MODEL_G4);
            return true;
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            if (EventCommandHistory(commandName)) return;

            // 행 삭제
            if (commandName == "DEL_ROW")
            {
                MODEL_G1.DeleteCurrentModel();
                if (MODEL_G1.Rows.Count == 0) ResetWare();
                txt_BARCODE.Focus();
            }
            // 스캔 목록 비우기
            else if (commandName == "CLEAR_SCAN")
            {
                MODEL_G1.Clear();
                ResetWare();
                MODEL_S1.SetValue("SCANLOT", "");
                txt_BARCODE.Focus();
            }
            // 등록
            else if (commandName == "MOVE_LOT")
            {
                if (MODEL_S1.GetText("MOVEDATE") == "")
                {
                    ShowMessageBox("", "이동일자를 선택하세요.");
                    return;
                }
                if (MODEL_S1.GetText("CUSTCD") == "")
                {
                    ShowMessageBox("", "외주처를 선택하세요.");
                    return;
                }
                if (MODEL_G1.Rows.Count == 0)
                {
                    ShowMessageBox("", "이동할 LOT 바코드를 스캔하세요.");
                    return;
                }
                if (MODEL_S1.GetText("OUTWARE") == "" || MODEL_S1.GetText("INWARE") == "")
                {
                    ShowMessageBox("", "출고창고·입고창고가 정해지지 않았습니다. LOT 바코드를 다시 스캔하세요.");
                    return;
                }

                decimal totQty = 0;
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    totQty += MODEL_G1.GetDecimal(i, "MOVEQTY");
                }

                ShowMessageBox(commandName, MODEL_S1.GetText("MOVEDATE") + " 일자로 LOT " + MODEL_G1.Rows.Count + "개, 총 " + totQty.ToString("#,0") + " 을(를) 자재이동 하시겠습니까?");
            }
        }

        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (EventMessageHistory(commandName)) return;

            // 등록
            if (commandName == "MOVE_LOT")
            {
                ItsMaria.Set("TML1010_R06", "MOVE_LOT");
                ItsMaria.AddOne("MOVEDATE", MODEL_S1.GetValue("MOVEDATE"));
                ItsMaria.AddOne("CUSTCD", MODEL_S1.GetValue("CUSTCD"));
                ItsMaria.AddOne("OUTWARE", MODEL_S1.GetValue("OUTWARE"));
                ItsMaria.AddOne("INWARE", MODEL_S1.GetValue("INWARE"));

                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    ItsMaria.AddList("LOTKEY_LIST", MODEL_G1.GetText(i, "LOTKEY"));
                }

                DataSet ds = ItsMaria.Call();

                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                string invoiceKey = ItsData.GetText(ds.Tables[0], 0, "INVOICEKEY");

                MODEL_G1.Clear();
                ResetWare();
                MODEL_S1.SetValue("SCANLOT", "");
                txt_BARCODE.Focus();

                // 등록 직후 거래명세서 출력
                PrintInvoice(invoiceKey);
            }
        }

        // 사내 계정이 외주처를 바꾸면 스캔한 LOT 는 비움 (다른 외주처 것이므로)
        private void MODEL_S1_EventValueChanged(string fieldName)
        {
            if (fieldName == "CUSTCD" && inHouse && MODEL_G1.Rows.Count > 0)
            {
                MODEL_G1.Clear();
                ResetWare();
            }
        }

        // 바코드 스캔 (스캐너가 Enter 를 붙여 보냄)
        private void Text_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter) return;

            string lotKey = MODEL_S1.GetText("SCANLOT").Trim();
            MODEL_S1.SetValue("SCANLOT", "");
            if (lotKey == "") return;

            if (MODEL_S1.GetText("CUSTCD") == "")
            {
                ShowMessageBox("", "외주처를 선택하세요.");
                return;
            }

            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                if (MODEL_G1.GetText(i, "LOTKEY") == lotKey)
                {
                    ShowMessageBox("", "이미 스캔한 LOT 입니다. (" + lotKey + ")");
                    return;
                }
            }

            ItsMaria.Set("TML1010_R06", "SCAN_LOT");
            ItsMaria.AddOne("CUSTCD", MODEL_S1.GetText("CUSTCD"));
            ItsMaria.AddOne("SCANLOT", lotKey);
            ItsMaria.AddOne("OUTWARE", MODEL_G1.Rows.Count == 0 ? "" : MODEL_S1.GetText("OUTWARE"));   // 두 번째 스캔부터 이미 스캔한 LOT 의 발주입고창고와 같은지 프로시저에서 확인
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            if (ds.Tables[0].Rows.Count == 0) return;

            if (MODEL_G1.Rows.Count == 0)
            {
                // 첫 스캔 : 출고창고 = 이 LOT 의 발주입고창고(MTRODR.INWARECD), 입고창고는 출고창고에 따라 정해짐
                MODEL_S1.SetValue("OUTWARE", ItsData.GetText(ds.Tables[0], 0, "WARECD"));
                MODEL_S1.SetValue("INWARE", ItsData.GetText(ds.Tables[0], 0, "INWARECD"));
                MODEL_G1.SetData(ds.Tables[0]);
            }
            else
            {
                MODEL_G1.AddRow(ds.Tables[0]);
            }

            txt_BARCODE.Focus();
        }

        // 거래명세서(공급자 보관용 + 공급받는자 보관용 2장) 출력. 확인창 없이 POP 에서 고른 프린터로 바로 인쇄
        // 양식은 COMPJT\TMLPRINT 의 MTR_1 (AAALIB\TMLPRINT.exe), 데이터는 TML1010_R01 PRINT_INVOICE (자재이동 거래명세서도 같은 데이터)
        private void PrintInvoice(string invoiceKey)
        {
            ItsMaria.Set("TML1010_R01", "PRINT_INVOICE");
            ItsMaria.AddOne("INVOICEKEY", invoiceKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            try
            {
                TMLPRINT.MTR_1 rpt = new TMLPRINT.MTR_1(ds, true);   // 공급자 보관용 + 공급받는자 보관용 2장
                rpt.PrintDirect(ItsPrinter.BarcodePrintName);
            }
            catch (Exception ex)
            {
                ShowMessageBox("", "자재이동은 등록되었으나 거래명세서 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
            }
        }
    }
}
