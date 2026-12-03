// 2026-12-03 주간 생산계획등록(PRD1001_R02) [인쇄] - 생산관리팀 "주간 생산계획" 엑셀 첫 시트 양식 (연차·인원 줄 뺌)
// 양식은 R02.Designer.cs (디자이너에서 보임). A4 가로, 제목·머리글은 장마다 반복
// PRINTCOLS(화면 [인쇄] 팝업에서 고른 항목)만 칸으로 보이고, 주간합계·일자 칸은 늘 보임. 일자는 조회기간 안만
// 데이터는 프로시저 PRD1001_R02 LIST_WEEKPLAN (화면 조회와 같은 것 = 저장된 계획). 주간합계는 여기서 보이는 일자 숫자만 더함 (화면과 같은 기준)
using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using System.Globalization;
using DevExpress.XtraReports.UI;
using ItsLibRpt;

namespace XtraRpt
{
    public partial class R02 : XtraReport
    {
        // 고를 수 있는 항목 (화면 그리드의 주간합계 왼쪽 칸, [추가] 버튼 칸 뺌)
        private static readonly string[] KEYS = { "LINENM", "ITEMID", "ITEMCD", "ITEMNM", "ITEMSPEC", "PRCNM", "EQMNM",
            "CT", "EFFI", "UPH", "ONESQTY", "PLANQTY", "GOODQTY", "ADDSALQTY", "ADDPLANQTY", "LEFTPLANQTY" };
        private static readonly string[] DEC1 = { "CT", "EFFI", "UPH" };   // 소수 1자리
        private const int NDAY = 31;

        // 디자이너용 (빈 양식)
        public R02()
        {
            InitializeComponent();

            foreach (XRLabel label in AllControls<XRLabel>())
            {
                label.CanGrow = false;
                label.CanShrink = false;
            }
        }

        // SDATE, EDATE = 조회기간 (YYYY-MM-DD), BASEMONTH = 기준월 (YYYY-MM), FACTORYCD, ITEMID = 화면 조회조건
        public R02(Dictionary<string, string> param) : this()
        {
            // 매개변수가 없으면 빈 양식만 출력 (레이아웃 확인용)
            if (param == null || !param.ContainsKey("SDATE") || !param.ContainsKey("EDATE") || !param.ContainsKey("BASEMONTH"))
            {
                return;
            }

            ItsMaria maria = new ItsMaria("PRD1001_R02", "LIST_WEEKPLAN");
            maria.AddParam("SDATE", param["SDATE"]);
            maria.AddParam("EDATE", param["EDATE"]);
            maria.AddParam("BASEMONTH", param["BASEMONTH"]);
            maria.AddParam("FACTORYCD", param.ContainsKey("FACTORYCD") ? param["FACTORYCD"] : "");
            maria.AddParam("ITEMID", param.ContainsKey("ITEMID") ? param["ITEMID"] : "");
            DataSet ds = maria.CallProc();
            if (maria.IsError)
            {
                throw new InvalidOperationException(maria.ErrMessage);
            }

            // 목록 결과셋 = 일자 컬럼이 있는 마지막 결과셋
            DataTable src = null;
            if (ds != null)
            {
                foreach (DataTable t in ds.Tables)
                {
                    if (t.Columns.Contains("PLAN_1_DAY")) src = t;
                }
            }
            if (src == null || src.Rows.Count == 0)
            {
                throw new InvalidOperationException("출력할 자료가 없습니다.");
            }

            // 인쇄 항목 (쉼표 구분, 'NONE' = 아무 항목도 안 고름). 없으면 전부
            string cols = param.ContainsKey("PRINTCOLS") && !string.IsNullOrEmpty(param["PRINTCOLS"])
                ? param["PRINTCOLS"] : string.Join(",", KEYS);

            Bind(src, param["SDATE"], param["EDATE"], param["BASEMONTH"], cols);
        }

