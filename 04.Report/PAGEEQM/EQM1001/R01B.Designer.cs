namespace XtraRpt
{
    partial class R01B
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
            this.PageHeader = new DevExpress.XtraReports.UI.PageHeaderBand();
            this.Detail = new DevExpress.XtraReports.UI.DetailBand();
            // PageHeader Controls
            this.xrLabelTitle = new DevExpress.XtraReports.UI.XRLabel();
            // Detail Controls
            this.xrLabelPhotoL = new DevExpress.XtraReports.UI.XRLabel();
            this.xrLabelPhotoR = new DevExpress.XtraReports.UI.XRLabel();
            this.xrPictureBoxPhotoL = new DevExpress.XtraReports.UI.XRPictureBox();
            this.xrPictureBoxPhotoR = new DevExpress.XtraReports.UI.XRPictureBox();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // 
            // TopMargin
            // 
            this.TopMargin.Dpi = 100F;
            this.TopMargin.HeightF = 20F;
            this.TopMargin.Name = "TopMargin";
            this.TopMargin.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.TopMargin.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            // 
            // BottomMargin
            // 
            this.BottomMargin.Dpi = 100F;
            this.BottomMargin.HeightF = 20F;
            this.BottomMargin.Name = "BottomMargin";
            this.BottomMargin.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.BottomMargin.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            // 
            // PageHeader
            // 
            this.PageHeader.Controls.AddRange(new DevExpress.XtraReports.UI.XRControl[] {
            this.xrLabelTitle});
            this.PageHeader.Dpi = 100F;
            this.PageHeader.HeightF = 30F;
            this.PageHeader.Name = "PageHeader";
            // 
            // xrLabelTitle
            // 
            this.xrLabelTitle.Borders = ((DevExpress.XtraPrinting.BorderSide)((((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) 
            | DevExpress.XtraPrinting.BorderSide.Right) 
            | DevExpress.XtraPrinting.BorderSide.Bottom)));
            this.xrLabelTitle.Dpi = 100F;
            this.xrLabelTitle.Font = new System.Drawing.Font("맑은 고딕", 10.5F, System.Drawing.FontStyle.Bold);
            this.xrLabelTitle.LocationFloat = new DevExpress.Utils.PointFloat(0F, 0F);
            this.xrLabelTitle.Name = "xrLabelTitle";
            this.xrLabelTitle.Padding = new DevExpress.XtraPrinting.PaddingInfo(8, 4, 0, 0, 100F);
            this.xrLabelTitle.SizeF = new System.Drawing.SizeF(731F, 30F);
            this.xrLabelTitle.StylePriority.UseBorders = false;
            this.xrLabelTitle.StylePriority.UseFont = false;
            this.xrLabelTitle.StylePriority.UsePadding = false;
            this.xrLabelTitle.StylePriority.UseTextAlignment = false;
            this.xrLabelTitle.Text = "8. 첨부 사진";
            this.xrLabelTitle.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleLeft;
            // 
            // Detail
            // 
            this.Detail.Controls.AddRange(new DevExpress.XtraReports.UI.XRControl[] {
            this.xrLabelPhotoL,
            this.xrLabelPhotoR,
            this.xrPictureBoxPhotoL,
            this.xrPictureBoxPhotoR});
            this.Detail.Dpi = 100F;
            this.Detail.HeightF = 365F;
            this.Detail.KeepTogether = true;
            this.Detail.Name = "Detail";
            this.Detail.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.Detail.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            // 
            // xrLabelPhotoL
            // 
            this.xrLabelPhotoL.Borders = ((DevExpress.XtraPrinting.BorderSide)((((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) 
            | DevExpress.XtraPrinting.BorderSide.Right) 
            | DevExpress.XtraPrinting.BorderSide.Bottom)));
            this.xrLabelPhotoL.CanGrow = false;
            this.xrLabelPhotoL.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "TEXT_L")});
            this.xrLabelPhotoL.Dpi = 100F;
            this.xrLabelPhotoL.LocationFloat = new DevExpress.Utils.PointFloat(0F, 0F);
            this.xrLabelPhotoL.Multiline = true;
            this.xrLabelPhotoL.Name = "xrLabelPhotoL";
            this.xrLabelPhotoL.Padding = new DevExpress.XtraPrinting.PaddingInfo(10, 10, 6, 6, 100F);
            this.xrLabelPhotoL.SizeF = new System.Drawing.SizeF(365F, 365F);
            this.xrLabelPhotoL.StylePriority.UseBorders = false;
            this.xrLabelPhotoL.StylePriority.UsePadding = false;
            this.xrLabelPhotoL.StylePriority.UseTextAlignment = false;
            this.xrLabelPhotoL.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            // 
            // xrLabelPhotoR
            // 
            this.xrLabelPhotoR.Borders = ((DevExpress.XtraPrinting.BorderSide)((((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) 
            | DevExpress.XtraPrinting.BorderSide.Right) 
            | DevExpress.XtraPrinting.BorderSide.Bottom)));
            this.xrLabelPhotoR.CanGrow = false;
            this.xrLabelPhotoR.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "TEXT_R")});
            this.xrLabelPhotoR.Dpi = 100F;
            this.xrLabelPhotoR.LocationFloat = new DevExpress.Utils.PointFloat(365F, 0F);
            this.xrLabelPhotoR.Multiline = true;
            this.xrLabelPhotoR.Name = "xrLabelPhotoR";
            this.xrLabelPhotoR.Padding = new DevExpress.XtraPrinting.PaddingInfo(10, 10, 6, 6, 100F);
            this.xrLabelPhotoR.SizeF = new System.Drawing.SizeF(366F, 365F);
            this.xrLabelPhotoR.StylePriority.UseBorders = false;
            this.xrLabelPhotoR.StylePriority.UsePadding = false;
            this.xrLabelPhotoR.StylePriority.UseTextAlignment = false;
            this.xrLabelPhotoR.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            // 
            // xrPictureBoxPhotoL
            // 
            this.xrPictureBoxPhotoL.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Image", null, "IMAGE_L")});
            this.xrPictureBoxPhotoL.Dpi = 100F;
            this.xrPictureBoxPhotoL.LocationFloat = new DevExpress.Utils.PointFloat(6F, 6F);
            this.xrPictureBoxPhotoL.Name = "xrPictureBoxPhotoL";
            this.xrPictureBoxPhotoL.SizeF = new System.Drawing.SizeF(353F, 353F);
            this.xrPictureBoxPhotoL.Sizing = DevExpress.XtraPrinting.ImageSizeMode.ZoomImage;
            // 
            // xrPictureBoxPhotoR
            // 
            this.xrPictureBoxPhotoR.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Image", null, "IMAGE_R")});
            this.xrPictureBoxPhotoR.Dpi = 100F;
            this.xrPictureBoxPhotoR.LocationFloat = new DevExpress.Utils.PointFloat(371F, 6F);
            this.xrPictureBoxPhotoR.Name = "xrPictureBoxPhotoR";
            this.xrPictureBoxPhotoR.SizeF = new System.Drawing.SizeF(354F, 353F);
            this.xrPictureBoxPhotoR.Sizing = DevExpress.XtraPrinting.ImageSizeMode.ZoomImage;
            // 
            // R01B Report Properties
            // 
            this.Bands.AddRange(new DevExpress.XtraReports.UI.Band[] {
            this.TopMargin,
            this.BottomMargin,
            this.PageHeader,
            this.Detail});
            this.Dpi = 100F;
            this.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.Margins = new System.Drawing.Printing.Margins(48, 48, 20, 20);
            this.PageHeight = 1169;
            this.PageWidth = 827;
            this.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.Version = "16.1";
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }

        #endregion

        private DevExpress.XtraReports.UI.TopMarginBand TopMargin;
        private DevExpress.XtraReports.UI.BottomMarginBand BottomMargin;
        private DevExpress.XtraReports.UI.PageHeaderBand PageHeader;
        private DevExpress.XtraReports.UI.DetailBand Detail;

        private DevExpress.XtraReports.UI.XRLabel xrLabelTitle;

        private DevExpress.XtraReports.UI.XRLabel xrLabelPhotoL;
        private DevExpress.XtraReports.UI.XRLabel xrLabelPhotoR;
        private DevExpress.XtraReports.UI.XRPictureBox xrPictureBoxPhotoL;
        private DevExpress.XtraReports.UI.XRPictureBox xrPictureBoxPhotoR;
    }
}
