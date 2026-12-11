using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Common;
using System.Data.SqlClient;
using System.IO;
using System.Text;
using MySql.Data.MySqlClient;
using Oracle.ManagedDataAccess.Client;

namespace ITSIF_INTERFACE
{
    // 프로그램 설정 - Config.txt (자동실행, 정기점검 알림, 시편 기타출고)
    // DB 접속정보는 여기에 두지 않는다: MES 는 ITS_CONFIG_MARIA.xml, ERP(MSSQL)는 ITS_CONFIG_MSSQL.xml
    // (ITS_CONFIG.exe 와 같은 형식이며, 2026-12-11 부터 이 프로그램의 설정 화면에서도 수정·저장한다)
    public static class Config
    {
        public const string FILE = "Config.txt";
        public const string MARIA_FILE = "MariaConfig.txt";

        // DB 종류
        public const string DB_MARIADB = "MARIADB";
        public const string DB_MYSQL = "MYSQL";
        public const string DB_MSSQL = "MSSQL";
        public const string DB_ORACLE = "ORACLE";

        public static string ErpDbType = DB_MSSQL;
        public static string ErpHost = "";
        public static string ErpPort = "";
        public static string ErpDbName = "";
        public static string ErpUser = "";
        public static string ErpPass = "";

        // 프로그램 시작 시 바로 수집 시작
        public static bool AutoRun = true;

        // 설비 정기점검 미실시 알림 (두레이) - 사용 여부, 매월 발송일(1~28), 발송 시각
        public static bool NoticeOn = true;
        public static int NoticeDay = 1;
        public static int NoticeHour = 8;
        public static int NoticeMinute = 30;

        // 시편창고 재고 월 1회 기타출고 (2026-12-11) - 사용 여부, 매월 실행일(1~28), 실행 시각 (기본 매월 1일 00:00)
        public static bool TestOutOn = true;
        public static int TestOutDay = 1;
        public static int TestOutHour = 0;
        public static int TestOutMinute = 0;

        // 설정 파일의 비밀번호는 ITS 공통 방식(ItsSecurity DES)으로 암호화해 "ENC:..." 로 저장한다.
        // "ENC:" 로 시작하지 않는 값은 예전 평문으로 보고 그대로 읽는다 (MigrateSecrets 가 시작할 때 암호화해 다시 저장)
        public const string ENC_PREFIX = "ENC:";

        public static string Protect(string plain)
        {
            if (string.IsNullOrEmpty(plain)) return "";
            return ENC_PREFIX + ItsSecurity.EncDES(plain);
        }

        public static string Unprotect(string stored)
        {
            if (stored == null) return "";
            stored = stored.Trim();
            if (!stored.StartsWith(ENC_PREFIX)) return stored;
            return ItsSecurity.DecDES(stored.Substring(ENC_PREFIX.Length));
        }