        // 양식 채우기 (DB 없이 레이아웃 확인할 때도 이것만 부르면 됨)
        public void Bind(DataTable src, string sdate, string edate, string basemonth, string cols)
        {
            DateTime sd = DateTime.ParseExact(sdate, "yyyy-MM-dd", CultureInfo.InvariantCulture);
            DateTime ed = DateTime.ParseExact(edate, "yyyy-MM-dd", CultureInfo.InvariantCulture);
            int ndays = Math.Min(NDAY, (int)(ed - sd).TotalDays + 1);
            if (ndays < 1) ndays = 1;

            DateTime bm;
            C_TITLE.Text = DateTime.TryParseExact(basemonth + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out bm)
                ? string.Format("■ {0}년 {1}월 주간 생산계획", bm.Year, bm.Month) : "■ 주간 생산계획";
            C_PERIOD.Text = string.Format("계획기간: {0:yyyy-MM-dd} ~ {1:yyyy-MM-dd}", sd, ed);
            C_WRITE.Text = "작성일: " + DateTime.Today.ToString("yyyy-MM-dd");

            // 일자 머리글 'MM/dd (요일)', 일요일 빨강·토요일 파랑
            string[] week = { "(일)", "(월)", "(화)", "(수)", "(목)", "(금)", "(토)" };
            for (int n = 1; n <= ndays; n++)
            {
                DateTime d = sd.AddDays(n - 1);
                XRTableCell h = (XRTableCell)FindControl("H1_D" + n, true);
                h.Text = d.ToString("MM/dd") + " " + week[(int)d.DayOfWeek];
                if (d.DayOfWeek == DayOfWeek.Sunday) h.ForeColor = Color.Red;
                else if (d.DayOfWeek == DayOfWeek.Saturday) h.ForeColor = Color.Blue;
            }

            ShowColumns(new HashSet<string>(cols.Split(',')), ndays);
            this.DataSource = MakeRows(src, ndays);
        }

        // 고르지 않은 항목 칸, 조회기간 밖 일자 칸(머리글 1·2줄·줄)을 뺌. 남은 칸은 표 폭에 맞춰 비율대로 넓어짐
        private void ShowColumns(HashSet<string> on, int ndays)
        {
            T_HEAD.BeginInit(); T_ROW.BeginInit();
            foreach (string k in KEYS)
            {
                if (on.Contains(k)) continue;
                RemoveCell("H1_" + k); RemoveCell("H2_" + k); RemoveCell("D_" + k);
            }
            for (int n = ndays + 1; n <= NDAY; n++)
            {
                RemoveCell("H1_D" + n);
                RemoveCell("H2_D" + n + "_DAY"); RemoveCell("H2_D" + n + "_NIGHT");
                RemoveCell("D_D" + n + "_DAY"); RemoveCell("D_D" + n + "_NIGHT");
            }
            FitWidths(ndays);
            T_HEAD.EndInit(); T_ROW.EndInit();
            T_HEAD.WidthF = T_ROW.WidthF = this.PageWidth - this.Margins.Left - this.Margins.Right;
        }

        // 칸 폭 = 표 폭(1129) 안에서 실제 폭. 일자 칸(주·야 각각)은 최소 DAYMIN 을 먼저 잡고, 왼쪽 항목 칸이 넘치면 비율대로 줄임
        //   왼쪽 칸이 적으면 남는 폭은 일자 칸에 나눔
        private const float DAYMIN = 33F;
        private void FitWidths(int ndays)
        {
            float width = this.PageWidth - this.Margins.Left - this.Margins.Right;
            XRTableRow h1 = T_HEAD.Rows[0], h2 = T_HEAD.Rows[1], d = T_ROW.Rows[0];
            int nleft = h1.Cells.Count - ndays;   // 1줄 = 왼쪽 칸들 + 일자 칸(주·야 합친 것)

            // 넘치면 글자 칸(작업장·품목·공정·라인)만 줄이고 숫자 칸은 그대로. 글자 칸만으로 모자라면 전부 비율대로
            double text = 0, num = 0;
            for (int i = 0; i < nleft; i++)
            {
                if (IsText(h1.Cells[i].Name)) text += h1.Cells[i].Weight; else num += h1.Cells[i].Weight;
            }

            double avail = width - ndays * 2 * DAYMIN;
            double ft = 1.0, fn = 1.0;
            if (text + num > avail)
            {
                if (num < avail && text > 0) ft = (avail - num) / text;
                else { ft = fn = avail / (text + num); }
            }

            double[] lw = new double[nleft];
            double left = 0;
            for (int i = 0; i < nleft; i++)
            {
                lw[i] = h1.Cells[i].Weight * (IsText(h1.Cells[i].Name) ? ft : fn);
                left += lw[i];
            }
            double day = (width - left) / (ndays * 2);

            // 줄에 붙은 채로 Weight 를 바꾸면 옆 칸 폭이 같이 바뀌므로, 칸을 떼어 내고 바꾼 뒤 다시 붙임
            SetWeights(h1, lw, day * 2);
            SetWeights(h2, lw, day);
            SetWeights(d, lw, day);
        }

