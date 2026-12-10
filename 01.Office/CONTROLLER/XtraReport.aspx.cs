using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using MySql.Data.MySqlClient;
using System.Data;
using System.Text;
using System.Security;
using System.Security.Cryptography;
using System.Diagnostics;

public partial class XtraReport : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        string procName = "";
        string procNo = "";
        string paramStr = "";
        string fileType = "";
        string fileName = "";

        try
        {
            procName = Request["procName"].ToString().Split('_')[0];
            procNo = Request["procName"].ToString().Split('_')[1];
            paramStr = Request["paramStr"].ToString();
            fileType = Request["fileType"].ToString();
            fileName = Request["fileName"].ToString();
            paramStr = paramStr.Replace(" ", "__SPACE__");
        }
        catch(Exception ex)
        {
            Response.Write("ERROR:parameter error.");
            Response.End();
        }

        // 로그인 세션 필수
        if (Session["SESSION_USERID"] == null || Session["SESSION_USERID"].ToString() == "")
        {
            Response.Write("ERROR:로그인 세션이 끊겼습니다.");
            Response.End();
            return;
        }
        // POP 자동 로그인 세션에서는 쓰지 않는 기능
        if (Session["SESSION_AUTOLOGIN"] != null && Session["SESSION_AUTOLOGIN"].ToString() != "")
        {
            SqlGuard.LogEvent("AUTOLOGIN", "XtraReport 차단", Request["procName"]);
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }
        // 실행할 리포트와 인자 형식 확인
        //   procName 예: MTR2002, procNo 예: R01·S01H·R01B1
        if (!System.Text.RegularExpressions.Regex.IsMatch(procName, @"^[A-Z]{3}[0-9]{4}$")
            || !System.Text.RegularExpressions.Regex.IsMatch(procNo, @"^[A-Z][0-9]{2}[A-Z0-9]*$")
            || !System.Text.RegularExpressions.Regex.IsMatch(fileType, @"^[A-Za-z]{1,20}$")
            || (fileName != "" && !System.Text.RegularExpressions.Regex.IsMatch(fileName, @"^[^\\/:*?""<>|.\s]+$"))
            || paramStr.IndexOf('"') > -1)
        {
            SqlGuard.LogEvent("REPORT", "형식 오류", "procName=" + Request["procName"] + " fileName=" + fileName + " fileType=" + fileType);
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }
        string exePath = Server.MapPath("~/Reports/" + procName + ".exe");
        if (!System.IO.File.Exists(exePath))
        {
            Response.Write("ERROR:리포트를 찾을 수 없습니다.");
            Response.End();
            return;
        }

        Process p = new Process();
        if(fileName == "")
        {
            fileName = DateTime.Now.Ticks.ToString();
        }
        
        string pdfUrl = "";
        string http = "http://";

        // https포트(443)일때 https로 수정 (2026-07-24 신정수)
        if(Request.Url.Port == 443)
            http = "https://";

        if (fileType == "xlsx")
        {
            pdfUrl = http + Request.Url.Host + ":" + Request.Url.Port + "/Reports/tempFiles/" + fileName + ".xlsx";
        }
        else if (fileType == "xls")
        {
            pdfUrl = http + Request.Url.Host + ":" + Request.Url.Port + "/Reports/tempFiles/" + fileName + ".xls";
        }
        else
        {
            pdfUrl = http + Request.Url.Host + ":" + Request.Url.Port + "/Reports/tempFiles/" + fileName + ".pdf";
        }

        p.StartInfo.FileName = exePath;
        p.StartInfo.Arguments = procNo + " " + fileName + " " + paramStr + " " + fileType;
        p.StartInfo.WindowStyle = ProcessWindowStyle.Hidden;

        p.StartInfo.RedirectStandardOutput = true;
        p.StartInfo.UseShellExecute = false;
        p.Start();
        StringBuilder sb = new StringBuilder();

        while (true)
        {
            string stdout = p.StandardOutput.ReadToEnd();
            sb.Append(stdout);
            if (p.HasExited)
            {
                break;
            }
        }
        p.WaitForExit();
        Console.WriteLine(sb.ToString());
        if(sb.ToString() == "")
        {
            Response.Write(pdfUrl);
        }
        else
        {
            // 리포트 exe 출력은 기록에만 남긴다.
            SqlGuard.LogEvent("REPORT", "리포트 exe 오류 " + procName + "_" + procNo, sb.ToString());
            Response.Write("ERROR:리포트를 만들지 못했습니다. 관리자에게 문의하세요.");
        }
        
        Response.End();
    }
}