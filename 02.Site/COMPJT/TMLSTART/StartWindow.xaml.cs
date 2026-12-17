using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Data;
using System.Windows.Documents;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Shapes;
using System.Windows.Interop;
using System.Runtime.InteropServices;
using System.Data;
using System.Windows.Threading;

namespace TMLSTART
{
    /// <summary>
    /// MainWindow.xaml 的交互逻辑
    /// </summary>
    public partial class StartWindow : Window
    {

        private string serverUrl = "http://mes.optisco.com:8024/TML/";
        //private string serverUrl = "http://192.168.200.221/TML/";
#if OUTSIDE
        // 외주처용: 작업 폴더를 따로 쓰고, 처음 실행할 때 환경설정 기본값을 넣는다 (2026-12-17 신정수)
        private string localPath = "\\MES_SNS2_TML_OUT\\";
        private const string DEFAULT_BDVCD = "71";     // 사업장: 아이앤씨_보령2공장 (MSTBDV)
        private const string DEFAULT_TMLCD = "OSC";    // 단말기: 외주처 단말기 (MSTTML)
#else
        private string localPath = "\\MES_SNS2_TML\\";
        // 2026-12-17 일반용도 처음 실행할 때 환경설정 기본값을 넣는다 (신정수)
        private const string DEFAULT_BDVCD = "71";     // 사업장: 아이앤씨_보령2공장 (MSTBDV)
        private const string DEFAULT_TMLCD = "PRD";    // 단말기: 생산팀 (MSTTML)
#endif
        public bool end_flag = false;

        public StartWindow()
        {
            InitializeComponent();

            try
            {
                System.Diagnostics.Process proc = new System.Diagnostics.Process();
                proc.StartInfo.WindowStyle = System.Diagnostics.ProcessWindowStyle.Hidden;
                proc.StartInfo.FileName = "cmd.exe";
                proc.StartInfo.Arguments = "/c ipconfig /flushdns";
                proc.Start();
            }
            catch { }

            this.WindowStartupLocation = WindowStartupLocation.CenterScreen;

            localPath = Environment.GetFolderPath(Environment.SpecialFolder.CommonApplicationData) + localPath;
            if (!System.IO.Directory.Exists(localPath))
            {
                System.IO.Directory.CreateDirectory(localPath);
            }
            System.IO.Directory.SetCurrentDirectory(localPath);
            Environment.CurrentDirectory = localPath;
            System.IO.File.WriteAllText(localPath + "ServerUrl.config", serverUrl, Encoding.UTF8);
            // 설정 파일이 없거나 비어 있을 때(처음 실행)만 기본값을 쓴다. 환경설정에서 바꾼 값은 그대로 둔다.
            // 2026-12-17 일반용도 같이 적용, 빈 파일도 기본값 (현장 프로그램이 설정 파일을 빈 값으로 먼저 만들어 두는 경우)
            SetDefaultConfig("ConfigBdvcd.config", DEFAULT_BDVCD);
            SetDefaultConfig("ConfigTmlcd.config", DEFAULT_TMLCD);
#if OUTSIDE
            if (!System.IO.File.Exists(localPath + "ConfigEmpcd.config")) System.IO.File.WriteAllText(localPath + "ConfigEmpcd.config", "", Encoding.UTF8);
#endif
            //try
            //{
            //    serverUrl = System.IO.File.ReadAllText("ITS_DOWN_URL.xml", Encoding.UTF8);
            //}
            //catch
            //{
            //    MSG_01.Text = "ERROR: Not found url file";
            //    MSG_02.Text = "ITS_DOWN_URL.xml";
            //    return;
            //}

            FullScreenManager.RepairWpfWindowFullScreenBehavior(this);
            this.Loaded += MainWindow_Loaded;
            this.Activated += StartWindow_Activated;
        }

        // 설정 파일이 없거나 비어 있으면 기본값을 쓴다 (2026-12-17 신정수)
        private void SetDefaultConfig(string fileName, string defaultValue)
        {
            string path = localPath + fileName;
            if (System.IO.File.Exists(path) && System.IO.File.ReadAllText(path, Encoding.UTF8).Trim() != "") return;
            System.IO.File.WriteAllText(path, defaultValue, Encoding.UTF8);
        }

        public static bool IsConnectedToInternet()
        {
            return System.Net.NetworkInformation.NetworkInterface.GetIsNetworkAvailable();
        }

