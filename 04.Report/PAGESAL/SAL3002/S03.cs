// 2026-11-17 재고 입출고 조회(SAL3002_S03) [인쇄] - 생산관리팀 "일일 마감 (2공장 - 외부 재고출고나 이동이력 조회)" 양식
// 양식은 S03.Designer.cs (디자이너에서 보임). A4 가로.
//   1장 : 제목 + 조회기간 + 결재란, 2장부터 : 제목만. 머리글은 장마다 반복, 마지막에 수량 합계
// 2026-12-02 PRINTCOLS(화면 [인쇄] 팝업에서 고른 항목)만 칸으로 보이고, 프로시저가 그 항목으로 묶음. 로트번호 칸 추가
// 데이터는 프로시저 SAL3002_S03 PRINT (결과셋 1 조회기간, 결과셋 2 목록 = 화면 목록을 품목별로 합친 것. 화면은 LOT 별, 리포트는 품목별 - 2026-12-01)
using System;
using System.Collections.Generic;
using System.Data;
using DevExpress.XtraReports.UI;
using ItsLibRpt;

namespace XtraRpt
{
    public partial class S03 : XtraReport
    {
        // 디자이너용 (빈 양식)
        public S03()
        {
            InitializeComponent();

            // 디자이너에서 칸을 새로 추가해도 출력 때 칸 크기가 바뀌지 않게 잠근다
            foreach (XRLabel label in AllControls<XRLabel>())
            {
                label.CanGrow = false;
                label.CanShrink = false;
            }
        }

        // SDATE, EDATE = 조회기간 (YYYY-MM-DD)
        public S03(Dictionary<string, string> param) : this()
        {
            // 매개변수가 없으면 빈 양식만 출력 (레이아웃 확인용)
            if (param == null || !param.ContainsKey("SDATE") || !param.ContainsKey("EDATE"))
            {
                return;
            }

            // 2026-12-02 인쇄 항목 (화면 [인쇄] 팝업에서 고른 것, 쉼표 구분). 없으면 로트번호만 뺀 전부 (예전 리포트와 같음)
            string cols = param.ContainsKey("PRINTCOLS") && !string.IsNullOrEmpty(param["PRINTCOLS"])
                ? param["PRINTCOLS"] : "IODATE,CUSTNM,DOCNO,ITEMCD,ITEMNM,ITEMSPEC,TESTQTY";

            ItsMaria maria = new ItsMaria("SAL3002_S03", "PRINT");
            maria.AddParam("SDATE", param["SDATE"]);
            maria.AddParam("EDATE", param["EDATE"]);
            maria.AddParam("PRINTCOLS", cols);
            // 2026-12-09 화면 조회조건 구분·품목·LOT번호 (없으면 전체)
            maria.AddParam("GUBUN", param.ContainsKey("GUBUN") ? param["GUBUN"] : "");
            maria.AddParam("ITEMID", param.ContainsKey("ITEMID") ? param["ITEMID"] : "");
            maria.AddParam("LOTKEY", param.ContainsKey("LOTKEY") ? param["LOTKEY"] : "");
            DataSet ds = maria.CallProc();
            if (maria.IsError)
            {
                throw new InvalidOperationException(maria.ErrMessage);
            }
            if (ds == null || ds.Tables.Count < 2 || ds.Tables[0].Rows.Count == 0)
            {
                throw new InvalidOperationException("출력할 자료가 없습니다.");
            }

            C_PERIOD.Text = ds.Tables[0].Rows[0]["PERIOD"].ToString();
            ShowColumns(cols);
            this.DataSource = ds.Tables[1];
        }

        // 2026-12-02 고르지 않은 항목 칸(머리글·줄·합계)을 빼고, 뺀 폭은 품목명 칸에 (품목명도 빠지면 거래처명, 그것도 빠지면 구분)
        //   구분·수량은 늘 보임. 양식은 디자이너에 모든 칸을 그려 두고 여기서는 빼기만 함
        private void ShowColumns(string cols)
        {
            HashSet<string> on = new HashSet<string>(cols.Split(','));
            string[] keys = { "IODATE", "CUSTNM", "DOCNO", "ITEMCD", "ITEMNM", "ITEMSPEC", "LOTKEY", "TESTQTY" };
            XRTableCell[][] cells = {
                new[] { H_IODATE, D_IODATE, F_IODATE }, new[] { H_CUSTNM, D_CUSTNM, F_CUSTNM },
                new[] { H_DOCNO, D_DOCNO, F_DOCNO }, new[] { H_ITEMCD, D_ITEMCD, F_ITEMCD },
                new[] { H_ITEMNM, D_ITEMNM, F_ITEMNM }, new[] { H_ITEMSPEC, D_ITEMSPEC, F_ITEMSPEC },
                new[] { H_LOTKEY, D_LOTKEY, F_LOTKEY }, new[] { H_TESTQTY, D_TESTQTY, F_TESTQTY } };

            XRTableCell[] wide = on.Contains("ITEMNM") ? cells[4] : on.Contains("CUSTNM") ? cells[1] : new[] { H_GUBUN, D_GUBUN, F_GUBUN };

            T_HEAD.BeginInit(); T_ROW.BeginInit(); T_SUM.BeginInit();
            for (int k = 0; k < keys.Length; k++)
            {
                if (on.Contains(keys[k])) continue;
                for (int r = 0; r < 3; r++)
                {
                    wide[r].Weight += cells[k][r].Weight;            // 표 전체 폭은 그대로
                    cells[k][r].Row.Cells.Remove(cells[k][r]);
                }
            }
            T_HEAD.EndInit(); T_ROW.EndInit(); T_SUM.EndInit();
        }
    }
}
