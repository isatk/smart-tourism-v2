# Tourist App - Permanent Auto-Sync Guardian v1.0
param(
    [switch]$Once,
    [switch]$Daemon,
    [switch]$AutoFix,
    [switch]$Verbose
)

$ErrorActionPreference = "Continue"

$Global:Config = @{
    ProjectName = "tourist-app"
    ServerPath = "/var/www/tourist-admin/tourist-app"
    LocalPath = "C:\Users\Administrator\tourist-admin\tourist-app"
    BackupPath = "C:\Users\Administrator\tourist-admin\backups"
    RemoteHost = "49.234.51.136"
    SSHKey = "C:\Users\Administrator\.ssh\id_ed25519"
    RequiredAPI = "http://49.234.51.136/api"
    LogPath = "C:\Users\Administrator\tourist-admin\logs"
    SyncInterval = 30
}

function Write-Log {
    param([string]$Message, [string]$Level = "INFO", [string]$Component = "Sync")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logFile = "$($Global:Config.LogPath)\sync-$(Get-Date -Format 'yyyy-MM-dd').log"
    $logEntry = "[$timestamp] [$Level] [$Component] $Message"
    Write-Host $logEntry
    $dir = Split-Path $logFile -Parent
    if (!(Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Add-Content -Path $logFile -Value $logEntry
}

function Invoke-SSH {
    param([string]$Command, [int]$Timeout = 30)
    $sshCmd = "ssh -o ConnectTimeout=$Timeout -o StrictHostKeyChecking=no -i `"$($Global:Config.SSHKey)`" root@$($Global:Config.RemoteHost) `"$Command`""
    if ($Verbose) { Write-Log "SSH: $Command" "DEBUG" }
    return Invoke-Expression $sshCmd 2>&1
}

function Copy-FromServer {
    param([string]$RemotePath, [string]$LocalPath)
    $scpCmd = "scp -o ConnectTimeout=30 -o StrictHostKeyChecking=no -i `"$($Global:Config.SSHKey)`" root@$($Global:Config.RemoteHost):`"$RemotePath`" `"$LocalPath`""
    if ($Verbose) { Write-Log "SCP: $RemotePath -> $LocalPath" "DEBUG" }
    return Invoke-Expression $scpCmd 2>&1
}

function Test-APIConfig {
    Write-Log "Checking API Config..." "INFO" "Config"
    $apiFile = "$($Global:Config.LocalPath)\utils\api.js"
    
    if (!(Test-Path $apiFile)) {
        Write-Log "API file not found" "WARN" "Config"
        return $false
    }
    
    $content = Get-Content $apiFile -Raw
    if ($content -match "49\.234\.51\.136/api") {
        Write-Log "API Config OK" "SUCCESS" "Config"
        return $true
    }
    
    Write-Log "API Config Error" "WARN" "Config"
    if ($AutoFix) {
        Write-Log "Auto fixing API Config..." "INFO" "Config"
        $content = $content -replace "localhost:3001|localhost:8080|api\.wangbnet\.top/api/user", "49.234.51.136/api"
        Set-Content -Path $apiFile -Value $content -NoNewline
        Write-Log "API Config Fixed" "SUCCESS" "Config"
    }
    return $false
}

function Test-APIServer {
    Write-Log "Checking API Server..." "INFO" "Network"
    try {
        $response = Invoke-WebRequest -Uri "http://$($Global:Config.RemoteHost)/api/auth/login" -Method POST -Body @{username="admin";password="admin123"} -ContentType "application/json" -TimeoutSec 10 -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Log "API Server OK" "SUCCESS" "Network"
            return $true
        }
    } catch {
        Write-Log "API Server Error: $($_.Exception.Message)" "ERROR" "Network"
    }
    return $false
}

function Sync-Code {
    Write-Log "========== Code Sync Started ==========" "INFO" "Sync"
    
    if (!(Test-APIConfig)) {
        if (!$AutoFix) {
            Write-Log "Use -AutoFix to fix config" "WARN" "Sync"
        }
    }
    
    if (!(Test-APIServer)) {
        Write-Log "Server connection failed, skipping sync" "ERROR" "Sync"
        return $false
    }
    
    Write-Log "Packing server code..." "INFO" "Sync"
    $packResult = Invoke-SSH "cd /var/www/tourist-admin && tar -czf /tmp/tourist-app-sync.tar.gz tourist-app/ 2>&1"
    if ($LASTEXITCODE -ne 0) {
        Write-Log "Pack failed: $packResult" "ERROR" "Sync"
        return $false
    }
    
    Write-Log "Downloading server code..." "INFO" "Sync"
    $tempTar = "$env:TEMP\tourist-app-sync.tar.gz"
    $scpResult = Copy-FromServer "/tmp/tourist-app-sync.tar.gz" $tempTar
    if ($LASTEXITCODE -ne 0) {
        Write-Log "Download failed: $scpResult" "ERROR" "Sync"
        return $false
    }
    
    Write-Log "Backup local code..." "INFO" "Sync"
    $backupDir = "$($Global:Config.BackupPath)\$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    if (Test-Path "$($Global:Config.LocalPath)") {
        New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        Copy-Item -Path "$($Global:Config.LocalPath)\*" -Destination $backupDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    
    Write-Log "Updating local code..." "INFO" "Sync"
    $localTar = "$($Global:Config.LocalPath)\sync.tar.gz"
    Move-Item -Path $tempTar -Destination $localTar -Force -ErrorAction SilentlyContinue
    
    $keyFiles = @("utils/api.js", "app.js", "app.json", "project.config.json")
    foreach ($file in $keyFiles) {
        $remoteFile = "/var/www/tourist-admin/tourist-app/$file"
        $localFile = "$($Global:Config.LocalPath)\$file"
        $result = Copy-FromServer $remoteFile $localFile
    }
    
    Start-Sleep -Seconds 1
    Test-APIConfig
    
    Write-Log "========== Code Sync Complete ==========" "SUCCESS" "Sync"
    return $true
}

function Test-DataLoading {
    Write-Log "Verifying data loading..." "INFO" "Verify"
    try {
        $body = '{"phone":"13800138001","password":"test123"}'
        $response = Invoke-WebRequest -Uri "http://$($Global:Config.RemoteHost)/api/user/login" -Method POST -Body $body -ContentType "application/json" -TimeoutSec 15 -ErrorAction Stop
        $result = $response.Content | ConvertFrom-Json
        
        if ($result.code -eq 0) {
            Write-Log "Login test: OK" "SUCCESS" "Verify"
            return $true
        }
    } catch {
        Write-Log "Data verify error: $($_.Exception.Message)" "ERROR" "Verify"
    }
    return $false
}

function Start-SyncGuardian {
    Write-Log "========================================" "INFO" "Guardian"
    Write-Log "Tourist App - Permanent Sync Guardian v1.0" "INFO" "Guardian"
    Write-Log "Project: $($Global:Config.ProjectName)" "INFO" "Guardian"
    Write-Log "Server: $($Global:Config.RemoteHost)" "INFO" "Guardian"
    Write-Log "Local: $($Global:Config.LocalPath)" "INFO" "Guardian"
    Write-Log "========================================" "INFO" "Guardian"
    
    Write-Log "Running initial sync..." "INFO" "Guardian"
    $syncResult = Sync-Code
    
    if ($syncResult) {
        Test-DataLoading
    }
    
    Write-Log "========== Status Report ==========" "INFO" "Guardian"
    $apiConfigOK = Test-APIConfig
    $apiServerOK = Test-APIServer
    
    if ($apiConfigOK -and $apiServerOK) {
        Write-Log "All checks passed - Ready for development" "SUCCESS" "Guardian"
    } else {
        Write-Log "Some checks failed - Please review logs" "WARN" "Guardian"
    }
    
    return $syncResult
}

# Main
if ($Once) {
    $result = Start-SyncGuardian
    exit $(if ($result) { 0 } else { 1 })
} elseif ($Daemon) {
    Write-Log "Daemon mode - checking every $($Global:Config.SyncInterval) seconds" "INFO" "Guardian"
    while ($true) {
        Start-SyncGuardian
        Start-Sleep -Seconds $Global:Config.SyncInterval
    }
} else {
    $result = Start-SyncGuardian
    exit $(if ($result) { 0 } else { 1 })
}
