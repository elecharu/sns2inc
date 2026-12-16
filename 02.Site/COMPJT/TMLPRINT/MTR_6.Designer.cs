using DevExpress.XtraPrinting;
using DevExpress.XtraReports.UI;

namespace TMLPRINT
{
    partial class MTR_6
    {
        /// <summary>
        /// // 2026-12-04 납품 공정이동표 양식 (A4 세로, 여백 50, 11pt 굵게). 납품 LOT 1개당 1장
        /// 제목 "공 정 이 동 표 ( 납 품 )", 머리 4줄(품번·HEAT NO / 품명·거래처 / 입고창고·납품일자 / 등록자·등록일), LOT 바코드, LOT 표(LOT NO·단위·납품수량·박스 내 수량), 맨 아래 출력자·출력시각
        /// 유상사급이면 제목 아래 "유상사급" 줄이 보이고 박스 내 수량 칸이 없다 (MTR_6.cs 에서 처리)
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Designer generated code

        private void InitializeComponent()
        {
            DevExpress.XtraPrinting.BarCode.Code128Generator code128Generator1 = new DevExpress.XtraPrinting.BarCode.Code128Generator();
            this.TopMargin = new TopMarginBand();
            this.lbl_TEST = new XRLabel();
            this.Detail = new DetailBand();
            this.BottomMargin = new BottomMarginBand();
            this.lbl_TITLE = new XRLabel();
            this.lbl_SUB = new XRLabel();
            this.lbl_PRINT = new XRLabel();
            this.bar_LOTKEY = new XRBarCode();
            this.tbl_HEAD = new XRTable();
            this.tbl_LOT = new XRTable();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_HEAD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_LOT)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            //
            // TopMargin
            //
            this.TopMargin.Controls.AddRange(new XRControl[] {
            this.lbl_TEST});
            this.TopMargin.HeightF = 50F;
            this.TopMargin.Name = "TopMargin";
            //
            // lbl_TEST (2026-12-16 신정수 병행가동 표시 "( 테 스 트 용 )", 제목 위 가운데, 장마다. TestMark.On() 일 때만 보임 → MTR_6.cs)
            //
            this.lbl_TEST.Font = new System.Drawing.Font("맑은 고딕", 20F, System.Drawing.FontStyle.Bold);
            this.lbl_TEST.ForeColor = System.Drawing.Color.Black;
            this.lbl_TEST.LocationFloat = new DevExpress.Utils.PointFloat(0F, 12F);
            this.lbl_TEST.Name = "lbl_TEST";
            this.lbl_TEST.SizeF = new System.Drawing.SizeF(727F, 38F);
            this.lbl_TEST.Text = "( 테 스 트 용 )";
            this.lbl_TEST.Borders = DevExpress.XtraPrinting.BorderSide.None;
            this.lbl_TEST.TextAlignment = TextAlignment.BottomCenter;
            this.lbl_TEST.Visible = false;
            //
            // Detail (LOT 1개 = 이동표 1장, LOT 마다 페이지 나눔)
            //
            this.Detail.Controls.AddRange(new XRControl[] {
            this.lbl_TITLE,
            this.lbl_SUB,
            this.tbl_HEAD,
            this.bar_LOTKEY,
            this.tbl_LOT,
            this.lbl_PRINT});
            this.Detail.HeightF = 1060F;
            this.Detail.Name = "Detail";
            this.Detail.PageBreak = PageBreak.AfterBandExceptLastEntry;
            //
            // lbl_TITLE
            //
            this.lbl_TITLE.Font = new System.Drawing.Font("맑은 고딕", 28F, System.Drawing.FontStyle.Bold);
            this.lbl_TITLE.LocationFloat = new DevExpress.Utils.PointFloat(0F, 15F);
            this.lbl_TITLE.Name = "lbl_TITLE";
            this.lbl_TITLE.SizeF = new System.Drawing.SizeF(727F, 60F);
            this.lbl_TITLE.Text = "공 정 이 동 표 ( 납 품 )";
            this.lbl_TITLE.TextAlignment = TextAlignment.MiddleCenter;
            //
            // lbl_SUB (유상사급일 때만 보임)
            //
            this.lbl_SUB.Font = new System.Drawing.Font("맑은 고딕", 20F, System.Drawing.FontStyle.Bold);
            this.lbl_SUB.LocationFloat = new DevExpress.Utils.PointFloat(0F, 75F);
            this.lbl_SUB.Name = "lbl_SUB";
            this.lbl_SUB.SizeF = new System.Drawing.SizeF(727F, 40F);
            this.lbl_SUB.Text = "유상사급";
            this.lbl_SUB.TextAlignment = TextAlignment.MiddleCenter;
            this.lbl_SUB.Visible = false;
            //
            // tbl_HEAD (4줄 x 4칸)
            //
            this.tbl_HEAD.Borders = BorderSide.All;
            this.tbl_HEAD.LocationFloat = new DevExpress.Utils.PointFloat(0F, 95F);
            this.tbl_HEAD.Name = "tbl_HEAD";
            this.tbl_HEAD.SizeF = new System.Drawing.SizeF(727F, 144F);
            this.tbl_HEAD.Rows.AddRange(new XRTableRow[] {
            MakeRow("tbl_HEAD_R1", MakeCell("H_ITEMCD", "품번", 100D, true, null), MakeCell("C_ITEMCD", "", 260D, false, "ITEMCD"),
                                   MakeCell("H_HEATNO", "HEAT NO", 140D, true, null), MakeCell("C_HEATNO", "", 227D, false, "HEATNO")),
            MakeRow("tbl_HEAD_R2", MakeCell("H_ITEMNM", "품명", 100D, true, null), MakeCell("C_ITEMNM", "", 260D, false, "ITEMNM"),
                                   MakeCell("H_CUSTNM", "거래처", 140D, true, null), MakeCell("C_CUSTNM", "", 227D, false, "CUSTNM")),
            MakeRow("tbl_HEAD_R3", MakeCell("H_WARENM", "입고창고", 100D, true, null), MakeCell("C_WARENM", "", 260D, false, "WARENM"),
                                   MakeCell("H_PRINTDATE", "납품일자", 140D, true, null), MakeCell("C_PRINTDATE", "", 227D, false, "PRINTDATE")),
            MakeRow("tbl_HEAD_R4", MakeCell("H_EMPNM", "등록자", 100D, true, null), MakeCell("C_EMPNM", "", 260D, false, "EMPNM"),
                                   MakeCell("H_REGTIME", "등록일", 140D, true, null), MakeCell("C_REGTIME", "", 227D, false, "REGTIME"))});
            //
            // bar_LOTKEY (LOT 바코드)
            //
            this.bar_LOTKEY.AutoModule = true;
            this.bar_LOTKEY.DataBindings.AddRange(new XRBinding[] {
            new XRBinding("Text", null, "LOTKEY")});
            this.bar_LOTKEY.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.bar_LOTKEY.LocationFloat = new DevExpress.Utils.PointFloat(213F, 254F);
            this.bar_LOTKEY.Name = "bar_LOTKEY";
            this.bar_LOTKEY.SizeF = new System.Drawing.SizeF(300F, 65F);
            this.bar_LOTKEY.Symbology = code128Generator1;
            this.bar_LOTKEY.TextAlignment = TextAlignment.BottomCenter;
            //
            // tbl_LOT (LOT NO · 단위 · 납품수량 · 박스 내 수량)
            //
            this.tbl_LOT.Borders = BorderSide.All;
            this.tbl_LOT.LocationFloat = new DevExpress.Utils.PointFloat(0F, 334F);
            this.tbl_LOT.Name = "tbl_LOT";
            this.tbl_LOT.SizeF = new System.Drawing.SizeF(727F, 80F);
            this.H_LOTKEY = MakeCell("H_LOTKEY", "LOT NO", 330D, true, null);
            this.H_UNITNM = MakeCell("H_UNITNM", "단위", 100D, true, null);
            this.H_QTY = MakeCell("H_QTY", "납품수량", 150D, true, null);
            this.H_BOXQTY = MakeCell("H_BOXQTY", "박스 내 수량", 147D, true, null);
            this.C_LOTKEY = MakeCell("C_LOTKEY", "", 330D, false, "LOTKEY");
            this.C_UNITNM = MakeCell("C_UNITNM", "", 100D, false, "UNITNM");
            this.C_QTY = MakeCell("C_QTY", "", 150D, false, "LOTQTY");
            this.C_BOXQTY = MakeCell("C_BOXQTY", "", 147D, false, "BOXQTY");
            this.tbl_LOT_R1 = MakeRow("tbl_LOT_R1", this.H_LOTKEY, this.H_UNITNM, this.H_QTY, this.H_BOXQTY);
            this.tbl_LOT_R2 = MakeRow("tbl_LOT_R2", this.C_LOTKEY, this.C_UNITNM, this.C_QTY, this.C_BOXQTY);
            this.tbl_LOT.Rows.AddRange(new XRTableRow[] {
            this.tbl_LOT_R1,
            this.tbl_LOT_R2});
            //
            // lbl_PRINT (맨 아래 오른쪽 : 출력자 출력시각)
            //
            this.lbl_PRINT.DataBindings.AddRange(new XRBinding[] {
            new XRBinding("Text", null, "PRINTLINE")});
            this.lbl_PRINT.Font = new System.Drawing.Font("맑은 고딕", 11F, System.Drawing.FontStyle.Bold);
            this.lbl_PRINT.LocationFloat = new DevExpress.Utils.PointFloat(327F, 1025F);
            this.lbl_PRINT.Name = "lbl_PRINT";
            this.lbl_PRINT.SizeF = new System.Drawing.SizeF(400F, 25F);
            this.lbl_PRINT.TextAlignment = TextAlignment.MiddleRight;
            //
            // BottomMargin
            //
            this.BottomMargin.HeightF = 50F;
            this.BottomMargin.Name = "BottomMargin";
            //
            // MTR_6
            //
            this.Bands.AddRange(new Band[] {
            this.TopMargin,
            this.Detail,
            this.BottomMargin});
            this.Font = new System.Drawing.Font("맑은 고딕", 11F);
            this.Margins = new System.Drawing.Printing.Margins(50, 50, 50, 50);
            this.PageHeight = 1169;
            this.PageWidth = 827;
            this.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.Version = "16.1";
            ((System.ComponentModel.ISupportInitialize)(this.tbl_HEAD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_LOT)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();
        }

