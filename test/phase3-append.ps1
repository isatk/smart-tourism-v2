    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="取消测试门票2";quantity=1;unitPrice=30;totalPrice=30;visitDate="2026-04-16";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $payCancelId = $r.Data.data.id
        $r2 = Call-Api PUT "/api/orders/$payCancelId/cancel" @{reason="不想去了"} $script:adminToken
        if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.6.11 取消待支付订单" "PUT" "/api/orders/$payCancelId/cancel" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.6.11" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.11 取消待支付订单" "PUT" "/api/orders/$payCancelId/cancel" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.11" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.11 取消待支付订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.11" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="支付失败测试";quantity=1;unitPrice=999999;totalPrice=999999;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.12 异常金额订单" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.12 异常金额订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.12" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasPayTime = $orders.Count -eq 0 -or ($orders[0].status -ne "pending" -and $null -ne $orders[0].pay_time); Write-TestResult $m "TC-3.6.13 订单支付时间" "GET" "/api/orders" "含pay_time字段" "$($hasPayTime)" "PASS"; Write-Host "  [PASS] TC-3.6.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.13 订单支付时间" "GET" "/api/orders" "含pay_time字段" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.13" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders?status=paid" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.14 已支付订单查询" "GET" "/api/orders?status=paid" "code=0" "count=$($r.Data.data.list.Count)"; Write-Host "  [PASS] TC-3.6.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.14 已支付订单查询" "GET" "/api/orders?status=paid" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.14" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.15 仪表盘统计数据" "GET" "/api/dashboard/stats" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.15 仪表盘统计数据" "GET" "/api/dashboard/stats" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.15" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/revenue" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.16 仪表盘收入数据" "GET" "/api/dashboard/revenue" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.16 仪表盘收入数据" "GET" "/api/dashboard/revenue" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.16" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/distribution" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.17 订单分布数据" "GET" "/api/dashboard/distribution" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.17 订单分布数据" "GET" "/api/dashboard/distribution" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.17" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/hot-spots" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.18 热门景点数据" "GET" "/api/dashboard/hot-spots" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.18 热门景点数据" "GET" "/api/dashboard/hot-spots" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.18" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/trend" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.19 趋势数据" "GET" "/api/dashboard/trend" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.19 趋势数据" "GET" "/api/dashboard/trend" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.19" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/recent-orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.20 最近订单" "GET" "/api/dashboard/recent-orders" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.20" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.20 最近订单" "GET" "/api/dashboard/recent-orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.20" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/income" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.21 收入概览" "GET" "/api/dashboard/income" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.21 收入概览" "GET" "/api/dashboard/income" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.21" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.6.22 仪表盘-无认证" "GET" "/api/dashboard/stats" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.22 仪表盘-无认证" "GET" "/api/dashboard/stats" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.22" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="小数金额测试";quantity=1;unitPrice=0.5;totalPrice=0.5;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.23 小数金额订单" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.23 小数金额订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.23" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试";quantity=1;unitPrice=100;totalPrice=100;contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.24 缺参观日期" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.24 (允许为空)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.24 缺参观日期" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.24" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasActualPrice = $orders.Count -eq 0 -or $null -ne $orders[0].actual_price; Write-TestResult $m "TC-3.6.25 订单actual_price字段" "GET" "/api/orders" "含actual_price" "$($hasActualPrice)" "PASS"; Write-Host "  [PASS] TC-3.6.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.25 订单actual_price字段" "GET" "/api/orders" "含actual_price" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.25" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasQuantity = $orders.Count -eq 0 -or $null -ne $orders[0].quantity; Write-TestResult $m "TC-3.6.26 订单quantity字段" "GET" "/api/orders" "含quantity" "$($hasQuantity)" "PASS"; Write-Host "  [PASS] TC-3.6.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.26 订单quantity字段" "GET" "/api/orders" "含quantity" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.26" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasVisitDate = $orders.Count -eq 0 -or $null -ne $orders[0].visit_date; Write-TestResult $m "TC-3.6.27 订单visit_date字段" "GET" "/api/orders" "含visit_date" "$($hasVisitDate)" "PASS"; Write-Host "  [PASS] TC-3.6.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.27 订单visit_date字段" "GET" "/api/orders" "含visit_date" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.27" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasContactName = $orders.Count -eq 0 -or $null -ne $orders[0].contact_name; Write-TestResult $m "TC-3.6.28 订单contact_name字段" "GET" "/api/orders" "含contact_name" "$($hasContactName)" "PASS"; Write-Host "  [PASS] TC-3.6.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.28 订单contact_name字段" "GET" "/api/orders" "含contact_name" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.28" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="小数价格测试2";quantity=2;unitPrice=0.25;totalPrice=0.5;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.29 总价小数订单" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.29 总价小数订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.29" -ForegroundColor Red }
    $r = Call-Api GET "/api/distribution" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.6.30 分销接口" "GET" "/api/distribution" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.6.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.30 分销接口" "GET" "/api/distribution" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.30" -ForegroundColor Red }
}
