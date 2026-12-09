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
    // 프로그램 설정 - IfConfig.txt (ERP 접속정보, DB 종류, 자동실행)
    // MES 접속정보는 ItsMaria 가 직접 읽는 MariaConfig.txt 에 둔다
    public static class IfConfig
    {
        public const string FILE = "IfConfig.txt";
        public const string MARIA_FILE = "MariaConfig.txt";

        // DB 종류
        public const string DB_MARIADB = "MARIADB";
        public const string DB_MYSQL = "MYSQL";
        public const string DB_MSSQL = "MSSQL";
        public const string DB_ORACLE = "ORACLE";

        public static string MesDbType = DB_MARIADB;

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

        // 설정 파일이 둘 다 있으면 설정화면 없이 시작한다
        public static bool IsConfigured()
        {
            return File.Exists(FILE) && File.Exists(MARIA_FILE);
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
                    case "mes_dbtype": MesDbType = value.ToUpper(); break;
                    case "erp_dbtype": ErpDbType = value.ToUpper(); break;
                    case "erp_host": ErpHost = value; break;
                    case "erp_port": ErpPort = value; break;
                    case "erp_dbname": ErpDbName = value; break;
                    case "erp_user": ErpUser = value; break;
                    case "erp_password": ErpPass = value; break;
                    case "autorun": AutoRun = value.ToUpper() == "Y"; break;
                    case "notice_on": NoticeOn = value.ToUpper() == "Y"; break;
                    case "notice_day":
                        int day;
                        if (int.TryParse(value, out day) && day >= 1 && day <= 28) NoticeDay = day;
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
        }

        public static void Save()
        {
            StringBuilder sb = new StringBuilder();
            sb.AppendLine("--mes_dbtype=" + MesDbType);
            sb.AppendLine("--erp_dbtype=" + ErpDbType);
            sb.AppendLine("--erp_host=" + ErpHost);
            sb.AppendLine("--erp_port=" + ErpPort);
            sb.AppendLine("--erp_dbname=" + ErpDbName);
            sb.AppendLine("--erp_user=" + ErpUser);
            sb.AppendLine("--erp_password=" + ErpPass);
            sb.AppendLine("--autorun=" + (AutoRun ? "Y" : "N"));
            sb.AppendLine("--notice_on=" + (NoticeOn ? "Y" : "N"));
            sb.AppendLine("--notice_day=" + NoticeDay);
            sb.AppendLine("--notice_time=" + NoticeHour.ToString("00") + ":" + NoticeMinute.ToString("00"));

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
