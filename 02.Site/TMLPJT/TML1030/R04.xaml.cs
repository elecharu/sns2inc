using System;
using System.Data;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using ITSLIB;
using DevExpress.Xpf.Grid;

namespace TML1030
{
    /// <summary>
    /// // 2026-12-01 김영철 [생산팀 소모품 출고등록] TML1030_R01 (입출고 겸용) 에서 출고·이력 분리. 업체·소모품코드 조회조건 추가
    /// </summary>
    public partial class R04 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelPanel MODEL_A3 = new ItsModelPanel();
        ItsModelPanel MODEL_A1 = new ItsModelPanel();
        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelGrid MODEL_G2 = new ItsModelGrid();

        public R04()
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

            MODEL_A3.Binding(PANEL_A3);
            MODEL_A3.FieldType("ITEMCD", ItsEnums.FieldTypes.String);
            MODEL_A3.FieldType("ITEMID", ItsEnums.FieldTypes.String);
            MODEL_A3.FieldType("LOTQTY", ItsEnums.FieldTypes.Decimal);
            MODEL_A3.InitData();

            MODEL_A1.Binding(PANEL_A1);
            MODEL_A1.FieldType("ITEMID", ItsEnums.FieldTypes.String);
            MODEL_A1.InitData();

            MODEL_G1.Binding(GRID_G1);
            MODEL_G2.Binding(GRID_G2);

            // 재고 그리드: 컬럼을 그리드 폭에 맞춤(가로 스크롤 없음)
            (GRID_G1.View as TableView).AutoWidth = true;
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            PANEL_A3.Close();
            PANEL_A1.Close();

