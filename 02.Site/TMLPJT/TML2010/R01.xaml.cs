using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Navigation;
using System.Windows.Shapes;
using ITSLIB;
using DevExpress.Xpf.Grid;

namespace TML2010
{
    /// <summary>
    /// 생산실적등록
    /// </summary>
    public partial class R01 : ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel(); //투입품번정보
        ItsModelPanel MODEL_B1 = new ItsModelPanel(); //생산실적정보

        ItsModelPanel MODEL_A1 = new ItsModelPanel(); //생산품목선택
        ItsModelPanel MODEL_A2 = new ItsModelPanel(); //불량등록
        ItsModelPanel MODEL_A3 = new ItsModelPanel(); //비가동등록
        ItsModelPanel MODEL_A4 = new ItsModelPanel(); //작업자선택 사원 찾기 (2026-12-01, EMPFIND)
        ItsModelPanel MODEL_A5 = new ItsModelPanel(); //설비 일상점검
        ItsModelPanel MODEL_A7 = new ItsModelPanel(); //점검값 입력(숫자)
        ItsModelPanel MODEL_A9 = new ItsModelPanel(); //문제점/조치사항
        ItsModelPanel MODEL_A10 = new ItsModelPanel(); //자주검사 등록
        ItsModelPanel MODEL_A11 = new ItsModelPanel(); //공정이동표 발행

        ItsModelGrid MODEL_G1 = new ItsModelGrid(); //투입목록
        ItsModelGrid MODEL_G2 = new ItsModelGrid(); //작업자
        ItsModelGrid MODEL_G3 = new ItsModelGrid(); //불량
        ItsModelGrid MODEL_G4 = new ItsModelGrid(); //비가동
        ItsModelGrid MODEL_G5 = new ItsModelGrid(); //생산품목선택
        ItsModelGrid MODEL_G6 = new ItsModelGrid(); //작업자선택
        ItsModelGrid MODEL_G7 = new ItsModelGrid(); //일상점검 실적
        ItsModelGrid MODEL_G9 = new ItsModelGrid(); //일상점검 등록·수정 항목 (2026-12-28 일상점검 팝업 오른쪽 표)
        ItsModelGrid MODEL_G10 = new ItsModelGrid(); //자주검사 검사항목
        ItsModelGrid MODEL_G12 = new ItsModelGrid(); //공정이동표 발행 실적로트
        ItsModelGrid MODEL_G13 = new ItsModelGrid(); //실적삭제 최근 실적
        ItsModelGrid MODEL_G14 = new ItsModelGrid(); //불량실적 (이 작업조 실적 불량, 2026-12-01)
        ItsModelGrid MODEL_G15 = new ItsModelGrid(); //금일 자주검사 내역 (이 라인 전체, 2026-12-30)

        // 2026-12-01 자주검사 등록 알림 (한 작업조에 여러 번 하는 항목): 1분마다 확인, 한 번 알린 내용은 다시 띄우지 않음
        private System.Windows.Threading.DispatcherTimer _dueTimer;
        private HashSet<string> _dueShown = new HashSet<string>();

        private decimal cbVal = 0;     //2026-12-23 생산품 CBYN (2 이상이면 피스 배수, 양품수량 = 사용량 × 배수)
        private string chgLinecd = ""; //BOM 불일치 시 바꿀 작업장
        private string chgPrccd = "";  //BOM 불일치 시 바꿀 공정
        private string chgEqmcd = "";  //로트 생산 라인 불일치 시 바꿀 생산라인
        private string chgScanLot = "";  //로트 생산 라인 불일치 시 다시 스캔할 로트

        private const string SHIP_PRCCD = "I2M1400_N"; //출하검사공정 (공정이동표 발행 팝업에서 라벨 관련 칸·버튼을 보임)

        public R01()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.InitData();
            MODEL_S1.EventValueChanged += MODEL_S1_EventValueChanged;

            MODEL_B1.Binding(PANEL_B1);
            MODEL_B1.InitData();
            MODEL_B1.EventValueChanged += MODEL_B1_EventValueChanged;

            //양품수량은 텍스트 칸이라 정렬 속성이 없음 → 안쪽 입력칸을 찾아 오른쪽 정렬
            TextBox goodqtyBox = TXT_GOODQTY.FindName("textBox") as TextBox;
            if (goodqtyBox != null)
            {
                goodqtyBox.HorizontalContentAlignment = HorizontalAlignment.Right;
                goodqtyBox.Foreground = Brushes.Blue;
                goodqtyBox.FontWeight = FontWeights.Bold;
            }

            // 불량수량 값은 빨간 글자 (공통 Number 가 값이 바뀔 때마다 검정으로 되돌려 다시 지정)
            DevExpress.Xpf.Editors.SpinEdit badqtyBox = NUM_BADQTY.FindName("numericBox") as DevExpress.Xpf.Editors.SpinEdit;
            if (badqtyBox != null)
            {
                badqtyBox.Foreground = Brushes.Red;
                badqtyBox.FontWeight = FontWeights.Bold;
                badqtyBox.EditValueChanged += (s, e) => badqtyBox.Foreground = Brushes.Red;
            }

            // 주야구분·작업일·시간은 값만 굵게 (라벨은 그대로)
            foreach (Control valueBox in new object[] { CMB_DNTP.FindName("comboBox"), DT_WORKSDAY.FindName("dateEdit"), DT_WORKEDAY.FindName("dateEdit"),
                                                        TM_WORKSTIME.FindName("textEdit"), TM_WORKETIME.FindName("textEdit") }.OfType<Control>())
            {
                valueBox.FontWeight = FontWeights.Bold;
            }

            // 상단 투입품번정보도 값만 굵게 (콤보·텍스트 칸)
            foreach (FrameworkElement item in PANEL_S1.Children)
            {
                Control valueBox = (item.FindName("comboBox") ?? item.FindName("textBox")) as Control;
                if (valueBox != null) valueBox.FontWeight = FontWeights.Bold;
            }

            MODEL_A1.Binding(PANEL_A1);
            MODEL_A2.Binding(PANEL_A2);
            MODEL_A2.EventValueChanged += MODEL_A2_EventValueChanged;
            MODEL_A3.Binding(PANEL_A3);
            MODEL_A4.Binding(PANEL_A4);

            // 2026-12-01 작업자 팝업 사원 찾기: 칠 때마다 거름 (입력칸 안쪽 TextBox 의 글자 바뀜)
            TextBox empFindBox = TXT_EMPFIND.FindName("textBox") as TextBox;
            if (empFindBox != null)
            {
                empFindBox.TextChanged += (s, e) => FilterEmpList(empFindBox.Text);
            }
            MODEL_A5.Binding(PANEL_A5);
            MODEL_A7.Binding(PANEL_A7);
            MODEL_A9.Binding(PANEL_A9);
            MODEL_A10.Binding(PANEL_A10);
            // 2026-12-30 화면에 없는 칸(품목ID·품목코드)을 미리 등록. 안 하면 처음 값을 넣을 때 칸을 만들면서 팝업 전체 값이 초기화됨 (첫 번째 열 때만 칸이 비던 원인)
            MODEL_A10.FieldType("ITEMID", ItsEnums.FieldTypes.String);
            MODEL_A10.FieldType("ITEMCD", ItsEnums.FieldTypes.String);
            MODEL_A10.FieldType("REVNUM", ItsEnums.FieldTypes.String);
            MODEL_A10.InitData();
            MODEL_A10.EventValueChanged += MODEL_A10_EventValueChanged;
            MODEL_A11.Binding(PANEL_A11);
            MODEL_A11.FieldType("PRINT", ItsEnums.FieldTypes.String);
            MODEL_A11.FieldType("LABELPRINT", ItsEnums.FieldTypes.String);
            MODEL_A11.InitData();

            MODEL_G1.Binding(GRID_G1);
            MODEL_G1.EventValueChanged += MODEL_G1_EventValueChanged;
            MODEL_G2.Binding(GRID_G2);
            MODEL_G3.Binding(GRID_G3);
            MODEL_G4.Binding(GRID_G4);
            MODEL_G5.Binding(GRID_G5);
            MODEL_G6.Binding(GRID_G6);
            MODEL_G7.Binding(GRID_G7);
            MODEL_G7.EventRowChanged += MODEL_G7_EventRowChanged;
            MODEL_G9.Binding(GRID_G9);
            // 2026-11-26 일상점검 점검값 그리드에서 바로 입력 (숫자: 숫자패드, OK/NG: 누를 때마다 OK → NG → 빈칸)
            MODEL_G9.EventValueChanged += MODEL_G9_EventValueChanged;
            (GRID_G9.View as TableView).ShowingEditor += GRID_G9_ShowingEditor;
            GRID_G9.PreviewMouseLeftButtonUp += GRID_G9_PreviewMouseLeftButtonUp;
            this.PreviewKeyDown += KeyPad_PreviewKeyDown;   // 숫자 입력 팝업 키보드 입력

            // 숫자 입력 팝업 끌어서 옮기기 (터치·마우스)
            KEY_DRAG.TouchDown += KeyDrag_TouchDown;
            KEY_DRAG.TouchMove += KeyDrag_TouchMove;
            KEY_DRAG.TouchUp += KeyDrag_TouchUp;
            KEY_DRAG.MouseLeftButtonDown += KeyDrag_MouseDown;
            KEY_DRAG.MouseMove += KeyDrag_MouseMove;
            KEY_DRAG.MouseLeftButtonUp += KeyDrag_MouseUp;
            KEY_ZOOMIN.Click += (s, e) => KeyZoom(0.1);    // 숫자 입력 팝업 크기 조절
            KEY_ZOOMOUT.Click += (s, e) => KeyZoom(-0.1);
            // 2026-12-16 키패드가 떠 있어도 뒤 팝업을 닫을 수 있으므로, 자주검사(POPUP_A10)·일상점검(POPUP_A5) 팝업이 닫히면 키패드도 닫음
            POPUP_A10.IsVisibleChanged += (s, e) => { if (!(bool)e.NewValue && POPUP_A13.Visibility == Visibility.Visible) KeyPadHide(); };
            POPUP_A5.IsVisibleChanged += (s, e) => { if (!(bool)e.NewValue && POPUP_A13.Visibility == Visibility.Visible) KeyPadHide(); };
            MODEL_G10.Binding(GRID_G10);
            MODEL_G10.EventValueChanged += MODEL_G10_EventValueChanged;           // 자주검사 검사값 입력 → 판정
            (GRID_G10.View as TableView).ShowingEditor += GRID_G10_ShowingEditor;  // 입력 못 하는 칸 막기
            GRID_G10.PreviewMouseLeftButtonUp += GRID_G10_PreviewMouseLeftButtonUp; // 육안 판정 칸 누르기

            // L/R 유무 항목의 L·R 두 줄은 항목 정보·판정 칸을 세로로 합쳐 보여줌 (2026-11-26)
            // 병합 설정은 그리드 Loaded 때 저장된 레이아웃 복원(LoadGridStyle)으로 되돌아가므로 조회할 때마다 다시 켠다 (PrcApplyMerge)
            (GRID_G10.View as TableView).CellMerge += GRID_G10_CellMerge;
            MODEL_G12.Binding(GRID_G12);
            MODEL_G13.Binding(GRID_G13);
            MODEL_G14.Binding(GRID_G14);
            MODEL_G15.Binding(GRID_G15);

