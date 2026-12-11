using System;
using System.Collections.Generic;
using System.Data.Common;
using System.IO;
using System.Text;
using System.Windows.Forms;
using MySql.Data.MySqlClient;

namespace ITSIF_INTERFACE
{
    // 설정 화면 - DB 접속정보(ITS_CONFIG_MARIA.xml·ITS_CONFIG_MSSQL.xml, ITS_CONFIG.exe 와 같은 형식)와 자동실행·정기점검 알림·시편 기타출고 설정을 수정·저장
    public partial class SettingForm : Form
    {
        // 콤보 순서와 Config 의 DB 종류 코드를 맞춘다
        private static readonly string[] ERP_TYPES = { Config.DB_MSSQL };
        private static readonly string[] ERP_TYPE_NAMES = { "MSSQL" };
        private static readonly string[] ERP_DEFAULT_PORTS = { "1433" };

        public SettingForm()
        {
            InitializeComponent();

            cboErpType.Items.AddRange(ERP_TYPE_NAMES);
        }

        private void SettingForm_Load(object sender, EventArgs e)
        {
            // MES(수신) 접속정보는 ITS_CONFIG_MARIA.xml 값을 보여주고, 저장하면 이 파일에 쓴다
            if (Config.UseMariaXml)
            {
                string host, port, user, pass, db;
                Config.ReadMariaXml(out host, out port, out user, out pass, out db);
                txtMariaHost.Text = host;
                txtMariaPort.Text = port;
                txtMariaUser.Text = user;
                txtMariaPass.Text = pass;
                txtMariaDb.Text = db;
                lblMariaTitle.Text += "\n(" + Config.MARIA_XML + " 사용)";   // 제목 줄이 길어 [연결 테스트] 버튼에 가리므로 다음 줄에 쓴다
            }
            else
            {
                lblMariaTitle.Text += "\n(" + Config.MARIA_XML + " 없음)";
                if (txtMariaPort.Text.Trim() == "") txtMariaPort.Text = "3306";
            }
            lblMesType.Visible = false;   // MES 는 MariaDB 하나라 종류 선택은 쓰지 않는다
            cboMesType.Visible = false;
            cboErpType.SelectedIndex = 0;   // ERP 는 MSSQL 하나
            cboErpType.Enabled = false;

            txtErpHost.Text = Config.ErpHost;
            if (Config.ErpPort != "") txtErpPort.Text = Config.ErpPort;
            txtErpDb.Text = Config.ErpDbName;
            txtErpUser.Text = Config.ErpUser;
            txtErpPass.Text = Config.ErpPass;

            ApplyErpLock();

            chkAutoRun.Checked = Config.AutoRun;

            chkNotice.Checked = Config.NoticeOn;
            nudNoticeDay.Value = Config.NoticeDay;
            dtpNoticeTime.Value = DateTime.Today.AddHours(Config.NoticeHour).AddMinutes(Config.NoticeMinute);
            chkNotice_CheckedChanged(null, null);

            chkTestOut.Checked = Config.TestOutOn;
            nudTestOutDay.Value = Config.TestOutDay;
            dtpTestOutTime.Value = DateTime.Today.AddHours(Config.TestOutHour).AddMinutes(Config.TestOutMinute);
            chkTestOut_CheckedChanged(null, null);
        }

        // 알림을 끄면 발송일·시각은 못 바꾸게 한다
        private void chkNotice_CheckedChanged(object sender, EventArgs e)
        {
            nudNoticeDay.Enabled = chkNotice.Checked;
            dtpNoticeTime.Enabled = chkNotice.Checked;
        }

        // 시편 기타출고를 끄면 실행일·시각은 못 바꾸게 한다
        private void chkTestOut_CheckedChanged(object sender, EventArgs e)
        {
            nudTestOutDay.Enabled = chkTestOut.Checked;
            dtpTestOutTime.Enabled = chkTestOut.Checked;
        }

        // ERP DB 종류를 바꾸면 기본 포트와 DB명 안내를 맞춘다
        private void cboErpType_SelectedIndexChanged(object sender, EventArgs e)
        {
            int index = cboErpType.SelectedIndex;
            if (index < 0) return;

            if (txtErpPort.Text.Trim() == "" || Array.IndexOf(ERP_DEFAULT_PORTS, txtErpPort.Text.Trim()) > -1)
            {
                txtErpPort.Text = ERP_DEFAULT_PORTS[index];
            }

            lblErpDb.Text = ERP_TYPES[index] == Config.DB_ORACLE ? "서비스명" : "DB명";
            ApplyErpLock();
        }

        // ERP(MSSQL) 접속정보는 ITS_CONFIG_MSSQL.xml 값을 보여주고, 저장하면 이 파일에 쓴다
        private string erpTitleBase = null;
        private void ApplyErpLock()
        {
            if (erpTitleBase == null) erpTitleBase = lblErpTitle.Text;

            lblErpTitle.Text = erpTitleBase + (File.Exists(Config.MssqlXmlPath)
                ? "\n(" + Config.MSSQL_XML + " 사용)"
                : "\n(" + Config.MSSQL_XML + " 없음)");
        }

        private void btnMariaTest_Click(object sender, EventArgs e)
        {
            TestConnection("수신 DB", () =>
            {
                using (MySqlConnection conn = new MySqlConnection(Config.MariaConnString(txtMariaHost.Text.Trim(), txtMariaPort.Text.Trim(), txtMariaUser.Text.Trim(), txtMariaPass.Text, txtMariaDb.Text.Trim())))
                {
                    conn.Open();
                }
            });
        }

