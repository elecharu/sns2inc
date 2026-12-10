// 2026-12-10 접속정보 통합 설정 — 값 하나로 웹·PDA·리포트·현장 접속 파일을 만들고, 기존 파일에서 값을 읽어 온다.
// 화면(CONN_CONFIG.cs)과 시험 도구가 같이 쓴다. 암호화는 웹 App_Code\ItsSecurity.cs (웹·PDA·ITSLIB·ITSIF 모두 같은 키).
//
// 만드는 파일 (저장소 폴더의 각 자리에 바로 쓴다. 덮어쓰기 전 기존 파일은 09.CONN_CONFIG\bin\backup\<일시>\ 에 백업)
//   01.Office\App_Data\db.config            웹      <add name="MES" connectionString="(접속문자열 통째 EncDES)"/>      주소 = 서버 안 주소
//   03.Pda\App_Data\db.config               PDA     위와 같음, DB 이름만 PDA 것                                  주소 = 서버 안 주소
//   01.Office\Reports\ITS_CONFIG_MARIA.xml  리포트  줄마다 "--항목:값", 비밀번호만 EncDES, 줄바꿈 LF (서버 ItsLibRpt.dll 형식)  주소 = 서버 안 주소
//   02.Site\AAABIN\ITS_CONFIG_MARIA.xml     현장    줄마다 "--항목: EncDES(값)", program_title·message_title 포함   주소 = 현장 PC 가 쓰는 주소
//   02.Site\AAALIB\ITS_CONFIG_MARIA.xml     현장    위와 같은 파일 (서버 /TML/, 인터페이스·자동검사기 exe 옆에도 이 파일을 넣는다)
// 서버 안 주소: 웹·리포트가 도는 서버에서 DB 에 붙는 주소 (지금 localhost). 서버는 자기 공인 IP 로는 DB 에 못 붙는다(2026-12-10 리포트 실패 원인).
using System;
using System.Collections.Generic;
using System.IO;
using System.Text;
using System.Text.RegularExpressions;

public class ConnValues
{
    public string Addr = "", Port = "33061", User = "", Password = "";   // Addr = 현장 PC 가 쓰는 주소
    public string InnerAddr = "localhost";                                // 서버 안에서 쓰는 주소 (웹·PDA·리포트)
    public string WebDb = "", PdaDb = "";
    public string ProgramTitle = "", MessageTitle = "";
}

public static class ConnFiles
{
    public const string WEB_DBCONFIG = @"01.Office\App_Data\db.config";
    public const string PDA_DBCONFIG = @"03.Pda\App_Data\db.config";
    public const string REPORT_XML = @"01.Office\Reports\ITS_CONFIG_MARIA.xml";
    public const string SITE_XML = @"02.Site\AAABIN\ITS_CONFIG_MARIA.xml";
    public const string SITE_XML2 = @"02.Site\AAALIB\ITS_CONFIG_MARIA.xml";
    // 현장 파일을 찾을 자리 (불러오기용)
    public static readonly string[] SITE_XML_SOURCES = { SITE_XML, SITE_XML2, @"TML\ITS_CONFIG_MARIA.xml" };
    public static readonly string[] ALL_FILES = { WEB_DBCONFIG, PDA_DBCONFIG, REPORT_XML, SITE_XML, SITE_XML2 };
    // 파일 순번: 화면의 폴더 칸·설정 파일 키·백업 폴더 이름이 이 순서를 따른다
    public const int WEB = 0, PDA = 1, REPORT = 2, SITE = 3, SITE2 = 4;
    public static readonly string[] KEYS = { "web", "pda", "report", "site", "site2" };
    public static readonly string[] LABELS = { "웹 App_Data", "PDA App_Data", "리포트 Reports", "현장 1", "현장 2" };

    // 저장소 기준 기본 파일 경로 5개
    public static string[] DefaultPaths(string root)
    {
        string[] p = new string[ALL_FILES.Length];
        for (int i = 0; i < p.Length; i++) p[i] = Path.Combine(root, ALL_FILES[i]);
        return p;
    }

    // ------------------------------------------------------------ 만들기
    static string Q(string v)
    {
        if (v.IndexOfAny(new[] { ';', '\'', '"', '=' }) < 0 && v.Trim() == v) return v;
        return "\"" + v.Replace("\"", "\"\"") + "\"";
    }

    public static string ConnString(string addr, ConnValues v, string db)
    {
        return "server=" + Q(addr) + ";port=" + v.Port + ";user id=" + Q(v.User) + ";password=" + Q(v.Password) + ";database=" + Q(db);
    }

