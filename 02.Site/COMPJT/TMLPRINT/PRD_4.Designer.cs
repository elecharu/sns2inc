using DevExpress.XtraPrinting;
using DevExpress.XtraReports.UI;

namespace TMLPRINT
{
    partial class PRD_4
    {
        /// <summary>
        /// // 2026-12-04 잔량 공정이동표 양식 (A4 세로, 여백 50). 재고 LOT 1개당 1장
        /// 제목 "공 정 이 동 표 ( 잔 량 )", 머리 4줄(품번·HEAT NO / 품명·열처리 LOTNO / 규격·창고 / 발행자·발행일), LOT 바코드,
        /// LOT 표(LOTNO·단위·입고·출고·재고), "최근 20건 상세정보" 표(구분·상세·일자·입고·출고·재고·관련 품목·등록자, 최근 것이 위)
        /// 위쪽은 ReportHeader (PRD_4.cs 가 값을 넣음), 상세정보 줄은 Detail 에 데이터 바인딩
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
            this.ReportHeader = new ReportHeaderBand();
            this.Detail = new DetailBand();
            this.PageFooter = new PageFooterBand();
            this.BottomMargin = new BottomMarginBand();
            this.lbl_TITLE = new XRLabel();
            this.lbl_PRINT = new XRLabel();
            this.bar_LOTKEY = new XRBarCode();
            this.tbl_HEAD = new XRTable();
            this.tbl_LOT = new XRTable();
            this.tbl_DETAIL_HEAD = new XRTable();
            this.tbl_DETAIL = new XRTable();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_HEAD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_LOT)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_DETAIL_HEAD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_DETAIL)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            //
            // TopMargin
            //
            this.TopMargin.Controls.AddRange(new XRControl[] {
            this.lbl_TEST});
            this.TopMargin.HeightF = 50F;
            this.TopMargin.Name = "TopMargin";
            //
            // lbl_TEST (2026-12-16 병행가동 표시 "( 테 스 트 용 )", 제목 위 가운데. TestMark.On() 일 때만 보임 → PRD_4.cs)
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
            // ReportHeader (제목 ~ 상세정보 머리줄)
            //
            this.ReportHeader.Controls.AddRange(new XRControl[] {
            this.lbl_TITLE,
            this.tbl_HEAD,
            this.bar_LOTKEY,
            this.tbl_LOT,
            this.tbl_DETAIL_HEAD});
            this.ReportHeader.HeightF = 412F;
            this.ReportHeader.Name = "ReportHeader";
            //
            // lbl_TITLE
            //
            this.lbl_TITLE.Font = new System.Drawing.Font("맑은 고딕", 26F, System.Drawing.FontStyle.Bold);
            this.lbl_TITLE.LocationFloat = new DevExpress.Utils.PointFloat(0F, 5F);
            this.lbl_TITLE.Name = "lbl_TITLE";
            this.lbl_TITLE.SizeF = new System.Drawing.SizeF(727F, 55F);
            this.lbl_TITLE.Text = "공 정 이 동 표 ( 잔 량 )";
            this.lbl_TITLE.TextAlignment = TextAlignment.MiddleCenter;
            //
            // tbl_HEAD (4줄 x 4칸)
            //
            this.tbl_HEAD.Borders = BorderSide.All;
            this.tbl_HEAD.LocationFloat = new DevExpress.Utils.PointFloat(0F, 70F);
            this.tbl_HEAD.Name = "tbl_HEAD";
            this.tbl_HEAD.SizeF = new System.Drawing.SizeF(727F, 128F);
            this.tbl_HEAD.Rows.AddRange(new XRTableRow[] {
            MakeRow("tbl_HEAD_R1", MakeCell("H_ITEMCD", "품번", 100D, 11F, true), this.C_ITEMCD = MakeCell("C_ITEMCD", "", 260D, 11F, false),
                                   MakeCell("H_HEATNO", "HEAT NO", 140D, 11F, true), this.C_HEATNO = MakeCell("C_HEATNO", "", 227D, 11F, false)),
            MakeRow("tbl_HEAD_R2", MakeCell("H_ITEMNM", "품명", 100D, 11F, true), this.C_ITEMNM = MakeCell("C_ITEMNM", "", 260D, 11F, false),
                                   MakeCell("H_HEATLOTKEY", "열처리 LOTNO", 140D, 11F, true), this.C_HEATLOTKEY = MakeCell("C_HEATLOTKEY", "", 227D, 11F, false)),
            MakeRow("tbl_HEAD_R3", MakeCell("H_ITEMSPEC", "규격", 100D, 11F, true), this.C_ITEMSPEC = MakeCell("C_ITEMSPEC", "", 260D, 11F, false),
                                   MakeCell("H_WARENM", "창고", 140D, 11F, true), this.C_WARENM = MakeCell("C_WARENM", "", 227D, 11F, false)),
            MakeRow("tbl_HEAD_R4", MakeCell("H_PRINTEMPNM", "발행자", 100D, 11F, true), this.C_PRINTEMPNM = MakeCell("C_PRINTEMPNM", "", 260D, 11F, false),
                                   MakeCell("H_PRINTTIME", "발행일", 140D, 11F, true), this.C_PRINTTIME = MakeCell("C_PRINTTIME", "", 227D, 11F, false))});
            //
            // bar_LOTKEY (LOT 바코드)
            //
            this.bar_LOTKEY.AutoModule = true;
            this.bar_LOTKEY.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.bar_LOTKEY.LocationFloat = new DevExpress.Utils.PointFloat(213F, 205F);
            this.bar_LOTKEY.Name = "bar_LOTKEY";
            this.bar_LOTKEY.SizeF = new System.Drawing.SizeF(300F, 60F);
            this.bar_LOTKEY.Symbology = code128Generator1;
            this.bar_LOTKEY.TextAlignment = TextAlignment.BottomCenter;
            //
            // tbl_LOT (LOTNO · 단위 · 입고 · 출고 · 재고)
            //
            this.tbl_LOT.Borders = BorderSide.All;
            this.tbl_LOT.LocationFloat = new DevExpress.Utils.PointFloat(0F, 275F);
            this.tbl_LOT.Name = "tbl_LOT";
            this.tbl_LOT.SizeF = new System.Drawing.SizeF(727F, 64F);
            this.tbl_LOT.Rows.AddRange(new XRTableRow[] {
            MakeRow("tbl_LOT_R1", MakeCell("H_LOTKEY", "LOTNO", 270D, 11F, true), MakeCell("H_UNITNM", "단위", 70D, 11F, true),
                                  MakeCell("H_INQTY", "입고", 130D, 11F, true), MakeCell("H_OUTQTY", "출고", 130D, 11F, true), MakeCell("H_STOCKQTY", "재고", 127D, 11F, true)),
            MakeRow("tbl_LOT_R2", this.C_LOTKEY = MakeCell("C_LOTKEY", "", 270D, 12F, true), this.C_UNITNM = MakeCell("C_UNITNM", "", 70D, 12F, true),
                                  this.C_INQTY = MakeCell("C_INQTY", "", 130D, 12F, true), this.C_OUTQTY = MakeCell("C_OUTQTY", "", 130D, 12F, true), this.C_STOCKQTY = MakeCell("C_STOCKQTY", "", 127D, 12F, true))});
            //
            // tbl_DETAIL_HEAD (최근 20건 상세정보 제목줄 + 머리줄)
            //
            this.tbl_DETAIL_HEAD.Borders = BorderSide.All;
            this.tbl_DETAIL_HEAD.LocationFloat = new DevExpress.Utils.PointFloat(0F, 352F);
            this.tbl_DETAIL_HEAD.Name = "tbl_DETAIL_HEAD";
            this.tbl_DETAIL_HEAD.SizeF = new System.Drawing.SizeF(727F, 60F);
            XRTableCell titleCell = MakeCell("H_DETAILTITLE", "최근 20건 상세정보", 727D, 11F, true);
            this.tbl_DETAIL_HEAD.Rows.AddRange(new XRTableRow[] {
            MakeRow("tbl_DETAIL_HEAD_R1", titleCell),
            MakeRow("tbl_DETAIL_HEAD_R2", MakeCell("H_IOTPNM", "구분", 45D, 10F, true), MakeCell("H_DETAILNM", "상세", 115D, 10F, true),
                                          MakeCell("H_IODATE", "일자", 92D, 10F, true), MakeCell("H_DINQTY", "입고", 55D, 10F, true),
                                          MakeCell("H_DOUTQTY", "출고", 55D, 10F, true), MakeCell("H_BALQTY", "재고", 58D, 10F, true),
                                          MakeCell("H_RELNM", "관련 품목", 228D, 10F, true), MakeCell("H_EMPNM", "등록자", 74D, 10F, true))});
            //
            // Detail (최근 20건 상세정보 한 줄)
            //
            this.Detail.Controls.AddRange(new XRControl[] {
            this.tbl_DETAIL});
            this.Detail.HeightF = 28F;
            this.Detail.Name = "Detail";
            //
            // tbl_DETAIL
            //
            this.tbl_DETAIL.Borders = BorderSide.Left | BorderSide.Right | BorderSide.Bottom;
            this.tbl_DETAIL.LocationFloat = new DevExpress.Utils.PointFloat(0F, 0F);
            this.tbl_DETAIL.Name = "tbl_DETAIL";
            this.tbl_DETAIL.SizeF = new System.Drawing.SizeF(727F, 28F);
            this.tbl_DETAIL.Rows.AddRange(new XRTableRow[] {
            MakeRow("tbl_DETAIL_R1", MakeBound("D_IOTPNM", 45D, "IOTPNM", true), MakeBound("D_DETAILNM", 115D, "DETAILNM", true),
                                     MakeBound("D_IODATE", 92D, "IODATE", true), MakeBound("D_INQTY", 55D, "INQTY", true),
                                     MakeBound("D_OUTQTY", 55D, "OUTQTY", true), MakeBound("D_BALQTY", 58D, "BALQTY", true),
                                     MakeBound("D_RELNM", 228D, "RELNM", true), MakeBound("D_EMPNM", 74D, "EMPNM", true))});
            //
            // PageFooter (맨 아래 오른쪽 : 출력자 출력시각)
            //
            this.PageFooter.Controls.AddRange(new XRControl[] {
            this.lbl_PRINT});
            this.PageFooter.HeightF = 30F;
            this.PageFooter.Name = "PageFooter";
            //
            // lbl_PRINT
            //
            this.lbl_PRINT.Font = new System.Drawing.Font("맑은 고딕", 11F, System.Drawing.FontStyle.Bold);
            this.lbl_PRINT.LocationFloat = new DevExpress.Utils.PointFloat(327F, 0F);
            this.lbl_PRINT.Name = "lbl_PRINT";
            this.lbl_PRINT.SizeF = new System.Drawing.SizeF(400F, 25F);
            this.lbl_PRINT.TextAlignment = TextAlignment.MiddleRight;
            //
            // BottomMargin
            //
            this.BottomMargin.HeightF = 50F;
            this.BottomMargin.Name = "BottomMargin";
            //
            // PRD_4
            //
            this.Bands.AddRange(new Band[] {
            this.TopMargin,
            this.ReportHeader,
            this.Detail,
            this.PageFooter,
            this.BottomMargin});
            this.Font = new System.Drawing.Font("맑은 고딕", 11F);
            this.Margins = new System.Drawing.Printing.Margins(50, 50, 50, 50);
            this.PageHeight = 1169;
            this.PageWidth = 827;
            this.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.Version = "16.1";
            ((System.ComponentModel.ISupportInitialize)(this.tbl_HEAD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_LOT)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_DETAIL_HEAD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.tbl_DETAIL)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();
        }

        #endregion

        // 칸 하나 : 굵게, 머리칸·center 는 가운데, 그 밖의 값칸은 왼쪽
        private static XRTableCell MakeCell(string name, string text, double weight, float fontSize, bool center)
        {
            XRTableCell cell = new XRTableCell();
            cell.Name = name;
            cell.Text = text;
            cell.Weight = weight;
            cell.Font = new System.Drawing.Font("맑은 고딕", fontSize, System.Drawing.FontStyle.Bold);
            cell.Padding = new PaddingInfo(6, 6, 0, 0, 100F);
            cell.TextAlignment = center ? TextAlignment.MiddleCenter : TextAlignment.MiddleLeft;
            cell.StylePriority.UseFont = false;
            cell.StylePriority.UsePadding = false;
            cell.StylePriority.UseTextAlignment = false;
            return cell;
        }

        // 상세정보 줄 칸 : 10pt 굵게, 데이터 바인딩 (CanGrow 로 긴 글자는 줄바꿈)
        private static XRTableCell MakeBound(string name, double weight, string field, bool center)
        {
            XRTableCell cell = MakeCell(name, "", weight, 10F, center);
            cell.DataBindings.Add(new XRBinding("Text", null, field));
            cell.CanGrow = true;
            if (field == "RELNM") cell.Font = new System.Drawing.Font("맑은 고딕", 9F, System.Drawing.FontStyle.Bold);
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
        private ReportHeaderBand ReportHeader;
        private DetailBand Detail;
        private PageFooterBand PageFooter;
        private BottomMarginBand BottomMargin;
        private XRLabel lbl_TITLE;
        private XRLabel lbl_PRINT;
        private XRBarCode bar_LOTKEY;
        private XRTable tbl_HEAD;
        private XRTable tbl_LOT;
        private XRTable tbl_DETAIL_HEAD;
        private XRTable tbl_DETAIL;
        private XRTableCell C_ITEMCD;
        private XRTableCell C_HEATNO;
        private XRTableCell C_ITEMNM;
        private XRTableCell C_HEATLOTKEY;
        private XRTableCell C_ITEMSPEC;
        private XRTableCell C_WARENM;
        private XRTableCell C_PRINTEMPNM;
        private XRTableCell C_PRINTTIME;
        private XRTableCell C_LOTKEY;
        private XRTableCell C_UNITNM;
        private XRTableCell C_INQTY;
        private XRTableCell C_OUTQTY;
        private XRTableCell C_STOCKQTY;
    }
}
