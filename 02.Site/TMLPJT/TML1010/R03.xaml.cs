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
using System.Data;
using ITSLIB;

namespace TML1010
{
    /// <summary>
    /// // 2026-11-09 [무상사급 실적 등록] TML2010_R01(사내 생산실적등록)과 같은 방식
    /// 작업장 = 로그인 외주처의 작업장 고정, 생산공정 선택, 생산설비 없음, 주야구분 기본 주간
    /// 투입바코드 스캔 → BOM·라우팅 확인 (같은 작업장의 다른 공정이면 기본공정으로 자동변경 안내) → 투입 등록
    /// 작업완료 → 외주실적(OSCRST) 등록 + 공정이동표(TMLPRINT.PRD_1) 출력. 실적삭제·공정이동표 재출력은 아래 최근 실적에서 선택
    /// </summary>
    public partial class R03 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();   // 투입품번정보
        ItsModelPanel MODEL_B1 = new ItsModelPanel();   // 생산실적정보
        ItsModelPanel MODEL_A1 = new ItsModelPanel();   // 생산품목선택 팝업
        ItsModelPanel MODEL_A11 = new ItsModelPanel();  // 공정이동표 발행 팝업
        ItsModelGrid MODEL_G12 = new ItsModelGrid();    // 공정이동표 발행 실적로트

        ItsModelGrid MODEL_G1 = new ItsModelGrid();     // 투입 LOT
        ItsModelGrid MODEL_G3 = new ItsModelGrid();     // 최근 실적
        ItsModelGrid MODEL_G5 = new ItsModelGrid();     // 생산품목선택

        private bool inHouse = false;   // 사내 계정 (외주 작업장을 직접 선택)
        private string chgPrccd = "";  // 라우팅 불일치 시 바꿀 기본공정
        private int cbVal = 0;          // 생산품 CBYN (0 일반, 1 콤비, 2 이상 피스수)
        private string partnerCd = "";  // 콤비 상대품 품목코드

        public R03()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.InitData();
            MODEL_S1.EventValueChanged += MODEL_S1_EventValueChanged;

            MODEL_B1.Binding(PANEL_B1);
            MODEL_B1.InitData();
            MODEL_B1.EventValueChanged += MODEL_B1_EventValueChanged;

            MODEL_A1.Binding(PANEL_A1);

            MODEL_G1.Binding(GRID_G1);
            MODEL_G1.EventValueChanged += MODEL_G1_EventValueChanged;
            MODEL_G3.Binding(GRID_G3);
            MODEL_G5.Binding(GRID_G5);

            MODEL_A11.Binding(PANEL_A11);
            MODEL_G12.Binding(GRID_G12);

            // 공정이동표 발행 팝업 프린터 목록 (TMLMAIN 프린터 설정과 같은 방식)
            CMB_PRINT.ItemClear();
            foreach (string printer in ItsPrinter.GetPrinterList())
            {
                CMB_PRINT.AddItem(printer, printer);
            }
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            POPUP_A1.ApplyTemplate();
            SetTMLPOPTitle(POPUP_A1, "생산품목선택");
            SetTMLPOPTitle(POPUP_A11, "공정이동표 발행");

