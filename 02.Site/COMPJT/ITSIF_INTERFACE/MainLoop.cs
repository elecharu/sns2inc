using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading;

namespace ITSIF_INTERFACE
{
    public class MainLoop
    {
        static MainLoop _this = new MainLoop();

        public static MainLoop This
        {
            get { return _this; }
        }

        // ERP 인터페이스 DB 접속정보·종류는 설정화면에서 저장한 Config.txt 를 쓴다 (Config.ErpQuery)

        // 루프 대기시간(ms)
        private const int LOOP_SLEEP = 1000;

        // IF_ERR_LOG 확인 주기(초)
        private const int ERRLOG_CYCLE = 30;

        // ItsMaria 는 static 공유 상태라 화면과 루프가 동시에 Set~Call 하지 않도록 잠근다
        public readonly object DbLock = new object();

        // 화면 처리이력 표시용 (구분, IF명, 내용)
        public event Action<string, string, string> LogAdded;

        // IF_ERR_LOG 확인 결과 (전체건수, 신규건수, 신규행)
        public event Action<int, int, DataTable> ErrLogChecked;

        private DateTime _lastErrLogCheck = DateTime.MinValue;
        private int _errLogCount = -1;

        // IF별 수집 상태 (IF명, 상태, 처리건수, 오류건수)
        public event Action<string, string, int, int> IFStatusChanged;

        // IF별 설명 (IF명, IFSTD.IFDESC) - RECEIVE 결과에 IFDESC 가 있을 때만
        public event Action<string, string> IFDescChanged;

        // 화면에 알린 설명 - 바뀐 것만 다시 알린다
        private Dictionary<string, string> _ifDesc = new Dictionary<string, string>();

        // IF별 마지막 확인시각 - 새 데이터가 없으면 IFSTD.LASTTIME 이 안 바뀌므로 주기는 여기서 지킨다
        private Dictionary<string, DateTime> _lastRunTime = new Dictionary<string, DateTime>();

        private bool _erpConfigWarned = false;

        private string _currentIF = "";
        private string _currentStatus = "";

        public string CurrentIF
        {
            get { return _currentIF; }
        }

        public string CurrentStatus
        {
            get { return _currentStatus; }
        }

        private bool _iftaskFlag = false;

        public bool IFTaskFlag
        {
            get { return _iftaskFlag; }
            set { _iftaskFlag = value; }
        }

        private DateTime _lastCheckTime = DateTime.MinValue;

        public DateTime LastCheckTime
        {
            get { return _lastCheckTime; }
        }

        public void IFTask()
        {
            while (true)
            {
                // 회차별로 예외를 잡아 한 번의 오류로 루프가 멈추지 않게 한다
                try
                {
                    if (IFTaskFlag)
                    {
                        IFReceive();
                        _lastCheckTime = DateTime.Now;
                    }
                }
                catch (Exception ex)
                {
                    err_log(ex.ToString());
                    AddLog("ERR", "", ex.Message);
                }

                // IF_ERR_LOG 는 IF 실행 여부와 관계없이 확인한다
                try
                {
                    if ((DateTime.Now - _lastErrLogCheck).TotalSeconds >= ERRLOG_CYCLE)
                    {
                        _lastErrLogCheck = DateTime.Now;
                        CheckErrLog();
                    }
                }
                catch (Exception ex)
                {
                    err_log(ex.ToString());
                    AddLog("ERR", "IF_ERR_LOG", ex.Message);
                }

                // 설비 정기점검 미실시 알림 (설정한 발송일·시각 이후 전월 분) - IF 실행 여부와 관계없이 확인한다
                try
                {
                    CheckEqmChkNotice();
                }
                catch (Exception ex)
                {
                    err_log(ex.ToString());
                    AddLog("ERR", "정기점검알림", ex.Message);
                }

                // 시편창고 재고 월 1회 기타출고 (매월 1일 00:00 이후) - IF 실행 여부와 관계없이 확인한다
                try
                {
                    CheckTestSampleOut();
                }
                catch (Exception ex)
                {
                    err_log(ex.ToString());
                    AddLog("ERR", "시편기타출고", ex.Message);
                }

                Thread.Sleep(LOOP_SLEEP);
            }
        }

