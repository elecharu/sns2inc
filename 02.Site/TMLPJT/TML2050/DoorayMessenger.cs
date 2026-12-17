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
        private const string COMPANY_DOMAIN = "snsinc.co.kr"; // 회사 이메일만 전송 (외부 메일은 @ 앞이 같은 다른 직원에게 갈 수 있음)
        private const int LIMIT_MS = 20000;      // 알림 한 번에 쓰는 전체 시간 (지나면 남은 사람에게 보내지 않음)
        private const int MIN_MS = 3000;         // 남은 시간이 이보다 적으면 새로 요청하지 않음
        private const int PREPARE_LIMIT_MS = 60000; // 화면을 열 때 미리 하는 계정 조회에 쓰는 전체 시간
        private const int FIND_TIMEOUT_MS = 16000; // 계정 조회 1건의 최대 시간 (두레이가 10초 넘게 걸려 답할 때가 있음)
        private const int SEND_TIMEOUT_MS = 20000; // 메시지 전송 1건의 최대 시간
        private const int MAX_TRY = 4;           // 일시적인 통신 오류일 때 최대 요청 횟수 (호출 제한 429 는 전체 시간까지)
        private const int RETRY_WAIT_MS = 1000;  // 다시 요청하기 전 대기 (두레이 호출 허용량은 1초마다 보충)
        public const int MAX_CONNECTION = 10;    // 동시에 요청하는 최대 건수 (.NET 기본값은 2)

        private const string ID_FILE = "ConfigDoorayId.config"; // 메신저 ID 저장 파일 (한 줄에 계정=ID)
        private static readonly Dictionary<string, string> memberIdDic = LoadMemberId(); // 저장해 둔 메신저 ID (계정 → ID, 프로그램을 다시 켜도 파일에서 읽음)
        private static readonly Dictionary<string, object> findLockDic = new Dictionary<string, object>(); // 같은 계정을 동시에 두 번 조회하지 않게 하는 잠금

        // 전송 실패 사유. IsRejected = 메신저 ID 가 잘못됐을 수 있는 거절(전달 안 됨). 토큰·허용 IP 문제(401·403)는 ID 와 관계없어 제외
        private class DoorayException : Exception
        {
            public readonly bool IsRejected;
            public DoorayException(string message, bool isRejected) : base(message) { IsRejected = isRejected; }
        }

        // 최대 시간과 동시 연결 수를 지정한 WebClient. 시간이 지나면 연결·전송·응답 어느 단계든 중단
        private class TimeoutWebClient : WebClient
        {
            private readonly int timeoutMs;
            private volatile WebRequest request;
            private volatile bool isStopped;

            public TimeoutWebClient(int timeoutMs) { this.timeoutMs = timeoutMs; }

            public void Stop()
            {
                isStopped = true;
                if (request != null) request.Abort();
            }

            protected override WebRequest GetWebRequest(Uri address)
            {
                request = base.GetWebRequest(address);
                request.Timeout = timeoutMs;
                HttpWebRequest http = request as HttpWebRequest;
                if (http != null)
                {
                    http.ReadWriteTimeout = timeoutMs;
                    http.ServicePoint.ConnectionLimit = MAX_CONNECTION;
                }
                if (isStopped) request.Abort();
                return request;
            }
        }

        // 두레이 API 토큰은 공통코드 DOORAY / APIKEY 의 REF01 에서 읽어 온다 (호출 헤더 'Authorization : dooray-api <토큰>', 접두어 'dooray-api ' 는 아래에서 붙임)

        // 한 사람에게 전송 (true = 보냄). watch = 이번 알림을 시작한 뒤 지난 시간
        public static bool Send(string token, string email, string text, Stopwatch watch)
        {
            try
            {
                string memberId = FindMemberId(token, email, watch, LIMIT_MS);
                try
                {
                    SendDirect(token, memberId, text, watch);
                }
                catch (DoorayException ex)
                {
                    if (!ex.IsRejected) throw;

                    // 두레이가 거절하면 ID 를 다시 조회해서 바뀐 경우에만 다시 전송
                    ForgetMemberId(email);
                    string newId = FindMemberId(token, email, watch, LIMIT_MS);
                    if (newId == memberId) throw;
                    SendDirect(token, newId, text, watch);
                }
                return true;
            }
            catch (Exception ex)
            {
                Debug.WriteLine("두레이 알림 실패: " + ex.Message);
                return false;
            }
        }

        // 이메일 → 두레이 계정(userCode) = 이메일의 @ 앞 계정 (예: jwyoon1@snsinc.co.kr → jwyoon1)
        private static string GetUserCode(string email)
        {
            string[] parts = (email ?? "").Trim().ToLower().Split('@');
            if (parts[0] == "") throw new DoorayException("이메일 없음", false);
            if (parts.Length != 2 || parts[1] != COMPANY_DOMAIN) throw new DoorayException("회사 이메일(" + COMPANY_DOMAIN + ")이 아님", false);
            return parts[0];
        }

        // 호출하기 전에 메신저 ID 를 미리 조회해 저장
        public static void PrepareMemberId(string token, string email, Stopwatch watch)
        {
            FindMemberId(token, email, watch, PREPARE_LIMIT_MS);
        }

        // 이메일 → 메신저 ID (못 찾으면 예외). 한 번 찾은 ID 는 저장해 두고 다시 조회하지 않음. 이미 조회 중이면 그 결과를 기다려서 사용
        private static string FindMemberId(string token, string email, Stopwatch watch, int limitMs)
        {
            string userCode = GetUserCode(email);

            string memberId;
            object findLock;
            lock (memberIdDic)
            {
                if (memberIdDic.TryGetValue(userCode, out memberId)) return memberId;
                if (!findLockDic.TryGetValue(userCode, out findLock)) findLockDic[userCode] = findLock = new object();
            }

            if (!Monitor.TryEnter(findLock, Math.Max(0, limitMs - MIN_MS - (int)watch.ElapsedMilliseconds))) throw new DoorayException("[계정 조회] 시간 초과", false);
            try
            {
                lock (memberIdDic)
                {
                    if (memberIdDic.TryGetValue(userCode, out memberId)) return memberId;
                }

                string json = Request(token, "/common/v1/members?size=100&userCode=" + Uri.EscapeDataString(userCode), null, watch, limitMs);
                memberId = ParseMemberId(json, userCode);
                lock (memberIdDic)
                {
                    memberIdDic[userCode] = memberId;
                    SaveMemberId();
                }
                return memberId;
            }
            finally
            {
                Monitor.Exit(findLock);
            }
        }

        // 저장해 둔 메신저 ID 삭제 (다음 FindMemberId 에서 다시 조회)
        private static void ForgetMemberId(string email)
        {
            lock (memberIdDic) memberIdDic.Remove(GetUserCode(email));
        }

        // 파일에 저장해 둔 메신저 ID 읽기 (파일이 없거나 잘못된 줄은 무시하고 다시 조회)
        private static Dictionary<string, string> LoadMemberId()
        {
            Dictionary<string, string> dic = new Dictionary<string, string>();
            try
            {
                if (!File.Exists(ID_FILE)) return dic;
                foreach (string line in File.ReadAllLines(ID_FILE, Encoding.UTF8))
                {
                    Match m = Regex.Match(line.Trim(), "^([^=]+)=(\\d+)$");
                    if (m.Success) dic[m.Groups[1].Value] = m.Groups[2].Value;
                }
            }
            catch (Exception ex)
            {
                Debug.WriteLine("두레이 ID 파일 읽기 실패: " + ex.Message);
            }
            return dic;
        }

        // 메신저 ID 를 파일에 저장 (실패해도 이번 실행 중에는 메모리에 저장한 ID 를 사용)
        private static void SaveMemberId()
        {
            try
            {
                List<string> lines = new List<string>();
                foreach (KeyValuePair<string, string> item in memberIdDic) lines.Add(item.Key + "=" + item.Value);
                File.WriteAllLines(ID_FILE, lines.ToArray(), Encoding.UTF8);
            }
            catch (Exception ex)
            {
                Debug.WriteLine("두레이 ID 파일 저장 실패: " + ex.Message);
            }
        }

        // userCode 조회는 비슷한 계정도 나오므로 계정이 정확히 같은 사람의 ID 만 사용
        private static string ParseMemberId(string json, string userCode)
        {
            foreach (Match m in Regex.Matches(json, "\"id\"\\s*:\\s*\"(\\d+)\"(?:(?!\"id\"\\s*:)[\\s\\S])*?\"userCode\"\\s*:\\s*\"([^\"]*)\""))
            {
                if (string.Equals(m.Groups[2].Value, userCode, StringComparison.OrdinalIgnoreCase)) return m.Groups[1].Value;
            }
            throw new DoorayException("두레이 계정 없음 (" + userCode + ")", false);
        }

        // 메신저 ID 로 메시지 전송 (실패하면 예외): POST /messenger/v1/channels/direct-send  body {"text": 메시지, "organizationMemberId": 메신저 ID}
        private static void SendDirect(string token, string memberId, string text, Stopwatch watch)
        {
            Request(token, "/messenger/v1/channels/direct-send", "{\"text\":\"" + Escape(text) + "\",\"organizationMemberId\":\"" + memberId + "\"}", watch, LIMIT_MS);
        }

        // 두레이 요청 (body 가 null 이면 조회 GET, 있으면 전송 POST). 두레이가 성공(isSuccessful:true)이라고 답한 경우만 응답을 돌려주고, 나머지는 예외
        private static string Request(string token, string path, string body, Stopwatch watch, int limitMs)
        {
            // .NET 4.0 에는 Tls12 상수가 없어 값(3072)으로 지정 (PC 에 .NET 4.5 이상이 설치돼 있어야 동작)
            ServicePointManager.SecurityProtocol = (SecurityProtocolType)3072;

            bool isFind = body == null;
            string step = isFind ? "[계정 조회] " : "[메시지 전송] ";
            DoorayException last = new DoorayException(step + "시간 초과 (요청 안 함)", false);
            for (int tryCnt = 1; ; tryCnt++)
            {
                int remain = limitMs - (int)watch.ElapsedMilliseconds;
                if (remain < MIN_MS) throw last;

                int wait = RETRY_WAIT_MS;
                try
                {
                    string json;
                    int timeoutMs = Math.Min(isFind ? FIND_TIMEOUT_MS : SEND_TIMEOUT_MS, remain);
                    using (TimeoutWebClient wc = new TimeoutWebClient(timeoutMs))
                    using (new Timer(delegate { wc.Stop(); }, null, timeoutMs, Timeout.Infinite))
                    {
                        wc.Encoding = Encoding.UTF8;
                        wc.Headers[HttpRequestHeader.Authorization] = "dooray-api " + token;
                        wc.Headers[HttpRequestHeader.ContentType] = "application/json";
                        json = isFind ? wc.DownloadString(BASE_URL + path) : wc.UploadString(BASE_URL + path, "POST", body);
                    }
                    if (Regex.IsMatch(json, "\"isSuccessful\"\\s*:\\s*true")) return json;
                    if (Regex.IsMatch(json, "\"isSuccessful\"\\s*:\\s*false")) throw new DoorayException(step + "두레이 거절", true);
                    throw new DoorayException(step + "두레이 응답이 아님", false);
                }
                catch (WebException ex)
                {
                    int code = 0;
                    string message = ex.Status.ToString();
                    HttpWebResponse response = ex.Response as HttpWebResponse;
                    if (response != null)
                    {
                        code = (int)response.StatusCode;
                        message = code.ToString();
                        response.Close();
                    }

                    last = new DoorayException(step + message, code >= 400 && code < 500 && code != 401 && code != 403 && code != 429);
                    if (code != 429) wait = RETRY_WAIT_MS * tryCnt;
                    bool isTimeLeft = limitMs - watch.ElapsedMilliseconds - wait >= MIN_MS; // 기다린 뒤 다시 요청할 시간이 남았는지
                    if (!isTimeLeft || !CanRetry(isFind, code, ex.Status, tryCnt)) throw last;
                }
                Thread.Sleep(wait);
            }
        }

        // 다시 요청해도 되는 오류: 전송(POST)은 확실히 전달되지 않은 경우만 (중복 전송 방지), 조회(GET)는 일시적인 오류 모두
        private static bool CanRetry(bool isFind, int code, WebExceptionStatus status, int tryCnt)
        {
            if (code == 429) return true;
            if (tryCnt >= MAX_TRY) return false;
            if (code == 503) return true;
            if (isFind) return code == 0 || code >= 500;
            return code == 0 && IsNotSent(status);
        }

        // 서버에 연결하기 전에 실패한 오류 (메시지가 나가지 않음)
        private static bool IsNotSent(WebExceptionStatus status)
        {
            return status == WebExceptionStatus.NameResolutionFailure
                || status == WebExceptionStatus.ProxyNameResolutionFailure
                || status == WebExceptionStatus.ConnectFailure
                || status == WebExceptionStatus.SecureChannelFailure
                || status == WebExceptionStatus.TrustFailure;
        }

        // JSON 문자열 안에 넣을 수 있게 특수문자 처리
        private static string Escape(string s)
        {
            return Regex.Replace(s.Replace("\\", "\\\\").Replace("\"", "\\\"").Replace("\r", "").Replace("\n", "\\n"), "[\\x00-\\x1f]", " ");
        }
    }
}