        // 예전 텍스트 설정(MariaConfig.txt, Config.txt 의 ERP 항목)을 ITS_CONFIG 암호화 xml 로 옮긴다 (프로그램 시작 시 1회)
        public static void MigrateSecrets()
        {
            // MariaConfig.txt -> ITS_CONFIG_MARIA.xml
            if (File.Exists(MARIA_FILE) && !File.Exists(MariaXmlPath))
            {
                string host = "", port = "", user = "", pass = "", db = "";
                foreach (string line in File.ReadAllLines(MARIA_FILE, Encoding.UTF8))
                {
                    if (line.StartsWith("--host=")) host = line.Substring(7).Trim();
                    else if (line.StartsWith("--port=")) port = line.Substring(7).Trim();
                    else if (line.StartsWith("--user=")) user = line.Substring(7).Trim();
                    else if (line.StartsWith("--password=")) pass = Unprotect(line.Substring(11));
                    else if (line.StartsWith("--dbname=")) db = line.Substring(9).Trim();
                }
                if (host != "")
                {
                    WriteXml(MariaXmlPath, host, port, user, pass, db);
                    File.Delete(MARIA_FILE);   // xml 로 옮겼으니 텍스트 파일은 지운다
                }
            }
            else if (File.Exists(MARIA_FILE) && File.Exists(MariaXmlPath))
            {
                File.Delete(MARIA_FILE);   // xml 을 쓰므로 남아 있는 텍스트 설정은 지운다
            }
            // 예전 Config.txt 에 ERP(MSSQL) 접속정보가 있으면 ITS_CONFIG_MSSQL.xml 로 옮기고 Config.txt 에서는 뺀다
            if (File.Exists(FILE))
            {
                Dictionary<string, string> v = new Dictionary<string, string>();
                foreach (string line in File.ReadAllLines(FILE, Encoding.UTF8))
                {
                    int point = line.IndexOf('=');
                    if (!line.StartsWith("--erp_") || point < 0) continue;
                    v[line.Substring(2, point - 2).Trim().ToLower()] = line.Substring(point + 1).Trim();
                }

                if (v.Count > 0)
                {
                    string type;
                    bool isMssql = !v.TryGetValue("erp_dbtype", out type) || type.ToUpper() == DB_MSSQL;
                    string host;
                    if (isMssql && !File.Exists(MssqlXmlPath) && v.TryGetValue("erp_host", out host) && host != "")
                    {
                        string port, db, user, pass;
                        v.TryGetValue("erp_port", out port);
                        v.TryGetValue("erp_dbname", out db);
                        v.TryGetValue("erp_user", out user);
                        v.TryGetValue("erp_password", out pass);
                        WriteXml(MssqlXmlPath, host, port ?? "", user ?? "", Unprotect(pass ?? ""), db ?? "");
                    }

                    // xml 이 있으면 ERP 줄을 정리한다 (xml 로 옮기지 못한 접속정보는 지우지 않는다)
                    if (File.Exists(MssqlXmlPath))
                    {
                        Load();
                        Save();
                    }
                }
            }
        }

        // MES(수신) DB 접속정보는 ITS_CONFIG.exe 가 만드는 ITS_CONFIG_MARIA.xml 을 먼저 쓰고(다른 ITS 프로그램과 같은 방식, 모든 값이 암호화됨),
        // 설정 화면에서는 MES 접속정보를 바꾸지 않는다 (ITS_CONFIG.exe 로 변경)
        public const string MARIA_XML = "ITS_CONFIG_MARIA.xml";

        public static string MariaXmlPath
        {
            get { return Path.Combine(AppDomain.CurrentDomain.BaseDirectory, MARIA_XML); }
        }

        public static bool UseMariaXml
        {
            get { return File.Exists(MariaXmlPath); }
        }

        // ERP(송신) DB 가 MSSQL 이면 ITS_CONFIG.exe 의 MS-SQL 탭이 만드는 ITS_CONFIG_MSSQL.xml 을 쓴다 (형식은 MARIA 와 같음).
        // xml 이 있으면 Config.txt 에는 ERP 접속정보(주소·포트·DB명·계정·비밀번호)를 쓰지 않는다. (Oracle·MariaDB 는 Config.txt 사용)
        public const string MSSQL_XML = "ITS_CONFIG_MSSQL.xml";

        public static string MssqlXmlPath
        {
            get { return Path.Combine(AppDomain.CurrentDomain.BaseDirectory, MSSQL_XML); }
        }

        public static bool UseErpXml
        {
            get { return File.Exists(MssqlXmlPath); }
        }

        // 설정 화면에서 수정한 MES(수신) DB 접속정보를 ITS_CONFIG_MARIA.xml 로 저장 (수신 DB 는 호출할 때마다 이 파일을 다시 읽으므로 바로 반영됨)
        public static void WriteMariaXml(string host, string port, string user, string pass, string db)
        {
            WriteXml(MariaXmlPath, host, port, user, pass, db);
        }

