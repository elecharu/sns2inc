using System;
using System.Collections.Generic;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.Drawing.Printing;
using System.IO;
using DevExpress.XtraPrinting;
using ITSLIB;
using Image = System.Drawing.Image;   // ITSLIB.Image 와 이름이 겹침

namespace TMLPRINT
{
    /// <summary>
    /// 2026-12-01 [생산실적등록] 소라벨을 A4 라벨지(99.2 x 138.6 mm 4칸)에 찍는다. TML2010_R01 공정이동표 발행 팝업의 라벨출력·라벨발행
    /// - 로트 하나 = 한 열(위·아래 2장). 오른쪽 열부터, 다음 로트는 왼쪽 열 → A4 한 장에 로트 2개
    /// - 라벨 양식은 그대로 PRD_2(MAGNA)·PRD_3(일반). 한 장씩 600dpi 그림으로 뽑아 90도 돌려 칸에 넣는다
    ///   (라벨 네모는 가로로 길고 A4 칸은 세로로 길어서)
    /// - 로트가 홀수면 마지막 장 왼쪽 열은 비운다 (사용자 지시)
    /// - 2026-12-02 라벨 위쪽이 (세운 A4 의) 오른쪽을 보게, A4 는 눕혀(가로) 출력하고 세운 A4 의 오른쪽이 위로 (사용자 지시)
    /// </summary>
    public static class PRD_A4
    {
        // 라벨을 돌리는 각도 (세운 A4 기준). -90 = 라벨 위쪽이 용지 왼쪽, 90 = 용지 오른쪽
        // 2026-12-02 사용자 지시: 라벨 위쪽이 오른쪽을 보도록 (-90 → 90)
        public static float ROTATE = 90f;

        // 2026-12-02 사용자 지시: A4 를 눕혀(가로) 출력, 세운 A4 의 오른쪽이 위로 가게
        //   칸 배치(2열×2행)는 세운 A4 기준 그대로 계산하고, 그린 판 전체를 왼쪽으로 90도 돌려 가로 용지에 올린다
        //   (세운 판 (x, y) → 가로 용지 (y, 210 - x) : 세운 판 오른쪽 끝(x = 210)이 가로 용지 맨 위)
        //   → 라벨(위쪽이 세운 판 오른쪽)은 가로 용지에서 위쪽이 위로 바로 선다
        public static bool LANDSCAPE = true;

        // A4 와 칸 크기 (mm). 4칸이 붙어 있고 용지 가운데에 있다고 본다 (좌우 여백 5.8, 위아래 9.9)
        private const float A4_W = 210f;
        private const float A4_H = 297f;
        private const float CELL_W = 99.2f;
        private const float CELL_H = 138.6f;
        private const float LEFT = (A4_W - CELL_W * 2) / 2;
        private const float TOP = (A4_H - CELL_H * 2) / 2;
        private const int EXPORT_DPI = 600;   // 라벨 그림 해상도

        // 칸 위치 미세 조정 (mm, + 는 오른쪽·아래). 실제 라벨지와 어긋나면 이 값으로 맞춘다
        //   세운 A4 기준 값이라 가로(LANDSCAPE) 출력에서는 OFFSET_Y + = 가로 용지 오른쪽, OFFSET_X + = 가로 용지 위
        // 2026-12-03 출력해 보니 라벨이 칸보다 왼쪽으로 약 2mm 치우침(왼쪽 여백 약 0.8, 오른쪽 약 4.7) → OFFSET_Y 0 → 2
        public static float OFFSET_X = 0f;
        public static float OFFSET_Y = 2.0f;

