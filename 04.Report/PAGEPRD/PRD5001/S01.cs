// 2026-11-17 [자주검사 조회] 자주검사 체크시트 (가로 A4). PRD5001_S01 에서 체크한 작업(작업조) 동안 한 자주검사
// 매개변수: PRDWORKKEYS = 작업키 (쉼표 구분, 여러 개면 작업마다 체크시트를 한 PDF 에 이어 붙인다)
// 2026-11-17 검사항목 칸에 세부항목(STDPART)을 '검사항목_세부항목' 으로 붙임, 여러 작업 출력 (사용자 요청)
// 양식은 S01.Designer.cs (받은자료 생산팀 "자주검사(MES-Sample)검토" 시트). 여기서는 C_ 칸에 이름으로 값만 넣는다.
// 줄 = 검사항목 × 시료, 열 = 정시 24칸(06:00~05:00, 2026-12-08 전에는 실제 검사 회차 12칸). 한 장에 줄 24개
//   줄이 넘치면 다음 장에 이어서 찍는다.
// 프로시저 PRD5001_S01 LIST_TQM (화면 그리드와 같은 결과)
//   Tables[0] 머리 (TITLE, WORKDATE_TXT, DAYEMP, NIGHTEMP, ITEMNM, ITEMCD)
//   Tables[1] 검사 회차 (SEQNO, HHMM ...)
//   Tables[2] 검사항목 × 시료 줄 (PRCDETAILNM, STDNM, FEATURE, STDJUDGE, STDCYCLENM, STDMACHINENM, SAMPLENO, T01~T30, N01~N30)
//             항목 정보는 시료 1번 줄에만 있다. N = 'Y' 면 그 회차 그 항목 불합격 (빨간 글자)
// 2026-11-26 L/R 유무 항목은 시료마다 L·R 두 줄 (SAMPLENO '1 L' / '1 R'). 항목 시작은 ROWSEQ = 1 로 판단
using System;
using System.Collections.Generic;
using System.Data;
using System.Drawing;
using DevExpress.XtraReports.UI;
using ItsLibRpt;

namespace XtraRpt
{
    public partial class S01 : XtraReport
    {
        private const int PageRowCount = 24;    // 한 장의 검사항목 줄 수 (양식 고정)
        // 2026-12-08 시간 열: 검사 회차 12칸 → 정시 24칸 고정 (06:00 ~ 05:00, 글자는 디자이너에 있음)
        //            검사시각의 '시' 칸에 표시, 같은 시간대에 검사가 여러 번이면 가장 빠른 검사값 (그 항목 값이 있는 것 중)
        private const int TimeCount = 24;
        private const int FirstHour = 6;
        private const float RowHeight = 22F;

        // 시료 줄을 세로로 합쳐 한 번만 보여주는 항목 정보 칸 (공정은 같은 공정끼리 따로 합친다)
        private static readonly string[] ItemFields = { "STD", "FEAT", "SPEC", "CYCLE", "GAUGE" };
        private static readonly string[] ItemColumns = { "STDNM", "FEATURE", "STDJUDGE", "STDCYCLENM", "STDMACHINENM" };

        // 디자이너용 (빈 양식)
        public S01()
        {
            InitializeComponent();

            // 디자이너에서 칸을 새로 추가해도 출력 때 칸 크기가 바뀌지 않게 잠근다
            foreach (XRLabel label in AllControls<XRLabel>())
            {
                label.CanGrow = false;
                label.CanShrink = false;
            }

            LoadLogo();
        }

        public S01(Dictionary<string, string> param) : this()
        {
            // 매개변수가 없으면 빈 양식만 출력 (레이아웃 확인용)
            if (param == null || !param.ContainsKey("PRDWORKKEYS") || param["PRDWORKKEYS"] == "")
            {
                return;
            }

            // 작업(작업조) 여러 개면 작업마다 체크시트를 만들어 한 PDF 에 이어 붙인다
            string[] keys = param["PRDWORKKEYS"].Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);
            bool first = true;
            foreach (string key in keys)
            {
                AddWork(GET_DATA(key), ref first);
            }
        }

        private DataSet GET_DATA(string prdWorkKey)
        {
            ItsMaria maria = new ItsMaria("PRD5001_S01", "LIST_TQM");
            maria.AddParam("PRDWORKKEY", prdWorkKey);
            DataSet ds = maria.CallProc();
            if (maria.IsError)
            {
                throw new InvalidOperationException(maria.ErrMessage);
            }

            if (ds == null || ds.Tables.Count < 3 || ds.Tables[0].Rows.Count == 0)
            {
                throw new InvalidOperationException("출력할 자주검사 데이터가 없습니다. 작업키: " + prdWorkKey);
            }

            return ds;
        }

