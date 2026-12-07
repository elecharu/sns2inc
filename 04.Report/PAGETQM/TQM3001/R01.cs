// 2026-11-10 [CLAIM 통보서] 협력사 클레임등록(TQM3001_R01)에서 선택한 협력사·발생월의 클레임 (세로 A4 2장)
// 2026-11-16 여러 협력사(CUSTCD 쉼표 구분)를 한 번에 출력 (클레임마다 2장)
// 양식은 R01.Designer.cs (디자이너에서 보임). 1장 공문서, 2장 산출내역서.
// 여기서는 C_ 로 시작하는 칸에 이름으로 값만 넣는다. 발생 손실 비용만 채우고
// 2026-11-10 에는 발생 손실 비용만 채웠으나, 2026-12-07 CLAIM 엑셀 양식 기준으로 적용단가·불량금액·제반비용·예정금액,
// 이의제기(신청금액·기준단가·분담률·인정수량)·인정금액·확정금액, 제반비용 산출표(8줄)·임율, 결재란 검토를 채운다.
// 새 칸 이름은 양식(R01.Designer.cs)에 그 이름의 XRLabel 이 있어야 찍힌다. 없는 칸은 조용히 건너뛴다.
//   2장 품목 줄(n=1..17): C_P2_n_APPLYPRICE·BADAMT·OBJAMT·BASEPRICE·SHARERATE·ACPTQTY·ACPTAMT·CONFAMT  (기존 _ETCAMT=제반비용, _AMT=예정금액)
//   2장 합계: C_P2_SUM_BADAMT·SUM_ETCAMT·SUM_AMT(예정)·SUM_ACPTAMT·SUM_CONFAMT
//   제반비용 산출표(n=1..8): C_COST_n_QTY·RATIO·PRICE·AMT, 총합계 C_COST_SUM_AMT, 임율 C_RATE_IND·C_RATE_SORT·C_VALADD
//   결재란 검토: C_P1_SIGN_REVEMPNM, C_P2_SIGN_REVEMPNM
using System;
using System.Collections.Generic;
using System.Data;
using DevExpress.XtraReports.UI;
using ItsLibRpt;

namespace XtraRpt
{
    public partial class R01 : XtraReport
    {
        private const int ItemRowCount = 17;   // 품목 줄 수 (양식 고정)

        // 디자이너용 (빈 양식)
        public R01()
        {
            InitializeComponent();

            // 디자이너에서 칸을 새로 추가해도 출력 때 칸 크기가 바뀌지 않게 잠근다
            foreach (XRLabel label in AllControls<XRLabel>())
            {
                label.CanGrow = false;
                label.CanShrink = false;
            }
        }

        // CUSTCD = 귀책처코드 (쉼표 구분, 여러 개면 클레임마다 2장씩 한 PDF 에 이어 붙인다, 2026-11-16 사용자 요청)
        public R01(Dictionary<string, string> param) : this()
        {
            // 매개변수가 없으면 빈 양식만 출력 (레이아웃 확인용)
            if (param == null || !param.ContainsKey("SMONTH") || !param.ContainsKey("CUSTCD") || param["CUSTCD"] == "")
            {
                return;
            }

            string[] custCds = param["CUSTCD"].Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);

            // 첫 클레임은 이 리포트에, 나머지 클레임은 따로 만들어 장을 이어 붙인다 (TQM2001 공정이동표와 같은 방식)
            FillReport(GET_DATA(param["SMONTH"], custCds[0]));
            this.CreateDocument();

            for (int i = 1; i < custCds.Length; i++)
            {
                R01 claim = new R01();
                claim.FillReport(GET_DATA(param["SMONTH"], custCds[i]));
                claim.CreateDocument();
                this.Pages.AddRange(claim.Pages);
            }
        }

        private DataSet GET_DATA(string smonth, string custCd)
        {
            ItsMaria maria = new ItsMaria("TQM3001_R01", "PRINT");
            maria.AddParam("SMONTH", smonth);
            maria.AddParam("CUSTCD", custCd);
            DataSet ds = maria.CallProc();
            if (maria.IsError)
            {
                throw new InvalidOperationException(maria.ErrMessage);
            }

            if (ds == null || ds.Tables.Count < 3 || ds.Tables[0].Rows.Count == 0)
            {
                throw new InvalidOperationException("출력할 클레임이 없습니다. 귀책처: " + custCd);
            }

            return ds;
        }