        // 설정 화면에서 수정한 ERP(송신, MSSQL) DB 접속정보를 ITS_CONFIG_MSSQL.xml 로 저장하고, 프로그램이 기억하는 값도 바로 바꾼다
        public static void WriteMssqlXml(string host, string port, string user, string pass, string db)
        {
            WriteXml(MssqlXmlPath, host, port, user, pass, db);
            ErpHost = host; ErpPort = port; ErpUser = user; ErpPass = pass; ErpDbName = db;
        }

        // ITS_CONFIG_*.xml 쓰기 (ITS_CONFIG.exe 와 같은 형식)
        private static void WriteXml(string path, string host, string port, string user, string pass, string db)
        {
            string[] lines = {
                "--addr: " + ItsSecurity.EncDES(host),
                "--port: " + ItsSecurity.EncDES(port),
                "--user: " + ItsSecurity.EncDES(user),
                "--password: " + ItsSecurity.EncDES(pass),
                "--dbname: " + ItsSecurity.EncDES(db)
            };
            File.WriteAllLines(path, lines, new UTF8Encoding(false));
        }

        public static void ReadMariaXml(out string host, out string port, out string user, out string pass, out string db)
        {
            ReadXml(MariaXmlPath, out host, out port, out user, out pass, out db);
        }

        // ITS_CONFIG_*.xml 읽기 ("--addr: 암호문" 형식, 값마다 ItsSecurity DES)
        public static void ReadXml(string path, out string host, out string port, out string user, out string pass, out string db)
        {
            host = ""; port = ""; user = ""; pass = ""; db = "";
            foreach (string line in File.ReadAllLines(path, Encoding.UTF8))
            {
                string t = line.Trim().TrimStart('﻿');
                if (t.StartsWith("--addr:")) host = ItsSecurity.DecDES(t.Substring(7).Trim());
                else if (t.StartsWith("--port:")) port = ItsSecurity.DecDES(t.Substring(7).Trim());
                else if (t.StartsWith("--user:")) user = ItsSecurity.DecDES(t.Substring(7).Trim());
                else if (t.StartsWith("--password:")) pass = ItsSecurity.DecDES(t.Substring(11).Trim());
                else if (t.StartsWith("--dbname:")) db = ItsSecurity.DecDES(t.Substring(9).Trim());
            }
        }

        // 설정 파일이 둘 다 있으면 설정화면 없이 시작한다
        public static bool IsConfigured()
        {
            return File.Exists(FILE) && UseErpXml && UseMariaXml;
        }

        public static void Load()
        {
            if (!File.Exists(FILE)) return;

            foreach (string line in File.ReadAllLines(FILE, Encoding.UTF8))
            {
                int point = line.IndexOf('=');
                if (!line.StartsWith("--") || point < 0) continue;

                string key = line.Substring(2, point - 2).Trim().ToLower();
                string value = line.Substring(point + 1).Trim();

                switch (key)
                {
                    case "autorun": AutoRun = value.ToUpper() == "Y"; break;
                    case "notice_on": NoticeOn = value.ToUpper() == "Y"; break;
                    case "notice_day":
                        int day;
                        if (int.TryParse(value, out day) && day >= 1 && day <= 28) NoticeDay = day;
                        break;
                    case "testout_on": TestOutOn = value.ToUpper() == "Y"; break;
                    case "testout_day":
                        int tday;
                        if (int.TryParse(value, out tday) && tday >= 1 && tday <= 28) TestOutDay = tday;
                        break;
                    case "testout_time":
                        DateTime ttime;
                        if (DateTime.TryParseExact(value, "HH:mm", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out ttime))
                        {
                            TestOutHour = ttime.Hour;
                            TestOutMinute = ttime.Minute;
                        }
                        break;
                    case "notice_time":
                        DateTime time;
                        if (DateTime.TryParseExact(value, "HH:mm", System.Globalization.CultureInfo.InvariantCulture, System.Globalization.DateTimeStyles.None, out time))
                        {
                            NoticeHour = time.Hour;
                            NoticeMinute = time.Minute;
                        }
                        break;
                }
            }

            // ERP 가 MSSQL 이고 ITS_CONFIG_MSSQL.xml 이 있으면 접속정보는 그 파일 값을 쓴다
            if (UseErpXml)
            {
                ReadXml(MssqlXmlPath, out ErpHost, out ErpPort, out ErpUser, out ErpPass, out ErpDbName);
            }
        }