            //공정이동표 발행 팝업 프린터 목록 (TMLMAIN 프린터 설정과 같은 방식)
            CMB_PRINT.ItemClear();
            CMB_LABELPRINT.ItemClear();
            foreach (string printer in ItsPrinter.GetPrinterList())
            {
                CMB_PRINT.AddItem(printer, printer);
                CMB_LABELPRINT.AddItem(printer, printer);
            }
        }
        /***************************************************************************************************************************************************************/
        // 2026-12-21 설치된 프린터 중 이름이 같은 것 (띄어쓰기·대소문자 무시). 없으면 윈도우 기본 프린터
        private string FindPrinterByName(string printerName)
        {
            string target = printerName.Replace(" ", "").ToUpper();
            foreach (string printer in ItsPrinter.GetPrinterList())
            {
                if (printer.Replace(" ", "").ToUpper() == target) return printer;
            }
            return ItsLocalInfo.DefaultPrintName;
        }
        /***************************************************************************************************************************************************************/
        private void MODEL_S1_EventValueChanged(string fieldName)
        {
            if (fieldName == "LINECD")
            {
                MODEL_S1.SetRef01("EQMCD", MODEL_S1.GetText("LINECD"));
                MODEL_S1.SetRef01("PRCCD", MODEL_S1.GetText("LINECD"));
            }
            else if (fieldName == "PRCCD")
            {
                MODEL_S1.SetRef02("EQMCD", MODEL_S1.GetText("PRCCD"));
            }
            //else if (fieldName == "EQMCD")
            //{
            //    if (MODEL_S1.GetText("EQMCD") != "" && MODEL_B1.GetText("DNTP") == "")
            //    {
            //        //콤보 값이 모델에 들어가는 도중이라 바로 바꾸면 화면에 반영되지 않음 → 처리 끝난 뒤 비우고 메시지
            //        //이 이벤트가 한 번 선택에 두 번 올 수 있어 이미 비었으면 그냥 끝냄
            //        Dispatcher.BeginInvoke(new Action(() =>
            //        {
            //            if (MODEL_S1.GetText("EQMCD") == "")
            //            {
            //                return;
            //            }

            //            MODEL_S1.SetValue("EQMCD", "");
            //            ShowMessageBox("", "주야구분을 선택하세요.");
            //        }));
            //        return;
            //    }
            //}

            //작업장, 공정이 바뀌면 투입자재로트 조회
            if (fieldName == "LINECD" || fieldName == "PRCCD" || fieldName == "EQMCD")
            {
                // 2026-12-03 출하검사공정은 실적등록 버튼을 숨김 (작업완료만 사용, 버튼 자리는 그대로)
                BTN_REG_RST.Visibility = IsShipPrc() ? Visibility.Hidden : Visibility.Visible;

                if (MODEL_S1.GetText("LINECD") != "" && MODEL_S1.GetText("PRCCD") != "" && MODEL_S1.GetText("EQMCD") != "")
                {
                    EventCommand("LIST_INPUT");
                }
                else
                {
                    GRID_G1.Clear();
                    GRID_G2.Clear();
                    GRID_G3.Clear();
                    GRID_G4.Clear();
                    MODEL_B1.SetValue("BADQTY", 0);
                    MODEL_S1.SetValue("ITEMID", "");
                    MODEL_S1.SetValue("ITEMCD", "");
                    MODEL_S1.SetValue("ITEMNM", "");
                    MODEL_S1.SetValue("ITEMSPEC", "");
                    MODEL_S1.SetValue("PLANQTY_DAY", "");
                    MODEL_S1.SetValue("PLANQTY_NIGHT", "");
                    MODEL_B1.SetValue("GOODQTY", "");
                    cbVal = 0;
                }
            }
        }

        private void MODEL_G1_EventValueChanged(int rowIndex, string fieldName)
        {
            if (fieldName == "USEQTY")
            {
                CalcGoodQty();
            }
        }

        //양품수량 = 투입로트 사용량 합계 - 불량수량 (0 이하면 빈칸)
        // 2026-11-26 조립공정(I2M2000_N)은 투입자재가 2가지 이상일 수 있어 자품목 1개 기준 :
        //            자품목별 사용량 합계 / BOM투입량(BOMRATE) 중 첫 번째 자품목 값 (작업완료 때 IO_PRDRST 가 모두 같은지 확인)
        private void CalcGoodQty()
        {
            decimal sumqty = 0;
            Dictionary<string, decimal> itemQty = new Dictionary<string, decimal>();   // 자품목ID → 사용량 합계 / BOM투입량
            List<string> itemOrder = new List<string>();
            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                decimal useqty;
                if (decimal.TryParse(MODEL_G1.GetText(i, "USEQTY"), out useqty))
                {
                    sumqty += useqty;

                    string itemId = MODEL_G1.GetText(i, "ITEMID");
                    // 프로시저 반영 전(BOMRATE 열 없음)이면 1 (GetValue 는 없는 열이면 메시지창을 띄움)
                    decimal rate = MODEL_G1.Columns.Contains("BOMRATE") ? MODEL_G1.GetDecimal(i, "BOMRATE") : 1;
                    if (rate <= 0) rate = 1;
                    if (!itemQty.ContainsKey(itemId)) { itemQty[itemId] = 0; itemOrder.Add(itemId); }
                    itemQty[itemId] += useqty / rate;
                }
            }

            if (MODEL_S1.GetText("PRCCD") == "I2M2000_N" && itemOrder.Count > 0)
            {
                sumqty = Math.Round(itemQty[itemOrder[0]], 4);
            }

            //2026-12-23 피스 품목(생산품 CBYN 2 이상)은 생산수량 = 사용량 합계 × CBYN (IO_PRDRST 와 같게)
            if (cbVal >= 2) sumqty *= cbVal;

            decimal badqty;
            decimal.TryParse(MODEL_B1.GetText("BADQTY"), out badqty);

            //양품수량 칸은 텍스트 칸 → 0 이하면 빈칸
            //  2026-12-01 사용량이 있고 사용량 = 불량이면 0 (양품 0 실적으로 등록됨)
            MODEL_B1.SetValue("GOODQTY", sumqty > 0 && sumqty - badqty >= 0 ? (sumqty - badqty).ToString("#,0") : "");
        }

        //2026-12-16 작업종료일 = 작업시작일, 종료시간이 시작시간보다 이르면(야간 16:00~02:00) 다음날
        private void SetWorkEDay()
        {
            DateTime sday;
            if (!DateTime.TryParse(MODEL_B1.GetText("WORKSDAY"), out sday)) return;

            string stime = MODEL_B1.GetText("WORKSTIME"), etime = MODEL_B1.GetText("WORKETIME");
            bool nextDay = stime.Length >= 5 && etime.Length >= 5 && etime.Substring(0, 5).CompareTo(stime.Substring(0, 5)) < 0;
            MODEL_B1.SetValue("WORKEDAY", sday.AddDays(nextDay ? 1 : 0).ToString("yyyy-MM-dd"));
        }

        //2026-12-16 주간 시작 시각: 주야구분 콤보의 주간(PP161100N) 이름 예) 주간(06:00~16:00) 에서 읽음, 못 읽으면 06:00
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

        //2026-12-17 주야구분 자동 선택 (비어 있을 때만): 지금 시각이 주간(PP161100N) 시간 안이면 주간, 아니면 야간(PP161102N)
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
                //주야구분 명칭 예) 야간(16:00~02:00) → ~ 왼쪽 5자 시작시간, 오른쪽 5자 종료시간
                //  2026-12-16 종료일 계산에 시간이 필요해서 작업일보다 먼저 넣음
                string dntpnm = CMB_DNTP.SelectedLabel;
                int idx = dntpnm.IndexOf("~");
                if (idx >= 5 && dntpnm.Length >= idx + 6)
                {
                    MODEL_B1.SetValue("WORKSTIME", dntpnm.Substring(idx - 5, 5));
                    MODEL_B1.SetValue("WORKETIME", dntpnm.Substring(idx + 1, 5));
                }

                //2026-12-16 작업시작일 = 작업일: 야간은 지금이 주간 시작(06:00) 전이면 어제(자정 넘은 야간), 아니면 오늘. 주간은 오늘
                //  (전에는 야간이면 시각과 상관없이 어제라서 12-16 저녁 야간이 12-15 로 들어갔음)
                bool night = MODEL_B1.GetText("DNTP") == "PP161102N";
                bool beforeDay = DateTime.Now.ToString("HH:mm").CompareTo(DayStartTime()) < 0;
                MODEL_B1.SetValue("WORKSDAY", DateTime.Now.AddDays(night && beforeDay ? -1 : 0).ToString("yyyy-MM-dd"));
                SetWorkEDay();
                ListShift();   // 2026-12-01 작업조가 바뀜 (작업시작일이 같아도 주야가 바뀌면 다른 작업조)
            }
            else if (fieldName == "WORKSDAY")
            {   // 2026-12-01 작업조(작업시작일 + 주야구분)가 바뀌면 총 양품·불량수량, 불량실적 탭 다시 조회
                SetWorkEDay();   // 2026-12-16 작업종료일도 따라감 (야간이면 다음날)
                ListShift();
            }
        }

        // 2026-12-01 작업자 팝업 사원 찾기: 사원코드나 사원명에 친 글자가 들어간 줄만 보이게 (비우면 전체)
        //   저장(SAVE_LINEEMP)은 체크한 사원으로 통째로 바꾸므로 목록을 다시 조회하지 않고 화면 안에서만 거름
        //   (AddListGrid 는 거른 것과 상관없이 모든 줄의 체크를 넘김 → 안 보이는 기존 작업자도 지워지지 않음)
        private void FilterEmpList(string keyword)
        {
            string k = (keyword ?? "").Trim();
            if (k == "")
            {
                MODEL_G6.DefaultView.RowFilter = "";
                return;
            }

            // RowFilter LIKE 의 특수문자(' [ ] * %)는 감싸서 글자 그대로 찾게 함
            System.Text.StringBuilder sb = new System.Text.StringBuilder();
            foreach (char c in k)
            {
                if (c == '\'') sb.Append("''");
                else if (c == '[' || c == ']' || c == '*' || c == '%') sb.Append('[').Append(c).Append(']');
                else sb.Append(c);
            }
            string esc = sb.ToString();
            MODEL_G6.DefaultView.RowFilter = "EMPCD LIKE '%" + esc + "%' OR EMPNM LIKE '%" + esc + "%'";
        }

        private void MODEL_A2_EventValueChanged(string fieldName)
        {
            //대분류, 중분류가 바뀌면 불량코드 find 필터 변경 후 선택한 불량코드 비움
            if (fieldName == "BADTP1")
            {
                MODEL_A2.SetRef02("BADCD", MODEL_A2.GetText("BADTP1"));
                MODEL_A2.SetValue("BADCD", "");
            }
            else if (fieldName == "BADTP2")
            {
                MODEL_A2.SetRef03("BADCD", MODEL_A2.GetText("BADTP2"));
                MODEL_A2.SetValue("BADCD", "");
            }
            else if (fieldName == "BADCD")
            {   // 2026-11-27 불량코드가 바뀌면 불량상세 목록(생산품 자주검사 기준 중 연결된 검사항목 줄)을 다시 채우고 선택값 비움
                MODEL_A2.SetRef02("BADDETAIL", MODEL_A2.GetText("BADCD"));
                MODEL_A2.SetValue("BADDETAIL", "");
                LoadBadRemark();
            }
            else if (fieldName == "BADDETAIL")
            {
                LoadBadRemark();
            }
        }

        // 2026-12-28 같은 불량코드·불량상세를 이미 등록했으면(수량이 합산되는 줄) 앞 등록의 불량내용을 입력란에 불러옴
        //   → 이어서 쓰고 저장하면 그 전체 내용으로 바뀜. 없으면 빈칸
        private void LoadBadRemark()
        {
            string remark = "";
            if (MODEL_G3.Columns.Contains("REMARK") && MODEL_A2.GetText("BADCD") != "")
            {
                for (int i = 0; i < MODEL_G3.Rows.Count; i++)
                {
                    if (MODEL_G3.GetText(i, "BADCD") == MODEL_A2.GetText("BADCD") && MODEL_G3.GetText(i, "BADDETAIL") == MODEL_A2.GetText("BADDETAIL"))
                    {
                        remark = MODEL_G3.GetText(i, "REMARK");
                        break;
                    }
                }
            }
            MODEL_A2.SetValue("REMARK", remark);
        }
        //비가동 유형 버튼 (TML2040 NontpButton 참고, 라인 대신 작업장 기준)
        private void NontpButton()
        {
            ItsMaria.Set("TML2010_R01", "LIST_NONTP");
            ItsMaria.AddModel(MODEL_S1);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            NONTP_LIST.Clear();
            NONTP_LIST.ButtonWidth = "80";
            NONTP_LIST.ButtonHeight = "50";
            for (int i = 0; i < ds.Tables[0].Rows.Count; i++)
            {
                NONTP_LIST.AddButton(ItsData.GetText(ds.Tables[0], i, "TPNM"), ItsData.GetText(ds.Tables[0], i, "NONTP"));
            }
        }

        //비가동 코드 버튼 (선택한 유형 기준)
        private void NoncdButton()
        {
            ItsMaria.Set("TML2010_R01", "LIST_MSTNON");
            ItsMaria.AddModel(MODEL_S1);
            ItsMaria.AddOne("NONTP", NONTP_LIST.Value);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            NONCD_LIST.Clear();
            NONCD_LIST.ButtonWidth = "80";
            NONCD_LIST.ButtonHeight = "50";
            for (int i = 0; i < ds.Tables[0].Rows.Count; i++)
            {
                NONCD_LIST.AddButton(ItsData.GetText(ds.Tables[0], i, "NONNM"), ItsData.GetText(ds.Tables[0], i, "NONCD"));
            }
        }

        //일상점검 이력 선택 → 오른쪽 점검 표 (2026-12-28 맨 위 '+ 새 점검' 줄은 새 점검 항목, 이력 줄은 그 점검 수정)
        private bool _chkListLoading = false;   // 이력 목록을 채우는 동안은 줄 바뀜으로 항목을 읽지 않음
        private void MODEL_G7_EventRowChanged(int rowIndex)
        {
            if (_chkListLoading || rowIndex < 0)
            {
                return;
            }

            LoadChkItems(MODEL_G7.GetText(rowIndex, "CHKRSTKEY"));
        }

        //점검 표 채우기: 점검키가 비어 있으면 새 점검(설비그룹·설비의 최신 승인 일상점검 항목), 있으면 그 점검 수정
        private void LoadChkItems(string chkrstkey)
        {
            bool isAdd = chkrstkey == "";
            if (isAdd)
            {
                ItsMaria.Set("TAL0001_R05", "LIST_PLAN_ITEM");
                ItsMaria.AddOne("EQMCD", FANO_LIST.Value);
            }
            else
            {
                ItsMaria.Set("TAL0001_R05", "LIST_CHKRSTEQM_EDIT");
                ItsMaria.AddOne("CHKRSTKEY", chkrstkey);
            }
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_A5.SetValue("BASEDATE", isAdd ? DateTime.Now.ToString("yyyy-MM-dd") : ItsData.GetText(ds.Tables[0], 0, "BASEDATE"));
            MODEL_A5.SetValue("DATE", isAdd ? DateTime.Now.ToString("yyyy-MM-dd") : ItsData.GetText(ds.Tables[0], 0, "DATE"));
            MODEL_A5.SetValue("BASETIME", isAdd ? DateTime.Now.ToString("HH:mm") : ItsData.GetText(ds.Tables[0], 0, "TIME"));
            MODEL_A5.SetValue("CHKEMPCD", isAdd ? (ItsMemberShip.EMPCD ?? "").Trim() : ItsData.GetText(ds.Tables[0], 0, "EMPCD"));   // 2026-12-16 점검자 기본값 = 로그인 사원 (새 점검만, 수정은 저장된 점검자)
            MODEL_A5.SetValue("CHKRSTKEY", chkrstkey);
            MODEL_A5.SetValue("REVTEXT", ds.Tables[0].Columns.Contains("REVTEXT") ? ItsData.GetText(ds.Tables[0], 0, "REVTEXT") : "");   // 2026-11-26 계획 리비전번호
            if (POPUP_A13.Visibility == Visibility.Visible) KeyPadHide();   // 줄이 바뀌므로 숫자 입력 팝업 닫기
            NoSort(GRID_G9);   // 값을 넣을 때 줄이 정렬 위치로 옮겨 가지 않게
            MODEL_G9.SetData(ds.Tables[0]);
            if (isAdd) ChkDefaultOk();   // 새 점검: OK/NG 항목은 OK 미리 입력
            JudgeAll(MODEL_G9);
            SetChkHead();
        }

        // 2026-11-26 일상점검 자동판정 (TAL0001_R05 와 같은 규칙). 2026-12-16 저장할 때 판정도 저장 (CHKRSTEQMKND.JUDGE)
        //   수치 항목: 계획 판정범위(MINVAL~MAXVAL) 안이면 합격, 밖이면 불합격 / OK·NG: OK 합격, NG 불합격
        //   점검값이 없거나 판정범위가 없는 항목은 빈칸, 불합격 줄은 빨간 글씨
        private static string JudgeText(string val, string stdtp, string min, string max)
        {
            val = (val ?? "").Trim();
            if (val == "") return "";
            if (val.ToUpper() == "OK") return "합격";
            if (val.ToUpper() == "NG") return "불합격";

            decimal v, lo, hi;
            if (stdtp != "RANGE" || !decimal.TryParse(val, out v)) return "";
            if (decimal.TryParse(min, out lo) && v < lo) return "불합격";
            if (decimal.TryParse(max, out hi) && v > hi) return "불합격";
            return "합격";
        }

        // 2026-12-16 점검기준을 해석 못 한 숫자 항목 (판정방식 빈값 + 점검기준 있음): 작업자가 판정 칸을 눌러 고름
        private static bool IsManualJudge(ItsModelGrid model, int row)
        {
            if (row < 0 || !model.Columns.Contains("STDTP") || !model.Columns.Contains("CHKSTD") || !model.Columns.Contains("CHKVALTP")) return false;
            return model.GetText(row, "CHKVALTP") == "01"
                && model.GetText(row, "STDTP") == ""
                && model.GetText(row, "CHKSTD").Trim() != "";
        }

        private const string MANUAL_JUDGE_EMPTY = "선택";   // 아직 판정을 안 고른 직접 판정 칸

        private void JudgeRow(ItsModelGrid model, int row)
        {
            if (row < 0 || !model.Columns.Contains("JUDGE")) return;

            // 2026-12-16 직접 판정 항목: 고른 판정 유지 (처음 열 때는 저장된 판정 MANJUDGE Y/N), 안 골랐으면 '선택'
            if (IsManualJudge(model, row))
            {
                string cur = model.GetText(row, "JUDGE");
                if (cur != "합격" && cur != "불합격")
                {
                    string saved = model.Columns.Contains("MANJUDGE") ? model.GetText(row, "MANJUDGE") : "";
                    cur = saved == "Y" ? "합격" : (saved == "N" ? "불합격" : MANUAL_JUDGE_EMPTY);
                }
                model.SetValue(row, "JUDGE", cur);
                model.SetForeColor(row, cur == "불합격" ? Colors.Red : (cur == MANUAL_JUDGE_EMPTY ? Colors.DarkOrange : Colors.Black));
                return;
            }

            // 프로시저 반영 전(판정범위 열 없음)이면 OK/NG 만 판정 (없는 열을 읽으면 메시지창이 뜸)
            bool hasRange = model.Columns.Contains("STDTP") && model.Columns.Contains("MINVAL") && model.Columns.Contains("MAXVAL");
            string judge = JudgeText(model.GetText(row, "CHKVALUE"),
                                     hasRange ? model.GetText(row, "STDTP") : "",
                                     hasRange ? model.GetText(row, "MINVAL") : "",
                                     hasRange ? model.GetText(row, "MAXVAL") : "");
            model.SetValue(row, "JUDGE", judge);
            model.SetForeColor(row, judge == "불합격" ? Colors.Red : Colors.Black);
        }

        //===== 일상점검 점검값 그리드 입력 (2026-11-26) =====
        private bool _chkJudging = false;

        //숫자 점검값 입력 → 판정
        private void MODEL_G9_EventValueChanged(int rowIndex, string fieldName)
        {
            if (_chkJudging || fieldName != "CHKVALUE" || rowIndex < 0) return;
            if (_keyTarget == "CHK" && rowIndex == _keyRow && fieldName == _keyField) TXT_KEYVAL.Text = MODEL_G9.GetText(rowIndex, fieldName);   // 2026-12-17 키보드로 친 값을 키패드 값 칸에도
            _chkJudging = true;
            JudgeRow(MODEL_G9, rowIndex);
            _chkJudging = false;
        }

        //OK/NG 항목(점검값구분 01 아님)은 점검값 칸 글자 입력 막기 (누르면 OK/NG 바뀜)
        private void GRID_G9_ShowingEditor(object sender, ShowingEditorEventArgs e)
        {
            if (e.Column == null || e.Column.FieldName != "CHKVALUE") return;
            DataRowView drv = GRID_G9.GetRow(e.RowHandle) as DataRowView;
            if (drv == null || drv["CHKVALTP"].ToString() != "01") e.Cancel = true;
        }

        //점검값 칸을 누르면 입력 팝업(POPUP_A13): 숫자 항목은 숫자, OK/NG 항목은 OK·NG 버튼 (2026-11-26)
        private void GRID_G9_PreviewMouseLeftButtonUp(object sender, MouseButtonEventArgs e)
        {
            TableViewHitInfo hit = (GRID_G9.View as TableView).CalcHitInfo(e.OriginalSource as DependencyObject);
            if (!hit.InRowCell || hit.Column == null) return;
            if (hit.Column.FieldName != "CHKVALUE" && hit.Column.FieldName != "JUDGE") return;

            DataRowView drv = GRID_G9.GetRow(hit.RowHandle) as DataRowView;
            if (drv == null) return;
            int row = MODEL_G9.Rows.IndexOf(drv.Row);
            if (row < 0) return;

            if (hit.Column.FieldName == "JUDGE")
            {   // 2026-12-16 직접 판정 항목만: 누를 때마다 합격 ↔ 불합격 (처음 누르면 합격)
                if (!IsManualJudge(MODEL_G9, row)) return;
                MODEL_G9.SetValue(row, "JUDGE", MODEL_G9.GetText(row, "JUDGE") == "합격" ? "불합격" : "합격");
                JudgeRow(MODEL_G9, row);
                return;
            }

            KeyPadOpen("CHK", row, "CHKVALUE");
        }

        //일상점검 팝업 점검라인·생산품목 (메인에서 고른 생산라인·생산품, 2026-12-07)
        string chkLineNm = "";
        Dictionary<string, string> chkEqmNm = new Dictionary<string, string>();   // 2026-12-28 설비번호(FANO) → 설비명
        private void SetChkHead()
        {
            MODEL_A5.SetValue("LINENM", chkLineNm);
            MODEL_A5.SetValue("FANO", FANO_LIST.Value);   // 2026-12-28 점검 설비번호 (설비 목록에서 고른 설비)
            MODEL_A5.SetValue("EQMNM", chkEqmNm.ContainsKey(FANO_LIST.Value) ? chkEqmNm[FANO_LIST.Value] : "");
            MODEL_A5.SetValue("ITEMCD", MODEL_S1.GetText("ITEMCD"));
            MODEL_A5.SetValue("ITEMNM", MODEL_S1.GetText("ITEMNM"));
            MODEL_A5.SetValue("ITEMSPEC", MODEL_S1.GetText("ITEMSPEC"));
        }

        //OK/NG 항목 새 점검은 OK 를 미리 넣음 (값이 비어 있는 것만, 2026-11-26)
        private void ChkDefaultOk()
        {
            _chkJudging = true;
            for (int i = 0; i < MODEL_G9.Rows.Count; i++)
            {
                if (MODEL_G9.GetText(i, "CHKVALTP") != "01" && MODEL_G9.GetText(i, "CHKVALUE").Trim() == "")
                    MODEL_G9.SetValue(i, "CHKVALUE", "OK");
            }
            _chkJudging = false;
        }

        private void JudgeAll(ItsModelGrid model)
        {
            for (int i = 0; i < model.Rows.Count; i++)
            {
                JudgeRow(model, i);
            }
        }

        //자주검사 합격·불합격은 하나만 체크
        private void MODEL_A10_EventValueChanged(string fieldName)
        {
            if (fieldName == "OK" && MODEL_A10.GetBool("OK"))
            {
                MODEL_A10.SetValue("NG", false);
            }
            else if (fieldName == "NG" && MODEL_A10.GetBool("NG"))
            {
                MODEL_A10.SetValue("OK", false);
            }
        }

        //===== 자주검사 그리드 하나 입력 (2026-11-26, TAL2001_R01 과 같음) =====
        // 검사항목 한 줄(ROWTP L), L/R 유무 항목은 바로 아래 R 줄(ROWTP R). 시료 칸 X01~X10
        private const int PRC_MAXSAMPLE = 10;

        // L·R 두 줄을 세로로 합치는 칸 (검사항목 ~ 시료수, 판정)
        private static readonly string[] PRC_MERGE_FIELDS = { "STDNM", "STDPART", "STDCHKTP", "STDJUDGE", "STDCYCLE", "CYCLEINFO", "SAMPLESIZE", "JUDGENM" };

        //병합 켜기: 그리드 뷰 + 합칠 칸만 (나머지 칸은 끔)
        //DevExpress 는 여러 칸 선택(SelectionMode Cell/Row) 이면 병합을 끈다. ITSLIB.Grid 기본이 MultiSelectMode.Cell 이라 이 그리드만 None 으로
        private void PrcApplyMerge()
        {
            TableView view = GRID_G10.View as TableView;
            if (view == null) return;
            GRID_G10.SelectionMode = MultiSelectMode.None;
            view.AllowCellMerge = true;
            foreach (GridColumn col in GRID_G10.Columns)
            {
                col.AllowCellMerge = Array.IndexOf(PRC_MERGE_FIELDS, col.FieldName) >= 0;
            }
        }

        //같은 항목의 L 줄·R 줄만 합침 (값이 같아도 다른 항목끼리는 안 합침)
        private void GRID_G10_CellMerge(object sender, CellMergeEventArgs e)
        {
            DataRowView r1 = GRID_G10.GetRow(e.RowHandle1) as DataRowView;
            DataRowView r2 = GRID_G10.GetRow(e.RowHandle2) as DataRowView;
            e.Merge = r1 != null && r2 != null
                && r1["ROWTP"].ToString() == "L" && r2["ROWTP"].ToString() == "R"
                && r1["STDCD"].ToString() == r2["STDCD"].ToString()
                && r1["STDPART"].ToString() == r2["STDPART"].ToString()
                && r1["PRCDETAIL"].ToString() == r2["PRCDETAIL"].ToString();
            e.Handled = true;
        }

        private static string XCol(int no)
        {
            return "X" + no.ToString("00");
        }

        // 시료 칸 번호 (X01 → 1, 시료 칸이 아니면 0)
        private static int XNo(string field)
        {
            if (field == null || field.Length != 3 || field[0] != 'X') return 0;
            int no;
            return int.TryParse(field.Substring(1), out no) ? no : 0;
        }

        // 항목의 L 줄 번호 (R 줄이면 바로 위)
        private int PrcLRow(int row)
        {
            return MODEL_G10.GetText(row, "ROWTP") == "R" ? row - 1 : row;
        }

        // 그 줄 항목의 시료수
        private int PrcSample(int row)
        {
            return Math.Min((int)MODEL_G10.GetDecimal(PrcLRow(row), "SAMPLESIZE"), PRC_MAXSAMPLE);
        }

        // 값을 넣을 수 있는 칸: 시료수 안 시료 칸 (측정은 숫자패드, 육안은 눌러서 OK/NG)
        private bool PrcCanInput(int row, string field)
        {
            int no = XNo(field);
            if (no == 0 || row < 0 || row >= MODEL_G10.Rows.Count) return false;
            return no <= PrcSample(row);
        }

        // 글자로 입력하는 칸: 측정검사(02) 항목의 시료 칸
        private bool PrcCanEdit(int row, string field)
        {
            return PrcCanInput(row, field) && MODEL_G10.GetText(PrcLRow(row), "STDINPUTTP") == "01";
        }

        // 검사값이 판정범위 안인지. 범위 코드(STDRANGE): 01 최대, 02 최소, 03 이상, 04 이내, 05 =, 06 ~ (경계값 포함 합격)
        // 육안(측정 아님)은 OK 합격, NG 불합격 (2026-11-26 시료마다 OK/NG)
        private bool PrcIsOk(int lrow, string text)
        {
            if (MODEL_G10.GetText(lrow, "STDINPUTTP") != "01") return text.Trim().ToUpper() == "OK";
            decimal v, stdval, stdminus, stdplus;
            if (!decimal.TryParse(text, out v)) return false;
            decimal.TryParse(MODEL_G10.GetText(lrow, "STDVAL"), out stdval);
            decimal.TryParse(MODEL_G10.GetText(lrow, "STDMINUS"), out stdminus);
            decimal.TryParse(MODEL_G10.GetText(lrow, "STDPLUS"), out stdplus);
            string stdrange = MODEL_G10.GetText(lrow, "STDRANGE");

            if (stdrange == "01" || stdrange == "04") return v <= stdval;
            if (stdrange == "02" || stdrange == "03") return v >= stdval;
            if (stdrange == "05") return v == stdval;
            if (stdrange == "06") return v >= stdval + stdminus && v <= stdval + stdplus;
            return true;
        }

        // 판정 표시 (L 줄에만), 불합격이면 그 항목 줄(L·R) 빨간 글자
        private bool _prcJudging = false;
        private void PrcSetJudge(int lrow, string judge)
        {
            _prcJudging = true;
            // 2026-12-16 직접 판정 항목인데 아직 안 골랐으면 '선택' (주황)
            string nm = judge == "Y" ? "합격" : (judge == "N" ? "불합격" : (PrcIsManual(lrow) ? MANUAL_JUDGE_EMPTY : ""));
            Color fc = judge == "N" ? Colors.Red : (nm == MANUAL_JUDGE_EMPTY ? Colors.DarkOrange : Colors.Black);
            MODEL_G10.SetValue(lrow, "JUDGE", judge);
            MODEL_G10.SetValue(lrow, "JUDGENM", nm);
            MODEL_G10.SetForeColor(lrow, fc);
            if (MODEL_G10.GetText(lrow, "LRYN") == "Y" && lrow + 1 < MODEL_G10.Rows.Count && MODEL_G10.GetText(lrow + 1, "ROWTP") == "R")
            {   // R 줄도 같은 판정 (합쳐진 판정 칸이 R 줄 값을 보여줌)
                MODEL_G10.SetValue(lrow + 1, "JUDGE", judge);
                MODEL_G10.SetValue(lrow + 1, "JUDGENM", nm);
                MODEL_G10.SetForeColor(lrow + 1, fc);
            }
            _prcJudging = false;
        }

        // 2026-12-16 직접 판정 항목: 측정인데 판정기준을 해석 못 해 범위가 없는 항목 (프로시저 MANUALYN = Y). 판정 칸을 눌러 합격/불합격
        private bool PrcIsManual(int lrow)
        {
            return lrow >= 0 && lrow < MODEL_G10.Rows.Count && MODEL_G10.Columns.Contains("MANUALYN") && MODEL_G10.GetText(lrow, "MANUALYN") == "Y";
        }

        // 자동 판정 (측정·육안): 하나라도 벗어나면(육안은 NG) 불합격, 모든 칸(L/R 항목은 L·R 다)이 차고 다 맞으면 합격, 아니면 빈칸
        private void PrcJudgeItem(int lrow)
        {
            if (lrow < 0) return;

            if (PrcIsManual(lrow))
            {   // 2026-12-16 직접 판정 항목은 작업자가 고른 판정 유지 (안 골랐으면 '선택')
                string cur = MODEL_G10.GetText(lrow, "JUDGE");
                PrcSetJudge(lrow, cur == "Y" || cur == "N" ? cur : "");
                return;
            }

            List<int> lines = new List<int> { lrow };
            if (MODEL_G10.GetText(lrow, "LRYN") == "Y" && lrow + 1 < MODEL_G10.Rows.Count) lines.Add(lrow + 1);

            int n = PrcSample(lrow);
            bool hasNg = false, allEntered = true;
            foreach (int r in lines)
            {
                for (int x = 1; x <= n; x++)
                {
                    string v = MODEL_G10.GetText(r, XCol(x)).Trim();
                    if (v == "") allEntered = false;
                    else if (!PrcIsOk(lrow, v)) hasNg = true;
                }
            }
            PrcSetJudge(lrow, hasNg ? "N" : (allEntered && n > 0 ? "Y" : ""));
        }

        //자주검사 검사값 입력 → 그 항목 판정
        private void MODEL_G10_EventValueChanged(int rowIndex, string fieldName)
        {
            if (_prcJudging || XNo(fieldName) == 0 || rowIndex < 0) return;
            if (_keyTarget == "PRC" && rowIndex == _keyRow && fieldName == _keyField) TXT_KEYVAL.Text = MODEL_G10.GetText(rowIndex, fieldName);   // 2026-12-17 키보드로 친 값을 키패드 값 칸에도
            PrcJudgeItem(PrcLRow(rowIndex));
        }

        //입력 못 하는 칸(측정 아님, 시료수 넘는 칸)은 편집 막기
        private void GRID_G10_ShowingEditor(object sender, ShowingEditorEventArgs e)
        {
            if (XNo(e.Column.FieldName) == 0) return;   // 시료 칸이 아니면 원래 설정(ReadOnly)대로
            DataRowView drv = GRID_G10.GetRow(e.RowHandle) as DataRowView;
            int row = drv == null ? -1 : MODEL_G10.Rows.IndexOf(drv.Row);
            if (!PrcCanEdit(row, e.Column.FieldName)) e.Cancel = true;
        }

        //===== 숫자 입력 팝업 POPUP_A13 (2026-11-26) =====
        // 자주검사 시료 칸(PRC, GRID_G10)·일상점검 숫자 점검값(CHK, GRID_G9) 공용. 누르는 대로 칸에 바로 들어감
        // [다음]/Enter: 같은 줄 다음 시료 → 마지막이면 다음 줄 첫 입력 칸. 더 없으면 닫기
        private string _keyTarget = "";   // PRC / CHK
        private int _keyRow = -1;
        private string _keyField = "";
        private bool _keyIsOkNg = false;   // 지금 칸이 OK/NG 항목인지 (숫자 키는 안 먹고 OK·NG 버튼만)

        //입력 그리드 정렬 끄기: 머리글을 눌러 정렬된 상태면 값을 넣는 순간 줄이 정렬 위치로 옮겨 감 (2026-11-26)
        //저장된 그리드 레이아웃에 정렬이 남아 있을 수 있어서 조회할 때마다 정렬도 지운다
        private void NoSort(ITSLIB.Grid grid)
        {
            try
            {
                TableView view = grid.View as TableView;
                if (view != null)
                {
                    view.AllowSorting = false;
                    view.ImmediateUpdateRowPosition = false;
                }
                grid.ClearSorting();
            }
            catch { }
        }

        private void KeyPadOpen(string target, int row, string field)
        {
            _keyTarget = target;
            _keyRow = row;
            _keyField = field;

            ItsModelGrid model = target == "PRC" ? MODEL_G10 : MODEL_G9;
            ITSLIB.Grid grid = target == "PRC" ? GRID_G10 : GRID_G9;

            _keyIsOkNg = target == "PRC" ? MODEL_G10.GetText(PrcLRow(row), "STDINPUTTP") != "01"
                                         : MODEL_G9.GetText(row, "CHKVALTP") != "01";

            if (target == "PRC")
            {
                int lrow = PrcLRow(row);
                string part = MODEL_G10.GetText(lrow, "STDPART").Trim();
                string side = MODEL_G10.GetText(row, "SIDE");
                // 검사항목 · 세부항목 · L/R · 시료번호 (세부항목·L/R 은 있을 때만)
                TXT_KEYTITLE.Text = MODEL_G10.GetText(lrow, "STDNM") + (part != "" ? " · " + part : "")
                                  + (side != "" ? " · " + side : "") + " · X" + XNo(field);
            }
            else
            {
                string std = MODEL_G9.GetText(row, "CHKSTD").Trim();
                TXT_KEYTITLE.Text = MODEL_G9.GetText(row, "CHKKNDNM") + (std != "" ? " · " + std : "");   // 점검기준 없으면 점검명만
            }
            TXT_KEYVAL.Text = model.GetText(row, field);

            // 입력 중인 칸 표시: 그 줄·칸에 포커스
            try
            {
                model.SelectRow(row);
                grid.CurrentColumn = grid.Columns[field];
            }
            catch { }

            if (POPUP_A13.Visibility != Visibility.Visible) KeyPadShow();
            KeyDragHookTitleBar();   // 상단바 끌어서 옮기기
            KeyEditStart();          // 2026-12-17 숫자 칸은 커서도 넣어 키보드로 직접 입력
        }

        //----- 2026-12-17 키보드 직접 입력 -----
        // 숫자 칸(일상점검 숫자 점검값, 자주검사 측정 시료 칸)을 누르면 키패드와 함께 그 칸을 편집 상태로 둔다 (글자 전체 선택 → 치면 바뀜)
        // 편집 중 Enter = 다음 칸, Esc = 닫기, 글자(A~Z)·띄어쓰기는 막음. 키패드 버튼을 누르면 편집 중인 값을 먼저 확정하고 이어서 씀
        private TableView KeyView()
        {
            return (_keyTarget == "PRC" ? GRID_G10 : GRID_G9).View as TableView;
        }

        private void KeyEditStart()
        {
            if (_keyIsOkNg) return;
            TableView view = KeyView();
            if (view == null) return;
            Dispatcher.BeginInvoke(new Action(() =>
            {
                try
                {
                    if (POPUP_A13.Visibility != Visibility.Visible) return;
                    if (view.ActiveEditor == null)
                    {
                        view.Focus();
                        view.ShowEditor();
                    }
                    if (view.ActiveEditor != null) view.ActiveEditor.SelectAll();
                }
                catch { }
            }), System.Windows.Threading.DispatcherPriority.Input);
        }

        // 편집 중인 값 확정 (EventValueChanged 가 판정), 키패드 값 칸도 맞춤
        private void KeyEditEnd()
        {
            TableView view = KeyView();
            if (view == null || view.ActiveEditor == null) return;
            try
            {
                view.PostEditor();
                view.CloseEditor();
            }
            catch { }
        }

        private bool KeyEditing()
        {
            TableView view = KeyView();
            return view != null && view.ActiveEditor != null;
        }

        // 2026-12-16 키패드는 뒤 팝업(자주검사·일상점검)을 보며 누르는 경우가 많아서 예외로 함 (사용자 요청)
        //   공통 PANEL_A13.Show()/Close() 는 화면의 다른 팝업을 모두 IsEnabled = false 로 바꿔 흐리게·안 눌리게 하므로
        //   키패드만 보이고 숨김 (뒤 팝업은 그대로 보이고 눌림). 키패드 상단 X 는 공통 Close() 그대로 (다른 팝업을 다시 살리기만 함)
        private void KeyPadShow()
        {
            POPUP_A13.Visibility = Visibility.Visible;
            POPUP_A13.IsEnabled = true;
            POPUP_A13.MaxHeight = 5000;
            POPUP_A13.MaxWidth = 5000;
        }

        private void KeyPadHide()
        {
            POPUP_A13.Visibility = Visibility.Hidden;
            POPUP_A13.MaxHeight = 0;
            POPUP_A13.MaxWidth = 0;
        }

        private void KeyPadPress(string key)
        {
            if (_keyRow < 0 || _keyField == "") return;
            ItsModelGrid model = _keyTarget == "PRC" ? MODEL_G10 : MODEL_G9;
            if (_keyRow >= model.Rows.Count) { KeyPadHide(); return; }

            // 2026-12-17 칸에서 키보드로 치던 값을 먼저 확정하고 키패드 값 칸에 맞춤
            KeyEditEnd();
            TXT_KEYVAL.Text = model.GetText(_keyRow, _keyField);

            if (key == "ENTER") { KeyPadNext(); return; }

            // OK/NG 항목: OK·NG 버튼은 값 넣고 바로 다음 칸, 지움·← 는 빈칸. 숫자 키는 무시
            // 숫자 항목: OK·NG 버튼 무시
            if (key == "OK" || key == "NG")
            {
                if (!_keyIsOkNg) return;
                TXT_KEYVAL.Text = key;
                model.SetValue(_keyRow, _keyField, key);   // EventValueChanged 가 판정
                KeyPadNext();
                return;
            }
            if (_keyIsOkNg)
            {
                if (key != "CLEAR" && key != "BACK") return;
                TXT_KEYVAL.Text = "";
                model.SetValue(_keyRow, _keyField, "");
                return;
            }

            string v = TXT_KEYVAL.Text ?? "";
            if (key.Length == 1 && char.IsDigit(key[0])) v += key;
            else if (key == "DOT") { if (!v.Contains(".")) v += (v == "" || v == "-" ? "0." : "."); }
            else if (key == "MINUS") { v = v.StartsWith("-") ? v.Substring(1) : "-" + v; }
            else if (key == "BACK") { if (v.Length > 0) v = v.Substring(0, v.Length - 1); }
            else if (key == "CLEAR") v = "";
            else return;

            TXT_KEYVAL.Text = v;
            model.SetValue(_keyRow, _keyField, v);   // EventValueChanged 가 판정
        }

        private void KeyPadNext()
        {
            if (_keyTarget == "PRC")
            {
                // 측정·OK/NG 모두 입력 칸 (2026-11-26 OK/NG 도 키패드로)
                int no = XNo(_keyField);
                if (no < PrcSample(_keyRow) && PrcCanInput(_keyRow, XCol(no + 1)))
                {
                    KeyPadOpen("PRC", _keyRow, XCol(no + 1));
                    return;
                }
                for (int r = _keyRow + 1; r < MODEL_G10.Rows.Count; r++)
                {
                    if (PrcCanInput(r, XCol(1)))
                    {
                        KeyPadOpen("PRC", r, XCol(1));
                        return;
                    }
                }
            }
            else
            {
                if (_keyRow + 1 < MODEL_G9.Rows.Count)   // 숫자·OK/NG 모두 다음 줄
                {
                    KeyPadOpen("CHK", _keyRow + 1, "CHKVALUE");
                    return;
                }
            }
            KeyPadHide();   // 마지막 칸
        }

        //----- 숫자 입력 팝업 끌어서 옮기기 (2026-11-26) -----
        // 손잡이 줄(KEY_DRAG)을 손가락·마우스로 끌면 POPUP_A13 의 Canvas.Left/Top 을 바꾼다. 화면(Canvas) 밖으로는 못 나감
        // 터치는 Touch 이벤트로 처리하고 e.Handled 로 마우스 승격을 막는다 (같은 끌기가 두 번 처리되지 않게)
        private bool _keyDragging = false;
        private Point _keyDragStart;
        private double _keyDragLeft, _keyDragTop;

        private void KeyDragBegin(Point p)
        {
            _keyDragging = true;
            _keyDragStart = p;
            _keyDragLeft = Canvas.GetLeft(POPUP_A13);
            _keyDragTop = Canvas.GetTop(POPUP_A13);
            if (double.IsNaN(_keyDragLeft)) _keyDragLeft = 0;
            if (double.IsNaN(_keyDragTop)) _keyDragTop = 0;
        }

        private void KeyDragTo(Point p)
        {
            if (!_keyDragging) return;
            Canvas canvas = POPUP_A13.Parent as Canvas;
            double left = _keyDragLeft + (p.X - _keyDragStart.X);
            double top = _keyDragTop + (p.Y - _keyDragStart.Y);
            if (canvas != null && canvas.ActualWidth > 0)
            {
                left = Math.Max(0, Math.Min(left, canvas.ActualWidth - POPUP_A13.ActualWidth * _keyScale));   // 크기 조절 배율 반영
                top = Math.Max(0, Math.Min(top, canvas.ActualHeight - POPUP_A13.ActualHeight * _keyScale));
            }
            Canvas.SetLeft(POPUP_A13, left);
            Canvas.SetTop(POPUP_A13, top);
        }

        //크기 조절: 팝업 전체를 배율로 키우고 줄임 (0.7 ~ 1.6배). 커진 만큼 화면 밖으로 나가면 안쪽으로 당김
        private double _keyScale = 0.7;   // 2026-12-16 기본 0.7배 (R01.xaml POPUP_A13 LayoutTransform 과 같게)
        private void KeyZoom(double step)
        {
            _keyScale = Math.Round(Math.Max(0.7, Math.Min(1.6, _keyScale + step)), 1);
            POPUP_A13.LayoutTransform = new ScaleTransform(_keyScale, _keyScale);
            POPUP_A13.UpdateLayout();

            Canvas canvas = POPUP_A13.Parent as Canvas;
            if (canvas == null || canvas.ActualWidth <= 0) return;
            double w = POPUP_A13.ActualWidth * _keyScale, h = POPUP_A13.ActualHeight * _keyScale;
            double left = Canvas.GetLeft(POPUP_A13), top = Canvas.GetTop(POPUP_A13);
            if (double.IsNaN(left)) left = 0;
            if (double.IsNaN(top)) top = 0;
            Canvas.SetLeft(POPUP_A13, Math.Max(0, Math.Min(left, canvas.ActualWidth - w)));
            Canvas.SetTop(POPUP_A13, Math.Max(0, Math.Min(top, canvas.ActualHeight - h)));
        }

        //끌기 손잡이(sender) 안의 버튼(－/＋)이나 닫기(✕, 상단바의 Canvas)를 누른 것이면 끌기 시작 안 함
        private static bool IsOnControl(object source, object stopAt)
        {
            DependencyObject d = source as DependencyObject;
            while (d != null && d != stopAt)
            {
                if (d is System.Windows.Controls.Primitives.ButtonBase || d is Canvas) return true;
                d = (d is Visual || d is System.Windows.Media.Media3D.Visual3D) ? VisualTreeHelper.GetParent(d) : LogicalTreeHelper.GetParent(d);
            }
            return false;
        }

        //팝업 상단바(TML_POP 템플릿의 TML_POP_TITLEBAR)도 끌기 손잡이로 쓴다 (처음 열 때 한 번 연결)
        private bool _keyTitleHooked = false;
        private void KeyDragHookTitleBar()
        {
            if (_keyTitleHooked) return;
            POPUP_A13.ApplyTemplate();
            UIElement bar = POPUP_A13.Template == null ? null : POPUP_A13.Template.FindName("TML_POP_TITLEBAR", POPUP_A13) as UIElement;
            if (bar == null) return;
            bar.TouchDown += KeyDrag_TouchDown;
            bar.TouchMove += KeyDrag_TouchMove;
            bar.TouchUp += KeyDrag_TouchUp;
            bar.MouseLeftButtonDown += KeyDrag_MouseDown;
            bar.MouseMove += KeyDrag_MouseMove;
            bar.MouseLeftButtonUp += KeyDrag_MouseUp;
            _keyTitleHooked = true;
        }

        private void KeyDrag_TouchDown(object sender, TouchEventArgs e)
        {
            if (IsOnControl(e.OriginalSource, sender)) return;
            KeyDragBegin(e.GetTouchPoint(POPUP_A13.Parent as IInputElement).Position);
            e.TouchDevice.Capture(sender as IInputElement);
            e.Handled = true;
        }

        private void KeyDrag_TouchMove(object sender, TouchEventArgs e)
        {
            if (e.TouchDevice.Captured != sender) return;
            KeyDragTo(e.GetTouchPoint(POPUP_A13.Parent as IInputElement).Position);
            e.Handled = true;
        }

        private void KeyDrag_TouchUp(object sender, TouchEventArgs e)
        {
            if (e.TouchDevice.Captured != sender) return;
            _keyDragging = false;
            (sender as UIElement).ReleaseTouchCapture(e.TouchDevice);
            e.Handled = true;
        }

        private void KeyDrag_MouseDown(object sender, MouseButtonEventArgs e)
        {
            if (e.StylusDevice != null) return;   // 터치에서 승격된 마우스 이벤트는 무시 (Touch 이벤트가 처리)
            if (IsOnControl(e.OriginalSource, sender)) return;
            KeyDragBegin(e.GetPosition(POPUP_A13.Parent as IInputElement));
            (sender as UIElement).CaptureMouse();
            e.Handled = true;
        }

        private void KeyDrag_MouseMove(object sender, MouseEventArgs e)
        {
            if (e.StylusDevice != null || !(sender as UIElement).IsMouseCaptured) return;
            KeyDragTo(e.GetPosition(POPUP_A13.Parent as IInputElement));
        }

        private void KeyDrag_MouseUp(object sender, MouseButtonEventArgs e)
        {
            if (e.StylusDevice != null || !(sender as UIElement).IsMouseCaptured) return;
            _keyDragging = false;
            (sender as UIElement).ReleaseMouseCapture();
            e.Handled = true;
        }

        //키보드로도 입력 (숫자, ., -, Backspace, Delete, Enter, Esc)
        private void KeyPad_PreviewKeyDown(object sender, KeyEventArgs e)
        {
            if (POPUP_A13.Visibility != Visibility.Visible) return;

            // 2026-12-17 칸 편집 중이면 숫자·지움 등은 칸으로 그대로 보냄. Enter 는 다음 칸, Esc 는 닫기, 글자는 막음
            if (KeyEditing())
            {
                if (e.Key == Key.Enter) { KeyEditEnd(); KeyPadNext(); e.Handled = true; return; }
                if (e.Key == Key.Escape) { KeyEditEnd(); KeyPadHide(); e.Handled = true; return; }
                if ((e.Key >= Key.A && e.Key <= Key.Z) || e.Key == Key.Space) { e.Handled = true; return; }
                return;
            }

            string key = null;
            if (e.Key >= Key.D0 && e.Key <= Key.D9) key = ((int)(e.Key - Key.D0)).ToString();
            else if (e.Key >= Key.NumPad0 && e.Key <= Key.NumPad9) key = ((int)(e.Key - Key.NumPad0)).ToString();
            else if (e.Key == Key.Decimal || e.Key == Key.OemPeriod) key = "DOT";
            else if (e.Key == Key.Subtract || e.Key == Key.OemMinus) key = "MINUS";
            else if (e.Key == Key.Back) key = "BACK";
            else if (e.Key == Key.Delete) key = "CLEAR";
            else if (e.Key == Key.Enter) key = "ENTER";
            else if (e.Key == Key.O) key = "OK";   // OK/NG 항목: O = OK, N = NG
            else if (e.Key == Key.N) key = "NG";
            else if (e.Key == Key.Escape) { KeyPadHide(); e.Handled = true; return; }

            if (key == null) return;
            KeyPadPress(key);
            e.Handled = true;
        }

        //시료 칸을 누르면 입력 팝업(POPUP_A13): 측정 항목은 숫자, 육안 항목은 OK·NG 버튼 (판정 자동)
        private void GRID_G10_PreviewMouseLeftButtonUp(object sender, MouseButtonEventArgs e)
        {
            TableViewHitInfo hit = (GRID_G10.View as TableView).CalcHitInfo(e.OriginalSource as DependencyObject);
            if (!hit.InRowCell || hit.Column == null) return;

            if (hit.Column.FieldName == "JUDGENM")
            {   // 2026-12-16 직접 판정 항목만: 판정 칸을 누를 때마다 합격 ↔ 불합격 (처음 누르면 합격)
                DataRowView jdrv = GRID_G10.GetRow(hit.RowHandle) as DataRowView;
                if (jdrv == null) return;
                int lrow = PrcLRow(MODEL_G10.Rows.IndexOf(jdrv.Row));
                if (!PrcIsManual(lrow)) return;
                PrcSetJudge(lrow, MODEL_G10.GetText(lrow, "JUDGE") == "Y" ? "N" : "Y");
                return;
            }
            if (XNo(hit.Column.FieldName) == 0) return;

            DataRowView drv = GRID_G10.GetRow(hit.RowHandle) as DataRowView;
            if (drv == null) return;
            int row = MODEL_G10.Rows.IndexOf(drv.Row);
            string field = hit.Column.FieldName;
            if (!PrcCanInput(row, field)) return;

            KeyPadOpen("PRC", row, field);
        }

        //조회 결과(검사항목·저장된 검사값) → 그리드 줄 (항목 1건 = L 줄, L/R 유무 항목은 + R 줄)
        private void PrcBindRows(DataTable std, DataTable values)
        {
            DataTable dt = std.Clone();
            foreach (DataColumn c in dt.Columns) c.DataType = typeof(string);
            foreach (string name in new string[] { "ROWTP", "SIDE" })
                if (!dt.Columns.Contains(name)) dt.Columns.Add(name, typeof(string));
            for (int x = 1; x <= PRC_MAXSAMPLE; x++)
                if (!dt.Columns.Contains(XCol(x))) dt.Columns.Add(XCol(x), typeof(string));

            int maxSample = 0;
            foreach (DataRow s in std.Rows)
            {
                string key = s["STDCD"] + "|" + s["STDPART"] + "|" + s["PRCDETAIL"];
                List<DataRow> saved = new List<DataRow>();   // 저장 순서 = 시료 순서
                foreach (DataRow v in values.Rows)
                {
                    if (v["STDCD"] + "|" + v["STDPART"] + "|" + v["PRCDETAIL"] == key) saved.Add(v);
                }
                bool isLR = s["LRYN"].ToString() == "Y";

                decimal ss;
                decimal.TryParse(s["SAMPLESIZE"].ToString(), out ss);
                maxSample = Math.Max(maxSample, Math.Min((int)ss, PRC_MAXSAMPLE));   // 육안 항목도 시료마다 OK/NG

                // 2026-11-26 육안(OK/NG) 항목인데 이 검사일시에 저장한 값이 없으면 시료 칸에 OK 를 미리 넣음
                // 2026-12-17 숫자/OK·NG 판단은 검사방법(STDCHKTP 02) 대신 점검구분(STDINPUTTP 01 숫자) - 이 화면 전체 같음
                bool okDefault = s["STDINPUTTP"].ToString() != "01" && saved.Count == 0 && s["TQMRSTKEY"].ToString() == "";
                int nOk = Math.Min((int)ss, PRC_MAXSAMPLE);

                DataRow L = dt.NewRow();
                foreach (DataColumn c in std.Columns) L[c.ColumnName] = s[c].ToString();
                L["ROWTP"] = "L";
                L["SIDE"] = isLR ? "L" : "";
                for (int x = 1; x <= PRC_MAXSAMPLE; x++) L[XCol(x)] = okDefault ? (x <= nOk ? "OK" : "") : (x <= saved.Count ? saved[x - 1]["VALUE"].ToString() : "");
                dt.Rows.Add(L);

                if (isLR)
                {
                    DataRow R = dt.NewRow();
                    foreach (DataColumn c in std.Columns) R[c.ColumnName] = s[c].ToString();
                    // 항목 정보는 L 줄과 같게 둔다: 합쳐진 칸(PRC_MERGE_FIELDS)이 R 줄 값을 보여주므로 비우면 빈칸으로 보임
                    R["ROWTP"] = "R";
                    R["SIDE"] = "R";
                    for (int x = 1; x <= PRC_MAXSAMPLE; x++) R[XCol(x)] = okDefault ? (x <= nOk ? "OK" : "") : (x <= saved.Count ? saved[x - 1]["VALUE2"].ToString() : "");
                    dt.Rows.Add(R);
                }
            }

            if (POPUP_A13.Visibility == Visibility.Visible) KeyPadHide();   // 줄이 바뀌므로 숫자 입력 팝업 닫기
            NoSort(GRID_G10);   // L·R 줄 순서·병합이 깨지지 않게 정렬 끄기
            PrcApplyMerge();
            _prcJudging = true;
            MODEL_G10.SetData(dt);
            for (int i = 0; i < MODEL_G10.Rows.Count; i++)
            {
                if (MODEL_G10.GetText(i, "ROWTP") != "L") continue;
                if (PrcIsManual(i))
                    PrcJudgeItem(i);   // 2026-12-16 직접 판정 항목: 저장된 판정 또는 '선택'
                else if (MODEL_G10.GetText(i, "STDINPUTTP") != "01" && MODEL_G10.GetText(i, "TQMRSTKEY") == "")
                    PrcJudgeItem(i);   // OK 를 미리 넣은 육안 항목 판정 (합격)
                else if (MODEL_G10.GetText(i, "JUDGE") == "N")
                    PrcSetJudge(i, "N");   // 불합격 항목 빨간 글자
            }
            _prcJudging = false;

            // 시료 칸은 가장 큰 시료수까지만 보임
            for (int x = 1; x <= PRC_MAXSAMPLE; x++)
            {
                GRID_G10.Columns[XCol(x)].Visible = x <= Math.Max(maxSample, 1);
            }
        }

        //비가동 탭 목록 (LIST_INPUT 은 입력 중인 사용량을 지우므로 따로 조회)
        // 2026-11-27 다른 현장프로그램 화면으로 이동 (메인 TMLMAIN 의 LoadMenu, 열린 화면은 입력 상태 그대로 유지)
        //            메뉴에 그 화면이 없으면 LoadMenu 가 아무것도 안 하므로 이동했는지(ActiveTml)로 확인
        private bool GoMenu(string pName, Dictionary<string, string> param)
        {
            // Application.Current.MainWindow 는 로그인 창이다 (로그인 창이 TMLMAIN 을 ShowDialog 로 띄움) → 열린 창 중 LoadMenu 가 있는 창을 찾는다
            foreach (Window w in Application.Current.Windows)
            {
                System.Reflection.MethodInfo m = w.GetType().GetMethod("LoadMenu", new Type[] { typeof(string), typeof(Dictionary<string, string>) });
                if (m == null) continue;
                m.Invoke(w, new object[] { pName, param });
                return ItsElement.ActiveTml == pName;
            }
            return false;
        }

        // 2026-11-27 비가동관리(TML2040)에서 돌아오면 비가동 탭 다시 조회
        public override void EventMenuParam(Dictionary<string, string> param)
        {
            base.EventMenuParam(param);
            if (param == null) return;
            if (param.ContainsKey("REFRESH") && param["REFRESH"] == "NON")
            {
                NonList();
                if (param.ContainsKey("MSG") && param["MSG"] != "") ShowMessageBox("", param["MSG"]);
            }
        }

        private void NonList()
        {
            ItsMaria.Set("TML2010_R01", "LIST_NON");
            ItsMaria.AddModel(MODEL_S1);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            MODEL_G4.SetData(ds.Tables[0]);
        }
        /***************************************************************************************************************************************************************/
        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            // 2026-12-02 실적삭제 버튼은 로그인 ID 에 admin 이 들어간 계정에만 보임 (사용자 지시)
            // 2026-12-15 실적삭제 버튼 숨김 (사용자 지시, admin 계정도 안 보임). 다시 보이게 하려면 아래 줄을 IsAdminUser() ? Visible : Collapsed 로 되돌린다
            // 2026-12-21 다시 admin 계정만 보이게 (사용자 지시)
            BTN_DELRST.Visibility = IsAdminUser() ? Visibility.Visible : Visibility.Collapsed;

            //팝업이 Collapsed 로 시작해서 템플릿을 먼저 만들어야 제목이 들어간다
            POPUP_A1.ApplyTemplate();
            POPUP_A2.ApplyTemplate();
            POPUP_A3.ApplyTemplate();
            POPUP_A4.ApplyTemplate();
            POPUP_A11.ApplyTemplate();

            // 2026-12-30 자주검사 팝업 품목을 고르면 품명·규격을 따라 채우고, 이전 검사항목은 지움
            //   (값이 바뀌는 중에 바로 고치지 않고 화면이 한숨 돌린 뒤 처리 : 다른 칸 값이 같이 지워지는 것을 막음)
            MODEL_A10.ColumnChanged += (s, e) =>
            {
                if (e.Column.ColumnName == "ITEMID")
                {
                    Dispatcher.BeginInvoke(new Action(PrcItemChanged), System.Windows.Threading.DispatcherPriority.Background);
                }
                else if (e.Column.ColumnName == "TQMDATE" || e.Column.ColumnName == "TQMTIME")
                {
                    Dispatcher.BeginInvoke(new Action(PrcAutoSearch), System.Windows.Threading.DispatcherPriority.Background);
                }
            };

            SetTMLPOPTitle(POPUP_A1, "생산품목선택");
            SetTMLPOPTitle(POPUP_A2, "불량등록");
            SetTMLPOPTitle(POPUP_A3, "비가동등록");
            SetTMLPOPTitle(POPUP_A4, "작업자선택");
            SetTMLPOPTitle(POPUP_A11, "공정이동표 발행");

            MODEL_B1.SetValue("WORKSDAY", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_B1.SetValue("WORKEDAY", DateTime.Now.ToString("yyyy-MM-dd"));
            // 2026-12-17 주야구분 자동 선택 (콤보 목록이 다 들어온 뒤)
            Dispatcher.BeginInvoke(new Action(AutoSelectDntp), System.Windows.Threading.DispatcherPriority.Background);

            TXT_SCANLOT.SetFocus();

            // 2026-12-01 자주검사 등록 알림 타이머 (1분마다)
            if (_dueTimer == null)
            {
                _dueTimer = new System.Windows.Threading.DispatcherTimer();
                _dueTimer.Interval = TimeSpan.FromMinutes(1);
                _dueTimer.Tick += (s, e) => CheckPrcTestDue();
                _dueTimer.Start();
            }
        }

        // 2026-12-30 자주검사 팝업 기본값 채움 (작업장·공정·라인은 메인 선택값, 검사자는 로그인 사원)
        private void PrcOpenFill()
        {
            _prcItemId = "";
            _prcNameItemId = "";
            MODEL_A10.InitData();
            MODEL_A10.SetRef01("PRCCD", MODEL_S1.GetText("LINECD"));
            MODEL_A10.SetRef01("EQMCD", MODEL_S1.GetText("LINECD"));
            MODEL_A10.SetRef02("EQMCD", MODEL_S1.GetText("PRCCD"));
            MODEL_A10.SetValue("LINECD", MODEL_S1.GetText("LINECD"));
            MODEL_A10.SetValue("PRCCD", MODEL_S1.GetText("PRCCD"));
            MODEL_A10.SetValue("EQMCD", MODEL_S1.GetText("EQMCD"));
            MODEL_A10.SetValue("TQMDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_A10.SetValue("TQMTIME", DateTime.Now.ToString("HH:mm"));
            MODEL_A10.SetValue("EMPCD", (ItsMemberShip.EMPCD ?? "").Trim());   // 2026-12-16 검사자 기본값 = 로그인 사원 (돋보기로 바꿀 수 있음)
            MODEL_G10.InitData();

            PrcLoadLineItem();
        }

        // 2026-12-30 자주검사 팝업 품목 기본값 = 라인 생산품 (투입 소재로 정해진 품목). 없으면 팝업에서 작업자가 직접 선택
        private void PrcLoadLineItem()
        {
            ItsMaria.Set("TAL2001_R01", "LINE_ITEM");
            ItsMaria.AddOne("LINECD", MODEL_A10.GetText("LINECD"));
            ItsMaria.AddOne("PRCCD", MODEL_A10.GetText("PRCCD"));
            ItsMaria.AddOne("EQMCD", MODEL_A10.GetText("EQMCD"));
            DataSet dsItem = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            if (dsItem.Tables[0].Rows.Count == 0) return;

            MODEL_A10.SetValue("ITEMID", ItsData.GetText(dsItem.Tables[0], 0, "ITEMID"));
            MODEL_A10.SetValue("ITEMCD", ItsData.GetText(dsItem.Tables[0], 0, "ITEMCD"));
            MODEL_A10.SetValue("ITEMNM", ItsData.GetText(dsItem.Tables[0], 0, "ITEMNM"));
            MODEL_A10.SetValue("ITEMSPEC", ItsData.GetText(dsItem.Tables[0], 0, "ITEMSPEC"));
            EventCommand("SEARCH_STD");   // 오류(자주검사 기준 없음 등)면 SEARCH_STD 가 메시지를 띄움
        }

        // 2026-12-30 자주검사 팝업 품목 선택값이 바뀌면 품명·규격 채움. 지금 표시한 검사항목의 품목과 다르면 검사항목·리비전 지움
        // 2026-12-30 검사일자·시간을 바꾸면 그 일시 기준으로 검사항목을 다시 조회 (조회 버튼을 누르지 않아도). 마지막 조회와 같은 조건이면 건너뜀
        private string _prcSearchKey = "";
        private void PrcAutoSearch()
        {
            if (POPUP_A10.Visibility != Visibility.Visible) return;
            if (MODEL_A10.GetText("ITEMID").Trim() == "") return;

            string tqmtime = MODEL_A10.GetText("TQMTIME").Trim();
            if (!System.Text.RegularExpressions.Regex.IsMatch(tqmtime, @"^([01][0-9]|2[0-3]):[0-5][0-9](:[0-5][0-9])?$")) return;   // 입력 중인 값은 건너뜀
            if (MODEL_A10.GetText("TQMDATE").Trim() == "") return;

            string key = MODEL_A10.GetText("TQMDATE") + "|" + tqmtime.Substring(0, 5) + "|" + MODEL_A10.GetText("ITEMID").Trim();
            if (key == _prcSearchKey) return;

            EventCommand("SEARCH_STD");
        }

        private string _prcItemId = "";       // 검사항목을 표시 중인 품목
        private string _prcNameItemId = "";   // 품명·규격을 채운 품목
        private void PrcItemChanged()
        {
            string itemId = MODEL_A10.GetText("ITEMID").Trim();
            if (itemId == _prcNameItemId) return;
            _prcNameItemId = itemId;

            if (itemId != _prcItemId)
            {
                MODEL_G10.InitData();
                MODEL_A10.SetValue("REVNUM", "");
            }

            string itemNm = "", itemSpec = "";
            if (itemId != "" && System.Text.RegularExpressions.Regex.IsMatch(itemId, "^[0-9]+$"))
            {
                DataTable dt = ItsMaria.Query("CALL DC_POP('ITEMID_PRCTEST_INFO', '" + itemId + "', '', '', '', '', '')").Tables[0];
                if (dt.Rows.Count > 0)
                {
                    itemNm = ItsData.GetText(dt, 0, "REF01");
                    itemSpec = ItsData.GetText(dt, 0, "REF02");
                }
            }
            MODEL_A10.SetValue("ITEMNM", itemNm);
            MODEL_A10.SetValue("ITEMSPEC", itemSpec);
        }

        // 2026-12-01 이 작업조(작업시작일 + 주야구분)에 등록한 실적의 총 양품·불량수량, 불량실적 탭
        private void ListShift()
        {
            if (MODEL_S1.GetText("EQMCD") == "" || MODEL_B1.GetText("WORKSDAY") == "" || MODEL_B1.GetText("DNTP") == "")
            {
                MODEL_B1.SetValue("SUMGOOD", 0);
                MODEL_B1.SetValue("SUMBAD", 0);
                GRID_G14.Clear();
                return;
            }

            ItsMaria.Set("TML2010_R01", "LIST_SHIFT");
            ItsMaria.AddModel(MODEL_S1);
            ItsMaria.AddModel(MODEL_B1);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_B1.SetValue("SUMGOOD", ItsData.GetDecimal(ds.Tables[0], 0, "SUMGOOD"));
            MODEL_B1.SetValue("SUMBAD", ItsData.GetDecimal(ds.Tables[0], 0, "SUMBAD"));
            MODEL_G14.SetData(ds.Tables[1]);
        }

        // 2026-12-01 자주검사 등록 알림: 선택된 라인·생산품의 자주검사 중 한 작업조에 여러 번 하는 항목(3회/shift·1회/1hr·1회/2hr)이
        //   지금까지 해야 할 횟수보다 적으면 알림. 같은 항목·같은 횟수는 한 번만 (새 항목이 생기거나 해야 할 횟수가 늘면 다시)
        //   이 화면을 보고 있을 때만, 조회 오류는 알리지 않음 (1분마다 오류창이 뜨지 않게)
        private void CheckPrcTestDue()
        {
            if (ItsElement.ActiveTml != "TML2010_R01") return;
            if (MODEL_S1.GetText("EQMCD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("ITEMID") == "") return;

            ItsMaria.Set("TML2010_R01", "CHK_DUE");
            ItsMaria.AddModel(MODEL_S1);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError || ds == null || ds.Tables.Count == 0) return;

            DataTable dt = ds.Tables[0];
            bool hasNew = false;
            List<string> lines = new List<string>();
            for (int i = 0; i < dt.Rows.Count; i++)
            {
                string key = ItsData.GetText(dt, i, "WORKDATE") + "|" + ItsData.GetText(dt, i, "SHIFTNM") + "|" + MODEL_S1.GetText("EQMCD") + "|"
                           + ItsData.GetText(dt, i, "STDCD") + "|" + ItsData.GetText(dt, i, "STDPART") + "|" + ItsData.GetText(dt, i, "PRCDETAIL") + "|"
                           + ItsData.GetText(dt, i, "NEEDCNT");
                if (_dueShown.Add(key)) hasNew = true;

                string part = ItsData.GetText(dt, i, "STDPART");
                lines.Add("- " + ItsData.GetText(dt, i, "STDNM") + (part != "" ? " " + part : "")
                        + " (" + ItsData.GetText(dt, i, "STDCYCLENM") + " " + ItsData.GetText(dt, i, "DONECNT") + "/" + ItsData.GetText(dt, i, "NEEDCNT") + ")");
            }
            if (!hasNew) return;

            ShowMessageBox("", "자주검사 등록 시간이 지났습니다. (" + ItsData.GetText(dt, 0, "WORKDATE") + " " + ItsData.GetText(dt, 0, "SHIFTNM")
                + ", 한 횟수/해야 할 횟수)\n\n" + string.Join("\n", lines.Take(10)) + (lines.Count > 10 ? "\n외 " + (lines.Count - 10) + "건" : "")
                + "\n\n[자주검사 등록] 버튼으로 등록하세요.");
        }
        /***************************************************************************************************************************************************************/
        // 2026-12-30 금일 자주검사 내역을 체크시트 형태로 : 검사항목(세로) × 회차 X1, X2…(가로, 정해진 검사 시각)
        //   항목마다 한 줄, 칸 안에 두 줄 (검사값 / 그 아래 합·불). 불합격이 있는 항목은 줄을 분홍색으로
        //   dt = TAL2001_R01 LIST_TODAY (검사 1건×항목 1줄)
        private void BindTodaySheet(DataTable dt)
        {
            const int MAXCOL = 30;

            // 1. 회차 칸 = 정해진 검사 시각. 같은 시각에 한 항목을 두 번 검사했으면 같은 시각 칸을 하나 더 만듦
            SortedSet<string> slots = new SortedSet<string>(StringComparer.Ordinal);
            Dictionary<string, int> seq = new Dictionary<string, int>();
            List<string> rowSlot = new List<string>();
            for (int i = 0; i < dt.Rows.Count; i++)
            {
                string key = ItsData.GetText(dt, i, "ITEMKEY") + "|" + ItsData.GetText(dt, i, "SLOTDT");
                seq[key] = seq.ContainsKey(key) ? seq[key] + 1 : 1;
                string slot = ItsData.GetText(dt, i, "SLOTDT") + "#" + seq[key].ToString("00");
                rowSlot.Add(slot);
                slots.Add(slot);
            }

            // 1-2. 1시간·2시간·3회/shift 주기 항목이 있으면 근무조 시작부터 지금까지 정해진 검사 시각을 모두 칸으로 만듦 (안 한 시각도 비어 있는 칸으로 보이게)
            if (dt.Rows.Count > 0 && dt.Columns.Contains("WORKDATE") && dt.Columns.Contains("STDCYCLE"))
            {
                HashSet<string> cycles = new HashSet<string>();
                for (int i = 0; i < dt.Rows.Count; i++) cycles.Add(ItsData.GetText(dt, i, "STDCYCLE"));

                DateTime workDate, dayStart, nightStart, nightEnd;
                string dayst = ItsData.GetText(dt, 0, "DAYST"), nightst = ItsData.GetText(dt, 0, "NIGHTST"), nighted = ItsData.GetText(dt, 0, "NIGHTED");
                if (DateTime.TryParse(ItsData.GetText(dt, 0, "WORKDATE"), out workDate)
                    && DateTime.TryParse(workDate.ToString("yyyy-MM-dd") + " " + dayst, out dayStart)
                    && DateTime.TryParse(workDate.ToString("yyyy-MM-dd") + " " + nightst, out nightStart)
                    && DateTime.TryParse(workDate.AddDays(1).ToString("yyyy-MM-dd") + " " + nighted, out nightEnd))
                {
                    DateTime now = DateTime.Now;
                    // 근무조 = (시작, 끝). 주간은 주간시작~야간시작, 야간은 야간시작~야간종료
                    DateTime[][] shifts = new DateTime[][] { new DateTime[] { dayStart, nightStart }, new DateTime[] { nightStart, nightEnd } };
                    foreach (DateTime[] shift in shifts)
                    {
                        if (shift[0] > now) continue;   // 아직 시작 안 한 근무조
                        int hours = (int)Math.Round((shift[1] - shift[0]).TotalHours);
                        if (cycles.Contains("4"))
                        {   // 1회/1hr : 매 정시
                            for (DateTime t = shift[0]; t < shift[1] && t <= now; t = t.AddHours(1)) slots.Add(t.ToString("yyyy-MM-dd HH:mm") + "#01");
                        }
                        if (cycles.Contains("2"))
                        {   // 1회/2hr : 근무조 시작부터 2시간 간격
                            for (DateTime t = shift[0]; t < shift[1] && t <= now; t = t.AddHours(2)) slots.Add(t.ToString("yyyy-MM-dd HH:mm") + "#01");
                        }
                        if (cycles.Contains("1"))
                        {   // 3회/shift : 근무시간 ÷ 3 (시간 버림, 최소 1) 간격으로 3구간의 시작
                            int step = Math.Max(1, hours / 3);
                            for (int k = 0; k < 3; k++)
                            {
                                DateTime t = shift[0].AddHours(step * k);
                                if (t < shift[1] && t <= now) slots.Add(t.ToString("yyyy-MM-dd HH:mm") + "#01");
                            }
                        }
                    }
                }
            }

            List<string> cols = slots.Skip(Math.Max(0, slots.Count - MAXCOL)).ToList();   // 칸이 모자라면 최근 것

            // 2. 항목마다 한 줄
            DataTable sheet = new DataTable();
            foreach (string c in new string[] { "ITEMCD", "STDNM", "STDPART", "STDJUDGE", "STDCYCLENM", "BACKGROUND" }) sheet.Columns.Add(c, typeof(string));
            for (int c = 1; c <= MAXCOL; c++) sheet.Columns.Add("X" + c.ToString("00"), typeof(string));

            Dictionary<string, int> itemRow = new Dictionary<string, int>();
            List<string> itemCds = new List<string>();
            for (int i = 0; i < dt.Rows.Count; i++)
            {
                string itemKey = ItsData.GetText(dt, i, "ITEMKEY");
                int r;
                if (!itemRow.TryGetValue(itemKey, out r))
                {
                    r = sheet.Rows.Count;
                    itemRow[itemKey] = r;
                    DataRow value = sheet.NewRow();
                    foreach (string c in new string[] { "ITEMCD", "STDNM", "STDPART", "STDJUDGE", "STDCYCLENM" }) value[c] = ItsData.GetText(dt, i, c);
                    sheet.Rows.Add(value);
                    if (!itemCds.Contains(ItsData.GetText(dt, i, "ITEMCD"))) itemCds.Add(ItsData.GetText(dt, i, "ITEMCD"));
                }

                int col = cols.IndexOf(rowSlot[i]);
                if (col < 0) continue;

                string field = "X" + (col + 1).ToString("00");
                string judge = ItsData.GetText(dt, i, "JUDGE");
                string mark = judge == "Y" ? "합" : judge == "N" ? "불" : "";
                sheet.Rows[r][field] = ItsData.GetText(dt, i, "CHKVALUE") + "\n" + mark;
                if (judge == "N") sheet.Rows[r]["BACKGROUND"] = "PINK";
            }

            // 3. 머리글 (X1 아래 검사 시각), 쓰는 칸만 표시. 품목이 하나면 품목코드 칸 대신 제목에 표시
            for (int c = 1; c <= MAXCOL; c++)
            {
                GridColumn column = GRID_G15.Columns["X" + c.ToString("00")];
                if (column == null) continue;
                if (c <= cols.Count)
                {
                    column.Header = "X" + c + "\n" + cols[c - 1].Substring(11, 5);
                    column.Visible = true;
                    // 검사값·합/불 두 줄을 가운데 정렬 (XAML 의 TextWrap 과 ALGIN 은 서로 덮어써서 여기서 함께 지정)
                    column.EditSettings = new DevExpress.Xpf.Editors.Settings.TextEditSettings
                    {
                        TextWrapping = TextWrapping.Wrap,
                        HorizontalContentAlignment = DevExpress.Xpf.Editors.Settings.EditSettingsHorizontalAlignment.Center
                    };
                }
                else
                {
                    column.Visible = false;
                }
            }
            GridColumn itemColumn = GRID_G15.Columns["ITEMCD"];
            if (itemColumn != null) itemColumn.Visible = itemCds.Count > 1;

            // 체크시트라 정렬·필터는 끔
            TableView view = GRID_G15.View as TableView;
            if (view != null)
            {
                view.AllowSorting = false;
                view.AllowColumnFiltering = false;
            }

            MODEL_G15.SetData(sheet);
            TXT_TODAY_TITLE.Text = "금일 자주검사 내역" + (itemCds.Count == 1 ? "  " + itemCds[0] : "") + (dt.Rows.Count == 0 ? "  (검사 내역 없음)" : "");
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            if (commandName.StartsWith("KEY_"))
            {   // 숫자 입력 팝업(POPUP_A13) 버튼
                KeyPadPress(commandName.Substring(4));
                return;
            }

            if (commandName == "SCAN_LOT")
            {
                // 투입로트 스캔
                if (MODEL_S1.GetText("SCANLOT") == "")
                {
                    return;
                }

                ItsMaria.Set("TML2010_R01", "SCAN_LOT");

                ItsMaria.AddModel(MODEL_S1);

                DataSet ds = ItsMaria.Call();

                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    MODEL_S1.SetValue("SCANLOT", "");
                    TXT_SCANLOT.SetFocus();
                    return;
                }

                // 2026-12-01 GP-12·출하검사 등 라인 기준정보가 없는 공정에서 라인을 안 골랐으면
                // 프로시저가 로트를 생산한 라인을 돌려줌 → 생산라인 콤보 목록에 있으면 넣고 같은 로트로 다시 스캔
                if (ItsData.GetText(ds.Tables[0], 0, "RESULT") == "SET_EQM")
                {
                    string lotEqmcd = ItsData.GetText(ds.Tables[0], 0, "EQMCD");
                    string scanLot = MODEL_S1.GetText("SCANLOT");

                    bool inList = false;
                    DataView lineList = CMB_EQMCD.ItemsSource as DataView;
                    if (lineList != null)
                    {
                        foreach (DataRowView item in lineList)
                        {
                            if (item[1].ToString() == lotEqmcd) { inList = true; break; }
                        }
                    }
                    if (!inList)
                    {
                        ShowMessageBox("", "로트를 생산한 라인(" + ItsData.GetText(ds.Tables[0], 0, "EQMNM") + ")이 생산라인 목록에 없습니다.\n생산라인을 선택하세요.");
                        MODEL_S1.SetValue("SCANLOT", "");
                        TXT_SCANLOT.SetFocus();
                        return;
                    }

                    MODEL_S1.SetValue("EQMCD", lotEqmcd);   // 라인이 바뀌면 투입로트 목록 조회(LIST_INPUT)
                    if (MODEL_S1.GetText("EQMCD") != lotEqmcd)
                    {   // 라인이 안 들어갔으면 다시 스캔하지 않음 (같은 결과로 계속 되돌아오지 않게)
                        ShowMessageBox("", "생산라인을 선택하세요.");
                        MODEL_S1.SetValue("SCANLOT", "");
                        TXT_SCANLOT.SetFocus();
                        return;
                    }
                    MODEL_S1.SetValue("SCANLOT", scanLot);
                    EventCommand("SCAN_LOT");
                    return;
                }

                // 2026-12-23 선택한 라인과 로트를 생산한 라인이 다름 → 알림 후 확인(OK)하면 생산라인을 로트의 라인으로 바꾸고 다시 스캔 (EventMessageResult CHANGE_EQM)
                if (ItsData.GetText(ds.Tables[0], 0, "RESULT") == "CHANGE_EQM")
                {
                    chgEqmcd = ItsData.GetText(ds.Tables[0], 0, "EQMCD");
                    chgScanLot = MODEL_S1.GetText("SCANLOT");
                    ShowMessageBox("CHANGE_EQM", ItsData.GetText(ds.Tables[0], 0, "MSG"));
                    return;
                }

                //투입품목이 이 라인 생산품목의 BOM 에 없음 → 알림 후 기본 작업장·공정으로 변경
                if (ItsData.GetText(ds.Tables[0], 0, "RESULT") == "NO_BOM")
                {
                    chgLinecd = ItsData.GetText(ds.Tables[0], 0, "LINECD");
                    chgPrccd = ItsData.GetText(ds.Tables[0], 0, "PRCCD");

                    // 2026-12-21 작업장·공정을 안 골랐을 때 프로시저가 찾은 작업장 또는 공정(AUTOPRC = Y) → 메시지 없이 넣고 같은 로트로 다시 스캔
                    //   작업장 자동선택이면 공정은 빈값으로 옴 → 다시 스캔하면 프로시저가 공정을 찾음
                    if (ItsData.GetText(ds.Tables[0], 0, "AUTOPRC") == "Y")
                    {
                        string scanLot = MODEL_S1.GetText("SCANLOT");

                        if (chgLinecd != "" && MODEL_S1.GetText("LINECD") != chgLinecd)
                        {
                            MODEL_S1.SetValue("LINECD", chgLinecd);   // 공정·라인 콤보 목록이 이 작업장으로 바뀜
                            if (MODEL_S1.GetText("LINECD") != chgLinecd)
                            {   // 작업장 콤보에 없어 안 들어갔으면 다시 스캔하지 않음
                                ShowMessageBox("", "생산작업장을 선택하세요.");
                                MODEL_S1.SetValue("SCANLOT", "");
                                TXT_SCANLOT.SetFocus();
                                return;
                            }
                        }

                        MODEL_S1.SetValue("PRCCD", chgPrccd);   // 라인 콤보 목록이 이 공정으로 바뀜 (작업장 자동선택이면 빈값)
                        if (MODEL_S1.GetText("PRCCD") != chgPrccd)
                        {   // 공정 콤보에 없어 안 들어갔으면 다시 스캔하지 않음 (같은 결과로 계속 되돌아오지 않게)
                            ShowMessageBox("", "생산공정을 선택하세요.");
                            MODEL_S1.SetValue("SCANLOT", "");
                            TXT_SCANLOT.SetFocus();
                            return;
                        }
                        MODEL_S1.SetValue("SCANLOT", scanLot);
                        EventCommand("SCAN_LOT");   // 공정이 비었으면 공정 자동선택, 라인이 1개면 SET_EQM 으로 라인도 넣게 함
                        return;
                    }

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

                // 2026-12-28 투입 소재가 이미 있어 생산품목이 정해졌고, 스캔한 LOT 로도 그 품목을 생산할 수 있으면 팝업 없이 그 품목으로 투입
                if (MODEL_G5.Rows.Count > 1 && MODEL_G1.Rows.Count > 0 && MODEL_S1.GetText("ITEMID") != "")
                {
                    DataRow[] current = ds.Tables[0].Select("ITEMID = '" + MODEL_S1.GetText("ITEMID").Replace("'", "''") + "'");
                    if (current.Length > 0)
                    {
                        DataTable one = ds.Tables[0].Clone();
                        one.ImportRow(current[0]);
                        MODEL_G5.SetData(one);
                    }
                }

                if (MODEL_G5.Rows.Count > 1)
                {   // 생산품이 여러개면 팝업오픈
                    PANEL_A1.Show();
                    return;
                }
                else {
                    // 생산품이 하나면 자동선택
                    EventCommand("SEL_ITEM");
                }

                
            }
            else if (commandName == "SEL_ITEM")
            {   // 생산품목 선택
                int row = MODEL_G5.Rows.Count == 1 ? 0 : MODEL_G5.CurrentIndex;
                if (MODEL_G5.GetText(row, "ITEMID") == "")
                {
                    ShowMessageBox("", "생산할 품목을 선택하세요.");
                    return;
                }

                MODEL_S1.SetValue("ITEMID", MODEL_G5.GetText(row, "ITEMID"));
                MODEL_S1.SetValue("ITEMCD", MODEL_G5.GetText(row, "ITEMCD"));
                MODEL_S1.SetValue("ITEMNM", MODEL_G5.GetText(row, "ITEMNM"));
                MODEL_S1.SetValue("ITEMSPEC", MODEL_G5.GetText(row, "ITEMSPEC"));
                PANEL_A1.Close();

                // 라인 생산품 저장
                ItsMaria.Set("TML2010_R01", "SET_LINEITEM");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                // 스캔한 로트 투입등록
                EventCommand("ADD_INPUT");
            }
            else if (commandName == "ADD_INPUT")
            {   // 투입로트 등록
                ItsMaria.Set("TML2010_R01", "ADD_INPUT");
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
            else if (commandName == "LIST_INPUT")
            {   // 투입로트 조회
                ItsMaria.Set("TML2010_R01", "LIST_INPUT");
                ItsMaria.AddModel(MODEL_S1);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G1.SetData(ds.Tables[0]);

                // 라인 생산품 (없으면 빈값)
                MODEL_S1.SetValue("ITEMID", ItsData.GetText(ds.Tables[1], 0, "ITEMID"));
                MODEL_S1.SetValue("ITEMCD", ItsData.GetText(ds.Tables[1], 0, "ITEMCD"));
                MODEL_S1.SetValue("ITEMNM", ItsData.GetText(ds.Tables[1], 0, "ITEMNM"));
                MODEL_S1.SetValue("ITEMSPEC", ItsData.GetText(ds.Tables[1], 0, "ITEMSPEC"));
                MODEL_S1.SetValue("PLANQTY_DAY", ItsData.GetText(ds.Tables[1], 0, "PLANQTY_DAY"));
                MODEL_S1.SetValue("PLANQTY_NIGHT", ItsData.GetText(ds.Tables[1], 0, "PLANQTY_NIGHT"));

                // 2026-12-23 피스 품목 배수 (프로시저 반영 전이면 열 없음 → 0)
                cbVal = 0;
                if (ds.Tables[1].Columns.Contains("CBVAL") && ds.Tables[1].Rows.Count > 0)
                {
                    decimal.TryParse(ItsData.GetText(ds.Tables[1], 0, "CBVAL"), out cbVal);
                }

                // 라인 작업자
                MODEL_G2.SetData(ds.Tables[2]);

                // 라인 불량 목록, 불량수량 합계
                MODEL_G3.SetData(ds.Tables[3]);
                MODEL_B1.SetValue("BADQTY", decimal.Parse(ItsData.GetText(ds.Tables[4], 0, "BADQTY")));
                CalcGoodQty();

                // 라인 비가동 목록
                MODEL_G4.SetData(ds.Tables[5]);

                // 2026-12-01 작업조 총 양품·불량수량, 불량실적 탭
                ListShift();
                TXT_SCANLOT.SetFocus();
            }
            else if (commandName == "DEL_INPUT")
            {
                ShowMessageBox(commandName, "투입을 취소하시겠습니까?");
                return;
            }
            else if (commandName == "REG_RST")
            {   // 2026-12-01 실적등록 (작업조 안에서 여러 번)
                ShowMessageBox(commandName, "생산실적을 등록하시겠습니까?");
                return;
            }
            else if (commandName == "WORK_DONE")
            {   // 2026-12-01 작업완료: 먼저 확인(CHK_DONE). 자주검사·일상점검 미등록, 진행 중 비가동이 있으면 내용을 보여주고 그래도 완료할지 물음
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정, 생산라인을 선택하세요.");
                    return;
                }

                // 2026-12-02 투입로트에 사용량을 입력해 두었으면 그 사용량으로 실적등록 후 작업완료 (사용자 요청)
                _doneRstLot = "";

                // 2026-12-03 출하검사공정은 실적등록 버튼이 없으므로 사용량이 꼭 있어야 함 (작업완료 = 실적등록 + 작업완료)
                if (IsShipPrc() && !HasUseQty())
                {
                    ShowMessageBox("", "투입로트에 사용량을 입력하세요.\n(출하검사공정은 입력한 사용량으로 실적등록 후 작업완료합니다)");
                    return;
                }

                if (HasUseQty())
                {
                    ShowMessageBox("WORK_DONE_RST", "입력한 사용량으로 실적등록 후 작업완료하시겠습니까?");
                    return;
                }

                CheckDone();
                return;
            }
            else if (commandName == "POP_BAD")
            {   // 불량등록 팝업
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정, 생산라인을 선택하세요.");
                    return;
                }

                MODEL_A2.InitData();

                //공장은 2공장(07) 고정 → 대분류, 중분류, 불량코드를 공장으로 필터
                MODEL_A2.SetValue("FACTORYCD", "07");
                MODEL_A2.SetRef01("BADTP1", "07");
                MODEL_A2.SetRef01("BADTP2", "07");
                MODEL_A2.SetRef01("BADCD", "07");
                MODEL_A2.SetRef02("BADCD", "");
                MODEL_A2.SetRef03("BADCD", "");
                // 2026-11-27 불량상세 목록은 생산품(투입 스캔으로 정해짐)의 자주검사 기준에서
                MODEL_A2.SetRef01("BADDETAIL", MODEL_S1.GetText("ITEMID"));
                MODEL_A2.SetRef02("BADDETAIL", "");
                PANEL_A2.Show();
            }
            else if (commandName == "SAVE_BAD")
            {   // 라인 불량정보 저장
                // 2026-12-28 불량내용은 1000자까지 (PRDLINEBAD.REMARK VARCHAR 1000)
                if (MODEL_A2.GetText("REMARK").Length > 1000)
                {
                    ShowMessageBox("", "불량내용은 1000자까지 입력할 수 있습니다. (현재 " + MODEL_A2.GetText("REMARK").Length + "자)");
                    return;
                }

                ItsMaria.Set("TML2010_R01", "SAVE_LINEBAD");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddModel(MODEL_A2);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                // 불량 목록(팝업 왼쪽), 불량수량만 갱신 (LIST_INPUT 을 다시 부르면 입력 중인 사용량이 지워짐)
                MODEL_G3.SetData(ds.Tables[0]);
                MODEL_B1.SetValue("BADQTY", decimal.Parse(ItsData.GetText(ds.Tables[1], 0, "BADQTY")));
                CalcGoodQty();

                // 2026-12-01 팝업은 열어 두고 불량코드·불량상세·불량수량만 비워 이어서 입력 (공장·대분류·중분류는 그대로)
                MODEL_A2.SetValue("BADCD", "");
                MODEL_A2.SetValue("BADDETAIL", "");
                MODEL_A2.SetValue("BADQTY", 0);   // 숫자 칸이라 "" 를 넣으면 SetValue 오류 (2026-12-02)
                MODEL_A2.SetValue("REMARK", "");
            }
            else if (commandName == "DEL_BAD")
            {
                ShowMessageBox(commandName, "불량을 삭제하시겠습니까?");
                return;
            }
            else if (commandName == "POP_NON")
            {   // 비가동등록
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정, 생산라인을 선택하세요.");
                    return;
                }

                // 2026-11-27 비가동관리(TML2040) 화면으로 넘어가서 등록 (이 라인을 골라 두고 시작·종료 팝업을 바로 띄움, 저장하면 이 화면으로 돌아옴)
                //            아래 예전 비가동 팝업 소스는 남겨 둠 (화면 이동이 안 될 때 참고)
                Dictionary<string, string> navParam = new Dictionary<string, string>();
                navParam["LINECD"] = MODEL_S1.GetText("LINECD");
                navParam["PRCCD"] = MODEL_S1.GetText("PRCCD");
                navParam["EQMCD"] = MODEL_S1.GetText("EQMCD");
                navParam["RETURN"] = "TML2010_R01";
                navParam["AUTO"] = "Y";
                if (!GoMenu("TML2040_R01", navParam))
                {
                    ShowMessageBox("", "비가동관리(TML2040) 화면이 이 PC 메뉴에 없습니다.\n현장프로그램 메뉴에 비가동관리를 등록하세요.");
                }
                return;
            }
            else if (commandName == "POP_NON_OLD")
            {   // (예전) 비가동등록 팝업 — 2026-11-27 부터 POP_NON 은 비가동관리 화면으로 이동

                // 라인에 진행 중인 비가동이 있는지 확인
                ItsMaria.Set("TML2010_R01", "CHK_NON");
                ItsMaria.AddModel(MODEL_S1);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_A3.InitData();
                NontpButton();
                NONCD_LIST.Clear();

                if (ItsData.GetText(ds.Tables[0], 0, "CHK") == "Y")
                {   // 진행 중 → 시작 정보 표시, 종료만 가능 (종료시간은 지금). 코드가 정해졌으면 유형·코드 잠금
                    string nonstime = ItsData.GetText(ds.Tables[0], 0, "NONSTIME");
                    MODEL_A3.SetValue("NONSDAY", nonstime.Substring(0, 10));
                    MODEL_A3.SetValue("NONSTIME", nonstime.Substring(11, 8));
                    MODEL_A3.SetValue("NONEDAY", DateTime.Now.ToString("yyyy-MM-dd"));
                    MODEL_A3.SetValue("NONETIME", DateTime.Now.ToString("HH:mm:ss"));
                    MODEL_A3.SetValue("REMARK", ItsData.GetText(ds.Tables[0], 0, "REMARK"));

                    NONTP_LIST.Value = ItsData.GetText(ds.Tables[0], 0, "NONTP"); // 값이 바뀌면 NONTP_LIST 명령이 와서 코드 목록을 채움
                    NONCD_LIST.Value = ItsData.GetText(ds.Tables[0], 0, "NONCD");

                    bool hasNoncd = ItsData.GetText(ds.Tables[0], 0, "NONCD") != "";
                    NONTP_LIST.IsEnabled = !hasNoncd;
                    NONCD_LIST.IsEnabled = !hasNoncd;
                    BTN_NONSTART.Visibility = Visibility.Hidden;
                    BTN_NONEND.Visibility = Visibility.Visible;
                }
                else
                {   // 새 비가동 → 시작시간은 지금
                    MODEL_A3.SetValue("NONSDAY", DateTime.Now.ToString("yyyy-MM-dd"));
                    MODEL_A3.SetValue("NONSTIME", DateTime.Now.ToString("HH:mm:ss"));

                    NONTP_LIST.IsEnabled = true;
                    NONCD_LIST.IsEnabled = true;
                    BTN_NONSTART.Visibility = Visibility.Visible;
                    BTN_NONEND.Visibility = Visibility.Hidden;
                }
                PANEL_A3.Show();
            }
            else if (commandName == "NONTP_LIST")
            {   // 비가동 유형 선택 → 코드 목록
                NoncdButton();
            }
            else if (commandName == "START_NON")
            {   // 비가동 시작
                ItsMaria.Set("TML2010_R01", "START_NON");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddOne("NONSTIME", MODEL_A3.GetText("NONSDAY") + " " + MODEL_A3.GetText("NONSTIME"));
                ItsMaria.AddOne("NONCD", NONCD_LIST.Value);
                ItsMaria.AddOne("REMARK", MODEL_A3.GetText("REMARK"));
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                PANEL_A3.Close();
                NonList();
                ShowMessageBox("", "비가동이 시작되었습니다.");
            }
            else if (commandName == "END_NON")
            {   // 비가동 종료
                ItsMaria.Set("TML2010_R01", "END_NON");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddOne("NONETIME", MODEL_A3.GetText("NONEDAY") + " " + MODEL_A3.GetText("NONETIME"));
                ItsMaria.AddOne("NONCD", NONCD_LIST.Value);
                ItsMaria.AddOne("REMARK", MODEL_A3.GetText("REMARK"));
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                PANEL_A3.Close();
                NonList();
                ShowMessageBox("", "비가동이 종료되었습니다.");
            }
            else if (commandName == "POP_CHK")
            {   // 설비 일상점검 팝업 (작업장·공정·라인은 메인에서 선택한 값)
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정, 생산라인을 선택하세요.");
                    return;
                }

                ItsMaria.Set("TML2010_R01", "LIST_FANO");
                ItsMaria.AddModel(MODEL_S1);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                if (ds.Tables[0].Rows.Count == 0)
                {
                    ShowMessageBox("", "선택한 라인에 매칭된 설비가 없습니다.");
                    return;
                }

                MODEL_A5.InitData();
                MODEL_A5.SetRef01("PRCCD", MODEL_S1.GetText("LINECD"));
                MODEL_A5.SetRef01("EQMCD", MODEL_S1.GetText("LINECD"));
                MODEL_A5.SetRef02("EQMCD", MODEL_S1.GetText("PRCCD"));
                MODEL_A5.SetValue("LINECD", MODEL_S1.GetText("LINECD"));
                MODEL_A5.SetValue("PRCCD", MODEL_S1.GetText("PRCCD"));
                MODEL_A5.SetValue("EQMCD", MODEL_S1.GetText("EQMCD"));
                MODEL_A5.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
                MODEL_A5.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));
                MODEL_G7.InitData();
                MODEL_G9.InitData();   // 2026-12-28 설비를 고르기 전에는 점검 표 비움

                chkEqmNm.Clear();
                FANO_LIST.Clear();
                FANO_LIST.ButtonWidth = "230";
                FANO_LIST.ButtonHeight = "90";   // 2026-12-07 세 줄 (70 → 90)
                chkLineNm = ItsData.GetText(ds.Tables[0], 0, "LINENM");   // 2026-12-07 일상점검 팝업 점검라인
                for (int i = 0; i < ds.Tables[0].Rows.Count; i++)
                {
                    // 2026-12-07 설비코드(FANO) 대신 라인명 / 설비중분류명 / 설비명 (값은 그대로 FANO)
                    List<string> btnText = new List<string>();
                    foreach (string col in new string[] { "LINENM", "EQMGROUP2NM", "EQMNM" })
                    {
                        if (ItsData.GetText(ds.Tables[0], i, col).Trim() != "") btnText.Add(ItsData.GetText(ds.Tables[0], i, col).Trim());
                    }
                    FANO_LIST.AddButton(string.Join("\n", btnText), ItsData.GetText(ds.Tables[0], i, "FANO"));
                    chkEqmNm[ItsData.GetText(ds.Tables[0], i, "FANO")] = ItsData.GetText(ds.Tables[0], i, "EQMNM").Trim();
                }

                PANEL_A5.Show();

                // 2026-11-26 설비 버튼 글자 크게·굵게 (ButtonList 기본 글자가 작아 잘 안 보임)
                FANO_LIST.UpdateLayout();
                foreach (ITSLIB.Button fanoBtn in ItsElement.FindChild<ITSLIB.Button>(FANO_LIST))
                {
                    fanoBtn.SetFontSize = 17;
                    fanoBtn.FontWeight = FontWeights.Bold;
                }
            }
            else if (commandName == "POP_PRCTEST")
            {   // 자주검사 등록 팝업 (작업장·공정·라인은 메인에서 선택한 값)
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정, 생산라인을 선택하세요.");
                    return;
                }

                // 2026-12-30 팝업을 먼저 열고, 화면 칸이 다 만들어진 뒤에 값을 채움. (처음 열 때 닫힌 채로 값을 넣으면 콤보·Pop 칸이 비고, 두 번째부터 정상이던 문제)
                PANEL_A10.Show();
                Dispatcher.BeginInvoke(new Action(PrcOpenFill), System.Windows.Threading.DispatcherPriority.Background);
            }
            else if (commandName == "SEARCH_STD")
            {   // 라인 생산품, 사용중인 자주검사 리비전 검사항목 중 이번 검사주기에 할 항목 + 이 검사일시에 저장한 검사값
                string tqmtime = MODEL_A10.GetText("TQMTIME");

                // 2026-12-30 품목은 팝업에서 선택한 값 (기본값 = 라인 생산품)
                string selItemId = MODEL_A10.GetText("ITEMID").Trim();
                if (selItemId == "")
                {
                    ShowMessageBox("", "검사할 품목을 선택하세요.");
                    return;
                }

                _prcSearchKey = MODEL_A10.GetText("TQMDATE") + "|" + (tqmtime.Length > 5 ? tqmtime.Substring(0, 5) : tqmtime) + "|" + selItemId;   // 자동 재조회 중복 방지

                MODEL_A10.SetValue("ITEMCD", "");
                MODEL_A10.SetValue("ITEMNM", "");
                MODEL_A10.SetValue("ITEMSPEC", "");
                MODEL_G10.InitData();

                ItsMaria.Set("TAL2001_R01", "LIST_STD");
                ItsMaria.AddOne("LINECD", MODEL_A10.GetText("LINECD"));
                ItsMaria.AddOne("PRCCD", MODEL_A10.GetText("PRCCD"));
                ItsMaria.AddOne("EQMCD", MODEL_A10.GetText("EQMCD"));
                ItsMaria.AddOne("ITEMID", selItemId);
                ItsMaria.AddOne("TQMDATE", MODEL_A10.GetText("TQMDATE"));
                ItsMaria.AddOne("TQMTIME", tqmtime.Length > 5 ? tqmtime.Substring(0, 5) : tqmtime); // 프로시저는 HH:mm
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_A10.SetValue("ITEMID", ItsData.GetText(ds.Tables[0], 0, "ITEMID"));
                _prcItemId = selItemId;   // 이 품목의 검사항목을 표시 중 (품목을 바꾸면 PrcItemChanged 가 지움)
                MODEL_A10.SetValue("ITEMCD", ItsData.GetText(ds.Tables[0], 0, "ITEMCD"));
                MODEL_A10.SetValue("ITEMNM", ItsData.GetText(ds.Tables[0], 0, "ITEMNM"));
                MODEL_A10.SetValue("ITEMSPEC", ItsData.GetText(ds.Tables[0], 0, "ITEMSPEC"));
                MODEL_A10.SetValue("REVNUM", ds.Tables[0].Columns.Contains("REVNUM") ? ItsData.GetText(ds.Tables[0], 0, "REVNUM") : "");   // 2026-11-26 자주검사 리비전번호

                PrcBindRows(ds.Tables[1], ds.Tables.Count > 2 ? ds.Tables[2] : ds.Tables[1].Clone());
            }
            else if (commandName == "POP_PRCTEST_TODAY")
            {   // 2026-12-30 이 라인(선택한 작업장·공정·라인) 오늘 자주검사 내역 (라인 전체 기준, 누가 했든 모두)
                ItsMaria.Set("TAL2001_R01", "LIST_TODAY");
                ItsMaria.AddOne("LINECD", MODEL_A10.GetText("LINECD"));
                ItsMaria.AddOne("PRCCD", MODEL_A10.GetText("PRCCD"));
                ItsMaria.AddOne("EQMCD", MODEL_A10.GetText("EQMCD"));
                ItsMaria.AddOne("TQMDATE", DateTime.Now.ToString("yyyy-MM-dd"));
                ItsMaria.AddOne("TQMTIME", DateTime.Now.ToString("HH:mm"));   // 작업일은 지금 시각 기준
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                if (!ds.Tables[0].Columns.Contains("SLOTDT"))
                {   // 접속한 DB 의 TAL2001_R01 이 이전 버전 (검사 시각 SLOTDT 없음)
                    ShowMessageBox("", "금일 내역을 표시할 수 없습니다.\nDB 프로시저(TAL2001_R01)가 이전 버전입니다. 전산 담당자에게 알려주세요.");
                    return;
                }
                BindTodaySheet(ds.Tables[0]);
                PANEL_A15.Show();
            }
            else if (commandName == "SAVE_PRCTEST")
            {   // 입력한 항목 전체 저장 (시료 칸에 값을 하나라도 넣은 항목, 육안은 OK/NG). 항목마다 SAVE_RST
                (GRID_G10.View as TableView).PostEditor();   // 입력 중인 칸 확정
                string tqmtime = MODEL_A10.GetText("TQMTIME");

                List<int> targets = new List<int>();
                for (int r = 0; r < MODEL_G10.Rows.Count; r++)
                {
                    if (MODEL_G10.GetText(r, "ROWTP") != "L") continue;

                    // 측정·육안 모두 시료마다 값 (육안은 OK/NG, 2026-11-26)
                    bool isLR = MODEL_G10.GetText(r, "LRYN") == "Y" && r + 1 < MODEL_G10.Rows.Count;
                    int n = PrcSample(r);
                    bool any = false, empty = false;
                    for (int x = 1; x <= n; x++)
                    {
                        string vl = MODEL_G10.GetText(r, XCol(x)).Trim();
                        string vr = isLR ? MODEL_G10.GetText(r + 1, XCol(x)).Trim() : "";
                        if (vl != "" || vr != "") any = true;
                        if (vl == "" || (isLR && vr == "")) empty = true;
                    }
                    if (!any) continue;   // 입력 안 한 항목은 저장 안 함

                    if (empty)
                    {
                        string part = MODEL_G10.GetText(r, "STDPART");
                        ShowMessageBox("", (MODEL_G10.GetText(r, "STDINPUTTP") == "01" ? "검사값을" : "OK/NG 를") + " 시료수만큼 모두 입력하세요." + (isLR ? " (L·R 둘 다)" : "")
                            + "\n - 검사항목 : " + MODEL_G10.GetText(r, "STDNM") + (part != "" ? " / " + part : ""));
                        MODEL_G10.SelectRow(r);
                        return;
                    }
                    PrcJudgeItem(r);
                    if (PrcIsManual(r) && MODEL_G10.GetText(r, "JUDGE") != "Y" && MODEL_G10.GetText(r, "JUDGE") != "N")
                    {   // 2026-12-16 직접 판정 항목은 판정을 골라야 저장
                        string part = MODEL_G10.GetText(r, "STDPART");
                        ShowMessageBox("", "[" + MODEL_G10.GetText(r, "STDNM") + (part != "" ? " / " + part : "") + "] 판정을 선택하세요.\n(판정 칸을 누르면 합격 / 불합격)");
                        MODEL_G10.SelectRow(r);
                        return;
                    }
                    targets.Add(r);
                }

                if (targets.Count == 0)
                {
                    ShowMessageBox("", "저장할 검사 결과가 없습니다.");
                    return;
                }

                for (int t = 0; t < targets.Count; t++)
                {
                    int stdRow = targets[t];
                    bool isLR = MODEL_G10.GetText(stdRow, "LRYN") == "Y";

                    ItsMaria.Set("TAL2001_R01", "SAVE_RST");
                    ItsMaria.AddOne("LINECD", MODEL_A10.GetText("LINECD"));
                    ItsMaria.AddOne("PRCCD", MODEL_A10.GetText("PRCCD"));
                    ItsMaria.AddOne("EQMCD", MODEL_A10.GetText("EQMCD"));
                    ItsMaria.AddOne("ITEMID", MODEL_A10.GetText("ITEMID"));
                    ItsMaria.AddOne("TQMDATE", MODEL_A10.GetText("TQMDATE"));
                    ItsMaria.AddOne("TQMTIME", tqmtime.Length > 5 ? tqmtime.Substring(0, 5) : tqmtime);
                    ItsMaria.AddOne("EMPCD", MODEL_A10.GetText("EMPCD"));
                    ItsMaria.AddOne("REVCD", MODEL_G10.GetText(stdRow, "REVCD"));
                    ItsMaria.AddOne("STDCD", MODEL_G10.GetText(stdRow, "STDCD"));
                    ItsMaria.AddOne("STDPART", MODEL_G10.GetText(stdRow, "STDPART"));
                    ItsMaria.AddOne("PRCDETAIL", MODEL_G10.GetText(stdRow, "PRCDETAIL"));
                    ItsMaria.AddOne("SAMPLESIZE", ((int)MODEL_G10.GetDecimal(stdRow, "SAMPLESIZE")).ToString());
                    ItsMaria.AddOne("JUDGE", MODEL_G10.GetText(stdRow, "JUDGE"));
                    int ns = PrcSample(stdRow);
                    for (int x = 1; x <= ns; x++)
                    {
                        ItsMaria.AddList("SEQ_LIST", x.ToString());
                        ItsMaria.AddList("VALUE_LIST", MODEL_G10.GetText(stdRow, XCol(x)).Trim());
                        ItsMaria.AddList("VALUE2_LIST", isLR ? MODEL_G10.GetText(stdRow + 1, XCol(x)).Trim() : "");
                    }
                    ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", "[" + MODEL_G10.GetText(stdRow, "STDNM") + "] 저장 중 오류\n" + ItsMaria.ErrMessage
                            + (t > 0 ? "\n\n앞의 " + t + "개 항목은 저장되었습니다." : ""));
                        EventCommand("SEARCH_STD");
                        return;
                    }
                }

                ShowMessageBox("", targets.Count + "개 검사항목을 저장했습니다.");
                EventCommand("SEARCH_STD");   // 이 검사일시에 저장한 항목·검사값을 다시 보여줌
            }
            else if (commandName == "FANO_LIST" || commandName == "SEARCH_CHK")
            {   // 설비 선택·조회 → 일상점검 실적 목록
                if (FANO_LIST.Value == "")
                {
                    ShowMessageBox("", "설비를 선택하세요.");
                    return;
                }

                ItsMaria.Set("TAL0001_R05", "LIST_CHKRSTEQM");
                ItsMaria.AddOne("EQMCD", FANO_LIST.Value);
                ItsMaria.AddOne("SDATE", MODEL_A5.GetText("SDATE"));
                ItsMaria.AddOne("EDATE", MODEL_A5.GetText("EDATE"));
                ItsMaria.AddOne("EMPCD", MODEL_A5.GetText("EMPCD"));
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                // 2026-12-28 맨 위에 '+ 새 점검' 줄을 넣고 그 줄을 선택: 설비를 누르면 새 점검 항목이 바로 표에 나옴
                DataTable chkList = ds.Tables[0];
                DataRow newRow = chkList.NewRow();
                foreach (DataColumn col in chkList.Columns)
                {
                    if (col.DataType == typeof(string)) newRow[col.ColumnName] = "";
                }
                newRow["CHKTIME"] = "+ 새 점검";
                chkList.Rows.InsertAt(newRow, 0);

                _chkListLoading = true;
                MODEL_G7.SetData(chkList);
                MODEL_G7.SelectRow(0);
                _chkListLoading = false;
                LoadChkItems("");
            }
            else if (commandName == "CHK_IMG")
            {   // 2026-12-07 일상점검 위치사진 보기: 설비 최신 승인 REV 의 사진 (PRD6001_R02 에서 리비전당 1장 등록)
                if (FANO_LIST.Value == "")
                {
                    ShowMessageBox("", "설비를 선택하세요.");
                    return;
                }

                ItsMaria.Set("TAL0001_R05", "LIST_EQMIMG");
                ItsMaria.AddOne("EQMCD", FANO_LIST.Value);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                if (ds.Tables.Count == 0 || ds.Tables[0].Rows.Count == 0 || ItsData.GetText(ds.Tables[0], 0, "FILEURL") == "")
                {
                    ShowMessageBox("", "등록된 위치사진이 없습니다.\n설비 일상점검 계획등록(PRD6001_R02)에서 등록하세요.");
                    return;
                }

                IMG_CHK.Source = ItsData.GetText(ds.Tables[0], 0, "FILEURL");
                PANEL_A14.Show();
            }
            else if (commandName == "INPUT_CHKVAL")
            {   // 점검값 입력: 점검값구분이 숫자(01)면 숫자 입력, 아니면 OK/NG
                if (MODEL_G9.GetText(MODEL_G9.CurrentIndex, "CHKVALTP") == "01")
                {
                    MODEL_A7.InitData();
                    MODEL_A7.SetValue("CHKVALUE", MODEL_G9.GetText(MODEL_G9.CurrentIndex, "CHKVALUE"));
                    PANEL_A7.Show();
                }
                else
                {
                    PANEL_A8.Show();
                }
            }
            else if (commandName == "SET_CHKVAL")
            {   // 숫자 점검값 반영
                MODEL_G9.SetValue(MODEL_G9.CurrentIndex, "CHKVALUE", MODEL_A7.GetText("CHKVALUE"));
                JudgeRow(MODEL_G9, MODEL_G9.CurrentIndex);
                PANEL_A7.Close();
            }
            else if (commandName == "CHKVAL_OK" || commandName == "CHKVAL_NG")
            {   // OK/NG 점검값 반영
                MODEL_G9.SetValue(MODEL_G9.CurrentIndex, "CHKVALUE", commandName == "CHKVAL_OK" ? "OK" : "NG");
                JudgeRow(MODEL_G9, MODEL_G9.CurrentIndex);
                PANEL_A8.Close();
            }
            else if (commandName == "SAVE_CHK")
            {   // 일상점검 저장 (점검키가 없으면 등록, 있으면 수정)
                if (FANO_LIST.Value == "" || MODEL_G9.Rows.Count == 0)
                {
                    ShowMessageBox("", "설비를 선택해 점검 항목을 불러오세요.");
                    return;
                }

                bool isAdd = MODEL_A5.GetText("CHKRSTKEY") == "";
                string basetime = MODEL_A5.GetText("BASETIME");

                // 2026-12-16 직접 판정 항목은 판정을 골라야 저장
                for (int i = 0; i < MODEL_G9.Rows.Count; i++)
                {
                    string j = MODEL_G9.GetText(i, "JUDGE");
                    if (IsManualJudge(MODEL_G9, i) && j != "합격" && j != "불합격")
                    {
                        ShowMessageBox("", "[" + MODEL_G9.GetText(i, "CHKKNDNM") + "] 판정을 선택하세요.\n(판정 칸을 누르면 합격 / 불합격)");
                        return;
                    }
                }

                ItsMaria.Set("TAL0001_R05", isAdd ? "ADD_CHKRSTEQM" : "SAVE_CHKRSTEQM");
                ItsMaria.AddOne("EQMCD", FANO_LIST.Value);
                ItsMaria.AddOne("CHKRSTKEY", MODEL_A5.GetText("CHKRSTKEY"));
                ItsMaria.AddOne("BASEDATE", MODEL_A5.GetText("BASEDATE"));
                ItsMaria.AddOne("DATE", MODEL_A5.GetText("DATE"));
                ItsMaria.AddOne("BASETIME", basetime.Length > 5 ? basetime.Substring(0, 5) : basetime); // 프로시저가 HH:mm 에 :00 을 붙임
                ItsMaria.AddOne("EMPCD", MODEL_A5.GetText("CHKEMPCD"));
                if (isAdd && MODEL_G9.Rows.Count > 0)
                {
                    ItsMaria.AddOne("REVCD", MODEL_G9.GetText(0, "REVCD"));
                    ItsMaria.AddOne("GRPREVCD", MODEL_G9.GetText(0, "GRPREVCD"));
                }
                ItsMaria.AddListGridAll("PLANTP_LIST", MODEL_G9, "PLANTP");
                ItsMaria.AddListGridAll("CHKKNDCD_LIST", MODEL_G9, "CHKKNDCD");
                ItsMaria.AddListGridAll("CHKSEQ_LIST", MODEL_G9, "CHKSEQ");   // 2026-12-14 같은 점검코드 여러 줄 (순번)
                ItsMaria.AddListGridAll("CHKVALUE_LIST", MODEL_G9, "CHKVALUE");
                ItsMaria.AddListGridAll("REMARK_LIST", MODEL_G9, "REMARK");
                for (int i = 0; i < MODEL_G9.Rows.Count; i++)
                {   // 2026-12-16 판정 저장 (자동판정·직접 판정 모두 Y/N, 판정 없는 줄은 빈값)
                    JudgeRow(MODEL_G9, i);   // 저장 직전 점검값으로 다시 판정 (직접 판정 항목은 고른 값 유지)
                    string j = MODEL_G9.GetText(i, "JUDGE");
                    ItsMaria.AddList("JUDGE_LIST", j == "합격" ? "Y" : (j == "불합격" ? "N" : ""));
                }
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                EventCommand("SEARCH_CHK");   // 2026-12-28 저장 뒤 이력을 다시 읽고 '+ 새 점검' 줄로 돌아감
                ShowMessageBox("", "저장되었습니다.");
            }
            else if (commandName == "DEL_CHK")
            {   // 일상점검 삭제 확인
                if (MODEL_G7.Rows.Count == 0 || MODEL_G7.CurrentIndex < 0 || MODEL_G7.GetText(MODEL_G7.CurrentIndex, "CHKRSTKEY") == "")   // 2026-12-28 '+ 새 점검' 줄(점검키 없음)은 삭제할 실적이 아님
                {
                    ShowMessageBox("", "삭제할 점검 실적을 왼쪽 이력에서 선택하세요.");
                    return;
                }

                ShowMessageBox(commandName, "선택한 점검 실적을 삭제하시겠습니까?");
            }
            else if (commandName == "POP_CHKERR")
            {   // 문제점/조치사항 팝업
                if (MODEL_G7.Rows.Count == 0 || MODEL_G7.CurrentIndex < 0 || MODEL_G7.GetText(MODEL_G7.CurrentIndex, "CHKRSTKEY") == "")   // 2026-12-28 '+ 새 점검' 줄은 저장된 점검이 아님
                {
                    ShowMessageBox("", "점검 실적을 왼쪽 이력에서 선택하세요.");
                    return;
                }

                ItsMaria.Set("TAL0001_R05", "LIST_ERR");
                ItsMaria.AddOne("CHKRSTKEY", MODEL_G7.GetText(MODEL_G7.CurrentIndex, "CHKRSTKEY"));
                ItsMaria.AddOne("EQMCD", FANO_LIST.Value);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_A9.InitData();
                MODEL_A9.SetValue("PROBLEM", ItsData.GetText(ds.Tables[0], 0, "PROBLEM"));
                MODEL_A9.SetValue("SOLUTION", ItsData.GetText(ds.Tables[0], 0, "SOLUTION"));
                PANEL_A9.Show();
            }
            else if (commandName == "SAVE_CHKERR")
            {   // 문제점/조치사항 저장
                ItsMaria.Set("TAL0001_R05", "SAVE_ERR");
                ItsMaria.AddOne("CHKRSTKEY", MODEL_G7.GetText(MODEL_G7.CurrentIndex, "CHKRSTKEY"));
                ItsMaria.AddOne("EQMCD", FANO_LIST.Value);
                ItsMaria.AddOne("PROBLEM", MODEL_A9.GetText("PROBLEM"));
                ItsMaria.AddOne("SOLUTION", MODEL_A9.GetText("SOLUTION"));
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                PANEL_A9.Close();
                ShowMessageBox("", "저장되었습니다.");
            }
            else if (commandName == "POP_EMP")
            {   // 작업자 선택 팝업
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정, 생산라인을 선택하세요.");
                    return;
                }

                ItsMaria.Set("TML2010_R01", "LIST_EMP");
                ItsMaria.AddModel(MODEL_S1);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_A4.InitData();                   // 2026-12-01 사원 찾기 비우고 전체 목록
                MODEL_G6.DefaultView.RowFilter = "";
                MODEL_G6.SetData(ds.Tables[0]);

                // 2026-12-01 등록된 작업자가 없으면 로그인한 사원을 체크 (목록에 없으면 줄을 추가해 체크)
                string loginEmp = (ItsMemberShip.EMPCD ?? "").Trim();
                if (MODEL_G6.CheckedCount == 0 && loginEmp != "")
                {
                    int loginRow = -1;
                    for (int i = 0; i < MODEL_G6.Rows.Count; i++)
                    {
                        if (MODEL_G6.GetText(i, "EMPCD") == loginEmp) { loginRow = i; break; }
                    }
                    if (loginRow < 0)
                    {
                        loginRow = MODEL_G6.AddRow();   // 새 줄은 체크된 채로 추가됨
                        MODEL_G6.SetValue(loginRow, "EMPCD", loginEmp);
                        MODEL_G6.SetValue(loginRow, "EMPNM", (ItsMemberShip.EMPNM ?? "").Trim());
                    }
                    MODEL_G6.SetChecked(loginRow, true);
                    MODEL_G6.SelectRow(loginRow);
                }

                PANEL_A4.Show();
            }
            else if (commandName == "SAVE_EMP")
            {   // 라인 작업자 저장 (체크한 사원)
                ItsMaria.Set("TML2010_R01", "SAVE_LINEEMP");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddListGrid("EMPCD_LIST", MODEL_G6, "EMPCD");
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                PANEL_A4.Close();

                // 2026-12-02 작업자 목록만 갱신 (LIST_INPUT 전체를 다시 그리면 입력 중인 투입로트 사용량이 지워짐)
                ItsMaria.Set("TML2010_R01", "LIST_INPUT");
                ItsMaria.AddModel(MODEL_S1);
                DataSet dsEmp = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }
                MODEL_G2.SetData(dsEmp.Tables[2]);   // 결과셋 2 = 라인 작업자
                TXT_SCANLOT.SetFocus();
            }
            else if (commandName == "POP_MOVE")
            {   // 공정이동표 발행 팝업 (작업장·공정은 메인에서 선택한 값)
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정을 선택하세요.");
                    return;
                }

                // 라벨프린터·라벨출력 열·라벨번호 열·라벨발행 버튼은 출하검사공정일 때만
                bool isShip = MODEL_S1.GetText("PRCCD") == SHIP_PRCCD;
                CMB_LABELPRINT.Visibility = isShip ? Visibility.Visible : Visibility.Collapsed;
                BTN_LABELPRINT.Visibility = isShip ? Visibility.Visible : Visibility.Collapsed;
                COL_LABELBTN.Visible = isShip;
                COL_LABELKEY.Visible = isShip;

                MODEL_A11.InitData();
                MODEL_A11.SetValue("SDATE", DateTime.Now.AddMonths(-1).ToString("yyyy-MM-dd"));
                MODEL_A11.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));
                MODEL_A11.SetValue("PRINTCNT", 1);
                // 2026-12-21 이름이 '공정이동표 프린터' / '라벨프린터' 인 프린터를 찾아 넣음, 없으면 윈도우 기본 프린터
                MODEL_A11.SetValue("PRINT", FindPrinterByName("공정이동표 프린터"));
                MODEL_A11.SetValue("LABELPRINT", FindPrinterByName("라벨프린터"));
                MODEL_G12.InitData();

                EventCommand("SEARCH_MOVE");
                PANEL_A11.Show();
            }
            else if (commandName == "SEARCH_MOVE")
            {   // 생산일자 기간 실적로트 (실적 조회 체크 안 하면 생산 입고창고에 현재고가 있는 로트만)
                TXT_MOVE_TITLE.Text = "공정이동표 인쇄 (생산일자 : " + MODEL_A11.GetText("SDATE") + " ~ " + MODEL_A11.GetText("EDATE") + ")";

                ItsMaria.Set("TML2010_R01", "LIST_MOVE");
                ItsMaria.AddOne("LINECD", MODEL_S1.GetText("LINECD"));
                ItsMaria.AddOne("PRCCD", MODEL_S1.GetText("PRCCD"));
                ItsMaria.AddOne("SDATE", MODEL_A11.GetText("SDATE"));
                ItsMaria.AddOne("EDATE", MODEL_A11.GetText("EDATE"));
                ItsMaria.AddOne("ALLYN", MODEL_A11.GetYn("ALLYN"));
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_G12.SetData(ds.Tables[0]);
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
            else if (commandName == "PRINT_GOOD" || commandName == "PRINT_BAD" || commandName == "PRINT_REMAIN")
            {   // 양품발행: 실적로트 양품수량, 불량발행: 실적로트 불량수량, 잔량발행: 실적로트가 사용한 자재로트의 현재고
                List<int> rows = MoveTargetRows();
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
                List<TMLPRINT.PRD_1> reports = new List<TMLPRINT.PRD_1>(); // 모아서 한 번에 인쇄 (인쇄작업 1개)
                remainReports.Clear();
                int printed = 0;
                foreach (int row in rows)
                {
                    string lotKey = MODEL_G12.GetText(row, "LOTKEY");

                    if (commandName == "PRINT_REMAIN")
                    {
                        ItsMaria.Set("TML2010_R01", "LIST_REMAIN");
                        ItsMaria.AddOne("LOTKEY", lotKey);
                        DataSet ds = ItsMaria.Call();
                        if (ItsMaria.IsError)
                        {
                            ShowMessageBox("", ItsMaria.ErrMessage);
                            return;
                        }

                        for (int i = 0; i < ds.Tables[0].Rows.Count; i++)
                        {
                            if (!AddMoveLot(reports, ItsData.GetText(ds.Tables[0], i, "LOTKEY"), "REMAIN", false, copies))
                            {
                                return;
                            }
                            printed++;
                        }
                    }
                    else
                    {
                        bool isBad = commandName == "PRINT_BAD";
                        if (MODEL_G12.GetDecimal(row, isBad ? "BADQTY" : "GOODQTY") <= 0)
                        {
                            continue;
                        }

                        if (isBad)
                        {   // 2026-12-02 불량은 불량유형별로 한 장씩
                            if (!AddBadMoves(reports, lotKey, copies, ref printed)) return;
                            continue;
                        }

                        if (!AddMoveLot(reports, lotKey, "", isBad, copies))
                        {
                            return;
                        }
                        printed++;
                    }
                }

                if (printed == 0)
                {
                    ShowMessageBox("", commandName == "PRINT_GOOD" ? "발행할 양품수량이 없습니다."
                                     : commandName == "PRINT_BAD" ? "발행할 불량수량이 없습니다."
                                     : "현재고가 남은 자재로트가 없습니다.");
                    return;
                }

                try
                {
                    TMLPRINT.PRD_1.PrintDirect(reports, printer);
                    TMLPRINT.PRD_4.PrintDirect(remainReports, printer);
                    remainReports.Clear();
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "공정이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
                    return;
                }

                ShowMessageBox("", "공정이동표 " + printed + "건을 발행했습니다.");
            }
            else if (commandName == "PRINT_ALL")
            {   // 2026-12-02 전체발행: 체크한 실적로트(없으면 선택한 행)마다 양품·불량·잔량 공정이동표 + 소라벨 (사용자 요청)
                //   공정이동표는 로트별로 양품 → 불량 → 잔량 순, 수량이 없으면 건너뜀. 잔량은 자재로트 현재고가 있을 때만
                //   소라벨은 출하검사공정(SHIP_PRCCD)일 때만, 라벨프린터로 따로 인쇄
                List<int> rows = MoveTargetRows();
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

                // 1. 공정이동표 (로트별 양품 → 불량 → 잔량)
                List<TMLPRINT.PRD_1> moves = new List<TMLPRINT.PRD_1>();
                remainReports.Clear();
                int goodCnt = 0, badCnt = 0, remainCnt = 0;
                foreach (int row in rows)
                {
                    string lotKey = MODEL_G12.GetText(row, "LOTKEY");

                    if (MODEL_G12.GetDecimal(row, "GOODQTY") > 0)
                    {
                        if (!AddMoveLot(moves, lotKey, "", false, copies)) return;
                        goodCnt++;
                    }

                    if (MODEL_G12.GetDecimal(row, "BADQTY") > 0)
                    {   // 2026-12-02 불량은 불량유형별로 한 장씩
                        if (!AddBadMoves(moves, lotKey, copies, ref badCnt)) return;
                    }

                    ItsMaria.Set("TML2010_R01", "LIST_REMAIN");   // 실적로트가 사용한 자재로트 중 현재고가 남은 것
                    ItsMaria.AddOne("LOTKEY", lotKey);
                    DataSet dsRemain = ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", ItsMaria.ErrMessage);
                        return;
                    }
                    for (int i = 0; i < dsRemain.Tables[0].Rows.Count; i++)
                    {
                        if (!AddMoveLot(moves, ItsData.GetText(dsRemain.Tables[0], i, "LOTKEY"), "REMAIN", false, copies)) return;
                        remainCnt++;
                    }
                }

                // 2. 소라벨 (출하검사공정일 때만)
                bool isShip = MODEL_S1.GetText("PRCCD") == SHIP_PRCCD;
                List<ItsReport> labels = new List<ItsReport>();
                if (isShip && !AddLabelReports(rows, copies, labels)) return;

                if (moves.Count == 0 && remainReports.Count == 0 && labels.Count == 0)
                {
                    ShowMessageBox("", "발행할 양품·불량·잔량이 없습니다.");
                    return;
                }

                string msg = "";
                if (moves.Count > 0 || remainReports.Count > 0)
                {
                    string printer = MODEL_A11.GetText("PRINT") != "" ? MODEL_A11.GetText("PRINT") : ItsPrinter.BarcodePrintName;
                    try
                    {
                        TMLPRINT.PRD_1.PrintDirect(moves, printer);
                        TMLPRINT.PRD_4.PrintDirect(remainReports, printer);
                        remainReports.Clear();
                    }
                    catch (Exception ex)
                    {
                        ShowMessageBox("", "공정이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
                        return;
                    }
                    msg = "공정이동표 양품 " + goodCnt + "건, 불량 " + badCnt + "건, 잔량 " + remainCnt + "건";
                }

                if (labels.Count > 0)
                {
                    string labelPrinter = MODEL_A11.GetText("LABELPRINT") != "" ? MODEL_A11.GetText("LABELPRINT") : ItsPrinter.BarcodePrintName;
                    try
                    {
                        TMLPRINT.PRD_A4.PrintDirect(labels, labelPrinter);
                    }
                    catch (Exception ex)
                    {
                        ShowMessageBox("", (msg != "" ? msg + "을 발행했습니다.\n" : "")
                                         + "소라벨 출력에 실패했습니다. 라벨프린터를 확인해주세요.\n" + ex.Message);
                        return;
                    }
                    msg += (msg != "" ? ", " : "") + "소라벨 " + rows.Count + "건";
                }

                ShowMessageBox("", msg + "을 발행했습니다.");
            }
            else if (commandName == "PRINT_LABEL" || commandName == "PRINT_LABEL_ROW")
            {   // 소라벨(해외 수출) 출력. 라벨출력(그리드 버튼) = 그 행, 라벨발행 = 체크한 행(없으면 선택한 행)
                // 양식은 프로시저가 정함: 매출처 단가(MSTITEM_SDV)에 MAGNA 가 있으면 PRD_2, 품목 PARTNO·INITCD 가 있으면 일반 PRD_3
                List<int> rows = new List<int>();
                if (commandName == "PRINT_LABEL_ROW")
                {
                    if (MODEL_G12.CurrentIndex >= 0) rows.Add(MODEL_G12.CurrentIndex);
                }
                else
                {
                    rows = MoveTargetRows();
                }

                if (rows.Count == 0)
                {
                    ShowMessageBox("", "라벨을 발행할 실적로트를 선택하세요.");
                    return;
                }

                int copies = (int)MODEL_A11.GetDecimal("PRINTCNT");
                if (copies < 1)
                {
                    ShowMessageBox("", "발행매수(박스 당 수량)를 1 이상 입력하세요.");
                    return;
                }

                string printer = MODEL_A11.GetText("LABELPRINT") != "" ? MODEL_A11.GetText("LABELPRINT") : ItsPrinter.BarcodePrintName;
                List<ItsReport> reports = new List<ItsReport>(); // 모아서 한 번에 인쇄 (인쇄작업 1개)
                if (!AddLabelReports(rows, copies, reports)) return;   // 2026-12-02 전체발행과 같이 쓰려고 함수로 뺌

                try
                {
                    TMLPRINT.PRD_A4.PrintDirect(reports, printer);
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "소라벨 출력에 실패했습니다. 라벨프린터를 확인해주세요.\n" + ex.Message);
                    return;
                }

                ShowMessageBox("", "소라벨 " + rows.Count + "건을 발행했습니다.");
            }
            else if (commandName == "CLOSE_MOVE")
            {   // 공정이동표 발행 팝업 닫기
                PANEL_A11.Close();
            }
            else if (commandName == "POP_DELRST")
            {   // 실적삭제 팝업 (작업장·공정·라인은 메인에서 선택한 값, 작업일 어제·오늘 실적)
                if (!IsAdminUser())
                {   // 2026-12-02 버튼을 숨겨도 다른 계정으로 로그인이 바뀐 경우 등을 위해 한 번 더 확인
                    BTN_DELRST.Visibility = Visibility.Collapsed;
                    ShowMessageBox("", "실적삭제는 관리자(admin) 계정만 할 수 있습니다.");
                    return;
                }

                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "생산작업장, 생산공정, 생산라인을 선택하세요.");
                    return;
                }

                if (!SearchDelRst()) return;
                PANEL_A12.Show();
            }
            else if (commandName == "DEL_RST")
            {   // 실적삭제 확인 (실제 삭제는 EventMessageResult)
                if (MODEL_G13.Rows.Count == 0 || MODEL_G13.CurrentIndex < 0)
                {
                    ShowMessageBox("", "삭제할 실적을 선택하세요.");
                    return;
                }

                ShowMessageBox(commandName, "실적로트 " + MODEL_G13.GetText(MODEL_G13.CurrentIndex, "LOTKEY") + " 의 생산실적을 삭제하시겠습니까?\n투입로트 재고가 되돌아가고, 실적로트(양품·불량) 재고는 지워집니다.");
            }
        }

        // 2026-12-02 로그인 ID 에 admin 이 들어간 계정인지 (대소문자 구분 안 함) - 실적삭제 버튼 표시·사용
        private bool IsAdminUser()
        {
            return (ItsMemberShip.USERID ?? "").IndexOf("admin", StringComparison.OrdinalIgnoreCase) >= 0;
        }

        // 실적삭제 팝업 최근 실적 조회. 실패하면 메시지 후 false
        private bool SearchDelRst()
        {
            ItsMaria.Set("TML2010_R01", "LIST_RST");
            ItsMaria.AddModel(MODEL_S1);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return false;
            }

            MODEL_G13.SetData(ds.Tables[0]);
            return true;
        }

        // 공정이동표 발행 대상 행: 체크한 행(화면 순서대로), 체크한 행이 없으면 선택한 행
        private List<int> MoveTargetRows()
        {
            List<int> rows = new List<int>();
            for (int i = 0; i < MODEL_G12.Rows.Count; i++)
            {
                if (MODEL_G12.IsChecked(i)) rows.Add(i);
            }

            if (rows.Count == 0 && MODEL_G12.Rows.Count > 0 && MODEL_G12.CurrentIndex >= 0)
            {
                rows.Add(MODEL_G12.CurrentIndex);
            }
            return rows;
        }

        // 소라벨: 실적로트(rows)마다 PRINT_LABEL 데이터로 라벨을 발행매수만큼 reports 에 추가 (인쇄는 모은 뒤 PRD_A4 로 한 번에)
        //   양식은 프로시저가 정함: LABELTP = MAGNA 면 PRD_2, 아니면 일반 PRD_3. 실패하면 메시지 후 false
        //   2026-12-02 [라벨발행]·[전체발행] 이 같이 씀
        private bool AddLabelReports(List<int> rows, int copies, List<ItsReport> reports)
        {
            foreach (int row in rows)
            {
                ItsMaria.Set("TML2010_R01", "PRINT_LABEL");
                ItsMaria.AddOne("LOTKEY", MODEL_G12.GetText(row, "LOTKEY"));
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return false;
                }

                // 라벨번호가 이번에 매겨졌을 수 있으니 그리드에 표시 (값을 바꾸면 행이 체크되므로 체크 상태는 되돌림)
                bool isChecked = MODEL_G12.IsChecked(row);
                MODEL_G12.SetValue(row, "LABELKEY", ItsData.GetText(ds.Tables[0], 0, "LABELKEY"));
                MODEL_G12.SetChecked(row, isChecked);

                // 2026-12-01 A4 라벨지 4칸: 로트 하나 = 한 열(같은 라벨 위·아래 2장), 발행매수만큼 열을 반복 (PRD_A4)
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
            }
            return true;
        }

        // 2026-12-02 불량 공정이동표를 불량유형(불량코드)별로 한 장씩(발행매수만큼) reports 에 추가. 추가한 유형 수를 cnt 에 더함
        //   불량유형 목록 = LIST_MOVE_BAD (불량명-중분류명, 유형별 불량수량). 실패하면 메시지 후 false
        private bool AddBadMoves(List<TMLPRINT.PRD_1> reports, string lotKey, int copies, ref int cnt)
        {
            ItsMaria.Set("TML2010_R01", "LIST_MOVE_BAD");
            ItsMaria.AddOne("LOTKEY", lotKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return false;
            }

            for (int i = 0; i < ds.Tables[0].Rows.Count; i++)
            {
                if (!AddMoveLot(reports, lotKey, "BAD", true, copies, ItsData.GetText(ds.Tables[0], i, "BADCD"))) return false;
                cnt++;
            }
            return true;
        }

        // 공정이동표 한 로트를 발행매수만큼 reports 에 추가 (양식 TMLPRINT.PRD_1, 인쇄는 모은 뒤 한 번에). printTp = "REMAIN" 이면 자재로트 현재고. 실패하면 메시지 후 false
        //   2026-12-02 badCd 가 있으면 그 불량유형(불량코드)의 불량 공정이동표 (printTp = "BAD")
        // 2026-12-04 잔량 공정이동표는 새 양식 PRD_4 (최근 20건 상세정보 포함) 라 PRD_1 목록과 따로 모았다가 같이 출력한다
        private List<TMLPRINT.PRD_4> remainReports = new List<TMLPRINT.PRD_4>();

        private bool AddMoveLot(List<TMLPRINT.PRD_1> reports, string lotKey, string printTp, bool isBad, int copies, string badCd = "")
        {
            if (printTp == "REMAIN")
            {
                ItsMaria.Set("TML3000_S01", "PRINT_REMAIN");
                ItsMaria.AddOne("LOTKEY", lotKey);
                DataSet dsRemain = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return false;
                }
                if (dsRemain.Tables[0].Rows.Count == 0)
                {
                    ShowMessageBox("", "공정이동표 정보가 없습니다.\n- 로트번호: " + lotKey);
                    return false;
                }
                for (int i = 0; i < copies; i++)
                {
                    remainReports.Add(new TMLPRINT.PRD_4(dsRemain));
                }
                return true;
            }

            ItsMaria.Set("TML2010_R01", "PRINT_MOVE");
            ItsMaria.AddOne("LOTKEY", lotKey);
            ItsMaria.AddOne("PRINTTP", printTp);
            ItsMaria.AddOne("BADCD", badCd);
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
                reports.Add(new TMLPRINT.PRD_1(ds, isBad));
            }
            return true;
        }
        /***************************************************************************************************************************************************************/
        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (commandName == "CHANGE_PRC")
            {   // 생산 작업장, 공정을 기본 작업장, 공정으로 자동변경
                MODEL_S1.SetValue("LINECD", chgLinecd);
                MODEL_S1.SetValue("PRCCD", chgPrccd);
                MODEL_S1.SetValue("SCANLOT", "");
                TXT_SCANLOT.SetFocus();
            }
            else if (commandName == "CHANGE_EQM")
            {   // 로트를 생산한 라인으로 생산라인 변경 후 같은 로트 다시 스캔
                MODEL_S1.SetValue("EQMCD", chgEqmcd);   // 라인이 바뀌면 투입로트 목록 조회(LIST_INPUT)
                if (MODEL_S1.GetText("EQMCD") != chgEqmcd)
                {   // 생산라인 콤보 목록에 없어 안 들어갔으면 다시 스캔하지 않음
                    ShowMessageBox("", "로트를 생산한 라인이 생산라인 목록에 없습니다.\n생산라인을 선택하세요.");
                    MODEL_S1.SetValue("SCANLOT", "");
                    TXT_SCANLOT.SetFocus();
                    return;
                }
                MODEL_S1.SetValue("SCANLOT", chgScanLot);
                EventCommand("SCAN_LOT");
            }
            else if (commandName == "DEL_INPUT")
            {   // 투입로트 삭제
                ItsMaria.Set("TML2010_R01", "DEL_INPUT");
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
            else if (commandName == "DEL_RST")
            {   // 실적삭제 (실적로트를 아직 쓰지 않았을 때만, 프로시저가 확인)
                string lotKey = MODEL_G13.GetText(MODEL_G13.CurrentIndex, "LOTKEY");

                ItsMaria.Set("TML2010_R01", "DEL_RST");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddOne("LOTKEY", lotKey);
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                SearchDelRst();
                ShowMessageBox("", "생산실적이 삭제되었습니다.\n실적로트: " + lotKey);
            }
            else if (commandName == "DEL_CHK")
            {   // 일상점검 삭제
                ItsMaria.Set("TAL0001_R05", "DELETE_CHKRSTEQM");
                ItsMaria.AddOne("CHKRSTKEY", MODEL_G7.GetText(MODEL_G7.CurrentIndex, "CHKRSTKEY"));
                ItsMaria.AddOne("EQMCD", FANO_LIST.Value);
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                EventCommand("SEARCH_CHK");
            }
            else if (commandName == "DEL_BAD")
            {   // 라인 불량정보 삭제
                ItsMaria.Set("TML2010_R01", "DEL_LINEBAD");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddOne("BADCD", MODEL_G3.GetText(MODEL_G3.CurrentIndex, "BADCD"));
                ItsMaria.AddOne("BADDETAIL", MODEL_G3.GetText(MODEL_G3.CurrentIndex, "BADDETAIL"));
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                // 불량 탭, 불량수량만 갱신 (LIST_INPUT 을 다시 부르면 입력 중인 사용량이 지워짐)
                MODEL_G3.SetData(ds.Tables[0]);
                MODEL_B1.SetValue("BADQTY", decimal.Parse(ItsData.GetText(ds.Tables[1], 0, "BADQTY")));
                CalcGoodQty();
            }
            else if (commandName == "REG_RST")
            {   // 2026-12-01 실적등록 (작업지시·작업이력·생산실적·자재출고·실적로트 입고). 2026-12-02 작업지시는 작업조 + 품목
                // 2026-12-11 더블클릭 등으로 같은 실적등록이 연달아 들어오는 것 방지 (등록 중이거나 방금 끝났으면 무시)
                if (!BeginRegGuard()) return;
                try { RegisterResult(true); }
                finally { EndRegGuard(); }
            }
            else if (commandName == "WORK_DONE_RST")
            {   // 2026-12-02 작업완료 전에 입력한 사용량으로 실적등록 → 이어서 작업완료 확인 (실적등록이 실패하면 멈춤)
                if (!BeginRegGuard()) return;
                try { _doneRstLot = RegisterResult(false); }
                finally { EndRegGuard(); }
                if (_doneRstLot == null) return;

                CheckDone();
            }
            else if (commandName == "WORK_DONE_GO")
            {   // 2026-12-01 작업완료 (확인창에서 예): 작업지시 종료 + ERP, 라인 정보(투입로트·생산품·작업자) 정리
                ItsMaria.Set("TML2010_R01", "WORK_DONE");
                ItsMaria.AddModel(MODEL_S1);
                ItsMaria.AddModel(MODEL_B1);
                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                // 생산실적정보 초기화 (작업일자는 오늘)
                MODEL_B1.InitData();
                MODEL_B1.SetValue("WORKSDAY", DateTime.Now.ToString("yyyy-MM-dd"));
                MODEL_B1.SetValue("WORKEDAY", DateTime.Now.ToString("yyyy-MM-dd"));
                AutoSelectDntp();   // 2026-12-17 주야구분 자동 선택

                // 라인 정보가 지워졌으므로 다시 조회 (투입로트·생산품·작업자 비워짐)
                EventCommand("LIST_INPUT");

                ShowMessageBox("", string.IsNullOrEmpty(_doneRstLot)
                    ? "작업완료되었습니다."
                    : "실적등록 후 작업완료되었습니다.\n실적로트: " + _doneRstLot);
                _doneRstLot = "";
            }
        }

        // 2026-12-11 실적등록 중복 호출 방지: 등록 중이거나 3초 안에 끝난 등록이 있으면 새 등록을 무시
        private bool _regBusy = false;
        private int _regEndTick = 0;

        private bool BeginRegGuard()
        {
            if (_regBusy) return false;
            if (_regEndTick != 0 && unchecked(Environment.TickCount - _regEndTick) < 3000) return false;
            _regBusy = true;
            return true;
        }

        private void EndRegGuard()
        {
            _regBusy = false;
            _regEndTick = Environment.TickCount;
            if (_regEndTick == 0) _regEndTick = 1;
        }

        // 2026-12-02 [작업완료] 때 이어서 등록한 실적로트 (없으면 "") - 마지막 안내에 씀
        private string _doneRstLot = "";

        // 2026-12-03 지금 고른 생산공정이 출하검사공정인지 (실적등록 버튼 숨김, 작업완료 = 실적등록 + 작업완료)
        private bool IsShipPrc()
        {
            return MODEL_S1.GetText("PRCCD") == SHIP_PRCCD;
        }

        // 2026-12-02 투입로트 중 사용량을 입력한 줄이 있는지
        private bool HasUseQty()
        {
            for (int i = 0; i < MODEL_G1.Rows.Count; i++)
            {
                decimal useqty;
                if (decimal.TryParse(MODEL_G1.GetText(i, "USEQTY"), out useqty) && useqty > 0) return true;
            }
            return false;
        }

        // 실적등록 (REG_RST). 성공하면 실적로트, 실패하면 null
        //   showMsg = true : [실적등록] 버튼 - 등록 안내창을 띄움
        //   showMsg = false: [작업완료] 에서 이어서 부를 때 - 안내는 작업완료 끝에 한 번만
        private string RegisterResult(bool showMsg)
        {
            ItsMaria.Set("TML2010_R01", "REG_RST");
            ItsMaria.AddModel(MODEL_S1);
            ItsMaria.AddModel(MODEL_B1);
            ItsMaria.AddListGridAll("LOTKEY_LIST", MODEL_G1, "LOTKEY");
            ItsMaria.AddListGridAll("USEQTY_LIST", MODEL_G1, "USEQTY");
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return null;
            }

            // 같은 작업조에서 이어서 등록하므로 주야구분·작업일·작업시간은 그대로 둠 (작업조 = 작업시작일 + 주야구분)

            // 다 쓴 투입로트·불량만 지워졌으므로 다시 조회 (남은 투입로트·생산품·작업자는 그대로)
            EventCommand("LIST_INPUT");

            string lotKey = ItsData.GetText(ds.Tables[0], 0, "LOTKEY");
            PrintMove(lotKey);
            if (showMsg)
            {
                ShowMessageBox("", "생산실적이 등록되었습니다.\n실적로트: " + lotKey
                    + (ItsData.GetDecimal(ds.Tables[0], 0, "GOODQTY") <= 0 ? "\n(양품 0, 불량만 등록)" : ""));
            }
            return lotKey;
        }

        // 2026-12-01 작업완료 전 확인 (CHK_DONE). 자주검사·일상점검 미등록, 진행 중 비가동이 있으면 내용을 보여주고 그래도 완료할지 물음
        //   예 → EventMessageResult("WORK_DONE_GO")
        private void CheckDone()
        {
            ItsMaria.Set("TML2010_R01", "CHK_DONE");
            ItsMaria.AddModel(MODEL_S1);
            ItsMaria.AddModel(MODEL_B1);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage
                    + (string.IsNullOrEmpty(_doneRstLot) ? "" : "\n\n(실적은 등록되었습니다. 실적로트: " + _doneRstLot + ")"));
                _doneRstLot = "";
                return;
            }

            string doneMsg = ItsData.GetText(ds.Tables[0], 0, "DONEMSG").Trim();
            string shift = MODEL_B1.GetText("WORKSDAY") + " " + (MODEL_B1.GetText("DNTP") == "PP161102N" ? "야간" : "주간");
            string rstMsg = string.IsNullOrEmpty(_doneRstLot) ? "" : "실적이 등록되었습니다. (실적로트: " + _doneRstLot + ")\n";
            if (IsShipPrc() && doneMsg == "")
            {   // 2026-12-03 출하검사공정: [작업완료] 때 이미 한 번 물었으므로 두 번째 확인창 없이 바로 작업완료
                EventMessageResult("WORK_DONE_GO");
            }
            else if (doneMsg == "")
            {
                ShowMessageBox("WORK_DONE_GO", rstMsg + "작업을 완료하시겠습니까? (" + shift + ")\n작업완료 후에는 이 생산품으로 실적을 더 등록하려면 새로 시작해야 합니다.");
            }
            else
            {
                ShowMessageBox("WORK_DONE_GO", rstMsg + "확인되지 않은 항목이 있습니다. (" + shift + ")\n\n" + doneMsg + "\n\n그래도 작업완료 하시겠습니까?");
            }
        }

        // 공정이동표 출력 (A4, 확인창 없이 POP 에서 고른 프린터로 바로 인쇄). 양품로트 1장 + 불량이 있으면 불량유형별로 1장씩 (2026-12-02)
        // 양식은 COMPJT\TMLPRINT 의 PRD_1 (AAALIB\TMLPRINT.exe)
        private void PrintMove(string lotKey)
        {
            ItsMaria.Set("TML2010_R01", "PRINT_MOVE");
            ItsMaria.AddOne("LOTKEY", lotKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            if (ds.Tables[0].Rows.Count == 0)
            {
                return;
            }

            try
            {
                // 양품·불량을 문서 하나로 합쳐 한 번에 인쇄 (인쇄작업 1개)
                List<TMLPRINT.PRD_1> reports = new List<TMLPRINT.PRD_1>();
                if (ItsData.GetDecimal(ds.Tables[0], 0, "GOODQTY") > 0)
                {
                    reports.Add(new TMLPRINT.PRD_1(ds, false));
                }
                if (ItsData.GetDecimal(ds.Tables[0], 0, "BADQTY") > 0)
                {
                    int badCnt = 0;
                    if (!AddBadMoves(reports, lotKey, 1, ref badCnt)) return;   // 2026-12-02 불량유형별로 한 장씩
                }
                if (reports.Count == 0) return;
                TMLPRINT.PRD_1.PrintDirect(reports, ItsPrinter.BarcodePrintName);
            }
            catch (Exception ex)
            {
                ShowMessageBox("", "공정이동표 출력에 실패했습니다. 프린터를 확인해주세요.\n" + ex.Message);
            }
        }
        /***************************************************************************************************************************************************************/
        private void TXT_SCANLOT_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter)
            {
                EventCommand("SCAN_LOT");
            }
        }

        private void TIME_TQMTIME_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key == Key.Enter)
            {
                EventCommand("SEARCH_STD");
            }
        }
        /***************************************************************************************************************************************************************/
    }
}
