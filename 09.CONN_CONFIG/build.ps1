# CONN_CONFIG.exe 빌드 — 웹 App_Code\ItsSecurity.cs 를 함께 컴파일해 bin\CONN_CONFIG.exe 로 만든다.
#   powershell -ExecutionPolicy Bypass -File build.ps1
# .NET Framework 4 (csc v4.0.30319) 만 쓴다. 추가 설치 없음. bin·out 폴더는 SVN 에 올리지 않는다.
$ErrorActionPreference = "Stop"
$Here = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$fw = "C:\Windows\Microsoft.NET\Framework64\v4.0.30319"
$sec = Join-Path $Here "..\01.Office\App_Code\ItsSecurity.cs"
if (-not (Test-Path $sec)) { "ItsSecurity.cs 가 없습니다: $sec"; exit 1 }
$out = Join-Path $Here "bin\CONN_CONFIG.exe"
New-Item -ItemType Directory -Force (Split-Path -Parent $out) | Out-Null
& "$fw\csc.exe" -nologo -codepage:65001 -target:winexe "-out:$out" -r:System.dll -r:System.Data.dll -r:System.Drawing.dll -r:System.Windows.Forms.dll -r:System.Xml.dll "$Here\CONN_CONFIG.cs" "$Here\ConnFiles.cs" $sec
if ($LASTEXITCODE -ne 0) { "빌드 실패"; exit 1 }
"빌드 완료: $out"
