# Independent Windows watchdog for CAT. Run in a second PowerShell process.
# Logs continue when the browser or CAT JVM no longer responds.
param(
    [string]$HostAddress = "127.0.0.1",
    [int]$Port = 8080,
    [int]$IntervalSeconds = 2,
    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"
if (-not $OutputPath) {
    $OutputPath = Join-Path (Split-Path $PSScriptRoot -Parent) "logs\cat-os-monitor.tsv"
}
$folder = Split-Path $OutputPath -Parent
if ($folder -and -not (Test-Path $folder)) {
    New-Item -ItemType Directory -Force -Path $folder | Out-Null
}
function Test-CatPort {
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $async = $client.BeginConnect($HostAddress, $Port, $null, $null)
        return $async.AsyncWaitHandle.WaitOne(900, $false) -and $client.Connected
    } catch {
        return $false
    } finally {
        $client.Close()
    }
}
function Test-CatHttp {
    $request = [System.Net.WebRequest]::Create("http://$HostAddress" + ":$Port/api/program/features")
    $request.Timeout = 900
    $request.ReadWriteTimeout = 900
    try {
        $response = $request.GetResponse()
        try {
            return ([int]$response.StatusCode -eq 200)
        } finally {
            $response.Close()
        }
    } catch {
        return $false
    }
}
function Write-Sample([string]$kind, [string]$details) {
    $line = "$(Get-Date -Format o)`t$kind`t$details"
    [System.IO.File]::AppendAllText($OutputPath, $line + [Environment]::NewLine,
        [System.Text.Encoding]::UTF8)
}
Write-Sample "START" "pid=$PID host=$HostAddress port=$Port"
while ($true) {
    try {
        $tcpReachable = Test-CatPort
        $httpResponsive = if ($tcpReachable) { Test-CatHttp } else { $false }
        $matches = @(Get-Process -ErrorAction SilentlyContinue | Where-Object {
            $_.ProcessName -match '^(java|javaw|stockfish.*|lc0|plenty.*|berserk.*)$'
        })
        $processes = @($matches | ForEach-Object {
            $name = $_.ProcessName -replace '[,\s\t]', '_'
            $cpu = if ($null -eq $_.CPU) { -1 } else { [math]::Round($_.CPU, 1) }
            "$name/$($_.Id)/$([math]::Round($_.WorkingSet64 / 1MB, 0))/$cpu"
        })
        $totalMb = ($matches | Measure-Object -Property WorkingSet64 -Sum).Sum / 1MB
        Write-Sample "SAMPLE" "tcpReachable=$tcpReachable httpResponsive=$httpResponsive processCount=$($matches.Count) totalProcessWorkingSetMB=$([math]::Round($totalMb, 0)) processes=$($processes -join ',')"
    } catch {
        Write-Sample "ERROR" ($_.Exception.GetType().Name)
    }
    Start-Sleep -Seconds ([math]::Max(1, $IntervalSeconds))
}