        private void FillReport(DataSet ds)
        {
            DataRow head = ds.Tables[0].Rows[0];
            foreach (string field in new string[] { "EMPNM", "DOCDATE_TXT", "DOCNO", "RECVNM", "REFNM", "TITLE", "PERIOD" })
            {
                SetCell("C_" + field, Value(head, field));
            }
            SetCell("C_RECVNM_P2", Value(head, "RECVNM"));

            // 결재란: 작성(담당) = 담당자명, 승인 = 승인자명 (승인 안 된 클레임이면 빈칸)
            SetCell("C_P1_SIGN_EMPNM", Value(head, "EMPNM"));
            SetCell("C_P1_SIGN_APRVEMPNM", Value(head, "APRVEMPNM"));
            SetCell("C_P2_SIGN_EMPNM", Value(head, "EMPNM"));
            SetCell("C_P2_SIGN_APRVEMPNM", Value(head, "APRVEMPNM"));
            SetCell("C_P1_SIGN_REVEMPNM", Value(head, "REVEMPNM"));   // 검토
            SetCell("C_P2_SIGN_REVEMPNM", Value(head, "REVEMPNM"));
            SetCell("C_RATE_IND", NumBlank(Dec(head, "RATE_IND")));
            SetCell("C_RATE_SORT", NumBlank(Dec(head, "RATE_SORT")));
            SetCell("C_VALADD", NumBlank(Dec(head, "VALADD")));
            SetCell("C_PLANDATE", "■ 예정일자 : " + Value(head, "PLANDATE_TXT"));
            SetCell("C_CONFDATE", "□ 확정일자 : " + Value(head, "CONFDATE_TXT"));
            SetCell("C_OBJTEXT", "      내역 참조하시고 본 건에 대한 이의사항이 있으시면 " + Value(head, "OBJDATE_MD") + " 限 서면 제출하여 주시기 바랍니다.");

            DataTable items = ds.Tables[1];
            if (items.Rows.Count > ItemRowCount)
            {
                throw new InvalidOperationException("품목이 " + ItemRowCount + "개를 넘어 양식에 다 들어가지 않습니다. (품목 " + items.Rows.Count + "개)");
            }

            decimal sumQty = 0;
            decimal sumAmt = 0;
            for (int i = 0; i < items.Rows.Count; i++)
            {
                DataRow r = items.Rows[i];
                int n = i + 1;
                decimal qty = Dec(r, "CLAIMQTY");
                decimal amt = Dec(r, "CLAIMAMT");
                sumQty += qty;
                sumAmt += amt;

                // 1장 공문서: CLAIM 상세 내역
                SetCell("C_P1_" + n + "_ITEMCD", Value(r, "ITEMCD"));
                SetCell("C_P1_" + n + "_ITEMNM", Value(r, "ITEMNM"));
                SetCell("C_P1_" + n + "_BADCONT", Value(r, "BADCONT"));
                SetCell("C_P1_" + n + "_QTY", Num(qty));
                SetCell("C_P1_" + n + "_AMT", Num(amt));

                // 2장 산출내역서: 발생 손실 비용
                SetCell("C_P2_" + n + "_ITEMCD", Value(r, "ITEMCD"));
                SetCell("C_P2_" + n + "_ITEMNM", Value(r, "ITEMNM"));
                SetCell("C_P2_" + n + "_BADCONT", Value(r, "BADCONT"));
                SetCell("C_P2_" + n + "_QTY", Num(qty));
                SetCell("C_P2_" + n + "_INPRICE", NumBlank(Dec(r, "INPRICE")));
                SetCell("C_P2_" + n + "_MFGPRICE", NumBlank(Dec(r, "MFGPRICE")));
                SetCell("C_P2_" + n + "_SALEPRICE", NumBlank(Dec(r, "SALEPRICE")));
                SetCell("C_P2_" + n + "_ETCAMT", NumBlank(Dec(r, "ETCAMT")));
                SetCell("C_P2_" + n + "_AMT", Num(amt));
                SetCell("C_P2_" + n + "_APPLYPRICE", NumBlank(Dec(r, "APPLYPRICE")));
                SetCell("C_P2_" + n + "_BADAMT", NumBlank(Dec(r, "BADAMT")));
                SetCell("C_P2_" + n + "_OBJAMT", NumBlank(Dec(r, "OBJAMT")));
                SetCell("C_P2_" + n + "_BASEPRICE", NumBlank(Dec(r, "BASEPRICE")));
                SetCell("C_P2_" + n + "_SHARERATE", NumBlank(Dec(r, "SHARERATE")));
                SetCell("C_P2_" + n + "_ACPTQTY", NumBlank(Dec(r, "ACPTQTY")));
                SetCell("C_P2_" + n + "_ACPTAMT", NumBlank(Dec(r, "ACPTAMT")));
                SetCell("C_P2_" + n + "_CONFAMT", Num(Dec(r, "CONFAMT")));
            }

            SetCell("C_P1_SUM_QTY", Num(sumQty));
            SetCell("C_P1_SUM_AMT", Num(sumAmt));
            SetCell("C_P2_SUM_QTY", Num(sumQty));
            SetCell("C_P2_SUM_AMT", Num(sumAmt));
            SetCell("C_P2_SUM_BADAMT", Num(Dec(head, "BADTOT")));
            SetCell("C_P2_SUM_ETCAMT", Num(Dec(head, "ETCTOT")));
            SetCell("C_P2_SUM_ACPTAMT", NumBlank(Dec(head, "ACPTTOT")));
            SetCell("C_P2_SUM_CONFAMT", Num(Dec(head, "CONFTOT")));

            // 제반비용 산출표 (결과셋 3, 8줄)
            foreach (DataRow c in ds.Tables[2].Rows)
            {
                string n = Value(c, "COSTSEQ");
                SetCell("C_COST_" + n + "_QTY", NumBlank(Dec(c, "QTY")));
                SetCell("C_COST_" + n + "_RATIO", NumBlank(Dec(c, "RATIO")));
                SetCell("C_COST_" + n + "_PRICE", NumBlank(Dec(c, "PRICE")));
                SetCell("C_COST_" + n + "_AMT", NumBlank(Dec(c, "AMT")));
            }
            SetCell("C_COST_SUM_AMT", Num(Dec(head, "ETCTOT")));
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
            if (!row.Table.Columns.Contains(columnName) || row.IsNull(columnName))
            {
                return string.Empty;
            }
            return row[columnName].ToString();
        }

        private static decimal Dec(DataRow row, string columnName)
        {
            decimal d;
            return decimal.TryParse(Value(row, columnName), out d) ? d : 0;
        }

        // 천 단위 쉼표, 불필요한 소수 0 제거 (2519.20000000 → 2,519.2)
        private static string Num(decimal d)
        {
            return d.ToString("#,##0.########");
        }

        // 단가·제반비용은 0 이면 빈칸
        private static string NumBlank(decimal d)
        {
            return d == 0 ? "" : Num(d);
        }
    }
}
