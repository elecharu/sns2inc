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

namespace TML1020
{
    /// <summary>
    /// // 2026-12-18 [외주재작업입고] 협력사가 외주재작업이동(TML1010_R10)으로 등록한 거래명세서를 받아 SNS 2공장 사내 창고로 입고 (이때 재고 이동)
    /// 거래명세서번호 또는 LOT 바코드 스캔 → 그 거래명세서의 LOT 목록이 그리드에 추가 → [등록]
    /// 같은 LOT 번호로 창고별 재고 관리 (프로시저 TML1020_R05 → IO_MOVELOT_WARE, 입출고구분 02 창고이동)
    /// </summary>
    public partial class R05 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelPanel MODEL_S2 = new ItsModelPanel();   // [이동내역삭제] 탭 조회조건
        ItsModelGrid MODEL_G2 = new ItsModelGrid();     // [이동내역삭제] 탭 이동 이력

        public R05()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.InitData();

            MODEL_G1.Binding(GRID_G1);
            MODEL_G1.InitData();

            MODEL_S2.Binding(PANEL_S2);
            MODEL_S2.InitData();

            MODEL_G2.Binding(GRID_G2);
            MODEL_G2.InitData();
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            MODEL_S1.SetValue("MOVEDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S1.SetValue("SCANLOT", "");

            MODEL_S2.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            txt_BARCODE.Focus();
        }

        // ===== [이동내역삭제] 탭 : 이동 이력 조회 / 삭제 (프로시저 TML1020_R05 LIST_MOVE, DEL_MOVE → IO_MOVELOT_WARE_DEL) =====
        private void SearchMove()
        {
            ItsMaria.Set("TML1020_R05", "LIST_MOVE");
            ItsMaria.AddModel(MODEL_S2);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_G2.SetData(ds.Tables[0]);
        }

        // 조회·삭제 버튼 처리. 처리했으면 true
        private bool EventCommandHistory(string commandName)
        {
            if (commandName == "SEARCH_MOVE")
            {
                if (MODEL_S2.GetText("SDATE") == "" || MODEL_S2.GetText("EDATE") == "")
                {
                    ShowMessageBox("", "이동일자를 선택하세요.");
                    return true;
                }

                SearchMove();
                return true;
            }
            else if (commandName == "DEL_MOVE")
            {
                int cnt = 0;
                for (int i = 0; i < MODEL_G2.ModelCount; i++)
                {
                    if (!MODEL_G2.IsChecked(i)) continue;

                    if (MODEL_G2.GetDecimal(i, "INLOTQTY") < MODEL_G2.GetDecimal(i, "MOVEQTY"))
                    {
                        ShowMessageBox("", "입고창고 재고가 이동량보다 적어 삭제할 수 없습니다. (이미 사용된 재고)\n- 로트번호: " + MODEL_G2.GetText(i, "LOTKEY"));
                        return true;
                    }
                    cnt++;
                }
                if (cnt == 0)
                {
                    ShowMessageBox("", "삭제할 이동내역을 체크하세요.");
                    return true;
                }

                ShowMessageBox(commandName, "체크한 LOT " + cnt + "건을 삭제하시겠습니까?\n(입고창고 재고를 출고창고로 되돌립니다)");
                return true;
            }

            return false;
        }

        // 삭제 확인 후 처리. 처리했으면 true
        private bool EventMessageHistory(string commandName)
        {
            if (commandName != "DEL_MOVE") return false;

            ItsMaria.Set("TML1020_R05", "DEL_MOVE");
            for (int i = 0; i < MODEL_G2.ModelCount; i++)
            {
                if (!MODEL_G2.IsChecked(i)) continue;

                // 2026-12-02 체크한 LOT 행만 삭제 (GROUPKEY·LOTKEY 쌍)
                ItsMaria.AddList("GROUPKEY_LIST", MODEL_G2.GetText(i, "GROUPKEY"));
                ItsMaria.AddList("LOTKEY_LIST", MODEL_G2.GetText(i, "LOTKEY"));
            }
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return true;
            }

