using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.IO;
using System.Xml;
using System.Data;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;
using ITSLIB;
using DevExpress.Xpf.Grid;

namespace TML1010
{
    /// <summary>
    /// R07.xaml(원자재·상품 납품등록, R01 복사)에 대한 상호 작용 논리
    /// </summary>
    public partial class R07 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelPanel MODEL_A3 = new ItsModelPanel(); // 2026-11-09 정보입력 팝업

        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelGrid MODEL_G3 = new ItsModelGrid(); // 2026-11-09 BOX 단위 수량 x BOX 수량
        ItsModelGrid MODEL_G4 = new ItsModelGrid(); // 2026-11-10 납품등록 BOX 현황 ([등록] 전까지 화면에만)
        ItsModelPanel MODEL_S2 = new ItsModelPanel(); // 2026-11-19 [납품이력] 탭 조회조건
        ItsModelGrid MODEL_G5 = new ItsModelGrid();   // 2026-11-19 [납품이력] 탭 거래명세서 목록


        // 생성자
        public R07()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.DefaultValue("SDATE", DateTime.Now);
            MODEL_S1.DefaultValue("EDATE", DateTime.Now);
            MODEL_S1.InitData();

            MODEL_A3.Binding(PANEL_A3);
            MODEL_A3.InitData();

            MODEL_G1.Binding(GRID_G1);

            MODEL_G3.Binding(GRID_G3);
            MODEL_G3.EventValueChanged += MODEL_G3_EventValueChanged;

            // 2026-11-10 BOX 그리드는 정렬 끔: ITSLIB 그리드가 셀 값이 바뀌면 화면 순서(RowHandle)로 데이터 행을 찾아 편집을 확정해서
            //            정렬하면 고친 행이 확정되지 않아 수량 합계·납품량이 계산되지 않음
            (GRID_G3.View as TableView).AllowSorting = false;

            MODEL_G4.Binding(GRID_G4);

            MODEL_S2.Binding(PANEL_S2);
            MODEL_S2.DefaultValue("SDATE", DateTime.Now);
            MODEL_S2.DefaultValue("EDATE", DateTime.Now);
            MODEL_S2.InitData();

