// 2026-12-07 [출하검사 등록] 출하성적서를 출하계획의 거래처·고객에 맞는 양식으로 만든다. Program.cs 가 R01 요청을 여기로 넘긴다.
// 2026-12-08 거래처 판정을 이름 키워드에서 거래처코드로 바꾸고, 이원정공은 화면에서 고른 양식(EWJFORM)을 따른다.
// 양식(클래스)
//   R01    한글 갑지 (씨티알모빌리티, 이원정공_경창산업, 그 밖의 모든 거래처의 기본 양식)
//   R02    영문 단일 표 (STELLANTIS, BPC)
//   R03/04 현대·기아 UF-PJ-00101 갑지+을지 (이원정공_HMC, 일진하이솔루스, 동희하이테크)
//   R05/06 GM INSPECTION REPORT(A) 갑지 + DIMENSIONAL REPORT
// 한 번에 여러 검사를 출력하면 검사마다 양식을 정해 한 PDF 에 장을 이어 붙인다.
// 새 거래처 양식을 정하려면 FormOf 의 거래처코드 표만 고치면 된다. (거래처코드 CUSTCD, 고객코드 ENDCUSTCD)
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

            string ewjForm = param.ContainsKey("EWJFORM") ? param["EWJFORM"] : "";   // 이원정공 양식 (R01 경창산업 / R03 HMC)

            XtraReport result = null;
            foreach (string key in keys)
            {
                DataSet ds = GetData(key);
                foreach (XtraReport page in CreatePages(ds, key, ewjForm))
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

        private static List<XtraReport> CreatePages(DataSet ds, string key, string ewjForm)
        {
            switch (FormOf(ds.Tables[0].Rows[0], ewjForm))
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

        /// 2026-12-08 거래처코드(MSTCUST.CUSTCD)로 양식(첫 장 클래스)을 정한다. 출하계획의 거래처 → 고객 순으로 찾고, 어디에도 해당하지 않으면 기본 양식 R01
        ///   2023071800 STELLANTIS → R02 / 2023071801 GM → R05 / 3128171009 동희하이테크·4028198956 일진하이솔루스 → R03 / 20001814 씨티알모빌리티 → R01
        ///   6218114635 이원정공은 양식이 둘(R01 경창산업, R03 HMC)이라 화면에서 고른 EWJFORM 값을 따른다 (없으면 R03)
        private static string FormOf(DataRow head, string ewjForm)
        {
            string[] codes = { RptCommon.Value(head, "CUSTCD").Trim(), RptCommon.Value(head, "ENDCUSTCD").Trim() };
            foreach (string code in codes)
            {
                switch (code)
                {
                    case "2023071800": return "R02";   // STELLANTIS
                    case "2023071801": return "R05";   // GM
                    case "3128171009": return "R03";   // 동희하이테크
                    case "4028198956": return "R03";   // 일진하이솔루스
                    case "20001814": return "R01";     // 씨티알모빌리티
                    case "6218114635": return ewjForm == "R01" ? "R01" : "R03";   // 이원정공 (화면에서 선택)
                }
            }

            // BPC 는 거래처코드를 아직 받지 못해 이름으로 찾는다 (코드를 받으면 위 표로 옮길 것)
            string both = (RptCommon.Value(head, "CUSTNM") + "|" + RptCommon.Value(head, "ENDCUSTNM")).ToUpper();
            if (Regex.IsMatch(both, @"(^|[^A-Z])BPC([^A-Z]|$)"))
            {
                return "R02";
            }
            return "R01";
        }
    }
}
