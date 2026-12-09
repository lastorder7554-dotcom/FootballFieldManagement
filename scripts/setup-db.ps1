<#
.SYNOPSIS
  Cai dat CSDL cho FootballFieldManagement tren may moi (XAMPP/MariaDB).

.DESCRIPTION
  1. Tim mariadb.exe / mysql.exe (mac dinh C:\xampp\mysql\bin).
  2. Import database\database.sql (tao DB quan_ly_san_bong, khong DROP, chay lai an toan).
  3. Tao user football_app voi mat khau ngau nhien, chi co quyen SELECT/INSERT/UPDATE/DELETE tren quan_ly_san_bong.*
  4. Tao src\main\resources\database.properties (file nay bi .gitignore, khong dua len Git).

  Khong sua cau hinh XAMPP, khong doi mat khau root.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\scripts\setup-db.ps1
  powershell -ExecutionPolicy Bypass -File .\scripts\setup-db.ps1 -Port 3307 -RootPassword "matkhau"
  powershell -ExecutionPolicy Bypass -File .\scripts\setup-db.ps1 -DryRun
#>
param(
    [string]$BinDir = "C:\xampp\mysql\bin",
    [string]$DbHost = "127.0.0.1",
    [int]$Port = 3306,
    [string]$RootUser = "root",
    [string]$RootPassword = "",
    [switch]$SkipAppUser,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$projectRoot = Split-Path -Parent $PSScriptRoot
$sqlFile = Join-Path $projectRoot "database\database.sql"
$propsFile = Join-Path $projectRoot "src\main\resources\database.properties"

function Step($m) { Write-Host "==> $m" -ForegroundColor Green }
function Fail($m) { Write-Host "LOI: $m" -ForegroundColor Red; exit 1 }

# 1. Tim cong cu client
$client = $null
foreach ($n in @("mariadb.exe", "mysql.exe")) {
    $p = Join-Path $BinDir $n
    if (Test-Path $p) { $client = $p; break }
}
if (-not $client) {
    foreach ($n in @("mariadb", "mysql")) {
        $cmd = Get-Command $n -ErrorAction SilentlyContinue
        if ($cmd) { $client = $cmd.Source; break }
    }
}
if (-not $client) { Fail "Khong tim thay mariadb.exe/mysql.exe. Dung tham so -BinDir tro toi thu muc mysql\bin cua XAMPP." }
if (-not (Test-Path $sqlFile)) { Fail "Khong thay $sqlFile" }
Step "Dung client: $client (may chu ${DbHost}:$Port)"

$baseArgs = @("-h", $DbHost, "-P", $Port, "-u", $RootUser, "--default-character-set=utf8mb4")
if ($RootPassword -ne "") { $baseArgs += "--password=$RootPassword" }

if ($DryRun) {
    Step "[DryRun] Se import $sqlFile"
    if (-not $SkipAppUser) { Step "[DryRun] Se tao user football_app va ghi $propsFile" }
    exit 0
}

# 2. Kiem tra ket noi
& $client @baseArgs -e "SELECT VERSION();" | Out-Null
if ($LASTEXITCODE -ne 0) { Fail "Khong ket noi duoc MariaDB tai ${DbHost}:$Port. Hay bat MySQL trong XAMPP, kiem tra cong va mat khau root (-RootPassword)." }

# 3. Import database.sql
Step "Import database\database.sql ..."
$cmdLine = '"{0}" {1} < "{2}"' -f $client, (($baseArgs | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' '), $sqlFile
cmd /c $cmdLine
if ($LASTEXITCODE -ne 0) { Fail "Import database.sql that bai." }

$tables = & $client @baseArgs -N -B -e "SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='quan_ly_san_bong'"
Step "Da co $($tables.Trim()) bang trong quan_ly_san_bong (du kien 10)."

if ($SkipAppUser) {
    Step "Bo qua tao user football_app (-SkipAppUser). Hay tu tao database.properties tu file .example."
    exit 0
}

# 4. Tao user rieng cho ung dung (mat khau chi gom chu va so)
$chars = "ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789"
$bytes = New-Object byte[] 24
[System.Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
$pwd = -join ($bytes | ForEach-Object { $chars[$_ % $chars.Length] })

$sql = @"
CREATE USER IF NOT EXISTS 'football_app'@'127.0.0.1' IDENTIFIED BY '$pwd';
ALTER USER 'football_app'@'127.0.0.1' IDENTIFIED BY '$pwd';
GRANT SELECT, INSERT, UPDATE, DELETE ON quan_ly_san_bong.* TO 'football_app'@'127.0.0.1';
CREATE USER IF NOT EXISTS 'football_app'@'localhost' IDENTIFIED BY '$pwd';
ALTER USER 'football_app'@'localhost' IDENTIFIED BY '$pwd';
GRANT SELECT, INSERT, UPDATE, DELETE ON quan_ly_san_bong.* TO 'football_app'@'localhost';
FLUSH PRIVILEGES;
"@
Step "Tao user football_app (quyen gioi han) ..."
$sql | & $client @baseArgs
if ($LASTEXITCODE -ne 0) { Fail "Khong tao duoc user football_app." }

# 5. Ghi database.properties
$props = @"
# Cau hinh JDBC cuc bo - duoc tao boi scripts/setup-db.ps1 (da nam trong .gitignore, KHONG day len Git)
db.driver=org.mariadb.jdbc.Driver
db.url=jdbc:mariadb://${DbHost}:$Port/quan_ly_san_bong?useUnicode=true&characterEncoding=UTF-8
db.username=football_app
db.password=$pwd
app.db.test.enabled=true
"@
[System.IO.File]::WriteAllText($propsFile, $props, (New-Object System.Text.UTF8Encoding($false)))
Step "Da ghi $propsFile"

Write-Host ""
Write-Host "HOAN TAT. Buoc tiep theo: Eclipse -> Import Existing Maven Projects -> Maven > Update Project -> chay tren Tomcat 9 (JDK 17)." -ForegroundColor Cyan
Write-Host "Tai khoan thu nghiem: admin/Admin@123, staff01/Staff@123, khachhang01/Customer@123 (chi dung khi phat trien)." -ForegroundColor Cyan