        public static void Save()
        {
            StringBuilder sb = new StringBuilder();
            sb.AppendLine("--autorun=" + (AutoRun ? "Y" : "N"));
            sb.AppendLine("--notice_on=" + (NoticeOn ? "Y" : "N"));
            sb.AppendLine("--notice_day=" + NoticeDay);
            sb.AppendLine("--notice_time=" + NoticeHour.ToString("00") + ":" + NoticeMinute.ToString("00"));
            sb.AppendLine("--testout_on=" + (TestOutOn ? "Y" : "N"));
            sb.AppendLine("--testout_day=" + TestOutDay);
            sb.AppendLine("--testout_time=" + TestOutHour.ToString("00") + ":" + TestOutMinute.ToString("00"));

            File.WriteAllText(FILE, sb.ToString(), new UTF8Encoding(false));
        }

        // 설정화면 연결 테스트·DB 점검용 접속 (5초 안에 안 되면 실패)
        public static string MariaConnString(string host, string port, string user, string pass, string db)
        {
            return String.Format("server={0};port={1};uid={2};pwd={3};database={4};Connection Timeout=5", host, port, user, pass, db);
        }

        public static DbConnection CreateErpConnection(string type, string host, string port, string db, string user, string pass)
        {
            if (type == DB_ORACLE)
            {
                return new OracleConnection(String.Format("Data Source=(DESCRIPTION=(ADDRESS_LIST=(ADDRESS=(PROTOCOL=TCP)(HOST={0})(PORT={1})))(CONNECT_DATA=(SERVER=DEDICATED)(SERVICE_NAME={2})));User ID={3};Password={4};Connection Timeout=5;", host, port, db, user, pass));
            }
            if (type == DB_MARIADB || type == DB_MYSQL)
            {
                return new MySqlConnection(MariaConnString(host, port, user, pass, db));
            }
            return new SqlConnection(String.Format("Data Source={0},{1};Initial Catalog={2};User ID={3};Password={4};Connect Timeout=5;", host, port, db, user, pass));
        }

        // ERP 조회/갱신 - 설정한 DB 종류의 라이브러리로 접속한다
        public static DataSet ErpQuery(string query, out string errMsg)
        {
            // Oracle 은 문장 끝 ; 가 있으면 오류라 뺀다 (다른 DB 는 없어도 된다)
            query = query.Trim().TrimEnd(';');
            errMsg = null;

            DataSet ds;
            if (ErpDbType == DB_ORACLE)
            {
                ds = ItsOracle.Query(ErpHost, ErpPort, ErpUser, ErpPass, ErpDbName, query);
                if (ItsOracle.IsError) errMsg = ItsOracle.ErrMessage;
            }
            else if (ErpDbType == DB_MARIADB || ErpDbType == DB_MYSQL)
            {
                // ItsMaria 는 MES 호출과 같은 static 상태를 쓰므로 잠근다
                lock (MainLoop.This.DbLock)
                {
                    ds = ItsMaria.Query(query, ErpHost, ErpPort, ErpUser, ErpPass, ErpDbName, 300);
                    if (ItsMaria.IsError) errMsg = ItsMaria.ErrMessage;
                }
            }
            else
            {
                ds = ItsMssql.Query(ErpHost, ErpPort, ErpUser, ErpPass, ErpDbName, query);
                if (ItsMssql.IsError) errMsg = ItsMssql.ErrMessage;
            }

            if (ds.Tables.Count == 0) ds.Tables.Add(new DataTable());
            return ds;
        }
    }
}
