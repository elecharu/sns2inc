using System;
using System.Collections.Generic;
using System.Data;
using System.Data.OleDb;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Windows;
using System.Windows.Threading;
using ITSLIB;

namespace AUTOTEST
{
    /// <summary>
    /// 자동검사기 측정결과 저장 (2026-12-08 신정수)
    /// 검사기 PC 의 결과 DB(mdb{yyyyMMdd}({라인}).accdb, measure 테이블)를 1분마다 읽어 MES TQMAUTOTEST 에 넣는다
    /// 어디까지 옮겼는지는 DB(파일별 마지막 원본 ID)로 판단하므로, 껐다 켜도 이어서 옮긴다
    /// </summary>
    public partial class R01 : ItsPageTml
    {
        ItsModelPanel MODEL_S1 = new ItsModelPanel(); //라인·결과파일 폴더
        ItsModelPanel MODEL_B1 = new ItsModelPanel(); //상태
        ItsModelGrid MODEL_G1 = new ItsModelGrid();   //처리 기록

        private const string CONFIG_FILE = "ConfigAutotest.config";   // exe 폴더, 줄마다 이름=값
        private const int BATCH_ROWS = 100;    // 프로시저 한 번에 넘기는 줄 수
        private const int RECENT_DAYS = 10;    // 최근 며칠 안에 바뀐 파일만 확인

        private DispatcherTimer _timer;
        private bool _busy = false;
        private int _saveTotal = 0;
        private DataTable _log = new DataTable();

        // 시작할 때 정한 라인·폴더 (작동 중에 콤보를 바꿔도 [시작]을 다시 누르기 전에는 이 값으로 옮긴다)
        private string _linecd = "";
        private string _prccd = "";
        private string _eqmcd = "";
        private string _folder = "";

