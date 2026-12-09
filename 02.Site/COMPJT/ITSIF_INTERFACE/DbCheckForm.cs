using System;
using System.Collections.Generic;
using System.Data;
using System.Data.Common;
using System.Drawing;
using System.Windows.Forms;
using MySql.Data.MySqlClient;

namespace ITSIF_INTERFACE
{
    // DB 점검 - 수신 DB(MES)와 송신 DB(ERP)에 수집에 필요한 것이 다 있는지 조회만 해서 확인한다
    public partial class DbCheckForm : Form
    {
        // 점검 대상 접속정보 (설정화면에 입력된 값)
        public string MesHost, MesPort, MesDb, MesUser, MesPass;
        public string ErpType, ErpHost, ErpPort, ErpDb, ErpUser, ErpPass;

        private const int OK = 0;
        private const int WARN = 1;
        private const int ERR = 2;
        private static readonly string[] LEVEL_NAMES = { "정상", "경고", "오류" };
        private static readonly Color[] LEVEL_COLORS = { Color.FromArgb(22, 163, 74), Color.FromArgb(217, 119, 6), Color.FromArgb(220, 38, 38) };

        // 수집에 필요한 수신 DB 객체 (SETUP 스크립트 기준)
        private static readonly string[] MES_TABLES = { "IFSTD", "IF_ERR_LOG", "COMDEBUG" };
        private static readonly string[] MES_FUNCTIONS = { "GETPARAM", "GETTIME", "GETDATE", "GETDATETIME", "ADDDATE_MONTH" };
        private static readonly string[] MES_PROCEDURES = { "COMCALLC", "COMSPLIT", "COMDEBUG", "COMERR", "IF_INTERFACE" };
        private static readonly string[] RECEIVE_COLUMNS = { "IFNAME", "CYCLE", "LASTTIME", "IFGB", "PROCNAME" };
        private static readonly string[] LIST_COLUMNS = { "IFNAME", "IFTYPE", "CYCLE" };
        private static readonly string[] CYCLES = { "수시", "1분", "5분", "10분", "60분", "하루" };

        private class CheckResult
        {
            public string Group;
            public string Item;
            public string Target;
            public int Level;
            public string Message;
        }

        private List<CheckResult> results = new List<CheckResult>();

        public DbCheckForm()
        {
            InitializeComponent();

            MainForm.SetGridStyle(dgvResult);
            dgvResult.AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill;
            dgvResult.DefaultCellStyle.WrapMode = DataGridViewTriState.True;
            dgvResult.AutoSizeRowsMode = DataGridViewAutoSizeRowsMode.AllCells;
        }

        private void DbCheckForm_Shown(object sender, EventArgs e)
        {
            RunCheck();
        }

        private void btnRecheck_Click(object sender, EventArgs e)
        {
            RunCheck();
        }

        private void chkProblemOnly_CheckedChanged(object sender, EventArgs e)
        {
            ShowResults();
        }

        private void RunCheck()
        {
            results.Clear();
            lblSummary.Text = "점검 중...";
            lblSummary.Refresh();
            this.Cursor = Cursors.WaitCursor;

            try
            {
                List<DataRow> ifList;
                Dictionary<string, List<string>> procParams;
                CheckMes(out ifList, out procParams);
                CheckErp(ifList, procParams);
            }
            finally
            {
                this.Cursor = Cursors.Default;
            }

            ShowResults();
        }

        private void Add(string group, string item, string target, int level, string message)
        {
            CheckResult r = new CheckResult();
            r.Group = group;
            r.Item = item;
            r.Target = target;
            r.Level = level;
            r.Message = message;
            results.Add(r);
        }

