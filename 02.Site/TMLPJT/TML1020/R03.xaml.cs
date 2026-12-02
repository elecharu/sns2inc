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
    /// // 2026-11-12 [사업장 간 이동] SNS 2공장 창고 → 1공장 창고 재고이동
    /// 이동할 LOT 바코드 스캔 → 그리드에 추가 (이동량 기본 = 현재고, 수정 가능) → [등록]
    /// 같은 LOT 번호로 창고별 재고 관리 (프로시저 TML1020_R03 → IO_MOVELOT_WARE, 입출고구분 02 창고이동)
    /// </summary>
    public partial class R03 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelPanel MODEL_S2 = new ItsModelPanel();   // [이동내역삭제] 탭 조회조건
        ItsModelGrid MODEL_G2 = new ItsModelGrid();     // [이동내역삭제] 탭 이동 이력
        ItsModelPanel MODEL_S3 = new ItsModelPanel();   // [재발행] 탭 조회조건 (2026-11-27)
        ItsModelGrid MODEL_G3 = new ItsModelGrid();     // [재발행] 탭 이동 건 목록 (2026-11-27)

        public R03()
        {
            InitializeComponent();

            MODEL_S3.Binding(PANEL_S3);
            MODEL_S3.InitData();

            MODEL_G3.Binding(GRID_G3);
            MODEL_G3.InitData();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.InitData();
            MODEL_S1.EventValueChanged += MODEL_S1_EventValueChanged;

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
            MODEL_S1.SetValue("OUTWARE", "04S200_N");   // 기본 출고창고 : 제품창고
            MODEL_S1.SetValue("SCANLOT", "");

            MODEL_S2.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            MODEL_S3.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S3.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            txt_BARCODE.Focus();
        }

        // 출고창고를 바꾸면 스캔한 LOT 는 다른 창고 것이므로 비움
        private void MODEL_S1_EventValueChanged(string fieldName)
        {
            if (fieldName == "OUTWARE" && MODEL_G1.Rows.Count > 0)
            {
                MODEL_G1.Clear();
            }
        }

        // ===== [이동내역삭제] 탭 : 이동 이력 조회 / 삭제 (프로시저 TML1020_R03 LIST_MOVE, DEL_MOVE → IO_MOVELOT_WARE_DEL) =====
        private void SearchMove()
        {
            ItsMaria.Set("TML1020_R03", "LIST_MOVE");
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

            // 2026-12-02 ERP 에서 이미 생산투입·출하된 이동은 취소 불가 : ERP 프로시저 MES_SAUPJANG_CANCEL_CHECK 로 체크한 LOT 전부 확인한 뒤에 삭제
            for (int i = 0; i < MODEL_G2.ModelCount; i++)
            {
                if (!MODEL_G2.IsChecked(i)) continue;

                string erpMsg = ErpCancelCheck(MODEL_G2.GetText(i, "GROUPKEY"), MODEL_G2.GetText(i, "LOTKEY"));
                if (erpMsg != "")
                {
                    ShowMessageBox("", erpMsg + "\n- 로트번호: " + MODEL_G2.GetText(i, "LOTKEY"));
                    return true;
                }
            }

            ItsMaria.Set("TML1020_R03", "DEL_MOVE");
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
        // 2026-12-02 사업장 간 이동 LOT 1건 취소 가능 여부를 ERP 에 확인 (ERP MS-SQL 프로시저 MES_SAUPJANG_CANCEL_CHECK)
        //   @FAC_CD = 보내는 공장 '07'(2공장), @MES_MOV_NO = MES 이동번호(ERP 로 송신한 MOVENO), @MES_MOV_SQ = 이동순번(송신한 MOVESEQ), @RESULT = 'TRUE'(취소 가능) / 'FALSE'(불가)
        //   ERP 로 아직 송신하지 않은 이동(IF_YN 이 Y 아님)은 ERP 가 모르므로 확인 없이 취소 가능. ERP 접속 정보는 공통코드 ERPDB / STOCK (재고조회와 같음)
        //   취소 가능이면 "", 아니면 사유 문구를 돌려줌 (ERP 접속·확인 실패도 안전하게 취소 불가 처리)
        private string ErpCancelCheck(string groupKey, string lotKey)
        {
            ItsMaria.Set("TML1020_R03", "LIST_ERP_MOVENO");
            ItsMaria.AddOne("GROUPKEY_LIST", groupKey);
            ItsMaria.AddOne("LOTKEY_LIST", lotKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError) return ItsMaria.ErrMessage;
            if (ds.Tables[0].Rows.Count == 0) return "";
            if (ItsData.GetText(ds.Tables[0], 0, "IF_YN") != "Y") return "";

            string moveNo = ItsData.GetText(ds.Tables[0], 0, "MOVENO");
            int moveSeq;
            if (!int.TryParse(ItsData.GetText(ds.Tables[0], 0, "MOVESEQ"), out moveSeq)) moveSeq = 0;

            DataSet dsConn = ItsMaria.Query("SELECT REF01, REF02, REF03, REF04, REF05 FROM COMTYPE WHERE GPCD = 'ERPDB' AND TPCD = 'STOCK' AND USEYN = 'Y' LIMIT 1;");
            if (dsConn == null || dsConn.Tables.Count == 0 || dsConn.Tables[0].Rows.Count == 0 || dsConn.Tables[0].Rows[0]["REF01"].ToString() == "")
            {
                return "ERP 접속 정보가 없어 취소 가능 여부를 확인할 수 없습니다. (공통코드 ERPDB / STOCK)";
            }
            DataRow c = dsConn.Tables[0].Rows[0];
            string port = c["REF02"].ToString() == "" ? "1433" : c["REF02"].ToString();
            string connStr = "Data Source=" + c["REF01"] + "," + port + ";Initial Catalog=" + c["REF03"] + ";User ID=" + c["REF04"] + ";Password=" + c["REF05"] + ";Connect Timeout=15;";

            try
            {
                using (System.Data.SqlClient.SqlConnection conn = new System.Data.SqlClient.SqlConnection(connStr))
                {
                    conn.Open();
                    using (System.Data.SqlClient.SqlCommand cmd = new System.Data.SqlClient.SqlCommand("MES_SAUPJANG_CANCEL_CHECK", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;
                        cmd.CommandTimeout = 30;
                        cmd.Parameters.AddWithValue("@FAC_CD", "07");
                        cmd.Parameters.AddWithValue("@MES_MOV_NO", moveNo);
                        cmd.Parameters.AddWithValue("@MES_MOV_SQ", moveSeq);
                        System.Data.SqlClient.SqlParameter result = new System.Data.SqlClient.SqlParameter("@RESULT", SqlDbType.VarChar, 5);
                        result.Direction = ParameterDirection.Output;
                        cmd.Parameters.Add(result);
                        cmd.ExecuteNonQuery();

                        if (Convert.ToString(result.Value).Trim().ToUpper() != "TRUE")
                        {
                            return "ERP 에서 이미 사용(생산투입·출하)된 이동이라 취소할 수 없습니다.";
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                return "ERP 취소 가능 여부 확인에 실패했습니다. 잠시 후 다시 시도하세요.\n" + ex.Message;
            }

            return "";
        }
        // ===== [재발행] 탭 : 이동 건 조회 / 재고이동표 재발행 (프로시저 TML1020_R03 LIST_MOVE_GROUP, PRINT_MOVE) 2026-11-27 =====
        private void SearchReprint()
        {
            ItsMaria.Set("TML1020_R03", "LIST_MOVE_GROUP");
            ItsMaria.AddModel(MODEL_S3);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_G3.SetData(ds.Tables[0]);
        }

        // 조회·재발행 버튼 처리. 처리했으면 true
        private bool EventCommandReprint(string commandName)
        {
            if (commandName == "SEARCH_REPRINT")
            {
                if (MODEL_S3.GetText("SDATE") == "" || MODEL_S3.GetText("EDATE") == "")
                {
                    ShowMessageBox("", "이동일자를 선택하세요.");
                    return true;
                }

                SearchReprint();
                return true;
            }
            else if (commandName == "REPRINT_MOVE")
            {
                int cnt = 0;
                for (int i = 0; i < MODEL_G3.ModelCount; i++)
                {
                    if (MODEL_G3.IsChecked(i)) cnt++;
                }
                if (cnt == 0)
                {
                    ShowMessageBox("", "재발행할 이동 건을 체크하세요.");
                    return true;
                }

                ShowMessageBox(commandName, "체크한 이동 건 " + cnt + "건의 재고이동표를 재발행하시겠습니까?");
                return true;
            }

            return false;
        }

        // 재발행 확인 후 처리: 이동 건마다 재고이동표 한 장 (등록 때와 같은 양식·프린터). 처리했으면 true
        private bool EventMessageReprint(string commandName)
        {
            if (commandName != "REPRINT_MOVE") return false;

            int printCnt = 0;
            try
            {
                for (int i = 0; i < MODEL_G3.ModelCount; i++)
                {
                    if (!MODEL_G3.IsChecked(i)) continue;

                    ItsMaria.Set("TML1020_R03", "PRINT_MOVE");
                    ItsMaria.AddOne("GROUPKEY_LIST", MODEL_G3.GetText(i, "GROUPKEY"));
                    DataSet ds = ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", ItsMaria.ErrMessage);
                        return true;
                    }
                    if (ds.Tables.Count < 3 || ds.Tables[1].Rows.Count == 0 || ds.Tables[2].Rows.Count == 0) continue;

                    TMLPRINT.MTR_5 rptMove = new TMLPRINT.MTR_5(ds);
                    rptMove.PrintDirect(ItsPrinter.BarcodePrintName);
                    printCnt++;
                }
            }
            catch (Exception ex)
            {
                ShowMessageBox("", "재고이동표 출력에 실패했습니다. 프린터를 확인해주세요." + (printCnt > 0 ? " (" + printCnt + "건은 출력됨)" : "") + "\n" + ex.Message);
                return true;
            }

            ShowMessageBox("", "재고이동표를 재발행했습니다. (" + printCnt + "건)");
            return true;
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            if (EventCommandHistory(commandName)) return;
            if (EventCommandReprint(commandName)) return;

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
                    ShowMessageBox("", "이동일자를 선택하세요.");
                    return;
                }
                if (MODEL_S1.GetText("OUTWARE") == "")
                {
                    ShowMessageBox("", "출고창고를 선택하세요.");
                    return;
                }
                if (MODEL_S1.GetText("INWARE") == "")
                {
                    ShowMessageBox("", "입고창고를 선택하세요.");
                    return;
                }
                if (MODEL_G1.Rows.Count == 0)
                {
                    ShowMessageBox("", "이동할 LOT 바코드를 스캔하세요.");
                    return;
                }

                decimal totQty = 0;
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    decimal moveQty = MODEL_G1.GetDecimal(i, "MOVEQTY");
                    if (moveQty <= 0)
                    {
                        ShowMessageBox("", "이동량을 입력하세요. (" + MODEL_G1.GetText(i, "LOTKEY") + ")");
                        return;
                    }
                    if (moveQty > MODEL_G1.GetDecimal(i, "LOTQTY"))
                    {
                        ShowMessageBox("", "이동량이 잔여재고량보다 많습니다. (" + MODEL_G1.GetText(i, "LOTKEY") + ")");
                        return;
                    }
                    totQty += moveQty;
                }

                ShowMessageBox(commandName, MODEL_S1.GetText("MOVEDATE") + " 일자로 LOT " + MODEL_G1.Rows.Count + "개, 총 " + totQty.ToString("#,0") + " 을(를) 사업장 간 이동 하시겠습니까?");
            }
        }

        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (EventMessageHistory(commandName)) return;
            if (EventMessageReprint(commandName)) return;

            if (commandName == "ADD_MOVE")
            {
                ItsMaria.Set("TML1020_R03", "ADD_MOVE");
                ItsMaria.AddModel(MODEL_S1);
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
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
                MODEL_S1.SetValue("SCANLOT", "");
                // 재고이동표 출력 (확인창 없이 POP 에서 고른 프린터로). 양식은 COMPJT\TMLPRINT 의 MTR_5 (AAALIB\TMLPRINT.exe)
                try
                {
                    if (ds.Tables.Count > 2 && ds.Tables[2].Rows.Count > 0)
                    {
                        TMLPRINT.MTR_5 rptMove = new TMLPRINT.MTR_5(ds);
                        rptMove.PrintDirect(ItsPrinter.BarcodePrintName);
                    }
                    ShowMessageBox("", "사업장 간 이동 되었습니다. (LOT " + ItsData.GetText(ds.Tables[0], 0, "LOTCNT") + "개)");
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "사업장 간 이동은 되었으나 재고이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
                }
                txt_BARCODE.Focus();
            }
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
                if (MODEL_G1.GetText(i, "LOTKEY") == lotKey)
                {
                    ShowMessageBox("", "이미 스캔한 LOT 입니다. (" + lotKey + ")");
                    return;
                }
            }

            ItsMaria.Set("TML1020_R03", "SCAN_LOT");
            ItsMaria.AddOne("OUTWARE", MODEL_S1.GetText("OUTWARE"));
            ItsMaria.AddOne("SCANLOT", lotKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            if (ds.Tables[0].Rows.Count == 0) return;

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
