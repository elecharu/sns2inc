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
    /// R01.xaml에 대한 상호 작용 논리
    /// </summary>
    public partial class R01 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelPanel MODEL_A3 = new ItsModelPanel(); // 2026-11-09 정보입력 팝업
        ItsModelPanel MODEL_S3 = new ItsModelPanel(); // 2026-11-19 [납품내역삭제] 탭 조회조건

        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelGrid MODEL_G3 = new ItsModelGrid(); // 2026-11-09 BOX 단위 수량 x BOX 수량
        ItsModelGrid MODEL_G4 = new ItsModelGrid(); // 2026-11-10 납품등록 BOX 현황 ([등록] 전까지 화면에만)
        ItsModelGrid MODEL_G5 = new ItsModelGrid(); // 2026-11-19 [납품내역삭제] 납품 목록 (거래명세서 단위)


        // 생성자
        public R01()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.DefaultValue("SDATE", DateTime.Now);
            MODEL_S1.DefaultValue("EDATE", DateTime.Now);
            MODEL_S1.InitData();

            MODEL_A3.Binding(PANEL_A3);
            MODEL_A3.InitData();

            MODEL_S3.Binding(PANEL_S3);
            MODEL_S3.InitData();

            MODEL_G1.Binding(GRID_G1);

            MODEL_G3.Binding(GRID_G3);
            MODEL_G3.EventValueChanged += MODEL_G3_EventValueChanged;

            // 2026-11-10 BOX 그리드는 정렬 끔: ITSLIB 그리드가 셀 값이 바뀌면 화면 순서(RowHandle)로 데이터 행을 찾아 편집을 확정해서
            //            정렬하면 고친 행이 확정되지 않아 수량 합계·납품량이 계산되지 않음
            (GRID_G3.View as TableView).AllowSorting = false;

            MODEL_G4.Binding(GRID_G4);

            MODEL_G5.Binding(GRID_G5);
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

        // 2026-12-02 BOX 수량(박스 개수)은 한 번에 40개까지만 (납품 LOT 는 박스마다 1개라 일자별 LOT 번호 순번 999 가 금방 바닥남)
        private const decimal MAX_BOXCNT = 40;

        // 2026-12-02 [납품내역삭제] 체크한 납품로트번호 (체크가 없으면 선택한 줄 1건)
        private List<string> CheckedDlvLots()
        {
            List<string> lots = new List<string>();
            for (int i = 0; i < MODEL_G5.Rows.Count; i++)
            {
                if (MODEL_G5.IsChecked(i)) lots.Add(MODEL_G5.GetText(i, "LOTKEY"));
            }
            if (lots.Count == 0 && MODEL_G5.Rows.Count > 0 && MODEL_G5.CurrentIndex >= 0)
            {
                lots.Add(MODEL_G5.GetText(MODEL_G5.CurrentIndex, "LOTKEY"));
            }
            return lots;
        }

        // BOX 단위 수량·BOX 수량을 바꾸면 행 합계와 납품량(전체 합계)을 다시 계산
        private void MODEL_G3_EventValueChanged(int rowIndex, string fieldName)
        {
            // BOX 수량이 40 을 넘으면 40 으로 되돌리고 알림 (셀 편집이 끝난 뒤에 처리)
            if (fieldName == "BOXCNT" && MODEL_G3.GetDecimal(rowIndex, "BOXCNT") > MAX_BOXCNT)
            {
                MODEL_G3.SetValue(rowIndex, "BOXCNT", MAX_BOXCNT);
                Dispatcher.BeginInvoke(new Action(() => ShowMessageBox("", "BOX 수량은 " + MAX_BOXCNT.ToString("0") + "개를 넘을 수 없습니다.")));
            }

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

            // [납품내역삭제] 탭 : 납품일자 이번 달 1일 ~ 오늘, 외주 계정은 계정의 거래처로 고정
            MODEL_S3.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-01"));
            MODEL_S3.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            if (ItsLocalInfo.TMLCUSTCD != "")
            {
                cb_CUSTCD3.Value = ItsLocalInfo.TMLCUSTCD.ToString();
            }
            cb_CUSTCD3.ReadOnly = (ItsLocalInfo.TMLCUSTCD != "");

            PANEL_A3.Close();
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            // 발주 조회
            if (commandName == "LIST_MTRODR")
            {
                bool isOutside = (ItsLocalInfo.TMLCUSTCD != "");
                if (isOutside && MODEL_S1.GetText("CUSTCD") == "")
                {
                    ShowMessageBox("", "거래처를 선택하세요.");
                    return;
                }

                ItsMaria.Set("TML1010_R01", "LIST_MTRODR");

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
            // [납품내역삭제] 탭 : 납품일자 기간의 유상사급 납품 조회 (거래명세서 1장이 1행)
            else if (commandName == "SEARCH_DLV")
            {
                if (ItsLocalInfo.TMLCUSTCD != "" && MODEL_S3.GetText("CUSTCD") == "")
                {
                    ShowMessageBox("", "거래처를 선택하세요.");
                    return;
                }

                ItsMaria.Set("TML1010_R01", "LIST_DLV");
                ItsMaria.AddModel(MODEL_S3);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G5.SetData(ds.Tables[0]);
            }
            // 2026-12-04 [납품내역삭제] 체크한 납품 LOT (없으면 선택한 줄) 공정이동표 재출력
            else if (commandName == "PRINT_DLV")
            {
                List<string> prtLots = CheckedDlvLots();
                if (prtLots.Count == 0 || prtLots[0] == "")
                {
                    ShowMessageBox("", "재출력할 납품 LOT 를 선택하세요.");
                    return;
                }

                DataTable dtPrint = null;
                foreach (string prtLot in prtLots)
                {
                    ItsMaria.Set("TML1010_R01", "PRINT_DLV");
                    ItsMaria.AddOne("LOTKEY", prtLot);
                    DataSet dsPrint = ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", ItsMaria.ErrMessage);
                        return;
                    }
                    if (dsPrint.Tables[0].Rows.Count == 0)
                    {
                        ShowMessageBox("", "공정이동표 정보가 없습니다.\n- 로트번호: " + prtLot);
                        return;
                    }

                    if (dtPrint == null) dtPrint = dsPrint.Tables[0].Clone();
                    dtPrint.ImportRow(dsPrint.Tables[0].Rows[0]);
                }

                PrintMoveSheet(dtPrint);
            }
            // [납품내역삭제] 고른 줄의 납품 삭제 (확인 후 EventMessageResult 에서 처리)
            else if (commandName == "DEL_DLV")
            {
                List<string> delLots = CheckedDlvLots();
                if (delLots.Count == 0)
                {
                    ShowMessageBox("", "삭제할 납품을 체크하세요.");
                    return;
                }

                string delMsg = delLots.Count == 1
                    ? "납품로트번호 [" + delLots[0] + "] 의 납품을 삭제하시겠습니까?"
                    : "체크한 납품 " + delLots.Count + "건을 삭제하시겠습니까?";
                ShowMessageBox(commandName, delMsg + "\n(자재이동에 올라간 납품은 삭제할 수 없고, 하나라도 삭제할 수 없으면 전체가 취소됩니다.)");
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
                    if (boxCnt > MAX_BOXCNT)
                    {
                        ShowMessageBox("", "BOX 수량은 " + MAX_BOXCNT.ToString("0") + "개를 넘을 수 없습니다. (행 : " + (i + 1) + ")");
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

            // [납품내역삭제] 납품 삭제
            if (commandName == "DEL_DLV")
            {
                ItsMaria.Set("TML1010_R01", "DEL_DLV_LOT");
                foreach (string delLot in CheckedDlvLots())
                {
                    ItsMaria.AddList("LOTKEY_LIST", delLot);
                }

                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                EventCommand("SEARCH_DLV");
                EventCommand("LIST_MTRODR");   // 미납량 다시 조회
            }
            // BOX 현황 비우기
            else if (commandName == "CLEAR_STAGE")
            {
                MODEL_G4.Clear();
            }
            // 납품 등록 : BOX 현황 전체 (행마다 발주·HEAT NO·BOX 단위 수량·BOX 수량), 발주별 거래명세서 1장
            else if (commandName == "ADD_MTRCUSTLOT")
            {
                ItsMaria.Set("TML1010_R01", "ADD_MTRCUSTLOT");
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

                // 2026-11-23 결과 팝업 없이, 등록한 LOT 마다 공정이동표(재고) 자동 출력 (거래명세서는 자재이동에서 발행)
                PrintMoveSheet(ds.Tables[0]);

                EventCommand("LIST_MTRODR");   // 미납량 다시 조회
            }
        }

        // 공정이동표(LOT 1개당 1장, A4 세로) 출력. 확인창 없이 POP 에서 고른 프린터로 바로 인쇄. 양식은 COMPJT\TMLPRINT 의 MTR_6 (AAALIB\TMLPRINT.exe)
        // 2026-12-04 유상사급 납품 공정이동표 (제목 "공정이동표(납품)" + "유상사급", 박스 내 수량 칸 없음)
        private void PrintMoveSheet(DataTable dt)
        {
            try
            {
                TMLPRINT.MTR_6 rptMove = new TMLPRINT.MTR_6(dt, true);
                rptMove.PrintDirect(ItsPrinter.BarcodePrintName);
            }
            catch (Exception ex)
            {
                ShowMessageBox("", "공정이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
            }
        }
    }
}