        // ****************************************************************************
        // 수신 DB (MES 인터페이스 DB)
        // ****************************************************************************
        private void CheckMes(out List<DataRow> ifList, out Dictionary<string, List<string>> procParams)
        {
            ifList = null;
            procParams = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
            string target = MesHost + ":" + MesPort + " / " + MesDb;

            using (MySqlConnection conn = new MySqlConnection(IfConfig.MariaConnString(MesHost, MesPort, MesUser, MesPass, MesDb)))
            {
                try
                {
                    conn.Open();
                    Add("수신", "연결", target, OK, "접속 성공 (버전 " + conn.ServerVersion + ")");
                }
                catch (Exception ex)
                {
                    Add("수신", "연결", target, ERR, "접속 실패 — 주소/포트/DB명/계정을 확인하세요. " + ex.Message);
                    return;
                }

                // 테이블
                HashSet<string> tables = ToSet(Query(conn, "SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_SCHEMA = DATABASE()"), "TABLE_NAME");
                foreach (string table in MES_TABLES)
                {
                    if (tables.Contains(table)) Add("수신", "테이블", table, OK, "있음");
                    else Add("수신", "테이블", table, ERR, "없음 — SETUP\\01_TABLES.sql 을 실행하세요.");
                }

                // 함수·프로시저
                DataTable routines = Query(conn, "SELECT ROUTINE_NAME, ROUTINE_TYPE FROM INFORMATION_SCHEMA.ROUTINES WHERE ROUTINE_SCHEMA = DATABASE()");
                HashSet<string> functions = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                HashSet<string> procedures = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                foreach (DataRow row in routines.Rows)
                {
                    if (row["ROUTINE_TYPE"].ToString() == "FUNCTION") functions.Add(row["ROUTINE_NAME"].ToString());
                    else procedures.Add(row["ROUTINE_NAME"].ToString());
                }

                CheckNames("공통 함수", MES_FUNCTIONS, functions, "SETUP\\02_FUNCTIONS.sql");
                CheckNames("공통 프로시저", MES_PROCEDURES, procedures, "SETUP\\03_COMMON_PROCEDURES.sql");

                // 수신 프로시저 파라미터 (송신 컬럼과 대조용)
                DataTable parameters = Query(conn, "SELECT SPECIFIC_NAME, PARAMETER_NAME FROM INFORMATION_SCHEMA.PARAMETERS "
                    + "WHERE SPECIFIC_SCHEMA = DATABASE() AND PARAMETER_MODE IS NOT NULL ORDER BY SPECIFIC_NAME, ORDINAL_POSITION");
                foreach (DataRow row in parameters.Rows)
                {
                    string proc = row["SPECIFIC_NAME"].ToString();
                    if (!procParams.ContainsKey(proc)) procParams[proc] = new List<string>();
                    procParams[proc].Add(row["PARAMETER_NAME"].ToString());
                }

                // IF_INTERFACE 결과 컬럼 - 프로그램과 같은 방식(COMCALLC)으로 호출
                if (procedures.Contains("COMCALLC") && procedures.Contains("IF_INTERFACE") && functions.Contains("GETPARAM"))
                {
                    CheckCallColumns(conn, "RECEIVE", RECEIVE_COLUMNS);
                    CheckCallColumns(conn, "LIST", LIST_COLUMNS);
                }

                if (!tables.Contains("IFSTD")) return;

                // 수집 대상 IF (RECEIVE 와 같은 조건)
                DataTable ifTable = Query(conn, "SELECT IFNAME, IFGB, CYCLE, LASTTIME, PROCNAME FROM IFSTD WHERE IFTYPE = 'READ' AND USEYN = 'Y' ORDER BY IFNAME");
                ifList = new List<DataRow>();
                foreach (DataRow row in ifTable.Rows) ifList.Add(row);

                if (ifList.Count == 0) Add("수신", "수집 대상 IF", "IFSTD", WARN, "IFTYPE='READ', USEYN='Y' 인 IF 가 없습니다 — SETUP\\05_IFSTD_DATA.sql 또는 직접 등록하세요.");
                else Add("수신", "수집 대상 IF", "IFSTD", OK, ifList.Count + "건");

                foreach (DataRow row in ifList)
                {
                    string proc = row["PROCNAME"].ToString();
                    string cycle = row["CYCLE"].ToString();
                    string last = row["LASTTIME"].ToString();
                    List<string> errs = new List<string>();
                    List<string> warns = new List<string>();

                    if (proc == "") errs.Add("PROCNAME 이 비어 있음");
                    else if (!procedures.Contains(proc)) errs.Add("프로시저 " + proc + " 가 DB 에 없음 — 프로시저를 만들거나 IFSTD.PROCNAME 을 고치세요");

                    if (Array.IndexOf(CYCLES, cycle) < 0) errs.Add("주기 '" + cycle + "' 는 쓸 수 없음 — 수시/1분/5분/10분/60분/하루 중 하나");

                    DateTime lastTime;
                    if (!DateTime.TryParse(last, out lastTime)) errs.Add("LASTTIME '" + last + "' 가 날짜가 아님 — '2000-01-01 00:00:00' 처럼 넣으세요");

                    if (row["IFGB"].ToString() != "ERP") warns.Add("IFGB 가 '" + row["IFGB"] + "' 라 수집하지 않음 (ERP 만 수집)");

                    int level = errs.Count > 0 ? ERR : (warns.Count > 0 ? WARN : OK);
                    errs.AddRange(warns);
                    Add("수신", "IF 등록", row["IFNAME"].ToString(), level, level == OK ? "프로시저 " + proc + " · 주기 " + cycle : String.Join(" / ", errs.ToArray()));
                }
            }
        }

