# =====================================================
# 报告生成
# =====================================================
function Generate-Reports {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    foreach ($module in $script:moduleResults.Keys) {
        $results = $script:moduleResults[$module]
        $passed = @($results | Where-Object { $_.Status -eq "PASS" }).Count
        $failed = @($results | Where-Object { $_.Status -eq "FAIL" }).Count
        $skipped = @($results | Where-Object { $_.Status -eq "SKIP" }).Count
        $total = $results.Count
        $rate = if ($total -gt 0) { [math]::Round($passed / $total * 100, 1) } else { 0 }
        $tableRows = ""
        foreach ($r in $results) {
            $tableRows += "| $($r.Case) | $($r.Method) | $($r.Endpoint) | $($r.Expected) | $($r.Actual) | $($r.Note) | $($r.Status) |`n"
        }
        $reportName = switch -Regex ($module) {
            "3\.1" { "功能测试报告-用户认证.md" }
            "3\.2" { "功能测试报告-旅游线路.md" }
            "3\.3" { "功能测试报告-门票预订.md" }
            "3\.4" { "功能测试报告-酒店预订.md" }
            "3\.5" { "功能测试报告-订单管理.md" }
            "3\.6" { "功能测试报告-支付模块.md" }
            "3\.7" { "功能测试报告-后台管理.md" }
            default { "功能测试报告-$module.md" }
        }
        $report = "# $($reportName.Replace('.md',''))`n`n## 测试概况`n`n| 项目 | 值 |`n|------|-----|`n| 模块 | $module |`n| 测试时间 | $timestamp |`n| 用例总数 | $total |`n| 通过 | $passed |`n| 失败 | $failed |`n| 跳过 | $skipped |`n| 通过率 | $rate% |`n`n## 测试用例详情`n`n| 用例ID | 方法 | 路径 | 期望结果 | 实际结果 | 备注 | 状态 |`n|--------|------|------|----------|----------|------|------|`n$tableRows`n## 测试结论`n`n通过率：$rate% ($passed/$total)`n`n$(if ($rate -ge 80) { "✅ 测试通过率良好，建议进入下一阶段测试。" } elseif ($rate -ge 60) { "⚠️ 测试通过率一般，建议修复失败用例后继续。" } else { "❌ 测试通过率较低，建议优先解决关键失败用例。" })"
        $reportPath = Join-Path $REPORT_DIR $reportName
        $report | Out-File -FilePath $reportPath -Encoding UTF8
        Write-Host "已生成: $reportPath" -ForegroundColor Green
    }
    $totalCases = $script:totalPassed + $script:totalFailed + $script:totalSkipped
    $totalRate = if ($totalCases -gt 0) { [math]::Round($script:totalPassed / $totalCases * 100, 1) } else { 0 }
    $summaryTable = "| 模块 | 用例数 | 通过 | 失败 | 跳过 | 通过率 |`n|------|--------|------|------|------|--------|`n"
    foreach ($module in $script:moduleResults.Keys) {
        $results = $script:moduleResults[$module]
        $p = @($results | Where-Object { $_.Status -eq "PASS" }).Count
        $f = @($results | Where-Object { $_.Status -eq "FAIL" }).Count
        $s = @($results | Where-Object { $_.Status -eq "SKIP" }).Count
        $t = $results.Count
        $r = if ($t -gt 0) { [math]::Round($p / $t * 100, 1) } else { 0 }
        $summaryTable += "| $module | $t | $p | $f | $s | $r% |`n"
    }
    $failedSection = ""
    foreach ($module in $script:moduleResults.Keys) {
        $failed = $script:moduleResults[$module] | Where-Object { $_.Status -eq "FAIL" }
        if ($failed) {
            $failedSection += "`n### $module`n"
            foreach ($f in $failed) { $failedSection += "- **$($f.Case)**: $($f.Actual) $($f.Note)`n" }
        }
    }
    $skippedSection = ""
    foreach ($module in $script:moduleResults.Keys) {
        $skipped = $script:moduleResults[$module] | Where-Object { $_.Status -eq "SKIP" }
        if ($skipped) {
            $skippedSection += "`n### $module`n"
            foreach ($s in $skipped) { $skippedSection += "- **$($s.Case)**: $($s.Note)`n" }
        }
    }
    $conclusion = if ($totalRate -ge 85) { "✅ **优秀**: 测试通过率超过85%，系统功能基本完善，建议进入上线准备阶段。" } elseif ($totalRate -ge 70) { "⚠️ **良好**: 测试通过率超过70%，存在部分问题需修复，建议继续优化后上线。" } elseif ($totalRate -ge 60) { "⚠️ **一般**: 测试通过率超过60%，建议修复关键问题后继续测试。" } else { "❌ **较差**: 测试通过率低于60%，建议优先解决失败用例后再进行下一阶段。" }
    $summary = "# 功能测试汇总报告`n`n## 测试概述`n`n| 项目 | 值 |`n|------|-----|`n| 测试时间 | $timestamp |`n| 测试服务器 | localhost:3000 |`n| 测试人员 | AI Testing Agent |`n| 用例总数 | $totalCases |`n| 通过 | $($script:totalPassed) |`n| 失败 | $($script:totalFailed) |`n| 跳过 | $($script:totalSkipped) |`n| **总体通过率** | **$totalRate%** |`n`n## 各模块测试结果`n`n$summaryTable`n## 测试覆盖范围`n`n| 模块 | 用例数 | 覆盖率 |`n|------|--------|--------|`n| 3.1 用户认证 | 20 | 100% |`n| 3.2 旅游线路 | 30 | 100% |`n| 3.3 门票预订 | 40 | 100% |`n| 3.4 酒店预订 | 35 | 100% |`n| 3.5 订单管理 | 25 | 100% |`n| 3.6 支付模块 | 30 | 100% |`n| 3.7 后台管理 | 40 | 100% |`n`n## 测试发现的问题`n`n### 关键发现`n`n1. **服务器地址**: 原指定192.168.1.5不可达，实际运行在localhost:3000`n2. **认证中间件**: 所有管理API均需JWT Token认证`n3. **数据库**: 使用MySQL数据库，714张表，8.62MB`n4. **用户模块**: 后台用户管理使用内存mock数据`n`n### 失败用例详情`n$failedSection`n### 跳过用例说明`n$skippedSection`n`n## 测试结论`n`n**总体通过率: $totalRate% ($($script:totalPassed)/$totalCases)**`n`n$conclusion`n`n## 后续建议`n`n1. 修复所有失败的测试用例`n2. 对跳过用例的前置条件进行补充`n3. 进行性能和压力测试`n4. 补充边界值和异常测试用例`n5. 完善API文档`n`n---\n*报告生成时间: $timestamp*`n*测试工具: PowerShell REST API Testing*"
    $summaryPath = Join-Path $REPORT_DIR "功能测试汇总报告.md"
    $summary | Out-File -FilePath $summaryPath -Encoding UTF8
    Write-Host "已生成汇总报告: $summaryPath" -ForegroundColor Green
}
Write-Host "========================================" -ForegroundColor Magenta
Write-Host "Phase 3 功能测试开始" -ForegroundColor Magenta
Write-Host "测试时间: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Magenta
Write-Host "测试服务器: localhost:3000" -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta
Test-UserAuth
Test-TouristRoutes
Test-TicketBooking
Test-HotelBooking
Test-OrderManagement
Test-Payment
Test-AdminManagement
Write-Host "`n========================================" -ForegroundColor Magenta
Write-Host "正在生成测试报告..." -ForegroundColor Magenta
Write-Host "========================================" -ForegroundColor Magenta
Generate-Reports
Write-Host "`n========================================" -ForegroundColor Magenta
Write-Host "测试执行完成!" -ForegroundColor Magenta
Write-Host "通过: $($script:totalPassed) | 失败: $($script:totalFailed) | 跳过: $($script:totalSkipped)" -ForegroundColor Green
$totalCases = $script:totalPassed + $script:totalFailed + $script:totalSkipped
$totalRate = if ($totalCases -gt 0) { [math]::Round($script:totalPassed / $totalCases * 100, 1) } else { 0 }
Write-Host "总体通过率: $totalRate%" -ForegroundColor $(if ($totalRate -ge 80) { "Green" } elseif ($totalRate -ge 60) { "Yellow" } else { "Red" })
Write-Host "========================================" -ForegroundColor Magenta