        private void StartWindow_Activated(object sender, EventArgs e)
        {
            if (!IsConnectedToInternet())
            {
                MessageBox.Show("네트워크 연결을 확인하세요.");
                this.Close();
                return;
            }

            DoEvents();

            System.Net.WebClient webclient = new System.Net.WebClient();
            Dictionary<string, string> downList = new Dictionary<string, string>();

            downList.Add("ITS_CONFIG_MARIA.xml", "ITS_CONFIG_MARIA.xml");
            downList.Add("ITSLOGIN.exe", "ITSLOGIN.exe");
            downList.Add("ITSLIB.exe", "ITSLIB.exe");
            downList.Add("TMLMAIN.exe", "TMLMAIN.exe");
            downList.Add("TMLPRINT.exe", "TMLPRINT.exe");

            string[] dllList = webclient.DownloadString(serverUrl + "DllList.aspx").Split(new string[] { "|" }, StringSplitOptions.RemoveEmptyEntries);
            foreach (string dllName in dllList)
            {
                downList.Add(dllName, dllName);
            }

            foreach (string key in downList.Keys)
            {
                if (end_flag)
                {
                    Environment.Exit(0);
                    System.Diagnostics.Process.GetCurrentProcess().Kill();
                    this.Close();
                }
                MSG1.Text = MSG2.Text;
                MSG2.Text = MSG3.Text;
                MSG3.Text = "Download " + key + " Start";

                if (key.Substring(0, 3).ToUpper() == "ITS" || key.Substring(0, 3).ToUpper() == "TML")
                {
                    try
                    {
                        webclient.DownloadFile(serverUrl + downList[key], localPath + key);
                    }
                    catch
                    {
                        if (key == "ITSLOGIN.exe")
                        {
                            end_flag = true;
                            MessageBox.Show("이미 실행 중 입니다.");
                        }

                        if (MSG_01.Text.Substring(0, 5) != "ERROR")
                        {
                            MSG_01.Text = "ERROR: " + key;
                            MSG_02.Text = "";
                        }
                        else
                        {
                            MSG_02.Text = "ERROR: " + key;
                        }
                    }
                }
                else if (!System.IO.File.Exists(localPath + key))
                {
                    try
                    {
                        webclient.DownloadFile(serverUrl + downList[key], localPath + key);
                    }
                    catch
                    {
                        if (MSG_01.Text.Substring(0, 5) != "ERROR")
                        {
                            MSG_01.Text = "ERROR: " + key;
                            MSG_02.Text = "";
                        }
                        else
                        {
                            MSG_02.Text = "ERROR: " + key;
                        }
                    }
                }

                MSG1.Text = MSG2.Text;
                MSG2.Text = MSG3.Text;
                MSG3.Text = "Download " + key + " End";

                DoEvents();
            }

            if (MSG_01.Text.Substring(0, 5) != "ERROR")
            {
                System.Diagnostics.Process Proc = new System.Diagnostics.Process();

                // 협력사 LOGIN 시
                Proc.StartInfo.FileName = localPath + "ITSLOGIN.exe";

                // 사내 LOGIN 시 (사내는 LOGIN 이 없어서 TMLMAIN.EXE 가 바로 실행됨)
                //Proc.StartInfo.FileName = localPath + "TMLMAIN.exe";

                Proc.Start();

                this.Close();
            }
        }

        private void DoEvents()
        {
            DispatcherFrame frame = new DispatcherFrame();
            Dispatcher.CurrentDispatcher.BeginInvoke(DispatcherPriority.Background,
             new Action<object>((arg) =>
             {
                 DispatcherFrame newFrame = arg as DispatcherFrame;
                 newFrame.Continue = false;
             }), frame);
            Dispatcher.PushFrame(frame);
        }

        private void MainWindow_Loaded(object sender, RoutedEventArgs e)
        {
            this.Width = 450;
            this.Height = 300;
            this.MaxHeight = this.Height;
            this.MaxWidth = this.Width;
        }

        private void TITLE_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
        {
            if (e.ButtonState == MouseButtonState.Pressed)
            {
                this.DragMove();
            }
        }

        private void ICON_CLOSE_MouseDown(object sender, MouseButtonEventArgs e)
        {
            this.Close();
        }
    }
}