        // 필요한 이름이 다 있는지 한 줄로 보여준다
        private void CheckNames(string item, string[] names, HashSet<string> exists, string script)
        {
            List<string> missing = new List<string>();
            foreach (string name in names)
            {
                if (!exists.Contains(name)) missing.Add(name);
            }

            if (missing.Count == 0) Add("수신", item, String.Join(", ", names), OK, "모두 있음");
            else Add("수신", item, String.Join(", ", names), ERR, "없음: " + String.Join(", ", missing.ToArray()) + " — " + script + " 를 실행하세요.");
        }

        // IF_INTERFACE 를 COMCALLC 로 불러 결과 컬럼을 확인한다 (RECEIVE, LIST 모두 SELECT 만 한다)
        private void CheckCallColumns(MySqlConnection conn, string callType, string[] required)
        {
            string target = "IF_INTERFACE " + callType;
            try
            {
                DataTable dt = Query(conn, "CALL COMCALLC('IF_INTERFACE', '" + callType + "', 'Y', '┃')");
                if (dt.Columns.Contains("RTNCODE"))
                {
                    Add("수신", "결과 컬럼", target, ERR, "호출 오류: " + (dt.Rows.Count > 0 ? dt.Rows[0]["ERRMSG"].ToString() : ""));
                    return;
                }

                List<string> missing = new List<string>();
                foreach (string col in required)
                {
                    if (!dt.Columns.Contains(col)) missing.Add(col);
                }

                if (missing.Count > 0)
                {
                    Add("수신", "결과 컬럼", target, ERR, "컬럼 없음: " + String.Join(", ", missing.ToArray()) + " — 프로그램이 이 이름으로 읽습니다.");
                }
                else if (callType == "RECEIVE" && !dt.Columns.Contains("IFDESC"))
                {
                    Add("수신", "결과 컬럼", target, WARN, "IFDESC 가 없어 수집 현황의 '설명' 이 빈칸입니다 — SETUP\\PATCH_20261027_IF_INTERFACE_RECEIVE_IFDESC.sql");
                }
                else if (callType == "LIST" && dt.Columns.Contains("IFDESC"))
                {
                    Add("수신", "결과 컬럼", target, ERR, "LIST 에 IFDESC 가 있으면 화면이 컬럼을 중복으로 만들어 목록이 안 뜹니다 — LIST 에서 IFDESC 를 빼세요 (설명은 RECEIVE 로 받음).");
                }
                else
                {
                    Add("수신", "결과 컬럼", target, OK, String.Join(", ", ColumnNames(dt)));
                }
            }
            catch (Exception ex)
            {
                Add("수신", "결과 컬럼", target, ERR, "호출 실패: " + ex.Message);
            }
        }

