# ITSDBAPI 키 생성 + 암호화 도구
#   - 키를 새로 만들거나(기본), 이미 있는 키를 넣으면 암호화만 합니다.
#   - 서버 appsettings.json 에 넣을 줄(원문)과, ITS_CONFIG_API.xml(암호화) 을 만들어 줍니다.
#
# 사용:  MakeApiConfig.bat 더블클릭   또는
#        powershell -File MakeApiConfig.ps1 [-Url http://서버IP:8080] [-ApiKey 기존키] [-OutDir 저장폴더]
param(
    [string]$Url,
    [string]$ApiKey,
    [string]$OutDir
)
$ErrorActionPreference = 'Stop'

# ITS 공용 DES 암호화 (ItsSecurity.EncDES 와 동일: 키 = IV = 8바이트 고정값, Base64)
$DesKey = [Text.Encoding]::UTF8.GetBytes('***')
function EncDES([string]$s) {
    $des = New-Object Security.Cryptography.DESCryptoServiceProvider
    $des.Key = $DesKey; $des.IV = $DesKey
    $bytes = [Text.Encoding]::UTF8.GetBytes($s)
    $enc = $des.CreateEncryptor().TransformFinalBlock($bytes, 0, $bytes.Length)
    [Convert]::ToBase64String($enc)
}
function DecDES([string]$s) {
    $des = New-Object Security.Cryptography.DESCryptoServiceProvider
    $des.Key = $DesKey; $des.IV = $DesKey
    $bytes = [Convert]::FromBase64String($s)
    [Text.Encoding]::UTF8.GetString($des.CreateDecryptor().TransformFinalBlock($bytes, 0, $bytes.Length))
}

# 1) 키 준비 (없으면 새로 생성: 무작위 48바이트 -> 64자)
if ([string]::IsNullOrWhiteSpace($ApiKey)) {
    $b = New-Object byte[] 48
    [Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($b)
    $ApiKey = [Convert]::ToBase64String($b).Replace('+', '-').Replace('/', '_')
    $made = '새로 생성'
} else {
    $ApiKey = $ApiKey.Trim()
    $made = '입력한 키 사용'
}

# 2) 서버 주소 준비
if ([string]::IsNullOrWhiteSpace($Url)) {
    $Url = Read-Host '서버 주소를 입력하세요 (예: http://mes.optisco.com:8024/ITSDBAPI/)'
}
$Url = $Url.Trim()
if ($Url -notmatch '^https?://') { throw '주소는 http:// 또는 https:// 로 시작해야 합니다.' }

# 3) 암호화 + 검증
$encUrl = EncDES $Url
$encKey = EncDES $ApiKey
if ((DecDES $encUrl) -ne $Url -or (DecDES $encKey) -ne $ApiKey) { throw '암호화 검증 실패' }

# 4) ITS_CONFIG_API.xml 저장 (암호문만 저장. 원문 키는 파일로 저장하지 않음)
if ([string]::IsNullOrWhiteSpace($OutDir)) { $OutDir = Join-Path $PSScriptRoot 'out' }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$outFile = Join-Path $OutDir 'ITS_CONFIG_API.xml'
$text = "--url:$encUrl`r`n--apikey:$encKey"
[IO.File]::WriteAllText($outFile, $text, (New-Object Text.UTF8Encoding($false)))
# 현장 PC 용: TMLSTART 가 내려받는 이름(ITS_CONFIG_MARIA.xml)으로도 저장 (DB 접속정보 없이 API 주소·키만)
$fieldFile = Join-Path $OutDir 'ITS_CONFIG_MARIA.xml'
[IO.File]::WriteAllText($fieldFile, $text, (New-Object Text.UTF8Encoding($false)))

Write-Host ''
Write-Host "=== 완료 ($made) ===" -ForegroundColor Green
Write-Host ''
Write-Host '[1] 서버 appsettings.json 의 ApiKey 에 넣을 값 (원문, 서버에만 보관)' -ForegroundColor Yellow
Write-Host "    `"ApiKey`": `"$ApiKey`","
Write-Host ''
Write-Host '[2] 프로그램용 설정 파일 (암호문)' -ForegroundColor Yellow
Write-Host "    $outFile"
Write-Host "    $fieldFile"
Write-Host '    -> ITS_CONFIG_MARIA.xml 을 서버 /TML/ 폴더의 같은 이름 파일과 바꾸세요 (현장 PC 가 시작할 때 내려받음).'
Write-Host '    -> 개발 PC 는 ITS_CONFIG_API.xml 을 02.Site\AAABIN 에 두세요 (SVN 에 올리지 않음).'
Write-Host ''
Write-Host '[3] 서버 반영: appsettings.json 저장 후 IIS 에서 ITSDBAPI 앱 풀 재생(Recycle)' -ForegroundColor Yellow
Write-Host ''
Write-Host '※ 원문 키를 채팅/메일/SVN 에 올리지 마세요.' -ForegroundColor Red
