using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;

/// <summary>
/// 화면(JS)이 보내는 SQL 문자열을 실행 직전에 검사한다.
///
/// 정상 요청 형식은 두 가지뿐이다.
///   - CALL 프로시저('┃KEY»VALUE┃...') 를 ; 로 이은 배치 (ItsMaria.js ToString)
///   - SELECT 단일 문장 (AddQuery, 콤보 GPCD)
///
/// 검사 순서
///   1. 문자열 리터럴을 비운다.
///   2. 각 문장의 형식을 확인한다.
///   3. 허용하지 않는 구문을 확인한다.
///
/// 규칙 등급: Hard(항상 적용) / Soft(SqlGuardMode 에 따름)
///
/// web.config appSettings
///   SqlGuardMode   : Block | LogOnly (없으면 Block)
///   SqlGuardLogDir : 기록 폴더
/// </summary>
public static class SqlGuard
{
    private const int MaxStatements = 50;

    // Hard
    private static readonly Regex HardWords = new Regex(
        @"\b(GLOBAL|INTO|OUTFILE|DUMPFILE|LOAD_FILE|GENERAL_LOG|GENERAL_LOG_FILE|SLOW_QUERY_LOG|SLOW_QUERY_LOG_FILE" +
        @"|EXTRACTVALUE|UPDATEXML|SLEEP|BENCHMARK|INFORMATION_SCHEMA|PERFORMANCE_SCHEMA" +
        @"|GRANT|REVOKE|CREATE|DROP|ALTER|TRUNCATE|RENAME|SHUTDOWN|PREPARE|EXECUTE|DEALLOCATE|HANDLER" +
        @"|INSTALL|UNINSTALL|KILL|FLUSH" +
        @"|SYS_EVAL|SYS_EXEC|SYS_BINEVAL|LIB_MYSQLUDF|SONAME|XP_CMDSHELL|OPENROWSET)\b",
        RegexOptions.IgnoreCase);

    // 시스템 스키마
    private static readonly Regex MysqlSchema = new Regex(@"\bmysql\s*\.", RegexOptions.IgnoreCase);

    // Soft
    private static readonly Regex SoftWords = new Regex(
        @"\b(SET|LOAD|SHOW|USE|LOCK|UNLOCK|INSERT|UPDATE|DELETE|REPLACE)\b",
        RegexOptions.IgnoreCase);

    private static readonly Regex CallStart = new Regex(@"^CALL\s+[A-Za-z_][A-Za-z0-9_]*\s*\(", RegexOptions.IgnoreCase);
    private static readonly Regex SelectStart = new Regex(@"^SELECT\s", RegexOptions.IgnoreCase);

    private static readonly object LogLock = new object();

    /// <summary>
    /// 검사 결과.
    /// </summary>
    public class Result
    {
        public bool Hard;
        public string Reason;
        public Result(bool hard, string reason) { Hard = hard; Reason = reason; }
    }

    /// <summary>
    /// 규칙 위반을 찾는다. 위반이 없으면 null. (기록·모드 적용 없음 — 테스트용)
    /// </summary>
    public static Result Inspect(string query)
    {
        if (string.IsNullOrEmpty(query) || query.Trim() == "") return null;

        string stripped;
        if (!StripLiterals(query, out stripped))
        {
            return new Result(true, "따옴표 짝이 맞지 않음");
        }

        // 주석·시스템 변수
        if (stripped.IndexOf("/*") > -1) return new Result(true, "/*");
        if (stripped.IndexOf("@@") > -1) return new Result(true, "@@");

        Match m = HardWords.Match(stripped);
        if (m.Success) return new Result(true, m.Value);
        m = MysqlSchema.Match(stripped);
        if (m.Success) return new Result(true, m.Value);

        // 문장 구조: 각 문장은 CALL 식별자( 또는 SELECT 로 시작
        string[] statements = stripped.Split(';');
        int count = 0;
        foreach (string raw in statements)
        {
            string st = raw.Trim();
            if (st == "") continue;
            count++;
            if (!CallStart.IsMatch(st) && !SelectStart.IsMatch(st))
            {
                return new Result(true, "허용되지 않는 문장: " + Left(st, 30));
            }
        }
        if (count > MaxStatements) return new Result(false, "문장 수 초과: " + count);

        if (stripped.IndexOf("--") > -1) return new Result(false, "--");
        if (stripped.IndexOf('#') > -1) return new Result(false, "#");
        m = SoftWords.Match(stripped);
        if (m.Success) return new Result(false, m.Value);

        return null;
    }

