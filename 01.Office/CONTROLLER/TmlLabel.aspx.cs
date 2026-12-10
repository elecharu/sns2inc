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

public partial class TmlLabel : BasePage
{

    protected void Page_Load(object sender, EventArgs e)
    {
        string labelcd = "";
        string query = "";
        string PrintFileName = "";
        string pdfUrl = "";
        string fileName = DateTime.Now.Ticks.ToString();

        try
        {
            query = Request["query"].ToString();
        }
        catch (Exception ex)
        {
            Response.Write("ERROR: invalid query parameter");
            Response.End();
        }
        try
        {
            labelcd = Request["labelcd"].ToString();
        }
        catch (Exception ex)
        {
            Response.Write("ERROR: invalid labelcd parameter");
            Response.End();
        }

        // 로그인 세션 필수, 실행 전 쿼리 검사
        if (GetSession("SESSION_USERID") == "")
        {
            Response.Write("ERROR:로그인 세션이 끊겼습니다.");
            Response.End();
            return;
        }
        if (SqlGuard.IsBlocked(query))
        {
            Response.Write("ERROR: 허용되지 않는 요청입니다.");
            Response.End();
            return;
        }

        ItsMaria maria = new ItsMaria();
        maria.AddQuery(query);
        DataSet ds = maria.Query();
        if(maria.IsError)
        {
            // DB 오류는 정리된 메시지로 응답한다.
            Response.Write("ERROR: " + SqlGuard.SafeErrorMessage(maria.ErrMessage, ds, query));
            Response.End();
            return;
        }
        ItsBarcode barCode = new ItsBarcode(labelcd);
        barCode.Data.SetDataTable(ds.Tables[0]);

        if(barCode._ERRMSG != "")
        {
            Response.Write("ERROR: " + barCode._ERRMSG);
            Response.End();
            return;
        }

        string http = "http://";
        // https포트(443)일때 https로 수정 (2026-07-24 신정수)
        if (Request.Url.Port == 443)
            http = "https://";


        PrintFileName = Server.MapPath(".") + "\\..\\Reports\\tempLabel\\" + fileName + ".pdf";
        pdfUrl = http + Request.Url.Host + ":" + Request.Url.Port + "/Reports/tempLabel/" + fileName + ".pdf";
        barCode.Print("Microsoft Print to PDF", PrintFileName);

        // PDF 는 스풀러가 나중에 쓰므로, 파일이 생기고 크기가 멈출 때까지 기다린 뒤 URL 을 준다 (먼저 주면 화면이 404)
        if (!WaitFileReady(PrintFileName, 15000))
        {
            Response.Write("ERROR: 라벨 파일 생성이 지연되고 있습니다. 잠시 후 다시 발행해 주세요.");
            Response.End();
            return;
        }

        Response.Write(pdfUrl);
        Response.End();
    }

    // 파일이 있고, 0.2초 간격 두 번 연속 크기가 같고 0보다 크면 다 쓴 것으로 본다
    private static bool WaitFileReady(string path, int timeoutMs)
    {
        long lastSize = -1;
        DateTime until = DateTime.Now.AddMilliseconds(timeoutMs);
        while (DateTime.Now < until)
        {
            if (System.IO.File.Exists(path))
            {
                long size = new System.IO.FileInfo(path).Length;
                if (size > 0 && size == lastSize)
                {
                    return true;
                }
                lastSize = size;
            }
            System.Threading.Thread.Sleep(200);
        }
        return false;
    }
}