        // 정기점검 미실시 알림 확인 주기(초)
        private const int NOTICE_CYCLE = 60;

        private DateTime _lastNoticeCheck = DateTime.MinValue;
        private string _noticeDoneYm = "";   // 이번 실행 중 발송을 끝냈거나 보낼 것이 없다고 확인한 계획월

        // 설정한 발송일·시각(기본 매월 1일 08:30) 이후, 전월 계획 중 미실시 설비를 계획 점검자에게 두레이 메신저로 보낸다.
        // 대상 조회와 '발송 완료' 기록은 IF_EQMCHK_NOTICE 프로시저가 한다 (같은 계획월은 한 번만).
        // 조회·토큰 오류는 다음 확인 때 다시 시도하고, 발송까지 갔으면 일부 실패가 있어도 완료로 기록한다.
        // (프로그램을 다시 켜도 완료 기록 때문에 같은 달에 두 번 보내지 않는다.)
        private void CheckEqmChkNotice()
        {
            DateTime now = DateTime.Now;
            if ((now - _lastNoticeCheck).TotalSeconds < NOTICE_CYCLE) return;
            _lastNoticeCheck = now;

            // 발송 여부·발송일·시각은 설정 화면(Config.txt)에서 정한다
            if (!Config.NoticeOn) return;
            if (now.Day != Config.NoticeDay) return;
            if (now.Hour < Config.NoticeHour || (now.Hour == Config.NoticeHour && now.Minute < Config.NoticeMinute)) return;

            string planYm = now.AddMonths(-1).ToString("yyyy-MM");
            if (_noticeDoneYm == planYm) return;

            DataSet ds;
            string errMsg = null;
            lock (DbLock)
            {
                ItsMaria.Set("IF_EQMCHK_NOTICE", "LIST");
                ItsMaria.AddOne("PLANYM", planYm);
                ds = ItsMaria.Call();
                if (ItsMaria.IsError) errMsg = ItsMaria.ErrMessage;
            }
            if (errMsg != null)
            {
                AddLog("ERR", "정기점검알림", errMsg);
                return;
            }

            DataTable targets = ds.Tables[0];
            if (targets.Rows.Count == 0)
            {
                _noticeDoneYm = planYm;   // 미실시 설비가 없거나 이미 보냈다
                return;
            }

            string token = ds.Tables.Count > 1 && ds.Tables[1].Rows.Count > 0 ? ds.Tables[1].Rows[0]["TOKEN"].ToString() : "";
            if (token == "")
            {
                AddLog("ERR", "정기점검알림", "두레이 API 토큰이 없습니다. (공통코드 DOORAY / APIKEY REF01)");
                return;
            }

            // 점검자별로 설비 목록을 묶어 1통씩
            int sent = 0;
            int failed = 0;
            List<string> empList = new List<string>();
            foreach (DataRow r in targets.Rows)
            {
                string empcd = r["EMPCD"].ToString();
                if (!empList.Contains(empcd)) empList.Add(empcd);
            }

            foreach (string empcd in empList)
            {
                DataRow[] rows = targets.Select("EMPCD = '" + empcd.Replace("'", "''") + "'");
                string empNm = rows[0]["EMPNM"].ToString();
                string email = rows[0]["EMAIL"].ToString();

                try
                {
                    if (email == "")
                    {
                        AddLog("ERR", "정기점검알림", empNm + " 님은 사원정보에 이메일이 없어 알림을 보내지 못했습니다.");
                        failed++;
                        continue;
                    }

                    string memberId = DoorayMessenger.FindMemberId(token, email);
                    if (memberId == "")
                    {
                        AddLog("ERR", "정기점검알림", empNm + " 님의 두레이 계정을 찾지 못했습니다. (" + email + ")");
                        failed++;
                        continue;
                    }

                    StringBuilder sb = new StringBuilder();
                    sb.Append("[설비 정기점검 미실시]");
                    sb.Append("\n계획월 : " + planYm);
                    sb.Append("\n점검자 : " + empNm);
                    sb.Append("\n미실시 설비 : " + rows.Length + "대");
                    foreach (DataRow r in rows)
                    {
                        sb.Append("\n- " + r["EQMPATH"]);   // 작업장 / 설비구분 / 대분류 / 중분류 / 소분류 / 설비명
                    }

                    DoorayMessenger.SendDirect(token, memberId, sb.ToString());
                    sent++;
                }
                catch (Exception ex)
                {
                    AddLog("ERR", "정기점검알림", empNm + " 발송 실패: " + ex.Message);
                    failed++;
                }
            }

            AddLog(failed == 0 ? "OK" : "NG", "정기점검알림", planYm + " 계획 미실시 알림 " + sent + "명 발송" + (failed > 0 ? ", " + failed + "명 실패(이메일·두레이 계정 확인 필요)" : ""));

            // 한 번 시도했으면 완료로 기록한다 (실패한 사람 때문에 이미 받은 사람에게 매분 다시 보내지 않도록)
            _noticeDoneYm = planYm;
            lock (DbLock)
            {
                ItsMaria.Set("IF_EQMCHK_NOTICE", "DONE");
                ItsMaria.AddOne("PLANYM", planYm);
                ItsMaria.AddOne("SENDCNT", sent);
                ItsMaria.Call();
                if (ItsMaria.IsError) errMsg = ItsMaria.ErrMessage;
            }
            if (errMsg != null)
            {
                AddLog("ERR", "정기점검알림", "발송 완료 기록 실패: " + errMsg);
            }
        }