            MODEL_G5.Binding(GRID_G5);
        }

        // ===== [납품이력] 탭 : 납품일자 기간의 거래명세서 조회 / 납품 취소 / 재출력 (프로시저 TML1010_R07 LIST_INVOICE, DEL_MTRCUSTLOT) =====
        private void SearchInvoice()
        {
            ItsMaria.Set("TML1010_R07", "LIST_INVOICE_LOT");   // 2026-12-02 LOT 단위
            ItsMaria.AddModel(MODEL_S2);
            ItsMaria.AddOne("INHOUSEYN", (ItsLocalInfo.TMLCUSTCD != "") ? "N" : "Y");

            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_G5.SetData(ds.Tables[0]);
        }

        // 조회·재출력·납품취소 버튼 처리. 처리했으면 true
        private bool EventCommandHistory(string commandName)
        {
            if (commandName == "SEARCH_INVOICE")
            {
                if (MODEL_S2.GetText("SDATE") == "" || MODEL_S2.GetText("EDATE") == "")
                {
                    ShowMessageBox("", "납품일자를 선택하세요.");
                    return true;
                }
                if (ItsLocalInfo.TMLCUSTCD != "" && MODEL_S2.GetText("CUSTCD") == "")
                {
                    ShowMessageBox("", "거래처를 선택하세요.");
                    return true;
                }

                SearchInvoice();
                return true;
            }
            else if (commandName == "PRINT_HIST")
            {
                // 체크한 LOT (없으면 현재 줄) 의 공정이동표만 재출력
                Dictionary<string, List<string>> printLots = GetHistLots(true);
                if (printLots.Count == 0)
                {
                    int row = MODEL_G5.CurrentIndex;
                    if (row < 0 || MODEL_G5.GetText(row, "LOTKEY") == "")
                    {
                        ShowMessageBox("", "재출력할 LOT 를 선택하세요.");
                        return true;
                    }
                    printLots[MODEL_G5.GetText(row, "INVOICEKEY")] = new List<string> { MODEL_G5.GetText(row, "LOTKEY") };
                }

                foreach (KeyValuePair<string, List<string>> kv in printLots)
                {
                    PrintInvoice(kv.Key, kv.Value);
                }
                return true;
            }
            else if (commandName == "CANCEL_HIST")
            {
                int cnt = 0;
                for (int i = 0; i < MODEL_G5.ModelCount; i++)
                {
                    if (MODEL_G5.IsChecked(i)) cnt++;
                }
                if (cnt == 0)
                {
                    ShowMessageBox("", "삭제할 납품 LOT 를 체크하세요.");
                    return true;
                }

                ShowMessageBox(commandName, "체크한 LOT " + cnt + "건을 삭제(납품 취소)하시겠습니까?\n(자재입고확인이 된 납품은 입고취소 후 삭제할 수 있습니다)");
                return true;
            }

            return false;
        }

        // 납품 취소 확인 후 처리 (거래명세서마다 DEL_MTRCUSTLOT 호출). 처리했으면 true
        private bool EventMessageHistory(string commandName)
        {
            if (commandName != "CANCEL_HIST") return false;

            // 2026-12-02 체크한 LOT 만 삭제 (거래명세서마다 DEL_INVOICE_LOT 호출)
            int cnt = 0;
            foreach (KeyValuePair<string, List<string>> kv in GetHistLots(true))
            {
                ItsMaria.Set("TML1010_R07", "DEL_INVOICE_LOT");
                ItsMaria.AddOne("INVOICEKEY", kv.Key);
                foreach (string lot in kv.Value)
                {
                    ItsMaria.AddList("LOTKEY_LIST", lot);
                }
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    string err = ItsMaria.ErrMessage;
                    if (cnt > 0) SearchInvoice();   // 앞에서 삭제된 건은 목록에서 빠지게
                    ShowMessageBox("", "[" + kv.Key + "] " + err);
                    return true;
                }
                cnt += kv.Value.Count;
            }

            ShowMessageBox("", "삭제되었습니다. (LOT " + cnt + "건)");
            SearchInvoice();
            return true;
        }

        // [납품이력] 체크한 LOT 를 거래명세서별로 묶음 (onlyChecked = false 이면 전체)
        private Dictionary<string, List<string>> GetHistLots(bool onlyChecked)
        {
            Dictionary<string, List<string>> map = new Dictionary<string, List<string>>();
            for (int i = 0; i < MODEL_G5.ModelCount; i++)
            {
                if (onlyChecked && !MODEL_G5.IsChecked(i)) continue;

                string key = MODEL_G5.GetText(i, "INVOICEKEY");
                string lot = MODEL_G5.GetText(i, "LOTKEY");
                if (key == "" || lot == "") continue;

                if (!map.ContainsKey(key)) map[key] = new List<string>();
                map[key].Add(lot);
            }
            return map;
        }

        // BOX 현황에 이미 쌓아 둔 이 발주의 수량 합계
        private decimal StagedQty(string mtrodrKey, string mtrodrSeq)
        {
            decimal sum = 0;
            for (int i = 0; i < MODEL_G4.Rows.Count; i++)
            {
                if (MODEL_G4.GetText(i, "MTRODRKEY") == mtrodrKey && MODEL_G4.GetText(i, "MTRODRSEQ") == mtrodrSeq)
                {
                    sum += MODEL_G4.GetDecimal(i, "BOXSUM");
                }
            }
            return sum;
        }

        // BOX 단위 수량·BOX 수량을 바꾸면 행 합계와 납품량(전체 합계)을 다시 계산
        private void MODEL_G3_EventValueChanged(int rowIndex, string fieldName)
        {
            if (fieldName == "BOXQTY" || fieldName == "BOXCNT")
            {
                CALCUL_TOTQTY();

                // 2026-11-10 입력 중인 셀 편집이 끝난 뒤 그리드를 다시 그려 수량 합계가 바로 보이게
                Dispatcher.BeginInvoke(new Action(() => GRID_G3.RefreshData()));
            }
        }

        // 납품량 = Σ (BOX 단위 수량 x BOX 수량)
        private decimal CALCUL_TOTQTY()
        {
            decimal totQty = 0;
            for (int i = 0; i < MODEL_G3.Rows.Count; i++)
            {
                decimal boxSum = MODEL_G3.GetDecimal(i, "BOXQTY") * MODEL_G3.GetDecimal(i, "BOXCNT");
                MODEL_G3.SetValue(i, "BOXSUM", boxSum);
                totQty += boxSum;
            }
            MODEL_A3.SetValue("TOTQTY", totQty);
            return totQty;
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            if (ItsLocalInfo.TMLCUSTCD != "")
            {
                cb_CUSTCD.Value = ItsLocalInfo.TMLCUSTCD.ToString();
            }
            // 외주 계정: 계정의 거래처로 고정 (필수), 사내 계정: 거래처 선택 가능 (필수 아님, 무상사급 발주만 조회)
            cb_CUSTCD.ReadOnly = (ItsLocalInfo.TMLCUSTCD != "");

            MODEL_S1.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-01"));
            MODEL_S1.SetValue("EDATE", DateTime.Now.AddMonths(1).AddDays(-DateTime.Now.Day).ToString("yyyy-MM-dd"));
            MODEL_S1.SetValue("PRDDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            // [납품이력] 탭 : 외주 계정은 계정의 거래처로 고정
            if (ItsLocalInfo.TMLCUSTCD != "")
            {
                cb_CUSTCD2.Value = ItsLocalInfo.TMLCUSTCD.ToString();
            }
            cb_CUSTCD2.ReadOnly = (ItsLocalInfo.TMLCUSTCD != "");
            MODEL_S2.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            PANEL_A3.Close();
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            if (EventCommandHistory(commandName)) return;

            // 발주 조회
            if (commandName == "LIST_MTRODR")
            {
                bool isOutside = (ItsLocalInfo.TMLCUSTCD != "");
                if (isOutside && MODEL_S1.GetText("CUSTCD") == "")
                {
                    ShowMessageBox("", "거래처를 선택하세요.");
                    return;
                }

                ItsMaria.Set("TML1010_R07", "LIST_MTRODR");

                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddOne("INHOUSEYN", isOutside ? "N" : "Y");

                DataSet ds = ItsMaria.Call();

                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G1.SetData(ds.Tables[0]);
               // (GRID_G1.View as TableView).BestFitColumns();
            }
            // 정보입력 팝업 열기 (발주 행의 [입력] 버튼)
            else if (commandName == "POP_INPUT")
            {
                int rowIndex = MODEL_G1.CurrentIndex;
                if (rowIndex < 0) return;

                if (MODEL_S1.GetText("PRDDATE") == "")
                {
                    ShowMessageBox("", "출하일자를 입력하세요.");
                    return;
                }

                MODEL_A3.InitData();
                MODEL_A3.SetValue("MTRODRKEY", MODEL_G1.GetText(rowIndex, "MTRODRKEY"));
                MODEL_A3.SetValue("MTRODRSEQ", MODEL_G1.GetText(rowIndex, "MTRODRSEQ"));
                MODEL_A3.SetValue("ITEMNM", MODEL_G1.GetText(rowIndex, "ITEMNM"));
                MODEL_A3.SetValue("ITEMSPEC", MODEL_G1.GetText(rowIndex, "ITEMSPEC"));
                MODEL_A3.SetValue("ITEMCD", MODEL_G1.GetText(rowIndex, "ITEMCD"));
                MODEL_A3.SetValue("CUSTNM", MODEL_G1.GetText(rowIndex, "CUSTNM"));
                MODEL_A3.SetValue("OKQTY", MODEL_G1.GetDecimal(rowIndex, "OKQTY"));
                MODEL_A3.SetValue("HEATNO", "");
                MODEL_A3.SetValue("TOTQTY", 0);

                MODEL_G3.InitData();
                MODEL_G3.AddRow();

                PANEL_A3.Show();
            }
            // BOX 행 추가
            else if (commandName == "ADD_BOX")
            {
                MODEL_G3.AddRow();
            }
            // BOX 행 삭제
            else if (commandName == "DEL_BOX")
            {
                MODEL_G3.DeleteCurrentModel();
                CALCUL_TOTQTY();
            }
            // 정보입력 팝업 닫기
            else if (commandName == "CLOSE_INPUT")
            {
                PANEL_A3.Close();
            }
            // 정보입력 팝업 [확인] : 저장하지 않고 오른쪽 BOX 현황에 쌓음
            else if (commandName == "ADD_STAGE")
            {
                int boxCount = 0;
                for (int i = 0; i < MODEL_G3.Rows.Count; i++)
                {
                    decimal boxQty = MODEL_G3.GetDecimal(i, "BOXQTY");
                    decimal boxCnt = MODEL_G3.GetDecimal(i, "BOXCNT");

                    if (boxQty == 0 && boxCnt == 0) continue; // 빈 행은 건너뜀

                    if (boxQty <= 0)
                    {
                        ShowMessageBox("", "BOX 단위 수량을 입력하세요. (행 : " + (i + 1) + ")");
                        return;
                    }
                    if (boxCnt <= 0 || boxCnt != Math.Floor(boxCnt))
                    {
                        ShowMessageBox("", "BOX 수량을 1 이상의 정수로 입력하세요. (행 : " + (i + 1) + ")");
                        return;
                    }
                    boxCount += (int)boxCnt;
                }

                if (boxCount == 0)
                {
                    ShowMessageBox("", "BOX 단위 수량과 BOX 수량을 입력하세요.");
                    return;
                }

                decimal totQty = CALCUL_TOTQTY();
                decimal okQty = 0;
                decimal.TryParse(MODEL_A3.GetText("OKQTY"), out okQty);
                decimal stagedQty = StagedQty(MODEL_A3.GetText("MTRODRKEY"), MODEL_A3.GetText("MTRODRSEQ"));
                if (totQty + stagedQty > okQty)
                {
                    ShowMessageBox("", "납품량(" + totQty.ToString("#,0") + (stagedQty > 0 ? " + 현황에 담긴 " + stagedQty.ToString("#,0") : "") + ")이 미납량(" + okQty.ToString("#,0") + ")을 초과하였습니다.");
                    return;
                }

                // BOX 행마다 현황에 한 줄씩
                DataTable dt = new DataTable();
                foreach (string col in new string[] { "MTRODRKEY", "MTRODRSEQ", "ITEMCD", "ITEMNM", "HEATNO" }) dt.Columns.Add(col, typeof(string));
                foreach (string col in new string[] { "BOXQTY", "BOXCNT", "BOXSUM" }) dt.Columns.Add(col, typeof(decimal));
                for (int i = 0; i < MODEL_G3.Rows.Count; i++)
                {
                    decimal boxQty = MODEL_G3.GetDecimal(i, "BOXQTY");
                    decimal boxCnt = MODEL_G3.GetDecimal(i, "BOXCNT");
                    if (boxQty == 0 && boxCnt == 0) continue;

                    dt.Rows.Add(MODEL_A3.GetText("MTRODRKEY"), MODEL_A3.GetText("MTRODRSEQ"), MODEL_A3.GetText("ITEMCD"), MODEL_A3.GetText("ITEMNM"),
                                MODEL_A3.GetText("HEATNO").Trim(), boxQty, boxCnt, boxQty * boxCnt);
                }

                if (MODEL_G4.Rows.Count == 0) MODEL_G4.SetData(dt);
                else MODEL_G4.AddRow(dt);

                PANEL_A3.Close();
            }
            // BOX 현황에서 한 줄 빼기
            else if (commandName == "DEL_STAGE")
            {
                MODEL_G4.DeleteCurrentModel();
            }
            // BOX 현황 비우기
            else if (commandName == "CLEAR_STAGE")
            {
                if (MODEL_G4.Rows.Count == 0) return;
                ShowMessageBox(commandName, "납품등록 BOX 현황을 모두 지우시겠습니까?");
            }
            // 납품 등록 : BOX 현황 전체를 저장 (발주별 거래명세서 1장)
            else if (commandName == "ADD_MTRCUSTLOT")
            {
                if (MODEL_G4.Rows.Count == 0)
                {
                    ShowMessageBox("", "납품등록할 BOX 가 없습니다. 발주의 [입력] 에서 BOX 를 추가하세요.");
                    return;
                }
                if (MODEL_S1.GetText("PRDDATE") == "")
                {
                    ShowMessageBox("", "출하일자를 입력하세요.");
                    return;
                }

                List<string> orders = new List<string>();
                int boxCount = 0;
                decimal totQty = 0;
                for (int i = 0; i < MODEL_G4.Rows.Count; i++)
                {
                    string order = MODEL_G4.GetText(i, "MTRODRKEY") + "-" + MODEL_G4.GetText(i, "MTRODRSEQ");
                    if (!orders.Contains(order)) orders.Add(order);
                    boxCount += (int)MODEL_G4.GetDecimal(i, "BOXCNT");
                    totQty += MODEL_G4.GetDecimal(i, "BOXSUM");
                }

                ShowMessageBox(commandName, MODEL_S1.GetText("PRDDATE") + " 일자로 납품등록 하시겠습니까?\n발주 " + orders.Count + "건 (BOX " + boxCount + "개, 총 " + totQty.ToString("#,0") + "개)");
                return;
            }

        }

        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (EventMessageHistory(commandName)) return;

            // BOX 현황 비우기
            if (commandName == "CLEAR_STAGE")
            {
                MODEL_G4.Clear();
            }
            // 납품 등록 : BOX 현황 전체 (행마다 발주·HEAT NO·BOX 단위 수량·BOX 수량), 발주별 거래명세서 1장
            else if (commandName == "ADD_MTRCUSTLOT")
            {
                ItsMaria.Set("TML1010_R07", "ADD_MTRCUSTLOT");
                ItsMaria.AddOne("PRDDATE", MODEL_S1.GetValue("PRDDATE"));

                for (int i = 0; i < MODEL_G4.Rows.Count; i++)
                {
                    ItsMaria.AddList("MTRODRKEY_LIST", MODEL_G4.GetText(i, "MTRODRKEY"));
                    ItsMaria.AddList("MTRODRSEQ_LIST", MODEL_G4.GetText(i, "MTRODRSEQ"));
                    ItsMaria.AddList("HEATNO_LIST", MODEL_G4.GetText(i, "HEATNO"));
                    ItsMaria.AddList("BOXQTY_LIST", MODEL_G4.GetDecimal(i, "BOXQTY"));
                    ItsMaria.AddList("BOXCNT_LIST", MODEL_G4.GetDecimal(i, "BOXCNT"));
                }

                DataSet ds = ItsMaria.Call();

                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G4.Clear();

                // 등록 직후 거래명세서마다 거래명세서 + 공정이동표(재고) 자동 출력
                List<string> invoiceKeys = new List<string>();
                foreach (DataRow row in ds.Tables[0].Rows)
                {
                    string key = row["INVOICEKEY"].ToString();
                    if (!invoiceKeys.Contains(key)) invoiceKeys.Add(key);
                }
                foreach (string key in invoiceKeys)
                {
                    PrintInvoice(key);
                }
            }
        }

        // 2026-11-16 납품등록은 거래명세서 없이 공정이동표(LOT 1개당 1장)만 출력 (거래명세서는 외주이동 등 이동 메뉴에서 발행)
        // 확인창 없이 POP 에서 고른 프린터로 바로 인쇄. 양식은 COMPJT\TMLPRINT 의 MTR_6 (AAALIB\TMLPRINT.exe)
        // lots 가 있으면 그 LOT 의 공정이동표만 출력 (납품이력 재출력)
        private void PrintInvoice(string invoiceKey, List<string> lots = null)
        {
            ItsMaria.Set("TML1010_R07", "PRINT_INVOICE");
            ItsMaria.AddOne("INVOICEKEY", invoiceKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            try
            {
                DataTable dtMove = ds.Tables[4];
                if (lots != null)
                {
                    dtMove = dtMove.Clone();
                    foreach (DataRow r in ds.Tables[4].Rows)
                    {
                        if (lots.Contains(r["LOTKEY"].ToString())) dtMove.ImportRow(r);
                    }
                }

                TMLPRINT.MTR_6 rptMove = new TMLPRINT.MTR_6(dtMove, false);   // 2026-12-04 원자재·상품 납품 공정이동표 (제목 "공정이동표(납품)", 박스 내 수량 칸 있음)
                rptMove.PrintDirect(ItsPrinter.BarcodePrintName);
            }
            catch (Exception ex)
            {
                ShowMessageBox("", "공정이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
            }
        }
    }
}

