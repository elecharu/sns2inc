using System.Text;

namespace ItsDbApi;

/// <summary>
/// Mirrors ItsMaria.cs's _SetConn(): line-based file, each "--key:value" line's
/// value is individually DES-decrypted. Same format the WPF clients already read.
/// </summary>
public static class MariaConfigLoader
{
    public static string LoadConnString(string path)
    {
        if (!File.Exists(path))
            throw new FileNotFoundException($"Maria config file not found: {path}");

        string addr = "", port = "", user = "", pass = "", dbName = "";
        foreach (var line in File.ReadAllLines(path, Encoding.UTF8))
        {
            if (line.IndexOf("--addr:") > -1) addr = ItsDes.Decrypt(line.Replace("--addr:", "").Trim());
            else if (line.IndexOf("--port:") > -1) port = ItsDes.Decrypt(line.Replace("--port:", "").Trim());
            else if (line.IndexOf("--user:") > -1) user = ItsDes.Decrypt(line.Replace("--user:", "").Trim());
            else if (line.IndexOf("--password:") > -1) pass = ItsDes.Decrypt(line.Replace("--password:", "").Trim());
            else if (line.IndexOf("--dbname:") > -1) dbName = ItsDes.Decrypt(line.Replace("--dbname:", "").Trim());
        }

        if (addr == "")
            throw new InvalidOperationException($"Maria config file has no --addr: line: {path}");

        return string.Format("server={0};port={1};uid={2};pwd={3};database={4}", addr, port, user, pass, dbName);
    }
}

/// <summary>
/// Mirrors ItsMssql.cs's _SetConn(): whole file is one DES-encrypted blob,
/// '┃'-delimited fields in order [addr, port, dbname, user, pass].
/// </summary>
public static class MssqlConfigLoader
{
    public static string LoadConnString(string path)
    {
        if (!File.Exists(path))
            throw new FileNotFoundException($"Mssql config file not found: {path}");

        string connStr = ItsDes.Decrypt(File.ReadAllText(path));
        string[] parts = connStr.Split('┃');
        if (parts.Length < 5)
            throw new InvalidOperationException($"Mssql config file malformed: {path}");

        string addr = parts[0], port = parts[1], dbName = parts[2], user = parts[3], pass = parts[4];
        return string.Format("Data Source={0},{1};Initial Catalog={2};User ID={3};Password={4};TrustServerCertificate=true;",
            addr, port, dbName, user, pass);
    }
}
