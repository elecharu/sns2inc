namespace XtraRpt
{
    partial class S0504
    {
        /// <summary>
        /// Required designer variable.
        /// </summary>
        private System.ComponentModel.IContainer components = null;

        /// <summary>
        /// Clean up any resources being used.
        /// </summary>
        /// <param name="disposing">true if managed resources should be disposed; otherwise, false.</param>
        protected override void Dispose(bool disposing)
        {
            if (disposing && (components != null))
            {
                components.Dispose();
            }
            base.Dispose(disposing);
        }

        #region Designer generated code

        /// <summary>
        /// Required method for Designer support - do not modify
        /// the contents of this method with the code editor.
        /// </summary>
        private void InitializeComponent()
        {
            this.components = new System.ComponentModel.Container();
            this.TopMargin = new DevExpress.XtraReports.UI.TopMarginBand();
            this.BottomMargin = new DevExpress.XtraReports.UI.BottomMarginBand();
            this.Detail = new DevExpress.XtraReports.UI.DetailBand();
            // Detail Controls
            this.lbl_TITLE = new DevExpress.XtraReports.UI.XRLabel();
            this.chart_TOP = new DevExpress.XtraReports.UI.XRChart();
            this.pic_TOP = new DevExpress.XtraReports.UI.XRPictureBox();
            this.chart_BOT = new DevExpress.XtraReports.UI.XRChart();
            this.pic_BOT = new DevExpress.XtraReports.UI.XRPictureBox();
            ((System.ComponentModel.ISupportInitialize)(this.chart_TOP)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.chart_BOT)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            //
            // TopMargin
            //
            this.TopMargin.Dpi = 100F;
            this.TopMargin.HeightF = 30F;
            this.TopMargin.Name = "TopMargin";
            this.TopMargin.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.TopMargin.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            //
            // BottomMargin
            //
            this.BottomMargin.Dpi = 100F;
            this.BottomMargin.HeightF = 30F;
            this.BottomMargin.Name = "BottomMargin";
            this.BottomMargin.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.BottomMargin.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            //
            // Detail
            //
            this.Detail.Controls.AddRange(new DevExpress.XtraReports.UI.XRControl[] {
            this.lbl_TITLE,
            this.chart_TOP,
            this.pic_TOP,
            this.chart_BOT,
            this.pic_BOT});
            this.Detail.Dpi = 100F;
            this.Detail.HeightF = 765F;
            this.Detail.Name = "Detail";
            this.Detail.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.Detail.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            //
            // lbl_TITLE
            //
            this.lbl_TITLE.Dpi = 100F;
            this.lbl_TITLE.Font = new System.Drawing.Font("맑은 고딕", 18F, System.Drawing.FontStyle.Bold);
            this.lbl_TITLE.LocationFloat = new DevExpress.Utils.PointFloat(0F, 0F);
            this.lbl_TITLE.Name = "lbl_TITLE";
            this.lbl_TITLE.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.lbl_TITLE.SizeF = new System.Drawing.SizeF(1109F, 36F);
            this.lbl_TITLE.StylePriority.UseFont = false;
            this.lbl_TITLE.Text = "■ 월별 라인 설비 고장율 현황";
            this.lbl_TITLE.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleLeft;
            //
            // chart_TOP
            //
            this.chart_TOP.BorderColor = System.Drawing.Color.Black;
            this.chart_TOP.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.chart_TOP.Dpi = 100F;
            this.chart_TOP.LocationFloat = new DevExpress.Utils.PointFloat(0F, 46F);
            this.chart_TOP.Name = "chart_TOP";
            this.chart_TOP.SizeF = new System.Drawing.SizeF(1109F, 355F);
            //
            // pic_TOP
            //
            this.pic_TOP.BorderColor = System.Drawing.Color.Black;
            this.pic_TOP.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.pic_TOP.Dpi = 100F;
            this.pic_TOP.LocationFloat = new DevExpress.Utils.PointFloat(0F, 46F);
            this.pic_TOP.Name = "pic_TOP";
            this.pic_TOP.SizeF = new System.Drawing.SizeF(1109F, 355F);
            this.pic_TOP.Sizing = DevExpress.XtraPrinting.ImageSizeMode.StretchImage;
            //
            // chart_BOT
            //
            this.chart_BOT.BorderColor = System.Drawing.Color.Black;
            this.chart_BOT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.chart_BOT.Dpi = 100F;
            this.chart_BOT.LocationFloat = new DevExpress.Utils.PointFloat(0F, 406F);
            this.chart_BOT.Name = "chart_BOT";
            this.chart_BOT.SizeF = new System.Drawing.SizeF(1109F, 355F);
            //
            // pic_BOT
            //
            this.pic_BOT.BorderColor = System.Drawing.Color.Black;
            this.pic_BOT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.pic_BOT.Dpi = 100F;
            this.pic_BOT.LocationFloat = new DevExpress.Utils.PointFloat(0F, 406F);
            this.pic_BOT.Name = "pic_BOT";
            this.pic_BOT.SizeF = new System.Drawing.SizeF(1109F, 355F);
            this.pic_BOT.Sizing = DevExpress.XtraPrinting.ImageSizeMode.StretchImage;
            //
            // S0504 Report Properties
            //
            this.Bands.AddRange(new DevExpress.XtraReports.UI.Band[] {
            this.TopMargin,
            this.BottomMargin,
            this.Detail});
            this.Dpi = 100F;
            this.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.Landscape = true;
            this.Margins = new System.Drawing.Printing.Margins(30, 30, 30, 30);
            this.PageHeight = 827;
            this.PageWidth = 1169;
            this.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.Version = "16.1";
            ((System.ComponentModel.ISupportInitialize)(this.chart_TOP)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.chart_BOT)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }

        #endregion

        private DevExpress.XtraReports.UI.TopMarginBand TopMargin;
        private DevExpress.XtraReports.UI.BottomMarginBand BottomMargin;
        private DevExpress.XtraReports.UI.DetailBand Detail;

        private DevExpress.XtraReports.UI.XRLabel lbl_TITLE;
        private DevExpress.XtraReports.UI.XRChart chart_TOP;
        private DevExpress.XtraReports.UI.XRPictureBox pic_TOP;
        private DevExpress.XtraReports.UI.XRChart chart_BOT;
        private DevExpress.XtraReports.UI.XRPictureBox pic_BOT;
    }
}