        /// 작업 하나의 체크시트 장들을 만든다. 맨 첫 장은 이 리포트에, 나머지는 따로 만들어 이어 붙인다 (TQM1002 R01 과 같은 방식)
        private void AddWork(DataSet ds, ref bool first)
        {
            DataRow head = ds.Tables[0].Rows[0];
            DataTable seq = ds.Tables[1];

            // 줄을 장으로 나눈다. 한 검사항목의 시료 줄은 가능하면 한 장에 모은다
            List<List<DataRow>> rowPages = new List<List<DataRow>>();
            List<DataRow> page = new List<DataRow>();
            List<DataRow> item = new List<DataRow>();
            foreach (DataRow r in ds.Tables[2].Rows)
            {
                if (IsItemStart(r) && item.Count > 0)
                {
                    AddItem(rowPages, ref page, item);
                    item = new List<DataRow>();
                }
                item.Add(r);
            }
            if (item.Count > 0)
            {
                AddItem(rowPages, ref page, item);
            }
            if (page.Count > 0 || rowPages.Count == 0)
            {
                rowPages.Add(page);
            }

            // 2026-12-08 시간 열이 정시 24칸 고정이라 회차가 넘쳐 옆 장으로 가는 일은 없다
            List<int>[] slotSeq = HourSlots(seq);
            int total = rowPages.Count;

            // 쪽 번호는 작업마다 1 부터
            int pageNo = 0;
            for (int p = 0; p < rowPages.Count; p++)
            {
                pageNo++;
                if (first)
                {
                    FillPage(head, slotSeq, rowPages[p], pageNo, total);
                    this.CreateDocument();
                    first = false;
                    continue;
                }

                S01 next = new S01();
                next.FillPage(head, slotSeq, rowPages[p], pageNo, total);
                next.CreateDocument();
                this.Pages.AddRange(next.Pages);
            }
        }

        /// 2026-12-08 시간 칸(0 = 06시 … 23 = 05시)마다 그 시간대 검사 회차(SEQNO)를 검사시각 빠른 순으로
        private static List<int>[] HourSlots(DataTable seq)
        {
            List<int>[] slots = new List<int>[TimeCount];
            for (int k = 0; k < TimeCount; k++)
            {
                slots[k] = new List<int>();
            }

            DataView view = new DataView(seq);
            if (seq.Columns.Contains("FIXTIME"))
            {
                view.Sort = "FIXTIME";
            }
            foreach (DataRowView v in view)
            {
                int hour, seqNo;
                string hhmm = Value(v.Row, "HHMM");
                if (hhmm.Length < 2 || !int.TryParse(hhmm.Substring(0, 2), out hour) || !int.TryParse(Value(v.Row, "SEQNO"), out seqNo))
                {
                    continue;
                }
                slots[(hour - FirstHour + 24) % 24].Add(seqNo);
            }
            return slots;
        }

        /// 검사항목 하나(시료 줄 묶음)를 장에 넣는다. 남은 줄이 모자라면 다음 장에서 시작
        private static void AddItem(List<List<DataRow>> rowPages, ref List<DataRow> page, List<DataRow> item)
        {
            // 검사항목(세부항목 포함)·검사규격이 여러 줄이면 (예: 6 X 6 MAX / 5 X 5 MIN) 줄 수만큼 빈 줄(null)을 붙여 칸을 키운다
            int lines = Math.Max(StdText(item[0]).Split('\n').Length, Value(item[0], "STDJUDGE").Replace("\r\n", "\n").Split('\n').Length);
            while (item.Count < lines)
            {
                item.Add(null);
            }

            if (page.Count > 0 && page.Count + item.Count > PageRowCount)
            {
                rowPages.Add(page);
                page = new List<DataRow>();
            }
            foreach (DataRow r in item)
            {
                if (page.Count == PageRowCount)   // 시료 줄이 한 장보다 많은 항목
                {
                    rowPages.Add(page);
                    page = new List<DataRow>();
                }
                page.Add(r);
            }
        }