            MODEL_A1.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_A1.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            try
            {
                EventCommand("SEARCH_PRDCONSUM");
            }
            catch
            {
                // 화면 확인용 안전 처리
            }
        }

        // 팝업 타이틀바 색상 설정
        private void SetPopColor(UserControl pop)
        {
            pop.ApplyTemplate();
            DockPanel title = (DockPanel)pop.Template.FindName("TML_POP_TITLEBAR", pop);
            if (title.Background == Brushes.SteelBlue) return;

            title.Background = Brushes.SteelBlue;
            Canvas close = ItsElement.FindChild<Canvas>(title)[0];
            Style style = new Style(typeof(Canvas), close.Style);
            style.Setters.Add(new Setter(Panel.BackgroundProperty, Brushes.Transparent));
            close.Style = style;
            ItsElement.FindParent<Border>(title).BorderBrush = Brushes.SteelBlue;
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            // 소모품 현재고 조회 (업체·소모품코드)
            if (commandName == "SEARCH_PRDCONSUM")
            {
                ItsMaria.Set("TML1030_R04", "LIST_PRDCONSUM");
                ItsMaria.AddModel(MODEL_S1);

                try
                {
                    DataSet ds = ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", "소모품 조회 오류: " + ItsMaria.ErrMessage);
                        return;
                    }

                    MODEL_G1.SetData(ds.Tables[0]);
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "조회 중 시스템 오류: " + ex.Message);
                }
            }
            // 출고 팝업: 로그인 사원 기본값 및 출고자 선택
            else if (commandName == "POP_OUT_PRDCONSUM")
            {
                if (MODEL_G1.ModelCount <= 0 || MODEL_G1.CurrentIndex < 0)
                {
                    return;
                }

                int rowIdx = MODEL_G1.CurrentIndex;

                MODEL_A3.InitData();
                MODEL_A3.SetValue("ITEMCD", MODEL_G1.GetText(rowIdx, "ITEMCD"));
                MODEL_A3.SetValue("ITEMID", MODEL_G1.GetText(rowIdx, "ITEMID"));
                MODEL_A3.SetValue("ITEMNM", MODEL_G1.GetText(rowIdx, "ITEMNM"));
                MODEL_A3.SetValue("LOTQTY", MODEL_G1.GetDecimal(rowIdx, "LOTQTY"));
                MODEL_A3.SetValue("OUTDATE", DateTime.Now.ToString("yyyy-MM-dd"));
                MODEL_A3.SetValue("OUTTP", "OUT_01");
                MODEL_A3.SetValue("EMPCD", (ItsMemberShip.EMPCD ?? "").Trim());

                PANEL_A3.Show();
                SetPopColor(POP_OUT);
            }
            // 출고 팝업 닫기
            else if (commandName == "CLOSE_POP_OUT")
            {
                PANEL_A3.Close();
            }
            else if (commandName == "OUT_PRDCONSUM")
            {
                decimal outQty = MODEL_A3.GetDecimal("OUTQTY");
                decimal curQty = MODEL_A3.GetDecimal("LOTQTY");
                string outDate = (MODEL_A3.GetValue("OUTDATE") ?? "").ToString();

                if (outQty <= 0)
                {
                    ShowMessageBox("", "출고수량을 0보다 크게 입력해주십시오.");
                    return;
                }

                if (outQty > curQty)
                {
                    ShowMessageBox("", "출고수량이 현재고량(" + curQty.ToString("N0") + ")을 초과할 수 없습니다.");
                    return;
                }

                if (string.IsNullOrEmpty(outDate))
                {
                    ShowMessageBox("", "출고일자를 입력해주십시오.");
                    return;
                }

                ShowMessageBox("OUT_PRDCONSUM", "소모품을 출고하시겠습니까?");
            }
            // 소모품 출고이력 팝업 오픈
            else if (commandName == "POP_PRDCONSUM_OUT")
            {
                if (MODEL_G1.ModelCount <= 0 || MODEL_G1.CurrentIndex < 0)
                {
                    return;
                }

                MODEL_A1.SetValue("ITEMID", MODEL_G1.GetText(MODEL_G1.CurrentIndex, "ITEMID"));

                EventCommand("SEARCH_OUT_PRDCONSUM");

                PANEL_A1.Show();
                SetPopColor(POP_INOUT);
            }
            // 소모품 출고이력 조회
            else if (commandName == "SEARCH_OUT_PRDCONSUM")
            {
                ItsMaria.Set("TML1030_R04", "LIST_OUT_PRDCONSUM");
                ItsMaria.AddModel(MODEL_A1);

                try
                {
                    DataSet ds = ItsMaria.Call();
                    if (ItsMaria.IsError)
                    {
                        ShowMessageBox("", ItsMaria.ErrMessage);
                        return;
                    }
                    if (ds != null && ds.Tables.Count > 0)
                    {
                        MODEL_G2.SetData(ds.Tables[0]);
                    }
                    else
                    {
                        MODEL_G2.Clear();
                    }
                }
                catch (Exception ex)
                {
                    ShowMessageBox("", "이력 조회 중 오류: " + ex.Message);
                }
            }
            // 2026-12-14 신정수 출고이력 줄의 [취소] → 출고취소 확인
            else if (commandName == "CANCEL_OUT_PRDCONSUM")
            {
                if (MODEL_G2.ModelCount <= 0 || MODEL_G2.CurrentIndex < 0)
                {
                    return;
                }

                int rowIdx = MODEL_G2.CurrentIndex;
                ShowMessageBox("CANCEL_OUT_PRDCONSUM", "출고를 취소하시겠습니까?\n(" + MODEL_G2.GetText(rowIdx, "INOUTDATE") + " / " + MODEL_G2.GetDecimal(rowIdx, "OUTQTY").ToString("N0") + ")");
            }
        }

        // Yes/No 확인창 - Yes 응답 처리
        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            // 출고 저장
            if (commandName == "OUT_PRDCONSUM")
            {
                ItsMaria.Set("TML1030_R04", "OUT_PRDCONSUM");
                ItsMaria.AddModel(MODEL_A3);

                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                PANEL_A3.Close();
                EventCommand("SEARCH_PRDCONSUM");
            }
            // 2026-12-14 신정수 출고취소 저장 → 출고이력·재고 다시 조회
            else if (commandName == "CANCEL_OUT_PRDCONSUM")
            {
                ItsMaria.Set("TML1030_R04", "CANCEL_OUT_PRDCONSUM");
                ItsMaria.AddOne("INOUTKEY", MODEL_G2.GetText(MODEL_G2.CurrentIndex, "INOUTKEY"));

                ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                EventCommand("SEARCH_OUT_PRDCONSUM");
                EventCommand("SEARCH_PRDCONSUM");
            }
        }
    }
}