        // (설정: 사용 여부·실행일·시각 = Config.TestOutOn / TestOutDay / TestOutHour·TestOutMinute)
        // 시편창고 재고 기타출고 확인 주기(초) / 실패했을 때 다시 시도하기까지(초)
        private const int TESTOUT_CYCLE = 60;
        private const int TESTOUT_RETRY = 600;

        private DateTime _lastTestOutCheck = DateTime.MinValue;
        private string _testOutDoneYm = "";   // 이번 실행 중 처리를 끝냈거나 이미 처리됐다고 확인한 월 (yyyy-MM)

        // 설정한 실행일·시각(기본 매월 1일 00:00) 이후, 시편창고(04S132_N) 재고 전부를 기타출고(MES 재고 차감 + ERP 기타출고 ETC_OUT 송신)한다. (2026-12-11)
        // 실제 처리와 '처리 완료' 기록은 IF_TESTSAMPLE_ETCOUT 프로시저가 한다 (같은 월은 한 번만, 한 건이라도 실패하면 전체 롤백되어 다음에 다시 시도).
        // 실패하면 TESTOUT_RETRY 초 뒤에 다시 시도한다. (프로그램을 다시 켜도 처리 기록 때문에 같은 달에 두 번 출고하지 않는다.)
        // 출고일자 = 처리하는 날(실행일). 실행일에 프로그램이 꺼져 있었으면 그 달은 처리하지 않는다.
        private void CheckTestSampleOut()
        {
            DateTime now = DateTime.Now;
            if ((now - _lastTestOutCheck).TotalSeconds < TESTOUT_CYCLE) return;
            _lastTestOutCheck = now;

            // 사용 여부·실행일·시각은 설정 화면(Config.txt)에서 정한다 (기본 매월 1일 00:00)
            if (!Config.TestOutOn) return;
            if (now.Day != Config.TestOutDay) return;
            if (now.Hour < Config.TestOutHour || (now.Hour == Config.TestOutHour && now.Minute < Config.TestOutMinute)) return;

            string ym = now.ToString("yyyy-MM");
            if (_testOutDoneYm == ym) return;

            DataSet ds;
            string errMsg = null;
            lock (DbLock)
            {
                ItsMaria.Set("IF_TESTSAMPLE_ETCOUT", "RUN");
                ItsMaria.AddOne("OUTDATE", now.ToString("yyyy-MM-dd"));
                ds = ItsMaria.Call();
                if (ItsMaria.IsError) errMsg = ItsMaria.ErrMessage;
            }

            if (errMsg != null)
            {
                AddLog("ERR", "시편기타출고", errMsg);
                _lastTestOutCheck = now.AddSeconds(TESTOUT_RETRY - TESTOUT_CYCLE);   // 실패하면 바로 다시 시도하지 않고 TESTOUT_RETRY 초 뒤
                return;
            }

            _testOutDoneYm = ym;

            // 결과는 프로시저가 마지막으로 돌려준 [RESULT, LOTCNT, TOTQTY] 행 (그 앞의 _SUC_ 행은 COMCALLC 결과)
            DataTable rt = null;
            foreach (DataTable dt in ds.Tables)
            {
                if (dt.Columns.Contains("RESULT")) rt = dt;
            }

            if (rt != null && rt.Rows.Count > 0 && rt.Rows[0]["RESULT"].ToString() == "OK")
            {
                AddLog("OK", "시편기타출고", ym + " 시편창고 재고 기타출고 LOT " + rt.Rows[0]["LOTCNT"] + "개 (수량 " + rt.Rows[0]["TOTQTY"] + ")");
            }
        }
        // IF_ERR_LOG 건수가 늘면 늘어난 만큼 최근 행을 화면에 알린다
        private void CheckErrLog()
        {
            DataSet ds;
            string errMsg = null;
            lock (DbLock)
            {
                ds = ItsMaria.Query("SELECT COUNT(*) FROM IF_ERR_LOG;");
                if (ItsMaria.IsError) errMsg = ItsMaria.ErrMessage;
            }
            if (errMsg != null)
            {
                AddLog("ERR", "IF_ERR_LOG", errMsg);
                return;
            }

            int count = Convert.ToInt32(ds.Tables[0].Rows[0][0]);

            // 첫 확인은 기존 건수만 알리고, 이후 늘어난 건만 신규로 본다
            int newCnt = _errLogCount < 0 ? 0 : count - _errLogCount;
            _errLogCount = count;

            DataTable newRows = null;
            if (newCnt > 0)
            {
                lock (DbLock)
                {
                    newRows = ItsMaria.Query("SELECT IFNAME, ERRMSG, READTIME FROM IF_ERR_LOG ORDER BY READTIME DESC LIMIT " + Math.Min(newCnt, 50) + ";").Tables[0];
                }
            }

            Action<int, int, DataTable> handler = ErrLogChecked;
            if (handler != null)
            {
                handler(count, newCnt, newRows);
            }
        }