        #endregion

        // 칸 하나 : 11pt 굵게, 머리칸은 가운데, 값칸은 왼쪽 (field 가 있으면 그 열 값)
        private static XRTableCell MakeCell(string name, string text, double weight, bool isHead, string field)
        {
            XRTableCell cell = new XRTableCell();
            cell.Name = name;
            cell.Text = text;
            cell.Weight = weight;
            cell.Font = new System.Drawing.Font("맑은 고딕", 11F, System.Drawing.FontStyle.Bold);
            cell.Padding = new PaddingInfo(8, 8, 0, 0, 100F);
            cell.TextAlignment = (isHead || name == "C_LOTKEY" || name == "C_UNITNM" || name == "C_QTY" || name == "C_BOXQTY") ? TextAlignment.MiddleCenter : TextAlignment.MiddleLeft;
            cell.StylePriority.UseFont = false;
            cell.StylePriority.UsePadding = false;
            cell.StylePriority.UseTextAlignment = false;
            if (field != null)
            {
                cell.DataBindings.Add(new XRBinding("Text", null, field));
            }
            return cell;
        }

        private static XRTableRow MakeRow(string name, params XRTableCell[] cells)
        {
            XRTableRow row = new XRTableRow();
            row.Name = name;
            row.Weight = 1D;
            row.Cells.AddRange(cells);
            return row;
        }

        private TopMarginBand TopMargin;
        private XRLabel lbl_TEST;
        private DetailBand Detail;
        private BottomMarginBand BottomMargin;
        private XRLabel lbl_TITLE;
        private XRLabel lbl_SUB;
        private XRLabel lbl_PRINT;
        private XRBarCode bar_LOTKEY;
        private XRTable tbl_HEAD;
        private XRTable tbl_LOT;
        private XRTableRow tbl_LOT_R1;
        private XRTableRow tbl_LOT_R2;
        private XRTableCell H_LOTKEY;
        private XRTableCell H_UNITNM;
        private XRTableCell H_QTY;
        private XRTableCell H_BOXQTY;
        private XRTableCell C_LOTKEY;
        private XRTableCell C_UNITNM;
        private XRTableCell C_QTY;
        private XRTableCell C_BOXQTY;
    }
}
