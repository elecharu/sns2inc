// 2026-12-07 [출하검사 등록] 출하성적서를 출하계획의 거래처·고객에 맞는 양식으로 만든다. Program.cs 가 R01 요청을 여기로 넘긴다.
// 양식(클래스)
//   R01    한글 갑지 (씨티알모빌리티, 이원정공_경창산업, 그 밖의 모든 거래처의 기본 양식)
//   R02    영문 단일 표 (STELLANTIS, BPC)
//   R03/04 현대·기아 UF-PJ-00101 갑지+을지 (이원정공_HMC, 일진하이솔루스, 동희하이테크)
//   R05/06 GM INSPECTION REPORT(A) 갑지 + DIMENSIONAL REPORT
// 한 번에 여러 검사를 출력하면 검사마다 양식을 정해 한 PDF 에 장을 이어 붙인다.
// 새 거래처 양식을 정하려면 FormOf 의 키워드 표만 고치면 된다. (거래처명 CUSTNM, 고객명 ENDCUSTNM 에서 글자를 찾는다)
using System;
using System.Collections.Generic;
using System.Data;
using System.Text.RegularExpressions;
using DevExpress.XtraReports.UI;
using ItsLibRpt;

namespace XtraRpt
{
    internal static class ReportFactory
    {
        public static XtraReport Build(Dictionary<string, string> param)
        {
            // 매개변수가 없으면 빈 양식만 출력 (레이아웃 확인용)
            if (param == null || !param.ContainsKey("SALOUTPLANKEYS") || param["SALOUTPLANKEYS"] == "")
            {
                return new R01(param);
            }

            string[] keys = param["SALOUTPLANKEYS"].Split(new char[] { ',' }, StringSplitOptions.RemoveEmptyEntries);

            XtraReport result = null;
            foreach (string key in keys)
            {
                DataSet ds = GetData(key);
                foreach (XtraReport page in CreatePages(ds, key))
                {
                    page.CreateDocument();
                    if (result == null)
                    {
                        result = page;
                    }
                    else
                    {
                        result.Pages.AddRange(page.Pages);
                    }
                }
            }
            return result;
        }

        private static DataSet GetData(string saloutPlanKey)
        {
            ItsMaria maria = new ItsMaria("TQM1002_R01", "PRINT");
            maria.AddParam("SALOUTPLANKEY", saloutPlanKey);
            DataSet ds = maria.CallProc();
            if (maria.IsError)
            {
                throw new InvalidOperationException(maria.ErrMessage);
            }

            if (ds == null || ds.Tables.Count < 2 || ds.Tables[0].Rows.Count == 0)
            {
                throw new InvalidOperationException("출력할 출하검사가 없습니다. 출하계획키: " + saloutPlanKey);
            }
            return ds;
        }

        private static List<XtraReport> CreatePages(DataSet ds, string key)
        {
            switch (FormOf(ds.Tables[0].Rows[0]))
            {
                case "R02": return R02.Create(ds);
                case "R03": return R03.Create(ds);
                case "R05": return R05.Create(ds);
                default:
                    Dictionary<string, string> one = new Dictionary<string, string>();
                    one["SALOUTPLANKEYS"] = key;
                    List<XtraReport> pages = new List<XtraReport>();
                    pages.Add(new R01(one));
                    return pages;
            }
        }

        /// 거래처명·고객명으로 양식(첫 장 클래스)을 정한다. 어디에도 해당하지 않으면 기본 양식 R01
        private static string FormOf(DataRow head)
        {
            string cust = RptCommon.Value(head, "CUSTNM").ToUpper();
            string end = RptCommon.Value(head, "ENDCUSTNM").ToUpper();
            string both = cust + "|" + end;

            if (both.Contains("STELLANTIS") || both.Contains("스텔란티스") || Regex.IsMatch(both, @"(^|[^A-Z])BPC([^A-Z]|$)"))
            {
                return "R02";
            }
            if (Regex.IsMatch(both, @"(^|[^A-Z])GM([^A-Z]|$)") || both.Contains("GENERAL MOTORS") || both.Contains("지엠"))
            {
                return "R05";
            }
            if (both.Contains("경창"))
            {
                return "R01";   // 이원정공_경창산업
            }
            if (both.Contains("이원정공") || both.Contains("일진") || both.Contains("동희"))
            {
                return "R03";   // 이원정공_HMC (고객 경창산업이면 위에서 R01), 일진하이솔루스, 동희하이테크
            }
            return "R01";
        }
    }
}