        private void IFReceive()
        {
            string path = "./LOG/" + DateTime.Now.ToString("yyyy-MM-dd");
            if (Directory.Exists(path) == false)
            {
                Directory.CreateDirectory(path);
            }

            DataSet ds;
            string errMsg = null;
            lock (DbLock)
            {
                ItsMaria.Set("IF_INTERFACE", "RECEIVE");
                ds = ItsMaria.Call();
                if (ItsMaria.IsError) errMsg = ItsMaria.ErrMessage;
            }
            if (errMsg != null)
            {
                ItsDB_Error_log(path, "", "ItsMaria.Set(IF_INTERFACE, RECEIVE)", errMsg);
                AddLog("ERR", "", errMsg);
                return;
            }

            // RECEIVE 끝에 붙은 IFDESC(설명)를 화면에 넘긴다
            if (ds.Tables[0].Columns.Contains("IFDESC"))
            {
                Action<string, string> handler = IFDescChanged;
                foreach (DataRow row in ds.Tables[0].Rows)
                {
                    string name = row["IFNAME"].ToString();
                    string desc = row["IFDESC"].ToString();

                    string oldDesc;
                    if (_ifDesc.TryGetValue(name, out oldDesc) && oldDesc == desc) continue;

                    _ifDesc[name] = desc;
                    if (handler != null) handler(name, desc);
                }
            }

            // ERP 접속설정이 없으면 한 번만 알리고 대기
            if (Config.ErpHost == "")
            {
                if (!_erpConfigWarned)
                {
                    _erpConfigWarned = true;
                    AddLog("ERR", "", "ERP 접속설정(Config.txt)이 없습니다. [■ 중지] 후 [설정] 에서 저장하세요.");
                }
                return;
            }
            _erpConfigWarned = false;

            // RECEIVE 결과는 컬럼 이름으로 읽는다 (프로시저에서 컬럼 순서가 바뀌어도 안전하게)
            for (int i = 0; i < ds.Tables[0].Rows.Count; i++)
            {
                string name = ds.Tables[0].Rows[i]["IFNAME"].ToString();

                // IF 하나가 실패해도 다음 IF 는 계속 처리한다
                try
                {
                    int cycle = Convert.ToInt32(ds.Tables[0].Rows[i]["CYCLE"].ToString());
                    string last = ds.Tables[0].Rows[i]["LASTTIME"].ToString();
                    string type = ds.Tables[0].Rows[i]["IFGB"].ToString();
                    string proc = ds.Tables[0].Rows[i]["PROCNAME"].ToString();

                    double diffSecond = (DateTime.Now - Convert.ToDateTime(last)).TotalSeconds;

                    DateTime lastRun;
                    bool cycleDone = !_lastRunTime.TryGetValue(name, out lastRun) || (DateTime.Now - lastRun).TotalSeconds >= cycle;

                    if (diffSecond > cycle && cycleDone && type == "ERP")
                    {
                        _lastRunTime[name] = DateTime.Now;
                        IFReceive_ERP(path, name, proc);
                    }
                }
                catch (Exception ex)
                {
                    ItsDB_Error_log(path, name, "IFReceive", ex.Message);
                    AddLog("ERR", name, ex.Message);
                    SetStatus(name, "오류", 0, 0);
                }
            }

            SetStatus("", "", 0, 0);
        }

