using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Net;
using System.Text;
using System.Web.Script.Serialization;

/// <summary>
/// 현장 프로그램의 DB 호출을 ITSDBAPI 서버로 보낸다 (현장 PC 는 DB 에 직접 붙지 않는다).
/// ItsMaria/ItsMariaThread/ItsMssql 이 만든 SQL 문자열을 그대로 보내고, 결과를 DataSet(XML) 으로 받는다.
/// ItsMaria 의 Set/AddOne 이 static 필드를 쓰므로 일부러 동기 호출로 둔다.
/// </summary>
public static class ItsDbApiClient
{
    private static string _BaseUrl = "";
    private static string _ApiKey = "";
    private const int ConnectTimeoutMs = 10000;   // 서버 접속 대기 (쿼리 실행 대기는 timeoutSeconds)

    // 설정 파일: ITS_CONFIG_API.xml 을 먼저 찾고, 없으면 ITS_CONFIG_MARIA.xml 의 --url: / --apikey: 줄을 읽는다.
    // (현장 PC 의 TMLSTART 가 ITS_CONFIG_MARIA.xml 만 내려받으므로, 서버의 그 파일에 API 주소·키를 넣어 배포한다)
    private static readonly string[] ConfigFiles = new string[]
    {
        ".\\ITS_CONFIG_API.xml", "..\\AAABIN\\ITS_CONFIG_API.xml",
        ".\\ITS_CONFIG_MARIA.xml", "..\\AAABIN\\ITS_CONFIG_MARIA.xml"
    };

    private static void _SetConn()
    {
        if (_BaseUrl == "")
        {
            try
            {
                foreach (string configPath in ConfigFiles)
                {
                    if (!File.Exists(configPath)) continue;

                    string url = "", key = "";
                    string[] lines = File.ReadAllLines(configPath, Encoding.UTF8);
                    foreach (string str in lines)
                    {
                        if (str.IndexOf("--url:") > -1) url = ItsSecurity.DecDES(str.Replace("--url:", "").Trim());
                        else if (str.IndexOf("--apikey:") > -1) key = ItsSecurity.DecDES(str.Replace("--apikey:", "").Trim());
                    }

                    if (url != "")
                    {
                        _BaseUrl = url;
                        _ApiKey = key;
                        break;
                    }
                }

                if (_BaseUrl == "") _BaseUrl = "ERROR";
                else if (!_BaseUrl.EndsWith("/")) _BaseUrl += "/";
            }
            catch
            {
                _BaseUrl = "ERROR";
            }
        }
    }

    public static DataSet Execute(string engine, string sql, int timeoutSeconds)
    {
        _SetConn();

        if (_BaseUrl == "" || _BaseUrl == "ERROR")
            throw new ApplicationException("Not found API config file ( ITS_CONFIG_API.xml )");

        if (timeoutSeconds <= 0) timeoutSeconds = 300;

        Dictionary<string, object> body = new Dictionary<string, object>();
        body.Add("engine", engine);
        body.Add("sql", sql);
        body.Add("timeoutSeconds", timeoutSeconds);

        JavaScriptSerializer json = new JavaScriptSerializer();
        json.MaxJsonLength = int.MaxValue;
        string reqBody = json.Serialize(body);

        HttpWebRequest request = (HttpWebRequest)WebRequest.Create(_BaseUrl + "api/db/execute");
        request.Method = "POST";
        request.ContentType = "application/json; charset=utf-8";
        request.Accept = "application/xml";
        request.Headers["X-API-Key"] = _ApiKey;
        request.Timeout = (timeoutSeconds + 10) * 1000;
        request.ReadWriteTimeout = (timeoutSeconds + 10) * 1000;

        byte[] bodyBytes = Encoding.UTF8.GetBytes(reqBody);
        request.ContentLength = bodyBytes.Length;
        // 서버 접속은 ConnectTimeoutMs 까지만 기다린다
        IAsyncResult connect = request.BeginGetRequestStream(null, null);
        if (!connect.AsyncWaitHandle.WaitOne(ConnectTimeoutMs))
        {
            request.Abort();
            throw new ApplicationException("Client: 서버 접속 시간 초과");
        }
        using (Stream reqStream = request.EndGetRequestStream(connect))
        {
            reqStream.Write(bodyBytes, 0, bodyBytes.Length);
        }

        try
        {
            using (HttpWebResponse response = (HttpWebResponse)request.GetResponse())
            using (Stream stream = response.GetResponseStream())
            using (StreamReader reader = new StreamReader(stream, Encoding.UTF8))
            {
                string xml = reader.ReadToEnd();
                DataSet ds = new DataSet();
                using (StringReader sr = new StringReader(xml))
                {
                    ds.ReadXml(sr, XmlReadMode.ReadSchema);
                }
                return ds;
            }
        }
        catch (WebException wex)
        {
            HttpWebResponse errResponse = wex.Response as HttpWebResponse;
            if (errResponse != null && (errResponse.StatusCode == HttpStatusCode.Unauthorized || errResponse.StatusCode == HttpStatusCode.Forbidden))
                throw new ApplicationException("Server: API key rejected");

            if (errResponse != null)
                throw new ApplicationException("Server: " + ExtractServerErrorMessage(errResponse));

            // 서버 응답 없음: 주소 오류, 접속 거부, 시간 초과 등
            throw new ApplicationException("Client: " + wex.Message);
        }
    }

    /// <summary>
    /// 화면에 보여 줄 오류 문구. 서버 문구는 "Server: " 를 떼고, 접속 실패 등 클라이언트 쪽 오류는 공통 문구로 바꾼다.
    /// </summary>
    public static string ToDisplayMessage(Exception ex)
    {
        string msg = ex == null ? "" : (ex.Message ?? "");
        if (msg.StartsWith("Server: ")) return msg.Substring("Server: ".Length);
        if (msg.IndexOf("ITS_CONFIG_API.xml") > -1) return msg;
        return "네트워크 접속 오류 발생";
    }

    private static string ExtractServerErrorMessage(HttpWebResponse errResponse)
    {
        try
        {
            using (Stream stream = errResponse.GetResponseStream())
            using (StreamReader reader = new StreamReader(stream, Encoding.UTF8))
            {
                string body = reader.ReadToEnd();
                try
                {
                    Dictionary<string, object> obj = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(body);
                    if (obj != null && obj.ContainsKey("error") && obj["error"] != null) return obj["error"].ToString();
                }
                catch { }
                return body;
            }
        }
        catch
        {
            return errResponse.StatusDescription;
        }
    }
}