    /// <summary>
    /// 실행 직전에 호출한다. 막아야 하면 true.
    /// </summary>
    public static bool IsBlocked(string query)
    {
        Result r = Inspect(query);
        if (r == null) return false;

        bool block = r.Hard || Mode != "LOGONLY";
        Log(block ? "BLOCK" : "DETECT", r, query);
        return block;
    }

    /// <summary>
    /// 이전 버전과의 호환용 — 위반 사유를 돌려준다(없으면 null). 모드·기록은 적용하지 않는다.
    /// </summary>
    public static string FindBlocked(string query)
    {
        Result r = Inspect(query);
        return r == null ? null : r.Reason;
    }

    private static readonly Regex ComCallProc = new Regex(@"^CALL\s+COMCALLC\s*\(\s*'([A-Za-z0-9_]+)'", RegexOptions.IgnoreCase);
    // 콤보 데이터 직접 호출 (ItsGrid.js·ItsCombo.js)
    private static readonly Regex DirectCallProc = new Regex(@"^CALL\s+(DC_COMBO)\s*\(", RegexOptions.IgnoreCase);

    /// <summary>
    /// 모든 문장이 CALL COMCALLC('허용 프로시저', ...) 또는 CALL DC_COMBO(...) 이고 그 이름이 허용 목록에 있는지 확인한다.
    /// allowCsv: 쉼표로 구분한 프로시저 이름 (대소문자 무시)
    /// </summary>
    public static bool OnlyProcs(string query, string allowCsv)
    {
        if (string.IsNullOrEmpty(query) || string.IsNullOrEmpty(allowCsv)) return false;

        HashSet<string> allow = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach (string p in allowCsv.Split(',')) { if (p.Trim() != "") allow.Add(p.Trim()); }

        List<string> statements = SplitStatements(query);
        if (statements == null) return false;   // 따옴표 짝 불일치

        int count = 0;
        foreach (string st in statements)
        {
            string s = st.Trim();
            if (s == "") continue;
            count++;
            Match m = ComCallProc.Match(s);
            if (!m.Success) m = DirectCallProc.Match(s);
            if (!m.Success || !allow.Contains(m.Groups[1].Value)) return false;
        }
        return count > 0;
    }

    /// <summary>
    /// DB 호출 실패 시 화면에 보낼 메시지.
    /// 프로시저가 COMERR 로 돌려준 업무 메시지(_ERR_ 행)와 세션 만료 메시지는 그대로,
    /// 그 밖의 DB 예외(문법 오류, 접속 오류 등)는 일반 문구로 바꾸고 원문은 기록 파일에만 남긴다.
    /// </summary>
    public static string SafeErrorMessage(string errMessage, DataSet ds, string query)
    {
        if (errMessage == "ERROR:로그인 세션이 끊겼습니다.") return errMessage;   // JS 가 이 문구로 로그인 화면 전환
        try
        {
            if (ds != null && ds.Tables.Count > 0)
            {
                DataTable last = ds.Tables[ds.Tables.Count - 1];
                if (last.Columns.Count > 0 && last.Rows.Count > 0 && last.Rows[0][0].ToString() == "_ERR_")
                {
                    return errMessage;
                }
            }
        }
        catch { }

        Log("DBERROR", new Result(false, errMessage), query ?? "");
        return "처리 중 오류가 발생했습니다. 관리자에게 문의하세요.";
    }

    /// <summary>
    /// 허용 목록 검사(OnlyProcs)에서 거부한 요청을 기록한다.
    /// action: 기록 구분 (NOSESSION, LOGIN 등)
    /// </summary>
    public static void LogDenied(string action, string query)
    {
        string procs = "";
        List<string> statements = SplitStatements(query ?? "");
        if (statements != null)
        {
            foreach (string st in statements)
            {
                Match m = ComCallProc.Match(st.Trim());
                if (m.Success) procs += (procs == "" ? "" : ",") + m.Groups[1].Value;
            }
        }
        Log(action, new Result(true, "프로시저: " + (procs == "" ? "(COMCALLC 아님)" : procs)), query ?? "");
    }

    /// <summary>
    /// SQL 이 아닌 입구(파일 업로드·리포트 실행 등)에서 거부·오류를 같은 기록 파일에 남긴다.
    /// action 예: UPLOAD, REPORT, FILECOPY
    /// </summary>
    public static void LogEvent(string action, string reason, string detail)
    {
        Log(action, new Result(true, reason ?? ""), detail ?? "");
    }

