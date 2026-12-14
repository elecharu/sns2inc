using System;
using System.Data;

// 설비 정기점검 등록(EQM1001_R04) 후 설비 담당자에게 두레이 승인 요청 알림 전송
//   1) EQM1001_R04 / LIST_APRV_NOTICE : 설비 담당자(MSTEQM_NOTICEEMP) 1명당 1행, 이메일 + 두레이 토큰 + 알림 내용
//   2) 담당자마다 이메일 @ 앞 계정 → 두레이 메신저 ID → 메시지 전송 (한 명이 실패해도 나머지는 전송)
// 응답: OK 전원 전송, NONE 받는 사람 없음(설비 담당자·이메일 없음), ERROR:... 실패한 담당자 있음
// 2026-12-14 받는 사람을 점검담당사번 1명에서 설비 담당자 여러 명으로 변경
public partial class DoorayNotice : BasePage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string chkrstkey = GetRequest("CHKRSTKEY");
        if (chkrstkey == "")
        {
            Response.Write("ERROR:실적키가 없습니다.");
            return;
        }

        ItsMaria maria = new ItsMaria("EQM1001_R04", "LIST_APRV_NOTICE");
        maria.AddParam("CHKRSTKEY", chkrstkey);
        maria.AddParam("CALLPRG", "EQM1001_R04");
        maria.AddParam("CALLEMP", GetSession("SESSION_USERID"));
        maria.AddParam("CALLIP", Request.UserHostAddress);
        DataSet ds = maria.CallProc(this.ConnStringCust, 120);
        if (maria.IsError)
        {
            string err = SqlGuard.SafeErrorMessage(maria.ErrMessage, ds, maria.ToString());
            Response.Write(err.StartsWith("ERROR:") ? err : "ERROR:" + err);
            return;
        }

        if (ds.Tables.Count == 0 || ds.Tables[0].Rows.Count == 0 || !ds.Tables[0].Columns.Contains("EMAIL"))
        {
            Response.Write("NONE");
            return;
        }

        DataRow row = ds.Tables[0].Rows[0];
        string text = "[설비 정기점검 승인 요청]"
                    + "\n설비 : " + row["LINENM"] + " / " + row["EQMTPNM"] + " / " + row["EQMGROUP1NM"] + " / " + row["EQMCD"] + " " + row["EQMNM"]
                    + (!row.Table.Columns.Contains("PLANYM") || row["PLANYM"].ToString() == "" ? "" : "\n계획월 : " + row["PLANYM"])
                    + "\n점검월 : " + row["YYYYMM"]
                    + "\n점검일자 : " + row["BASEDATE"]
                    + "\n점검자 : " + row["CHKEMPNM"]
                    + "\n등록일자 : " + row["RTIME"];

        // 담당자마다 전송, 실패한 담당자만 모아서 응답
        string token = row["TOKEN"].ToString();
        string fail = "";
        foreach (DataRow emp in ds.Tables[0].Rows)
        {
            string step = "계정 조회";
            try
            {
                string memberId = DoorayMessenger.FindMemberId(token, emp["EMAIL"].ToString());
                if (memberId == "")
                {
                    fail += (fail == "" ? "" : ", ") + emp["EMPNM"] + " 두레이 계정을 찾지 못했습니다";
                    continue;
                }
                step = "메시지 전송";
                DoorayMessenger.SendDirect(token, memberId, text);
            }
            catch (Exception ex)
            {
                // 두레이 오류 응답 본문(resultMessage)까지 남긴다
                string detail = ex.Message;
                System.Net.WebException wex = ex as System.Net.WebException;
                if (wex != null && wex.Response != null)
                {
                    try
                    {
                        using (System.IO.StreamReader sr = new System.IO.StreamReader(wex.Response.GetResponseStream(), System.Text.Encoding.UTF8))
                        {
                            detail += " " + sr.ReadToEnd();
                        }
                    }
                    catch { }
                }
                SqlGuard.LogEvent("DOORAY", "두레이 승인 요청 알림 실패", chkrstkey + " " + emp["EMPNM"] + " " + step + " " + detail);
                fail += (fail == "" ? "" : ", ") + emp["EMPNM"] + " 두레이 " + step + " 실패 - " + detail;
            }
        }

        Response.Write(fail == "" ? "OK" : "ERROR:" + fail);
    }
}
