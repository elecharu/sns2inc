using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using MySql.Data.MySqlClient;
using System.Data;
using System.Text;
using System.Web.Script.Serialization;
using System.Net;
using System.Text.RegularExpressions;
using ActiveUp.Net.Mail;

public partial class MariaCall : BasePage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string query = "";
        string centerYn = "N";
        string loginYn = "N";
        string isService = "";
        string connstr = ConnStringCust;
        try
        {
            query = Request["query"].ToString();
            centerYn = Request["iscallcenter"].ToString();
            isService = Request["isService"].ToString();
        }
        catch (Exception ex)
        {
            Response.Write("ERROR:query parameter is empty!!");
            Response.End();
        }
        // apiKey 파라미터는 쓰지 않는다.
        // 요청 검사는 아래 EscapeCallParamQuotes 뒤, 실행 직전에 한다.

        // isService 요청은 받지 않는다.
        if (isService == "Y")
        {
            SqlGuard.LogEvent("SERVICE", "서비스DB 요청 차단", query);
            Response.Write("ERROR: 사용하지 않는 기능입니다.");
            Response.End();
            return;
        }

        // maria.addOne("---", "---"); 추가되어 있을 경우
        // 로그인 과정으로 간주
        if (query.IndexOf("┃---»---┃") > -1)
        {
            loginYn = "Y";
        }

        query = query.Replace("SESSION_LOGINKEY»SESSION_LOGINKEY", "SESSION_LOGINKEY»" + GetSession("SESSION_LOGINKEY"));
        query = query.Replace("SESSION_USERID»SESSION_USERID", "SESSION_USERID»" + GetSession("SESSION_USERID"));
        query = query.Replace("SESSION_USERNM»SESSION_USERNM", "SESSION_USERNM»" + GetSession("SESSION_USERNM"));
        query = query.Replace("CALLEMP»CALLEMP", "CALLEMP»" + GetSession("SESSION_USERID"));
        query = query.Replace("CALLIP»CALLIP", "CALLIP»" + Request.UserHostAddress);

        // ┃KEY»VALUE 파라미터만 따옴표 이스케이프.
        // 전체 문자열을 ┃로 split하면 AddQuery 배치 CALL 사이 SQL이 파라미터로 오인되어 이후 호출이 깨짐.
        query = EscapeCallParamQuotes(query);

        // 로그인 요청·로그인 전 요청은 허용 프로시저만
        if (loginYn == "Y")
        {
            if (!SqlGuard.OnlyProcs(query, "WEBSYSLOGIN"))
            {
                SqlGuard.LogDenied("LOGIN", query);
                Response.Write("ERROR:허용되지 않는 요청입니다.");
                Response.End();
                return;
            }
        }
        else if (GetSession("SESSION_USERID") == "")
        {
            if (!SqlGuard.OnlyProcs(query, System.Configuration.ConfigurationManager.AppSettings["SqlGuardNoSessionProcs"]))
            {
                SqlGuard.LogDenied("NOSESSION", query);
                Response.Write("ERROR:로그인 세션이 끊겼습니다.");
                Response.End();
                return;
            }
        }
        else if (GetSession("SESSION_AUTOLOGIN") != "")
        {
            // POP 자동 로그인 세션은 허용 프로시저만
            if (!SqlGuard.OnlyProcs(query, System.Configuration.ConfigurationManager.AppSettings["SqlGuardAutoLoginProcs"]))
            {
                SqlGuard.LogDenied("AUTOLOGIN", query);
                Response.Write("ERROR:허용되지 않는 요청입니다.");
                Response.End();
                return;
            }
        }

        // 실행 직전 쿼리 검사
        if (SqlGuard.IsBlocked(query))
        {
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }

        if (query.ToString().Trim().IndexOf("CALL") == -1)
        {
            int selectindex = query.ToUpper().Trim().IndexOf("SELECT");
            if (selectindex == -1 || selectindex > 1)
            {
                Response.Write("ERROR:허용되지 않는 쿼리문입니다.");
                Response.End();
            }
            query += ";commit;SELECT '_SUC_' AS RTNCODE, 'SUCCESS' AS ERRMSG, 'DEBUG' AS ERRDEBUG;";
        }
        query = query.Replace(";;", ";");

        ItsMaria maria = new ItsMaria();
        maria.AddQuery(query.ToString());
        DataSet ds;
        if (centerYn == "Y")
        {
            ds = maria.Query();
        }
        else
        {
            ds = maria.Query(connstr, 120);
        }
        if (maria.IsError)
        {
            // DB 오류는 정리된 메시지로 응답한다.
            Response.Write("ERROR:" + SqlGuard.SafeErrorMessage(maria.ErrMessage, ds, query));
            Response.End();
        }
        else
        {
            if (loginYn == "Y")
            {
                DataRow row = ds.Tables[0].Rows[0];
                if (row[0].ToString() == "LOGOUT")
                {
                    Session.Clear();
                }
                else
                {
                    Session.Clear();
                    Session.Timeout = 60 * 30;
                    
                    SetSession("SESSION_LOGINKEY", row["LOGINKEY"]);
                    SetSession("SESSION_LOGINTIME", row["LOGINTIME"]);

                    SetSession("SESSION_USERID", row["USERID"]);
                    SetSession("SESSION_USERPW", row["USERPW"]);
                    SetSession("SESSION_USERNM", row["USERNM"]);
                    // test
                    //SetSession("SESSION_BILLCERTKEY", "590BE5E6-08D4-4CE6-8491-A996C050E68C");
                    // live
                    SetSession("SESSION_BILLCERTKEY", "0883F0D5-4AB6-4D43-B556-E007EE9FB3A6");
                    SetSession("SESSION_MESTOKEN", row["MESTOKEN"]);
                    setSrcVersion(row["SRCVERSION"].ToString());
                    // 세션에는 DB 이름만 둔다.
                    SetSession("SESSION_DBNAME", maria.DbName);
                    SetSession("SESSION_IMAP", new Imap4Client());
                    SetSession("SESSION_IMAP_DAUM", new Imap4Client());
                    SetSession("SESSION_POP3_DAUM", new OpenPop.Pop3.Pop3Client());

                    DataTable dt = new DataTable();
                    dt.Columns.Add("LOGINKEY");
                    dt.Columns.Add("LOGINTIME");
                    dt.Columns.Add("USERID");
                    dt.Columns.Add("USERNM");
                    dt.Columns.Add("MESTOKEN");
                    dt.Columns.Add("CUSTCD");
                    dt.Columns.Add("CUSTNM");
                    dt.Columns.Add("CENTERCD");
                    dt.Columns.Add("APIKEY");

                    DataRow newRow = dt.NewRow();
                    newRow["LOGINKEY"] = GetSession("SESSION_LOGINKEY");
                    newRow["LOGINTIME"] = GetSession("SESSION_LOGINTIME");
                    newRow["USERID"] = GetSession("SESSION_USERID");
                    newRow["USERNM"] = GetSession("SESSION_USERNM");
                    newRow["MESTOKEN"] = GetSession("SESSION_MESTOKEN");
                    dt.Rows.Add(newRow);
                    
                    // ds = new DataSet();
                    // ds.Tables[0] = dt;
                }
            }

            Response.Write(DatasetToJson(ds));
            Response.End();
        }
    }

    // 배치 CALL에서 ┃KEY»VALUE 파라미터의 ' 만 이스케이프 (CALL 사이 SQL은 제외)
    private static string EscapeCallParamQuotes(string query)
    {
        if (string.IsNullOrEmpty(query) || query.IndexOf('┃') < 0)
        {
            return query;
        }

        try
        {
            return Regex.Replace(query, @"┃([^┃»]+»[^┃]*)", delegate(Match m)
            {
                return "┃" + m.Groups[1].Value.Replace("'", "\\'\\'");
            });
        }
        catch
        {
            return query;
        }
    }
}