            ShowMessageBox("", "삭제되었습니다. (" + ItsData.GetText(ds.Tables[0], 0, "DELCNT") + "건)");
            SearchMove();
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
                txt_BARCODE.Focus();
            }
            // 스캔 목록 비우기
            else if (commandName == "CLEAR_SCAN")
            {
                MODEL_G1.Clear();
                MODEL_S1.SetValue("SCANLOT", "");
                txt_BARCODE.Focus();
            }
            // 등록
            else if (commandName == "ADD_MOVE")
            {
                if (MODEL_S1.GetText("MOVEDATE") == "")
                {
                    ShowMessageBox("", "입고일자를 선택하세요.");
                    return;
                }
                if (MODEL_G1.Rows.Count == 0)
                {
                    ShowMessageBox("", "입고할 거래명세서번호 또는 LOT 바코드를 스캔하세요.");
                    return;
                }

                decimal totQty = 0;
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    decimal moveQty = MODEL_G1.GetDecimal(i, "MOVEQTY");
                    if (moveQty > MODEL_G1.GetDecimal(i, "LOTQTY"))
                    {
                        ShowMessageBox("", "출고창고(외주처) 재고가 입고수량보다 적습니다. (" + MODEL_G1.GetText(i, "LOTKEY") + ")");
                        return;
                    }
                    totQty += moveQty;
                }

                ShowMessageBox(commandName, MODEL_S1.GetText("MOVEDATE") + " 일자로 거래명세서 " + CountInvoice() + "건, LOT " + MODEL_G1.Rows.Count + "개, 총 " + totQty.ToString("#,0") + " 을(를) 외주재작업입고 하시겠습니까?\n(외주처 창고 재고가 2공장 창고로 이동합니다)");
            }
        }

        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (EventMessageHistory(commandName)) return;

            if (commandName == "ADD_MOVE")
            {
                ItsMaria.Set("TML1020_R05", "ADD_MOVE");
                ItsMaria.AddModel(MODEL_S1);
                // 거래명세서 단위로 입고 (그리드의 LOT 가 속한 거래명세서)
                List<string> invoiceKeys = new List<string>();
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    string key = MODEL_G1.GetText(i, "INVOICEKEY");
                    if (!invoiceKeys.Contains(key)) invoiceKeys.Add(key);
                }
                foreach (string key in invoiceKeys) ItsMaria.AddList("INVOICEKEY_LIST", key);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G1.Clear();
                MODEL_S1.SetValue("SCANLOT", "");
                ShowMessageBox("", "외주재작업입고 되었습니다. (LOT " + ItsData.GetText(ds.Tables[0], 0, "LOTCNT") + "개)");
                txt_BARCODE.Focus();
            }
        }

        // 그리드의 거래명세서 건수
        private int CountInvoice()
        {
            List<string> keys = new List<string>();
            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                string key = MODEL_G1.GetText(i, "INVOICEKEY");
                if (!keys.Contains(key)) keys.Add(key);
            }
            return keys.Count;
        }

        // 바코드 스캔 (스캐너가 Enter 를 붙여 보냄)
        private void Text_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter) return;

            string lotKey = MODEL_S1.GetText("SCANLOT").Trim();
            MODEL_S1.SetValue("SCANLOT", "");
            if (lotKey == "") return;

            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                if (MODEL_G1.GetText(i, "LOTKEY") == lotKey || MODEL_G1.GetText(i, "INVOICEKEY") == lotKey)
                {
                    ShowMessageBox("", "이미 스캔한 거래명세서·LOT 입니다. (" + lotKey + ")");
                    return;
                }
            }

            ItsMaria.Set("TML1020_R05", "SCAN_LOT");
            ItsMaria.AddOne("SCANLOT", lotKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            if (ds.Tables[0].Rows.Count == 0) return;

            // LOT 번호로 스캔했어도 그 거래명세서가 이미 그리드에 있으면 중복
            string scanInvoice = ItsData.GetText(ds.Tables[0], 0, "INVOICEKEY");
            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                if (MODEL_G1.GetText(i, "INVOICEKEY") == scanInvoice)
                {
                    ShowMessageBox("", "이미 스캔한 거래명세서입니다. (" + scanInvoice + ")");
                    return;
                }
            }

            if (MODEL_G1.Rows.Count == 0)
            {
                MODEL_G1.SetData(ds.Tables[0]);
            }
            else
            {
                MODEL_G1.AddRow(ds.Tables[0]);
            }

            txt_BARCODE.Focus();
        }
    }
}
