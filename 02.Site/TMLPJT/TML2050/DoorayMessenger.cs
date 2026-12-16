using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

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
        private const int RETRY_MS = 60000;      // 호출 제한(429)일 때 다시 요청하는 최대 시간
        private const int RETRY_WAIT_MS = 1000;  // 다시 요청하기 전 대기 (두레이 호출 허용량은 1초마다 보충)
        public const int MAX_CONNECTION = 10;    // 동시에 요청하는 최대 건수 (.NET 기본값은 2)

        private static readonly Dictionary<string, string> memberIdDic = new Dictionary<string, string>(); // 저장해 둔 메신저 ID (계정 → ID, 프로그램을 끌 때까지 유지)

        // 응답 대기시간과 동시 연결 수를 지정한 WebClient (기본값은 100초, 2건)
        private class TimeoutWebClient : WebClient
        {
            protected override WebRequest GetWebRequest(Uri address)
            {
                WebRequest request = base.GetWebRequest(address);
                request.Timeout = TIMEOUT_MS;
                HttpWebRequest http = request as HttpWebRequest;
                if (http != null)
                {
                    http.ReadWriteTimeout = TIMEOUT_MS;
                    http.ServicePoint.ConnectionLimit = MAX_CONNECTION;
                }
                return request;
            }
        }

        // 두레이 API 토큰은 공통코드 DOORAY / APIKEY 의 REF01 에서 읽어 온다 (호출 헤더 'Authorization : dooray-api <토큰>', 접두어 'dooray-api ' 는 아래에서 붙임)

        // 이메일 → 두레이 계정(userCode) = 이메일의 @ 앞 계정 (예: jwyoon1@snsinc.co.kr → jwyoon1)
        private static string GetUserCode(string email)
        {
            if (string.IsNullOrEmpty(email)) return "";
            int at = email.IndexOf('@');
            return (at >= 0 ? email.Substring(0, at) : email).Trim().ToLower();
        }

        // 이메일 → 메신저 ID ('' = 못 찾음). 한 번 찾은 ID 는 저장해 두고 다시 조회하지 않음
        public static string FindMemberId(string token, string email)
        {
            string userCode = GetUserCode(email);
            if (userCode == "") return "";

            string memberId;
            lock (memberIdDic)
            {
                if (memberIdDic.TryGetValue(userCode, out memberId)) return memberId;
            }

            string json = Request(token, "/common/v1/members?size=100&userCode=" + Uri.EscapeDataString(userCode), null);
            memberId = ParseMemberId(json, userCode);
            if (memberId != "")
            {
                lock (memberIdDic) memberIdDic[userCode] = memberId;
            }
            return memberId;
        }

        // 저장해 둔 메신저 ID 삭제 (다음 FindMemberId 에서 다시 조회)
        public static void ForgetMemberId(string email)
        {
            lock (memberIdDic) memberIdDic.Remove(GetUserCode(email));
        }

        // userCode 조회는 비슷한 계정도 나오므로 계정이 정확히 같은 사람의 ID 만 사용
        private static string ParseMemberId(string json, string userCode)
        {
            MatchCollection list = Regex.Matches(json, "\"id\"\\s*:\\s*\"(\\d+)\"(?:(?!\"id\"\\s*:)[\\s\\S])*?\"userCode\"\\s*:\\s*\"([^\"]*)\"");
            foreach (Match m in list)
            {
                if (string.Equals(m.Groups[2].Value, userCode, StringComparison.OrdinalIgnoreCase)) return m.Groups[1].Value;
            }
            if (list.Count > 0) return "";

            // 응답에 계정 항목이 없으면 첫 번째 사람
            Match first = Regex.Match(json, "\"result\"\\s*:\\s*\\[\\s*\\{\\s*\"id\"\\s*:\\s*\"(\\d+)\"");
            return first.Success ? first.Groups[1].Value : "";
        }

        // 메신저 ID 로 메시지 전송 ('' = 정상 전송, 그 외 = 두레이가 거절한 오류 원문): POST /messenger/v1/channels/direct-send  body {"text": 메시지, "organizationMemberId": 메신저 ID}
        public static string SendDirect(string token, string memberId, string text)
        {
            string body = "{\"text\":\"" + Escape(text) + "\",\"organizationMemberId\":\"" + memberId + "\"}";
            try
            {
                string json = Request(token, "/messenger/v1/channels/direct-send", body);
                return Regex.IsMatch(json, "\"isSuccessful\"\\s*:\\s*false") ? json : "";
            }
            catch (WebException ex)
            {
                // 400번대 응답은 두레이가 거절한 것(전송 안 됨), 그 외 통신 오류는 전송 여부를 알 수 없음
                HttpWebResponse response = ex.Response as HttpWebResponse;
                if (response != null && (int)response.StatusCode >= 400 && (int)response.StatusCode < 500) return GetErrorText(ex);
                throw;
            }
        }

        // 통신 오류 원문: 오류 메시지 + 두레이 응답 본문
        public static string GetErrorText(Exception ex)
        {
            string text = ex.Message;
            if (ex.InnerException != null) text += " (" + ex.InnerException.Message + ")";

            WebException wex = ex as WebException;
            if (wex == null || wex.Response == null) return text;
            try
            {
                using (StreamReader sr = new StreamReader(wex.Response.GetResponseStream(), Encoding.UTF8))
                {
                    return (text + " " + sr.ReadToEnd()).Trim();
                }
            }
            catch (Exception)
            {
                return text;
            }
        }

        // 두레이 요청 (body 가 null 이면 GET, 있으면 POST). 호출 제한(429)으로 거절된 요청만 잠시 뒤 다시 보냄
        private static string Request(string token, string path, string body)
        {
            // .NET 4.0 에는 Tls12 상수가 없어 값(3072)으로 지정 (PC 에 .NET 4.5 이상이 설치돼 있어야 동작)
            ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072;

            Stopwatch watch = Stopwatch.StartNew();
            while (true)
            {
                try
                {
                    using (WebClient wc = new TimeoutWebClient())
                    {
                        wc.Encoding = Encoding.UTF8;
                        wc.Headers[HttpRequestHeader.Authorization] = "dooray-api " + token;
                        wc.Headers[HttpRequestHeader.ContentType] = "application/json";
                        return body == null ? wc.DownloadString(BASE_URL + path) : wc.UploadString(BASE_URL + path, "POST", body);
                    }
                }
                catch (WebException ex)
                {
                    HttpWebResponse response = ex.Response as HttpWebResponse;
                    if (response == null || (int)response.StatusCode != 429 || watch.ElapsedMilliseconds >= RETRY_MS) throw;
                    response.Close();
                }
                Thread.Sleep(RETRY_WAIT_MS);
            }
        }

        // JSON 문자열 안에 넣을 수 있게 특수문자 처리
        private static string Escape(string s)
        {
            return s.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r", "").Replace("\n", "\\n");
        }
    }
}