        private void FillPage(DataRow head, List<int>[] slotSeq, List<DataRow> rows, int pageNo, int pageTotal)
        {
            foreach (string field in new string[] { "TITLE", "WORKDATE_TXT", "DAYEMP", "NIGHTEMP", "ITEMNM", "ITEMCD" })
            {
                SetCell("C_" + field, Value(head, field));
            }
            SetCell("C_PAGE", pageTotal > 1 ? pageNo + " / " + pageTotal : "");

            // 2026-12-08 시간 열 제목은 디자이너에 고정 (06:00 ~ 05:00)

            // 줄마다 시료번호·회차 값
            string[] itemPrc = new string[rows.Count];   // 줄이 속한 검사항목의 공정
            for (int i = 0; i < rows.Count; i++)
            {
                DataRow r = rows[i];
                string row = "C_R" + (i + 1).ToString("00") + "_";
                bool itemStart = i == 0 || IsItemStart(r);

                itemPrc[i] = itemStart ? Value(r, "PRCDETAILNM") : itemPrc[i - 1];
                SetCell(row + "NO", Value(r, "SAMPLENO"));

                // 2026-12-08 시간 칸마다 그 시간대의 가장 빠른 검사값 (그 줄에 값이 있는 회차 중)
                for (int k = 1; k <= TimeCount; k++)
                {
                    XRLabel cell = FindControl(row + "T" + k.ToString("00"), true) as XRLabel;
                    if (cell == null)
                    {
                        continue;
                    }
                    cell.Text = "";
                    cell.ForeColor = Color.Black;
                    foreach (int seqNo in slotSeq[k - 1])
                    {
                        string s = seqNo.ToString("00");
                        if (Value(r, "T" + s).Trim() == "")
                        {
                            continue;
                        }
                        cell.Text = Value(r, "T" + s);
                        cell.ForeColor = Value(r, "N" + s) == "Y" ? Color.Red : Color.Black;
                        break;
                    }
                    FitText(cell);   // 2026-12-08 칸보다 긴 값은 2줄 → 글자 축소
                }

                // 항목 정보는 그 항목의 첫 줄 칸을 시료 줄 수만큼 늘리고, 아래 칸은 숨긴다
                if (!itemStart)
                {
                    continue;
                }
                int span = 1;
                while (i + span < rows.Count && !IsItemStart(rows[i + span]))
                {
                    span++;
                }
                for (int f = 0; f < ItemFields.Length; f++)
                {
                    MergeCells(i, span, ItemFields[f], ItemFields[f] == "STD" ? StdText(r) : Value(r, ItemColumns[f]));
                }
            }

            // 공정은 같은 공정이 이어지는 검사항목끼리 합친다 (양식의 OP10, OP20 처럼)
            for (int i = 0; i < rows.Count;)
            {
                int span = 1;
                while (i + span < rows.Count && itemPrc[i + span] == itemPrc[i])
                {
                    span++;
                }
                MergeCells(i, span, "PRC", itemPrc[i]);
                i += span;
            }
        }

        /// rowIndex 줄의 field 칸을 span 줄 높이로 늘려 text 를 넣고, 그 아래 같은 칸은 숨긴다
        private void MergeCells(int rowIndex, int span, string field, string text)
        {
            XRLabel first = FindControl("C_R" + (rowIndex + 1).ToString("00") + "_" + field, true) as XRLabel;
            if (first == null)
            {
                return;
            }
            first.Text = text;
            first.HeightF = RowHeight * span;
            first.WordWrap = true;
            FitText(first);   // 2026-12-08 칸보다 긴 글은 줄바꿈 → 글자 축소

            for (int j = 1; j < span; j++)
            {
                XRLabel below = FindControl("C_R" + (rowIndex + j + 1).ToString("00") + "_" + field, true) as XRLabel;
                if (below != null)
                {
                    below.Visible = false;
                }
            }
        }

        // 2026-12-08 칸보다 긴 글 처리: 원래 글자 크기에서 한 줄로 안 들어가면 줄을 나눠 보고(칸 높이만큼),
        //            그래도 안 들어가면 0.5pt 씩 줄인다 (최소 MinFontSize). 짧은 글은 그대로
        //            단어 사이가 없는 긴 글(예: 내경_Ø81.973±0.011)도 나뉘게 줄바꿈은 여기서 직접 넣는다 ('_'·공백 뒤를 먼저)
        private const float MinFontSize = 4.5F;
        private static readonly Graphics Measure = Graphics.FromImage(new Bitmap(1, 1));