            MODEL_B1.SetValue("WORKSDAY", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_B1.SetValue("WORKEDAY", DateTime.Now.ToString("yyyy-MM-dd"));
            // 2026-12-18 주야구분 자동 선택 (콤보 목록이 다 들어온 뒤. 시작·종료시간, 작업일은 MODEL_B1_EventValueChanged 에서) - 사내 생산실적등록(TML2010_R01)과 같음
            Dispatcher.BeginInvoke(new Action(AutoSelectDntp), System.Windows.Threading.DispatcherPriority.Background);

            // 작업장 = 로그인 외주처의 작업장 : 작업장 콤보(DC_COMBO LINECD) REF02 에 외주처 코드 → 그 외주처 작업장만 나옴, 첫 작업장 선택
            // 2026-11-16 사내 계정(외주처 없음) 은 외주 작업장 전체에서 직접 선택, 외주 계정은 자기 외주처의 작업장
            string custcd = ItsLocalInfo.TMLCUSTCD ?? "";
            inHouse = (custcd == "");
            MODEL_S1.SetValue("CUSTCD", custcd);
            CMB_LINECD.ReadOnly = !inHouse;

            if (inHouse)
            {
                MODEL_S1.SetRef02("LINECD", "*");   // 외주 작업장 전체
                if (CMB_LINECD.ModelCombo == null || CMB_LINECD.ModelCombo.Rows.Count <= 1)
                {
                    ShowMessageBox("", "선택할 외주 작업장이 없습니다. 작업장 관리에서 외주처를 지정하세요.");
                }
                return;   // 작업장을 고르면 MODEL_S1_EventValueChanged 에서 외주처·공정을 정함
            }

            MODEL_S1.SetRef02("LINECD", custcd);

            string linecd = "";
            if (CMB_LINECD.ModelCombo != null)
            {
                foreach (DataRow row in CMB_LINECD.ModelCombo.Rows)
                {
                    if (row["Value"].ToString() != "") { linecd = row["Value"].ToString(); break; }
                }
            }
            if (linecd == "")
            {
                ShowMessageBox("", "외주처의 작업장이 없습니다. 작업장 관리에서 외주처를 지정하세요.");
                return;
            }
            MODEL_S1.SetRef01("PRCCD", linecd);   // 생산공정 콤보 REF01 = 작업장
            MODEL_S1.SetValue("LINECD", linecd);

            TXT_SCANLOT.SetFocus();
        }

        private void MODEL_S1_EventValueChanged(string fieldName)
        {
            if (fieldName == "LINECD")
            {
                MODEL_S1.SetRef01("PRCCD", MODEL_S1.GetText("LINECD"));

                // 사내 계정: 고른 외주 작업장의 외주처를 실적 외주처로 사용
                if (inHouse)
                {
                    string linecd = MODEL_S1.GetText("LINECD");
                    string oscCust = "";
                    if (linecd != "")
                    {
                        DataSet dsLine = ItsMaria.Query("SELECT OSCCUSTCD FROM MSTLINE WHERE LINECD = '" + linecd.Replace("'", "''") + "' LIMIT 1;");
                        if (dsLine != null && dsLine.Tables.Count > 0 && dsLine.Tables[0].Rows.Count > 0)
                        {
                            oscCust = dsLine.Tables[0].Rows[0][0].ToString();
                        }
                    }
                    MODEL_S1.SetValue("CUSTCD", oscCust);
                }
            }

            // 작업장·공정이 바뀌면 투입 LOT 다시 조회
            if (fieldName == "LINECD" || fieldName == "PRCCD")
            {
                if (MODEL_S1.GetText("LINECD") != "" && MODEL_S1.GetText("PRCCD") != "")
                {
                    EventCommand("LIST_INPUT");
                }
                else
                {
                    MODEL_G1.Clear();
                    MODEL_G3.Clear();
                    SetItem(null);
                    MODEL_B1.SetValue("GOODQTY", "");
                }
            }
        }

        //2026-12-18 작업종료일 = 작업시작일, 종료시간이 시작시간보다 이르면(야간 16:00~02:00) 다음날
        private void SetWorkEDay()
        {
            DateTime sday;
            if (!DateTime.TryParse(MODEL_B1.GetText("WORKSDAY"), out sday)) return;

            string stime = MODEL_B1.GetText("WORKSTIME"), etime = MODEL_B1.GetText("WORKETIME");
            bool nextDay = stime.Length >= 5 && etime.Length >= 5 && etime.Substring(0, 5).CompareTo(stime.Substring(0, 5)) < 0;
            MODEL_B1.SetValue("WORKEDAY", sday.AddDays(nextDay ? 1 : 0).ToString("yyyy-MM-dd"));
        }

        //2026-12-18 주간 시작 시각: 주야구분 콤보의 주간(PP161100N) 이름 예) 주간(06:00~16:00) 에서 읽음, 못 읽으면 06:00
        private string DayStartTime()
        {
            try
            {
                DataView view = CMB_DNTP.ItemsSource as DataView;
                if (view != null)
                {
                    foreach (DataRowView row in view)
                    {
                        if (Convert.ToString(row["Value"]) != "PP161100N") continue;
                        string nm = Convert.ToString(row["Label"]);
                        int idx = nm.IndexOf("~");
                        if (idx >= 5) return nm.Substring(idx - 5, 5);
                    }
                }
            }
            catch { }
            return "06:00";
        }

