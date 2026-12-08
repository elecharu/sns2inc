using System;
using System.Threading;
using System.Windows;
using ITSLIB;

namespace AUTOTEST
{
    /// <summary>
    /// 자동검사기 측정결과 저장 (단독 실행, 검사기 PC 에서 항상 켜 둔다)
    /// </summary>
    public partial class App : Application
    {
        private Mutex _mutex;   // 한 PC 에 하나만 실행

        private void Application_Startup(object sender, StartupEventArgs e)
        {
            // 시작프로그램으로 켜지면 작업 폴더가 exe 폴더가 아닐 수 있다 → DB 설정(ITS_CONFIG_MARIA.xml)·프로그램 설정을 exe 폴더에서 읽게 맞춘다
            Environment.CurrentDirectory = AppDomain.CurrentDomain.BaseDirectory;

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
            win.SizeToContent = SizeToContent.WidthAndHeight;
            win.ResizeMode = ResizeMode.CanMinimize;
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
    }
}
