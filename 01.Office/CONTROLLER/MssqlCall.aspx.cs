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
            if (SpName != "" || !query.Trim().StartsWith("EXEC MES_SAL_COMMON_WH_STOCK ", StringComparison.OrdinalIgnoreCase) || query.IndexOf(';') > -1)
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
                Response.Write("ERROR:ERP 재고 조회 실패 - " + mssql.ErrMessage);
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
            Response.Write("ERROR:" + mssql.ErrMessage);
            Response.End();
        }
        else
        {
            Response.Write(DatasetToJson(ds));
            Response.End();
        }
    }
}