        //2026-12-18 주야구분 자동 선택 (비어 있을 때만): 지금 시각이 주간(PP161100N) 시간 안이면 주간, 아니면 야간(PP161102N)
        //  주간 시간은 주야구분 콤보 이름 예) 주간(06:00~16:00) 에서 읽음. 02:00~06:00 처럼 어느 근무조에도 안 드는 시간은 야간
        //  (야간이면 작업시작일은 MODEL_B1_EventValueChanged 가 주간 시작 전이면 어제로 넣음)
        private void AutoSelectDntp()
        {
            if (MODEL_B1.GetText("DNTP") != "") return;

            string dayStart = "", dayEnd = "";
            try
            {
                DataView view = CMB_DNTP.ItemsSource as DataView;
                if (view == null) return;   // 콤보 목록이 아직 없으면 건너뜀
                foreach (DataRowView row in view)
                {
                    if (Convert.ToString(row["Value"]) != "PP161100N") continue;
                    string nm = Convert.ToString(row["Label"]);
                    int idx = nm.IndexOf("~");
                    if (idx >= 5 && nm.Length >= idx + 6)
                    {
                        dayStart = nm.Substring(idx - 5, 5);
                        dayEnd = nm.Substring(idx + 1, 5);
                    }
                }
            }
            catch { return; }
            if (dayStart == "" || dayEnd == "") { dayStart = "06:00"; dayEnd = "16:00"; }

            string now = DateTime.Now.ToString("HH:mm");
            bool isDay = now.CompareTo(dayStart) >= 0 && now.CompareTo(dayEnd) < 0;
            MODEL_B1.SetValue("DNTP", isDay ? "PP161100N" : "PP161102N");   // EventValueChanged 가 시작·종료시간, 작업일 채움
        }

        private void MODEL_B1_EventValueChanged(string fieldName)
        {
            if (fieldName == "DNTP")
            {
                // 주야구분 명칭 예) 주간(06:00~16:00) → ~ 왼쪽 5자 시작시간, 오른쪽 5자 종료시간 (작업종료일 계산에 필요해서 작업일보다 먼저 넣음)
                string dntpnm = CMB_DNTP.SelectedLabel ?? "";
                int idx = dntpnm.IndexOf("~");
                if (idx >= 5 && dntpnm.Length >= idx + 6)
                {
                    MODEL_B1.SetValue("WORKSTIME", dntpnm.Substring(idx - 5, 5));
                    MODEL_B1.SetValue("WORKETIME", dntpnm.Substring(idx + 1, 5));
                }

                // 2026-12-18 작업시작일: 야간은 지금이 주간 시작(06:00) 전이면 어제(자정 넘은 야간), 아니면 오늘. 주간은 오늘 (전에는 야간이면 시각과 상관없이 어제)
                bool night = MODEL_B1.GetText("DNTP") == "PP161102N";
                bool beforeDay = DateTime.Now.ToString("HH:mm").CompareTo(DayStartTime()) < 0;
                MODEL_B1.SetValue("WORKSDAY", DateTime.Now.AddDays(night && beforeDay ? -1 : 0).ToString("yyyy-MM-dd"));
                SetWorkEDay();
            }
            else if (fieldName == "WORKSDAY")
            {
                SetWorkEDay();   // 작업시작일을 직접 바꾸면 작업종료일도 따라감 (야간이면 다음날)
            }
        }

        private void MODEL_G1_EventValueChanged(int rowIndex, string fieldName)
        {
            if (fieldName == "USEQTY") CalcGoodQty();
        }

