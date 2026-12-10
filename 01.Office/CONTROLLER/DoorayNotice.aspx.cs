using System;
using System.Data;

// 설비 정기점검 등록(EQM1001_R04) 후 설비 점검담당자에게 두레이 승인 요청 알림 전송
//   1) EQM1001_R04 / LIST_APRV_NOTICE : 점검담당사번(MSTEQM.EMPCD) 이메일 + 두레이 토큰 + 알림 내용
//   2) 이메일 @ 앞 계정 → 두레이 메신저 ID → 메시지 전송
// 응답: OK 전송, NONE 받는 사람 없음(점검담당사번·이메일 없음), ERROR:... 실패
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
                    + "\n등록자 : " + row["REGEMPNM"] + " (" + row["RTIME"] + ")"
                    + "\n설비점검 이력(EQM1001_S04)에서 승인해주세요.";

        string step = "계정 조회";
        try
        {
            string token = row["TOKEN"].ToString();
            string memberId = DoorayMessenger.FindMemberId(token, row["EMAIL"].ToString());
            if (memberId == "")
            {
                Response.Write("ERROR:두레이 계정을 찾지 못했습니다. (" + row["EMPNM"] + ")");
                return;
            }
            step = "메시지 전송";
            DoorayMessenger.SendDirect(token, memberId, text);
            Response.Write("OK");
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
            SqlGuard.LogEvent("DOORAY", "두레이 승인 요청 알림 실패", chkrstkey + " " + step + " " + detail);
            Response.Write("ERROR:두레이 " + step + " 실패 - " + detail);
        }
    }
}
