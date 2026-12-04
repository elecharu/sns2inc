using System;
using System.Collections.Generic;
using DevExpress.XtraReports.UI;

namespace XtraRpt
{
    /// <summary>
    /// 2026-12-04 [설비고장율 현황] 웹 EQM1001_S05 [인쇄] → 지정 라인 세 탭 그래프를 한 번에 출력 (A4 가로, 탭 순서대로 이어 붙임, 전체 라인 고장현황은 S0504 따로 출력)
    /// 1) 연간 고장 목표대비 달성 S0501 (조회년도·작업장·공정·라인)
    /// 2) 설비별 고장현황 S0502, 3) 설비별 고장부위 현황 S0503 (조회기간·작업장·공정·라인)
    /// 출력할 데이터가 없는 페이지(고장부위 이력 없음 등)는 빼고 나머지만 출력
    /// </summary>
    public partial class S0500 : XtraReport
    {
        // 2026-12-04 [설비고장율 현황] Visual Studio Report Designer 호환을 위한 기본 생성자
        public S0500()
        {
            InitializeComponent();
        }

        // 2026-12-04 [설비고장율 현황] 화면 조회조건 수신 → 탭별 출력물을 만들어 한 문서로 합침
        public S0500(Dictionary<string, string> param) : this()
        {
            List<XtraReport> reports = new List<XtraReport>();
            reports.Add(new S0501(param));
            ADD(reports, () => new S0502(param));
            ADD(reports, () => new S0503(param));
            MERGE(reports);
        }

        // 출력할 데이터가 없는 탭은 빼고 추가 (조회조건 오류 등 다른 오류는 그대로 알림)
        private static void ADD(List<XtraReport> reports, Func<XtraReport> create)
        {
            try
            {
                reports.Add(create());
            }
            catch (NoDataException)
            {
            }
        }

        // 2026-12-04 [설비고장율 현황] 탭별 출력물 페이지를 이 문서에 순서대로 이어 붙임
        private void MERGE(List<XtraReport> reports)
        {
            CreateDocument();
            Pages.Clear();
            foreach (XtraReport r in reports)
            {
                r.CreateDocument();
                Pages.AddRange(r.Pages);
            }
        }

        public class MODEL_S1
        {
        }
    }

    // 2026-12-04 [설비고장율 현황] 출력할 데이터 없음 (단독 출력은 메시지 알림, 통합 출력 S0500 은 그 페이지만 뺌)
    internal class NoDataException : InvalidOperationException
    {
        public NoDataException(string message) : base(message)
        {
        }
    }
}
