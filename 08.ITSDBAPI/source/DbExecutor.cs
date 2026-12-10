using System.Data;
using Microsoft.Data.SqlClient;
using MySql.Data.MySqlClient;

namespace ItsDbApi;

/// <summary>
/// Executes a verbatim SQL string built client-side by ItsMaria.Get()/ItsMssql.Get()
/// and returns the resulting DataSet. Deliberately does NOT interpret the app-level
/// "_ERR_" sentinel row — that stays a client-side concern in ItsMaria/_Query so the
/// existing IsError/ErrMessage contract is unaffected by this migration.
/// </summary>
public sealed class DbExecutor
{
    private readonly string _mariaConnString;
    private readonly string _mssqlConnString;

    public DbExecutor(IConfiguration config)
    {
        // Resolve relative to the app's own folder, not the process's current directory -
        // a Windows Service's working directory is NOT guaranteed to be the exe's folder
        // (often defaults to System32), which would otherwise make a plain relative path
        // fail to find the config file even though it's sitting right next to the exe.
        var mariaPath = ResolvePath(config["MariaConfigPath"] ?? "ITS_CONFIG_MARIA.xml");
        var mssqlPath = ResolvePath(config["MssqlConfigPath"] ?? "mssql.config");

        _mariaConnString = MariaConfigLoader.LoadConnString(mariaPath);

        // MSSQL is a secondary/legacy path in the client codebase; don't fail
        // server startup if its config isn't deployed on this box.
        try
        {
            _mssqlConnString = MssqlConfigLoader.LoadConnString(mssqlPath);
        }
        catch (FileNotFoundException)
        {
            _mssqlConnString = "";
        }
    }

    private static string ResolvePath(string path) =>
        Path.IsPathRooted(path) ? path : Path.Combine(AppContext.BaseDirectory, path);

    public DataSet Execute(string engine, string sql, int timeoutSeconds) => Execute(engine, sql, timeoutSeconds, "");

    // database 를 주면 같은 서버·계정으로 그 DB 에 접속한다 (허용 여부는 호출하는 쪽에서 확인)
    public DataSet Execute(string engine, string sql, int timeoutSeconds, string database)
    {
        sql = sql.Replace(";;", ";").Replace(";\r\n;", ";");
        if (timeoutSeconds <= 0) timeoutSeconds = 300;

        var ds = new DataSet();

        if (string.Equals(engine, "mssql", StringComparison.OrdinalIgnoreCase))
        {
            if (_mssqlConnString == "")
                throw new InvalidOperationException("MSSQL is not configured on this server.");

            using var conn = new SqlConnection(_mssqlConnString);
            conn.Open();
            using var cmd = new SqlCommand(sql, conn) { CommandType = CommandType.Text, CommandTimeout = timeoutSeconds };
            using var adapter = new SqlDataAdapter(cmd);
            adapter.Fill(ds);
        }
        else
        {
            var connString = _mariaConnString;
            if (!string.IsNullOrWhiteSpace(database))
            {
                var builder = new MySqlConnectionStringBuilder(_mariaConnString) { Database = database.Trim() };
                connString = builder.ConnectionString;
            }
            using var conn = new MySqlConnection(connString);
            conn.Open();
            using var cmd = new MySqlCommand(sql, conn) { CommandType = CommandType.Text, CommandTimeout = timeoutSeconds };
            using var adapter = new MySqlDataAdapter(cmd);
            adapter.Fill(ds);
        }

        return ds;
    }
}
