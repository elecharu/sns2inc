using System;
using System.Data;
using System.Windows;
using System.Windows.Controls;
using ITSLIB;
using DevExpress.Xpf.Grid;

namespace TML1030
{
    /// <summary>
    /// // 2026-10-27 [생산팀 소모품 입출고] 현장터미널 소모품 재고조회 및 발주연동 입고·출고·이력관리
    /// // 2026-12-01 김영철 입고등록 전용으로 분리 (출고는 R04). 설비부품 입고(TML1010_R08) 형식:
    /// //                   [입고등록] 발주 선택 → 품목별 입고수량 입력 → 일괄 입고 / [입고이력] 입고 이력 조회
    /// </summary>
    public partial class R01 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelPanel MODEL_A2 = new ItsModelPanel();
        ItsModelPanel MODEL_S2 = new ItsModelPanel();
        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelGrid MODEL_G2 = new ItsModelGrid();
        ItsModelGrid MODEL_G3 = new ItsModelGrid();

        public R01()
        {
            InitializeComponent();

            ResourceDictionary gridStyle = (ResourceDictionary)Application.LoadComponent(new Uri("/ITSLIB;component/00_Style/StyleGrid.xaml", UriKind.Relative));
            Style btnStyle = (Style)gridStyle["gridbuttonstyle"];
            btnStyle.Setters.Clear();
            foreach (SetterBase setter in ((Style)Resources["GRID_BUTTON"]).Setters)
            {
                btnStyle.Setters.Add(setter);
            }
            Resources.MergedDictionaries.Add(gridStyle);

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.InitData();

            MODEL_A2.Binding(PANEL_A2);
            MODEL_A2.FieldType("MTRODRKEY", ItsEnums.FieldTypes.String);
            MODEL_A2.InitData();

            MODEL_S2.Binding(PANEL_S2);
            MODEL_S2.InitData();

            MODEL_G1.Binding(GRID_G1);
            MODEL_G2.Binding(GRID_G2);
            MODEL_G3.Binding(GRID_G3);

            // 태블릿용 그리드 표시: 컬럼을 그리드 폭에 맞춤(가로 스크롤 없음), 행 머리 칸 숨김, 행 높이 키움
            foreach (TableView view in new TableView[] { GRID_G1.View as TableView, GRID_G2.View as TableView, GRID_G3.View as TableView })
            {
                view.AutoWidth = true;
                view.ShowIndicator = false;
                view.RowMinHeight = 40;
            }
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            MODEL_S1.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-01"));
            MODEL_S1.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            MODEL_A2.SetValue("INDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            // 입고자 기본값 = 로그인 사원. 공통 Pop 은 자기 Loaded 에서 필드명을 잡으므로 그 전에 값을 넣으면 'SetPopInfo GPCD is empty' 오류 → Pop 로드 뒤에 넣음
            if (pop_IN_EMP.FieldName != "")
            {
                SetDefaultInEmp(null, null);
            }
            else
            {
                pop_IN_EMP.Loaded += SetDefaultInEmp;
            }

            MODEL_S2.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            try
            {
                EventCommand("SEARCH_MTRODR");
                EventCommand("SEARCH_IN_PRDCONSUM");
            }
            catch
            {
                // 화면 확인용 안전 처리
            }
        }

        // 입고자 기본값(로그인 사원) 넣기
        private void SetDefaultInEmp(object sender, RoutedEventArgs e)
        {
            pop_IN_EMP.Loaded -= SetDefaultInEmp;
            MODEL_A2.SetValue("EMPCD", (ItsMemberShip.EMPCD ?? "").Trim());
        }

        // 발주 목록 재조회 후 선택했던 발주가 남아 있으면 다시 선택
        private void ReloadMtrodr()
        {
            string odrKey = MODEL_A2.GetText("MTRODRKEY");
            EventCommand("SEARCH_MTRODR");
            if (ItsMaria.IsError || string.IsNullOrEmpty(odrKey)) return;

            for (int i = 0; i < MODEL_G1.ModelCount; i++)
            {
                if (MODEL_G1.GetText(i, "MTRODRKEY") == odrKey)
                {
                    MODEL_G1.SetBackColor(i, "YELLOW");
                    MODEL_A2.SetValue("MTRODRKEY", odrKey);
                    EventCommand("SEARCH_MTRODRD");
                    return;
                }
            }
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            // [입고등록] 발주 조회 (발주일자·업체·소모품코드)
            if (commandName == "SEARCH_MTRODR")
            {
                MODEL_A2.SetValue("MTRODRKEY", "");
                MODEL_G1.Clear();
                MODEL_G2.Clear();

                ItsMaria.Set("TML1030_R01", "LIST_MTRODR");
                ItsMaria.AddModel(MODEL_S1);

                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", "발주 조회 오류: " + ItsMaria.ErrMessage);
                    return;
                }
                MODEL_G1.SetData(ds.Tables[0]);
                for (int i = 0; i < MODEL_G1.ModelCount; i++)
                {
                    MODEL_G1.SetBackColor(i, "WHITE");
                }
            }
            // [입고등록] 입고할 발주 선택·해제
            else if (commandName == "SEL_ODR")
            {
                if (MODEL_G1.ModelCount <= 0 || MODEL_G1.CurrentIndex < 0)
                {
                    return;
                }

                int odrIdx = MODEL_G1.CurrentIndex;
                if (MODEL_G1.GetText(odrIdx, "BACKGROUND") == "WHITE")
                {
                    for (int i = 0; i < MODEL_G1.ModelCount; i++)
                    {
                        if (MODEL_G1.GetText(i, "BACKGROUND") == "YELLOW")
                        {
                            MODEL_G1.SetBackColor(i, "WHITE");
                        }
                    }
                    MODEL_G1.SetBackColor(odrIdx, "YELLOW");
                    MODEL_A2.SetValue("MTRODRKEY", MODEL_G1.GetText(odrIdx, "MTRODRKEY"));
                    EventCommand("SEARCH_MTRODRD");
                }
                else
                {
                    MODEL_G1.SetBackColor(odrIdx, "WHITE");
                    MODEL_A2.SetValue("MTRODRKEY", "");
                    MODEL_G2.Clear();
                }
            }
            // [입고등록] 선택 발주 품목 조회 (입고수량 기본값 = 미입고량)
            else if (commandName == "SEARCH_MTRODRD")
            {
                ItsMaria.Set("TML1030_R01", "LIST_MTRODRD");
                ItsMaria.AddOne("MTRODRKEY", MODEL_A2.GetText("MTRODRKEY"));

                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }
                MODEL_G2.SetData(ds.Tables[0]);
            }
            // [입고등록] 소모품 입고등록 확인
            else if (commandName == "IN_PRDCONSUM")
            {
                if (MODEL_G2.ModelCount <= 0)
                {
                    ShowMessageBox("", "입고할 발주를 선택해주세요.");
                    return;
                }

                if (string.IsNullOrEmpty((MODEL_A2.GetText("INDATE") ?? "").Trim()))
                {
                    ShowMessageBox("", "입고일자를 입력해주십시오.");
                    return;
                }

                decimal sum = 0;
                for (int i = 0; i < MODEL_G2.ModelCount; i++)
                {
                    sum += MODEL_G2.GetDecimal(i, "INQTY");
                }
                if (sum <= 0)
                {
                    ShowMessageBox("", "입고수량을 0보다 크게 입력해주십시오.");
                    return;
                }

                ShowMessageBox("IN_PRDCONSUM", "소모품을 입고하시겠습니까?");
            }
            // [입고이력] 입고 이력 조회 (입고일자·업체·소모품코드)
            else if (commandName == "SEARCH_IN_PRDCONSUM")
            {
                ItsMaria.Set("TML1030_R01", "LIST_IN_PRDCONSUM");
                ItsMaria.AddModel(MODEL_S2);

                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", "이력 조회 오류: " + ItsMaria.ErrMessage);
                    return;
                }
                MODEL_G3.SetData(ds.Tables[0]);
            }
            // 2026-12-14 신정수 [입고이력] 줄의 [취소] → 입고취소 확인
            else if (commandName == "CANCEL_IN_PRDCONSUM")
            {
                if (MODEL_G3.ModelCount <= 0 || MODEL_G3.CurrentIndex < 0)
                {
                    return;
                }

                int rowIdx = MODEL_G3.CurrentIndex;
                ShowMessageBox("CANCEL_IN_PRDCONSUM", "입고를 취소하시겠습니까?\n(" + MODEL_G3.GetText(rowIdx, "ITEMCD") + " / " + MODEL_G3.GetDecimal(rowIdx, "INQTY").ToString("N0") + ")");
            }
        }

        // 확인창 응답 처리
        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            // 선택 발주 품목별 입고수량 저장
            if (commandName == "IN_PRDCONSUM")
            {
                ItsMaria.Set("TML1030_R01", "IN_PRDCONSUM");
                ItsMaria.AddModel(MODEL_A2);
                for (int i = 0; i < MODEL_G2.ModelCount; i++)
                {
                    ItsMaria.AddList("MTRODRSEQ_LIST", MODEL_G2.GetText(i, "MTRODRSEQ"));
                    ItsMaria.AddList("INQTY_LIST", MODEL_G2.GetDecimal(i, "INQTY"));
                }

                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                ReloadMtrodr();
                EventCommand("SEARCH_IN_PRDCONSUM");
            }
            // 2026-12-14 신정수 입고취소 저장 → 입고이력·발주(미입고량 복원) 다시 조회
            else if (commandName == "CANCEL_IN_PRDCONSUM")
            {
                ItsMaria.Set("TML1030_R01", "CANCEL_IN_PRDCONSUM");
                ItsMaria.AddOne("INOUTKEY", MODEL_G3.GetText(MODEL_G3.CurrentIndex, "INOUTKEY"));

                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                EventCommand("SEARCH_IN_PRDCONSUM");
                ReloadMtrodr();
            }
        }
    }
}
