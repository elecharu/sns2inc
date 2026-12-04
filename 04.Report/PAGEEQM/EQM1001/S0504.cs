using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using DevExpress.Utils;
using DevExpress.XtraCharts;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    /// <summary>
    /// 2026-12-04 [설비고장율 현황] 웹 EQM1001_S05 전체 라인 고장현황 탭 그래프 출력 (A4 가로 1장)
    /// 데이터 = EQM1001_S05 LIST_LINE_FAIL (화면과 같은 조회: 조회년월 1일~말일, 2공장 작업장·공정·라인별)
    /// 라인이 많으면 위·아래 두 그래프로 나누고 두 그래프의 시간·점유율 축을 같게 맞춤 (범례는 위 그래프만, 0% 점유율 라벨 생략은 화면과 같음)
    /// </summary>
    public partial class S0504 : XtraReport
    {
        const int ONE_CHART_MAX = 24;   // 라인이 이 수 이하면 그래프 한 개로 크게
        static readonly Font FONT_AXIS_X = new Font("맑은 고딕", 8F * S0501.K);   // 라인 라벨 (작업장, 공정 라인, 고장건수 3줄)

        // 2026-12-04 [설비고장율 현황] Visual Studio Report Designer 호환을 위한 기본 생성자
        public S0504()
        {
            InitializeComponent();
        }

        // 2026-12-04 [설비고장율 현황] 조회년월(SDATE~EDATE) 수신 → 전체 라인 그래프
        public S0504(Dictionary<string, string> param) : this()
        {
            DataTable dt = S0501.CALL_S05(param, "LIST_LINE_FAIL").Tables[0];
            if (dt.Rows.Count == 0)
            {
                throw new InvalidOperationException("출력할 라인이 없습니다.");
            }
            FILL(dt);
        }

        // 2026-12-04 [설비고장율 현황] 조회 결과로 제목·그래프 채움 (라인이 많으면 위·아래 반씩)
        private void FILL(DataTable dt)
        {
            // 두 그래프 공통 축 최대값 (시간 = 가장 긴 비가동시간, 점유율 = 가장 큰 점유율·목표)
            double maxHr = 0D, maxRate = S0501.GOAL_RATE;
            foreach (DataRow r in dt.Rows)
            {
                maxHr = Math.Max(maxHr, S0501.NUM(r, "NONHR") ?? 0D);
                maxRate = Math.Max(maxRate, Math.Max(S0501.NUM(r, "NONRATE") ?? 0D, S0501.NUM(r, "GOALRATE") ?? S0501.GOAL_RATE));
            }

            lbl_TITLE.Text = "■ " + S0501.TEXT(dt.Rows[0], "TITLE");
            if (dt.Rows.Count <= ONE_CHART_MAX)
            {
                chart_TOP.SizeF = new SizeF(1109F, 715F);
                pic_TOP.SizeF = new SizeF(1109F, 715F);
                DRAW(chart_TOP, pic_TOP, dt, 0, dt.Rows.Count, maxHr, maxRate, true);
                chart_BOT.Visible = false;
                pic_BOT.Visible = false;
            }
            else
            {
                int half = (dt.Rows.Count + 1) / 2;
                DRAW(chart_TOP, pic_TOP, dt, 0, half, maxHr, maxRate, true);
                DRAW(chart_BOT, pic_BOT, dt, half, dt.Rows.Count - half, maxHr, maxRate, false);
            }
        }

        // 2026-12-04 [설비고장율 현황] start 부터 count 개 라인 그래프 (막대·선·라벨은 S0501.SET_CHART, 축 최대값은 두 그래프 공통)
        private static void DRAW(XRChart chart, XRPictureBox pic, DataTable dt, int start, int count, double maxHr, double maxRate, bool showLegend)
        {
            List<string> args = new List<string>();
            List<double?> hr = new List<double?>();
            List<double?> rate = new List<double?>();
            List<double> goals = new List<double>();
            List<Color> colors = new List<Color>();
            for (int i = start; i < start + count; i++)
            {
                DataRow r = dt.Rows[i];
                args.Add(S0501.TEXT(r, "GUBUN"));
                hr.Add(S0501.NUM(r, "NONHR"));
                rate.Add(S0501.NUM(r, "NONRATE"));
                goals.Add(S0501.NUM(r, "GOALRATE") ?? S0501.GOAL_RATE);   // 라인 목표 (없으면 기본 목표)
                colors.Add(ColorTranslator.FromHtml("#D8E4BC"));
            }

            S0501.SET_CHART(chart, args, hr, rate, goals, colors, maxHr, maxRate, 0D, true);   // 라인마다 가동시간이 달라 시간·점유율 축은 따로
            XYDiagram diagram = chart.Diagram as XYDiagram;
            if (diagram != null)
            {
                diagram.AxisX.Label.Font = FONT_AXIS_X;
                if (maxHr > 0)
                {
                    S0501.SET_RANGE(diagram.AxisY, maxHr * 1.15);
                }
            }
            ((BarSeriesLabel)chart.Series[0].Label).Position = BarSeriesLabelPosition.Top;   // 시간 라벨은 막대 위 (짧은 막대 라벨이 라인명과 겹치지 않게)
            chart.Legend.Visibility = showLegend ? DefaultBoolean.True : DefaultBoolean.False;
            S0501.PRINT_CHART(chart, pic);
        }

        public class MODEL_S1
        {
        }
    }
}
