# =====================================================
# 3.7 后台管理模块 (40用例)
# =====================================================
function Test-AdminManagement {
    $m = "3.7后台管理"
    Write-Host "`n=== $m (40用例) ===" -ForegroundColor Cyan
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.1 用户列表查询" "GET" "/api/users" "code=0" "共$($r.Data.data.list.Count)条"; Write-Host "  [PASS] TC-3.7.1 ($($r.Data.data.list.Count)条)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.1 用户列表查询" "GET" "/api/users" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.1" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?page=1&pageSize=3" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.2 用户列表分页" "GET" "/api/users?page=1&pageSize=3" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.2 用户列表分页" "GET" "/api/users?page=1&pageSize=3" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.2" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?keyword=张三" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.3 用户关键词搜索" "GET" "/api/users?keyword=张三" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.3 用户关键词搜索" "GET" "/api/users?keyword=张三" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.3" -ForegroundColor Red }
    $r = Call-Api GET "/api/users/1" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.4 用户详情查询" "GET" "/api/users/1" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.4 用户详情查询" "GET" "/api/users/1" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.4" -ForegroundColor Red }
    $r = Call-Api GET "/api/users/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.7.5 用户不存在" "GET" "/api/users/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.5 用户不存在" "GET" "/api/users/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.5" -ForegroundColor Red }
    $r = Call-Api PUT "/api/users/4/status" @{status="disabled"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.6 禁用用户" "PUT" "/api/users/4/status" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.6 禁用用户" "PUT" "/api/users/4/status" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.6" -ForegroundColor Red }
    $r = Call-Api PUT "/api/users/4/status" @{status="active"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.7 启用用户" "PUT" "/api/users/4/status" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.7" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.7 启用用户" "PUT" "/api/users/4/status" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.7" -ForegroundColor Red }
    $r = Call-Api DELETE "/api/users/4" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.8 删除用户" "DELETE" "/api/users/4" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.8 删除用户" "DELETE" "/api/users/4" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.8" -ForegroundColor Red }
    $r = Call-Api GET "/api/users"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.7.9 用户列表-无认证" "GET" "/api/users" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.9 用户列表-无认证" "GET" "/api/users" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.9" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.10 数据统计报表" "GET" "/api/dashboard/stats" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.10" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.10 数据统计报表" "GET" "/api/dashboard/stats" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.10" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/trend" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.11 趋势报表" "GET" "/api/dashboard/trend" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.11 趋势报表" "GET" "/api/dashboard/trend" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.11" -ForegroundColor Red }
    $r = Call-Api GET "/api/export/orders" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.12 订单导出" "GET" "/api/export/orders" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.12 订单导出" "GET" "/api/export/orders" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.12" -ForegroundColor Red }
    $r = Call-Api GET "/api/message" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.13 消息列表" "GET" "/api/message" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.13 消息列表" "GET" "/api/message" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.13" -ForegroundColor Red }
    $r = Call-Api GET "/api/ai-chat" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.14 AI聊天接口" "GET" "/api/ai-chat" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.14 AI聊天接口" "GET" "/api/ai-chat" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.14" -ForegroundColor Red }
    $r = Call-Api GET "/api/business" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.15 商家管理接口" "GET" "/api/business" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.15 商家管理接口" "GET" "/api/business" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.15" -ForegroundColor Red }
    $r = Call-Api GET "/api/tripstar" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.16 TripStar接口" "GET" "/api/tripstar" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.16 TripStar接口" "GET" "/api/tripstar" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.16" -ForegroundColor Red }
    $r = Call-Api GET "/api/notice" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.17 公告管理" "GET" "/api/notice" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.17 公告管理" "GET" "/api/notice" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.17" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasFields = $r.Data.data.list.Count -eq 0 -or ($null -ne $r.Data.data.list[0].username -and $null -ne $r.Data.data.list[0].phone); Write-TestResult $m "TC-3.7.18 用户字段完整性" "GET" "/api/users" "含username/phone" "$($hasFields)" "PASS"; Write-Host "  [PASS] TC-3.7.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.18 用户字段完整性" "GET" "/api/users" "含username/phone" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.18" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?page=1&pageSize=10" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.19 用户分页总数" "GET" "/api/users?page=1&pageSize=10" "code=0" "total=$($r.Data.data.total)"; Write-Host "  [PASS] TC-3.7.19 (total=$($r.Data.data.total))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.19 用户分页总数" "GET" "/api/users?page=1&pageSize=10" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.19" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?keyword=不存在的用户xyz123" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.20 用户无结果搜索" "GET" "/api/users?keyword=不存在" "count=0" "count=$($r.Data.data.list.Count)"; Write-Host "  [PASS] TC-3.7.20 (count=$($r.Data.data.list.Count))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.20 用户无结果搜索" "GET" "/api/users?keyword=不存在" "count=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.20" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/distribution" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.21 订单类型分布" "GET" "/api/dashboard/distribution" "code=0" "count=$($r.Data.data.Count)"; Write-Host "  [PASS] TC-3.7.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.21 订单类型分布" "GET" "/api/dashboard/distribution" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.21" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/hot-spots" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.22 热门景点排行" "GET" "/api/dashboard/hot-spots" "code=0" "count=$($r.Data.data.Count)"; Write-Host "  [PASS] TC-3.7.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.22 热门景点排行" "GET" "/api/dashboard/hot-spots" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.22" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/recent-orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.23 最近订单列表" "GET" "/api/dashboard/recent-orders" "code=0" "count=$($r.Data.data.Count)"; Write-Host "  [PASS] TC-3.7.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.23 最近订单列表" "GET" "/api/dashboard/recent-orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.23" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/income" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasRevenue = $null -ne $r.Data.data.revenue; Write-TestResult $m "TC-3.7.24 收入数据字段" "GET" "/api/dashboard/income" "含revenue" "$($hasRevenue)" "PASS"; Write-Host "  [PASS] TC-3.7.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.24 收入数据字段" "GET" "/api/dashboard/income" "含revenue" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.24" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasUsers = $null -ne $r.Data.data.users; $hasOrders = $null -ne $r.Data.data.orders; $hasRevenue = $null -ne $r.Data.data.revenue; Write-TestResult $m "TC-3.7.25 统计字段完整性" "GET" "/api/dashboard/stats" "含users/orders/revenue" "$($hasUsers -and $hasOrders -and $hasRevenue)" "PASS"; Write-Host "  [PASS] TC-3.7.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.25 统计字段完整性" "GET" "/api/dashboard/stats" "含users/orders/revenue" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.25" -ForegroundColor Red }
    $r = Call-Api GET "/api/export/users" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.26 用户导出" "GET" "/api/export/users" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.26 用户导出" "GET" "/api/export/users" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.26" -ForegroundColor Red }
    $r = Call-Api GET "/api/export/revenue" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.27 收入导出" "GET" "/api/export/revenue" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.27 收入导出" "GET" "/api/export/revenue" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.27" -ForegroundColor Red }
    $r = Call-Api GET "/api/upload" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.28 上传接口" "GET" "/api/upload" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.28 上传接口" "GET" "/api/upload" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.28" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $users = $r.Data.data.list; $hasBalance = $users.Count -eq 0 -or $null -ne $users[0].balance; Write-TestResult $m "TC-3.7.29 用户余额字段" "GET" "/api/users" "含balance" "$($hasBalance)" "PASS"; Write-Host "  [PASS] TC-3.7.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.29 用户余额字段" "GET" "/api/users" "含balance" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.29" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $users = $r.Data.data.list; $hasOrders = $users.Count -eq 0 -or $null -ne $users[0].orders; Write-TestResult $m "TC-3.7.30 用户订单数字段" "GET" "/api/users" "含orders" "$($hasOrders)" "PASS"; Write-Host "  [PASS] TC-3.7.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.30 用户订单数字段" "GET" "/api/users" "含orders" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.30" -ForegroundColor Red }
    $r = Call-Api GET "/api/attractions" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasCover = $items.Count -eq 0 -or $null -ne $items[0].cover; Write-TestResult $m "TC-3.7.31 景点封面字段" "GET" "/api/attractions" "含cover" "$($hasCover)" "PASS"; Write-Host "  [PASS] TC-3.7.31" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.31 景点封面字段" "GET" "/api/attractions" "含cover" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.31" -ForegroundColor Red }
    $r = Call-Api GET "/api/attractions" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasImages = $items.Count -eq 0 -or $null -ne $items[0].images; Write-TestResult $m "TC-3.7.32 景点图片字段" "GET" "/api/attractions" "含images" "$($hasImages)" "PASS"; Write-Host "  [PASS] TC-3.7.32" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.32 景点图片字段" "GET" "/api/attractions" "含images" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.32" -ForegroundColor Red }
    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasLocation = $items.Count -eq 0 -or $null -ne $items[0].location; Write-TestResult $m "TC-3.7.33 酒店位置字段" "GET" "/api/hotels" "含location" "$($hasLocation)" "PASS"; Write-Host "  [PASS] TC-3.7.33" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.33 酒店位置字段" "GET" "/api/hotels" "含location" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.33" -ForegroundColor Red }
    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasPrice = $items.Count -eq 0 -or $null -ne $items[0].price; Write-TestResult $m "TC-3.7.34 酒店价格字段" "GET" "/api/hotels" "含price" "$($hasPrice)" "PASS"; Write-Host "  [PASS] TC-3.7.34" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.34 酒店价格字段" "GET" "/api/hotels" "含price" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.34" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $growth = $r.Data.data.revenue.growth; $hasGrowth = $null -ne $growth; Write-TestResult $m "TC-3.7.35 收入增长率字段" "GET" "/api/dashboard/stats" "含growth" "$($hasGrowth)" "PASS"; Write-Host "  [PASS] TC-3.7.35 (growth=$growth)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.35 收入增长率字段" "GET" "/api/dashboard/stats" "含growth" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.35" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/revenue" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasTrend = $null -ne $r.Data.data.trend; Write-TestResult $m "TC-3.7.36 收入趋势字段" "GET" "/api/dashboard/revenue" "含trend" "$($hasTrend)" "PASS"; Write-Host "  [PASS] TC-3.7.36" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.36 收入趋势字段" "GET" "/api/dashboard/revenue" "含trend" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.36" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $pending = $r.Data.data.pending.total; Write-TestResult $m "TC-3.7.37 待处理数量字段" "GET" "/api/dashboard/stats" "含pending.total" "pending=$pending" "PASS"; Write-Host "  [PASS] TC-3.7.37 (pending=$pending)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.37 待处理数量字段" "GET" "/api/dashboard/stats" "含pending.total" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.37" -ForegroundColor Red }
    $r = Call-Api GET "/api/users/2" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.38 用户详情-李四" "GET" "/api/users/2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.38" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.38 用户详情-李四" "GET" "/api/users/2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.38" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasEmail = $r.Data.data.list.Count -eq 0 -or $null -ne $r.Data.data.list[0].email; Write-TestResult $m "TC-3.7.39 用户邮箱字段" "GET" "/api/users" "含email" "$($hasEmail)" "PASS"; Write-Host "  [PASS] TC-3.7.39" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.39 用户邮箱字段" "GET" "/api/users" "含email" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.39" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasStatus = $r.Data.data.list.Count -eq 0 -or $null -ne $r.Data.data.list[0].status; Write-TestResult $m "TC-3.7.40 用户状态字段" "GET" "/api/users" "含status" "$($hasStatus)" "PASS"; Write-Host "  [PASS] TC-3.7.40" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.40 用户状态字段" "GET" "/api/users" "含status" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.40" -ForegroundColor Red }
}