        // ****************************************************************************
        // 송신 DB (ERP 인터페이스 DB)
        // ****************************************************************************
        private void CheckErp(List<DataRow> ifList, Dictionary<string, List<string>> procParams)
        {
            string target = ErpType + " " + ErpHost + ":" + ErpPort + " / " + ErpDb;

            if (ErpHost == "")
            {
                Add("송신", "연결", "-", ERR, "송신 DB 주소가 없습니다 — 설정에서 입력하세요.");
                return;
            }

            using (DbConnection conn = IfConfig.CreateErpConnection(ErpType, ErpHost, ErpPort, ErpDb, ErpUser, ErpPass))
            {
                try
                {
                    conn.Open();
                    Add("송신", "연결", target, OK, "접속 성공 (버전 " + conn.ServerVersion + ")");
                }
                catch (Exception ex)
                {
                    Add("송신", "연결", target, ERR, "접속 실패 — 종류/주소/포트/DB명/계정을 확인하세요. " + ex.Message);
                    return;
                }

                if (ifList == null) return;

                // 송신 DB 의 테이블별 컬럼 (순서대로)
                string sql;
                if (ErpType == IfConfig.DB_ORACLE) sql = "SELECT TABLE_NAME, COLUMN_NAME FROM USER_TAB_COLUMNS ORDER BY TABLE_NAME, COLUMN_ID";
                else if (ErpType == IfConfig.DB_MSSQL) sql = "SELECT TABLE_NAME, COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS ORDER BY TABLE_NAME, ORDINAL_POSITION";
                else sql = "SELECT TABLE_NAME, COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA = DATABASE() ORDER BY TABLE_NAME, ORDINAL_POSITION";

                Dictionary<string, List<string>> erpColumns = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
                try
                {
                    foreach (DataRow row in Query(conn, sql).Rows)
                    {
                        string table = row["TABLE_NAME"].ToString();
                        if (!erpColumns.ContainsKey(table)) erpColumns[table] = new List<string>();
                        erpColumns[table].Add(row["COLUMN_NAME"].ToString().ToUpper());
                    }
                }
                catch (Exception ex)
                {
                    Add("송신", "컬럼 조회", target, ERR, "테이블 정보를 읽지 못했습니다 — 계정 권한을 확인하세요. " + ex.Message);
                    return;
                }

                foreach (DataRow row in ifList)
                {
                    if (row["IFGB"].ToString() != "ERP") continue;

                    string name = row["IFNAME"].ToString();
                    string proc = row["PROCNAME"].ToString();

                    List<string> cols;
                    if (!erpColumns.TryGetValue(name, out cols))
                    {
                        Add("송신", "IF 테이블", name, ERR, "송신 DB 에 테이블이 없습니다.");
                        continue;
                    }

                    List<string> errs = new List<string>();
                    if (cols[0] != "IF_KEY") errs.Add("첫 컬럼이 " + cols[0] + " — 프로그램은 첫 컬럼을 IF_KEY 로 써서 갱신합니다");
                    if (!cols.Contains("IF_KEY")) errs.Add("IF_KEY 컬럼 없음");
                    if (!cols.Contains("IF_YN")) errs.Add("IF_YN 컬럼 없음");
                    if (!cols.Contains("IF_READTIME")) errs.Add("IF_READTIME 컬럼 없음");

                    // 수신 프로시저 파라미터($컬럼_LIST) 중 송신 컬럼에 없는 것 - 빈값이 들어간다
                    List<string> unmatched = new List<string>();
                    int matched = 0;
                    List<string> parameters;
                    if (procParams.TryGetValue(proc, out parameters))
                    {
                        foreach (string param in parameters)
                        {
                            string column = param.TrimStart('$').ToUpper();
                            if (!column.EndsWith("_LIST")) continue;
                            column = column.Substring(0, column.Length - 5);

                            if (cols.Contains(column)) matched++;
                            else unmatched.Add(param);
                        }
                    }

                    if (errs.Count > 0)
                    {
                        if (unmatched.Count > 0) errs.Add("송신 컬럼에 없는 파라미터(빈값 전달): " + String.Join(", ", unmatched.ToArray()));
                        Add("송신", "IF 테이블", name, ERR, String.Join(" / ", errs.ToArray()));
                    }
                    else if (unmatched.Count > 0)
                    {
                        Add("송신", "IF 테이블", name, WARN, "송신 컬럼에 없는 파라미터(빈값 전달): " + String.Join(", ", unmatched.ToArray()) + " — 컬럼명이 다르면 프로시저 파라미터명을 맞추세요");
                    }
                    else
                    {
                        Add("송신", "IF 테이블", name, OK, "컬럼 " + cols.Count + "개" + (parameters != null ? " · 파라미터 " + matched + "개 일치" : " · 수신 프로시저가 없어 파라미터 대조는 생략"));
                    }
                }
            }
        }

        // ****************************************************************************
        // 결과 표시
        // ****************************************************************************
        private void ShowResults()
        {
            int[] counts = new int[3];
            foreach (CheckResult r in results) counts[r.Level]++;

            lblSummary.Text = "오류 " + counts[ERR] + "   ·   경고 " + counts[WARN] + "   ·   정상 " + counts[OK]
                + "        (" + DateTime.Now.ToString("HH:mm:ss") + " 점검)";
            lblSummary.ForeColor = LEVEL_COLORS[counts[ERR] > 0 ? ERR : (counts[WARN] > 0 ? WARN : OK)];

            dgvResult.Rows.Clear();
            foreach (CheckResult r in results)
            {
                if (chkProblemOnly.Checked && r.Level == OK) continue;

                int index = dgvResult.Rows.Add(r.Group, r.Item, r.Target, LEVEL_NAMES[r.Level], r.Message);
                DataGridViewCell cell = dgvResult.Rows[index].Cells["CHK_RESULT"];
                cell.Style.ForeColor = LEVEL_COLORS[r.Level];
                cell.Style.SelectionForeColor = LEVEL_COLORS[r.Level];
                cell.Style.Font = new Font(dgvResult.Font, FontStyle.Bold);
            }
            dgvResult.ClearSelection();
        }

        // ****************************************************************************
        // 공통
        // ****************************************************************************
        private static DataTable Query(DbConnection conn, string sql)
        {
            using (DbCommand cmd = conn.CreateCommand())
            {
                cmd.CommandText = sql;
                cmd.CommandTimeout = 30;
                using (DbDataReader reader = cmd.ExecuteReader())
                {
                    DataTable dt = new DataTable();
                    dt.Load(reader);
                    return dt;
                }
            }
        }

        private static HashSet<string> ToSet(DataTable dt, string column)
        {
            HashSet<string> set = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
            foreach (DataRow row in dt.Rows) set.Add(row[column].ToString());
            return set;
        }

        private static string[] ColumnNames(DataTable dt)
        {
            string[] names = new string[dt.Columns.Count];
            for (int i = 0; i < dt.Columns.Count; i++) names[i] = dt.Columns[i].ColumnName;
            return names;
        }
    }
}
