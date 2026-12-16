using System;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;

namespace TML2050
{
    /// <summary>
    /// 두레이 메신저로 개인에게 메시지 보내기 (생산기술팀 호출 알림용)
    ///   1) 사원 이메일의 @ 앞 계정(userCode) → 메신저 ID : GET  /common/v1/members?userCode=
    ///   2) 메신저 ID 로 전송                              : POST /messenger/v1/channels/direct-send
    /// </summary>
    public static class DoorayMessenger
    {
        private const string BASE_URL = "https://api.dooray.com";
        private const int TIMEOUT_MS = 30000;

        // 응답 대기시간을 제한한 WebClient (기본값은 100초)
        private class TimeoutWebClient : WebClient
        {
            protected override WebRequest GetWebRequest(Uri address)
            {
                WebRequest request = base.GetWebRequest(address);
                request.Timeout = TIMEOUT_MS;
                HttpWebRequest http = request as HttpWebRequest;
                if (http != null) http.ReadWriteTimeout = TIMEOUT_MS;
                return request;
            }
        }

        // 두레이 API 토큰은 공통코드 DOORAY / APIKEY 의 REF01 에서 읽어 온다 (호출 헤더 'Authorization : dooray-api <토큰>', 접두어 'dooray-api ' 는 아래에서 붙임)

        // 이메일 → 메신저 ID ('' = 못 찾음). 두레이 계정(userCode) = 이메일의 @ 앞 계정 (예: jwyoon1@snsinc.co.kr → jwyoon1)
        public static string FindMemberId(string token, string email)
        {
            if (string.IsNullOrEmpty(email)) return "";
            int at = email.IndexOf('@');
            string userCode = at >= 0 ? email.Substring(0, at) : email;
            if (userCode == "") return "";

            // .NET 4.0 에는 Tls12 상수가 없어 값(3072)으로 지정 (PC 에 .NET 4.5 이상이 설치돼 있어야 동작)
            ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072;

            using (WebClient wc = new TimeoutWebClient())
            {
                wc.Encoding = Encoding.UTF8;
                wc.Headers[HttpRequestHeader.Authorization] = "dooray-api " + token;
                wc.Headers[HttpRequestHeader.ContentType] = "application/json";

                string json = wc.DownloadString(BASE_URL + "/common/v1/members?userCode=" + Uri.EscapeDataString(userCode));
                Match m = Regex.Match(json, "\"result\"\\s*:\\s*\\[\\s*\\{\\s*\"id\"\\s*:\\s*\"(\\d+)\"");
                return m.Success ? m.Groups[1].Value : "";
            }
        }

        // 메신저 ID 로 메시지 전송 (true = 정상 전송): POST /messenger/v1/channels/direct-send  body {"text": 메시지, "organizationMemberId": 메신저 ID}
        public static bool SendDirect(string token, string memberId, string text)
        {
            ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072;

            using (WebClient wc = new TimeoutWebClient())
            {
                wc.Encoding = Encoding.UTF8;
                wc.Headers[HttpRequestHeader.Authorization] = "dooray-api " + token;
                wc.Headers[HttpRequestHeader.ContentType] = "application/json";

                string body = "{\"text\":\"" + Escape(text) + "\",\"organizationMemberId\":\"" + memberId + "\"}";
                string json = wc.UploadString(BASE_URL + "/messenger/v1/channels/direct-send", "POST", body);
                return !Regex.IsMatch(json, "\"isSuccessful\"\\s*:\\s*false");
            }
        }

        // JSON 문자열 안에 넣을 수 있게 특수문자 처리
        private static string Escape(string s)
        {
            return s.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r", "").Replace("\n", "\\n");
        }
    }
}