        private static void FitText(XRLabel label)
        {
            string text = label.Text.Replace("\r\n", "\n").Trim();
            if (text == "")
            {
                return;
            }

            // 칸 안쪽 크기 (리포트 단위 1/100 인치 → 인치). 글자 폭은 GDI+ 와 PDF 가 조금 달라 여유를 둔다
            float width = (label.WidthF - label.Padding.Left - label.Padding.Right) / 100F * 0.92F;
            float height = (label.HeightF - label.Padding.Top - label.Padding.Bottom) / 100F;
            Measure.PageUnit = GraphicsUnit.Inch;

            // 1차: '_'·공백에서만 줄을 나누며 글자를 줄여 본다 (숫자 '81.9625' 가 두 줄로 쪼개지지 않게)
            // 2차: 최소 크기에서도 안 되면 글자 중간에서도 끊는다
            Font font = label.Font;
            for (int pass = 0; pass < 2; pass++)
            {
                for (float size = pass == 0 ? font.Size : MinFontSize; size >= MinFontSize - 0.01F; size -= 0.5F)
                {
                    Font f = new Font(font.FontFamily, size, font.Style);
                    List<string> lines = WrapLines(text, f, width, pass == 1);
                    if (lines != null && (lines.Count * f.GetHeight(Measure) <= height || pass == 1))
                    {
                        label.Font = f;
                        label.Multiline = true;
                        label.WordWrap = false;   // 줄은 직접 나눴으니 DevExpress 줄바꿈은 끔
                        label.Text = string.Join("\n", lines);
                        return;
                    }
                    f.Dispose();
                }
            }
        }

        /// width(인치) 안에 들어가게 글을 줄로 나눈다. 원래 있던 줄바꿈은 그대로 두고, '_'·공백 뒤에서 끊는다
        /// charBreak = false 면 '_'·공백 사이 한 덩어리가 width 보다 길 때 null (글자를 더 줄여 보라는 뜻)
        private static List<string> WrapLines(string text, Font font, float width, bool charBreak)
        {
            List<string> result = new List<string>();
            foreach (string para in text.Split('\n'))
            {
                string rest = para.Trim();
                while (rest != "")
                {
                    if (TextWidth(rest, font) <= width)
                    {
                        result.Add(rest);
                        break;
                    }
                    int fit = 1;
                    while (fit < rest.Length && TextWidth(rest.Substring(0, fit + 1), font) <= width)
                    {
                        fit++;
                    }
                    int cut = Math.Max(rest.LastIndexOf(' ', fit - 1), rest.LastIndexOf('_', fit - 1));
                    if (cut > 0 && cut < fit)
                    {
                        fit = cut + 1;   // 끊는 글자('_'·공백)는 앞 줄에 남김
                    }
                    else if (!charBreak)
                    {
                        return null;
                    }
                    result.Add(rest.Substring(0, fit).Trim());
                    rest = rest.Substring(fit).Trim();
                }
            }
            return result;
        }

        private static float TextWidth(string s, Font font)
        {
            return Measure.MeasureString(s, font, PointF.Empty, StringFormat.GenericTypographic).Width;
        }

        /// 검사항목의 첫 줄인지 (ROWSEQ = 1. 예전 프로시저처럼 ROWSEQ 가 없으면 SAMPLENO = 1). null(빈 줄)은 아님
        private static bool IsItemStart(DataRow row)
        {
            if (row == null)
            {
                return false;
            }
            return row.Table.Columns.Contains("ROWSEQ") ? Value(row, "ROWSEQ") == "1" : Value(row, "SAMPLENO") == "1";
        }

        /// 검사항목 칸 글자: 검사항목_세부항목 (세부항목이 없으면 검사항목만)
        private static string StdText(DataRow row)
        {
            string part = Value(row, "STDPART").Trim();
            return part == "" ? Value(row, "STDNM") : Value(row, "STDNM") + "_" + part;
        }

        private void LoadLogo()
        {
            string baseDir = AppDomain.CurrentDomain.BaseDirectory;
            string[] logoPaths = new string[]
            {
                System.IO.Path.Combine(baseDir, "..", "images", "menu", "logo.png"),
                System.IO.Path.Combine(baseDir, "..", "..", "01.Office", "images", "menu", "logo.png")
            };
            foreach (string lp in logoPaths)
            {
                if (System.IO.File.Exists(lp))
                {
                    try
                    {
                        picLogo.Image = Image.FromFile(lp);
                        break;
                    }
                    catch { }
                }
            }
        }

        /// 이름으로 칸을 찾아 값을 넣는다. 그 칸이 양식에 없으면 조용히 통과.
        private void SetCell(string name, string text)
        {
            XRLabel label = FindControl(name, true) as XRLabel;
            if (label == null)
            {
                return;
            }
            label.Text = text;
        }

        private static string Value(DataRow row, string columnName)
        {
            if (row == null || !row.Table.Columns.Contains(columnName) || row.IsNull(columnName))   // null = 검사규격 때문에 붙인 빈 줄
            {
                return string.Empty;
            }
            return row[columnName].ToString();
        }
    }
}
