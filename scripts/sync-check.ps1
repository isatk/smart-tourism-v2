# Sync Check Script for Tourist Mini Program
param(
    [string]$Project = "tourist-app",
    [switch]$AutoFix,
    [switch]$Verbose
)

$ErrorActionPreference = "Continue"

$Config = @{
    ProjectName = "tourist-app"
    LocalPath = "C:\Users\Administrator\tourist-admin\tourist-app\"
    RemoteHost = "49.234.51.136"
    SSHKey = "C:\Users\Administrator\.ssh\id_ed25519"
    RequiredAPI = "http://49.234.51.136/api"
    LogPath = "C:\Users\Administrator\tourist-admin\logs\sync.log"
}

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"
    Write-Host $logEntry
    $dir = Split-Path $Config.LogPath -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $Config.LogPath -Value $logEntry
}

function Invoke-SSH {
    param([string]$Command)
    $sshCmd = "ssh -o ConnectTimeout=15 -o StrictHostKeyChecking=no -i `"$($Config.SSHKey)`" root@$($Config.RemoteHost) `"$Command`""
    if ($Verbose) { Write-Host "[SSH] $Command" }
    return Invoke-Expression $sshCmd 2>&1
}

function Test-APIConfig {
    Write-Log "Checking API Config..."
    $apiFile = "$($Config.LocalPath)utils\api.js"
    if (!(Test-Path $apiFile)) {
        Write-Log "API file not found" "ERROR"
        return $false
    }
    
    $content = Get-Content $apiFile -Raw
    if ($content -match "49\.234\.51\.136/api") {
        Write-Log "API Config OK" "INFO"
        return $true
    } else {
        Write-Log "API Config Error" "WARN"
        if ($AutoFix) {
            Write-Log "Auto fixing API Config..." "INFO"
            $content = $content -replace "localhost:3001|api\.wangbnet\.top/api", "49.234.51.136/api"
            Set-Content -Path $apiFile -Value $content
            Write-Log "API Config Fixed" "INFO"
        }
        return $false
    }
}

function Test-APIConnectivity {
    Write-Log "Testing API Connectivity..."
    try {
        $body = '{"username":"admin","password":"admin123"}'
        $response = Invoke-WebRequest -Uri "http://$($Config.RemoteHost)/api/auth/login" -Method POST -Body $body -ContentType "application/json" -TimeoutSec 10 -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Log "API Connectivity OK" "INFO"
            return $true
        }
    } catch {
        Write-Log "API Connectivity Error: $($_.Exception.Message)" "ERROR"
    }
    return $false
}

Write-Log "========== Sync Check Started ==========" "INFO"
Write-Log "Project: $($Config.ProjectName)" "INFO"

$allPassed = $true

if (!(Test-APIConfig)) {
    if (!$AutoFix) {
        Write-Log "Use -AutoFix to fix automatically" "WARN"
    }
}

if (!(Test-APIConnectivity)) {
    $allPassed = $false
}

if ($allPassed) {
    Write-Log "========== All Checks Passed ==========" "INFO"
    Write-Host "`n[OK] Config is ready"
} else {
    Write-Log "========== Some Checks Failed ==========" "WARN"
    Write-Host "`n[WARN] Please check the logs"
}

exit $(if ($allPassed) { 0 } else { 1 })
