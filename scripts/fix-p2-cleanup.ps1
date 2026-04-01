# ================================================
# P2级问题清理脚本
# 适用于：C:\Users\Administrator\tourist-admin\
# ================================================

param(
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'

Write-Host "=== P2级问题清理开始 ===" -ForegroundColor Cyan
Write-Host "模式: $(if ($DryRun) { 'DryRun（仅报告，不删除）' } else { '正式执行' })" -ForegroundColor $(if ($DryRun) { 'Yellow' } else { 'Red' })

# 1. 删除 .placeholder.js.bak 文件
Write-Host "`n[1/3] 删除 .placeholder.js.bak 占位文件..." -ForegroundColor Yellow
$bakFiles = Get-ChildItem . -Filter "*.placeholder.js.bak" -Recurse -File -EA SilentlyContinue
if ($bakFiles.Count -eq 0) {
    Write-Host "  无 .placeholder.js.bak 文件" -ForegroundColor Green
} else {
    $bakFiles | ForEach-Object {
        Write-Host "  删除: $($_.FullName)" -ForegroundColor White
        if (-not $DryRun) {
            Remove-Item $_.FullName -Force
        }
    }
    Write-Host "  共删除 $($bakFiles.Count) 个文件" -ForegroundColor Green
}

# 2. 检查 console.log 调试代码
Write-Host "`n[2/3] 检查 console.log 调试代码（tourist-app 范围内）..." -ForegroundColor Yellow
$consoleLogs = Get-ChildItem .\tourist-app -Include "*.js" -Recurse -EA SilentlyContinue | Select-String -Pattern "console\.log\s*\(" -AllMatches
# 排除明显必要的日志（如运营追踪、控制流日志）
$placeholders = $consoleLogs | Where-Object {
    $line = $_.Line.Trim()
    # 匹配占位类调试代码特征
    $line -match "console\.log\s*\(\s*['\""жа]"
}
if ($placeholders.Count -eq 0) {
    Write-Host "  未发现占位类 console.log" -ForegroundColor Green
} else {
    $placeholders | ForEach-Object {
        Write-Host "  [$($_.Path.Replace((Get-Location).Path + '\'), ''))]:$($_.LineNumber)" -ForegroundColor Magenta
        Write-Host "    $($_.Line.Trim())"
    }
}

# 3. 检查 api.js 未导出但被页面调用的方法
Write-Host "`n[3/3] 检查 api.js 未导出但被调用的方法..." -ForegroundColor Yellow
$apiFile = ".\tourist-app\utils\api.js"
if (Test-Path $apiFile) {
    # 提取 api.js 所有导出方法名
    $exportPattern = '(?:module\.exports\s*=\s*\{|const\s+(\w+)\s*=\s*(?:request|\(?\s*(?:async\s*)?function|\(?\s*=>)|^\s*(\w+)\s*:\s*(?:request|\(?\s*(?:async\s*)?function)'
    $exportedMethods = @()
    Get-Content $apiFile | ForEach-Object -Begin { $inExport = $false } -Process {
        if ($_ -match 'module\.exports\s*=\s*\{') { $inExport = $true }
        if ($inExport -and $_ -match '^\s{2,}(\w+)\s*:') { $exportedMethods += $Matches[1] }
    }

    # 扫描所有页面JS调用 api.XXX(
    $pageFiles = Get-ChildItem .\tourist-app\pages -Filter "*.js" -Recurse -EA SilentlyContinue
    $missing = @()
    foreach ($file in $pageFiles) {
        $calls = Select-String -Path $file.FullName -Pattern 'api\.(\w+)\(' -AllMatches
        foreach ($call in $calls) {
            $method = $call.Matches.Groups[1].Value
            if ($method -notin $exportedMethods -and $method -notin $missing) {
                $missing += $method
                Write-Host "  [未导出] api.$method - $($file.Name)" -ForegroundColor Red
            }
        }
    }
    if ($missing.Count -eq 0) {
        Write-Host "  所有页面API调用均已在api.js中导出" -ForegroundColor Green
    }
} else {
    Write-Host "  警告: 未找到 api.js" -ForegroundColor Red
}

Write-Host "`n=== P2级问题清理完成 ===" -ForegroundColor Green
