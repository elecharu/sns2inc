using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using DevExpress.Utils;
using DevExpress.XtraCharts;
using DevExpress.XtraReports.UI;
using ItsLibRpt;

namespace XtraRpt
{
    /// <summary>
    /// 2026-11-30 [설비 MTBF PRD6001_S02] 설비 MTBF / MTTR 현황 종합 (A4 가로 1장)
    /// 데이터 = PRD6001_S02 LIST_EQMDATA (화면과 같은 조회) 중 '종합' 6행 (SEQ 0 부하시간 ~ 5 MTTR, M1~M12, MSUM)
    /// 위 = 연간 MTBF·MTTR·고장건수·고장율, 가운데 = 월별 MTBF(막대) / MTTR(막대) + 연간값 점선, 아래 = 종합 월별 표
    /// 양식은 S02.Designer.cs. 여기는 값 채우기만
    /// </summary>
    public partial class S02 : XtraReport
    {
        static readonly Font FONT_TEXT = new Font("맑은 고딕", 9F);
        static readonly Font FONT_LINE = new Font("맑은 고딕", 9F, FontStyle.Bold);
        static readonly Font FONT_TITLE = new Font("맑은 고딕", 11F, FontStyle.Bold);
        static readonly Color COLOR_MTBF = Color.FromArgb(0x2a, 0x78, 0xd6);
        static readonly Color COLOR_MTTR = Color.FromArgb(0xeb, 0x68, 0x34);
        static readonly Color COLOR_LINE = Color.FromArgb(0x33, 0x33, 0x33);

        // 항목(SEQ) 별 숫자 형식 : 부하시간, 고장시간, 고장건수, 고장율, MTBF, MTTR
        static readonly string[] FORMATS = { "#,0", "#,0", "#,0", "#,0.00", "#,0", "#,0" };

        // Visual Studio 디자이너용 기본 생성자
        public S02()
        {
            InitializeComponent();
        }

        public S02(Dictionary<string, string> param) : this()
        {
            string year = param.ContainsKey("SYEAR") ? param["SYEAR"] : "";
            if (year == "")
            {
                throw new InvalidOperationException("조회년도를 선택하세요.");
            }

            ItsMaria maria = new ItsMaria("PRD6001_S02", "LIST_EQMDATA");
            maria.AddParam("SYEAR", year);
            DataSet ds = maria.CallProc();
            if (maria.IsError)
            {
                throw new InvalidOperationException(maria.ErrMessage);
            }

            // 종합 6행을 항목 순번(SEQ 0~5)으로
            DataRow[] items = new DataRow[6];
            if (ds != null && ds.Tables.Count > 0)
            {
                foreach (DataRow r in ds.Tables[0].Rows)
                {
                    int seq;
                    if (Value(r, "EQM") == "종합" && int.TryParse(Value(r, "SEQ"), out seq) && seq >= 0 && seq < items.Length)
                    {
                        items[seq] = r;
                    }
                }
            }
            if (Array.Exists(items, r => r == null))
            {
                throw new InvalidOperationException("출력할 데이터가 없습니다.");
            }

            lbl_TITLE.Text = "■ " + year + "년 설비 MTBF / MTTR 현황 (종합)";
            lbl_SUB.Text = "2공장 · 출력일 " + DateTime.Now.ToString("yyyy-MM-dd");

            double mtbf = Number(items[4], "MSUM");
            double mttr = Number(items[5], "MSUM");
            lbl_VAL_MTBF.Text = mtbf.ToString(FORMATS[4]) + "분";
            lbl_VAL_MTTR.Text = mttr.ToString(FORMATS[5]) + "분";
            lbl_VAL_FAILCNT.Text = Number(items[2], "MSUM").ToString(FORMATS[2]) + "건";
            lbl_VAL_FAILRATE.Text = Number(items[3], "MSUM").ToString(FORMATS[3]) + "건/1,000시간";

            SET_CHART(chart_MTBF, "MTBF(분) · 높을수록 좋음 — 점선 연간값", items[4], COLOR_MTBF, mtbf);
            SET_CHART(chart_MTTR, "MTTR(분) · 낮을수록 좋음 — 점선 연간값", items[5], COLOR_MTTR, mttr);

            SET_TABLE(items);
        }