        private static bool IsText(string cellName)
        {
            string k = cellName.Substring(3);   // "H1_" 떼기
            return k == "LINENM" || k == "ITEMID" || k == "ITEMCD" || k == "ITEMNM" || k == "ITEMSPEC" || k == "PRCNM" || k == "EQMNM";
        }

        private static void SetWeights(XRTableRow row, double[] lw, double day)
        {
            XRTableCell[] cells = new XRTableCell[row.Cells.Count];
            for (int i = 0; i < cells.Length; i++) cells[i] = row.Cells[i];
            row.Cells.Clear();
            for (int i = 0; i < cells.Length; i++) cells[i].Weight = i < lw.Length ? lw[i] : day;
            row.Cells.AddRange(cells);
        }

        private void RemoveCell(string name)
        {
            XRTableCell c = FindControl(name, true) as XRTableCell;
            if (c != null) c.Row.Cells.Remove(c);
        }

        // 출력용 글자 표 (숫자는 천 단위 쉼표, 일자 0·빈칸은 빈칸, '계획정지' 같은 글자는 그대로). 주간합계 = 보이는 일자 숫자 합
        private static DataTable MakeRows(DataTable src, int ndays)
        {
            DataTable dt = new DataTable();
            foreach (string k in KEYS) dt.Columns.Add(k, typeof(string));
            dt.Columns.Add("SUM_PLAN", typeof(string));
            for (int n = 1; n <= NDAY; n++)
            {
                dt.Columns.Add("PLAN_" + n + "_DAY", typeof(string));
                dt.Columns.Add("PLAN_" + n + "_NIGHT", typeof(string));
            }

            foreach (DataRow r in src.Rows)
            {
                DataRow o = dt.NewRow();
                foreach (string k in KEYS)
                {
                    string v = Get(r, k);
                    if (k == "LINENM" || k == "ITEMID" || k == "ITEMCD" || k == "ITEMNM" || k == "ITEMSPEC" || k == "PRCNM" || k == "EQMNM")
                        o[k] = v;
                    else
                        o[k] = Num(v, Array.IndexOf(DEC1, k) >= 0 ? "#,##0.0" : "#,##0", false);
                }

                decimal sum = 0;
                for (int n = 1; n <= ndays; n++)
                {
                    foreach (string s in new[] { "_DAY", "_NIGHT" })
                    {
                        string v = Get(r, "PLAN_" + n + s);
                        decimal d;
                        if (decimal.TryParse(v, NumberStyles.Any, CultureInfo.InvariantCulture, out d)) sum += d;
                        o["PLAN_" + n + s] = Num(v, "#,##0", true);
                    }
                }
                o["SUM_PLAN"] = sum.ToString("#,##0");
                dt.Rows.Add(o);
            }
            return dt;
        }

        private static string Num(string v, string fmt, bool zeroBlank)
        {
            decimal d;
            if (!decimal.TryParse(v, NumberStyles.Any, CultureInfo.InvariantCulture, out d)) return v;   // 빈칸·'계획정지'
            if (zeroBlank && d == 0) return "";
            return d.ToString(fmt);
        }

        private static string Get(DataRow row, string col)
        {
            if (!row.Table.Columns.Contains(col) || row.IsNull(col)) return string.Empty;
            return row[col].ToString().Trim();
        }
    }
}