        /// <summary>
        /// lots: 열 하나에 들어갈 라벨 양식 (로트 하나를 발행매수만큼 넣으면 그만큼 열을 쓴다). 문서 하나로 한 번에 인쇄
        /// </summary>
        public static void PrintDirect(List<ItsReport> lots, string printerName)
        {
            if (lots == null || lots.Count == 0)
            {
                return;
            }

            PrintDocument doc = new PrintDocument();
            try
            {
                doc.PrinterSettings.PrinterName = printerName;
                if (!doc.PrinterSettings.IsValid)
                {
                    throw new Exception("프린터를 찾을 수 없습니다: " + printerName);
                }
                doc.DocumentName = "소라벨";
                doc.PrintController = new StandardPrintController();   // 인쇄 중 창을 띄우지 않음
                foreach (PaperSize size in doc.PrinterSettings.PaperSizes)
                {
                    if (size.Kind == PaperKind.A4)
                    {
                        doc.DefaultPageSettings.PaperSize = size;
                        break;
                    }
                }
                doc.DefaultPageSettings.Landscape = LANDSCAPE;   // 2026-12-02 가로
                doc.DefaultPageSettings.Margins = new Margins(0, 0, 0, 0);

                int pageCount = (lots.Count + 1) / 2;
                int page = 0;
                doc.PrintPage += delegate (object sender, PrintPageEventArgs e)
                {
                    // 그리는 원점은 프린터가 못 찍는 가장자리(HardMargin) 안쪽이므로 그만큼 되돌려 용지 모서리를 0,0 으로
                    e.Graphics.PageUnit = GraphicsUnit.Millimeter;
                    e.Graphics.TranslateTransform(-e.PageSettings.HardMarginX * 0.254f, -e.PageSettings.HardMarginY * 0.254f);
                    ToPortrait(e.Graphics);   // 2026-12-02 가로 용지면 세운 판 좌표로 (오른쪽이 위)

                    // 그림은 이 장에 들어갈 것만 그때 만들고 바로 버린다 (600dpi 라 한 장에 수십 MB)
                    Image right = ToImage(lots[page * 2]);
                    Image left = (page * 2 + 1 < lots.Count) ? ToImage(lots[page * 2 + 1]) : null;
                    try
                    {
                        DrawPage(e.Graphics, right, left);
                    }
                    finally
                    {
                        right.Dispose();
                        if (left != null) left.Dispose();
                    }

                    page++;
                    e.HasMorePages = page < pageCount;
                };
                doc.Print();
            }
            finally
            {
                doc.Dispose();
            }
        }

        /// <summary>
        /// 2026-12-02 가로(LANDSCAPE) 용지에서 이후 그리기를 세운 A4 좌표(210 x 297, 왼쪽 위 0,0)로 하게 바꾼다.
        /// 세운 판 (x, y) → 가로 용지 (y, 210 - x) : 세운 판의 오른쪽이 가로 용지의 위. 세로 용지면 아무것도 안 함
        /// </summary>
        public static void ToPortrait(Graphics g)
        {
            if (!LANDSCAPE) return;
            g.TranslateTransform(0f, A4_W);
            g.RotateTransform(-90f);
        }

        /// <summary>
        /// A4 한 장 그리기 (단위 mm, 세운 용지 왼쪽 위 = 0,0. 가로 출력이면 ToPortrait 를 먼저). right = 오른쪽 열 로트, left = 왼쪽 열 로트 (없으면 null = 비움)
        /// </summary>
        public static void DrawPage(Graphics g, Image right, Image left)
        {
            g.SmoothingMode = SmoothingMode.HighQuality;
            g.InterpolationMode = InterpolationMode.HighQualityBicubic;

            Image[] cols = new Image[] { right, left };
            for (int col = 0; col < 2; col++)
            {
                if (cols[col] == null) continue;

                float x = LEFT + OFFSET_X + (col == 0 ? CELL_W : 0);   // 오른쪽 열부터
                for (int row = 0; row < 2; row++)
                {
                    float y = TOP + OFFSET_Y + row * CELL_H;
                    DrawCell(g, cols[col], x, y);
                }
            }
        }

        // 라벨 네모를 돌려서 세로 칸(99.2 x 138.6) 가운데에 실제 크기로 (MAGNA 132.8 x 79.4, 일반 122.0 x 82.8)
        // 그림 내보내기는 양식 여백을 빼고 네모만 주므로 칸에 늘려 채우지 않는다
        private static void DrawCell(Graphics g, Image img, float x, float y)
        {
            float w = img.Width * 25.4f / EXPORT_DPI;
            float h = img.Height * 25.4f / EXPORT_DPI;

            GraphicsState state = g.Save();
            g.TranslateTransform(x + CELL_W / 2, y + CELL_H / 2);
            g.RotateTransform(ROTATE);
            g.DrawImage(img, new RectangleF(-w / 2, -h / 2, w, h));
            g.Restore(state);
        }

        // 라벨 양식 한 장 → 600dpi 그림 (바코드가 흐려지지 않게)
        // EMF(벡터)는 PC 화면 배율에 따라 크기가 달라져 칸보다 작게 찍혀서 쓰지 않는다 (2026-12-01 확인)
        private static Image ToImage(ItsReport report)
        {
            report.ShowPrintMarginsWarning = false;
            report.ShowPrintStatusDialog = false;
            report.CreateDocument();

            ImageExportOptions opt = new ImageExportOptions(ImageFormat.Png);
            opt.ExportMode = ImageExportMode.SingleFile;
            opt.Resolution = EXPORT_DPI;
            opt.PageBorderWidth = 0;    // 기본값 1 이면 테두리 선이 생김

            using (MemoryStream ms = new MemoryStream())
            {
                report.ExportToImage(ms, opt);
                ms.Position = 0;
                using (Image png = Image.FromStream(ms))
                {
                    return new Bitmap(png);   // 스트림과 떼어 놓는다
                }
            }
        }
    }
}
