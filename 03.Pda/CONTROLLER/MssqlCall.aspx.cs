using System;
using System.Data;

public partial class MssqlCall : BasePage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string query = "";
        string SpName = "";
        string WorkCode = "";
        string Params = "";
        string DbName = "";

        string connstr = ConnStringCust;
        try
        {
            SpName = Request["SpName"].ToString();
            WorkCode = Request["WorkCode"].ToString();
        }
        catch (Exception ex)
        {
            SpName = "";
            WorkCode = "";
        }

        try
        {
            DbName = Request["DbName"].ToString();
        }
        catch (Exception ex)
        {
            DbName = "";
        }

        try
        {
            query = Request["query"].ToString();
            Params = Request["Params"].ToString();
        }
        catch (Exception ex)
        {
            Response.Write("ERROR:query parameter is empty!!");
            Response.End();
        }

        // 로그인 세션 필수
        if (GetSession("SESSION_USERID") == "")
        {
            Response.Write("ERROR:로그인 세션이 끊겼습니다.");
            Response.End();
            return;
        }
        // 프로시저·작업코드 이름 형식, 쿼리 검사
        if (!System.Text.RegularExpressions.Regex.IsMatch(SpName + WorkCode, @"^[A-Za-z0-9_ ]*$") || SqlGuard.IsBlocked(query))
        {
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }

        ItsMssql mssql;
        DataSet ds;
        if (SpName.ToString().Trim() == "")
        {
            mssql = new ItsMssql();
            mssql.AddQuery(query);
        }
        else
        {
            mssql = new ItsMssql(SpName, WorkCode);
            foreach(string s in Params.Split('┃'))
            {
                mssql.AddParam(s.Split('»')[0], s.Split('»')[1]);
            }
        }
        if(DbName != "")
        {
            mssql.DbName = DbName;
        }
        ds = mssql.Query();
       
        if (mssql.IsError)
        {
            // DB 오류는 정리된 메시지로 응답한다.
            Response.Write("ERROR:" + SqlGuard.SafeErrorMessage(mssql.ErrMessage, ds, query));
            Response.End();
        }
        else
        {
            Response.Write(DatasetToJson(ds));
            Response.End();
        }
    }
}