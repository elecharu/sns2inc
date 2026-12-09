using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.IO;
using System.Data;
using MySql.Data.MySqlClient;
using System.Reflection;

public static class ItsMaria
{
    public static string Addr = "";
    public static string Port = "";
    public static string DbName = "";
    public static string User = "";
    public static string Pass = "";
    public static string ConnString
    {
        get
        {
            // DB 접속정보는 ITS_CONFIG.exe 로 만든 ITS_CONFIG_MARIA.xml(암호화) 하나로만 관리한다
            if (!ITSIF_INTERFACE.Config.UseMariaXml)
            {
                throw new System.IO.FileNotFoundException(ITSIF_INTERFACE.Config.MARIA_XML + " 이 없습니다. ITS_CONFIG.exe 로 MariaDB 접속정보를 저장하세요.");
            }

            ITSIF_INTERFACE.Config.ReadMariaXml(out Addr, out Port, out User, out Pass, out DbName);
            return String.Format("server={0};port={1};uid={2};pwd={3};database={4}", Addr, Port, User, Pass, DbName);
        }
    }
    private static string _ProcName = "";
    private static string _CallType = "";
    private static Dictionary<string, string> _OneParams = null;
    private static Dictionary<string, StringBuilder> _ListParams = null;

    public static void Set(string procName, string callType)
    {
        _ProcName = procName;
        _CallType = callType;

        _OneParams = new Dictionary<string, string>();
        _ListParams = new Dictionary<string, StringBuilder>();

        _OneParams.Add("CALLEMP", "");
        _OneParams.Add("CALLPRG", "");
        _OneParams.Add("CALLHOST", "");
        _OneParams.Add("CALLIP", "");
        _OneParams.Add("CALLMAC", "");
    }

    public static void AddOne(string name, object value)
    {
        if (value.ToString().ToUpper() == "TRUE") value = "Y";
        if (value.ToString().ToUpper() == "FALSE") value = "N";

        int point = value.ToString().IndexOf("•");
        if (point > -1)
        {
            value = value.ToString().Substring(0, point);
        }

        if (_OneParams.Keys.Contains(name.ToUpper()))
        {
            _OneParams[name.ToUpper()] = value.ToString();
        }
        else
        {
            _OneParams.Add(name.ToUpper(), value.ToString());
        }
    }
    public static void AddList(string name, object value)
    {
        if (value.ToString().ToUpper() == "TRUE") value = "Y";
        if (value.ToString().ToUpper() == "FALSE") value = "N";

        int point = value.ToString().IndexOf("•");
        if (point > -1)
        {
            value = value.ToString().Substring(0, point);
        }

        StringBuilder sb = null;
        if (_ListParams.Keys.Contains(name.ToUpper()))
        {
            sb = _ListParams[name.ToUpper()];
        }
        else
        {
            sb = new StringBuilder();
            _ListParams.Add(name.ToUpper(), sb);
        }
        sb.Append(value.ToString() + "»");
    }

    public static bool IsError = false;
    public static string ErrMessage = "";
    public static string DebugMessage = "";
    public static DataSet Call()
    {
        return _Query(Get(), ConnString, 300);
    }
    public static DataSet Call(int timeout)
    {
        return _Query(Get(), ConnString, timeout);
    }
    public static DataSet Call(string addr, string port, string user, string pass, string dbName, int timeout)
    {
        string connString = String.Format("server={0};port={1};uid={2};pwd={3};database={4}", addr, port, user, pass, dbName);
        return _Query(Get(), connString, timeout);
    }
    public static DataSet Query(string query)
    {
        return _Query(query, ConnString, 300);
    }
    public static DataSet Query(string query, int timeout)
    {
        return _Query(query, ConnString, timeout);
    }
    public static DataSet Query(string query, string addr, string port, string user, string pass, string dbName, int timeout)
    {
        string connString = String.Format("server={0};port={1};uid={2};pwd={3};database={4}", addr, port, user, pass, dbName);
        return _Query(query, connString, timeout);
    }
    private static DataSet _Query(string query, string connString, int timeout)
    {
        IsError = false;
        ErrMessage = "";
        DebugMessage = "";

        DataSet ds = new DataSet();
        if (connString == "" || ItsMaria.Addr == "ERROR")
        {
            DataTable dt = new DataTable();
            ds.Tables.Add(dt);

            IsError = true;
            ErrMessage = "Client: connString is empty !!";
            return ds;
        }

        MySqlConnection mariaConn = new MySqlConnection(connString);

        try
        {
            mariaConn.Open();

            MySqlCommand mariaCmd = new MySqlCommand();
            mariaCmd.Connection = mariaConn;
            mariaCmd.CommandText = query;
            mariaCmd.CommandType = CommandType.Text;
            mariaCmd.CommandTimeout = timeout;

            MySqlDataAdapter mariaAdapter = new MySqlDataAdapter(mariaCmd);
            mariaAdapter.Fill(ds);

            // 마지막 결과가 빈 테이블이면 Rows[0] 에서 예외가 나 정상 호출이 오류로 처리되던 문제 방지
            if (ds.Tables.Count > 0 && ds.Tables[ds.Tables.Count - 1].Rows.Count > 0 && ds.Tables[ds.Tables.Count - 1].Rows[0][0].ToString() == "_ERR_")
            {
                IsError = true;
                ErrMessage = ds.Tables[ds.Tables.Count - 1].Rows[0][1].ToString();
                DebugMessage = ds.Tables[ds.Tables.Count - 1].Rows[0][2].ToString();
            }
            else if (ds.Tables.Count > 0)
            {
                try
                {
                    DebugMessage = ds.Tables[ds.Tables.Count - 1].Rows[0][2].ToString();
                }
                catch { }
            }

            mariaConn.Close();
            return ds;
        }
        catch(Exception ex)
        {
            try
            {
                mariaConn.Close();
            }
            catch { }

            DataTable dt = new DataTable();
            ds.Tables.Add(dt);

            IsError = true;
            ErrMessage = "Client: " + ex.Message;
            return ds;
        }
    }

    public static string Get()
    {
        StringBuilder sb = new StringBuilder();
        sb.AppendLine("CALL COMCALLC ('" + _ProcName + "', '" + _CallType + "', 'Y',");

        StringBuilder param = new StringBuilder();
        param.Append("┃");
        foreach(string name in _OneParams.Keys)
        {
            param.Append(name + "»" + _OneParams[name] + "┃");
        }

        foreach(string name in _ListParams.Keys)
        {
            param.Append(name + "»" + _ListParams[name] + "┃");
        }

        sb.Append("'" + param.ToString() + "'");
        sb.Append(");");
        return sb.ToString();
    }
}