    public static string DbConfigText(ConnValues v, string db)
    {
        string enc = ItsSecurity.EncDES(ConnString(v.InnerAddr, v, db));
        return "<?xml version=\"1.0\" encoding=\"utf-8\"?>\r\n"
             + "<connectionStrings>\r\n"
             + "  <add name=\"MES\" connectionString=\"" + System.Security.SecurityElement.Escape(enc) + "\"/>\r\n"
             + "</connectionStrings>\r\n";
    }

    public static string ReportText(ConnValues v)
    {
        return "--addr:" + v.InnerAddr + "\n--port:" + v.Port + "\n--user:" + v.User + "\n--password:" + ItsSecurity.EncDES(v.Password) + "\n--dbname:" + v.WebDb;
    }

    public static string SiteText(ConnValues v)
    {
        var sb = new StringBuilder();
        sb.Append("--addr: " + ItsSecurity.EncDES(v.Addr) + "\r\n");
        sb.Append("--port: " + ItsSecurity.EncDES(v.Port) + "\r\n");
        sb.Append("--user: " + ItsSecurity.EncDES(v.User) + "\r\n");
        sb.Append("--password: " + ItsSecurity.EncDES(v.Password) + "\r\n");
        sb.Append("--dbname: " + ItsSecurity.EncDES(v.WebDb) + "\r\n");
        if (v.ProgramTitle != "") sb.Append("--program_title: " + ItsSecurity.EncDES(v.ProgramTitle) + "\r\n");
        if (v.MessageTitle != "") sb.Append("--message_title: " + ItsSecurity.EncDES(v.MessageTitle) + "\r\n");
        return sb.ToString();
    }

    public static string Check(ConnValues v)
    {
        if (v.Addr == "" || v.InnerAddr == "" || v.User == "" || v.Password == "" || v.WebDb == "" || v.PdaDb == "")
            return "주소 2개·계정·비밀번호·웹 DB·PDA DB 를 모두 입력하세요.";
        int port;
        if (!int.TryParse(v.Port, out port) || port <= 0 || port > 65535) return "포트 번호가 올바르지 않습니다.";
        if (Regex.IsMatch(v.Addr + v.InnerAddr + v.Port + v.User + v.WebDb, @"\s"))
            return "주소·계정·DB 이름에 빈칸을 넣을 수 없습니다.";
        return null;
    }

    public static List<string> WriteAll(ConnValues v, string root, string backupDir)
    {
        return WriteAll(v, DefaultPaths(root), backupDir);
    }

    // 파일 경로 5개(빈 칸은 건너뜀)에 쓴다. backupDir 가 있으면 덮어쓰기 전 기존 파일을 backupDir\<키>\ 에 복사한다. 쓴 파일 목록을 돌려준다.
    public static List<string> WriteAll(ConnValues v, string[] paths, string backupDir)
    {
        var done = new List<string>();
        string site = SiteText(v);
        Write(paths, WEB, DbConfigText(v, v.WebDb), false, backupDir, done);
        Write(paths, PDA, DbConfigText(v, v.PdaDb), false, backupDir, done);
        Write(paths, REPORT, ReportText(v), false, backupDir, done);
        Write(paths, SITE, site, true, backupDir, done);    // 현장 파일은 원래 BOM 이 있다
        Write(paths, SITE2, site, true, backupDir, done);
        return done;
    }

    static void Write(string[] paths, int i, string text, bool bom, string backupDir, List<string> done)
    {
        string path = paths[i];
        if (string.IsNullOrEmpty(path)) return;
        if (backupDir != null && File.Exists(path))
        {
            string bak = Path.Combine(backupDir, KEYS[i] + "\\" + Path.GetFileName(path));
            Directory.CreateDirectory(Path.GetDirectoryName(bak));
            File.Copy(path, bak, true);
        }
        Directory.CreateDirectory(Path.GetDirectoryName(path));
        File.WriteAllText(path, text, new UTF8Encoding(bom));
        done.Add(path);
    }

    // ------------------------------------------------------------ 불러오기 (비밀번호는 채우지 않는다)
    public static List<string> LoadFrom(string root, ConnValues v)
    {
        return LoadFrom(DefaultPaths(root), v);
    }

