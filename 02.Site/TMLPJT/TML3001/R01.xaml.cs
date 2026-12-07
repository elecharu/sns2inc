using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Data;
using ITSLIB;
using DevExpress.Xpf.Grid;

namespace TML3001
{
    /// <summary>
    /// // 2026-11-11 [불량 양품전환] 부적합 판정이 재작업(REWORK)인 불량재고를 사내 재작업 후 양품창고로 재고이동
    /// 출고창고 = 재공불량(04S130_N)·제품불량(04S230_N), 입고창고 = 재공품(04S131_N)·제품(04S200_N) (짝은 자유 선택)
    /// LOT 바코드 스캔 (후처리 안 된 재작업 판정이 있는 재고만) → 이동량 = 재작업 판정수량 합 (고칠 수 없음) → [등록]
    /// 등록하면 재고이동(IO_MOVELOT_WARE, 입출고구분 02) 후 그 재작업 판정을 후처리 완료로 바꾼다 (프로시저 TML3001_R01)
    /// 재작업 이력은 남기지 않고 ERP 로도 보내지 않는다.
    /// 2026-11-12 탭 추가: [등록] = 위 내용, [조회] = 양품전환 이력 조회 (이동일자 기간) · 체크한 LOT 행 삭제 (재고 원복 + 재작업 판정 후처리 취소)
    /// 2026-12-07 재작업 흐름 변경: 위 재고이동 대신, 품질팀이 부적합 판정등록(TQM2001_R01)에서 지정한 재작업 대상(TQMREWORK)을
    ///            재작업 완료로 표시만 한다 (재고이동 없음, 재공불량창고 04S130_N 고정, 출고·입고창고 없앰)
    ///            [조 회] 로 재작업 대상을 불러 체크하거나, 바코드 스캔 (목록에 있으면 체크, 없으면 대상인지 확인해서 추가) → [등 록]
    ///            [삭 제] 탭 = 재작업 완료 이력 (작업일자 기간) · 체크한 행 완료 취소 (품질팀 판정 전만)
    /// </summary>
    public partial class R01 : ITSLIB.ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel();
        ItsModelGrid MODEL_G1 = new ItsModelGrid();
        ItsModelPanel MODEL_S2 = new ItsModelPanel();   // [조회] 탭 조회조건
        ItsModelGrid MODEL_G2 = new ItsModelGrid();     // [조회] 탭 양품전환 이력

        public R01()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.InitData();

            MODEL_G1.Binding(GRID_G1);
            MODEL_G1.InitData();

            MODEL_S2.Binding(PANEL_S2);
            MODEL_S2.InitData();