    // 리터럴 밖의 ; 로 문장을 나눈다. 따옴표 짝이 안 맞으면 null.
    private static List<string> SplitStatements(string q)
    {
        List<string> list = new List<string>();
        StringBuilder cur = new StringBuilder();
        int i = 0;
        while (i < q.Length)
        {
            char c = q[i];
            if (c == '\'' || c == '"')
            {
                char quote = c;
                int start = i;
                i++;
                bool closed = false;
                while (i < q.Length)
                {
                    char d = q[i];
                    if (d == '\\') { i += 2; continue; }
                    if (d == quote)
                    {
                        if (i + 1 < q.Length && q[i + 1] == quote) { i += 2; continue; }
                        closed = true;
                        i++;
                        break;
                    }
                    i++;
                }
                if (!closed) return null;
                cur.Append(q, start, i - start);
                continue;
            }
            if (c == ';') { list.Add(cur.ToString()); cur.Length = 0; i++; continue; }
            cur.Append(c);
            i++;
        }
        list.Add(cur.ToString());
        return list;
    }

    private static string Mode
    {
        get
        {
            string v = ConfigurationManager.AppSettings["SqlGuardMode"];
            return string.IsNullOrEmpty(v) ? "BLOCK" : v.Trim().ToUpper();
        }
    }

    // 문자열 리터럴을 '' 로 바꾼다. 짝이 안 맞으면 false.
    // MySQL 기본 모드(NO_BACKSLASH_ESCAPES 아님) 기준: 리터럴 안의 \x 는 이스케이프, '' 는 따옴표 한 개.
    private static bool StripLiterals(string q, out string result)
    {
        StringBuilder sb = new StringBuilder(q.Length);
        int i = 0;
        while (i < q.Length)
        {
            char c = q[i];
            if (c == '\'' || c == '"')
            {
                char quote = c;
                i++;
                bool closed = false;
                while (i < q.Length)
                {
                    char d = q[i];
                    if (d == '\\') { i += 2; continue; }
                    if (d == quote)
                    {
                        if (i + 1 < q.Length && q[i + 1] == quote) { i += 2; continue; }
                        closed = true;
                        i++;
                        break;
                    }
                    i++;
                }
                if (!closed) { result = null; return false; }
                sb.Append("''");
                continue;
            }
            if (c == '`')
            {
                int end = q.IndexOf('`', i + 1);
                if (end < 0) { result = null; return false; }
                sb.Append(q, i + 1, end - i - 1);
                i = end + 1;
                continue;
            }
            sb.Append(c);
            i++;
        }
        result = sb.ToString();
        return true;
    }

    private static void Log(string action, Result r, string query)
    {
        try
        {
            string dir = ConfigurationManager.AppSettings["SqlGuardLogDir"];
            if (string.IsNullOrEmpty(dir))
            {
                dir = HttpContext.Current != null
                    ? HttpContext.Current.Server.MapPath("~/App_Data/SqlGuardLog")
                    : Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "SqlGuardLog");
            }
            Directory.CreateDirectory(dir);

            string ip = "", page = "";
            HttpContext ctx = HttpContext.Current;
            if (ctx != null)
            {
                ip = ctx.Request.UserHostAddress;
                page = ctx.Request.Path;
            }

            // 로그인 요청의 비밀번호 값은 기록하지 않는다
            string masked = Regex.Replace(query, @"(PASS[^»┃']*»)[^┃']*", "$1****", RegexOptions.IgnoreCase);
            masked = Left(masked.Replace("\r", " ").Replace("\n", " ").Replace("\t", " "), 4000);

            string line = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "\t" + action + "\t" + (r.Hard ? "HARD" : "SOFT")
                + "\t" + ip + "\t" + page + "\t" + r.Reason + "\t" + masked + Environment.NewLine;

            lock (LogLock)
            {
                File.AppendAllText(Path.Combine(dir, "SqlGuard_" + DateTime.Now.ToString("yyyyMMdd") + ".log"), line, Encoding.UTF8);
            }
        }
        catch
        {
            // 기록 실패가 차단 판단을 바꾸지 않게 한다
        }
    }

    private static string Left(string s, int len)
    {
        return s.Length <= len ? s : s.Substring(0, len);
    }
}