        public R01()
        {
            InitializeComponent();

            MODEL_S1.Binding(PANEL_S1);
            MODEL_S1.FieldType("FOLDER", ItsEnums.FieldTypes.String);
            MODEL_S1.InitData();
            MODEL_S1.EventValueChanged += MODEL_S1_EventValueChanged;

            MODEL_B1.Binding(PANEL_B1);
            MODEL_B1.InitData();

            MODEL_G1.Binding(GRID_G1);

            _log.Columns.Add("LOGTIME");
            _log.Columns.Add("FILENM");
            _log.Columns.Add("SAVECNT");
            _log.Columns.Add("SKIPCNT");
            _log.Columns.Add("MSG");

            _timer = new DispatcherTimer();
            _timer.Interval = TimeSpan.FromMinutes(1);
            _timer.Tick += (s, e) => RunTransfer();
        }
        /***************************************************************************************************************************************************************/
        private void MODEL_S1_EventValueChanged(string fieldName)
        {
            if (fieldName == "LINECD")
            {
                MODEL_S1.SetRef01("PRCCD", MODEL_S1.GetText("LINECD"));
                MODEL_S1.SetRef01("EQMCD", MODEL_S1.GetText("LINECD"));
            }
            else if (fieldName == "PRCCD")
            {
                MODEL_S1.SetRef02("EQMCD", MODEL_S1.GetText("PRCCD"));
            }
        }
        /***************************************************************************************************************************************************************/
        public override void EventPageLoaded()
        {
            base.EventPageLoaded();

            MODEL_B1.SetValue("STATUS", "중지");
            MODEL_B1.SetValue("SAVETOTAL", "0");

            // 저장해 둔 설정을 넣고, 다 있으면 바로 시작 (PC 를 켜면 알아서 옮기도록)
            Dictionary<string, string> config = new Dictionary<string, string>();
            if (File.Exists(CONFIG_FILE))
            {
                foreach (string line in File.ReadAllLines(CONFIG_FILE, Encoding.UTF8))
                {
                    int point = line.IndexOf('=');
                    if (point > 0)
                    {
                        config[line.Substring(0, point).Trim()] = line.Substring(point + 1).Trim();
                    }
                }
            }

            string linecd = config.ContainsKey("LINECD") ? config["LINECD"] : "";
            string prccd = config.ContainsKey("PRCCD") ? config["PRCCD"] : "";
            string eqmcd = config.ContainsKey("EQMCD") ? config["EQMCD"] : "";
            string folder = config.ContainsKey("FOLDER") ? config["FOLDER"] : "";

            // 위 콤보부터 넣어야 아래 콤보 목록이 걸러진다
            MODEL_S1.SetValue("LINECD", linecd);
            MODEL_S1.SetRef01("PRCCD", linecd);
            MODEL_S1.SetRef01("EQMCD", linecd);
            MODEL_S1.SetValue("PRCCD", prccd);
            MODEL_S1.SetRef02("EQMCD", prccd);
            MODEL_S1.SetValue("EQMCD", eqmcd);
            MODEL_S1.SetValue("FOLDER", folder);

            if (linecd != "" && prccd != "" && eqmcd != "" && folder != "")
            {
                EventCommand("START");
            }
        }
        /***************************************************************************************************************************************************************/
        public override void EventCommand(string commandName)
        {
            base.EventCommand(commandName);

            if (commandName == "SELECT_FOLDER")
            {
                System.Windows.Forms.FolderBrowserDialog dialog = new System.Windows.Forms.FolderBrowserDialog();
                dialog.Description = "자동검사기 결과파일(.accdb)이 저장되는 폴더를 고르세요.";
                dialog.SelectedPath = MODEL_S1.GetText("FOLDER");
                if (dialog.ShowDialog() == System.Windows.Forms.DialogResult.OK)
                {
                    MODEL_S1.SetValue("FOLDER", dialog.SelectedPath);
                }
            }
            else if (commandName == "START")
            {
                // 설정을 저장하고 시작 (다음에 켤 때 이 설정으로 바로 시작)
                if (MODEL_S1.GetText("LINECD") == "" || MODEL_S1.GetText("PRCCD") == "" || MODEL_S1.GetText("EQMCD") == "")
                {
                    ShowMessageBox("", "작업장·공정·라인을 선택하세요.");
                    return;
                }
                if (MODEL_S1.GetText("FOLDER") == "" || !Directory.Exists(MODEL_S1.GetText("FOLDER")))
                {
                    ShowMessageBox("", "결과파일 폴더를 선택하세요.");
                    return;
                }

                _linecd = MODEL_S1.GetText("LINECD");
                _prccd = MODEL_S1.GetText("PRCCD");
                _eqmcd = MODEL_S1.GetText("EQMCD");
                _folder = MODEL_S1.GetText("FOLDER");

                File.WriteAllLines(CONFIG_FILE, new string[] {
                    "LINECD=" + _linecd,
                    "PRCCD=" + _prccd,
                    "EQMCD=" + _eqmcd,
                    "FOLDER=" + _folder }, Encoding.UTF8);

                _timer.Start();
                MODEL_B1.SetValue("STATUS", "작동 중 (1분마다)");
                AddLog("", "", "", "시작 - 라인 " + _eqmcd + ", 폴더 " + _folder);
                RunTransfer();
            }
            else if (commandName == "STOP")
            {
                _timer.Stop();
                MODEL_B1.SetValue("STATUS", "중지");
                AddLog("", "", "", "중지");
            }
            else if (commandName == "RUN_NOW")
            {
                if (!_timer.IsEnabled)
                {
                    ShowMessageBox("", "[시작]을 먼저 누르세요.");
                    return;
                }
                RunTransfer();
            }
        }
        /***************************************************************************************************************************************************************/
        // 결과파일에서 새 검사 건을 읽어 DB 에 저장 (1분마다·시작할 때·[지금 옮기기])
        // 오류는 창을 띄우지 않고 처리 기록에만 남긴다 (사람이 없을 때도 계속 돌아야 하므로). 다음 차례에 같은 줄부터 다시 시도한다
        private void RunTransfer()
        {
            if (_busy) return;
            _busy = true;

            try
            {
                MODEL_B1.SetValue("LASTTIME", DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss"));

                if (!Directory.Exists(_folder))
                {
                    AddLog("", "", "", "결과파일 폴더가 없습니다: " + _folder);
                    return;
                }

                // 1. 파일별 마지막으로 옮긴 원본 ID
                ItsMaria.Set("AUTOTEST_R01", "LIST_LAST");
                ItsMaria.AddOne("EQMCD", _eqmcd);
                DataSet ds = ItsMaria.Call();
                if (ItsMaria.IsError)
                {
                    AddLog("", "", "", "DB 오류: " + ItsMaria.ErrMessage);
                    return;
                }

                Dictionary<string, long> lastKeys = new Dictionary<string, long>(StringComparer.OrdinalIgnoreCase);
                foreach (DataRow row in ds.Tables[0].Rows)
                {
                    long lastKey = 0;
                    long.TryParse(row["LASTKEY"].ToString(), out lastKey);
                    lastKeys[row["FILENM"].ToString()] = lastKey;
                }

                // 2. 최근에 바뀐 결과파일마다 그 다음 줄부터 읽어 저장
                DirectoryInfo dir = new DirectoryInfo(_folder);
                List<FileInfo> files = dir.GetFiles("*.accdb").Concat(dir.GetFiles("*.mdb"))
                                          .Where(f => f.LastWriteTime >= DateTime.Now.AddDays(-RECENT_DAYS))
                                          .OrderBy(f => f.Name)
                                          .ToList();

                foreach (FileInfo file in files)
                {
                    // 키에 쓰는 파일일자 = 파일 이름의 yyyyMMdd (예: mdb20261208(T1).accdb)
                    string fileDate = Regex.Match(file.Name, @"20\d{6}").Value;
                    if (fileDate == "")
                    {
                        AddLog(file.Name, "", "", "파일 이름에 날짜(yyyyMMdd)가 없어 건너뜁니다.");
                        continue;
                    }

                    long lastKey = lastKeys.ContainsKey(file.Name) ? lastKeys[file.Name] : 0;

                    // 검사기 프로그램이 쓰고 있는 파일이라 다른 프로그램을 막지 않게 열고, 읽기만 한다
                    DataTable dt = new DataTable();
                    try
                    {
                        string connString = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + file.FullName + ";Mode=Share Deny None;";
                        using (OleDbDataAdapter adapter = new OleDbDataAdapter("SELECT * FROM measure WHERE ID > " + lastKey + " ORDER BY ID", connString))
                        {
                            adapter.Fill(dt);
                        }
                    }
                    catch (Exception ex)
                    {
                        string msg = ex.Message;
                        if (msg.Contains("등록되어 있지 않습니다") || msg.Contains("not registered"))
                        {
                            msg = "Access 드라이버(ACE)가 없습니다. 32비트 Microsoft Access Database Engine 을 설치하세요. (" + ex.Message + ")";
                        }
                        AddLog(file.Name, "", "", "파일을 읽지 못했습니다: " + msg);
                        continue;
                    }

                    if (dt.Rows.Count == 0) continue;

                    // 3. BATCH_ROWS 줄씩 나눠 저장 (오류가 나면 이 파일은 여기서 멈추고 다음 차례에 이어서)
                    int saveCnt = 0;
                    int skipCnt = 0;
                    for (int start = 0; start < dt.Rows.Count; start += BATCH_ROWS)
                    {
                        ItsMaria.Set("AUTOTEST_R01", "SAVE");
                        ItsMaria.AddOne("LINECD", _linecd);
                        ItsMaria.AddOne("PRCCD", _prccd);
                        ItsMaria.AddOne("EQMCD", _eqmcd);
                        ItsMaria.AddOne("FILENM", file.Name);
                        ItsMaria.AddOne("FILEDATE", fileDate);

                        for (int i = start; i < dt.Rows.Count && i < start + BATCH_ROWS; i++)
                        {
                            DataRow row = dt.Rows[i];
                            ItsMaria.AddList("SRCKEY_LIST", GetCell(row, "ID"));
                            ItsMaria.AddList("DATENOW_LIST", GetCell(row, "datenow"));
                            ItsMaria.AddList("SERIAL_CODE_LIST", GetCell(row, "serial_code"));
                            ItsMaria.AddList("WORKER_LIST", GetCell(row, "worker"));
                            for (int cp = 1; cp <= 32; cp++)
                            {
                                string col = "cp" + cp.ToString("00");
                                ItsMaria.AddList(col.ToUpper() + "_LIST", GetCell(row, col));
                                ItsMaria.AddList(col.ToUpper() + "_N_LIST", GetCell(row, col + "_n"));
                            }
                            ItsMaria.AddList("TOTAL_NG_LIST", GetCell(row, "total_ng"));
                            ItsMaria.AddList("CHECK_M_LIST", GetCell(row, "check_m"));
                            ItsMaria.AddList("MD_NUM_LIST", GetCell(row, "md_num"));
                            ItsMaria.AddList("MD_TYPE_LIST", GetCell(row, "md_type"));
                        }

                        DataSet dsSave = ItsMaria.Call();
                        if (ItsMaria.IsError)
                        {
                            AddLog(file.Name, saveCnt.ToString(), skipCnt.ToString(), "DB 저장 오류: " + ItsMaria.ErrMessage);
                            break;
                        }

                        saveCnt += ItsString.ParseInt(dsSave.Tables[0].Rows[0]["SAVECNT"]);
                        skipCnt += ItsString.ParseInt(dsSave.Tables[0].Rows[0]["SKIPCNT"]);

                        if (start + BATCH_ROWS >= dt.Rows.Count)
                        {
                            AddLog(file.Name, saveCnt.ToString(), skipCnt.ToString(), "저장 (원본 ID " + GetCell(dt.Rows[0], "ID") + " ~ " + GetCell(dt.Rows[dt.Rows.Count - 1], "ID") + ")");
                        }
                    }

                    _saveTotal += saveCnt;
                    MODEL_B1.SetValue("SAVETOTAL", _saveTotal.ToString());
                }
            }
            catch (Exception ex)
            {
                AddLog("", "", "", "오류: " + ex.Message);
            }
            finally
            {
                _busy = false;
            }
        }
        /***************************************************************************************************************************************************************/
        // 결과파일 칸 값 → 프로시저에 넘길 글자 (목록 구분 글자는 지우고, 메시지 끝의 줄바꿈 등 앞뒤 공백 제거)
        private string GetCell(DataRow row, string columnName)
        {
            if (!row.Table.Columns.Contains(columnName) || row[columnName] == DBNull.Value) return "";

            object value = row[columnName];
            string text = (value is DateTime) ? ((DateTime)value).ToString("yyyy-MM-dd HH:mm:ss") : value.ToString();
            return text.Replace("»", "").Replace("┃", "").Trim();
        }

        // 처리 기록 (위가 최신, 300건까지)
        private void AddLog(string fileName, string saveCnt, string skipCnt, string msg)
        {
            DataRow row = _log.NewRow();
            row["LOGTIME"] = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");
            row["FILENM"] = fileName;
            row["SAVECNT"] = saveCnt;
            row["SKIPCNT"] = skipCnt;
            row["MSG"] = msg;
            _log.Rows.InsertAt(row, 0);

            while (_log.Rows.Count > 300)
            {
                _log.Rows.RemoveAt(_log.Rows.Count - 1);
            }

            MODEL_G1.SetData(_log.Copy());
        }
    }
}
