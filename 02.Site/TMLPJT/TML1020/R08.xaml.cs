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

namespace TML1020
{
    /// <summary>
    /// // 2026-11-16 [유상사급 자재반출] 입고확인이 끝난 거래명세서 바코드 스캔 → [등록] 하면 입고확인·자재이동·납품등록 3건 삭제, ERP 는 D 로 역순 전송, 반출번호·반출일자 이력 저장
    /// 입고확인(TML1020 R07)이 끝난 자재이동 거래명세서번호 또는 LOT번호를 바코드 스캔 → 그 거래명세서의 LOT 목록이 쌓임 (프로시저 TML1020_R08)
    /// // 2026-12-11 반출은 LOT 단위 (다른 메뉴의 이동내역 삭제처럼 LOT 를 한 개씩): LOT 번호를 스캔하면 그 LOT 한 행만, 거래명세서번호를 스캔하면 그 거래명세서의 LOT 전부가 목록에 쌓이고, [등록] 하면 목록의 LOT 만 반출 (남은 LOT 은 그대로)
    /// 반출수량은 수정할 수 있으나 입고확인 수량 전량이어야 반출됨. 자재반출증(유상사급) 출력은 TMLPRINT 양식이 만들어지면 PRINT_MOVEOUT 데이터로 연결
    /// </summary>
    public partial class R08 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelPanel MODEL_S2 = new ItsModelPanel();   // [반출이력] 탭 조회조건 (2026-12-11)
        ItsModelGrid MODEL_G2 = new ItsModelGrid();     // [반출이력] 탭 반출 이력

        public R08()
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
            MODEL_S1.SetValue("BARCODE", "");

            MODEL_S2.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            txt_BARCODE.Focus();
        }

        // ===== [반출이력] 탭 : 반출 이력 조회 (프로시저 TML1020_R08 LIST_MOVEOUT) =====
        private void SearchMoveOut()
        {
            ItsMaria.Set("TML1020_R08", "LIST_MOVEOUT");
            ItsMaria.AddModel(MODEL_S2);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_G2.SetData(ds.Tables[0]);
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            // 입고 등록
            if (commandName == "ADD_MOVEOUT")
            {
                if (MODEL_S1.GetText("MOVEDATE") == "")
                {
                    ShowMessageBox("", "반출일자를 선택하세요.");
                    return;
                }

                List<string> invoiceKeys = GetInvoiceKeys();
                if (invoiceKeys.Count == 0)
                {
                    ShowMessageBox("", "반출할 거래명세서번호 또는 LOT번호를 스캔하세요.");
                    return;
                }

                ShowMessageBox(commandName, MODEL_S1.GetText("MOVEDATE") + " 일자로 LOT " + MODEL_G1.Rows.Count + "개 (거래명세서 " + invoiceKeys.Count + "건)를 반출하시겠습니까?\n그 LOT 의 입고확인·자재이동·납품등록이 삭제됩니다.");
            }
            // 반출 이력 조회
            else if (commandName == "SEARCH_MOVEOUT")
            {
                if (MODEL_S2.GetText("SDATE") == "" || MODEL_S2.GetText("EDATE") == "")
                {
                    ShowMessageBox("", "반출일자를 선택하세요.");
                    return;
                }

                SearchMoveOut();
            }
            // 스캔 목록 비우기
            else if (commandName == "CLEAR_SCAN")
            {
                MODEL_G1.Clear();
                MODEL_S1.SetValue("BARCODE", "");
                txt_BARCODE.Focus();
            }
        }

        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (commandName == "ADD_MOVEOUT")
            {
                ItsMaria.Set("TML1020_R08", "ADD_MOVEOUT");
                ItsMaria.AddOne("MOVEDATE", MODEL_S1.GetText("MOVEDATE"));
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    ItsMaria.AddList("INVOICEKEY_LIST", MODEL_G1.GetText(i, "INVOICEKEY"));   // LOT 행마다의 거래명세서번호 (LOTKEY_LIST 와 같은 순서)
                    ItsMaria.AddList("LOTKEY_LIST", MODEL_G1.GetText(i, "LOTKEY"));
                    ItsMaria.AddList("MOVEQTY_LIST", MODEL_G1.GetDecimal(i, "MOVEQTY"));
                }

                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G1.Clear();
                MODEL_S1.SetValue("BARCODE", "");

                // 반출번호 (자재반출증 출력은 TMLPRINT 양식이 만들어지면 TML1020_R08 PRINT_MOVEOUT 으로 연결)
                // 프로시저 안에서 다른 프로시저가 결과를 낼 수 있으므로 마지막 결과(반출번호·건수)를 읽는다
                DataTable rt = ds.Tables[ds.Tables.Count - 1];
                ShowMessageBox("", "반출되었습니다. (LOT " + ItsData.GetText(rt, 0, "CNT") + "개)\n- 반출번호: " + ItsData.GetText(rt, 0, "MOVEOUTKEY"));
                txt_BARCODE.Focus();
            }
        }

        // 바코드 스캔 (스캐너가 Enter 를 붙여 보냄)
        private void Text_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter) return;

            string barcode = MODEL_S1.GetText("BARCODE").Trim();
            MODEL_S1.SetValue("BARCODE", "");
            if (barcode == "") return;

            ItsMaria.Set("TML1020_R08", "SCAN_BARCODE");
            ItsMaria.AddOne("BARCODE", barcode);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            DataTable dt = ds.Tables[0];
            if (dt.Rows.Count == 0) return;

            // 이미 목록에 있는 LOT 는 추가하지 않음 (LOT 단위, 거래명세서번호로 스캔하면 아직 없는 LOT 만 추가)
            HashSet<string> scanned = new HashSet<string>();
            for (int i = 0; i < MODEL_G1.Rows.Count; i++) scanned.Add(MODEL_G1.GetText(i, "LOTKEY"));
            for (int i = dt.Rows.Count - 1; i >= 0; i--)
            {
                if (scanned.Contains(ItsData.GetText(dt, i, "LOTKEY"))) dt.Rows.RemoveAt(i);
            }
            if (dt.Rows.Count == 0)
            {
                ShowMessageBox("", "이미 스캔한 LOT 입니다. (" + barcode + ")");
                return;
            }

            if (MODEL_G1.Rows.Count == 0)
            {
                MODEL_G1.SetData(dt);
            }
            else
            {
                MODEL_G1.AddRow(dt);
            }
            (GRID_G1.View as TableView).BestFitColumns();

            txt_BARCODE.Focus();
        }

        // 스캔 목록의 거래명세서번호 (중복 제거)
        private List<string> GetInvoiceKeys()
        {
            List<string> keys = new List<string>();
            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                string key = MODEL_G1.GetText(i, "INVOICEKEY");
                if (key != "" && !keys.Contains(key)) keys.Add(key);
            }
            return keys;
        }
    }
}