        private void btnErpTest_Click(object sender, EventArgs e)
        {
            TestConnection("송신 DB", () =>
            {
                using (DbConnection conn = Config.CreateErpConnection(ERP_TYPES[cboErpType.SelectedIndex], txtErpHost.Text.Trim(), txtErpPort.Text.Trim(), txtErpDb.Text.Trim(), txtErpUser.Text.Trim(), txtErpPass.Text))
                {
                    conn.Open();
                }
            });
        }

        // 화면에 입력된 값으로 DB 점검 (저장 전에도 확인할 수 있다)
        private void btnDbCheck_Click(object sender, EventArgs e)
        {
            using (DbCheckForm f = new DbCheckForm())
            {
                f.MesHost = txtMariaHost.Text.Trim();
                f.MesPort = txtMariaPort.Text.Trim();
                f.MesDb = txtMariaDb.Text.Trim();
                f.MesUser = txtMariaUser.Text.Trim();
                f.MesPass = txtMariaPass.Text;
                f.ErpType = ERP_TYPES[cboErpType.SelectedIndex];
                f.ErpHost = txtErpHost.Text.Trim();
                f.ErpPort = txtErpPort.Text.Trim();
                f.ErpDb = txtErpDb.Text.Trim();
                f.ErpUser = txtErpUser.Text.Trim();
                f.ErpPass = txtErpPass.Text;
                f.ShowDialog(this);
            }
        }

        // 저장 전 연결 확인 - 실패하면 안내하고 false (저장하지 않음)
        private bool CheckConnection(string title, Action open)
        {
            this.Cursor = Cursors.WaitCursor;
            try
            {
                open();
                return true;
            }
            catch (Exception ex)
            {
                MessageBox.Show(title + " 연결에 실패해 저장하지 않았습니다. 접속정보를 확인하세요.\n\n" + ex.Message, "설정", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return false;
            }
            finally
            {
                this.Cursor = Cursors.Default;
            }
        }

        private void TestConnection(string title, Action open)
        {
            this.Cursor = Cursors.WaitCursor;
            try
            {
                open();
                MessageBox.Show(title + " 연결 성공", "연결 테스트", MessageBoxButtons.OK, MessageBoxIcon.Information);
            }
            catch (Exception ex)
            {
                MessageBox.Show(title + " 연결 실패\n\n" + ex.Message, "연결 테스트", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
            finally
            {
                this.Cursor = Cursors.Default;
            }
        }

        private void btnSave_Click(object sender, EventArgs e)
        {
            if (txtMariaHost.Text.Trim() == "" || txtMariaPort.Text.Trim() == "" || txtMariaDb.Text.Trim() == "" || txtMariaUser.Text.Trim() == ""
                || txtErpHost.Text.Trim() == "" || txtErpPort.Text.Trim() == "" || txtErpDb.Text.Trim() == "" || txtErpUser.Text.Trim() == "")
            {
                MessageBox.Show("송신 DB 와 수신 DB 의 주소, 포트, DB명, 계정이 모두 있어야 합니다.", "설정", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            // 바뀐 접속정보만 연결을 확인하고, 연결되지 않으면 저장하지 않는다 (잘못된 값을 저장해 프로그램이 접속하지 못하게 되는 것을 막는다)
            string mHost = txtMariaHost.Text.Trim(), mPort = txtMariaPort.Text.Trim(), mUser = txtMariaUser.Text.Trim(), mPass = txtMariaPass.Text, mDb = txtMariaDb.Text.Trim();
            string eHost = txtErpHost.Text.Trim(), ePort = txtErpPort.Text.Trim(), eUser = txtErpUser.Text.Trim(), ePass = txtErpPass.Text, eDb = txtErpDb.Text.Trim();

            string oHost = "", oPort = "", oUser = "", oPass = "", oDb = "";
            if (Config.UseMariaXml) Config.ReadMariaXml(out oHost, out oPort, out oUser, out oPass, out oDb);
            bool mariaChanged = !Config.UseMariaXml || oHost != mHost || oPort != mPort || oUser != mUser || oPass != mPass || oDb != mDb;
            bool erpChanged = !Config.UseErpXml || Config.ErpHost != eHost || Config.ErpPort != ePort || Config.ErpUser != eUser || Config.ErpPass != ePass || Config.ErpDbName != eDb;

            if (mariaChanged && !CheckConnection("수신 DB", () =>
            {
                using (MySqlConnection conn = new MySqlConnection(Config.MariaConnString(mHost, mPort, mUser, mPass, mDb))) { conn.Open(); }
            })) return;

            if (erpChanged && !CheckConnection("송신 DB", () =>
            {
                using (DbConnection conn = Config.CreateErpConnection(ERP_TYPES[cboErpType.SelectedIndex], eHost, ePort, eDb, eUser, ePass)) { conn.Open(); }
            })) return;

            // 수집 루프가 읽는 중에 바뀌지 않도록 잠그고 기록한다
            lock (MainLoop.This.DbLock)
            {
                if (mariaChanged) Config.WriteMariaXml(mHost, mPort, mUser, mPass, mDb);
                if (erpChanged) Config.WriteMssqlXml(eHost, ePort, eUser, ePass, eDb);

                Config.AutoRun = chkAutoRun.Checked;
                Config.NoticeOn = chkNotice.Checked;
                Config.NoticeDay = (int)nudNoticeDay.Value;
                Config.NoticeHour = dtpNoticeTime.Value.Hour;
                Config.NoticeMinute = dtpNoticeTime.Value.Minute;
                Config.TestOutOn = chkTestOut.Checked;
                Config.TestOutDay = (int)nudTestOutDay.Value;
                Config.TestOutHour = dtpTestOutTime.Value.Hour;
                Config.TestOutMinute = dtpTestOutTime.Value.Minute;
                Config.Save();
            }

            this.DialogResult = DialogResult.OK;
            this.Close();
        }
    }
}
