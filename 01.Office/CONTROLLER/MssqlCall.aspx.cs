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
using ActiveUp.Net.Mail;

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
        // POP 자동 로그인 세션에서는 쓰지 않는 기능
        if (GetSession("SESSION_AUTOLOGIN") != "")
        {
            SqlGuard.LogEvent("AUTOLOGIN", "MssqlCall 차단", query);
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }
        // 프로시저·작업코드 이름 형식 확인
        if (!System.Text.RegularExpressions.Regex.IsMatch(SpName + WorkCode, @"^[A-Za-z0-9_ ]*$"))
        {
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }
        // 2026-12-10 ERPDB(재고조회 PRD4001_S01·S02) 외에는 받지 않는다.
        //   그 밖의 요청은 ItsMssql 기본값(다른 고객사 서버)으로 아무 쿼리나 실행하던 잔재 경로였다
        if (DbName != "ERPDB")
        {
            SqlGuard.LogEvent("MSSQL", "MssqlCall ERPDB 외 요청 차단", query);
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }
        // 쿼리 검사 (ERPDB 는 아래에서 정해진 문장 하나만 받는다)
        if (DbName != "ERPDB" && SqlGuard.IsBlocked(query))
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
        mssql.DbName = DbName;

        // 2026-11-30 김영철 DbName = ERPDB 이면 ERP(MS-SQL) 접속 정보를 공통코드 ERPDB / STOCK 에서 읽어 접속
        //   REF01 = 서버 주소, REF02 = 포트(빈칸이면 1433), REF03 = DB명, REF04 = 계정, REF05 = 비밀번호 (05.Procedure\MES_SNS2_COMTYPE_ERPDB_STOCK.sql)
        //   재고조회 PRD4001_S01·S02 의 공통매출 창고 조회용. 로그인한 사용자만, 공통매출 재고 프로시저 실행 문장만 허용
        if (DbName == "ERPDB")
        {
            if (connstr.StartsWith("ERROR:"))
            {
                Response.Write(connstr);
                Response.End();
                return;
            }
            // 인수는 공장코드 하나(영문·숫자·_)만 받는다. T-SQL 은 ; 없이도 문장을 이어 쓸 수 있어 문장 전체를 형식으로 확인한다
            if (SpName != "" || !System.Text.RegularExpressions.Regex.IsMatch(query.Trim(), @"^EXEC MES_SAL_COMMON_WH_STOCK '[A-Za-z0-9_]{1,20}'$", System.Text.RegularExpressions.RegexOptions.IgnoreCase))
            {
                Response.Write("ERROR:ERP 에서는 MES_SAL_COMMON_WH_STOCK 조회만 할 수 있습니다.");
                Response.End();
                return;
            }

            ItsMaria maria = new ItsMaria();
            maria.AddQuery("SELECT REF01, REF02, REF03, REF04, REF05 FROM COMTYPE WHERE GPCD = 'ERPDB' AND TPCD = 'STOCK' AND USEYN = 'Y' LIMIT 1");
            DataTable info = maria.Query(connstr, 120).Tables[0];
            if (info.Rows.Count == 0 || info.Rows[0]["REF01"].ToString() == "")
            {
                Response.Write("ERROR:ERP 접속 정보가 없습니다. 공통코드 ERPDB / STOCK 을 등록해주세요.");
                Response.End();
                return;
            }
            mssql.DbServer = info.Rows[0]["REF01"].ToString();
            mssql.DbPort = info.Rows[0]["REF02"].ToString() == "" ? "1433" : info.Rows[0]["REF02"].ToString();
            mssql.DbName = info.Rows[0]["REF03"].ToString();
            mssql.DbUser = info.Rows[0]["REF04"].ToString();
            mssql.DbPass = info.Rows[0]["REF05"].ToString();
            ds = mssql.Query(mssql.ConnString, 60);
            if (mssql.IsError)
            {
                // DB 오류는 정리된 메시지로 응답한다.
                Response.Write("ERROR:ERP 재고 조회 실패 - " + SqlGuard.SafeErrorMessage(mssql.ErrMessage, ds, query));
            }
            else
            {
                Response.Write(DatasetToJson(ds));
            }
            Response.End();
            return;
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