        // 월별 막대 1계열 + 연간값 점선 (범례 없음, 제목이 계열 이름)
        private static void SET_CHART(XRChart chart, string title, DataRow row, Color color, double yearValue)
        {
            Series s = new Series(title, ViewType.Bar);
            s.ArgumentScaleType = ScaleType.Qualitative;
            s.LabelsVisibility = DefaultBoolean.False;

            SideBySideBarSeriesView view = (SideBySideBarSeriesView)s.View;
            view.Color = color;
            view.FillStyle.FillMode = FillMode.Solid;
            view.Border.Visibility = DefaultBoolean.False;
            view.BarWidth = 0.6;

            for (int m = 1; m <= 12; m++)
            {
                s.Points.Add(new SeriesPoint(m + "월", Number(row, "M" + m)));
            }

            chart.Series.Clear();
            chart.Series.Add(s);

            ChartTitle chartTitle = new ChartTitle();
            chartTitle.Text = title;
            chartTitle.Font = FONT_TITLE;
            chartTitle.Alignment = StringAlignment.Near;
            chart.Titles.Clear();
            chart.Titles.Add(chartTitle);

            chart.Legend.Visibility = DefaultBoolean.False;

            XYDiagram diagram = chart.Diagram as XYDiagram;
            if (diagram == null)
            {
                return;
            }
            diagram.AxisX.Label.Font = FONT_TEXT;
            diagram.AxisX.Label.Staggered = false;
            diagram.AxisX.Label.ResolveOverlappingOptions.AllowStagger = false;
            diagram.AxisX.Label.ResolveOverlappingOptions.AllowRotate = false;
            diagram.AxisX.Label.ResolveOverlappingOptions.AllowHide = false;
            diagram.AxisY.Label.Font = FONT_TEXT;
            diagram.AxisY.Label.TextPattern = "{V:#,0}";
            diagram.AxisY.WholeRange.AlwaysShowZeroLevel = true;
            diagram.AxisY.GridLines.Visible = true;

            diagram.AxisY.ConstantLines.Clear();
            if (yearValue > 0)
            {
                ConstantLine line = new ConstantLine("연간", yearValue);
                line.Color = COLOR_LINE;
                line.LineStyle.DashStyle = DashStyle.Dash;
                line.LineStyle.Thickness = 2;
                line.ShowInLegend = false;
                line.Title.Text = "연간 " + yearValue.ToString("#,0") + "분";
                line.Title.Font = FONT_LINE;
                line.Title.TextColor = COLOR_LINE;
                line.Title.Alignment = ConstantLineTitleAlignment.Far;
                diagram.AxisY.ConstantLines.Add(line);
            }
        }

        // 종합 월별 표 : 행 = 항목(SEQ 0~5), 칸 1~12 = 월, 13 = 합계
        private void SET_TABLE(DataRow[] items)
        {
            for (int seq = 0; seq < items.Length; seq++)
            {
                for (int c = 1; c <= 13; c++)
                {
                    XRTableCell cell = FindControl("cell_R" + seq + "_" + c, true) as XRTableCell;
                    if (cell == null) continue;
                    string col = c == 13 ? "MSUM" : "M" + c;
                    cell.Text = Number(items[seq], col).ToString(FORMATS[seq]);
                }
            }
        }

        private static double Number(DataRow row, string col)
        {
            double v;
            return double.TryParse(Value(row, col), out v) ? v : 0D;
        }

        private static string Value(DataRow row, string col)
        {
            return row.Table.Columns.Contains(col) && !row.IsNull(col) ? row[col].ToString() : "";
        }
    }
}