        // 양품수량 : 일반·콤비 = 투입 LOT 사용량 합계 (콤비는 상대품도 같은 수량으로 등록), 피스(CBYN 2 이상) = 합계 × 피스수
        private void CalcGoodQty()
        {
            decimal sumqty = 0;
            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                sumqty += MODEL_G1.GetDecimal(i, "USEQTY");
            }
            if (cbVal >= 2) sumqty *= cbVal;
            MODEL_B1.SetValue("GOODQTY", sumqty > 0 ? sumqty.ToString("#,0") : "");
            MODEL_B1.SetValue("PARTNERQTY", cbVal == 1 && sumqty > 0 ? sumqty.ToString("#,0") : "");   // 콤비 상대품 양품수량 (= 같은 수량)
        }

        // 생산품 표시 (dt 가 없으면 비움)
        private void SetItem(DataTable dt)
        {
            // 생산구분 (일반/피스/콤비)·피스수
            int cb = 0;
            if (dt != null) int.TryParse(ItsData.GetText(dt, 0, "CBVAL"), out cb);
            cbVal = cb;
            partnerCd = dt == null ? "" : ItsData.GetText(dt, 0, "PARTNERCD");
            MODEL_S1.SetValue("PRDTPNM", dt == null ? "" : ItsData.GetText(dt, 0, "PRDTPNM"));
            MODEL_S1.SetValue("PARTNERCD", partnerCd);
            MODEL_S1.SetValue("PARTNERNM", dt == null ? "" : ItsData.GetText(dt, 0, "PARTNERNM"));
            MODEL_S1.SetValue("PARTNERSPEC", dt == null ? "" : ItsData.GetText(dt, 0, "PARTNERSPEC"));

            // 콤비 생산품일 때만 상대품 정보·콤비양품수량 표시
            Visibility vis = cb == 1 ? Visibility.Visible : Visibility.Collapsed;
            TXT_PARTNERCD.Visibility = vis;
            TXT_PARTNERNM.Visibility = vis;
            TXT_PARTNERSPEC.Visibility = vis;
            TXT_PARTNERQTY.Visibility = vis;

            MODEL_S1.SetValue("ITEMID", dt == null ? "" : ItsData.GetText(dt, 0, "ITEMID"));
            MODEL_S1.SetValue("ITEMCD", dt == null ? "" : ItsData.GetText(dt, 0, "ITEMCD"));
            MODEL_S1.SetValue("ITEMNM", dt == null ? "" : ItsData.GetText(dt, 0, "ITEMNM"));
            MODEL_S1.SetValue("ITEMSPEC", dt == null ? "" : ItsData.GetText(dt, 0, "ITEMSPEC"));
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            if (commandName == "SCAN_LOT")
            {   // 투입바코드 스캔
                if (MODEL_S1.GetText("SCANLOT") == "") return;

                ItsMaria.Set("TML1010_R03", "SCAN_LOT");
                ItsMaria.AddModel(MODEL_S1);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    MODEL_S1.SetValue("SCANLOT", "");
                    TXT_SCANLOT.SetFocus();
                    return;
                }

                // 선택한 공정으로 지정된 라우팅이 없음 → 알림 후 기본공정으로 변경 (작업장은 외주처 고정)
                if (ItsData.GetText(ds.Tables[0], 0, "RESULT") == "NO_BOM")
                {
                    chgPrccd = ItsData.GetText(ds.Tables[0], 0, "PRCCD");
                    ShowMessageBox("CHANGE_PRC", ItsData.GetText(ds.Tables[0], 0, "MSG"));
                    return;
                }

                MODEL_A1.InitData();
                MODEL_A1.SetData(ds.Tables[0]);
                MODEL_G5.SetData(ds.Tables[0]);

                if (MODEL_G5.Rows.Count == 0)
                {
                    ShowMessageBox("", "생산할 수 있는 품목이 없습니다.");
                    MODEL_S1.SetValue("SCANLOT", "");
                    TXT_SCANLOT.SetFocus();
                    return;
                }

                if (MODEL_G5.Rows.Count > 1)
                {   // 생산품이 여러 개면 팝업에서 선택
                    PANEL_A1.Show();
                    return;
                }
                EventCommand("SEL_ITEM");
            }
            else if (commandName == "SEL_ITEM")
            {   // 생산품 선택 → 저장 → 스캔한 LOT 투입
                int row = MODEL_G5.Rows.Count == 1 ? 0 : MODEL_G5.CurrentIndex;
                if (row < 0 || MODEL_G5.GetText(row, "ITEMID") == "")
                {
                    ShowMessageBox("", "생산할 품목을 선택하세요.");
                    return;
                }

                // 이미 투입된 LOT 의 생산품과 다르면 막음
                if (MODEL_S1.GetText("ITEMID") != "" && MODEL_S1.GetText("ITEMID") != MODEL_G5.GetText(row, "ITEMID") && MODEL_G1.Rows.Count > 0)
                {
                    PANEL_A1.Close();
                    ShowMessageBox("", "이미 투입된 LOT 의 생산품과 다른 품목입니다.\n작업완료하거나 초기화한 뒤 스캔하세요.");
                    MODEL_S1.SetValue("SCANLOT", "");
                    TXT_SCANLOT.SetFocus();
                    return;
                }

                MODEL_S1.SetValue("ITEMID", MODEL_G5.GetText(row, "ITEMID"));
                MODEL_S1.SetValue("ITEMCD", MODEL_G5.GetText(row, "ITEMCD"));
                MODEL_S1.SetValue("ITEMNM", MODEL_G5.GetText(row, "ITEMNM"));
                MODEL_S1.SetValue("ITEMSPEC", MODEL_G5.GetText(row, "ITEMSPEC"));
                PANEL_A1.Close();

                ItsMaria.Set("TML1010_R03", "SET_LINEITEM");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                ItsMaria.Set("TML1010_R03", "ADD_INPUT");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    MODEL_S1.SetValue("SCANLOT", "");
                    TXT_SCANLOT.SetFocus();
                    return;
                }

                MODEL_S1.SetValue("SCANLOT", "");
                EventCommand("LIST_INPUT");
            }
            else if (commandName == "LIST_INPUT")
            {   // 투입 LOT·생산품·최근 실적 조회
                ItsMaria.Set("TML1010_R03", "LIST_INPUT");
                ItsMaria.AddModel(MODEL_S1);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                // 2026-12-23 다시 조회하면 사용량이 현재고로 채워지므로, 직접 고친 사용량은 LOT 별로 기억했다가 되돌림
                Dictionary<string, decimal> edited = new Dictionary<string, decimal>();
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    decimal qty = MODEL_G1.GetDecimal(i, "USEQTY");
                    if (qty != MODEL_G1.GetDecimal(i, "LOTQTY")) edited[MODEL_G1.GetText(i, "LOTKEY")] = qty;
                }

                MODEL_G1.SetData(ds.Tables[0]);
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    decimal qty;
                    if (edited.TryGetValue(MODEL_G1.GetText(i, "LOTKEY"), out qty)) MODEL_G1.SetValue(i, "USEQTY", qty);
                }
                SetItem(ds.Tables[1].Rows.Count > 0 ? ds.Tables[1] : null);
                MODEL_G3.SetData(ds.Tables[2]);
                CalcGoodQty();
                TXT_SCANLOT.SetFocus();
            }
            else if (commandName == "DEL_INPUT")
            {
                if (MODEL_G1.CurrentIndex < 0) return;
                ShowMessageBox(commandName, "투입을 취소하시겠습니까?");
            }
            else if (commandName == "CLEAR_INPUT")
            {
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "") return;
                ShowMessageBox(commandName, "투입 LOT 와 생산품을 모두 지우고 초기화하시겠습니까?");
            }
            else if (commandName == "WORK_DONE")
            {
                if (MODEL_S1.GetText("PRCCD") == "")
                {
                    ShowMessageBox("", "생산공정을 선택하세요.");
                    return;
                }
                if (MODEL_G1.Rows.Count == 0)
                {
                    ShowMessageBox("", "투입바코드를 스캔하세요.");
                    return;
                }
                for (int i = 0; i < MODEL_G1.Rows.Count; i++)
                {
                    decimal useqty = MODEL_G1.GetDecimal(i, "USEQTY");
                    if (useqty <= 0)
                    {
                        ShowMessageBox("", "사용량을 입력하세요. (" + MODEL_G1.GetText(i, "LOTKEY") + ")");
                        return;
                    }
                    if (useqty > MODEL_G1.GetDecimal(i, "LOTQTY"))
                    {
                        ShowMessageBox("", "사용량이 잔여재고량보다 많습니다. (" + MODEL_G1.GetText(i, "LOTKEY") + ")");
                        return;
                    }
                }
                // 확인창 : 생산품 정보, 콤비면 콤비 생산품 정보도 같이 표시 (외주는 불량을 등록하지 않음)
                string msg = "생산품번 : " + MODEL_S1.GetText("ITEMCD")
                           + "\n생산품명 : " + MODEL_S1.GetText("ITEMNM")
                           + "\n양품수량 : " + MODEL_B1.GetText("GOODQTY");
                if (cbVal == 1)
                {
                    msg += "\n\n콤비생산품번 : " + MODEL_S1.GetText("PARTNERCD")
                         + "\n콤비생산품명 : " + MODEL_S1.GetText("PARTNERNM")
                         + "\n콤비양품수량 : " + MODEL_B1.GetText("PARTNERQTY");
                }
                ShowMessageBox(commandName, msg + "\n\n입력 정보가 정확합니까?");
            }
            else if (commandName == "DEL_RST")
            {
                if (MODEL_G3.Rows.Count == 0 || MODEL_G3.CurrentIndex < 0)
                {
                    ShowMessageBox("", "아래 생산실적에서 삭제할 실적을 선택하세요.");
                    return;
                }
                string grp = MODEL_G3.GetText(MODEL_G3.CurrentIndex, "RSTGROUPKEY");
                int grpCnt = 0;
                for (int i = 0; i < MODEL_G3.Rows.Count; i++) if (MODEL_G3.GetText(i, "RSTGROUPKEY") == grp) grpCnt++;
                ShowMessageBox(commandName, "선택한 실적을 삭제하시겠습니까?\n실적로트 : " + MODEL_G3.GetText(MODEL_G3.CurrentIndex, "LOTKEY")
                    + (grpCnt > 1 ? "\n콤비 실적 " + grpCnt + "건이 같이 삭제됩니다." : ""));
            }
            else if (commandName == "POP_MOVE")
            {   // 공정이동표 발행 팝업 (사내 POP 와 같은 방식: 양품·잔량·전체 발행, 작업장은 메인에서 선택한 값)
                if (MODEL_S1.GetText("LINECD") == "")
                {
                    ShowMessageBox("", "생산작업장을 선택하세요.");
                    return;
                }

                MODEL_A11.InitData();
                MODEL_A11.SetValue("SDATE", DateTime.Now.AddDays(-5).ToString("yyyy-MM-dd"));
                MODEL_A11.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));
                MODEL_A11.SetValue("PRINTCNT", 1);
                MODEL_A11.SetValue("PRINT", ItsPrinter.BarcodePrintName);
                MODEL_G12.InitData();

                EventCommand("SEARCH_MOVE");
                PANEL_A11.Show();
            }
            else if (commandName == "SEARCH_MOVE")
            {   // 등록기간의 실적로트 (실적 조회 체크 안 하면 현재고가 있는 로트만)
                TXT_MOVE_TITLE.Text = "공정이동표 인쇄 (기간 : " + MODEL_A11.GetText("SDATE") + " ~ " + MODEL_A11.GetText("EDATE") + ")";

                ItsMaria.Set("TML1010_R03", "LIST_MOVE");
                ItsMaria.AddOne("LINECD", MODEL_S1.GetText("LINECD"));
                ItsMaria.AddOne("WORKSDAY", MODEL_A11.GetText("SDATE"));
                ItsMaria.AddOne("WORKEDAY", MODEL_A11.GetText("EDATE"));
                ItsMaria.AddOne("KEYWORD", MODEL_A11.GetYn("ALLYN"));
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G12.SetData(ds.Tables[0]);

                // 방금 등록한 실적로트는 체크해서 보여줌
                if (newRstLots.Count > 0)
                {
                    for (int i = 0; i < MODEL_G12.Rows.Count; i++)
                    {
                        if (newRstLots.Contains(MODEL_G12.GetText(i, "LOTKEY"))) MODEL_G12.SetChecked(i, true);
                    }
                    newRstLots.Clear();
                }
            }
            else if (commandName == "MOVE_UP" || commandName == "MOVE_DOWN")
            {   // 선택한 행을 위·아래로 (체크 상태도 같이 옮김)
                int row = MODEL_G12.CurrentIndex;
                int target = commandName == "MOVE_UP" ? row - 1 : row + 1;
                if (row < 0 || target < 0 || target >= MODEL_G12.Rows.Count)
                {
                    return;
                }

                bool rowChecked = MODEL_G12.IsChecked(row);
                bool targetChecked = MODEL_G12.IsChecked(target);
                object[] rowValues = MODEL_G12.Rows[row].ItemArray;
                MODEL_G12.Rows[row].ItemArray = MODEL_G12.Rows[target].ItemArray;
                MODEL_G12.Rows[target].ItemArray = rowValues;
                MODEL_G12.SetChecked(row, targetChecked);
                MODEL_G12.SetChecked(target, rowChecked);
                MODEL_G12.SelectRow(target);
            }
            else if (commandName == "PRINT_GOOD" || commandName == "PRINT_REMAIN" || commandName == "PRINT_ALL")
            {   // 양품발행: 실적로트 양품수량, 잔량발행: 실적로트가 사용한 투입로트의 현재고, 전체발행: 로트별로 양품 → 잔량 (체크한 행, 없으면 선택한 행)
                List<int> rows = new List<int>();
                for (int i = 0; i < MODEL_G12.Rows.Count; i++)
                {
                    if (MODEL_G12.IsChecked(i)) rows.Add(i);
                }
                if (rows.Count == 0 && MODEL_G12.Rows.Count > 0 && MODEL_G12.CurrentIndex >= 0)
                {
                    rows.Add(MODEL_G12.CurrentIndex);
                }
                if (rows.Count == 0)
                {
                    ShowMessageBox("", "발행할 실적로트를 선택하세요.");
                    return;
                }

                int copies = (int)MODEL_A11.GetDecimal("PRINTCNT");
                if (copies < 1)
                {
                    ShowMessageBox("", "발행매수(박스 당 수량)를 1 이상 입력하세요.");
                    return;
                }

                string printer = MODEL_A11.GetText("PRINT") != "" ? MODEL_A11.GetText("PRINT") : ItsPrinter.BarcodePrintName;
                List<TMLPRINT.PRD_1> reports = new List<TMLPRINT.PRD_1>();   // 모아서 한 번에 인쇄 (인쇄작업 1개)
                List<TMLPRINT.PRD_4> remainReports = new List<TMLPRINT.PRD_4>();
                int goodCnt = 0, remainCnt = 0;
                foreach (int row in rows)
                {
                    string lotKey = MODEL_G12.GetText(row, "LOTKEY");

                    if (commandName != "PRINT_REMAIN" && MODEL_G12.GetDecimal(row, "GOODQTY") > 0)
                    {
                        if (!AddMoveLot(reports, lotKey, copies)) return;
                        goodCnt++;
                    }

                    if (commandName != "PRINT_GOOD")
                    {
                        int n = AddRemainLots(remainReports, lotKey, copies);
                        if (n < 0) return;
                        remainCnt += n;
                    }
                }

                if (goodCnt == 0 && remainCnt == 0)
                {
                    ShowMessageBox("", commandName == "PRINT_GOOD" ? "발행할 양품수량이 없습니다."
                                     : commandName == "PRINT_REMAIN" ? "현재고가 남은 투입로트가 없습니다."
                                     : "발행할 양품·잔량이 없습니다.");
                    return;
                }

                try
                {
                    TMLPRINT.PRD_1.PrintDirect(reports, printer);
                    TMLPRINT.PRD_4.PrintDirect(remainReports, printer);
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "공정이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
                    return;
                }

                ShowMessageBox("", "공정이동표 양품 " + goodCnt + "건, 잔량 " + remainCnt + "건을 발행했습니다.");
            }
            else if (commandName == "CLOSE_MOVE")
            {   // 공정이동표 발행 팝업 닫기
                PANEL_A11.Close();
            }
        }

        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (commandName == "CHANGE_PRC")
            {   // 기본공정으로 자동변경 후 다시 스캔
                MODEL_S1.SetValue("PRCCD", chgPrccd);
                MODEL_S1.SetValue("SCANLOT", "");
                TXT_SCANLOT.SetFocus();
            }
            else if (commandName == "DEL_INPUT")
            {
                ItsMaria.Set("TML1010_R03", "DEL_INPUT");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddOne("SCANLOT", MODEL_G1.GetText(MODEL_G1.CurrentIndex, "LOTKEY"));
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }
                EventCommand("LIST_INPUT");
            }
            else if (commandName == "CLEAR_INPUT")
            {
                ItsMaria.Set("TML1010_R03", "CLEAR_INPUT");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }
                MODEL_S1.SetValue("SCANLOT", "");
                EventCommand("LIST_INPUT");
            }
            else if (commandName == "WORK_DONE")
            {   // 외주실적 등록
                ItsMaria.Set("TML1010_R03", "WORK_DONE");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddModel(MODEL_B1);
                ItsMaria.AddListGridAll("LOTKEY_LIST", MODEL_G1, "LOTKEY");
                ItsMaria.AddListGridAll("USEQTY_LIST", MODEL_G1, "USEQTY");
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G1.Clear();   // 등록한 사용량은 남기지 않음
                EventCommand("LIST_INPUT");

                // 2026-12-18 외주실적등록 직후 공정이동표 발행 팝업을 띄움 (사내 POP 와 같음: 양품·잔량 중 골라 발행. 방금 등록한 실적로트는 체크해서 보여줌)
                //   이전에는 양품·잔량이 자동으로 출력되었음. 콤비는 결과가 2행 (선택한 생산품 + 상대품)
                string lotKey = "";
                newRstLots.Clear();
                for (int i = 0; i < ds.Tables[0].Rows.Count; i++)
                {
                    string lk = ItsData.GetText(ds.Tables[0], i, "LOTKEY");
                    lotKey += (lotKey == "" ? "" : ", ") + lk;
                    newRstLots.Add(lk);
                }
                EventCommand("POP_MOVE");
                ShowMessageBox("", "생산실적이 등록되었습니다.\n실적로트: " + lotKey);
            }
            else if (commandName == "DEL_RST")
            {
                ItsMaria.Set("TML1010_R03", "DEL_RST");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddOne("OSCRSTKEY", MODEL_G3.GetText(MODEL_G3.CurrentIndex, "OSCRSTKEY"));
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }
                MODEL_G1.Clear();   // 재고가 원복되므로 사용량은 다시 채움
                EventCommand("LIST_INPUT");
                ShowMessageBox("", "실적이 삭제되었습니다.");
            }
        }

        // 공정이동표 발행 팝업이 열릴 때 체크해서 보여줄, 방금 등록한 실적로트
        private List<string> newRstLots = new List<string>();

        // 양품 공정이동표 한 로트를 발행매수만큼 reports 에 추가 (양식 TMLPRINT.PRD_1, TML2010_R01 PRINT_MOVE 와 같은 결과 구조). 실패하면 메시지 후 false
        private bool AddMoveLot(List<TMLPRINT.PRD_1> reports, string lotKey, int copies)
        {
            ItsMaria.Set("TML1010_R03", "PRINT_MOVE");
            ItsMaria.AddOne("LOTKEY", lotKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return false;
            }
            if (ds.Tables[0].Rows.Count == 0)
            {
                ShowMessageBox("", "공정이동표 정보가 없습니다.\n- 로트번호: " + lotKey);
                return false;
            }

            for (int i = 0; i < copies; i++)
            {
                reports.Add(new TMLPRINT.PRD_1(ds, false));
            }
            return true;
        }

        // 잔량 공정이동표: 실적로트가 사용한 투입로트 중 현재고가 남은 것마다 PRD_4 (TML2010_R01 잔량발행과 같은 양식, 데이터는 TML3000_S01 PRINT_REMAIN)
        // 반환: 추가한 투입로트 수 (실패하면 메시지 후 -1)
        private int AddRemainLots(List<TMLPRINT.PRD_4> reports, string rstLot, int copies)
        {
            ItsMaria.Set("TML1010_R03", "LIST_REMAIN");
            ItsMaria.AddOne("LOTKEY", rstLot);
            DataSet dsList = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return -1;
            }

            int cnt = 0;
            for (int i = 0; i < dsList.Tables[0].Rows.Count; i++)
            {
                string lk = ItsData.GetText(dsList.Tables[0], i, "LOTKEY");
                if (lk == "") continue;

                ItsMaria.Set("TML3000_S01", "PRINT_REMAIN");
                ItsMaria.AddOne("LOTKEY", lk);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return -1;
                }
                if (ds.Tables[0].Rows.Count == 0) continue;

                for (int c = 0; c < copies; c++)
                {
                    reports.Add(new TMLPRINT.PRD_4(ds));
                }
                cnt++;
            }
            return cnt;
        }

        private void TXT_SCANLOT_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter)
            {
                EventCommand("SCAN_LOT");
            }
        }
    }
}
