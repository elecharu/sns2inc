// 2026-12-10 CONN_CONFIG.exe — S&S 2공장 MES 접속정보 통합 설정
// 서버·계정·비밀번호·DB 이름을 한 번 넣으면 웹·PDA·리포트·현장 접속 파일을 저장소의 각 자리에 한꺼번에 만든다 (ConnFiles.cs).
// 덮어쓰기 전 기존 파일은 bin\backup\<일시>\ 에 백업한다. 이 exe·backup 폴더는 SVN 에 올리지 않고 운영 서버에 두지 않는다.
// 불러오기는 저장소 폴더의 기존 파일에서 값을 채운다. 비밀번호는 채우지 않는다.
//
// 빌드: build.ps1  (01.Office\App_Code\ItsSecurity.cs 를 함께 컴파일해 bin\CONN_CONFIG.exe 로 만든다)
using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Windows.Forms;

public class ConnConfigForm : Form
{
    TextBox txtAddr, txtInner, txtPort, txtUser, txtPw, txtPw2, txtWebDb, txtPdaDb;
    // 파일마다 만들 폴더 (ConnFiles 순번: 웹·PDA·리포트·현장1·현장2). 기본값 = 저장소의 각 자리.
    // 바꾼 폴더만 bin\CONN_CONFIG.paths.txt 에 저장한다 (비밀번호 없음)
    TextBox[] txtDir = new TextBox[5];
    static string repoDir = Path.GetFullPath(Path.Combine(AppDomain.CurrentDomain.BaseDirectory, @"..\.."));
    static string pathsFile = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "CONN_CONFIG.paths.txt");
    // 현장 파일의 program_title·message_title: ITSLIB 가 읽기만 하고 쓰는 화면이 없어 칸은 숨기고, 불러온 값(없으면 기본값)을 그대로 넣는다
    string prgTitle = "ITSCO PROGRAM", msgTitle = "ITSCO MESSAGE";
    Label lblStatus;
    static string exeDir = AppDomain.CurrentDomain.BaseDirectory;

    [STAThread]
    static void Main()
    {
        // 접속 시험에 쓰는 MySql.Data.dll 은 웹 Bin 에서 찾는다 (저장소 09.CONN_CONFIG\bin 기준 ..\..\01.Office\Bin)
        AppDomain.CurrentDomain.AssemblyResolve += (s, e) =>
        {
            string name = new AssemblyName(e.Name).Name + ".dll";
            foreach (string p in new[] { Path.Combine(exeDir, name), Path.Combine(exeDir, @"..\..\01.Office\Bin\" + name), Path.Combine(exeDir, @"..\Bin\" + name) })
                if (File.Exists(p)) return Assembly.LoadFrom(p);
            return null;
        };
        Application.EnableVisualStyles();
        Application.Run(new ConnConfigForm());
    }

    public ConnConfigForm()
    {
        Text = "S&S 2공장 MES 접속정보 설정";
        FormBorderStyle = FormBorderStyle.FixedSingle;
        MaximizeBox = false;
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(560, 670);
        Font = new Font("Malgun Gothic", 9.5f);
        BackColor = Color.White;

        Label head = new Label();
        head.Text = "웹 · PDA · 리포트 · 현장 접속정보";
        head.BackColor = Color.FromArgb(46, 84, 150);
        head.ForeColor = Color.White;
        head.Font = new Font("Malgun Gothic", 12f);
        head.TextAlign = ContentAlignment.MiddleCenter;
        head.SetBounds(10, 10, 540, 40);
        Controls.Add(head);

        int y = 64;
        Section("DB 서버", y); y += 26;
        txtAddr = Row("현장 PC 용 주소", y, 250);
        Small("포트", 375, y); txtPort = Box(430, y, 120); txtPort.Text = "33061"; y += 32;
        txtInner = Row("서버 안 주소", y, 250); txtInner.Text = "localhost";
        Label hint = new Label(); hint.Text = "웹·PDA·리포트용"; hint.ForeColor = Color.DimGray; hint.SetBounds(380, y + 3, 170, 22); Controls.Add(hint); y += 32;
        txtUser = Row("계정", y, 250); y += 32;
        txtPw = Row("비밀번호", y, 250); txtPw.UseSystemPasswordChar = true; y += 32;
        txtPw2 = Row("비밀번호 확인", y, 250); txtPw2.UseSystemPasswordChar = true; y += 40;

        Section("DB 이름", y); y += 26;
        txtWebDb = Row("웹·리포트·현장", y, 160);
        Small("PDA", 300, y); txtPdaDb = Box(355, y, 160); y += 40;

        Section("만들 폴더 (비워 두면 그 파일은 만들지 않음)", y);
        Button def = Btn("기본값", 475, y - 3, 75, 25); def.Click += (s, e) => { SetDefaultDirs(); SaveDirs(); };
        y += 26;
        for (int i = 0; i < txtDir.Length; i++)
        {
            int k = i;
            txtDir[i] = Row(ConnFiles.LABELS[i], y, 340);
            Button pick = Btn("찾기", 475, y - 1, 75, 27); pick.Click += (s, e) => PickDir(k);
            y += 32;
        }
        y += 8;
        LoadDirs();

        Button load = Btn("불러오기", 10, y, 130, 46); load.Click += (s, e) => LoadValues();
        Button test = Btn("접속 시험", 148, y, 130, 46); test.Click += (s, e) => TestConnection();
        Button save = Btn("파일 만들기", 286, y, 170, 46); save.Font = new Font("Malgun Gothic", 10f, FontStyle.Bold); save.Click += (s, e) => SaveAll();
        Button close = Btn("닫기", 464, y, 86, 46); close.Click += (s, e) => Close(); y += 56;

        lblStatus = new Label();
        lblStatus.SetBounds(10, y, 540, 60);
        lblStatus.ForeColor = Color.DimGray;
        Controls.Add(lblStatus);

        // 정해진 폴더에 기존 파일이 있으면 값을 바로 불러온다
        LoadValues();
    }

    // ------------------------------------------------------------ 만들 폴더
    string FileName(int i) { return Path.GetFileName(ConnFiles.ALL_FILES[i]); }

    void SetDefaultDirs()
    {
        for (int i = 0; i < txtDir.Length; i++) txtDir[i].Text = Path.GetDirectoryName(Path.Combine(repoDir, ConnFiles.ALL_FILES[i]));
    }

    void LoadDirs()
    {
        SetDefaultDirs();
        if (!File.Exists(pathsFile)) return;
        foreach (string line in File.ReadAllLines(pathsFile, System.Text.Encoding.UTF8))
        {
            int eq = line.IndexOf('=');
            if (eq < 0) continue;
            int i = Array.IndexOf(ConnFiles.KEYS, line.Substring(0, eq).Trim());
            if (i >= 0) txtDir[i].Text = line.Substring(eq + 1).Trim();
        }
    }

    void SaveDirs()
    {
        var lines = new List<string>();
        for (int i = 0; i < txtDir.Length; i++) lines.Add(ConnFiles.KEYS[i] + "=" + txtDir[i].Text.Trim());
        File.WriteAllLines(pathsFile, lines.ToArray(), new System.Text.UTF8Encoding(false));
    }

    // 파일 경로 5개 (폴더 + 정해진 파일 이름, 빈 칸은 "")
    string[] Paths()
    {
        string[] p = new string[txtDir.Length];
        for (int i = 0; i < p.Length; i++)
        {
            string d = txtDir[i].Text.Trim();
            p[i] = d == "" ? "" : Path.Combine(d, FileName(i));
        }
        return p;
    }

    void PickDir(int i)
    {
        using (FolderBrowserDialog d = new FolderBrowserDialog())
        {
            d.Description = ConnFiles.LABELS[i] + " — " + FileName(i) + " 를 만들 폴더";
            if (Directory.Exists(txtDir[i].Text)) d.SelectedPath = txtDir[i].Text;
            if (d.ShowDialog(this) != DialogResult.OK) return;
            txtDir[i].Text = d.SelectedPath;
            SaveDirs();
        }
    }

    void Section(string text, int y)
    {
        Label l = new Label();
        l.Text = "■ " + text;
        l.Font = new Font("Malgun Gothic", 9.5f, FontStyle.Bold);
        l.SetBounds(10, y, 540, 22);
        Controls.Add(l);
    }

    TextBox Row(string label, int y, int width)
    {
        Label l = new Label();
        l.Text = label;
        l.TextAlign = ContentAlignment.MiddleRight;
        l.SetBounds(10, y, 110, 25);
        Controls.Add(l);
        return Box(125, y, width);
    }

    void Small(string label, int x, int y)
    {
        Label l = new Label();
        l.Text = label;
        l.TextAlign = ContentAlignment.MiddleRight;
        l.SetBounds(x, y, 50, 25);
        Controls.Add(l);
    }

    TextBox Box(int x, int y, int width)
    {
        TextBox t = new TextBox();
        t.SetBounds(x, y, width, 25);
        Controls.Add(t);
        return t;
    }

    Button Btn(string text, int x, int y, int w, int h)
    {
        Button b = new Button();
        b.Text = text;
        b.SetBounds(x, y, w, h);
        b.FlatStyle = FlatStyle.System;
        Controls.Add(b);
        return b;
    }

    ConnValues Values()
    {
        ConnValues v = new ConnValues();
        v.Addr = txtAddr.Text.Trim(); v.InnerAddr = txtInner.Text.Trim(); v.Port = txtPort.Text.Trim(); v.User = txtUser.Text.Trim(); v.Password = txtPw.Text;
        v.WebDb = txtWebDb.Text.Trim(); v.PdaDb = txtPdaDb.Text.Trim();
        v.ProgramTitle = prgTitle; v.MessageTitle = msgTitle;
        return v;
    }

    // ------------------------------------------------------------ 불러오기
    // 위에 정한 폴더들의 기존 파일에서 값을 채운다
    void LoadValues()
    {
        try
        {
            ConnValues v = Values();
            List<string> read = ConnFiles.LoadFrom(Paths(), v);
            if (read.Count == 0) { Msg("정한 폴더에 기존 접속 파일이 없습니다. 값을 넣고 [파일 만들기] 를 누르세요.", false); return; }
            txtAddr.Text = v.Addr; txtInner.Text = v.InnerAddr; txtPort.Text = v.Port; txtUser.Text = v.User; txtWebDb.Text = v.WebDb; txtPdaDb.Text = v.PdaDb;
            prgTitle = v.ProgramTitle; msgTitle = v.MessageTitle;
            txtPw.Text = ""; txtPw2.Text = "";
            Msg("불러옴: " + string.Join(", ", read.ToArray()) + "\n비밀번호는 다시 입력하세요.", false);
        }
        catch (Exception ex)
        {
            Msg("불러오지 못했습니다: " + ex.Message, true);
        }
    }

    // ------------------------------------------------------------ 파일 만들기
    void SaveAll()
    {
        ConnValues v = Values();
        string err = ConnFiles.Check(v);
        if (err != null) { Msg(err, true); return; }
        if (txtPw.Text != txtPw2.Text) { Msg("비밀번호와 확인 값이 다릅니다.", true); return; }
        string[] paths = Paths();
        var list = new List<string>();
        for (int i = 0; i < paths.Length; i++)
        {
            if (paths[i] == "") continue;
            if (!Directory.Exists(Path.GetDirectoryName(paths[i]))) { Msg(ConnFiles.LABELS[i] + " 폴더가 없습니다: " + Path.GetDirectoryName(paths[i]), true); return; }
            list.Add(paths[i]);
        }
        if (list.Count == 0) { Msg("만들 폴더를 하나 이상 정하세요.", true); return; }
        // 각 폴더에 바로 덮어쓴다. 기존 파일은 bin\backup\<일시>\<파일키>\ 에 백업
        if (MessageBox.Show(this, "아래 파일을 새 값으로 덮어씁니다. 기존 파일은 백업해 둡니다.\n\n" + string.Join("\n", list.ToArray()) + "\n\n계속할까요?",
                "파일 만들기", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
        SaveDirs();
        string backup = Path.Combine(exeDir, @"backup\" + DateTime.Now.ToString("yyyyMMdd_HHmmss"));
        try
        {
            List<string> done = ConnFiles.WriteAll(v, paths, backup);
            Msg("만들었습니다 (" + done.Count + "개). 기존 파일 백업: " + backup + "\n되돌릴 필요가 없으면 backup 폴더는 지우세요 (비밀번호가 들어 있음).", false);
        }
        catch (Exception ex)
        {
            Msg("만들지 못했습니다: " + ex.Message, true);
        }
    }

    // ------------------------------------------------------------ 접속 시험 (접속만 하고 아무것도 바꾸지 않는다)
    // 이 exe 를 돌리는 PC 에서 붙는 것이므로 현장 PC 용 주소로 시험한다 (서버 안 주소는 서버에서만 통한다)
    void TestConnection()
    {
        ConnValues v = Values();
        string err = ConnFiles.Check(v);
        if (err != null) { Msg(err, true); return; }
        Cursor = Cursors.WaitCursor;
        var result = new List<string>();
        try
        {
            Type t = Type.GetType("MySql.Data.MySqlClient.MySqlConnection, MySql.Data");
            if (t == null) { Msg("MySql.Data.dll 을 찾지 못했습니다 (01.Office\\Bin).", true); return; }
            foreach (string db in new[] { v.WebDb, v.PdaDb })
            {
                try
                {
                    using (var conn = (System.Data.IDbConnection)Activator.CreateInstance(t, ConnFiles.ConnString(v.Addr, v, db) + ";Connection Timeout=5"))
                    {
                        conn.Open();
                        result.Add(db + " 성공");
                    }
                }
                catch (Exception ex)
                {
                    Exception e = ex.InnerException ?? ex;
                    result.Add(db + " 실패 (" + e.Message + ")");
                }
            }
            Msg("접속 시험(현장 PC 용 주소): " + string.Join(" / ", result.ToArray()), result.Exists(r => r.Contains("실패")));
        }
        finally
        {
            Cursor = Cursors.Default;
        }
    }

    void Msg(string text, bool error)
    {
        lblStatus.Text = text;
        lblStatus.ForeColor = error ? Color.Firebrick : Color.DimGray;
    }
}
