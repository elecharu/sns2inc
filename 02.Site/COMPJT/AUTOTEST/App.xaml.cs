using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows;
using Microsoft.Win32;
using ITSLIB;

namespace AUTOTEST
{
    /// <summary>
    /// 자동검사기 측정결과 저장 (단독 실행, 검사기 PC 에서 항상 켜 둔다)
    /// </summary>
    public partial class App : Application
    {
        private Mutex _mutex;   // 한 PC 에 하나만 실행

        public static bool AceOk = false;      // 이 프로그램 비트에 맞는 Access 드라이버(ACE)가 있는가
        public static string AceInfo = "";     // 상태판에 보여 줄 비트·드라이버 상태

        private void Application_Startup(object sender, StartupEventArgs e)
        {
            // 시작프로그램으로 켜지면 작업 폴더가 exe 폴더가 아닐 수 있다 → DB 설정(ITS_CONFIG_MARIA.xml)·프로그램 설정을 exe 폴더에서 읽게 맞춘다
            Environment.CurrentDirectory = AppDomain.CurrentDomain.BaseDirectory;

            // 2026-12-08 ACE 비트 자동 선택: 프로그램 비트 = ACE 비트여야 결과파일을 읽는다.
            // 이 비트의 ACE 가 없고 다른 비트에만 있으면 그 비트의 exe(64비트 AUTOTEST.exe / 32비트 AUTOTEST_x86.exe)로 다시 켜고 이 창은 닫는다.
            // /switched = 이미 한 번 바꿔 켠 것 (서로 계속 다시 켜지 않게)
            bool is64 = Environment.Is64BitProcess;
            bool ace64 = HasAce(RegistryView.Registry64);
            bool ace32 = HasAce(RegistryView.Registry32);
            AceOk = is64 ? ace64 : ace32;

            if (!AceOk && (is64 ? ace32 : ace64) && !e.Args.Contains("/switched"))
            {
                string otherExe = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, is64 ? "AUTOTEST_x86.exe" : "AUTOTEST.exe");
                if (File.Exists(otherExe))
                {
                    Process.Start(otherExe, "/switched");
                    Shutdown();
                    return;
                }
            }

            AceInfo = (is64 ? "64비트" : "32비트") + " · " + (AceOk ? "Access 드라이버 정상" : "Access 드라이버 없음 (Microsoft Access Database Engine 설치 필요)");

            bool isNew;
            _mutex = new Mutex(true, "ITSMES_AUTOTEST", out isNew);
            if (!isNew)
            {
                MessageBox.Show("자동검사기 프로그램이 이미 실행 중입니다.", "자동검사기");
                Shutdown();
                return;
            }

            ItsElement.ActiveTml = "AUTOTEST_R01";   // 프로시저 CALLPRG (RPRG·MPRG 에 들어감)

            Window win = new Window();
            win.Title = "자동검사기 측정결과 저장";
            win.Content = new R01();
            // 2026-12-08 창 크기 조절 가능 (전에는 고정). 처리 기록 '내용'이 잘 보이게 가로를 넓게, 화면보다 크면 화면 폭에 맞춤
            win.Width = Math.Min(1550, SystemParameters.WorkArea.Width);
            win.Height = Math.Min(700, SystemParameters.WorkArea.Height);
            win.MinWidth = Math.Min(1000, SystemParameters.WorkArea.Width);
            win.MinHeight = 480;
            win.ResizeMode = ResizeMode.CanResize;
            win.WindowStartupLocation = WindowStartupLocation.CenterScreen;
            win.Closing += (s, ev) =>
            {
                if (MessageBox.Show("프로그램을 끄면 검사결과가 MES 로 옮겨지지 않습니다.\n종료하시겠습니까?", "자동검사기", MessageBoxButton.YesNo) != MessageBoxResult.Yes)
                {
                    ev.Cancel = true;
                }
            };
            win.Show();
        }

        // 그 비트의 레지스트리에 ACE 12.0 공급자(연결 문자열에 쓰는 것)의 DLL 이 등록돼 있는가
        // 공급자 이름 키(Microsoft.ACE.OLEDB.12.0)는 32·64비트가 같이 보이므로, 비트별로 나뉘는 CLSID\{..}\InprocServer32 로 판단한다
        private static bool HasAce(RegistryView view)
        {
            try
            {
                using (RegistryKey root = RegistryKey.OpenBaseKey(RegistryHive.ClassesRoot, view))
                using (RegistryKey progKey = root.OpenSubKey(@"Microsoft.ACE.OLEDB.12.0\CLSID"))
                {
                    if (progKey == null) return false;
                    string clsid = (progKey.GetValue("") ?? "").ToString();
                    if (clsid == "") return false;

                    using (RegistryKey dllKey = root.OpenSubKey(@"CLSID\" + clsid + @"\InprocServer32"))
                    {
                        return dllKey != null;
                    }
                }
            }
            catch
            {
                return false;
            }
        }
    }
}