            MODEL_G2.Binding(GRID_G2);
            MODEL_G2.InitData();
        }

        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            MODEL_S1.SetValue("WORKDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S1.SetValue("SCANLOT", "");

            // 작업자 기본값 = 로그인 사원. 공통 Pop 은 자기 Loaded 에서 필드명을 잡으므로 그 전에 값을 넣으면
            // 'SetPopInfo GPCD is empty' 오류 → Pop 로드 뒤에 넣음 (TML1030 R01 과 같게)
            if (pop_EMPCD.FieldName != "")
            {
                SetDefaultEmp(null, null);
            }
            else
            {
                pop_EMPCD.Loaded += SetDefaultEmp;
            }

            MODEL_S2.SetValue("SDATE", DateTime.Now.ToString("yyyy-MM-dd"));
            MODEL_S2.SetValue("EDATE", DateTime.Now.ToString("yyyy-MM-dd"));

            SearchRework();
            txt_BARCODE.Focus();
        }

        // 작업자 기본값(로그인 사원) 넣기
        private void SetDefaultEmp(object sender, RoutedEventArgs e)
        {
            pop_EMPCD.Loaded -= SetDefaultEmp;
            MODEL_S1.SetValue("EMPCD", (ItsMemberShip.EMPCD ?? "").Trim());
        }

        // [등록] 탭 재작업 대상 조회 (체크는 모두 풀린 채로)
        private void SearchRework()
        {
            ItsMaria.Set("TML3001_R01", "LIST_REWORK");
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_G1.SetData(ds.Tables[0]);
            for (int i = 0; i < MODEL_G1.ModelCount; i++)
            {
                MODEL_G1.SetChecked(i, false);
            }
        }

        // [삭제] 탭 재작업 완료 이력 조회
        private void SearchDone()
        {
            ItsMaria.Set("TML3001_R01", "LIST_DONE");
            ItsMaria.AddModel(MODEL_S2);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }

            MODEL_G2.SetData(ds.Tables[0]);
        }

        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            // 재작업 대상 조회
            if (commandName == "SEARCH_REWORK")
            {
                SearchRework();
                txt_BARCODE.Focus();
            }
            // 체크 모두 풀기
            else if (commandName == "CLEAR_SCAN")
            {
                for (int i = 0; i < MODEL_G1.ModelCount; i++)
                {
                    MODEL_G1.SetChecked(i, false);
                }
                MODEL_S1.SetValue("SCANLOT", "");
                txt_BARCODE.Focus();
            }
            // 재작업 완료 등록
            else if (commandName == "DONE_REWORK")
            {
                if (MODEL_S1.GetText("WORKDATE") == "")
                {
                    ShowMessageBox("", "작업일자를 선택하세요.");
                    return;
                }
                if (MODEL_S1.GetText("EMPCD") == "")
                {
                    ShowMessageBox("", "작업자를 선택하세요.");
                    return;
                }

                int cnt = 0;
                decimal totQty = 0;
                for (int i = 0; i < MODEL_G1.ModelCount; i++)
                {
                    if (!MODEL_G1.IsChecked(i)) continue;
                    cnt++;
                    totQty += MODEL_G1.GetDecimal(i, "REWORKQTY");
                }
                if (cnt == 0)
                {
                    ShowMessageBox("", "재작업을 마친 LOT 를 체크하거나 바코드를 스캔하세요.");
                    return;
                }

                ShowMessageBox(commandName, MODEL_S1.GetText("WORKDATE") + " 일자로 LOT " + cnt + "개, 총 " + totQty.ToString("#,0") + " 을(를) 재작업 완료로 등록하시겠습니까?");
            }
            // [삭제] 탭 조회
            else if (commandName == "SEARCH_DONE")
            {
                if (MODEL_S2.GetText("SDATE") == "" || MODEL_S2.GetText("EDATE") == "")
                {
                    ShowMessageBox("", "작업일자를 선택하세요.");
                    return;
                }

                SearchDone();
            }
            // [삭제] 탭 완료 취소 (체크한 행)
            else if (commandName == "CANCEL_DONE")
            {
                int cnt = 0;
                for (int i = 0; i < MODEL_G2.ModelCount; i++)
                {
                    if (MODEL_G2.IsChecked(i)) cnt++;
                }
                if (cnt == 0)
                {
                    ShowMessageBox("", "완료 취소할 이력을 체크하세요.");
                    return;
                }

                ShowMessageBox(commandName, "재작업 완료 " + cnt + "건을 취소하시겠습니까?\n(재작업 대상으로 되돌립니다. 품질팀이 판정한 로트는 취소할 수 없습니다)");
            }
        }

        public override void EventMessageResult(string commandName)
        {
            base.EventMessageResult(commandName);

            if (commandName == "DONE_REWORK")
            {
                ItsMaria.Set("TML3001_R01", "DONE_REWORK");
                ItsMaria.AddOne("WORKDATE", MODEL_S1.GetText("WORKDATE"));
                ItsMaria.AddOne("EMPCD", MODEL_S1.GetText("EMPCD"));
                for (int i = 0; i < MODEL_G1.ModelCount; i++)
                {
                    if (!MODEL_G1.IsChecked(i)) continue;

                    ItsMaria.AddList("REWORKKEY_LIST", MODEL_G1.GetText(i, "REWORKKEY"));
                    ItsMaria.AddList("REMARK_LIST", MODEL_G1.GetText(i, "REMARK"));
                }
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                MODEL_S1.SetValue("SCANLOT", "");
                ShowMessageBox("", "재작업 완료로 등록되었습니다. (LOT " + ItsData.GetText(ds.Tables[0], 0, "DONECNT") + "개)");
                SearchRework();
                txt_BARCODE.Focus();
            }
            else if (commandName == "CANCEL_DONE")
            {
                ItsMaria.Set("TML3001_R01", "CANCEL_DONE");
                for (int i = 0; i < MODEL_G2.ModelCount; i++)
                {
                    if (!MODEL_G2.IsChecked(i)) continue;

                    ItsMaria.AddList("REWORKKEY_LIST", MODEL_G2.GetText(i, "REWORKKEY"));
                }
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    ShowMessageBox("", ItsMaria.ErrMessage);
                    return;
                }

                ShowMessageBox("", "완료 취소되었습니다. (" + ItsData.GetText(ds.Tables[0], 0, "DELCNT") + "건)");
                SearchDone();
                SearchRework();
            }
        }

        // 바코드 스캔 (스캐너가 Enter 를 붙여 보냄): 목록에 있으면 체크, 없으면 재작업 대상인지 확인해서 체크된 채로 추가
        private void Text_KeyDown(object sender, KeyEventArgs e)
        {
            if (e.Key != Key.Enter) return;

            string lotKey = MODEL_S1.GetText("SCANLOT").Trim();
            MODEL_S1.SetValue("SCANLOT", "");
            if (lotKey == "") return;

            for (int i = 0; i < MODEL_G1.ModelCount; i++)
            {
                if (MODEL_G1.GetText(i, "LOTKEY") == lotKey)
                {
                    MODEL_G1.SetChecked(i, true);
                    MODEL_G1.SelectRow(i);
                    txt_BARCODE.Focus();
                    return;
                }
            }

            ItsMaria.Set("TML3001_R01", "SCAN_REWORK");
            ItsMaria.AddOne("SCANLOT", lotKey);
            DataSet ds = ItsMaria.Call();
            if (ItsMaria.IsError)
            {
                ShowMessageBox("", ItsMaria.ErrMessage);
                return;
            }
            if (ds.Tables[0].Rows.Count == 0) return;

            // 조회 뒤에 지정된 대상이면 목록에 없으므로 추가 (스캔한 줄은 체크)
            if (MODEL_G1.ModelCount == 0)
            {
                MODEL_G1.SetData(ds.Tables[0]);
                MODEL_G1.SetChecked(0, true);
            }
            else
            {
                MODEL_G1.AddRow(ds.Tables[0]);
            }

            txt_BARCODE.Focus();
        }
    }
}
