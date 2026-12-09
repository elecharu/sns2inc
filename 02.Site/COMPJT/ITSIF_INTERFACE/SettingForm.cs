using System;
using System.Collections.Generic;
using System.Data.Common;
using System.IO;
using System.Text;
using System.Windows.Forms;
using MySql.Data.MySqlClient;

namespace ITSIF_INTERFACE
{
    // 설정 화면 - DB 접속정보는 보기만(ITS_CONFIG.exe 로 변경), 자동실행·정기점검 알림은 Config.txt 에 저장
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
            // MES(수신) 접속정보는 ITS_CONFIG_MARIA.xml 값을 보여주기만 한다 (ITS_CONFIG.exe 로 변경)
            if (Config.UseMariaXml)
            {
                string host, port, user, pass, db;
                Config.ReadMariaXml(out host, out port, out user, out pass, out db);
                txtMariaHost.Text = host;
                txtMariaPort.Text = port;
                txtMariaUser.Text = user;
                txtMariaPass.Text = pass;
                txtMariaDb.Text = db;
                lblMariaTitle.Text += "  (" + Config.MARIA_XML + " 사용 - ITS_CONFIG.exe 로 변경)";
            }
            else
            {
                lblMariaTitle.Text += "  (" + Config.MARIA_XML + " 없음 - ITS_CONFIG.exe 로 설정)";
            }
            txtMariaHost.ReadOnly = txtMariaPort.ReadOnly = txtMariaUser.ReadOnly = txtMariaPass.ReadOnly = txtMariaDb.ReadOnly = true;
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
        }

        // 알림을 끄면 발송일·시각은 못 바꾸게 한다
        private void chkNotice_CheckedChanged(object sender, EventArgs e)
        {
            nudNoticeDay.Enabled = chkNotice.Checked;
            dtpNoticeTime.Enabled = chkNotice.Checked;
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

        // ERP(MSSQL) 접속정보는 ITS_CONFIG.exe 의 MS-SQL 탭(ITS_CONFIG_MSSQL.xml)으로만 바꾼다 (여기서는 값만 보여준다)
        private string erpTitleBase = null;
        private void ApplyErpLock()
        {
            if (erpTitleBase == null) erpTitleBase = lblErpTitle.Text;

            txtErpHost.ReadOnly = txtErpPort.ReadOnly = txtErpDb.ReadOnly = txtErpUser.ReadOnly = txtErpPass.ReadOnly = true;
            lblErpTitle.Text = erpTitleBase + (File.Exists(Config.MssqlXmlPath)
                ? "  (" + Config.MSSQL_XML + " 사용 - ITS_CONFIG.exe 로 변경)"
                : "  (" + Config.MSSQL_XML + " 없음 - ITS_CONFIG.exe 로 설정)");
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
                MessageBox.Show("송신 DB 와 수신 DB 의 주소, 포트, DB명, 계정이 모두 있어야 합니다.\nERP(MSSQL) 접속정보는 ITS_CONFIG.exe 의 MS-SQL 탭에서 설정하세요.", "설정", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }

            // 수집 루프가 읽는 중에 바뀌지 않도록 잠그고 기록한다
            lock (MainLoop.This.DbLock)
            {                Config.AutoRun = chkAutoRun.Checked;
                Config.NoticeOn = chkNotice.Checked;
                Config.NoticeDay = (int)nudNoticeDay.Value;
                Config.NoticeHour = dtpNoticeTime.Value.Hour;
                Config.NoticeMinute = dtpNoticeTime.Value.Minute;
                Config.Save();
            }

            this.DialogResult = DialogResult.OK;
            this.Close();
        }
    }
}
