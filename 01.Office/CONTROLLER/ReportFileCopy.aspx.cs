using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

public partial class ReportFileCopy : BasePage
{
    public string PATH = "";
    protected void Page_Load(object sender, EventArgs e)
    {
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
            SqlGuard.LogEvent("AUTOLOGIN", "ReportFileCopy 차단", Request["FILENAME"]);
            Response.Write("ERROR:허용되지 않는 요청입니다.");
            Response.End();
            return;
        }
        // 리포트 임시 파일명(이름.확장자)만 받는다.
        string reqName = Request["FILENAME"] ?? "";
        if (!System.Text.RegularExpressions.Regex.IsMatch(reqName, @"^[^\\/:*?""<>|.\s]+\.(html|htm|pdf|xlsx|xls)$", System.Text.RegularExpressions.RegexOptions.IgnoreCase))
        {
            SqlGuard.LogEvent("FILECOPY", "형식 오류", "FILENAME=" + reqName);
            Response.Write("ERROR:허용되지 않는 파일명입니다.");
            Response.End();
            return;
        }

        string[] splitName;
        splitName = reqName.Split('.');
        string fileName = splitName[0];
        string fileType = "." + splitName[splitName.Length - 1];
        string filePath = Server.MapPath(".") + "\\..\\Reports\\tempFiles\\" + fileName + fileType;
        Copy_PDF(filePath, fileName, fileType);
    }

    public void Copy_PDF(string oldPath, string fileName, string fileType) 
    {
        string sourceFile = System.IO.Path.Combine(oldPath);

        string newPath = Server.MapPath(".") + "\\..\\Reports\\saveFiles\\" + DateTime.Now.ToString("yyyy.MM.dd");
        //string newPath = "D:\\test";

        //파일명 생성
        string targetFile = fileName + fileType;

        string destFile = System.IO.Path.Combine(newPath, targetFile);

        if (!System.IO.Directory.Exists(newPath))
        {
            System.IO.Directory.CreateDirectory(newPath);
        }
        System.IO.File.Copy(sourceFile, destFile, true);
        PATH = DateTime.Now.ToString("yyyy.MM.dd")+"/"+ targetFile;

        //다중 복사
        //if (System.IO.Directory.Exists(sourceFile))
        //{
        //    string[] files = System.IO.Directory.GetFiles(sourceFile);

        //    foreach(string s in files)
        //    {
        //        destFile = System.IO.Path.Combine(destFile, targetFile);
        //        System.IO.File.Copy(s, destFile, true);
        //    }
        //}
        //else
        //{
        //    Console.WriteLine("Source path does not exist!");
        //}


    }
}