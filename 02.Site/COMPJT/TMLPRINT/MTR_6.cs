using System;
using System.Data;
using DevExpress.XtraReports.UI;
using DevExpress.XtraPrinting;

namespace TMLPRINT
{
    /// <summary>
    /// // 2026-12-04 [납품등록] 납품 공정이동표. 납품 LOT 1개당 1장, A4 세로
    /// dt 열: ITEMCD, ITEMNM, HEATNO, CUSTNM(거래처), WARENM(입고창고), PRINTDATE(납품일자), EMPNM(등록자), REGTIME(등록일),
    ///        LOTKEY, UNITNM, LOTQTY(납품수량), BOXQTY(박스 내 수량), PRINTEMPNM(출력자), PRINTTIME(출력시각)
    /// isPaid = true 면 유상사급 : 제목 아래 "유상사급" 줄, 박스 내 수량 칸 없음 (TML1010_R01 유상사급 납품등록)
    /// isPaid = false 면 원자재·상품 납품 (TML1010_R07)
    /// 양식은 MTR_6.Designer.cs. 여기는 유상사급 여부에 따른 칸 조정과 데이터 연결만
    /// </summary>
    public partial class MTR_6 : XtraReport
    {
        // VS 리포트 디자이너가 열 수 있게 매개변수 없는 생성자를 둔다
        public MTR_6()
        {
            InitializeComponent();
        }

        public MTR_6(DataTable dt, bool isPaid) : this()
        {
            this.lbl_TEST.Visible = TestMark.On();   // 2026-12-16 신정수 병행가동 동안 제목 위 "( 테 스 트 용 )" (공통코드 GLOBAL/TESTPRINT REF01 = Y)

            // 맨 아래 출력자 출력시각 (출력자 + 출력시각, 열이 없으면 현재 시각)
            DataTable data = dt.Copy();
            data.Columns.Add("PRINTLINE", typeof(string));
            foreach (DataRow r in data.Rows)
            {
                string emp = data.Columns.Contains("PRINTEMPNM") && r["PRINTEMPNM"] != DBNull.Value ? r["PRINTEMPNM"].ToString() : "";
                string time = data.Columns.Contains("PRINTTIME") && r["PRINTTIME"] != DBNull.Value ? r["PRINTTIME"].ToString() : DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
                r["PRINTLINE"] = (emp + " " + time).Trim();
            }
            this.DataSource = data;

            if (isPaid)
            {
                // 유상사급 : 제목 아래 "유상사급" 줄만큼 머리·바코드·LOT 표를 내리고, 박스 내 수량 칸을 뺀다
                const float subHeight = 45F;
                this.lbl_SUB.Visible = true;
                this.tbl_HEAD.TopF += subHeight;
                this.bar_LOTKEY.TopF += subHeight;
                this.tbl_LOT.TopF += subHeight;

                this.tbl_LOT_R1.Cells.Remove(this.H_BOXQTY);
                this.tbl_LOT_R2.Cells.Remove(this.C_BOXQTY);
                this.H_LOTKEY.Weight = 400D;
                this.C_LOTKEY.Weight = 400D;
                this.H_UNITNM.Weight = 140D;
                this.C_UNITNM.Weight = 140D;
                this.H_QTY.Weight = 187D;
                this.C_QTY.Weight = 187D;
            }
        }

        // 확인창·미리보기 없이 지정한 프린터로 바로 인쇄
        public void PrintDirect(string printerName)
        {
            this.ShowPrintMarginsWarning = false;
            this.ShowPrintStatusDialog = false;
            this.CreateDocument();
            PrintToolBase tool = new PrintToolBase(this.PrintingSystem);
            tool.Print(printerName);
        }
    }
}