        private void IFReceive_ERP(string path, string name, string proc)
        {
            SetStatus(name, "ERP 조회중", 0, 0);

            string query = "SELECT * FROM " + name + " WHERE IF_YN = 'N' OR IF_YN = 'E';";

            string erpErr;
            DataSet list_IF = Config.ErpQuery(query, out erpErr);
            if (erpErr != null)
            {
                ItsDB_Error_log(path, name, "ERP_Sel", erpErr);
                AddLog("ERR", name, erpErr);
                SetStatus(name, "오류", 0, 0);
                return;
            }

            // 조회결과가 없으면 종료
            if (list_IF.Tables[0].Rows.Count == 0)
            {
                SetStatus(name, "대기", 0, 0);
                return;
            }

            int rowCnt = list_IF.Tables[0].Rows.Count;
            if (rowCnt > 1000)
            {
                rowCnt = 1000;
            }

            SetStatus(name, "MES 반영중", 0, 0);

            DataSet listErr;
            string errMsg = null;
            lock (DbLock)
            {
                ItsMaria.Set(proc, "");
                for (int j = 0; j < rowCnt; j++)
                {
                    for (int l = 0; l < list_IF.Tables[0].Columns.Count; l++)
                    {
                        ItsMaria.AddList(list_IF.Tables[0].Columns[l].ColumnName + "_LIST", list_IF.Tables[0].Rows[j][l].ToString().Replace("'", "''''"));
                    }
                }

                listErr = ItsMaria.Call();
                if (ItsMaria.IsError) errMsg = ItsMaria.ErrMessage;
            }

            // MES 반영 실패 시 IF_YN 을 바꾸지 않고 다음 주기에 다시 받는다
            if (errMsg != null)
            {
                ItsDB_Error_log(path, name, "ItsMaria_Proc", errMsg);
                AddLog("ERR", name, errMsg);
                SetStatus(name, "오류", 0, 0);
                return;
            }

            string list = "";
            for (int k = 0; k < rowCnt; k++)
            {
                if (k == rowCnt - 1)
                    list += "'" + list_IF.Tables[0].Rows[k][0] + "') ";
                else
                    list += "'" + list_IF.Tables[0].Rows[k][0] + "', ";
            }

            string err_list = "";
            int errCnt = listErr.Tables.Count > 0 ? listErr.Tables[0].Rows.Count : 0;
            for (int k = 0; k < errCnt; k++)
            {
                if (k == errCnt - 1)
                    err_list += "'" + listErr.Tables[0].Rows[k][0] + "') ";
                else
                    err_list += "'" + listErr.Tables[0].Rows[k][0] + "', ";
            }

            string file = path + "/" + name + ".txt";
            string now = DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss");

            // 처리대상 전체를 Y 로 바꾼 뒤 오류건만 E 로 되돌린다
            File.AppendAllText(file, "\r\n" + "[" + DateTime.Now.ToString("MM/dd/yyyy HH:mm:ss") + "] OK\t" + list);

            query = "UPDATE " + name + " SET IF_YN = 'Y', IF_READTIME = '" + now + "' WHERE IF_KEY IN (" + list + " ";
            Config.ErpQuery(query, out erpErr);
            if (erpErr != null)
            {
                ItsDB_Error_log(path, name, "ERP_Update", erpErr);
                AddLog("ERR", name, erpErr);
                SetStatus(name, "오류", 0, 0);
                return;
            }
            else
            {
                AddLog("OK", name, (rowCnt - errCnt) + "건 처리");
            }

            if (err_list != "")
            {
                File.AppendAllText(file, "\r\n" + "[" + DateTime.Now.ToString("MM/dd/yyyy HH:mm:ss") + "] NG\t" + err_list);

                query = "UPDATE " + name + " SET IF_YN = 'E', IF_READTIME = '" + now + "' WHERE IF_KEY IN (" + err_list + " ";
                Config.ErpQuery(query, out erpErr);
                if (erpErr != null)
                {
                    ItsDB_Error_log(path, name, "ERP_Update", erpErr);
                    AddLog("ERR", name, erpErr);
                }
                else
                {
                    AddLog("NG", name, errCnt + "건 오류");
                }
            }

            SetStatus(name, errCnt > 0 ? "일부 오류" : "완료", rowCnt - errCnt, errCnt);
        }

        // 현재 수집중인 IF 를 기억하고 화면에 알린다 (name 이 빈값이면 한 바퀴 종료)
        private void SetStatus(string name, string status, int okCnt, int ngCnt)
        {
            _currentIF = name;
            _currentStatus = status;

            if (name == "") return;

            Action<string, string, int, int> handler = IFStatusChanged;
            if (handler != null)
            {
                handler(name, status, okCnt, ngCnt);
            }
        }

        private void AddLog(string kind, string name, string message)
        {
            Action<string, string, string> handler = LogAdded;
            if (handler != null)
            {
                handler(kind, name, message);
            }
        }

        private void err_log(string text)
        {
            File.AppendAllText("log.txt", "\r\n" + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "\t" + text, Encoding.UTF8);
        }

        private void ItsDB_Error_log(string path, string name, string errfountion, string errormessage)
        {
            string file = path + "/" + name + ".txt";
            File.AppendAllText(file, "\r\n" + "[" + DateTime.Now.ToString("MM/dd/yyyy HH:mm:ss") + "] " + errfountion + "ERR\t" + name + " " + errormessage);
        }
    }
}
