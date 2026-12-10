namespace ItsDbApi;

/// <summary>
/// Request body for POST /api/db/execute. "Sql" is the already-fully-built SQL string
/// that ItsMaria.Get()/ItsMssql.Get() produce today (e.g. "CALL COMCALLC(...);" or a raw
/// SELECT/INSERT/UPDATE) — the server does not construct or validate it, only executes it.
/// </summary>
public sealed class ExecuteRequest
{
    public string Engine { get; set; } = "maria"; // "maria" | "mssql"
    public string Sql { get; set; } = "";
    public int TimeoutSeconds { get; set; } = 300;
    // 비우면 ITS_CONFIG_MARIA.xml 의 DB. 값이 있으면 appsettings.json 의 AllowedDatabases 에 있어야 한다
    public string Database { get; set; } = "";
}
