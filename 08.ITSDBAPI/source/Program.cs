using System.Data;
using System.Xml;
using ItsDbApi;
using Microsoft.AspNetCore.Diagnostics;

var builder = WebApplication.CreateBuilder(args);

// S&S 2공장: IIS 8024 사이트의 하위 애플리케이션(/ITSDBAPI)으로 실행한다 (Windows 서비스 아님).
// 주소·포트는 IIS 가 정하므로 Kestrel 설정을 두지 않는다. 로컬 시험은 dotnet run.

builder.Services.AddSingleton<DbExecutor>();

var app = builder.Build();

var apiKey = app.Configuration["ApiKey"];
if (string.IsNullOrEmpty(apiKey))
    throw new InvalidOperationException("ApiKey must be set in appsettings.json (or environment) before starting.");

app.Logger.LogInformation("ItsDbApi starting up.");

// Catches anything that escapes the try/catch below - e.g. DbExecutor's constructor
// (DI-resolved as a handler parameter, so it can throw before the handler body even
// runs, such as when a config file isn't found at the resolved path) - so a failure
// always comes back as a readable JSON error instead of a bare empty 500.
app.UseExceptionHandler(errApp =>
{
    errApp.Run(async context =>
    {
        var feature = context.Features.Get<IExceptionHandlerFeature>();
        // 예외 내용은 서버 기록에만 남긴다
        if (feature?.Error != null)
            app.Logger.LogError(feature.Error, "Unhandled exception.");
        context.Response.ContentType = "application/json";
        context.Response.StatusCode = StatusCodes.Status500InternalServerError;
        await context.Response.WriteAsJsonAsync(new { error = "서버 오류가 발생했습니다." });
    });
});

app.MapPost("/api/db/execute", async (HttpRequest httpRequest, DbExecutor executor, ILogger<Program> logger) =>
{
    if (!httpRequest.Headers.TryGetValue("X-API-Key", out var providedKey) || providedKey != apiKey)
    {
        logger.LogWarning("Rejected request from {RemoteIp}: missing/invalid API key.", httpRequest.HttpContext.Connection.RemoteIpAddress);
        return Results.StatusCode(StatusCodes.Status401Unauthorized);
    }

    ExecuteRequest? body;
    try
    {
        body = await httpRequest.ReadFromJsonAsync<ExecuteRequest>();
    }
    catch (Exception)
    {
        return Results.BadRequest(new { error = "invalid request body" });
    }

    if (body is null || string.IsNullOrWhiteSpace(body.Sql))
        return Results.BadRequest(new { error = "sql is required" });

    // 기본 DB 외에는 appsettings.json 의 AllowedDatabases 에 있는 DB 만
    var database = (body.Database ?? "").Trim();
    if (database != "")
    {
        var allowed = app.Configuration.GetSection("AllowedDatabases").Get<string[]>() ?? Array.Empty<string>();
        if (!allowed.Any(d => string.Equals(d, database, StringComparison.OrdinalIgnoreCase)))
        {
            logger.LogWarning("[{RemoteIp}] Rejected database: {Database}", httpRequest.HttpContext.Connection.RemoteIpAddress, database);
            return Results.Json(new { error = "허용되지 않는 요청입니다." }, statusCode: StatusCodes.Status400BadRequest);
        }
    }

    // 실행 전 SQL 형식 검사 (SqlGuardMode). mssql 요청은 기록만 한다.
    if (string.Equals(body.Engine, "mssql", StringComparison.OrdinalIgnoreCase))
    {
        logger.LogInformation("[{RemoteIp}] mssql request (not checked).", httpRequest.HttpContext.Connection.RemoteIpAddress);
    }
    else
    {
        var guardReason = SqlGuard.Check(body.Sql);
        if (guardReason != null)
        {
            var block = string.Equals(app.Configuration["SqlGuardMode"], "Block", StringComparison.OrdinalIgnoreCase);
            logger.LogWarning("[{RemoteIp}] SqlGuard {Action}: {Reason}", httpRequest.HttpContext.Connection.RemoteIpAddress, block ? "BLOCK" : "DETECT", guardReason);
            if (block)
                return Results.Json(new { error = "허용되지 않는 요청입니다." }, statusCode: StatusCodes.Status400BadRequest);
        }
    }

    // Full SQL (incl. parameter blob) only when VerboseLogging is turned on in
    // appsettings.json - it carries business data, so leave this off outside a
    // deliberate migration-verification window.
    if (app.Configuration.GetValue<bool>("VerboseLogging"))
        logger.LogInformation("[{RemoteIp}] {Engine}: {Sql}", httpRequest.HttpContext.Connection.RemoteIpAddress, body.Engine, body.Sql);
    else
        logger.LogInformation("Executing {Engine} query, {Length} chars, timeout {Timeout}s.", body.Engine, body.Sql.Length, body.TimeoutSeconds);

    try
    {
        var ds = executor.Execute(body.Engine, body.Sql, body.TimeoutSeconds, database);
        using var sw = new StringWriter();
        ds.WriteXml(sw, XmlWriteMode.WriteSchema);
        return Results.Text(sw.ToString(), "application/xml");
    }
    catch (Exception ex)
    {
        // DB 오류 원문은 서버 기록에만 남긴다
        logger.LogError(ex, "Query execution failed.");
        return Results.Json(new { error = DbErrorMessage.ToClient(ex) }, statusCode: StatusCodes.Status500InternalServerError);
    }
});

app.MapGet("/api/db/health", () => Results.Ok(new { status = "ok" }));

app.Run();
