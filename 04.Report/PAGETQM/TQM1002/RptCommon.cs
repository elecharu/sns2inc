// 2026-12-07 출하성적서 고객사별 양식(R02~)이 같이 쓰는 도구. 양식 칸은 이름(C_...)으로 찾아 값을 넣고, 양식에 없는 칸은 조용히 건너뛴다.
// 고객사 엑셀 양식에 있어도 MES 에서 관리하지 않는 값(발행번호·등급·CAVITY수·관리구분·특별특성·풍선번호·LOT 등)은 빈칸으로 둔다 (사용자 지시)
using System;
using System.Collections.Generic;
using System.Data;
using System.Text.RegularExpressions;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    internal static class RptCommon
    {
        public const int MaxX = 10;   // 측정치 최대 칸 수 (시료수 최대 10)

        public static string Value(DataRow row, string columnName)
        {
            if (row == null || !row.Table.Columns.Contains(columnName) || row.IsNull(columnName))
            {
                return string.Empty;
            }
            return row[columnName].ToString();
        }

        /// 프로시저가 만든 작성일 글자('작성일 : 2026년 06월 11일')에서 날짜 숫자를 뽑아 형식에 맞게 만든다. 못 뽑으면 빈칸.
        public static string DateText(DataRow head, string format)
        {
            Match m = Regex.Match(Value(head, "TQMDATE_TXT"), @"(\d{4})\D+(\d{1,2})\D+(\d{1,2})");
            if (!m.Success)
            {
                return string.Empty;
            }
            DateTime d = new DateTime(int.Parse(m.Groups[1].Value), int.Parse(m.Groups[2].Value), int.Parse(m.Groups[3].Value));
            return d.ToString(format, System.Globalization.CultureInfo.InvariantCulture);
        }

        public static XRLabel Find(XtraReport rpt, string name)
        {
            return rpt.FindControl(name, true) as XRLabel;
        }

        /// 이름으로 칸을 찾아 값을 넣는다. 그 칸이 양식에 없으면 조용히 통과.
        public static void SetCell(XtraReport rpt, string name, string text)
        {
            XRLabel label = Find(rpt, name);
            if (label != null)
            {
                label.Text = text;
            }
        }

        /// 칸 크기를 고정한다 (디자이너에서 칸을 추가해도 출력 때 칸 크기가 바뀌지 않게)
        public static void LockLabels(XtraReport rpt)
        {
            foreach (XRLabel label in rpt.AllControls<XRLabel>())
            {
                label.CanGrow = false;
                label.CanShrink = false;
            }
        }

        /// 검사항목들의 가장 큰 시료수 (1~10). 시료수가 없으면 defaultCount. 시료수보다 뒤 칸에 값이 있으면 그 칸까지 넓힌다.
        public static int SampleCount(DataTable items, int defaultCount)
        {
            int count = 1;
            bool hasSample = items.Columns.Contains("SAMPLESIZE");
            if (!hasSample) count = defaultCount;

            foreach (DataRow r in items.Rows)
            {
                if (hasSample)
                {
                    decimal size;
                    if (decimal.TryParse(Value(r, "SAMPLESIZE"), out size))
                    {
                        count = Math.Max(count, (int)Math.Min(MaxX, Math.Max(1, Math.Floor(size))));
                    }
                }
                for (int k = MaxX; k > count; k--)
                {
                    if (Value(r, "X" + k).Trim() != "") { count = k; break; }
                }
            }
            return Math.Min(count, MaxX);
        }

        /// 측정치 X 영역(prefix+1 의 왼쪽 ~ prefix+templateCount 의 오른쪽)을 n 칸으로 나눠 다시 배치한다.
        /// prefixes: 머리글 X칸 이름 앞부분과 검사항목 줄마다의 앞부분 (예 "C_HX", "C_R01_X"). templateCount 보다 뒤 칸은 마지막 양식 칸을 본떠 만든다.
        /// n 이 templateCount 이하면 양식 그대로 두고 n 칸 뒤만 숨긴다.
        public static void LayoutX(XtraReport rpt, List<string> prefixes, int templateCount, int n)
        {
            foreach (string prefix in prefixes)
            {
                XRLabel first = Find(rpt, prefix + "1");
                XRLabel last = Find(rpt, prefix + templateCount);
                if (first == null || last == null) continue;

                float left = first.LocationFloat.X;
                float width = last.LocationFloat.X + last.SizeF.Width - left;
                bool relayout = n > templateCount;
                float cell = width / (relayout ? n : templateCount);

                for (int k = 1; k <= MaxX; k++)
                {
                    XRLabel label = Find(rpt, prefix + k);
                    if (label == null && k > templateCount && relayout && k <= n)
                    {
                        label = new XRLabel();
                        label.Name = prefix + k;
                        label.BorderColor = last.BorderColor;
                        label.Borders = last.Borders;
                        label.BorderWidth = last.BorderWidth;
                        label.BorderDashStyle = last.BorderDashStyle;
                        label.CanGrow = false;
                        label.CanShrink = false;
                        label.Dpi = last.Dpi;
                        label.Font = last.Font;
                        label.Multiline = true;
                        label.Padding = last.Padding;
                        label.TextAlignment = last.TextAlignment;
                        label.WordWrap = false;
                        // 머리글이면 끝 숫자만 바꿔 'X 6', '6' 처럼 이어 쓴다. 검사항목 줄은 빈칸
                        label.Text = Regex.IsMatch(last.Text, @"\d+$") ? Regex.Replace(last.Text, @"\d+$", k.ToString()) : "";
                        last.Parent.Controls.Add(label);
                    }
                    if (label == null) continue;

                    label.Visible = k <= n;
                    if (relayout)
                    {
                        label.LocationFloat = new DevExpress.Utils.PointFloat(left + (k - 1) * cell, last.LocationFloat.Y);
                        label.SizeF = new System.Drawing.SizeF(cell, last.SizeF.Height);
                        label.Font = new System.Drawing.Font(last.Font.FontFamily, n > 8 ? 5.5F : 6.5F);
                        label.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
                    }
                }
            }
        }

        /// 측정치가 X1 에만 글자로 있으면 (예: 열처리 성적서 참조) X 칸 전체를 합친 칸(XSPAN)에 표시. 숫자 하나면 X1 칸에 그대로.
        /// 합친 칸을 쓰면 X 칸은 숨긴다. 반환: 합친 칸을 썼는지
        public static bool FillX(XtraReport rpt, string row, string[] x, int sampleCount)
        {
            decimal num;
            bool span = x[0] != "";
            for (int k = 1; k < x.Length; k++)
            {
                if (x[k] != "") span = false;
            }
            span = span && !decimal.TryParse(x[0], out num);

            XRLabel spanLabel = Find(rpt, row + "XSPAN");
            if (spanLabel != null)
            {
                spanLabel.Visible = span;
                spanLabel.Text = span ? x[0] : "";
            }
            for (int k = 0; k < sampleCount; k++)
            {
                XRLabel xLabel = Find(rpt, row + "X" + (k + 1));
                if (xLabel != null)
                {
                    xLabel.Visible = !span;
                    xLabel.Text = span ? "" : x[k];
                    FitFont(xLabel);
                }
            }
            return span;
        }

        /// 칸 폭에 글자가 다 들어가도록 글자 크기를 줄인다 (줄이기만 한다, 최소 5pt)
        public static void FitFont(XRLabel label)
        {
            string text = label.Text == null ? "" : label.Text;
            if (text.Length == 0 || label.WordWrap) return;

            float need = 0F;
            foreach (char ch in text)
            {
                need += ch > 0x2e80 ? 1F : 0.58F;
            }
            float avail = label.SizeF.Width - label.Padding.Left - label.Padding.Right - 2F;
            float size = avail / need / 1.39F;   // 1pt = 1.39 (1/100 inch)
            if (size < label.Font.Size)
            {
                label.Font = new System.Drawing.Font(label.Font.FontFamily, Math.Max(5F, size), label.Font.Style);
            }
        }

        public static string[] XValues(DataRow r)
        {
            string[] x = new string[MaxX];
            for (int k = 0; k < MaxX; k++)
            {
                x[k] = Value(r, "X" + (k + 1)).Trim();
            }
            return x;
        }
    }
}
