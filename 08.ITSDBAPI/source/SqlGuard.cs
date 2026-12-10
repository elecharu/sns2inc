using System;
using System.Collections.Generic;
using System.Text;
using System.Text.RegularExpressions;

namespace ItsDbApi
{
    /// <summary>
    /// 실행 전 SQL 형식 검사.
    /// 문자열 리터럴을 비운 뒤 문장마다 시작 형식과 허용하지 않는 구문을 확인한다.
    /// appsettings.json 의 SqlGuardMode : LogOnly | Block
    /// </summary>
    public static class SqlGuard
    {
        private const int MaxStatements = 200;

        private static readonly Regex StatementStart = new Regex(
            @"^(CALL\s+[A-Za-z_][A-Za-z0-9_]*\s*\(|SELECT\b|INSERT\b|UPDATE\b|DELETE\b|COMMIT\b)",
            RegexOptions.IgnoreCase);

        private static readonly Regex Denied = new Regex(
            @"\b(GLOBAL|OUTFILE|DUMPFILE|LOAD_FILE|LOAD\s+DATA|GENERAL_LOG|GENERAL_LOG_FILE|SLOW_QUERY_LOG|SLOW_QUERY_LOG_FILE" +
            @"|EXTRACTVALUE|UPDATEXML|SLEEP|BENCHMARK|INFORMATION_SCHEMA|PERFORMANCE_SCHEMA" +
            @"|GRANT|REVOKE|CREATE|DROP|ALTER|TRUNCATE|RENAME|SHUTDOWN|PREPARE|EXECUTE|DEALLOCATE|HANDLER" +
            @"|INSTALL|UNINSTALL|KILL|FLUSH|SYS_EVAL|SYS_EXEC|SYS_BINEVAL|LIB_MYSQLUDF|SONAME)\b",
            RegexOptions.IgnoreCase);

        private static readonly Regex IntoVariable = new Regex(@"\bINTO\s*@", RegexOptions.IgnoreCase);
        private static readonly Regex SystemSchema = new Regex(@"\bmysql\s*\.", RegexOptions.IgnoreCase);

        /// <summary>
        /// 문제가 없으면 null, 있으면 사유를 돌려준다.
        /// </summary>
        public static string Check(string sql)
        {
            if (string.IsNullOrWhiteSpace(sql)) return "빈 SQL";

            string stripped;
            if (!StripLiterals(sql, out stripped)) return "따옴표 짝 불일치";

            if (stripped.Contains("--") || stripped.Contains("#") || stripped.Contains("/*") || stripped.Contains("*/"))
                return "주석";
            if (stripped.Contains("@@")) return "시스템 변수";

            Match m = Denied.Match(stripped);
            if (m.Success) return "허용하지 않는 구문: " + m.Value.ToUpperInvariant();
            if (IntoVariable.IsMatch(stripped)) return "허용하지 않는 구문: INTO @";
            if (SystemSchema.IsMatch(stripped)) return "시스템 스키마";

            List<string> statements = new List<string>();
            foreach (string s in stripped.Split(';'))
            {
                string t = s.Trim();
                if (t.Length > 0) statements.Add(t);
            }
            if (statements.Count == 0) return "빈 SQL";
            if (statements.Count > MaxStatements) return "문장 수 초과";

            foreach (string t in statements)
            {
                if (!StatementStart.IsMatch(t))
                {
                    string head = t.Length > 20 ? t.Substring(0, 20) : t;
                    return "허용하지 않는 문장 형식: " + head;
                }
            }
            return null;
        }

        // 문자열 리터럴('...', "...")을 '' 로 바꾼다. 짝이 맞지 않으면 false.
        // 리터럴 안의 \x 는 이스케이프, 같은 따옴표 두 개는 따옴표 한 개로 본다. `식별자` 는 따옴표만 뗀다.
        private static bool StripLiterals(string sql, out string result)
        {
            StringBuilder sb = new StringBuilder(sql.Length);
            int i = 0;
            while (i < sql.Length)
            {
                char c = sql[i];
                if (c == '\'' || c == '"')
                {
                    char q = c;
                    i++;
                    bool closed = false;
                    while (i < sql.Length)
                    {
                        char d = sql[i];
                        if (d == '\\') { i += 2; continue; }
                        if (d == q)
                        {
                            if (i + 1 < sql.Length && sql[i + 1] == q) { i += 2; continue; }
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
                if (c == '`') { i++; continue; }
                sb.Append(c);
                i++;
            }
            result = sb.ToString();
            return true;
        }
    }
}
