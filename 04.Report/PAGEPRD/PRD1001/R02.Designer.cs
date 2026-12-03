namespace XtraRpt
{
    partial class R02
    {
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

        // 주간 생산계획 (생산관리팀 "주간 생산계획" 엑셀 첫 시트 양식, 연차·인원 줄 뺌). A4 가로
        // PageHeader = 제목·계획기간·작성일 + 머리글 2줄(장마다 반복), Detail = 줄
        // 머리글 1줄 H1_{컬럼}, 2줄 H2_{컬럼}, 줄 D_{컬럼}. 일자 n(1~31) = 조회시작일 + n-1 : H1_Dn (주/야 합친 칸), H2_Dn_DAY/NIGHT, D_Dn_DAY/NIGHT
        // 고르지 않은 항목·조회기간 밖 일자 칸은 R02.cs 에서 뺌 (모든 칸을 그려 두고 빼기만)
        private void InitializeComponent()
        {
            this.C_TITLE = new DevExpress.XtraReports.UI.XRLabel();
            this.C_PERIOD = new DevExpress.XtraReports.UI.XRLabel();
            this.C_WRITE = new DevExpress.XtraReports.UI.XRLabel();
            this.H1_LINENM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_LINENM = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_LINENM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_ITEMID = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_ITEMID = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_ITEMID = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_ITEMCD = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_ITEMCD = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_ITEMCD = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_ITEMNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_ITEMNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_ITEMNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_ITEMSPEC = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_ITEMSPEC = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_ITEMSPEC = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_PRCNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_PRCNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_PRCNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_EQMNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_EQMNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_EQMNM = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_CT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_CT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_CT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_EFFI = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_EFFI = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_EFFI = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_UPH = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_UPH = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_UPH = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_ONESQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_ONESQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_ONESQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_PLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_PLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_PLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_GOODQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_GOODQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_GOODQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_ADDSALQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_ADDSALQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_ADDSALQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_ADDPLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_ADDPLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_ADDPLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_LEFTPLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_LEFTPLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_LEFTPLANQTY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_SUM_PLAN = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_SUM_PLAN = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_SUM_PLAN = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D1 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D1_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D1_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D1_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D1_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D2 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D2_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D2_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D2_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D2_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D3 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D3_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D3_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D3_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D3_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D4 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D4_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D4_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D4_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D4_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D5 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D5_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D5_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D5_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D5_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D6 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D6_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D6_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D6_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D6_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D7 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D7_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D7_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D7_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D7_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D8 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D8_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D8_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D8_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D8_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D9 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D9_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D9_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D9_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D9_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D10 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D10_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D10_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D10_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D10_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D11 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D11_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D11_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D11_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D11_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D12 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D12_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D12_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D12_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D12_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D13 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D13_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D13_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D13_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D13_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D14 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D14_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D14_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D14_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D14_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D15 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D15_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D15_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D15_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D15_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D16 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D16_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D16_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D16_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D16_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D17 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D17_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D17_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D17_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D17_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D18 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D18_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D18_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D18_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D18_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D19 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D19_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D19_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D19_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D19_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D20 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D20_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D20_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D20_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D20_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D21 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D21_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D21_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D21_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D21_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D22 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D22_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D22_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D22_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D22_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D23 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D23_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D23_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D23_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D23_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D24 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D24_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D24_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D24_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D24_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D25 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D25_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D25_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D25_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D25_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D26 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D26_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D26_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D26_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D26_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D27 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D27_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D27_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D27_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D27_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D28 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D28_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D28_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D28_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D28_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D29 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D29_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D29_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D29_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D29_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D30 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D30_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D30_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D30_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D30_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.H1_D31 = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D31_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D31_DAY = new DevExpress.XtraReports.UI.XRTableCell();
            this.H2_D31_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.D_D31_NIGHT = new DevExpress.XtraReports.UI.XRTableCell();
            this.R_HEAD1 = new DevExpress.XtraReports.UI.XRTableRow();
            this.R_HEAD2 = new DevExpress.XtraReports.UI.XRTableRow();
            this.R_ROW = new DevExpress.XtraReports.UI.XRTableRow();
            this.T_HEAD = new DevExpress.XtraReports.UI.XRTable();
            this.T_ROW = new DevExpress.XtraReports.UI.XRTable();
            this.C_PAGE = new DevExpress.XtraReports.UI.XRPageInfo();
            this.TopMargin = new DevExpress.XtraReports.UI.TopMarginBand();
            this.BottomMargin = new DevExpress.XtraReports.UI.BottomMarginBand();
            this.PageHeader = new DevExpress.XtraReports.UI.PageHeaderBand();
            this.Detail = new DevExpress.XtraReports.UI.DetailBand();
            ((System.ComponentModel.ISupportInitialize)(this.T_HEAD)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this.T_ROW)).BeginInit();
            ((System.ComponentModel.ISupportInitialize)(this)).BeginInit();
            // C_TITLE
            this.C_TITLE.CanGrow = false;
            this.C_TITLE.Dpi = 100F;
            this.C_TITLE.Font = new System.Drawing.Font("맑은 고딕", 16F, System.Drawing.FontStyle.Bold);
            this.C_TITLE.LocationFloat = new DevExpress.Utils.PointFloat(0F, 0F);
            this.C_TITLE.Multiline = false;
            this.C_TITLE.Name = "C_TITLE";
            this.C_TITLE.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.C_TITLE.SizeF = new System.Drawing.SizeF(700F, 30F);
            this.C_TITLE.Text = "■ 주간 생산계획";
            this.C_TITLE.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleLeft;
            this.C_TITLE.WordWrap = false;
            // C_PERIOD
            this.C_PERIOD.CanGrow = false;
            this.C_PERIOD.Dpi = 100F;
            this.C_PERIOD.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.C_PERIOD.LocationFloat = new DevExpress.Utils.PointFloat(0F, 30F);
            this.C_PERIOD.Multiline = false;
            this.C_PERIOD.Name = "C_PERIOD";
            this.C_PERIOD.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.C_PERIOD.SizeF = new System.Drawing.SizeF(700F, 18F);
            this.C_PERIOD.Text = "계획기간:";
            this.C_PERIOD.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleLeft;
            this.C_PERIOD.WordWrap = false;
            // C_WRITE
            this.C_WRITE.CanGrow = false;
            this.C_WRITE.Dpi = 100F;
            this.C_WRITE.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.C_WRITE.LocationFloat = new DevExpress.Utils.PointFloat(829F, 30F);
            this.C_WRITE.Multiline = false;
            this.C_WRITE.Name = "C_WRITE";
            this.C_WRITE.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.C_WRITE.SizeF = new System.Drawing.SizeF(300F, 18F);
            this.C_WRITE.Text = "작성일:";
            this.C_WRITE.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.C_WRITE.WordWrap = false;
            // H1_LINENM
            this.H1_LINENM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_LINENM.StylePriority.UseBackColor = false;
            this.H1_LINENM.BorderColor = System.Drawing.Color.Black;
            this.H1_LINENM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_LINENM.BorderWidth = 0.5F;
            this.H1_LINENM.CanGrow = false;
            this.H1_LINENM.Dpi = 100F;
            this.H1_LINENM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_LINENM.Name = "H1_LINENM";
            this.H1_LINENM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_LINENM.Text = "작업장";
            this.H1_LINENM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_LINENM.Weight = 50D;
            this.H1_LINENM.WordWrap = false;
            // H2_LINENM
            this.H2_LINENM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_LINENM.StylePriority.UseBackColor = false;
            this.H2_LINENM.BorderColor = System.Drawing.Color.Black;
            this.H2_LINENM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_LINENM.BorderWidth = 0.5F;
            this.H2_LINENM.CanGrow = false;
            this.H2_LINENM.Dpi = 100F;
            this.H2_LINENM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_LINENM.Name = "H2_LINENM";
            this.H2_LINENM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_LINENM.Text = "";
            this.H2_LINENM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_LINENM.Weight = 50D;
            this.H2_LINENM.WordWrap = false;
            // D_LINENM
            this.D_LINENM.BorderColor = System.Drawing.Color.Black;
            this.D_LINENM.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_LINENM.BorderWidth = 0.5F;
            this.D_LINENM.CanGrow = false;
            this.D_LINENM.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "LINENM")});
            this.D_LINENM.Dpi = 100F;
            this.D_LINENM.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_LINENM.Name = "D_LINENM";
            this.D_LINENM.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_LINENM.Text = "";
            this.D_LINENM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.D_LINENM.Weight = 50D;
            this.D_LINENM.WordWrap = false;
            // H1_ITEMID
            this.H1_ITEMID.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_ITEMID.StylePriority.UseBackColor = false;
            this.H1_ITEMID.BorderColor = System.Drawing.Color.Black;
            this.H1_ITEMID.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_ITEMID.BorderWidth = 0.5F;
            this.H1_ITEMID.CanGrow = false;
            this.H1_ITEMID.Dpi = 100F;
            this.H1_ITEMID.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_ITEMID.Name = "H1_ITEMID";
            this.H1_ITEMID.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_ITEMID.Text = "품목ID";
            this.H1_ITEMID.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_ITEMID.Weight = 62D;
            this.H1_ITEMID.WordWrap = false;
            // H2_ITEMID
            this.H2_ITEMID.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_ITEMID.StylePriority.UseBackColor = false;
            this.H2_ITEMID.BorderColor = System.Drawing.Color.Black;
            this.H2_ITEMID.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_ITEMID.BorderWidth = 0.5F;
            this.H2_ITEMID.CanGrow = false;
            this.H2_ITEMID.Dpi = 100F;
            this.H2_ITEMID.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_ITEMID.Name = "H2_ITEMID";
            this.H2_ITEMID.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_ITEMID.Text = "";
            this.H2_ITEMID.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_ITEMID.Weight = 62D;
            this.H2_ITEMID.WordWrap = false;
            // D_ITEMID
            this.D_ITEMID.BorderColor = System.Drawing.Color.Black;
            this.D_ITEMID.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_ITEMID.BorderWidth = 0.5F;
            this.D_ITEMID.CanGrow = false;
            this.D_ITEMID.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "ITEMID")});
            this.D_ITEMID.Dpi = 100F;
            this.D_ITEMID.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_ITEMID.Name = "D_ITEMID";
            this.D_ITEMID.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_ITEMID.Text = "";
            this.D_ITEMID.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.D_ITEMID.Weight = 62D;
            this.D_ITEMID.WordWrap = false;
            // H1_ITEMCD
            this.H1_ITEMCD.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_ITEMCD.StylePriority.UseBackColor = false;
            this.H1_ITEMCD.BorderColor = System.Drawing.Color.Black;
            this.H1_ITEMCD.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_ITEMCD.BorderWidth = 0.5F;
            this.H1_ITEMCD.CanGrow = false;
            this.H1_ITEMCD.Dpi = 100F;
            this.H1_ITEMCD.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_ITEMCD.Name = "H1_ITEMCD";
            this.H1_ITEMCD.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_ITEMCD.Text = "품목코드";
            this.H1_ITEMCD.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_ITEMCD.Weight = 84D;
            this.H1_ITEMCD.WordWrap = false;
            // H2_ITEMCD
            this.H2_ITEMCD.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_ITEMCD.StylePriority.UseBackColor = false;
            this.H2_ITEMCD.BorderColor = System.Drawing.Color.Black;
            this.H2_ITEMCD.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_ITEMCD.BorderWidth = 0.5F;
            this.H2_ITEMCD.CanGrow = false;
            this.H2_ITEMCD.Dpi = 100F;
            this.H2_ITEMCD.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_ITEMCD.Name = "H2_ITEMCD";
            this.H2_ITEMCD.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_ITEMCD.Text = "";
            this.H2_ITEMCD.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_ITEMCD.Weight = 84D;
            this.H2_ITEMCD.WordWrap = false;
            // D_ITEMCD
            this.D_ITEMCD.BorderColor = System.Drawing.Color.Black;
            this.D_ITEMCD.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_ITEMCD.BorderWidth = 0.5F;
            this.D_ITEMCD.CanGrow = false;
            this.D_ITEMCD.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "ITEMCD")});
            this.D_ITEMCD.Dpi = 100F;
            this.D_ITEMCD.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_ITEMCD.Name = "D_ITEMCD";
            this.D_ITEMCD.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_ITEMCD.Text = "";
            this.D_ITEMCD.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleLeft;
            this.D_ITEMCD.Weight = 84D;
            this.D_ITEMCD.WordWrap = false;
            // H1_ITEMNM
            this.H1_ITEMNM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_ITEMNM.StylePriority.UseBackColor = false;
            this.H1_ITEMNM.BorderColor = System.Drawing.Color.Black;
            this.H1_ITEMNM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_ITEMNM.BorderWidth = 0.5F;
            this.H1_ITEMNM.CanGrow = false;
            this.H1_ITEMNM.Dpi = 100F;
            this.H1_ITEMNM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_ITEMNM.Name = "H1_ITEMNM";
            this.H1_ITEMNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_ITEMNM.Text = "품명";
            this.H1_ITEMNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_ITEMNM.Weight = 112D;
            this.H1_ITEMNM.WordWrap = false;
            // H2_ITEMNM
            this.H2_ITEMNM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_ITEMNM.StylePriority.UseBackColor = false;
            this.H2_ITEMNM.BorderColor = System.Drawing.Color.Black;
            this.H2_ITEMNM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_ITEMNM.BorderWidth = 0.5F;
            this.H2_ITEMNM.CanGrow = false;
            this.H2_ITEMNM.Dpi = 100F;
            this.H2_ITEMNM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_ITEMNM.Name = "H2_ITEMNM";
            this.H2_ITEMNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_ITEMNM.Text = "";
            this.H2_ITEMNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_ITEMNM.Weight = 112D;
            this.H2_ITEMNM.WordWrap = false;
            // D_ITEMNM
            this.D_ITEMNM.BorderColor = System.Drawing.Color.Black;
            this.D_ITEMNM.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_ITEMNM.BorderWidth = 0.5F;
            this.D_ITEMNM.CanGrow = false;
            this.D_ITEMNM.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "ITEMNM")});
            this.D_ITEMNM.Dpi = 100F;
            this.D_ITEMNM.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_ITEMNM.Name = "D_ITEMNM";
            this.D_ITEMNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_ITEMNM.Text = "";
            this.D_ITEMNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleLeft;
            this.D_ITEMNM.Weight = 112D;
            this.D_ITEMNM.WordWrap = false;
            // H1_ITEMSPEC
            this.H1_ITEMSPEC.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_ITEMSPEC.StylePriority.UseBackColor = false;
            this.H1_ITEMSPEC.BorderColor = System.Drawing.Color.Black;
            this.H1_ITEMSPEC.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_ITEMSPEC.BorderWidth = 0.5F;
            this.H1_ITEMSPEC.CanGrow = false;
            this.H1_ITEMSPEC.Dpi = 100F;
            this.H1_ITEMSPEC.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_ITEMSPEC.Name = "H1_ITEMSPEC";
            this.H1_ITEMSPEC.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_ITEMSPEC.Text = "규격";
            this.H1_ITEMSPEC.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_ITEMSPEC.Weight = 80D;
            this.H1_ITEMSPEC.WordWrap = false;
            // H2_ITEMSPEC
            this.H2_ITEMSPEC.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_ITEMSPEC.StylePriority.UseBackColor = false;
            this.H2_ITEMSPEC.BorderColor = System.Drawing.Color.Black;
            this.H2_ITEMSPEC.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_ITEMSPEC.BorderWidth = 0.5F;
            this.H2_ITEMSPEC.CanGrow = false;
            this.H2_ITEMSPEC.Dpi = 100F;
            this.H2_ITEMSPEC.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_ITEMSPEC.Name = "H2_ITEMSPEC";
            this.H2_ITEMSPEC.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_ITEMSPEC.Text = "";
            this.H2_ITEMSPEC.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_ITEMSPEC.Weight = 80D;
            this.H2_ITEMSPEC.WordWrap = false;
            // D_ITEMSPEC
            this.D_ITEMSPEC.BorderColor = System.Drawing.Color.Black;
            this.D_ITEMSPEC.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_ITEMSPEC.BorderWidth = 0.5F;
            this.D_ITEMSPEC.CanGrow = false;
            this.D_ITEMSPEC.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "ITEMSPEC")});
            this.D_ITEMSPEC.Dpi = 100F;
            this.D_ITEMSPEC.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_ITEMSPEC.Name = "D_ITEMSPEC";
            this.D_ITEMSPEC.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_ITEMSPEC.Text = "";
            this.D_ITEMSPEC.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleLeft;
            this.D_ITEMSPEC.Weight = 80D;
            this.D_ITEMSPEC.WordWrap = false;
            // H1_PRCNM
            this.H1_PRCNM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_PRCNM.StylePriority.UseBackColor = false;
            this.H1_PRCNM.BorderColor = System.Drawing.Color.Black;
            this.H1_PRCNM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_PRCNM.BorderWidth = 0.5F;
            this.H1_PRCNM.CanGrow = false;
            this.H1_PRCNM.Dpi = 100F;
            this.H1_PRCNM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_PRCNM.Name = "H1_PRCNM";
            this.H1_PRCNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_PRCNM.Text = "공정";
            this.H1_PRCNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_PRCNM.Weight = 46D;
            this.H1_PRCNM.WordWrap = false;
            // H2_PRCNM
            this.H2_PRCNM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_PRCNM.StylePriority.UseBackColor = false;
            this.H2_PRCNM.BorderColor = System.Drawing.Color.Black;
            this.H2_PRCNM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_PRCNM.BorderWidth = 0.5F;
            this.H2_PRCNM.CanGrow = false;
            this.H2_PRCNM.Dpi = 100F;
            this.H2_PRCNM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_PRCNM.Name = "H2_PRCNM";
            this.H2_PRCNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_PRCNM.Text = "";
            this.H2_PRCNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_PRCNM.Weight = 46D;
            this.H2_PRCNM.WordWrap = false;
            // D_PRCNM
            this.D_PRCNM.BorderColor = System.Drawing.Color.Black;
            this.D_PRCNM.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_PRCNM.BorderWidth = 0.5F;
            this.D_PRCNM.CanGrow = false;
            this.D_PRCNM.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PRCNM")});
            this.D_PRCNM.Dpi = 100F;
            this.D_PRCNM.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_PRCNM.Name = "D_PRCNM";
            this.D_PRCNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_PRCNM.Text = "";
            this.D_PRCNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.D_PRCNM.Weight = 46D;
            this.D_PRCNM.WordWrap = false;
            // H1_EQMNM
            this.H1_EQMNM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_EQMNM.StylePriority.UseBackColor = false;
            this.H1_EQMNM.BorderColor = System.Drawing.Color.Black;
            this.H1_EQMNM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_EQMNM.BorderWidth = 0.5F;
            this.H1_EQMNM.CanGrow = false;
            this.H1_EQMNM.Dpi = 100F;
            this.H1_EQMNM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_EQMNM.Name = "H1_EQMNM";
            this.H1_EQMNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_EQMNM.Text = "라인";
            this.H1_EQMNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_EQMNM.Weight = 56D;
            this.H1_EQMNM.WordWrap = false;
            // H2_EQMNM
            this.H2_EQMNM.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_EQMNM.StylePriority.UseBackColor = false;
            this.H2_EQMNM.BorderColor = System.Drawing.Color.Black;
            this.H2_EQMNM.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_EQMNM.BorderWidth = 0.5F;
            this.H2_EQMNM.CanGrow = false;
            this.H2_EQMNM.Dpi = 100F;
            this.H2_EQMNM.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_EQMNM.Name = "H2_EQMNM";
            this.H2_EQMNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_EQMNM.Text = "";
            this.H2_EQMNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_EQMNM.Weight = 56D;
            this.H2_EQMNM.WordWrap = false;
            // D_EQMNM
            this.D_EQMNM.BorderColor = System.Drawing.Color.Black;
            this.D_EQMNM.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_EQMNM.BorderWidth = 0.5F;
            this.D_EQMNM.CanGrow = false;
            this.D_EQMNM.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "EQMNM")});
            this.D_EQMNM.Dpi = 100F;
            this.D_EQMNM.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_EQMNM.Name = "D_EQMNM";
            this.D_EQMNM.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_EQMNM.Text = "";
            this.D_EQMNM.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.D_EQMNM.Weight = 56D;
            this.D_EQMNM.WordWrap = false;
            // H1_CT
            this.H1_CT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_CT.StylePriority.UseBackColor = false;
            this.H1_CT.BorderColor = System.Drawing.Color.Black;
            this.H1_CT.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_CT.BorderWidth = 0.5F;
            this.H1_CT.CanGrow = false;
            this.H1_CT.Dpi = 100F;
            this.H1_CT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_CT.Name = "H1_CT";
            this.H1_CT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_CT.Text = "CT";
            this.H1_CT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_CT.Weight = 26D;
            this.H1_CT.WordWrap = false;
            // H2_CT
            this.H2_CT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_CT.StylePriority.UseBackColor = false;
            this.H2_CT.BorderColor = System.Drawing.Color.Black;
            this.H2_CT.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_CT.BorderWidth = 0.5F;
            this.H2_CT.CanGrow = false;
            this.H2_CT.Dpi = 100F;
            this.H2_CT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_CT.Name = "H2_CT";
            this.H2_CT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_CT.Text = "";
            this.H2_CT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_CT.Weight = 26D;
            this.H2_CT.WordWrap = false;
            // D_CT
            this.D_CT.BorderColor = System.Drawing.Color.Black;
            this.D_CT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_CT.BorderWidth = 0.5F;
            this.D_CT.CanGrow = false;
            this.D_CT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "CT")});
            this.D_CT.Dpi = 100F;
            this.D_CT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_CT.Name = "D_CT";
            this.D_CT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_CT.Text = "";
            this.D_CT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_CT.Weight = 26D;
            this.D_CT.WordWrap = false;
            // H1_EFFI
            this.H1_EFFI.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_EFFI.StylePriority.UseBackColor = false;
            this.H1_EFFI.BorderColor = System.Drawing.Color.Black;
            this.H1_EFFI.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_EFFI.BorderWidth = 0.5F;
            this.H1_EFFI.CanGrow = false;
            this.H1_EFFI.Dpi = 100F;
            this.H1_EFFI.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_EFFI.Name = "H1_EFFI";
            this.H1_EFFI.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_EFFI.Text = "효율";
            this.H1_EFFI.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_EFFI.Weight = 26D;
            this.H1_EFFI.WordWrap = false;
            // H2_EFFI
            this.H2_EFFI.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_EFFI.StylePriority.UseBackColor = false;
            this.H2_EFFI.BorderColor = System.Drawing.Color.Black;
            this.H2_EFFI.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_EFFI.BorderWidth = 0.5F;
            this.H2_EFFI.CanGrow = false;
            this.H2_EFFI.Dpi = 100F;
            this.H2_EFFI.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_EFFI.Name = "H2_EFFI";
            this.H2_EFFI.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_EFFI.Text = "";
            this.H2_EFFI.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_EFFI.Weight = 26D;
            this.H2_EFFI.WordWrap = false;
            // D_EFFI
            this.D_EFFI.BorderColor = System.Drawing.Color.Black;
            this.D_EFFI.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_EFFI.BorderWidth = 0.5F;
            this.D_EFFI.CanGrow = false;
            this.D_EFFI.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "EFFI")});
            this.D_EFFI.Dpi = 100F;
            this.D_EFFI.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_EFFI.Name = "D_EFFI";
            this.D_EFFI.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_EFFI.Text = "";
            this.D_EFFI.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_EFFI.Weight = 26D;
            this.D_EFFI.WordWrap = false;
            // H1_UPH
            this.H1_UPH.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_UPH.StylePriority.UseBackColor = false;
            this.H1_UPH.BorderColor = System.Drawing.Color.Black;
            this.H1_UPH.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_UPH.BorderWidth = 0.5F;
            this.H1_UPH.CanGrow = false;
            this.H1_UPH.Dpi = 100F;
            this.H1_UPH.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_UPH.Name = "H1_UPH";
            this.H1_UPH.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_UPH.Text = "UPH";
            this.H1_UPH.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_UPH.Weight = 30D;
            this.H1_UPH.WordWrap = false;
            // H2_UPH
            this.H2_UPH.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_UPH.StylePriority.UseBackColor = false;
            this.H2_UPH.BorderColor = System.Drawing.Color.Black;
            this.H2_UPH.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_UPH.BorderWidth = 0.5F;
            this.H2_UPH.CanGrow = false;
            this.H2_UPH.Dpi = 100F;
            this.H2_UPH.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_UPH.Name = "H2_UPH";
            this.H2_UPH.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_UPH.Text = "";
            this.H2_UPH.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_UPH.Weight = 30D;
            this.H2_UPH.WordWrap = false;
            // D_UPH
            this.D_UPH.BorderColor = System.Drawing.Color.Black;
            this.D_UPH.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_UPH.BorderWidth = 0.5F;
            this.D_UPH.CanGrow = false;
            this.D_UPH.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "UPH")});
            this.D_UPH.Dpi = 100F;
            this.D_UPH.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_UPH.Name = "D_UPH";
            this.D_UPH.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_UPH.Text = "";
            this.D_UPH.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_UPH.Weight = 30D;
            this.D_UPH.WordWrap = false;
            // H1_ONESQTY
            this.H1_ONESQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_ONESQTY.StylePriority.UseBackColor = false;
            this.H1_ONESQTY.BorderColor = System.Drawing.Color.Black;
            this.H1_ONESQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_ONESQTY.BorderWidth = 0.5F;
            this.H1_ONESQTY.CanGrow = false;
            this.H1_ONESQTY.Dpi = 100F;
            this.H1_ONESQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_ONESQTY.Name = "H1_ONESQTY";
            this.H1_ONESQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_ONESQTY.Text = "1S";
            this.H1_ONESQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_ONESQTY.Weight = 34D;
            this.H1_ONESQTY.WordWrap = false;
            // H2_ONESQTY
            this.H2_ONESQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_ONESQTY.StylePriority.UseBackColor = false;
            this.H2_ONESQTY.BorderColor = System.Drawing.Color.Black;
            this.H2_ONESQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_ONESQTY.BorderWidth = 0.5F;
            this.H2_ONESQTY.CanGrow = false;
            this.H2_ONESQTY.Dpi = 100F;
            this.H2_ONESQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_ONESQTY.Name = "H2_ONESQTY";
            this.H2_ONESQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_ONESQTY.Text = "수량";
            this.H2_ONESQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_ONESQTY.Weight = 34D;
            this.H2_ONESQTY.WordWrap = false;
            // D_ONESQTY
            this.D_ONESQTY.BorderColor = System.Drawing.Color.Black;
            this.D_ONESQTY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_ONESQTY.BorderWidth = 0.5F;
            this.D_ONESQTY.CanGrow = false;
            this.D_ONESQTY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "ONESQTY")});
            this.D_ONESQTY.Dpi = 100F;
            this.D_ONESQTY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_ONESQTY.Name = "D_ONESQTY";
            this.D_ONESQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_ONESQTY.Text = "";
            this.D_ONESQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_ONESQTY.Weight = 34D;
            this.D_ONESQTY.WordWrap = false;
            // H1_PLANQTY
            this.H1_PLANQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_PLANQTY.StylePriority.UseBackColor = false;
            this.H1_PLANQTY.BorderColor = System.Drawing.Color.Black;
            this.H1_PLANQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_PLANQTY.BorderWidth = 0.5F;
            this.H1_PLANQTY.CanGrow = false;
            this.H1_PLANQTY.Dpi = 100F;
            this.H1_PLANQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_PLANQTY.Name = "H1_PLANQTY";
            this.H1_PLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_PLANQTY.Text = "월생산";
            this.H1_PLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_PLANQTY.Weight = 38D;
            this.H1_PLANQTY.WordWrap = false;
            // H2_PLANQTY
            this.H2_PLANQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_PLANQTY.StylePriority.UseBackColor = false;
            this.H2_PLANQTY.BorderColor = System.Drawing.Color.Black;
            this.H2_PLANQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_PLANQTY.BorderWidth = 0.5F;
            this.H2_PLANQTY.CanGrow = false;
            this.H2_PLANQTY.Dpi = 100F;
            this.H2_PLANQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_PLANQTY.Name = "H2_PLANQTY";
            this.H2_PLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_PLANQTY.Text = "계획수량";
            this.H2_PLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_PLANQTY.Weight = 38D;
            this.H2_PLANQTY.WordWrap = false;
            // D_PLANQTY
            this.D_PLANQTY.BorderColor = System.Drawing.Color.Black;
            this.D_PLANQTY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_PLANQTY.BorderWidth = 0.5F;
            this.D_PLANQTY.CanGrow = false;
            this.D_PLANQTY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLANQTY")});
            this.D_PLANQTY.Dpi = 100F;
            this.D_PLANQTY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_PLANQTY.Name = "D_PLANQTY";
            this.D_PLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_PLANQTY.Text = "";
            this.D_PLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_PLANQTY.Weight = 38D;
            this.D_PLANQTY.WordWrap = false;
            // H1_GOODQTY
            this.H1_GOODQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_GOODQTY.StylePriority.UseBackColor = false;
            this.H1_GOODQTY.BorderColor = System.Drawing.Color.Black;
            this.H1_GOODQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_GOODQTY.BorderWidth = 0.5F;
            this.H1_GOODQTY.CanGrow = false;
            this.H1_GOODQTY.Dpi = 100F;
            this.H1_GOODQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_GOODQTY.Name = "H1_GOODQTY";
            this.H1_GOODQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_GOODQTY.Text = "월생산";
            this.H1_GOODQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_GOODQTY.Weight = 38D;
            this.H1_GOODQTY.WordWrap = false;
            // H2_GOODQTY
            this.H2_GOODQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_GOODQTY.StylePriority.UseBackColor = false;
            this.H2_GOODQTY.BorderColor = System.Drawing.Color.Black;
            this.H2_GOODQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_GOODQTY.BorderWidth = 0.5F;
            this.H2_GOODQTY.CanGrow = false;
            this.H2_GOODQTY.Dpi = 100F;
            this.H2_GOODQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_GOODQTY.Name = "H2_GOODQTY";
            this.H2_GOODQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_GOODQTY.Text = "수량";
            this.H2_GOODQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_GOODQTY.Weight = 38D;
            this.H2_GOODQTY.WordWrap = false;
            // D_GOODQTY
            this.D_GOODQTY.BorderColor = System.Drawing.Color.Black;
            this.D_GOODQTY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_GOODQTY.BorderWidth = 0.5F;
            this.D_GOODQTY.CanGrow = false;
            this.D_GOODQTY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "GOODQTY")});
            this.D_GOODQTY.Dpi = 100F;
            this.D_GOODQTY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_GOODQTY.Name = "D_GOODQTY";
            this.D_GOODQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_GOODQTY.Text = "";
            this.D_GOODQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_GOODQTY.Weight = 38D;
            this.D_GOODQTY.WordWrap = false;
            // H1_ADDSALQTY
            this.H1_ADDSALQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_ADDSALQTY.StylePriority.UseBackColor = false;
            this.H1_ADDSALQTY.BorderColor = System.Drawing.Color.Black;
            this.H1_ADDSALQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_ADDSALQTY.BorderWidth = 0.5F;
            this.H1_ADDSALQTY.CanGrow = false;
            this.H1_ADDSALQTY.Dpi = 100F;
            this.H1_ADDSALQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_ADDSALQTY.Name = "H1_ADDSALQTY";
            this.H1_ADDSALQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_ADDSALQTY.Text = "추가";
            this.H1_ADDSALQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_ADDSALQTY.Weight = 34D;
            this.H1_ADDSALQTY.WordWrap = false;
            // H2_ADDSALQTY
            this.H2_ADDSALQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_ADDSALQTY.StylePriority.UseBackColor = false;
            this.H2_ADDSALQTY.BorderColor = System.Drawing.Color.Black;
            this.H2_ADDSALQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_ADDSALQTY.BorderWidth = 0.5F;
            this.H2_ADDSALQTY.CanGrow = false;
            this.H2_ADDSALQTY.Dpi = 100F;
            this.H2_ADDSALQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_ADDSALQTY.Name = "H2_ADDSALQTY";
            this.H2_ADDSALQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_ADDSALQTY.Text = "수주량";
            this.H2_ADDSALQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_ADDSALQTY.Weight = 34D;
            this.H2_ADDSALQTY.WordWrap = false;
            // D_ADDSALQTY
            this.D_ADDSALQTY.BorderColor = System.Drawing.Color.Black;
            this.D_ADDSALQTY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_ADDSALQTY.BorderWidth = 0.5F;
            this.D_ADDSALQTY.CanGrow = false;
            this.D_ADDSALQTY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "ADDSALQTY")});
            this.D_ADDSALQTY.Dpi = 100F;
            this.D_ADDSALQTY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_ADDSALQTY.Name = "D_ADDSALQTY";
            this.D_ADDSALQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_ADDSALQTY.Text = "";
            this.D_ADDSALQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_ADDSALQTY.Weight = 34D;
            this.D_ADDSALQTY.WordWrap = false;
            // H1_ADDPLANQTY
            this.H1_ADDPLANQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_ADDPLANQTY.StylePriority.UseBackColor = false;
            this.H1_ADDPLANQTY.BorderColor = System.Drawing.Color.Black;
            this.H1_ADDPLANQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_ADDPLANQTY.BorderWidth = 0.5F;
            this.H1_ADDPLANQTY.CanGrow = false;
            this.H1_ADDPLANQTY.Dpi = 100F;
            this.H1_ADDPLANQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_ADDPLANQTY.Name = "H1_ADDPLANQTY";
            this.H1_ADDPLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_ADDPLANQTY.Text = "추가생산";
            this.H1_ADDPLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_ADDPLANQTY.Weight = 38D;
            this.H1_ADDPLANQTY.WordWrap = false;
            // H2_ADDPLANQTY
            this.H2_ADDPLANQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_ADDPLANQTY.StylePriority.UseBackColor = false;
            this.H2_ADDPLANQTY.BorderColor = System.Drawing.Color.Black;
            this.H2_ADDPLANQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_ADDPLANQTY.BorderWidth = 0.5F;
            this.H2_ADDPLANQTY.CanGrow = false;
            this.H2_ADDPLANQTY.Dpi = 100F;
            this.H2_ADDPLANQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_ADDPLANQTY.Name = "H2_ADDPLANQTY";
            this.H2_ADDPLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_ADDPLANQTY.Text = "계획량";
            this.H2_ADDPLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_ADDPLANQTY.Weight = 38D;
            this.H2_ADDPLANQTY.WordWrap = false;
            // D_ADDPLANQTY
            this.D_ADDPLANQTY.BorderColor = System.Drawing.Color.Black;
            this.D_ADDPLANQTY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_ADDPLANQTY.BorderWidth = 0.5F;
            this.D_ADDPLANQTY.CanGrow = false;
            this.D_ADDPLANQTY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "ADDPLANQTY")});
            this.D_ADDPLANQTY.Dpi = 100F;
            this.D_ADDPLANQTY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_ADDPLANQTY.Name = "D_ADDPLANQTY";
            this.D_ADDPLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_ADDPLANQTY.Text = "";
            this.D_ADDPLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_ADDPLANQTY.Weight = 38D;
            this.D_ADDPLANQTY.WordWrap = false;
            // H1_LEFTPLANQTY
            this.H1_LEFTPLANQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_LEFTPLANQTY.StylePriority.UseBackColor = false;
            this.H1_LEFTPLANQTY.BorderColor = System.Drawing.Color.Black;
            this.H1_LEFTPLANQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_LEFTPLANQTY.BorderWidth = 0.5F;
            this.H1_LEFTPLANQTY.CanGrow = false;
            this.H1_LEFTPLANQTY.Dpi = 100F;
            this.H1_LEFTPLANQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_LEFTPLANQTY.Name = "H1_LEFTPLANQTY";
            this.H1_LEFTPLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_LEFTPLANQTY.Text = "월계획";
            this.H1_LEFTPLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_LEFTPLANQTY.Weight = 38D;
            this.H1_LEFTPLANQTY.WordWrap = false;
            // H2_LEFTPLANQTY
            this.H2_LEFTPLANQTY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_LEFTPLANQTY.StylePriority.UseBackColor = false;
            this.H2_LEFTPLANQTY.BorderColor = System.Drawing.Color.Black;
            this.H2_LEFTPLANQTY.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_LEFTPLANQTY.BorderWidth = 0.5F;
            this.H2_LEFTPLANQTY.CanGrow = false;
            this.H2_LEFTPLANQTY.Dpi = 100F;
            this.H2_LEFTPLANQTY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_LEFTPLANQTY.Name = "H2_LEFTPLANQTY";
            this.H2_LEFTPLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_LEFTPLANQTY.Text = "잔량";
            this.H2_LEFTPLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_LEFTPLANQTY.Weight = 38D;
            this.H2_LEFTPLANQTY.WordWrap = false;
            // D_LEFTPLANQTY
            this.D_LEFTPLANQTY.BorderColor = System.Drawing.Color.Black;
            this.D_LEFTPLANQTY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_LEFTPLANQTY.BorderWidth = 0.5F;
            this.D_LEFTPLANQTY.CanGrow = false;
            this.D_LEFTPLANQTY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "LEFTPLANQTY")});
            this.D_LEFTPLANQTY.Dpi = 100F;
            this.D_LEFTPLANQTY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_LEFTPLANQTY.Name = "D_LEFTPLANQTY";
            this.D_LEFTPLANQTY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_LEFTPLANQTY.Text = "";
            this.D_LEFTPLANQTY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_LEFTPLANQTY.Weight = 38D;
            this.D_LEFTPLANQTY.WordWrap = false;
            // H1_SUM_PLAN
            this.H1_SUM_PLAN.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_SUM_PLAN.StylePriority.UseBackColor = false;
            this.H1_SUM_PLAN.BorderColor = System.Drawing.Color.Black;
            this.H1_SUM_PLAN.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Top) | DevExpress.XtraPrinting.BorderSide.Right));
            this.H1_SUM_PLAN.BorderWidth = 0.5F;
            this.H1_SUM_PLAN.CanGrow = false;
            this.H1_SUM_PLAN.Dpi = 100F;
            this.H1_SUM_PLAN.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_SUM_PLAN.Name = "H1_SUM_PLAN";
            this.H1_SUM_PLAN.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_SUM_PLAN.Text = "주간";
            this.H1_SUM_PLAN.TextAlignment = DevExpress.XtraPrinting.TextAlignment.BottomCenter;
            this.H1_SUM_PLAN.Weight = 42D;
            this.H1_SUM_PLAN.WordWrap = false;
            // H2_SUM_PLAN
            this.H2_SUM_PLAN.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_SUM_PLAN.StylePriority.UseBackColor = false;
            this.H2_SUM_PLAN.BorderColor = System.Drawing.Color.Black;
            this.H2_SUM_PLAN.Borders = ((DevExpress.XtraPrinting.BorderSide)((DevExpress.XtraPrinting.BorderSide.Left | DevExpress.XtraPrinting.BorderSide.Right) | DevExpress.XtraPrinting.BorderSide.Bottom));
            this.H2_SUM_PLAN.BorderWidth = 0.5F;
            this.H2_SUM_PLAN.CanGrow = false;
            this.H2_SUM_PLAN.Dpi = 100F;
            this.H2_SUM_PLAN.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_SUM_PLAN.Name = "H2_SUM_PLAN";
            this.H2_SUM_PLAN.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_SUM_PLAN.Text = "합계";
            this.H2_SUM_PLAN.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopCenter;
            this.H2_SUM_PLAN.Weight = 42D;
            this.H2_SUM_PLAN.WordWrap = false;
            // D_SUM_PLAN
            this.D_SUM_PLAN.BorderColor = System.Drawing.Color.Black;
            this.D_SUM_PLAN.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_SUM_PLAN.BorderWidth = 0.5F;
            this.D_SUM_PLAN.CanGrow = false;
            this.D_SUM_PLAN.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "SUM_PLAN")});
            this.D_SUM_PLAN.Dpi = 100F;
            this.D_SUM_PLAN.Font = new System.Drawing.Font("맑은 고딕", 7F, System.Drawing.FontStyle.Bold);
            this.D_SUM_PLAN.Name = "D_SUM_PLAN";
            this.D_SUM_PLAN.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_SUM_PLAN.Text = "";
            this.D_SUM_PLAN.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_SUM_PLAN.Weight = 42D;
            this.D_SUM_PLAN.WordWrap = false;
            // H1_D1
            this.H1_D1.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D1.StylePriority.UseBackColor = false;
            this.H1_D1.BorderColor = System.Drawing.Color.Black;
            this.H1_D1.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D1.BorderWidth = 0.5F;
            this.H1_D1.CanGrow = false;
            this.H1_D1.Dpi = 100F;
            this.H1_D1.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D1.Name = "H1_D1";
            this.H1_D1.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D1.Text = "1일";
            this.H1_D1.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D1.Weight = 66D;
            this.H1_D1.WordWrap = false;
            // H2_D1_DAY
            this.H2_D1_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D1_DAY.StylePriority.UseBackColor = false;
            this.H2_D1_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D1_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D1_DAY.BorderWidth = 0.5F;
            this.H2_D1_DAY.CanGrow = false;
            this.H2_D1_DAY.Dpi = 100F;
            this.H2_D1_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D1_DAY.Name = "H2_D1_DAY";
            this.H2_D1_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D1_DAY.Text = "주";
            this.H2_D1_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D1_DAY.Weight = 33D;
            this.H2_D1_DAY.WordWrap = false;
            // D_D1_DAY
            this.D_D1_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D1_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D1_DAY.BorderWidth = 0.5F;
            this.D_D1_DAY.CanGrow = false;
            this.D_D1_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_1_DAY")});
            this.D_D1_DAY.Dpi = 100F;
            this.D_D1_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D1_DAY.Name = "D_D1_DAY";
            this.D_D1_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D1_DAY.Text = "";
            this.D_D1_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D1_DAY.Weight = 33D;
            this.D_D1_DAY.WordWrap = false;
            // H2_D1_NIGHT
            this.H2_D1_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D1_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D1_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D1_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D1_NIGHT.BorderWidth = 0.5F;
            this.H2_D1_NIGHT.CanGrow = false;
            this.H2_D1_NIGHT.Dpi = 100F;
            this.H2_D1_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D1_NIGHT.Name = "H2_D1_NIGHT";
            this.H2_D1_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D1_NIGHT.Text = "야";
            this.H2_D1_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D1_NIGHT.Weight = 33D;
            this.H2_D1_NIGHT.WordWrap = false;
            // D_D1_NIGHT
            this.D_D1_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D1_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D1_NIGHT.BorderWidth = 0.5F;
            this.D_D1_NIGHT.CanGrow = false;
            this.D_D1_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_1_NIGHT")});
            this.D_D1_NIGHT.Dpi = 100F;
            this.D_D1_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D1_NIGHT.Name = "D_D1_NIGHT";
            this.D_D1_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D1_NIGHT.Text = "";
            this.D_D1_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D1_NIGHT.Weight = 33D;
            this.D_D1_NIGHT.WordWrap = false;
            // H1_D2
            this.H1_D2.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D2.StylePriority.UseBackColor = false;
            this.H1_D2.BorderColor = System.Drawing.Color.Black;
            this.H1_D2.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D2.BorderWidth = 0.5F;
            this.H1_D2.CanGrow = false;
            this.H1_D2.Dpi = 100F;
            this.H1_D2.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D2.Name = "H1_D2";
            this.H1_D2.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D2.Text = "2일";
            this.H1_D2.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D2.Weight = 66D;
            this.H1_D2.WordWrap = false;
            // H2_D2_DAY
            this.H2_D2_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D2_DAY.StylePriority.UseBackColor = false;
            this.H2_D2_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D2_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D2_DAY.BorderWidth = 0.5F;
            this.H2_D2_DAY.CanGrow = false;
            this.H2_D2_DAY.Dpi = 100F;
            this.H2_D2_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D2_DAY.Name = "H2_D2_DAY";
            this.H2_D2_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D2_DAY.Text = "주";
            this.H2_D2_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D2_DAY.Weight = 33D;
            this.H2_D2_DAY.WordWrap = false;
            // D_D2_DAY
            this.D_D2_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D2_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D2_DAY.BorderWidth = 0.5F;
            this.D_D2_DAY.CanGrow = false;
            this.D_D2_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_2_DAY")});
            this.D_D2_DAY.Dpi = 100F;
            this.D_D2_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D2_DAY.Name = "D_D2_DAY";
            this.D_D2_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D2_DAY.Text = "";
            this.D_D2_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D2_DAY.Weight = 33D;
            this.D_D2_DAY.WordWrap = false;
            // H2_D2_NIGHT
            this.H2_D2_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D2_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D2_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D2_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D2_NIGHT.BorderWidth = 0.5F;
            this.H2_D2_NIGHT.CanGrow = false;
            this.H2_D2_NIGHT.Dpi = 100F;
            this.H2_D2_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D2_NIGHT.Name = "H2_D2_NIGHT";
            this.H2_D2_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D2_NIGHT.Text = "야";
            this.H2_D2_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D2_NIGHT.Weight = 33D;
            this.H2_D2_NIGHT.WordWrap = false;
            // D_D2_NIGHT
            this.D_D2_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D2_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D2_NIGHT.BorderWidth = 0.5F;
            this.D_D2_NIGHT.CanGrow = false;
            this.D_D2_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_2_NIGHT")});
            this.D_D2_NIGHT.Dpi = 100F;
            this.D_D2_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D2_NIGHT.Name = "D_D2_NIGHT";
            this.D_D2_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D2_NIGHT.Text = "";
            this.D_D2_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D2_NIGHT.Weight = 33D;
            this.D_D2_NIGHT.WordWrap = false;
            // H1_D3
            this.H1_D3.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D3.StylePriority.UseBackColor = false;
            this.H1_D3.BorderColor = System.Drawing.Color.Black;
            this.H1_D3.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D3.BorderWidth = 0.5F;
            this.H1_D3.CanGrow = false;
            this.H1_D3.Dpi = 100F;
            this.H1_D3.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D3.Name = "H1_D3";
            this.H1_D3.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D3.Text = "3일";
            this.H1_D3.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D3.Weight = 66D;
            this.H1_D3.WordWrap = false;
            // H2_D3_DAY
            this.H2_D3_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D3_DAY.StylePriority.UseBackColor = false;
            this.H2_D3_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D3_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D3_DAY.BorderWidth = 0.5F;
            this.H2_D3_DAY.CanGrow = false;
            this.H2_D3_DAY.Dpi = 100F;
            this.H2_D3_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D3_DAY.Name = "H2_D3_DAY";
            this.H2_D3_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D3_DAY.Text = "주";
            this.H2_D3_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D3_DAY.Weight = 33D;
            this.H2_D3_DAY.WordWrap = false;
            // D_D3_DAY
            this.D_D3_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D3_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D3_DAY.BorderWidth = 0.5F;
            this.D_D3_DAY.CanGrow = false;
            this.D_D3_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_3_DAY")});
            this.D_D3_DAY.Dpi = 100F;
            this.D_D3_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D3_DAY.Name = "D_D3_DAY";
            this.D_D3_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D3_DAY.Text = "";
            this.D_D3_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D3_DAY.Weight = 33D;
            this.D_D3_DAY.WordWrap = false;
            // H2_D3_NIGHT
            this.H2_D3_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D3_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D3_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D3_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D3_NIGHT.BorderWidth = 0.5F;
            this.H2_D3_NIGHT.CanGrow = false;
            this.H2_D3_NIGHT.Dpi = 100F;
            this.H2_D3_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D3_NIGHT.Name = "H2_D3_NIGHT";
            this.H2_D3_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D3_NIGHT.Text = "야";
            this.H2_D3_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D3_NIGHT.Weight = 33D;
            this.H2_D3_NIGHT.WordWrap = false;
            // D_D3_NIGHT
            this.D_D3_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D3_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D3_NIGHT.BorderWidth = 0.5F;
            this.D_D3_NIGHT.CanGrow = false;
            this.D_D3_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_3_NIGHT")});
            this.D_D3_NIGHT.Dpi = 100F;
            this.D_D3_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D3_NIGHT.Name = "D_D3_NIGHT";
            this.D_D3_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D3_NIGHT.Text = "";
            this.D_D3_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D3_NIGHT.Weight = 33D;
            this.D_D3_NIGHT.WordWrap = false;
            // H1_D4
            this.H1_D4.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D4.StylePriority.UseBackColor = false;
            this.H1_D4.BorderColor = System.Drawing.Color.Black;
            this.H1_D4.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D4.BorderWidth = 0.5F;
            this.H1_D4.CanGrow = false;
            this.H1_D4.Dpi = 100F;
            this.H1_D4.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D4.Name = "H1_D4";
            this.H1_D4.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D4.Text = "4일";
            this.H1_D4.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D4.Weight = 66D;
            this.H1_D4.WordWrap = false;
            // H2_D4_DAY
            this.H2_D4_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D4_DAY.StylePriority.UseBackColor = false;
            this.H2_D4_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D4_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D4_DAY.BorderWidth = 0.5F;
            this.H2_D4_DAY.CanGrow = false;
            this.H2_D4_DAY.Dpi = 100F;
            this.H2_D4_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D4_DAY.Name = "H2_D4_DAY";
            this.H2_D4_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D4_DAY.Text = "주";
            this.H2_D4_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D4_DAY.Weight = 33D;
            this.H2_D4_DAY.WordWrap = false;
            // D_D4_DAY
            this.D_D4_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D4_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D4_DAY.BorderWidth = 0.5F;
            this.D_D4_DAY.CanGrow = false;
            this.D_D4_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_4_DAY")});
            this.D_D4_DAY.Dpi = 100F;
            this.D_D4_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D4_DAY.Name = "D_D4_DAY";
            this.D_D4_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D4_DAY.Text = "";
            this.D_D4_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D4_DAY.Weight = 33D;
            this.D_D4_DAY.WordWrap = false;
            // H2_D4_NIGHT
            this.H2_D4_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D4_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D4_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D4_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D4_NIGHT.BorderWidth = 0.5F;
            this.H2_D4_NIGHT.CanGrow = false;
            this.H2_D4_NIGHT.Dpi = 100F;
            this.H2_D4_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D4_NIGHT.Name = "H2_D4_NIGHT";
            this.H2_D4_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D4_NIGHT.Text = "야";
            this.H2_D4_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D4_NIGHT.Weight = 33D;
            this.H2_D4_NIGHT.WordWrap = false;
            // D_D4_NIGHT
            this.D_D4_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D4_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D4_NIGHT.BorderWidth = 0.5F;
            this.D_D4_NIGHT.CanGrow = false;
            this.D_D4_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_4_NIGHT")});
            this.D_D4_NIGHT.Dpi = 100F;
            this.D_D4_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D4_NIGHT.Name = "D_D4_NIGHT";
            this.D_D4_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D4_NIGHT.Text = "";
            this.D_D4_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D4_NIGHT.Weight = 33D;
            this.D_D4_NIGHT.WordWrap = false;
            // H1_D5
            this.H1_D5.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D5.StylePriority.UseBackColor = false;
            this.H1_D5.BorderColor = System.Drawing.Color.Black;
            this.H1_D5.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D5.BorderWidth = 0.5F;
            this.H1_D5.CanGrow = false;
            this.H1_D5.Dpi = 100F;
            this.H1_D5.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D5.Name = "H1_D5";
            this.H1_D5.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D5.Text = "5일";
            this.H1_D5.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D5.Weight = 66D;
            this.H1_D5.WordWrap = false;
            // H2_D5_DAY
            this.H2_D5_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D5_DAY.StylePriority.UseBackColor = false;
            this.H2_D5_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D5_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D5_DAY.BorderWidth = 0.5F;
            this.H2_D5_DAY.CanGrow = false;
            this.H2_D5_DAY.Dpi = 100F;
            this.H2_D5_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D5_DAY.Name = "H2_D5_DAY";
            this.H2_D5_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D5_DAY.Text = "주";
            this.H2_D5_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D5_DAY.Weight = 33D;
            this.H2_D5_DAY.WordWrap = false;
            // D_D5_DAY
            this.D_D5_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D5_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D5_DAY.BorderWidth = 0.5F;
            this.D_D5_DAY.CanGrow = false;
            this.D_D5_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_5_DAY")});
            this.D_D5_DAY.Dpi = 100F;
            this.D_D5_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D5_DAY.Name = "D_D5_DAY";
            this.D_D5_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D5_DAY.Text = "";
            this.D_D5_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D5_DAY.Weight = 33D;
            this.D_D5_DAY.WordWrap = false;
            // H2_D5_NIGHT
            this.H2_D5_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D5_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D5_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D5_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D5_NIGHT.BorderWidth = 0.5F;
            this.H2_D5_NIGHT.CanGrow = false;
            this.H2_D5_NIGHT.Dpi = 100F;
            this.H2_D5_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D5_NIGHT.Name = "H2_D5_NIGHT";
            this.H2_D5_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D5_NIGHT.Text = "야";
            this.H2_D5_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D5_NIGHT.Weight = 33D;
            this.H2_D5_NIGHT.WordWrap = false;
            // D_D5_NIGHT
            this.D_D5_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D5_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D5_NIGHT.BorderWidth = 0.5F;
            this.D_D5_NIGHT.CanGrow = false;
            this.D_D5_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_5_NIGHT")});
            this.D_D5_NIGHT.Dpi = 100F;
            this.D_D5_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D5_NIGHT.Name = "D_D5_NIGHT";
            this.D_D5_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D5_NIGHT.Text = "";
            this.D_D5_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D5_NIGHT.Weight = 33D;
            this.D_D5_NIGHT.WordWrap = false;
            // H1_D6
            this.H1_D6.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D6.StylePriority.UseBackColor = false;
            this.H1_D6.BorderColor = System.Drawing.Color.Black;
            this.H1_D6.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D6.BorderWidth = 0.5F;
            this.H1_D6.CanGrow = false;
            this.H1_D6.Dpi = 100F;
            this.H1_D6.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D6.Name = "H1_D6";
            this.H1_D6.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D6.Text = "6일";
            this.H1_D6.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D6.Weight = 66D;
            this.H1_D6.WordWrap = false;
            // H2_D6_DAY
            this.H2_D6_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D6_DAY.StylePriority.UseBackColor = false;
            this.H2_D6_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D6_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D6_DAY.BorderWidth = 0.5F;
            this.H2_D6_DAY.CanGrow = false;
            this.H2_D6_DAY.Dpi = 100F;
            this.H2_D6_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D6_DAY.Name = "H2_D6_DAY";
            this.H2_D6_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D6_DAY.Text = "주";
            this.H2_D6_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D6_DAY.Weight = 33D;
            this.H2_D6_DAY.WordWrap = false;
            // D_D6_DAY
            this.D_D6_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D6_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D6_DAY.BorderWidth = 0.5F;
            this.D_D6_DAY.CanGrow = false;
            this.D_D6_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_6_DAY")});
            this.D_D6_DAY.Dpi = 100F;
            this.D_D6_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D6_DAY.Name = "D_D6_DAY";
            this.D_D6_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D6_DAY.Text = "";
            this.D_D6_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D6_DAY.Weight = 33D;
            this.D_D6_DAY.WordWrap = false;
            // H2_D6_NIGHT
            this.H2_D6_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D6_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D6_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D6_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D6_NIGHT.BorderWidth = 0.5F;
            this.H2_D6_NIGHT.CanGrow = false;
            this.H2_D6_NIGHT.Dpi = 100F;
            this.H2_D6_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D6_NIGHT.Name = "H2_D6_NIGHT";
            this.H2_D6_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D6_NIGHT.Text = "야";
            this.H2_D6_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D6_NIGHT.Weight = 33D;
            this.H2_D6_NIGHT.WordWrap = false;
            // D_D6_NIGHT
            this.D_D6_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D6_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D6_NIGHT.BorderWidth = 0.5F;
            this.D_D6_NIGHT.CanGrow = false;
            this.D_D6_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_6_NIGHT")});
            this.D_D6_NIGHT.Dpi = 100F;
            this.D_D6_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D6_NIGHT.Name = "D_D6_NIGHT";
            this.D_D6_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D6_NIGHT.Text = "";
            this.D_D6_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D6_NIGHT.Weight = 33D;
            this.D_D6_NIGHT.WordWrap = false;
            // H1_D7
            this.H1_D7.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D7.StylePriority.UseBackColor = false;
            this.H1_D7.BorderColor = System.Drawing.Color.Black;
            this.H1_D7.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D7.BorderWidth = 0.5F;
            this.H1_D7.CanGrow = false;
            this.H1_D7.Dpi = 100F;
            this.H1_D7.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D7.Name = "H1_D7";
            this.H1_D7.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D7.Text = "7일";
            this.H1_D7.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D7.Weight = 66D;
            this.H1_D7.WordWrap = false;
            // H2_D7_DAY
            this.H2_D7_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D7_DAY.StylePriority.UseBackColor = false;
            this.H2_D7_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D7_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D7_DAY.BorderWidth = 0.5F;
            this.H2_D7_DAY.CanGrow = false;
            this.H2_D7_DAY.Dpi = 100F;
            this.H2_D7_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D7_DAY.Name = "H2_D7_DAY";
            this.H2_D7_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D7_DAY.Text = "주";
            this.H2_D7_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D7_DAY.Weight = 33D;
            this.H2_D7_DAY.WordWrap = false;
            // D_D7_DAY
            this.D_D7_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D7_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D7_DAY.BorderWidth = 0.5F;
            this.D_D7_DAY.CanGrow = false;
            this.D_D7_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_7_DAY")});
            this.D_D7_DAY.Dpi = 100F;
            this.D_D7_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D7_DAY.Name = "D_D7_DAY";
            this.D_D7_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D7_DAY.Text = "";
            this.D_D7_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D7_DAY.Weight = 33D;
            this.D_D7_DAY.WordWrap = false;
            // H2_D7_NIGHT
            this.H2_D7_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D7_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D7_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D7_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D7_NIGHT.BorderWidth = 0.5F;
            this.H2_D7_NIGHT.CanGrow = false;
            this.H2_D7_NIGHT.Dpi = 100F;
            this.H2_D7_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D7_NIGHT.Name = "H2_D7_NIGHT";
            this.H2_D7_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D7_NIGHT.Text = "야";
            this.H2_D7_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D7_NIGHT.Weight = 33D;
            this.H2_D7_NIGHT.WordWrap = false;
            // D_D7_NIGHT
            this.D_D7_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D7_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D7_NIGHT.BorderWidth = 0.5F;
            this.D_D7_NIGHT.CanGrow = false;
            this.D_D7_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_7_NIGHT")});
            this.D_D7_NIGHT.Dpi = 100F;
            this.D_D7_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D7_NIGHT.Name = "D_D7_NIGHT";
            this.D_D7_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D7_NIGHT.Text = "";
            this.D_D7_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D7_NIGHT.Weight = 33D;
            this.D_D7_NIGHT.WordWrap = false;
            // H1_D8
            this.H1_D8.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D8.StylePriority.UseBackColor = false;
            this.H1_D8.BorderColor = System.Drawing.Color.Black;
            this.H1_D8.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D8.BorderWidth = 0.5F;
            this.H1_D8.CanGrow = false;
            this.H1_D8.Dpi = 100F;
            this.H1_D8.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D8.Name = "H1_D8";
            this.H1_D8.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D8.Text = "8일";
            this.H1_D8.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D8.Weight = 66D;
            this.H1_D8.WordWrap = false;
            // H2_D8_DAY
            this.H2_D8_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D8_DAY.StylePriority.UseBackColor = false;
            this.H2_D8_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D8_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D8_DAY.BorderWidth = 0.5F;
            this.H2_D8_DAY.CanGrow = false;
            this.H2_D8_DAY.Dpi = 100F;
            this.H2_D8_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D8_DAY.Name = "H2_D8_DAY";
            this.H2_D8_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D8_DAY.Text = "주";
            this.H2_D8_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D8_DAY.Weight = 33D;
            this.H2_D8_DAY.WordWrap = false;
            // D_D8_DAY
            this.D_D8_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D8_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D8_DAY.BorderWidth = 0.5F;
            this.D_D8_DAY.CanGrow = false;
            this.D_D8_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_8_DAY")});
            this.D_D8_DAY.Dpi = 100F;
            this.D_D8_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D8_DAY.Name = "D_D8_DAY";
            this.D_D8_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D8_DAY.Text = "";
            this.D_D8_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D8_DAY.Weight = 33D;
            this.D_D8_DAY.WordWrap = false;
            // H2_D8_NIGHT
            this.H2_D8_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D8_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D8_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D8_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D8_NIGHT.BorderWidth = 0.5F;
            this.H2_D8_NIGHT.CanGrow = false;
            this.H2_D8_NIGHT.Dpi = 100F;
            this.H2_D8_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D8_NIGHT.Name = "H2_D8_NIGHT";
            this.H2_D8_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D8_NIGHT.Text = "야";
            this.H2_D8_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D8_NIGHT.Weight = 33D;
            this.H2_D8_NIGHT.WordWrap = false;
            // D_D8_NIGHT
            this.D_D8_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D8_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D8_NIGHT.BorderWidth = 0.5F;
            this.D_D8_NIGHT.CanGrow = false;
            this.D_D8_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_8_NIGHT")});
            this.D_D8_NIGHT.Dpi = 100F;
            this.D_D8_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D8_NIGHT.Name = "D_D8_NIGHT";
            this.D_D8_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D8_NIGHT.Text = "";
            this.D_D8_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D8_NIGHT.Weight = 33D;
            this.D_D8_NIGHT.WordWrap = false;
            // H1_D9
            this.H1_D9.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D9.StylePriority.UseBackColor = false;
            this.H1_D9.BorderColor = System.Drawing.Color.Black;
            this.H1_D9.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D9.BorderWidth = 0.5F;
            this.H1_D9.CanGrow = false;
            this.H1_D9.Dpi = 100F;
            this.H1_D9.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D9.Name = "H1_D9";
            this.H1_D9.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D9.Text = "9일";
            this.H1_D9.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D9.Weight = 66D;
            this.H1_D9.WordWrap = false;
            // H2_D9_DAY
            this.H2_D9_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D9_DAY.StylePriority.UseBackColor = false;
            this.H2_D9_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D9_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D9_DAY.BorderWidth = 0.5F;
            this.H2_D9_DAY.CanGrow = false;
            this.H2_D9_DAY.Dpi = 100F;
            this.H2_D9_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D9_DAY.Name = "H2_D9_DAY";
            this.H2_D9_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D9_DAY.Text = "주";
            this.H2_D9_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D9_DAY.Weight = 33D;
            this.H2_D9_DAY.WordWrap = false;
            // D_D9_DAY
            this.D_D9_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D9_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D9_DAY.BorderWidth = 0.5F;
            this.D_D9_DAY.CanGrow = false;
            this.D_D9_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_9_DAY")});
            this.D_D9_DAY.Dpi = 100F;
            this.D_D9_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D9_DAY.Name = "D_D9_DAY";
            this.D_D9_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D9_DAY.Text = "";
            this.D_D9_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D9_DAY.Weight = 33D;
            this.D_D9_DAY.WordWrap = false;
            // H2_D9_NIGHT
            this.H2_D9_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D9_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D9_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D9_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D9_NIGHT.BorderWidth = 0.5F;
            this.H2_D9_NIGHT.CanGrow = false;
            this.H2_D9_NIGHT.Dpi = 100F;
            this.H2_D9_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D9_NIGHT.Name = "H2_D9_NIGHT";
            this.H2_D9_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D9_NIGHT.Text = "야";
            this.H2_D9_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D9_NIGHT.Weight = 33D;
            this.H2_D9_NIGHT.WordWrap = false;
            // D_D9_NIGHT
            this.D_D9_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D9_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D9_NIGHT.BorderWidth = 0.5F;
            this.D_D9_NIGHT.CanGrow = false;
            this.D_D9_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_9_NIGHT")});
            this.D_D9_NIGHT.Dpi = 100F;
            this.D_D9_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D9_NIGHT.Name = "D_D9_NIGHT";
            this.D_D9_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D9_NIGHT.Text = "";
            this.D_D9_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D9_NIGHT.Weight = 33D;
            this.D_D9_NIGHT.WordWrap = false;
            // H1_D10
            this.H1_D10.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D10.StylePriority.UseBackColor = false;
            this.H1_D10.BorderColor = System.Drawing.Color.Black;
            this.H1_D10.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D10.BorderWidth = 0.5F;
            this.H1_D10.CanGrow = false;
            this.H1_D10.Dpi = 100F;
            this.H1_D10.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D10.Name = "H1_D10";
            this.H1_D10.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D10.Text = "10일";
            this.H1_D10.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D10.Weight = 66D;
            this.H1_D10.WordWrap = false;
            // H2_D10_DAY
            this.H2_D10_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D10_DAY.StylePriority.UseBackColor = false;
            this.H2_D10_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D10_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D10_DAY.BorderWidth = 0.5F;
            this.H2_D10_DAY.CanGrow = false;
            this.H2_D10_DAY.Dpi = 100F;
            this.H2_D10_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D10_DAY.Name = "H2_D10_DAY";
            this.H2_D10_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D10_DAY.Text = "주";
            this.H2_D10_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D10_DAY.Weight = 33D;
            this.H2_D10_DAY.WordWrap = false;
            // D_D10_DAY
            this.D_D10_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D10_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D10_DAY.BorderWidth = 0.5F;
            this.D_D10_DAY.CanGrow = false;
            this.D_D10_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_10_DAY")});
            this.D_D10_DAY.Dpi = 100F;
            this.D_D10_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D10_DAY.Name = "D_D10_DAY";
            this.D_D10_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D10_DAY.Text = "";
            this.D_D10_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D10_DAY.Weight = 33D;
            this.D_D10_DAY.WordWrap = false;
            // H2_D10_NIGHT
            this.H2_D10_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D10_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D10_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D10_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D10_NIGHT.BorderWidth = 0.5F;
            this.H2_D10_NIGHT.CanGrow = false;
            this.H2_D10_NIGHT.Dpi = 100F;
            this.H2_D10_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D10_NIGHT.Name = "H2_D10_NIGHT";
            this.H2_D10_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D10_NIGHT.Text = "야";
            this.H2_D10_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D10_NIGHT.Weight = 33D;
            this.H2_D10_NIGHT.WordWrap = false;
            // D_D10_NIGHT
            this.D_D10_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D10_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D10_NIGHT.BorderWidth = 0.5F;
            this.D_D10_NIGHT.CanGrow = false;
            this.D_D10_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_10_NIGHT")});
            this.D_D10_NIGHT.Dpi = 100F;
            this.D_D10_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D10_NIGHT.Name = "D_D10_NIGHT";
            this.D_D10_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D10_NIGHT.Text = "";
            this.D_D10_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D10_NIGHT.Weight = 33D;
            this.D_D10_NIGHT.WordWrap = false;
            // H1_D11
            this.H1_D11.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D11.StylePriority.UseBackColor = false;
            this.H1_D11.BorderColor = System.Drawing.Color.Black;
            this.H1_D11.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D11.BorderWidth = 0.5F;
            this.H1_D11.CanGrow = false;
            this.H1_D11.Dpi = 100F;
            this.H1_D11.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D11.Name = "H1_D11";
            this.H1_D11.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D11.Text = "11일";
            this.H1_D11.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D11.Weight = 66D;
            this.H1_D11.WordWrap = false;
            // H2_D11_DAY
            this.H2_D11_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D11_DAY.StylePriority.UseBackColor = false;
            this.H2_D11_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D11_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D11_DAY.BorderWidth = 0.5F;
            this.H2_D11_DAY.CanGrow = false;
            this.H2_D11_DAY.Dpi = 100F;
            this.H2_D11_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D11_DAY.Name = "H2_D11_DAY";
            this.H2_D11_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D11_DAY.Text = "주";
            this.H2_D11_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D11_DAY.Weight = 33D;
            this.H2_D11_DAY.WordWrap = false;
            // D_D11_DAY
            this.D_D11_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D11_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D11_DAY.BorderWidth = 0.5F;
            this.D_D11_DAY.CanGrow = false;
            this.D_D11_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_11_DAY")});
            this.D_D11_DAY.Dpi = 100F;
            this.D_D11_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D11_DAY.Name = "D_D11_DAY";
            this.D_D11_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D11_DAY.Text = "";
            this.D_D11_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D11_DAY.Weight = 33D;
            this.D_D11_DAY.WordWrap = false;
            // H2_D11_NIGHT
            this.H2_D11_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D11_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D11_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D11_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D11_NIGHT.BorderWidth = 0.5F;
            this.H2_D11_NIGHT.CanGrow = false;
            this.H2_D11_NIGHT.Dpi = 100F;
            this.H2_D11_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D11_NIGHT.Name = "H2_D11_NIGHT";
            this.H2_D11_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D11_NIGHT.Text = "야";
            this.H2_D11_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D11_NIGHT.Weight = 33D;
            this.H2_D11_NIGHT.WordWrap = false;
            // D_D11_NIGHT
            this.D_D11_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D11_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D11_NIGHT.BorderWidth = 0.5F;
            this.D_D11_NIGHT.CanGrow = false;
            this.D_D11_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_11_NIGHT")});
            this.D_D11_NIGHT.Dpi = 100F;
            this.D_D11_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D11_NIGHT.Name = "D_D11_NIGHT";
            this.D_D11_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D11_NIGHT.Text = "";
            this.D_D11_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D11_NIGHT.Weight = 33D;
            this.D_D11_NIGHT.WordWrap = false;
            // H1_D12
            this.H1_D12.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D12.StylePriority.UseBackColor = false;
            this.H1_D12.BorderColor = System.Drawing.Color.Black;
            this.H1_D12.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D12.BorderWidth = 0.5F;
            this.H1_D12.CanGrow = false;
            this.H1_D12.Dpi = 100F;
            this.H1_D12.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D12.Name = "H1_D12";
            this.H1_D12.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D12.Text = "12일";
            this.H1_D12.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D12.Weight = 66D;
            this.H1_D12.WordWrap = false;
            // H2_D12_DAY
            this.H2_D12_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D12_DAY.StylePriority.UseBackColor = false;
            this.H2_D12_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D12_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D12_DAY.BorderWidth = 0.5F;
            this.H2_D12_DAY.CanGrow = false;
            this.H2_D12_DAY.Dpi = 100F;
            this.H2_D12_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D12_DAY.Name = "H2_D12_DAY";
            this.H2_D12_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D12_DAY.Text = "주";
            this.H2_D12_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D12_DAY.Weight = 33D;
            this.H2_D12_DAY.WordWrap = false;
            // D_D12_DAY
            this.D_D12_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D12_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D12_DAY.BorderWidth = 0.5F;
            this.D_D12_DAY.CanGrow = false;
            this.D_D12_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_12_DAY")});
            this.D_D12_DAY.Dpi = 100F;
            this.D_D12_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D12_DAY.Name = "D_D12_DAY";
            this.D_D12_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D12_DAY.Text = "";
            this.D_D12_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D12_DAY.Weight = 33D;
            this.D_D12_DAY.WordWrap = false;
            // H2_D12_NIGHT
            this.H2_D12_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D12_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D12_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D12_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D12_NIGHT.BorderWidth = 0.5F;
            this.H2_D12_NIGHT.CanGrow = false;
            this.H2_D12_NIGHT.Dpi = 100F;
            this.H2_D12_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D12_NIGHT.Name = "H2_D12_NIGHT";
            this.H2_D12_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D12_NIGHT.Text = "야";
            this.H2_D12_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D12_NIGHT.Weight = 33D;
            this.H2_D12_NIGHT.WordWrap = false;
            // D_D12_NIGHT
            this.D_D12_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D12_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D12_NIGHT.BorderWidth = 0.5F;
            this.D_D12_NIGHT.CanGrow = false;
            this.D_D12_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_12_NIGHT")});
            this.D_D12_NIGHT.Dpi = 100F;
            this.D_D12_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D12_NIGHT.Name = "D_D12_NIGHT";
            this.D_D12_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D12_NIGHT.Text = "";
            this.D_D12_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D12_NIGHT.Weight = 33D;
            this.D_D12_NIGHT.WordWrap = false;
            // H1_D13
            this.H1_D13.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D13.StylePriority.UseBackColor = false;
            this.H1_D13.BorderColor = System.Drawing.Color.Black;
            this.H1_D13.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D13.BorderWidth = 0.5F;
            this.H1_D13.CanGrow = false;
            this.H1_D13.Dpi = 100F;
            this.H1_D13.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D13.Name = "H1_D13";
            this.H1_D13.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D13.Text = "13일";
            this.H1_D13.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D13.Weight = 66D;
            this.H1_D13.WordWrap = false;
            // H2_D13_DAY
            this.H2_D13_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D13_DAY.StylePriority.UseBackColor = false;
            this.H2_D13_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D13_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D13_DAY.BorderWidth = 0.5F;
            this.H2_D13_DAY.CanGrow = false;
            this.H2_D13_DAY.Dpi = 100F;
            this.H2_D13_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D13_DAY.Name = "H2_D13_DAY";
            this.H2_D13_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D13_DAY.Text = "주";
            this.H2_D13_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D13_DAY.Weight = 33D;
            this.H2_D13_DAY.WordWrap = false;
            // D_D13_DAY
            this.D_D13_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D13_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D13_DAY.BorderWidth = 0.5F;
            this.D_D13_DAY.CanGrow = false;
            this.D_D13_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_13_DAY")});
            this.D_D13_DAY.Dpi = 100F;
            this.D_D13_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D13_DAY.Name = "D_D13_DAY";
            this.D_D13_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D13_DAY.Text = "";
            this.D_D13_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D13_DAY.Weight = 33D;
            this.D_D13_DAY.WordWrap = false;
            // H2_D13_NIGHT
            this.H2_D13_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D13_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D13_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D13_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D13_NIGHT.BorderWidth = 0.5F;
            this.H2_D13_NIGHT.CanGrow = false;
            this.H2_D13_NIGHT.Dpi = 100F;
            this.H2_D13_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D13_NIGHT.Name = "H2_D13_NIGHT";
            this.H2_D13_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D13_NIGHT.Text = "야";
            this.H2_D13_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D13_NIGHT.Weight = 33D;
            this.H2_D13_NIGHT.WordWrap = false;
            // D_D13_NIGHT
            this.D_D13_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D13_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D13_NIGHT.BorderWidth = 0.5F;
            this.D_D13_NIGHT.CanGrow = false;
            this.D_D13_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_13_NIGHT")});
            this.D_D13_NIGHT.Dpi = 100F;
            this.D_D13_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D13_NIGHT.Name = "D_D13_NIGHT";
            this.D_D13_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D13_NIGHT.Text = "";
            this.D_D13_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D13_NIGHT.Weight = 33D;
            this.D_D13_NIGHT.WordWrap = false;
            // H1_D14
            this.H1_D14.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D14.StylePriority.UseBackColor = false;
            this.H1_D14.BorderColor = System.Drawing.Color.Black;
            this.H1_D14.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D14.BorderWidth = 0.5F;
            this.H1_D14.CanGrow = false;
            this.H1_D14.Dpi = 100F;
            this.H1_D14.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D14.Name = "H1_D14";
            this.H1_D14.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D14.Text = "14일";
            this.H1_D14.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D14.Weight = 66D;
            this.H1_D14.WordWrap = false;
            // H2_D14_DAY
            this.H2_D14_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D14_DAY.StylePriority.UseBackColor = false;
            this.H2_D14_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D14_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D14_DAY.BorderWidth = 0.5F;
            this.H2_D14_DAY.CanGrow = false;
            this.H2_D14_DAY.Dpi = 100F;
            this.H2_D14_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D14_DAY.Name = "H2_D14_DAY";
            this.H2_D14_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D14_DAY.Text = "주";
            this.H2_D14_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D14_DAY.Weight = 33D;
            this.H2_D14_DAY.WordWrap = false;
            // D_D14_DAY
            this.D_D14_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D14_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D14_DAY.BorderWidth = 0.5F;
            this.D_D14_DAY.CanGrow = false;
            this.D_D14_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_14_DAY")});
            this.D_D14_DAY.Dpi = 100F;
            this.D_D14_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D14_DAY.Name = "D_D14_DAY";
            this.D_D14_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D14_DAY.Text = "";
            this.D_D14_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D14_DAY.Weight = 33D;
            this.D_D14_DAY.WordWrap = false;
            // H2_D14_NIGHT
            this.H2_D14_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D14_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D14_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D14_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D14_NIGHT.BorderWidth = 0.5F;
            this.H2_D14_NIGHT.CanGrow = false;
            this.H2_D14_NIGHT.Dpi = 100F;
            this.H2_D14_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D14_NIGHT.Name = "H2_D14_NIGHT";
            this.H2_D14_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D14_NIGHT.Text = "야";
            this.H2_D14_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D14_NIGHT.Weight = 33D;
            this.H2_D14_NIGHT.WordWrap = false;
            // D_D14_NIGHT
            this.D_D14_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D14_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D14_NIGHT.BorderWidth = 0.5F;
            this.D_D14_NIGHT.CanGrow = false;
            this.D_D14_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_14_NIGHT")});
            this.D_D14_NIGHT.Dpi = 100F;
            this.D_D14_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D14_NIGHT.Name = "D_D14_NIGHT";
            this.D_D14_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D14_NIGHT.Text = "";
            this.D_D14_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D14_NIGHT.Weight = 33D;
            this.D_D14_NIGHT.WordWrap = false;
            // H1_D15
            this.H1_D15.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D15.StylePriority.UseBackColor = false;
            this.H1_D15.BorderColor = System.Drawing.Color.Black;
            this.H1_D15.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D15.BorderWidth = 0.5F;
            this.H1_D15.CanGrow = false;
            this.H1_D15.Dpi = 100F;
            this.H1_D15.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D15.Name = "H1_D15";
            this.H1_D15.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D15.Text = "15일";
            this.H1_D15.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D15.Weight = 66D;
            this.H1_D15.WordWrap = false;
            // H2_D15_DAY
            this.H2_D15_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D15_DAY.StylePriority.UseBackColor = false;
            this.H2_D15_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D15_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D15_DAY.BorderWidth = 0.5F;
            this.H2_D15_DAY.CanGrow = false;
            this.H2_D15_DAY.Dpi = 100F;
            this.H2_D15_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D15_DAY.Name = "H2_D15_DAY";
            this.H2_D15_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D15_DAY.Text = "주";
            this.H2_D15_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D15_DAY.Weight = 33D;
            this.H2_D15_DAY.WordWrap = false;
            // D_D15_DAY
            this.D_D15_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D15_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D15_DAY.BorderWidth = 0.5F;
            this.D_D15_DAY.CanGrow = false;
            this.D_D15_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_15_DAY")});
            this.D_D15_DAY.Dpi = 100F;
            this.D_D15_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D15_DAY.Name = "D_D15_DAY";
            this.D_D15_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D15_DAY.Text = "";
            this.D_D15_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D15_DAY.Weight = 33D;
            this.D_D15_DAY.WordWrap = false;
            // H2_D15_NIGHT
            this.H2_D15_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D15_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D15_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D15_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D15_NIGHT.BorderWidth = 0.5F;
            this.H2_D15_NIGHT.CanGrow = false;
            this.H2_D15_NIGHT.Dpi = 100F;
            this.H2_D15_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D15_NIGHT.Name = "H2_D15_NIGHT";
            this.H2_D15_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D15_NIGHT.Text = "야";
            this.H2_D15_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D15_NIGHT.Weight = 33D;
            this.H2_D15_NIGHT.WordWrap = false;
            // D_D15_NIGHT
            this.D_D15_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D15_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D15_NIGHT.BorderWidth = 0.5F;
            this.D_D15_NIGHT.CanGrow = false;
            this.D_D15_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_15_NIGHT")});
            this.D_D15_NIGHT.Dpi = 100F;
            this.D_D15_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D15_NIGHT.Name = "D_D15_NIGHT";
            this.D_D15_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D15_NIGHT.Text = "";
            this.D_D15_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D15_NIGHT.Weight = 33D;
            this.D_D15_NIGHT.WordWrap = false;
            // H1_D16
            this.H1_D16.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D16.StylePriority.UseBackColor = false;
            this.H1_D16.BorderColor = System.Drawing.Color.Black;
            this.H1_D16.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D16.BorderWidth = 0.5F;
            this.H1_D16.CanGrow = false;
            this.H1_D16.Dpi = 100F;
            this.H1_D16.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D16.Name = "H1_D16";
            this.H1_D16.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D16.Text = "16일";
            this.H1_D16.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D16.Weight = 66D;
            this.H1_D16.WordWrap = false;
            // H2_D16_DAY
            this.H2_D16_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D16_DAY.StylePriority.UseBackColor = false;
            this.H2_D16_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D16_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D16_DAY.BorderWidth = 0.5F;
            this.H2_D16_DAY.CanGrow = false;
            this.H2_D16_DAY.Dpi = 100F;
            this.H2_D16_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D16_DAY.Name = "H2_D16_DAY";
            this.H2_D16_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D16_DAY.Text = "주";
            this.H2_D16_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D16_DAY.Weight = 33D;
            this.H2_D16_DAY.WordWrap = false;
            // D_D16_DAY
            this.D_D16_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D16_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D16_DAY.BorderWidth = 0.5F;
            this.D_D16_DAY.CanGrow = false;
            this.D_D16_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_16_DAY")});
            this.D_D16_DAY.Dpi = 100F;
            this.D_D16_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D16_DAY.Name = "D_D16_DAY";
            this.D_D16_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D16_DAY.Text = "";
            this.D_D16_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D16_DAY.Weight = 33D;
            this.D_D16_DAY.WordWrap = false;
            // H2_D16_NIGHT
            this.H2_D16_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D16_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D16_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D16_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D16_NIGHT.BorderWidth = 0.5F;
            this.H2_D16_NIGHT.CanGrow = false;
            this.H2_D16_NIGHT.Dpi = 100F;
            this.H2_D16_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D16_NIGHT.Name = "H2_D16_NIGHT";
            this.H2_D16_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D16_NIGHT.Text = "야";
            this.H2_D16_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D16_NIGHT.Weight = 33D;
            this.H2_D16_NIGHT.WordWrap = false;
            // D_D16_NIGHT
            this.D_D16_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D16_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D16_NIGHT.BorderWidth = 0.5F;
            this.D_D16_NIGHT.CanGrow = false;
            this.D_D16_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_16_NIGHT")});
            this.D_D16_NIGHT.Dpi = 100F;
            this.D_D16_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D16_NIGHT.Name = "D_D16_NIGHT";
            this.D_D16_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D16_NIGHT.Text = "";
            this.D_D16_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D16_NIGHT.Weight = 33D;
            this.D_D16_NIGHT.WordWrap = false;
            // H1_D17
            this.H1_D17.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D17.StylePriority.UseBackColor = false;
            this.H1_D17.BorderColor = System.Drawing.Color.Black;
            this.H1_D17.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D17.BorderWidth = 0.5F;
            this.H1_D17.CanGrow = false;
            this.H1_D17.Dpi = 100F;
            this.H1_D17.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D17.Name = "H1_D17";
            this.H1_D17.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D17.Text = "17일";
            this.H1_D17.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D17.Weight = 66D;
            this.H1_D17.WordWrap = false;
            // H2_D17_DAY
            this.H2_D17_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D17_DAY.StylePriority.UseBackColor = false;
            this.H2_D17_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D17_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D17_DAY.BorderWidth = 0.5F;
            this.H2_D17_DAY.CanGrow = false;
            this.H2_D17_DAY.Dpi = 100F;
            this.H2_D17_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D17_DAY.Name = "H2_D17_DAY";
            this.H2_D17_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D17_DAY.Text = "주";
            this.H2_D17_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D17_DAY.Weight = 33D;
            this.H2_D17_DAY.WordWrap = false;
            // D_D17_DAY
            this.D_D17_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D17_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D17_DAY.BorderWidth = 0.5F;
            this.D_D17_DAY.CanGrow = false;
            this.D_D17_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_17_DAY")});
            this.D_D17_DAY.Dpi = 100F;
            this.D_D17_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D17_DAY.Name = "D_D17_DAY";
            this.D_D17_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D17_DAY.Text = "";
            this.D_D17_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D17_DAY.Weight = 33D;
            this.D_D17_DAY.WordWrap = false;
            // H2_D17_NIGHT
            this.H2_D17_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D17_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D17_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D17_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D17_NIGHT.BorderWidth = 0.5F;
            this.H2_D17_NIGHT.CanGrow = false;
            this.H2_D17_NIGHT.Dpi = 100F;
            this.H2_D17_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D17_NIGHT.Name = "H2_D17_NIGHT";
            this.H2_D17_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D17_NIGHT.Text = "야";
            this.H2_D17_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D17_NIGHT.Weight = 33D;
            this.H2_D17_NIGHT.WordWrap = false;
            // D_D17_NIGHT
            this.D_D17_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D17_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D17_NIGHT.BorderWidth = 0.5F;
            this.D_D17_NIGHT.CanGrow = false;
            this.D_D17_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_17_NIGHT")});
            this.D_D17_NIGHT.Dpi = 100F;
            this.D_D17_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D17_NIGHT.Name = "D_D17_NIGHT";
            this.D_D17_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D17_NIGHT.Text = "";
            this.D_D17_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D17_NIGHT.Weight = 33D;
            this.D_D17_NIGHT.WordWrap = false;
            // H1_D18
            this.H1_D18.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D18.StylePriority.UseBackColor = false;
            this.H1_D18.BorderColor = System.Drawing.Color.Black;
            this.H1_D18.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D18.BorderWidth = 0.5F;
            this.H1_D18.CanGrow = false;
            this.H1_D18.Dpi = 100F;
            this.H1_D18.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D18.Name = "H1_D18";
            this.H1_D18.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D18.Text = "18일";
            this.H1_D18.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D18.Weight = 66D;
            this.H1_D18.WordWrap = false;
            // H2_D18_DAY
            this.H2_D18_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D18_DAY.StylePriority.UseBackColor = false;
            this.H2_D18_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D18_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D18_DAY.BorderWidth = 0.5F;
            this.H2_D18_DAY.CanGrow = false;
            this.H2_D18_DAY.Dpi = 100F;
            this.H2_D18_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D18_DAY.Name = "H2_D18_DAY";
            this.H2_D18_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D18_DAY.Text = "주";
            this.H2_D18_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D18_DAY.Weight = 33D;
            this.H2_D18_DAY.WordWrap = false;
            // D_D18_DAY
            this.D_D18_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D18_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D18_DAY.BorderWidth = 0.5F;
            this.D_D18_DAY.CanGrow = false;
            this.D_D18_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_18_DAY")});
            this.D_D18_DAY.Dpi = 100F;
            this.D_D18_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D18_DAY.Name = "D_D18_DAY";
            this.D_D18_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D18_DAY.Text = "";
            this.D_D18_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D18_DAY.Weight = 33D;
            this.D_D18_DAY.WordWrap = false;
            // H2_D18_NIGHT
            this.H2_D18_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D18_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D18_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D18_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D18_NIGHT.BorderWidth = 0.5F;
            this.H2_D18_NIGHT.CanGrow = false;
            this.H2_D18_NIGHT.Dpi = 100F;
            this.H2_D18_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D18_NIGHT.Name = "H2_D18_NIGHT";
            this.H2_D18_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D18_NIGHT.Text = "야";
            this.H2_D18_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D18_NIGHT.Weight = 33D;
            this.H2_D18_NIGHT.WordWrap = false;
            // D_D18_NIGHT
            this.D_D18_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D18_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D18_NIGHT.BorderWidth = 0.5F;
            this.D_D18_NIGHT.CanGrow = false;
            this.D_D18_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_18_NIGHT")});
            this.D_D18_NIGHT.Dpi = 100F;
            this.D_D18_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D18_NIGHT.Name = "D_D18_NIGHT";
            this.D_D18_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D18_NIGHT.Text = "";
            this.D_D18_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D18_NIGHT.Weight = 33D;
            this.D_D18_NIGHT.WordWrap = false;
            // H1_D19
            this.H1_D19.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D19.StylePriority.UseBackColor = false;
            this.H1_D19.BorderColor = System.Drawing.Color.Black;
            this.H1_D19.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D19.BorderWidth = 0.5F;
            this.H1_D19.CanGrow = false;
            this.H1_D19.Dpi = 100F;
            this.H1_D19.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D19.Name = "H1_D19";
            this.H1_D19.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D19.Text = "19일";
            this.H1_D19.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D19.Weight = 66D;
            this.H1_D19.WordWrap = false;
            // H2_D19_DAY
            this.H2_D19_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D19_DAY.StylePriority.UseBackColor = false;
            this.H2_D19_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D19_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D19_DAY.BorderWidth = 0.5F;
            this.H2_D19_DAY.CanGrow = false;
            this.H2_D19_DAY.Dpi = 100F;
            this.H2_D19_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D19_DAY.Name = "H2_D19_DAY";
            this.H2_D19_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D19_DAY.Text = "주";
            this.H2_D19_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D19_DAY.Weight = 33D;
            this.H2_D19_DAY.WordWrap = false;
            // D_D19_DAY
            this.D_D19_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D19_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D19_DAY.BorderWidth = 0.5F;
            this.D_D19_DAY.CanGrow = false;
            this.D_D19_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_19_DAY")});
            this.D_D19_DAY.Dpi = 100F;
            this.D_D19_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D19_DAY.Name = "D_D19_DAY";
            this.D_D19_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D19_DAY.Text = "";
            this.D_D19_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D19_DAY.Weight = 33D;
            this.D_D19_DAY.WordWrap = false;
            // H2_D19_NIGHT
            this.H2_D19_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D19_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D19_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D19_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D19_NIGHT.BorderWidth = 0.5F;
            this.H2_D19_NIGHT.CanGrow = false;
            this.H2_D19_NIGHT.Dpi = 100F;
            this.H2_D19_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D19_NIGHT.Name = "H2_D19_NIGHT";
            this.H2_D19_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D19_NIGHT.Text = "야";
            this.H2_D19_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D19_NIGHT.Weight = 33D;
            this.H2_D19_NIGHT.WordWrap = false;
            // D_D19_NIGHT
            this.D_D19_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D19_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D19_NIGHT.BorderWidth = 0.5F;
            this.D_D19_NIGHT.CanGrow = false;
            this.D_D19_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_19_NIGHT")});
            this.D_D19_NIGHT.Dpi = 100F;
            this.D_D19_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D19_NIGHT.Name = "D_D19_NIGHT";
            this.D_D19_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D19_NIGHT.Text = "";
            this.D_D19_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D19_NIGHT.Weight = 33D;
            this.D_D19_NIGHT.WordWrap = false;
            // H1_D20
            this.H1_D20.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D20.StylePriority.UseBackColor = false;
            this.H1_D20.BorderColor = System.Drawing.Color.Black;
            this.H1_D20.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D20.BorderWidth = 0.5F;
            this.H1_D20.CanGrow = false;
            this.H1_D20.Dpi = 100F;
            this.H1_D20.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D20.Name = "H1_D20";
            this.H1_D20.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D20.Text = "20일";
            this.H1_D20.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D20.Weight = 66D;
            this.H1_D20.WordWrap = false;
            // H2_D20_DAY
            this.H2_D20_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D20_DAY.StylePriority.UseBackColor = false;
            this.H2_D20_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D20_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D20_DAY.BorderWidth = 0.5F;
            this.H2_D20_DAY.CanGrow = false;
            this.H2_D20_DAY.Dpi = 100F;
            this.H2_D20_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D20_DAY.Name = "H2_D20_DAY";
            this.H2_D20_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D20_DAY.Text = "주";
            this.H2_D20_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D20_DAY.Weight = 33D;
            this.H2_D20_DAY.WordWrap = false;
            // D_D20_DAY
            this.D_D20_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D20_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D20_DAY.BorderWidth = 0.5F;
            this.D_D20_DAY.CanGrow = false;
            this.D_D20_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_20_DAY")});
            this.D_D20_DAY.Dpi = 100F;
            this.D_D20_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D20_DAY.Name = "D_D20_DAY";
            this.D_D20_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D20_DAY.Text = "";
            this.D_D20_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D20_DAY.Weight = 33D;
            this.D_D20_DAY.WordWrap = false;
            // H2_D20_NIGHT
            this.H2_D20_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D20_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D20_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D20_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D20_NIGHT.BorderWidth = 0.5F;
            this.H2_D20_NIGHT.CanGrow = false;
            this.H2_D20_NIGHT.Dpi = 100F;
            this.H2_D20_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D20_NIGHT.Name = "H2_D20_NIGHT";
            this.H2_D20_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D20_NIGHT.Text = "야";
            this.H2_D20_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D20_NIGHT.Weight = 33D;
            this.H2_D20_NIGHT.WordWrap = false;
            // D_D20_NIGHT
            this.D_D20_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D20_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D20_NIGHT.BorderWidth = 0.5F;
            this.D_D20_NIGHT.CanGrow = false;
            this.D_D20_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_20_NIGHT")});
            this.D_D20_NIGHT.Dpi = 100F;
            this.D_D20_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D20_NIGHT.Name = "D_D20_NIGHT";
            this.D_D20_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D20_NIGHT.Text = "";
            this.D_D20_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D20_NIGHT.Weight = 33D;
            this.D_D20_NIGHT.WordWrap = false;
            // H1_D21
            this.H1_D21.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D21.StylePriority.UseBackColor = false;
            this.H1_D21.BorderColor = System.Drawing.Color.Black;
            this.H1_D21.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D21.BorderWidth = 0.5F;
            this.H1_D21.CanGrow = false;
            this.H1_D21.Dpi = 100F;
            this.H1_D21.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D21.Name = "H1_D21";
            this.H1_D21.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D21.Text = "21일";
            this.H1_D21.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D21.Weight = 66D;
            this.H1_D21.WordWrap = false;
            // H2_D21_DAY
            this.H2_D21_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D21_DAY.StylePriority.UseBackColor = false;
            this.H2_D21_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D21_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D21_DAY.BorderWidth = 0.5F;
            this.H2_D21_DAY.CanGrow = false;
            this.H2_D21_DAY.Dpi = 100F;
            this.H2_D21_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D21_DAY.Name = "H2_D21_DAY";
            this.H2_D21_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D21_DAY.Text = "주";
            this.H2_D21_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D21_DAY.Weight = 33D;
            this.H2_D21_DAY.WordWrap = false;
            // D_D21_DAY
            this.D_D21_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D21_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D21_DAY.BorderWidth = 0.5F;
            this.D_D21_DAY.CanGrow = false;
            this.D_D21_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_21_DAY")});
            this.D_D21_DAY.Dpi = 100F;
            this.D_D21_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D21_DAY.Name = "D_D21_DAY";
            this.D_D21_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D21_DAY.Text = "";
            this.D_D21_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D21_DAY.Weight = 33D;
            this.D_D21_DAY.WordWrap = false;
            // H2_D21_NIGHT
            this.H2_D21_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D21_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D21_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D21_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D21_NIGHT.BorderWidth = 0.5F;
            this.H2_D21_NIGHT.CanGrow = false;
            this.H2_D21_NIGHT.Dpi = 100F;
            this.H2_D21_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D21_NIGHT.Name = "H2_D21_NIGHT";
            this.H2_D21_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D21_NIGHT.Text = "야";
            this.H2_D21_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D21_NIGHT.Weight = 33D;
            this.H2_D21_NIGHT.WordWrap = false;
            // D_D21_NIGHT
            this.D_D21_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D21_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D21_NIGHT.BorderWidth = 0.5F;
            this.D_D21_NIGHT.CanGrow = false;
            this.D_D21_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_21_NIGHT")});
            this.D_D21_NIGHT.Dpi = 100F;
            this.D_D21_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D21_NIGHT.Name = "D_D21_NIGHT";
            this.D_D21_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D21_NIGHT.Text = "";
            this.D_D21_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D21_NIGHT.Weight = 33D;
            this.D_D21_NIGHT.WordWrap = false;
            // H1_D22
            this.H1_D22.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D22.StylePriority.UseBackColor = false;
            this.H1_D22.BorderColor = System.Drawing.Color.Black;
            this.H1_D22.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D22.BorderWidth = 0.5F;
            this.H1_D22.CanGrow = false;
            this.H1_D22.Dpi = 100F;
            this.H1_D22.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D22.Name = "H1_D22";
            this.H1_D22.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D22.Text = "22일";
            this.H1_D22.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D22.Weight = 66D;
            this.H1_D22.WordWrap = false;
            // H2_D22_DAY
            this.H2_D22_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D22_DAY.StylePriority.UseBackColor = false;
            this.H2_D22_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D22_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D22_DAY.BorderWidth = 0.5F;
            this.H2_D22_DAY.CanGrow = false;
            this.H2_D22_DAY.Dpi = 100F;
            this.H2_D22_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D22_DAY.Name = "H2_D22_DAY";
            this.H2_D22_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D22_DAY.Text = "주";
            this.H2_D22_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D22_DAY.Weight = 33D;
            this.H2_D22_DAY.WordWrap = false;
            // D_D22_DAY
            this.D_D22_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D22_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D22_DAY.BorderWidth = 0.5F;
            this.D_D22_DAY.CanGrow = false;
            this.D_D22_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_22_DAY")});
            this.D_D22_DAY.Dpi = 100F;
            this.D_D22_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D22_DAY.Name = "D_D22_DAY";
            this.D_D22_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D22_DAY.Text = "";
            this.D_D22_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D22_DAY.Weight = 33D;
            this.D_D22_DAY.WordWrap = false;
            // H2_D22_NIGHT
            this.H2_D22_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D22_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D22_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D22_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D22_NIGHT.BorderWidth = 0.5F;
            this.H2_D22_NIGHT.CanGrow = false;
            this.H2_D22_NIGHT.Dpi = 100F;
            this.H2_D22_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D22_NIGHT.Name = "H2_D22_NIGHT";
            this.H2_D22_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D22_NIGHT.Text = "야";
            this.H2_D22_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D22_NIGHT.Weight = 33D;
            this.H2_D22_NIGHT.WordWrap = false;
            // D_D22_NIGHT
            this.D_D22_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D22_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D22_NIGHT.BorderWidth = 0.5F;
            this.D_D22_NIGHT.CanGrow = false;
            this.D_D22_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_22_NIGHT")});
            this.D_D22_NIGHT.Dpi = 100F;
            this.D_D22_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D22_NIGHT.Name = "D_D22_NIGHT";
            this.D_D22_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D22_NIGHT.Text = "";
            this.D_D22_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D22_NIGHT.Weight = 33D;
            this.D_D22_NIGHT.WordWrap = false;
            // H1_D23
            this.H1_D23.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D23.StylePriority.UseBackColor = false;
            this.H1_D23.BorderColor = System.Drawing.Color.Black;
            this.H1_D23.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D23.BorderWidth = 0.5F;
            this.H1_D23.CanGrow = false;
            this.H1_D23.Dpi = 100F;
            this.H1_D23.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D23.Name = "H1_D23";
            this.H1_D23.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D23.Text = "23일";
            this.H1_D23.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D23.Weight = 66D;
            this.H1_D23.WordWrap = false;
            // H2_D23_DAY
            this.H2_D23_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D23_DAY.StylePriority.UseBackColor = false;
            this.H2_D23_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D23_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D23_DAY.BorderWidth = 0.5F;
            this.H2_D23_DAY.CanGrow = false;
            this.H2_D23_DAY.Dpi = 100F;
            this.H2_D23_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D23_DAY.Name = "H2_D23_DAY";
            this.H2_D23_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D23_DAY.Text = "주";
            this.H2_D23_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D23_DAY.Weight = 33D;
            this.H2_D23_DAY.WordWrap = false;
            // D_D23_DAY
            this.D_D23_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D23_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D23_DAY.BorderWidth = 0.5F;
            this.D_D23_DAY.CanGrow = false;
            this.D_D23_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_23_DAY")});
            this.D_D23_DAY.Dpi = 100F;
            this.D_D23_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D23_DAY.Name = "D_D23_DAY";
            this.D_D23_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D23_DAY.Text = "";
            this.D_D23_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D23_DAY.Weight = 33D;
            this.D_D23_DAY.WordWrap = false;
            // H2_D23_NIGHT
            this.H2_D23_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D23_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D23_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D23_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D23_NIGHT.BorderWidth = 0.5F;
            this.H2_D23_NIGHT.CanGrow = false;
            this.H2_D23_NIGHT.Dpi = 100F;
            this.H2_D23_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D23_NIGHT.Name = "H2_D23_NIGHT";
            this.H2_D23_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D23_NIGHT.Text = "야";
            this.H2_D23_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D23_NIGHT.Weight = 33D;
            this.H2_D23_NIGHT.WordWrap = false;
            // D_D23_NIGHT
            this.D_D23_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D23_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D23_NIGHT.BorderWidth = 0.5F;
            this.D_D23_NIGHT.CanGrow = false;
            this.D_D23_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_23_NIGHT")});
            this.D_D23_NIGHT.Dpi = 100F;
            this.D_D23_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D23_NIGHT.Name = "D_D23_NIGHT";
            this.D_D23_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D23_NIGHT.Text = "";
            this.D_D23_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D23_NIGHT.Weight = 33D;
            this.D_D23_NIGHT.WordWrap = false;
            // H1_D24
            this.H1_D24.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D24.StylePriority.UseBackColor = false;
            this.H1_D24.BorderColor = System.Drawing.Color.Black;
            this.H1_D24.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D24.BorderWidth = 0.5F;
            this.H1_D24.CanGrow = false;
            this.H1_D24.Dpi = 100F;
            this.H1_D24.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D24.Name = "H1_D24";
            this.H1_D24.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D24.Text = "24일";
            this.H1_D24.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D24.Weight = 66D;
            this.H1_D24.WordWrap = false;
            // H2_D24_DAY
            this.H2_D24_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D24_DAY.StylePriority.UseBackColor = false;
            this.H2_D24_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D24_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D24_DAY.BorderWidth = 0.5F;
            this.H2_D24_DAY.CanGrow = false;
            this.H2_D24_DAY.Dpi = 100F;
            this.H2_D24_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D24_DAY.Name = "H2_D24_DAY";
            this.H2_D24_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D24_DAY.Text = "주";
            this.H2_D24_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D24_DAY.Weight = 33D;
            this.H2_D24_DAY.WordWrap = false;
            // D_D24_DAY
            this.D_D24_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D24_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D24_DAY.BorderWidth = 0.5F;
            this.D_D24_DAY.CanGrow = false;
            this.D_D24_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_24_DAY")});
            this.D_D24_DAY.Dpi = 100F;
            this.D_D24_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D24_DAY.Name = "D_D24_DAY";
            this.D_D24_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D24_DAY.Text = "";
            this.D_D24_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D24_DAY.Weight = 33D;
            this.D_D24_DAY.WordWrap = false;
            // H2_D24_NIGHT
            this.H2_D24_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D24_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D24_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D24_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D24_NIGHT.BorderWidth = 0.5F;
            this.H2_D24_NIGHT.CanGrow = false;
            this.H2_D24_NIGHT.Dpi = 100F;
            this.H2_D24_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D24_NIGHT.Name = "H2_D24_NIGHT";
            this.H2_D24_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D24_NIGHT.Text = "야";
            this.H2_D24_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D24_NIGHT.Weight = 33D;
            this.H2_D24_NIGHT.WordWrap = false;
            // D_D24_NIGHT
            this.D_D24_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D24_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D24_NIGHT.BorderWidth = 0.5F;
            this.D_D24_NIGHT.CanGrow = false;
            this.D_D24_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_24_NIGHT")});
            this.D_D24_NIGHT.Dpi = 100F;
            this.D_D24_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D24_NIGHT.Name = "D_D24_NIGHT";
            this.D_D24_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D24_NIGHT.Text = "";
            this.D_D24_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D24_NIGHT.Weight = 33D;
            this.D_D24_NIGHT.WordWrap = false;
            // H1_D25
            this.H1_D25.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D25.StylePriority.UseBackColor = false;
            this.H1_D25.BorderColor = System.Drawing.Color.Black;
            this.H1_D25.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D25.BorderWidth = 0.5F;
            this.H1_D25.CanGrow = false;
            this.H1_D25.Dpi = 100F;
            this.H1_D25.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D25.Name = "H1_D25";
            this.H1_D25.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D25.Text = "25일";
            this.H1_D25.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D25.Weight = 66D;
            this.H1_D25.WordWrap = false;
            // H2_D25_DAY
            this.H2_D25_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D25_DAY.StylePriority.UseBackColor = false;
            this.H2_D25_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D25_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D25_DAY.BorderWidth = 0.5F;
            this.H2_D25_DAY.CanGrow = false;
            this.H2_D25_DAY.Dpi = 100F;
            this.H2_D25_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D25_DAY.Name = "H2_D25_DAY";
            this.H2_D25_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D25_DAY.Text = "주";
            this.H2_D25_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D25_DAY.Weight = 33D;
            this.H2_D25_DAY.WordWrap = false;
            // D_D25_DAY
            this.D_D25_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D25_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D25_DAY.BorderWidth = 0.5F;
            this.D_D25_DAY.CanGrow = false;
            this.D_D25_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_25_DAY")});
            this.D_D25_DAY.Dpi = 100F;
            this.D_D25_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D25_DAY.Name = "D_D25_DAY";
            this.D_D25_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D25_DAY.Text = "";
            this.D_D25_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D25_DAY.Weight = 33D;
            this.D_D25_DAY.WordWrap = false;
            // H2_D25_NIGHT
            this.H2_D25_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D25_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D25_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D25_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D25_NIGHT.BorderWidth = 0.5F;
            this.H2_D25_NIGHT.CanGrow = false;
            this.H2_D25_NIGHT.Dpi = 100F;
            this.H2_D25_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D25_NIGHT.Name = "H2_D25_NIGHT";
            this.H2_D25_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D25_NIGHT.Text = "야";
            this.H2_D25_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D25_NIGHT.Weight = 33D;
            this.H2_D25_NIGHT.WordWrap = false;
            // D_D25_NIGHT
            this.D_D25_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D25_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D25_NIGHT.BorderWidth = 0.5F;
            this.D_D25_NIGHT.CanGrow = false;
            this.D_D25_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_25_NIGHT")});
            this.D_D25_NIGHT.Dpi = 100F;
            this.D_D25_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D25_NIGHT.Name = "D_D25_NIGHT";
            this.D_D25_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D25_NIGHT.Text = "";
            this.D_D25_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D25_NIGHT.Weight = 33D;
            this.D_D25_NIGHT.WordWrap = false;
            // H1_D26
            this.H1_D26.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D26.StylePriority.UseBackColor = false;
            this.H1_D26.BorderColor = System.Drawing.Color.Black;
            this.H1_D26.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D26.BorderWidth = 0.5F;
            this.H1_D26.CanGrow = false;
            this.H1_D26.Dpi = 100F;
            this.H1_D26.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D26.Name = "H1_D26";
            this.H1_D26.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D26.Text = "26일";
            this.H1_D26.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D26.Weight = 66D;
            this.H1_D26.WordWrap = false;
            // H2_D26_DAY
            this.H2_D26_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D26_DAY.StylePriority.UseBackColor = false;
            this.H2_D26_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D26_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D26_DAY.BorderWidth = 0.5F;
            this.H2_D26_DAY.CanGrow = false;
            this.H2_D26_DAY.Dpi = 100F;
            this.H2_D26_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D26_DAY.Name = "H2_D26_DAY";
            this.H2_D26_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D26_DAY.Text = "주";
            this.H2_D26_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D26_DAY.Weight = 33D;
            this.H2_D26_DAY.WordWrap = false;
            // D_D26_DAY
            this.D_D26_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D26_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D26_DAY.BorderWidth = 0.5F;
            this.D_D26_DAY.CanGrow = false;
            this.D_D26_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_26_DAY")});
            this.D_D26_DAY.Dpi = 100F;
            this.D_D26_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D26_DAY.Name = "D_D26_DAY";
            this.D_D26_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D26_DAY.Text = "";
            this.D_D26_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D26_DAY.Weight = 33D;
            this.D_D26_DAY.WordWrap = false;
            // H2_D26_NIGHT
            this.H2_D26_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D26_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D26_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D26_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D26_NIGHT.BorderWidth = 0.5F;
            this.H2_D26_NIGHT.CanGrow = false;
            this.H2_D26_NIGHT.Dpi = 100F;
            this.H2_D26_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D26_NIGHT.Name = "H2_D26_NIGHT";
            this.H2_D26_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D26_NIGHT.Text = "야";
            this.H2_D26_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D26_NIGHT.Weight = 33D;
            this.H2_D26_NIGHT.WordWrap = false;
            // D_D26_NIGHT
            this.D_D26_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D26_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D26_NIGHT.BorderWidth = 0.5F;
            this.D_D26_NIGHT.CanGrow = false;
            this.D_D26_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_26_NIGHT")});
            this.D_D26_NIGHT.Dpi = 100F;
            this.D_D26_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D26_NIGHT.Name = "D_D26_NIGHT";
            this.D_D26_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D26_NIGHT.Text = "";
            this.D_D26_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D26_NIGHT.Weight = 33D;
            this.D_D26_NIGHT.WordWrap = false;
            // H1_D27
            this.H1_D27.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D27.StylePriority.UseBackColor = false;
            this.H1_D27.BorderColor = System.Drawing.Color.Black;
            this.H1_D27.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D27.BorderWidth = 0.5F;
            this.H1_D27.CanGrow = false;
            this.H1_D27.Dpi = 100F;
            this.H1_D27.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D27.Name = "H1_D27";
            this.H1_D27.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D27.Text = "27일";
            this.H1_D27.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D27.Weight = 66D;
            this.H1_D27.WordWrap = false;
            // H2_D27_DAY
            this.H2_D27_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D27_DAY.StylePriority.UseBackColor = false;
            this.H2_D27_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D27_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D27_DAY.BorderWidth = 0.5F;
            this.H2_D27_DAY.CanGrow = false;
            this.H2_D27_DAY.Dpi = 100F;
            this.H2_D27_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D27_DAY.Name = "H2_D27_DAY";
            this.H2_D27_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D27_DAY.Text = "주";
            this.H2_D27_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D27_DAY.Weight = 33D;
            this.H2_D27_DAY.WordWrap = false;
            // D_D27_DAY
            this.D_D27_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D27_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D27_DAY.BorderWidth = 0.5F;
            this.D_D27_DAY.CanGrow = false;
            this.D_D27_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_27_DAY")});
            this.D_D27_DAY.Dpi = 100F;
            this.D_D27_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D27_DAY.Name = "D_D27_DAY";
            this.D_D27_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D27_DAY.Text = "";
            this.D_D27_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D27_DAY.Weight = 33D;
            this.D_D27_DAY.WordWrap = false;
            // H2_D27_NIGHT
            this.H2_D27_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D27_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D27_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D27_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D27_NIGHT.BorderWidth = 0.5F;
            this.H2_D27_NIGHT.CanGrow = false;
            this.H2_D27_NIGHT.Dpi = 100F;
            this.H2_D27_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D27_NIGHT.Name = "H2_D27_NIGHT";
            this.H2_D27_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D27_NIGHT.Text = "야";
            this.H2_D27_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D27_NIGHT.Weight = 33D;
            this.H2_D27_NIGHT.WordWrap = false;
            // D_D27_NIGHT
            this.D_D27_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D27_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D27_NIGHT.BorderWidth = 0.5F;
            this.D_D27_NIGHT.CanGrow = false;
            this.D_D27_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_27_NIGHT")});
            this.D_D27_NIGHT.Dpi = 100F;
            this.D_D27_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D27_NIGHT.Name = "D_D27_NIGHT";
            this.D_D27_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D27_NIGHT.Text = "";
            this.D_D27_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D27_NIGHT.Weight = 33D;
            this.D_D27_NIGHT.WordWrap = false;
            // H1_D28
            this.H1_D28.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D28.StylePriority.UseBackColor = false;
            this.H1_D28.BorderColor = System.Drawing.Color.Black;
            this.H1_D28.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D28.BorderWidth = 0.5F;
            this.H1_D28.CanGrow = false;
            this.H1_D28.Dpi = 100F;
            this.H1_D28.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D28.Name = "H1_D28";
            this.H1_D28.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D28.Text = "28일";
            this.H1_D28.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D28.Weight = 66D;
            this.H1_D28.WordWrap = false;
            // H2_D28_DAY
            this.H2_D28_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D28_DAY.StylePriority.UseBackColor = false;
            this.H2_D28_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D28_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D28_DAY.BorderWidth = 0.5F;
            this.H2_D28_DAY.CanGrow = false;
            this.H2_D28_DAY.Dpi = 100F;
            this.H2_D28_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D28_DAY.Name = "H2_D28_DAY";
            this.H2_D28_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D28_DAY.Text = "주";
            this.H2_D28_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D28_DAY.Weight = 33D;
            this.H2_D28_DAY.WordWrap = false;
            // D_D28_DAY
            this.D_D28_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D28_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D28_DAY.BorderWidth = 0.5F;
            this.D_D28_DAY.CanGrow = false;
            this.D_D28_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_28_DAY")});
            this.D_D28_DAY.Dpi = 100F;
            this.D_D28_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D28_DAY.Name = "D_D28_DAY";
            this.D_D28_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D28_DAY.Text = "";
            this.D_D28_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D28_DAY.Weight = 33D;
            this.D_D28_DAY.WordWrap = false;
            // H2_D28_NIGHT
            this.H2_D28_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D28_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D28_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D28_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D28_NIGHT.BorderWidth = 0.5F;
            this.H2_D28_NIGHT.CanGrow = false;
            this.H2_D28_NIGHT.Dpi = 100F;
            this.H2_D28_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D28_NIGHT.Name = "H2_D28_NIGHT";
            this.H2_D28_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D28_NIGHT.Text = "야";
            this.H2_D28_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D28_NIGHT.Weight = 33D;
            this.H2_D28_NIGHT.WordWrap = false;
            // D_D28_NIGHT
            this.D_D28_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D28_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D28_NIGHT.BorderWidth = 0.5F;
            this.D_D28_NIGHT.CanGrow = false;
            this.D_D28_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_28_NIGHT")});
            this.D_D28_NIGHT.Dpi = 100F;
            this.D_D28_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D28_NIGHT.Name = "D_D28_NIGHT";
            this.D_D28_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D28_NIGHT.Text = "";
            this.D_D28_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D28_NIGHT.Weight = 33D;
            this.D_D28_NIGHT.WordWrap = false;
            // H1_D29
            this.H1_D29.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D29.StylePriority.UseBackColor = false;
            this.H1_D29.BorderColor = System.Drawing.Color.Black;
            this.H1_D29.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D29.BorderWidth = 0.5F;
            this.H1_D29.CanGrow = false;
            this.H1_D29.Dpi = 100F;
            this.H1_D29.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D29.Name = "H1_D29";
            this.H1_D29.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D29.Text = "29일";
            this.H1_D29.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D29.Weight = 66D;
            this.H1_D29.WordWrap = false;
            // H2_D29_DAY
            this.H2_D29_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D29_DAY.StylePriority.UseBackColor = false;
            this.H2_D29_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D29_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D29_DAY.BorderWidth = 0.5F;
            this.H2_D29_DAY.CanGrow = false;
            this.H2_D29_DAY.Dpi = 100F;
            this.H2_D29_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D29_DAY.Name = "H2_D29_DAY";
            this.H2_D29_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D29_DAY.Text = "주";
            this.H2_D29_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D29_DAY.Weight = 33D;
            this.H2_D29_DAY.WordWrap = false;
            // D_D29_DAY
            this.D_D29_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D29_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D29_DAY.BorderWidth = 0.5F;
            this.D_D29_DAY.CanGrow = false;
            this.D_D29_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_29_DAY")});
            this.D_D29_DAY.Dpi = 100F;
            this.D_D29_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D29_DAY.Name = "D_D29_DAY";
            this.D_D29_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D29_DAY.Text = "";
            this.D_D29_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D29_DAY.Weight = 33D;
            this.D_D29_DAY.WordWrap = false;
            // H2_D29_NIGHT
            this.H2_D29_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D29_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D29_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D29_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D29_NIGHT.BorderWidth = 0.5F;
            this.H2_D29_NIGHT.CanGrow = false;
            this.H2_D29_NIGHT.Dpi = 100F;
            this.H2_D29_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D29_NIGHT.Name = "H2_D29_NIGHT";
            this.H2_D29_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D29_NIGHT.Text = "야";
            this.H2_D29_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D29_NIGHT.Weight = 33D;
            this.H2_D29_NIGHT.WordWrap = false;
            // D_D29_NIGHT
            this.D_D29_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D29_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D29_NIGHT.BorderWidth = 0.5F;
            this.D_D29_NIGHT.CanGrow = false;
            this.D_D29_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_29_NIGHT")});
            this.D_D29_NIGHT.Dpi = 100F;
            this.D_D29_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D29_NIGHT.Name = "D_D29_NIGHT";
            this.D_D29_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D29_NIGHT.Text = "";
            this.D_D29_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D29_NIGHT.Weight = 33D;
            this.D_D29_NIGHT.WordWrap = false;
            // H1_D30
            this.H1_D30.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D30.StylePriority.UseBackColor = false;
            this.H1_D30.BorderColor = System.Drawing.Color.Black;
            this.H1_D30.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D30.BorderWidth = 0.5F;
            this.H1_D30.CanGrow = false;
            this.H1_D30.Dpi = 100F;
            this.H1_D30.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D30.Name = "H1_D30";
            this.H1_D30.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D30.Text = "30일";
            this.H1_D30.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D30.Weight = 66D;
            this.H1_D30.WordWrap = false;
            // H2_D30_DAY
            this.H2_D30_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D30_DAY.StylePriority.UseBackColor = false;
            this.H2_D30_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D30_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D30_DAY.BorderWidth = 0.5F;
            this.H2_D30_DAY.CanGrow = false;
            this.H2_D30_DAY.Dpi = 100F;
            this.H2_D30_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D30_DAY.Name = "H2_D30_DAY";
            this.H2_D30_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D30_DAY.Text = "주";
            this.H2_D30_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D30_DAY.Weight = 33D;
            this.H2_D30_DAY.WordWrap = false;
            // D_D30_DAY
            this.D_D30_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D30_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D30_DAY.BorderWidth = 0.5F;
            this.D_D30_DAY.CanGrow = false;
            this.D_D30_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_30_DAY")});
            this.D_D30_DAY.Dpi = 100F;
            this.D_D30_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D30_DAY.Name = "D_D30_DAY";
            this.D_D30_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D30_DAY.Text = "";
            this.D_D30_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D30_DAY.Weight = 33D;
            this.D_D30_DAY.WordWrap = false;
            // H2_D30_NIGHT
            this.H2_D30_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D30_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D30_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D30_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D30_NIGHT.BorderWidth = 0.5F;
            this.H2_D30_NIGHT.CanGrow = false;
            this.H2_D30_NIGHT.Dpi = 100F;
            this.H2_D30_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D30_NIGHT.Name = "H2_D30_NIGHT";
            this.H2_D30_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D30_NIGHT.Text = "야";
            this.H2_D30_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D30_NIGHT.Weight = 33D;
            this.H2_D30_NIGHT.WordWrap = false;
            // D_D30_NIGHT
            this.D_D30_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D30_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D30_NIGHT.BorderWidth = 0.5F;
            this.D_D30_NIGHT.CanGrow = false;
            this.D_D30_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_30_NIGHT")});
            this.D_D30_NIGHT.Dpi = 100F;
            this.D_D30_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D30_NIGHT.Name = "D_D30_NIGHT";
            this.D_D30_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D30_NIGHT.Text = "";
            this.D_D30_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D30_NIGHT.Weight = 33D;
            this.D_D30_NIGHT.WordWrap = false;
            // H1_D31
            this.H1_D31.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H1_D31.StylePriority.UseBackColor = false;
            this.H1_D31.BorderColor = System.Drawing.Color.Black;
            this.H1_D31.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H1_D31.BorderWidth = 0.5F;
            this.H1_D31.CanGrow = false;
            this.H1_D31.Dpi = 100F;
            this.H1_D31.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H1_D31.Name = "H1_D31";
            this.H1_D31.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H1_D31.Text = "31일";
            this.H1_D31.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H1_D31.Weight = 66D;
            this.H1_D31.WordWrap = false;
            // H2_D31_DAY
            this.H2_D31_DAY.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D31_DAY.StylePriority.UseBackColor = false;
            this.H2_D31_DAY.BorderColor = System.Drawing.Color.Black;
            this.H2_D31_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D31_DAY.BorderWidth = 0.5F;
            this.H2_D31_DAY.CanGrow = false;
            this.H2_D31_DAY.Dpi = 100F;
            this.H2_D31_DAY.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D31_DAY.Name = "H2_D31_DAY";
            this.H2_D31_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D31_DAY.Text = "주";
            this.H2_D31_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D31_DAY.Weight = 33D;
            this.H2_D31_DAY.WordWrap = false;
            // D_D31_DAY
            this.D_D31_DAY.BorderColor = System.Drawing.Color.Black;
            this.D_D31_DAY.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D31_DAY.BorderWidth = 0.5F;
            this.D_D31_DAY.CanGrow = false;
            this.D_D31_DAY.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_31_DAY")});
            this.D_D31_DAY.Dpi = 100F;
            this.D_D31_DAY.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D31_DAY.Name = "D_D31_DAY";
            this.D_D31_DAY.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D31_DAY.Text = "";
            this.D_D31_DAY.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D31_DAY.Weight = 33D;
            this.D_D31_DAY.WordWrap = false;
            // H2_D31_NIGHT
            this.H2_D31_NIGHT.BackColor = System.Drawing.Color.FromArgb(217, 217, 217);
            this.H2_D31_NIGHT.StylePriority.UseBackColor = false;
            this.H2_D31_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.H2_D31_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.H2_D31_NIGHT.BorderWidth = 0.5F;
            this.H2_D31_NIGHT.CanGrow = false;
            this.H2_D31_NIGHT.Dpi = 100F;
            this.H2_D31_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 6.5F);
            this.H2_D31_NIGHT.Name = "H2_D31_NIGHT";
            this.H2_D31_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(1, 1, 0, 0, 100F);
            this.H2_D31_NIGHT.Text = "야";
            this.H2_D31_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            this.H2_D31_NIGHT.Weight = 33D;
            this.H2_D31_NIGHT.WordWrap = false;
            // D_D31_NIGHT
            this.D_D31_NIGHT.BorderColor = System.Drawing.Color.Black;
            this.D_D31_NIGHT.Borders = DevExpress.XtraPrinting.BorderSide.All;
            this.D_D31_NIGHT.BorderWidth = 0.5F;
            this.D_D31_NIGHT.CanGrow = false;
            this.D_D31_NIGHT.DataBindings.AddRange(new DevExpress.XtraReports.UI.XRBinding[] {
            new DevExpress.XtraReports.UI.XRBinding("Text", null, "PLAN_31_NIGHT")});
            this.D_D31_NIGHT.Dpi = 100F;
            this.D_D31_NIGHT.Font = new System.Drawing.Font("맑은 고딕", 7F);
            this.D_D31_NIGHT.Name = "D_D31_NIGHT";
            this.D_D31_NIGHT.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.D_D31_NIGHT.Text = "";
            this.D_D31_NIGHT.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleRight;
            this.D_D31_NIGHT.Weight = 33D;
            this.D_D31_NIGHT.WordWrap = false;
            // R_HEAD1
            this.R_HEAD1.Cells.AddRange(new DevExpress.XtraReports.UI.XRTableCell[] {
            this.H1_LINENM,
            this.H1_ITEMID,
            this.H1_ITEMCD,
            this.H1_ITEMNM,
            this.H1_ITEMSPEC,
            this.H1_PRCNM,
            this.H1_EQMNM,
            this.H1_CT,
            this.H1_EFFI,
            this.H1_UPH,
            this.H1_ONESQTY,
            this.H1_PLANQTY,
            this.H1_GOODQTY,
            this.H1_ADDSALQTY,
            this.H1_ADDPLANQTY,
            this.H1_LEFTPLANQTY,
            this.H1_SUM_PLAN,
            this.H1_D1,
            this.H1_D2,
            this.H1_D3,
            this.H1_D4,
            this.H1_D5,
            this.H1_D6,
            this.H1_D7,
            this.H1_D8,
            this.H1_D9,
            this.H1_D10,
            this.H1_D11,
            this.H1_D12,
            this.H1_D13,
            this.H1_D14,
            this.H1_D15,
            this.H1_D16,
            this.H1_D17,
            this.H1_D18,
            this.H1_D19,
            this.H1_D20,
            this.H1_D21,
            this.H1_D22,
            this.H1_D23,
            this.H1_D24,
            this.H1_D25,
            this.H1_D26,
            this.H1_D27,
            this.H1_D28,
            this.H1_D29,
            this.H1_D30,
            this.H1_D31});
            this.R_HEAD1.Dpi = 100F;
            this.R_HEAD1.Name = "R_HEAD1";
            this.R_HEAD1.Weight = 16D;
            // R_HEAD2
            this.R_HEAD2.Cells.AddRange(new DevExpress.XtraReports.UI.XRTableCell[] {
            this.H2_LINENM,
            this.H2_ITEMID,
            this.H2_ITEMCD,
            this.H2_ITEMNM,
            this.H2_ITEMSPEC,
            this.H2_PRCNM,
            this.H2_EQMNM,
            this.H2_CT,
            this.H2_EFFI,
            this.H2_UPH,
            this.H2_ONESQTY,
            this.H2_PLANQTY,
            this.H2_GOODQTY,
            this.H2_ADDSALQTY,
            this.H2_ADDPLANQTY,
            this.H2_LEFTPLANQTY,
            this.H2_SUM_PLAN,
            this.H2_D1_DAY,
            this.H2_D1_NIGHT,
            this.H2_D2_DAY,
            this.H2_D2_NIGHT,
            this.H2_D3_DAY,
            this.H2_D3_NIGHT,
            this.H2_D4_DAY,
            this.H2_D4_NIGHT,
            this.H2_D5_DAY,
            this.H2_D5_NIGHT,
            this.H2_D6_DAY,
            this.H2_D6_NIGHT,
            this.H2_D7_DAY,
            this.H2_D7_NIGHT,
            this.H2_D8_DAY,
            this.H2_D8_NIGHT,
            this.H2_D9_DAY,
            this.H2_D9_NIGHT,
            this.H2_D10_DAY,
            this.H2_D10_NIGHT,
            this.H2_D11_DAY,
            this.H2_D11_NIGHT,
            this.H2_D12_DAY,
            this.H2_D12_NIGHT,
            this.H2_D13_DAY,
            this.H2_D13_NIGHT,
            this.H2_D14_DAY,
            this.H2_D14_NIGHT,
            this.H2_D15_DAY,
            this.H2_D15_NIGHT,
            this.H2_D16_DAY,
            this.H2_D16_NIGHT,
            this.H2_D17_DAY,
            this.H2_D17_NIGHT,
            this.H2_D18_DAY,
            this.H2_D18_NIGHT,
            this.H2_D19_DAY,
            this.H2_D19_NIGHT,
            this.H2_D20_DAY,
            this.H2_D20_NIGHT,
            this.H2_D21_DAY,
            this.H2_D21_NIGHT,
            this.H2_D22_DAY,
            this.H2_D22_NIGHT,
            this.H2_D23_DAY,
            this.H2_D23_NIGHT,
            this.H2_D24_DAY,
            this.H2_D24_NIGHT,
            this.H2_D25_DAY,
            this.H2_D25_NIGHT,
            this.H2_D26_DAY,
            this.H2_D26_NIGHT,
            this.H2_D27_DAY,
            this.H2_D27_NIGHT,
            this.H2_D28_DAY,
            this.H2_D28_NIGHT,
            this.H2_D29_DAY,
            this.H2_D29_NIGHT,
            this.H2_D30_DAY,
            this.H2_D30_NIGHT,
            this.H2_D31_DAY,
            this.H2_D31_NIGHT});
            this.R_HEAD2.Dpi = 100F;
            this.R_HEAD2.Name = "R_HEAD2";
            this.R_HEAD2.Weight = 16D;
            // R_ROW
            this.R_ROW.Cells.AddRange(new DevExpress.XtraReports.UI.XRTableCell[] {
            this.D_LINENM,
            this.D_ITEMID,
            this.D_ITEMCD,
            this.D_ITEMNM,
            this.D_ITEMSPEC,
            this.D_PRCNM,
            this.D_EQMNM,
            this.D_CT,
            this.D_EFFI,
            this.D_UPH,
            this.D_ONESQTY,
            this.D_PLANQTY,
            this.D_GOODQTY,
            this.D_ADDSALQTY,
            this.D_ADDPLANQTY,
            this.D_LEFTPLANQTY,
            this.D_SUM_PLAN,
            this.D_D1_DAY,
            this.D_D1_NIGHT,
            this.D_D2_DAY,
            this.D_D2_NIGHT,
            this.D_D3_DAY,
            this.D_D3_NIGHT,
            this.D_D4_DAY,
            this.D_D4_NIGHT,
            this.D_D5_DAY,
            this.D_D5_NIGHT,
            this.D_D6_DAY,
            this.D_D6_NIGHT,
            this.D_D7_DAY,
            this.D_D7_NIGHT,
            this.D_D8_DAY,
            this.D_D8_NIGHT,
            this.D_D9_DAY,
            this.D_D9_NIGHT,
            this.D_D10_DAY,
            this.D_D10_NIGHT,
            this.D_D11_DAY,
            this.D_D11_NIGHT,
            this.D_D12_DAY,
            this.D_D12_NIGHT,
            this.D_D13_DAY,
            this.D_D13_NIGHT,
            this.D_D14_DAY,
            this.D_D14_NIGHT,
            this.D_D15_DAY,
            this.D_D15_NIGHT,
            this.D_D16_DAY,
            this.D_D16_NIGHT,
            this.D_D17_DAY,
            this.D_D17_NIGHT,
            this.D_D18_DAY,
            this.D_D18_NIGHT,
            this.D_D19_DAY,
            this.D_D19_NIGHT,
            this.D_D20_DAY,
            this.D_D20_NIGHT,
            this.D_D21_DAY,
            this.D_D21_NIGHT,
            this.D_D22_DAY,
            this.D_D22_NIGHT,
            this.D_D23_DAY,
            this.D_D23_NIGHT,
            this.D_D24_DAY,
            this.D_D24_NIGHT,
            this.D_D25_DAY,
            this.D_D25_NIGHT,
            this.D_D26_DAY,
            this.D_D26_NIGHT,
            this.D_D27_DAY,
            this.D_D27_NIGHT,
            this.D_D28_DAY,
            this.D_D28_NIGHT,
            this.D_D29_DAY,
            this.D_D29_NIGHT,
            this.D_D30_DAY,
            this.D_D30_NIGHT,
            this.D_D31_DAY,
            this.D_D31_NIGHT});
            this.R_ROW.Dpi = 100F;
            this.R_ROW.Name = "R_ROW";
            this.R_ROW.Weight = 18D;
            // T_HEAD
            this.T_HEAD.Dpi = 100F;
            this.T_HEAD.LocationFloat = new DevExpress.Utils.PointFloat(0F, 54F);
            this.T_HEAD.Name = "T_HEAD";
            this.T_HEAD.Rows.AddRange(new DevExpress.XtraReports.UI.XRTableRow[] {
            this.R_HEAD1,
            this.R_HEAD2});
            this.T_HEAD.SizeF = new System.Drawing.SizeF(1129F, 32F);
            // T_ROW
            this.T_ROW.Dpi = 100F;
            this.T_ROW.LocationFloat = new DevExpress.Utils.PointFloat(0F, 0F);
            this.T_ROW.Name = "T_ROW";
            this.T_ROW.Rows.AddRange(new DevExpress.XtraReports.UI.XRTableRow[] {
            this.R_ROW});
            this.T_ROW.SizeF = new System.Drawing.SizeF(1129F, 18F);
            // C_PAGE
            this.C_PAGE.Dpi = 100F;
            this.C_PAGE.Font = new System.Drawing.Font("맑은 고딕", 8F);
            this.C_PAGE.Format = "{0} / {1}";
            this.C_PAGE.LocationFloat = new DevExpress.Utils.PointFloat(514.5F, 2F);
            this.C_PAGE.Name = "C_PAGE";
            this.C_PAGE.Padding = new DevExpress.XtraPrinting.PaddingInfo(2, 2, 0, 0, 100F);
            this.C_PAGE.PageInfo = DevExpress.XtraPrinting.PageInfo.NumberOfTotal;
            this.C_PAGE.SizeF = new System.Drawing.SizeF(100F, 16F);
            this.C_PAGE.TextAlignment = DevExpress.XtraPrinting.TextAlignment.MiddleCenter;
            // TopMargin
            this.TopMargin.Dpi = 100F;
            this.TopMargin.HeightF = 20F;
            this.TopMargin.Name = "TopMargin";
            this.TopMargin.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.TopMargin.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            // BottomMargin
            this.BottomMargin.Controls.AddRange(new DevExpress.XtraReports.UI.XRControl[] {
            this.C_PAGE});
            this.BottomMargin.Dpi = 100F;
            this.BottomMargin.HeightF = 20F;
            this.BottomMargin.Name = "BottomMargin";
            this.BottomMargin.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.BottomMargin.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            // PageHeader (제목 + 머리글, 장마다)
            this.PageHeader.Controls.AddRange(new DevExpress.XtraReports.UI.XRControl[] {
            this.C_TITLE,
            this.C_PERIOD,
            this.C_WRITE,
            this.T_HEAD});
            this.PageHeader.Dpi = 100F;
            this.PageHeader.HeightF = 86F;
            this.PageHeader.Name = "PageHeader";
            this.PageHeader.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.PageHeader.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            // Detail
            this.Detail.Controls.AddRange(new DevExpress.XtraReports.UI.XRControl[] {
            this.T_ROW});
            this.Detail.Dpi = 100F;
            this.Detail.HeightF = 18F;
            this.Detail.Name = "Detail";
            this.Detail.Padding = new DevExpress.XtraPrinting.PaddingInfo(0, 0, 0, 0, 100F);
            this.Detail.TextAlignment = DevExpress.XtraPrinting.TextAlignment.TopLeft;
            // R02
            this.Bands.AddRange(new DevExpress.XtraReports.UI.Band[] {
            this.TopMargin,
            this.BottomMargin,
            this.PageHeader,
            this.Detail});
            this.Dpi = 100F;
            this.Font = new System.Drawing.Font("맑은 고딕", 9F);
            this.Landscape = true;
            this.Margins = new System.Drawing.Printing.Margins(20, 20, 20, 20);
            this.PageHeight = 827;
            this.PageWidth = 1169;
            this.PaperKind = System.Drawing.Printing.PaperKind.A4;
            this.Version = "16.1";
            ((System.ComponentModel.ISupportInitialize)(this.T_HEAD)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this.T_ROW)).EndInit();
            ((System.ComponentModel.ISupportInitialize)(this)).EndInit();

        }

        #endregion

        private DevExpress.XtraReports.UI.XRLabel C_TITLE;
        private DevExpress.XtraReports.UI.XRLabel C_PERIOD;
        private DevExpress.XtraReports.UI.XRLabel C_WRITE;
        private DevExpress.XtraReports.UI.XRTableCell H1_LINENM;
        private DevExpress.XtraReports.UI.XRTableCell H2_LINENM;
        private DevExpress.XtraReports.UI.XRTableCell D_LINENM;
        private DevExpress.XtraReports.UI.XRTableCell H1_ITEMID;
        private DevExpress.XtraReports.UI.XRTableCell H2_ITEMID;
        private DevExpress.XtraReports.UI.XRTableCell D_ITEMID;
        private DevExpress.XtraReports.UI.XRTableCell H1_ITEMCD;
        private DevExpress.XtraReports.UI.XRTableCell H2_ITEMCD;
        private DevExpress.XtraReports.UI.XRTableCell D_ITEMCD;
        private DevExpress.XtraReports.UI.XRTableCell H1_ITEMNM;
        private DevExpress.XtraReports.UI.XRTableCell H2_ITEMNM;
        private DevExpress.XtraReports.UI.XRTableCell D_ITEMNM;
        private DevExpress.XtraReports.UI.XRTableCell H1_ITEMSPEC;
        private DevExpress.XtraReports.UI.XRTableCell H2_ITEMSPEC;
        private DevExpress.XtraReports.UI.XRTableCell D_ITEMSPEC;
        private DevExpress.XtraReports.UI.XRTableCell H1_PRCNM;
        private DevExpress.XtraReports.UI.XRTableCell H2_PRCNM;
        private DevExpress.XtraReports.UI.XRTableCell D_PRCNM;
        private DevExpress.XtraReports.UI.XRTableCell H1_EQMNM;
        private DevExpress.XtraReports.UI.XRTableCell H2_EQMNM;
        private DevExpress.XtraReports.UI.XRTableCell D_EQMNM;
        private DevExpress.XtraReports.UI.XRTableCell H1_CT;
        private DevExpress.XtraReports.UI.XRTableCell H2_CT;
        private DevExpress.XtraReports.UI.XRTableCell D_CT;
        private DevExpress.XtraReports.UI.XRTableCell H1_EFFI;
        private DevExpress.XtraReports.UI.XRTableCell H2_EFFI;
        private DevExpress.XtraReports.UI.XRTableCell D_EFFI;
        private DevExpress.XtraReports.UI.XRTableCell H1_UPH;
        private DevExpress.XtraReports.UI.XRTableCell H2_UPH;
        private DevExpress.XtraReports.UI.XRTableCell D_UPH;
        private DevExpress.XtraReports.UI.XRTableCell H1_ONESQTY;
        private DevExpress.XtraReports.UI.XRTableCell H2_ONESQTY;
        private DevExpress.XtraReports.UI.XRTableCell D_ONESQTY;
        private DevExpress.XtraReports.UI.XRTableCell H1_PLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell H2_PLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell D_PLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell H1_GOODQTY;
        private DevExpress.XtraReports.UI.XRTableCell H2_GOODQTY;
        private DevExpress.XtraReports.UI.XRTableCell D_GOODQTY;
        private DevExpress.XtraReports.UI.XRTableCell H1_ADDSALQTY;
        private DevExpress.XtraReports.UI.XRTableCell H2_ADDSALQTY;
        private DevExpress.XtraReports.UI.XRTableCell D_ADDSALQTY;
        private DevExpress.XtraReports.UI.XRTableCell H1_ADDPLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell H2_ADDPLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell D_ADDPLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell H1_LEFTPLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell H2_LEFTPLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell D_LEFTPLANQTY;
        private DevExpress.XtraReports.UI.XRTableCell H1_SUM_PLAN;
        private DevExpress.XtraReports.UI.XRTableCell H2_SUM_PLAN;
        private DevExpress.XtraReports.UI.XRTableCell D_SUM_PLAN;
        private DevExpress.XtraReports.UI.XRTableCell H1_D1;
        private DevExpress.XtraReports.UI.XRTableCell H2_D1_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D1_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D1_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D1_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D2;
        private DevExpress.XtraReports.UI.XRTableCell H2_D2_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D2_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D2_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D2_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D3;
        private DevExpress.XtraReports.UI.XRTableCell H2_D3_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D3_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D3_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D3_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D4;
        private DevExpress.XtraReports.UI.XRTableCell H2_D4_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D4_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D4_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D4_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D5;
        private DevExpress.XtraReports.UI.XRTableCell H2_D5_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D5_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D5_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D5_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D6;
        private DevExpress.XtraReports.UI.XRTableCell H2_D6_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D6_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D6_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D6_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D7;
        private DevExpress.XtraReports.UI.XRTableCell H2_D7_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D7_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D7_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D7_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D8;
        private DevExpress.XtraReports.UI.XRTableCell H2_D8_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D8_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D8_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D8_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D9;
        private DevExpress.XtraReports.UI.XRTableCell H2_D9_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D9_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D9_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D9_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D10;
        private DevExpress.XtraReports.UI.XRTableCell H2_D10_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D10_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D10_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D10_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D11;
        private DevExpress.XtraReports.UI.XRTableCell H2_D11_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D11_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D11_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D11_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D12;
        private DevExpress.XtraReports.UI.XRTableCell H2_D12_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D12_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D12_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D12_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D13;
        private DevExpress.XtraReports.UI.XRTableCell H2_D13_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D13_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D13_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D13_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D14;
        private DevExpress.XtraReports.UI.XRTableCell H2_D14_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D14_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D14_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D14_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D15;
        private DevExpress.XtraReports.UI.XRTableCell H2_D15_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D15_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D15_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D15_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D16;
        private DevExpress.XtraReports.UI.XRTableCell H2_D16_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D16_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D16_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D16_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D17;
        private DevExpress.XtraReports.UI.XRTableCell H2_D17_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D17_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D17_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D17_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D18;
        private DevExpress.XtraReports.UI.XRTableCell H2_D18_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D18_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D18_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D18_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D19;
        private DevExpress.XtraReports.UI.XRTableCell H2_D19_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D19_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D19_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D19_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D20;
        private DevExpress.XtraReports.UI.XRTableCell H2_D20_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D20_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D20_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D20_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D21;
        private DevExpress.XtraReports.UI.XRTableCell H2_D21_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D21_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D21_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D21_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D22;
        private DevExpress.XtraReports.UI.XRTableCell H2_D22_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D22_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D22_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D22_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D23;
        private DevExpress.XtraReports.UI.XRTableCell H2_D23_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D23_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D23_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D23_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D24;
        private DevExpress.XtraReports.UI.XRTableCell H2_D24_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D24_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D24_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D24_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D25;
        private DevExpress.XtraReports.UI.XRTableCell H2_D25_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D25_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D25_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D25_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D26;
        private DevExpress.XtraReports.UI.XRTableCell H2_D26_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D26_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D26_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D26_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D27;
        private DevExpress.XtraReports.UI.XRTableCell H2_D27_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D27_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D27_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D27_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D28;
        private DevExpress.XtraReports.UI.XRTableCell H2_D28_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D28_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D28_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D28_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D29;
        private DevExpress.XtraReports.UI.XRTableCell H2_D29_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D29_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D29_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D29_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D30;
        private DevExpress.XtraReports.UI.XRTableCell H2_D30_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D30_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D30_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D30_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell H1_D31;
        private DevExpress.XtraReports.UI.XRTableCell H2_D31_DAY;
        private DevExpress.XtraReports.UI.XRTableCell D_D31_DAY;
        private DevExpress.XtraReports.UI.XRTableCell H2_D31_NIGHT;
        private DevExpress.XtraReports.UI.XRTableCell D_D31_NIGHT;
        private DevExpress.XtraReports.UI.XRTableRow R_HEAD1;
        private DevExpress.XtraReports.UI.XRTableRow R_HEAD2;
        private DevExpress.XtraReports.UI.XRTableRow R_ROW;
        private DevExpress.XtraReports.UI.XRTable T_HEAD;
        private DevExpress.XtraReports.UI.XRTable T_ROW;
        private DevExpress.XtraReports.UI.XRPageInfo C_PAGE;
        private DevExpress.XtraReports.UI.TopMarginBand TopMargin;
        private DevExpress.XtraReports.UI.BottomMarginBand BottomMargin;
        private DevExpress.XtraReports.UI.PageHeaderBand PageHeader;
        private DevExpress.XtraReports.UI.DetailBand Detail;
    }
}