    // 파일 경로 5개 중 있는 파일만 읽는다. 읽은 파일 설명을 돌려준다.
    public static List<string> LoadFrom(string[] paths, ConnValues v)
    {
        var read = new List<string>();
        // 현장 파일: 현장 주소·제목 (+ 포트·계정·DB)
        foreach (int i in new[] { SITE, SITE2 })
        {
            Dictionary<string, string> site = string.IsNullOrEmpty(paths[i]) ? null : ReadSiteXml(paths[i]);
            if (site == null) continue;
            Get(site, "addr", ref v.Addr); Get(site, "port", ref v.Port); Get(site, "user", ref v.User); Get(site, "dbname", ref v.WebDb);
            Get(site, "program_title", ref v.ProgramTitle); Get(site, "message_title", ref v.MessageTitle);
            read.Add(LABELS[i]);
            break;
        }
        // 리포트 파일: 서버 안 주소
        Dictionary<string, string> rpt = ReadReportXml(paths[REPORT]);
        if (rpt != null)
        {
            Get(rpt, "addr", ref v.InnerAddr); Get(rpt, "port", ref v.Port); Get(rpt, "user", ref v.User); Get(rpt, "dbname", ref v.WebDb);
            read.Add(LABELS[REPORT]);
        }
        // 웹·PDA db.config: DB 이름 (개발 PC 의 db.config 는 주소가 서버 안 주소와 다를 수 있어 주소는 읽지 않는다)
        Dictionary<string, string> web = ReadDbConfig(paths[WEB]);
        if (web != null)
        {
            Get(web, "port", ref v.Port); Get(web, "userid", ref v.User); Get(web, "database", ref v.WebDb);
            if (v.Addr == "") Get(web, "server", ref v.Addr);
            read.Add(LABELS[WEB]);
        }
        Dictionary<string, string> pda = ReadDbConfig(paths[PDA]);
        if (pda != null)
        {
            Get(pda, "database", ref v.PdaDb);
            read.Add(LABELS[PDA]);
        }
        return read;
    }

    static void Get(Dictionary<string, string> d, string k, ref string target)
    {
        string s;
        if (d.TryGetValue(k, out s) && s != "") target = s;
    }

    // db.config → 접속 문자열 항목 (키는 소문자·빈칸 없음: server, port, userid, password, database)
    public static Dictionary<string, string> ReadDbConfig(string path)
    {
        if (!File.Exists(path)) return null;
        string xml = File.ReadAllText(path, Encoding.UTF8);
        Match m = Regex.Match(xml, "<add\\s+name=\"MES\"\\s+connectionString=\"([^\"]*)\"");
        if (!m.Success) return null;
        string cs = System.Net.WebUtility.HtmlDecode(m.Groups[1].Value).Trim();
        if (cs.StartsWith("ENC:")) cs = cs.Substring(4);
        if (cs.IndexOf(';') < 0) cs = ItsSecurity.DecDES(cs);
        var d = new Dictionary<string, string>();
        foreach (Match p in Regex.Matches(cs, "\\s*([^=;]+?)\\s*=\\s*(\"(?:[^\"]|\"\")*\"|'[^']*'|[^;]*)\\s*(;|$)"))
        {
            string k = p.Groups[1].Value.ToLower().Replace(" ", ""), val = p.Groups[2].Value;
            if (val.Length >= 2 && val[0] == '"' && val[val.Length - 1] == '"') val = val.Substring(1, val.Length - 2).Replace("\"\"", "\"");
            else if (val.Length >= 2 && val[0] == '\'' && val[val.Length - 1] == '\'') val = val.Substring(1, val.Length - 2);
            if (k == "uid" || k == "user") k = "userid";
            if (k == "pwd") k = "password";
            d[k] = val;
        }
        return d;
    }

    // 현장 형식(--항목: 암호문) → 항목
    public static Dictionary<string, string> ReadSiteXml(string path)
    {
        if (!File.Exists(path)) return null;
        var d = new Dictionary<string, string>();
        foreach (string line in File.ReadAllLines(path, Encoding.UTF8))
        {
            Match m = Regex.Match(line.Trim().TrimStart('\uFEFF'), @"^--(\w+):\s*(\S+)");
            if (m.Success) d[m.Groups[1].Value] = ItsSecurity.DecDES(m.Groups[2].Value);
        }
        return d;
    }

    // 리포트 형식(--항목:값, 비밀번호만 암호문) → 항목 (비밀번호는 푼 값)
    public static Dictionary<string, string> ReadReportXml(string path)
    {
        if (!File.Exists(path)) return null;
        var d = new Dictionary<string, string>();
        foreach (Match m in Regex.Matches(File.ReadAllText(path, Encoding.UTF8), @"--(\w+):\s*(\S*)")) d[m.Groups[1].Value] = m.Groups[2].Value;
        string pw;
        if (d.TryGetValue("password", out pw) && pw != "")
        {
            try { d["password"] = ItsSecurity.DecDES(pw); } catch { }   // 옛 평문 파일이면 그대로 둔다
        }
        return d;
    }
}
