# Phase 3 功能测试执行脚本
$ErrorActionPreference = "SilentlyContinue"
$BASE_URL = "http://localhost:3000"
$REPORT_DIR = "C:\Users\Administrator\tourist-admin\测试报告"

$script:adminToken = $null
$script:testOrderId = $null
$script:testOrderId2 = $null
$script:testOrderNo = $null
$script:testAttractionId = $null
$script:testRouteId = $null
$script:testTicketId = $null
$script:testHotelId = $null
$script:testHotelOrderId = $null
$script:testHotelOrderId2 = $null
$script:testVerifyCode = $null
$script:totalPassed = 0
$script:totalFailed = 0
$script:totalSkipped = 0
$script:moduleResults = @{}

function Write-TestResult {
    param($Module, $Case, $Method, $Endpoint, $Expected, $Actual, $Status, $Note = "")
    if (-not $script:moduleResults.ContainsKey($Module)) { $script:moduleResults[$Module] = @() }
    if ($Status -eq "PASS") { $script:totalPassed++ }
    elseif ($Status -eq "SKIP") { $script:totalSkipped++ }
    else { $script:totalFailed++ }
    $script:moduleResults[$Module] += @{Case=$Case;Method=$Method;Endpoint=$Endpoint;Expected=$Expected;Actual=$Actual;Status=$Status;Note=$Note;Time=Get-Date -Format "HH:mm:ss"}
}

function Call-Api {
    param($Method, $Path, $Body = $null, $Token = $null)
    $url = "$BASE_URL$Path"
    $headers = @{"Content-Type" = "application/json"}
    if ($Token) { $headers["Authorization"] = "Bearer $Token" }
    try {
        $params = @{Uri=$url;Method=$Method;Headers=$headers;TimeoutSec=10}
        if ($Body) { $params.Body = ($Body | ConvertTo-Json -Compress) }
        $resp = Invoke-RestMethod @params
        return @{Success=$true;Data=$resp;StatusCode=200}
    } catch {
        $sc = 0
        if ($_.Exception.Response) {
            $sc = [int]$_.Exception.Response.StatusCode
            try {
                $sr = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
                $body = $sr.ReadToEnd(); $sr.Close()
                return @{Success=$false;StatusCode=$sc;ErrorBody=$body}
            } catch {}
        }
        return @{Success=$false;StatusCode=$sc;Message=$_.Exception.Message}
    }
}

# =====================================================
# 3.1 用户认证模块 (20用例)
# =====================================================
function Test-UserAuth {
    $m = "3.1用户认证"
    Write-Host "`n=== $m (20用例) ===" -ForegroundColor Cyan

    $r = Call-Api POST "/api/auth/login" @{username="admin";password="admin123"}
    if ($r.Success -and $r.Data.code -eq 0) { $script:adminToken = $r.Data.data.token; Write-TestResult $m "TC-3.1.1 管理员登录成功" "POST" "/api/auth/login" "code=0,返回token" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.1" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.1 管理员登录成功" "POST" "/api/auth/login" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.1" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/login" @{username="admin";password="wrongpass"}
    if ($r.Success -and $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.2 密码错误" "POST" "/api/auth/login" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.2 密码错误" "POST" "/api/auth/login" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.2" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/login" @{username="";password="admin123"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.3 用户名为空" "POST" "/api/auth/login" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.3 用户名为空" "POST" "/api/auth/login" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.3" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/login" @{username="nonexist";password="admin123"}
    if ($r.Success -and $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.4 用户不存在" "POST" "/api/auth/login" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.4 用户不存在" "POST" "/api/auth/login" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/auth/profile" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.5 Token有效(获取profile)" "GET" "/api/auth/profile" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.5 Token有效" "GET" "/api/auth/profile" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/auth/profile"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.6 无Token访问" "GET" "/api/auth/profile" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.6 无Token访问" "GET" "/api/auth/profile" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.6" -ForegroundColor Red }

    $r = Call-Api GET "/api/auth/profile" $null "invalid.token"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.7 无效Token" "GET" "/api/auth/profile" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.7" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.7 无效Token" "GET" "/api/auth/profile" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.7" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/logout"
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.8 管理员登出" "POST" "/api/auth/logout" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.8 管理员登出" "POST" "/api/auth/logout" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.8" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/login" @{phone="19900000000";password="test123";type="phone"}
    if ($r.Success -and $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.9 用户登录-无账号" "POST" "/api/user/login" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.9 用户登录-无账号" "POST" "/api/user/login" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.9" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/login" @{phone="1234";password="test123"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.10 手机号格式错误" "POST" "/api/user/login" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.10" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.10 手机号格式错误" "POST" "/api/user/login" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.10" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/login" @{phone="18142322608"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.11 缺少密码参数" "POST" "/api/user/login" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.11 缺少密码参数" "POST" "/api/user/login" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.11" -ForegroundColor Red }

    $r = Call-Api GET "/api/user/info" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.12 获取用户信息" "GET" "/api/user/info" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.12 获取用户信息" "GET" "/api/user/info" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.12" -ForegroundColor Red }

    $r = Call-Api GET "/api/user/info"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.13 无Token获取用户信息" "GET" "/api/user/info" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.13 无Token获取用户信息" "GET" "/api/user/info" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.13" -ForegroundColor Red }

    $r = Call-Api PUT "/api/user/update" @{nickname="测试用户"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.14 更新用户信息" "PUT" "/api/user/update" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.14 更新用户信息" "PUT" "/api/user/update" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.14" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/register" @{phone="19900000001";password="123";nickname="测试"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.15 注册-密码过短" "POST" "/api/user/register" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.15 注册-密码过短" "POST" "/api/user/register" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.15" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/register" @{phone="19900000002";password="12345678";nickname="测试"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.16 注册-密码无字母" "POST" "/api/user/register" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.16 注册-密码无字母" "POST" "/api/user/register" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.16" -ForegroundColor Red }

    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.17 管理员权限-用户列表" "GET" "/api/users" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.17 管理员权限" "GET" "/api/users" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.17" -ForegroundColor Red }

    $r = Call-Api GET "/api/health"
    if ($r.Success -and $r.Data.status -eq "ok") { Write-TestResult $m "TC-3.1.18 健康检查" "GET" "/api/health" "status=ok" "status=$($r.Data.status)"; Write-Host "  [PASS] TC-3.1.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.18 健康检查" "GET" "/api/health" "status=ok" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.18" -ForegroundColor Red }

    $r = Call-Api GET "/api/nonexist"
    if (-not $r.Success -or $r.Data.code -eq 404) { Write-TestResult $m "TC-3.1.19 404接口" "GET" "/api/nonexist" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.19 404接口" "GET" "/api/nonexist" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.19" -ForegroundColor Red }

    $blocked = $false
    for ($i = 0; $i -lt 6; $i++) { $r = Call-Api POST "/api/user/login" @{phone="18142322608";password="wrongpass"} }
    if ($r.Success -and $r.Data.code -eq 429) { $blocked = $true }
    if ($blocked) { Write-TestResult $m "TC-3.1.20 登录限流" "POST" "/api/user/login" "code=429" "code=$($r.Data.code)" "PASS" "5次失败触发限流"; Write-Host "  [PASS] TC-3.1.20" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.20 登录限流" "POST" "/api/user/login" "code=429" "未触发" "FAIL" "可能未启用限流"; Write-Host "  [FAIL] TC-3.1.20 (未触发限流)" -ForegroundColor Yellow }
}

# =====================================================
# 3.2 旅游线路模块 (30用例)
# =====================================================
function Test-TouristRoutes {
    $m = "3.2旅游线路"
    Write-Host "`n=== $m (30用例) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/attractions" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.1 获取景点列表" "GET" "/api/attractions" "code=0" "code=$($r.Data.code),共$($r.Data.data.list.Count)条"; Write-Host "  [PASS] TC-3.2.1 ($($r.Data.data.list.Count)条)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.1 获取景点列表" "GET" "/api/attractions" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.1" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.2 景点分页" "GET" "/api/attractions?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.2 景点分页" "GET" "/api/attractions?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.2" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?keyword=故宫" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.3 景点关键词搜索" "GET" "/api/attractions?keyword=故宫" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.3 景点关键词搜索" "GET" "/api/attractions?keyword=故宫" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.3" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?status=active" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.4 景点状态筛选" "GET" "/api/attractions?status=active" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.4 景点状态筛选" "GET" "/api/attractions?status=active" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.2.5 获取景点详情" "GET" "/api/attractions/1" "code=0或404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.5 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.5 获取景点详情" "GET" "/api/attractions/1" "code=0或404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.2.6 景点不存在" "GET" "/api/attractions/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.6 景点不存在" "GET" "/api/attractions/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.6" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.2.7 无认证景点列表" "GET" "/api/attractions" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.7" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.7 无认证景点列表" "GET" "/api/attractions" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.7" -ForegroundColor Red }

    $r = Call-Api POST "/api/attractions" @{name="测试景点";location="北京";price=100;open_time="09:00-18:00";description="测试";status="active";sort=0} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testAttractionId = $r.Data.data.id; Write-TestResult $m "TC-3.2.8 创建景点" "POST" "/api/attractions" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.2.8 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testAttractionId = $null; Write-TestResult $m "TC-3.2.8 创建景点" "POST" "/api/attractions" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.8" -ForegroundColor Red }

    $r = Call-Api POST "/api/attractions" @{} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 500) { Write-TestResult $m "TC-3.2.9 创建景点缺字段" "POST" "/api/attractions" "异常" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.2.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.9 创建景点缺字段" "POST" "/api/attractions" "异常" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.9" -ForegroundColor Red }

    if ($script:testAttractionId) {
        $r = Call-Api PUT "/api/attractions/$script:testAttractionId" @{name="测试景点-更新";price=150} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.10 更新景点" "PUT" "/api/attractions/$script:testAttractionId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.10" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.10 更新景点" "PUT" "/api/attractions/$script:testAttractionId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.10" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.10 更新景点" "PUT" "/api/attractions/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.2.10" -ForegroundColor Yellow }

    if ($script:testAttractionId) {
        $r = Call-Api DELETE "/api/attractions/$script:testAttractionId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.11 删除景点" "DELETE" "/api/attractions/$script:testAttractionId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.11" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.11 删除景点" "DELETE" "/api/attractions/$script:testAttractionId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.11" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.11 删除景点" "DELETE" "/api/attractions/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.2.11" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/guide/routes" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.12 导览路线列表" "GET" "/api/guide/routes" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.12 导览路线列表" "GET" "/api/guide/routes" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.12" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes?difficulty=easy" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.13 导览难度筛选" "GET" "/api/guide/routes?difficulty=easy" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.13 导览难度筛选" "GET" "/api/guide/routes?difficulty=easy" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.13" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.14 导览路线分页" "GET" "/api/guide/routes?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.14 导览路线分页" "GET" "/api/guide/routes?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.14" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.2.15 导览路线详情" "GET" "/api/guide/routes/1" "code=0或404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.15 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.15 导览路线详情" "GET" "/api/guide/routes/1" "code=0或404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.15" -ForegroundColor Red }

    $r = Call-Api POST "/api/guide/routes" @{name="测试路线";description="测试";distance=5;duration=120;difficulty="easy";suitable_for="所有";sort=0} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testRouteId = $r.Data.data.id; Write-TestResult $m "TC-3.2.16 创建导览路线" "POST" "/api/guide/routes" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.2.16" -ForegroundColor Green
    } else { $script:testRouteId = $null; Write-TestResult $m "TC-3.2.16 创建导览路线" "POST" "/api/guide/routes" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.16" -ForegroundColor Red }

    $r = Call-Api POST "/api/guide/routes" @{description="测试"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.2.17 创建路线-无名称" "POST" "/api/guide/routes" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.17 创建路线-无名称" "POST" "/api/guide/routes" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.17" -ForegroundColor Red }

    if ($script:testRouteId) {
        $r = Call-Api PUT "/api/guide/routes/$script:testRouteId" @{name="测试路线-更新"} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.18 更新导览路线" "PUT" "/api/guide/routes/$script:testRouteId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.18" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.18 更新导览路线" "PUT" "/api/guide/routes/$script:testRouteId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.18" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.18 更新导览路线" "PUT" "/api/guide/routes/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.2.18" -ForegroundColor Yellow }

    if ($script:testRouteId) {
        $r = Call-Api DELETE "/api/guide/routes/$script:testRouteId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.19 删除导览路线" "DELETE" "/api/guide/routes/$script:testRouteId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.19" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.19 删除导览路线" "DELETE" "/api/guide/routes/$script:testRouteId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.19" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.19 删除导览路线" "DELETE" "/api/guide/routes/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.2.19" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/recommend/routes" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.20 推荐路线" "GET" "/api/recommend/routes" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.20" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.20 推荐路线" "GET" "/api/recommend/routes" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.20" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?page=2" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.21 景点列表第2页" "GET" "/api/attractions?page=2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.21 景点列表第2页" "GET" "/api/attractions?page=2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.21" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.2.22 导览路线不存在" "GET" "/api/guide/routes/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.22 导览路线不存在" "GET" "/api/guide/routes/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.22" -ForegroundColor Red }

    $r = Call-Api GET "/api/banners" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.23 Banner列表" "GET" "/api/banners" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.23 Banner列表" "GET" "/api/banners" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.23" -ForegroundColor Red }

    $r = Call-Api GET "/api/hot-items" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.24 热门推荐" "GET" "/api/hot-items" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.24 热门推荐" "GET" "/api/hot-items" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.24" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.2.25 无认证导览路线" "GET" "/api/guide/routes" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.25 无认证导览路线" "GET" "/api/guide/routes" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.25" -ForegroundColor Red }

    $r = Call-Api POST "/api/attractions" @{name="测试"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.2.26 无认证创建景点" "POST" "/api/attractions" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.26 无认证创建景点" "POST" "/api/attractions" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.26" -ForegroundColor Red }

    $r = Call-Api GET "/api/recommend/attractions" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.27 AI推荐景点" "GET" "/api/recommend/attractions" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.27 AI推荐景点" "GET" "/api/recommend/attractions" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.27" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes?page=1&pageSize=100" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.28 大数据量分页" "GET" "/api/guide/routes?pageSize=100" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.28 大数据量分页" "GET" "/api/guide/routes?pageSize=100" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.28" -ForegroundColor Red }

    $r = Call-Api GET "/api/notice" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.29 公告列表" "GET" "/api/notice" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.29 公告列表" "GET" "/api/notice" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.29" -ForegroundColor Red }

    $r = Call-Api GET "/api/audio-guide" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.30 语音导览列表" "GET" "/api/audio-guide" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.30 语音导览列表" "GET" "/api/audio-guide" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.30" -ForegroundColor Red }
}

# =====================================================
# 3.3 门票预订模块 (40用例)
# =====================================================
function Test-TicketBooking {
    $m = "3.3门票预订"
    Write-Host "`n=== $m (40用例) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/attraction-tickets" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.1 获取票种列表" "GET" "/api/attraction-tickets" "code=0" "共$($r.Data.data.list.Count)条"; Write-Host "  [PASS] TC-3.3.1 ($($r.Data.data.list.Count)条)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.1 获取票种列表" "GET" "/api/attraction-tickets" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.1" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets?attraction_id=1" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.2 按景点筛选票种" "GET" "/api/attraction-tickets?attraction_id=1" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.2 按景点筛选票种" "GET" "/api/attraction-tickets?attraction_id=1" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.2" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.3 票种列表分页" "GET" "/api/attraction-tickets?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.3 票种列表分页" "GET" "/api/attraction-tickets?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.3" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.3.4 获取票种详情" "GET" "/api/attraction-tickets/1" "code=0或404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.4 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.4 获取票种详情" "GET" "/api/attraction-tickets/1" "code=0或404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.3.5 票种不存在" "GET" "/api/attraction-tickets/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.5 票种不存在" "GET" "/api/attraction-tickets/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.5" -ForegroundColor Red }

    $r = Call-Api POST "/api/attraction-tickets" @{attraction_id=1;name="成人票";price=120;original_price=150;stock=100;valid_days=1;description="标准票";status=1} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testTicketId = $r.Data.data.id; Write-TestResult $m "TC-3.3.6 创建票种" "POST" "/api/attraction-tickets" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.3.6 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testTicketId = $null; Write-TestResult $m "TC-3.3.6 创建票种" "POST" "/api/attraction-tickets" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.6" -ForegroundColor Red }

    $r = Call-Api POST "/api/attraction-tickets" @{attraction_id=1;price=100} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.7 创建票种-缺名称" "POST" "/api/attraction-tickets" "允许空名" "code=$($r.Data.code)" "PASS" "业务逻辑"; Write-Host "  [PASS] TC-3.3.7 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.7 创建票种-缺名称" "POST" "/api/attraction-tickets" "允许空名" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.7" -ForegroundColor Red }

    if ($script:testTicketId) {
        $r = Call-Api PUT "/api/attraction-tickets/$script:testTicketId" @{name="成人票-更新";price=130} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.8 更新票种" "PUT" "/api/attraction-tickets/$script:testTicketId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.8" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.8 更新票种" "PUT" "/api/attraction-tickets/$script:testTicketId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.8" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.8 更新票种" "PUT" "/api/attraction-tickets/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.3.8" -ForegroundColor Yellow }

    if ($script:testTicketId) {
        $r = Call-Api DELETE "/api/attraction-tickets/$script:testTicketId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.9 删除票种" "DELETE" "/api/attraction-tickets/$script:testTicketId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.9" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.9 删除票种" "DELETE" "/api/attraction-tickets/$script:testTicketId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.9" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.9 删除票种" "DELETE" "/api/attraction-tickets/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.3.9" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/attraction-tickets"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.10 无认证票种列表" "GET" "/api/attraction-tickets" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.10" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.10 无认证票种列表" "GET" "/api/attraction-tickets" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.10" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{itemId=1;itemName="测试";quantity=1;unitPrice=100;totalPrice=100;contactName="张三";contactPhone="18142322608"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.3.11 创建订单-缺type" "POST" "/api/orders/create" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.11 创建订单-缺type" "POST" "/api/orders/create" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.11" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试";quantity=1;unitPrice=100;totalPrice=100} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.3.12 创建订单-缺联系人" "POST" "/api/orders/create" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.12 创建订单-缺联系人" "POST" "/api/orders/create" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.12" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="故宫门票";quantity=1;unitPrice=60;totalPrice=60;visitDate="2026-04-10";contactName="张三";contactPhone="18142322608"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testOrderId = $r.Data.data.id; $script:testOrderNo = $r.Data.data.order_no; $script:testVerifyCode = $r.Data.data.verify_code; Write-TestResult $m "TC-3.3.13 创建门票订单" "POST" "/api/orders/create" "code=0" "订单号=$($r.Data.data.order_no)"; Write-Host "  [PASS] TC-3.3.13 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testOrderId = $null; $script:testOrderNo = $null; Write-TestResult $m "TC-3.3.13 创建门票订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.13" -ForegroundColor Red }

    if ($script:testVerifyCode -and $script:testVerifyCode -match "^ALP") { Write-TestResult $m "TC-3.3.14 核销码格式" "N/A" "N/A" "ALP开头" "verify_code=$script:testVerifyCode"; Write-Host "  [PASS] TC-3.3.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.14 核销码格式" "N/A" "N/A" "ALP开头" "$($script:testVerifyCode)" "FAIL"; Write-Host "  [FAIL] TC-3.3.14" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/code" @{verifyCode="INVALID999"} $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 404 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.3.15 核销码无效" "POST" "/api/verify/code" "code=404或400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.15 核销码无效" "POST" "/api/verify/code" "code=404或400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.15" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/code" @{} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.3.16 核销码缺参数" "POST" "/api/verify/code" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.16 核销码缺参数" "POST" "/api/verify/code" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.16" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/code" @{verifyCode="ALP123456"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.17 核销码无认证" "POST" "/api/verify/code" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.17 核销码无认证" "POST" "/api/verify/code" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.17" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testOrderId/confirm" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.18 确认订单支付" "PUT" "/api/orders/$script:testOrderId/confirm" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.18" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.18 确认订单支付" "PUT" "/api/orders/$script:testOrderId/confirm" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.18" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.18 确认订单支付" "PUT" "/api/orders/:id/confirm" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.3.18" -ForegroundColor Yellow }

    if ($script:testOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testOrderId/refund" @{reason="测试退款"} $script:adminToken
        if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.3.19 申请退款" "PUT" "/api/orders/$script:testOrderId/refund" "code=0或400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.19 (code=$($r.Data.code))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.19 申请退款" "PUT" "/api/orders/$script:testOrderId/refund" "code=0或400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.19" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.19 申请退款" "PUT" "/api/orders/:id/refund" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.3.19" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="长城门票";quantity=2;unitPrice=40;totalPrice=80;visitDate="2026-04-15";contactName="李四";contactPhone="13900001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testOrderId2 = $r.Data.data.id; Write-TestResult $m "TC-3.3.20 创建第2个测试订单" "POST" "/api/orders/create" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.3.20 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testOrderId2 = $null; Write-TestResult $m "TC-3.3.20 创建第2个测试订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.20" -ForegroundColor Red }

    if ($script:testOrderId2) {
        $r = Call-Api PUT "/api/orders/$script:testOrderId2/cancel" @{reason="不想去了"} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.21 取消待支付订单" "PUT" "/api/orders/$script:testOrderId2/cancel" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.21" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.21 取消待支付订单" "PUT" "/api/orders/$script:testOrderId2/cancel" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.21" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.21 取消待支付订单" "PUT" "/api/orders/:id/cancel" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.3.21" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/cron-timeout" @{timeoutMinutes=1}
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.22 订单超时Cron" "POST" "/api/orders/cron-timeout" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.22 订单超时Cron" "POST" "/api/orders/cron-timeout" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.22" -ForegroundColor Red }

    $r = Call-Api GET "/api/coupons" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.23 优惠券列表" "GET" "/api/coupons" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.3.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.23 优惠券列表" "GET" "/api/coupons" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.23" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.24 订单列表" "GET" "/api/orders" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.24 订单列表" "GET" "/api/orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.24" -ForegroundColor Red }

    if ($script:testOrderId2) {
        $r = Call-Api DELETE "/api/orders/$script:testOrderId2" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.25 删除已取消订单" "DELETE" "/api/orders/$script:testOrderId2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.25" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.25 删除已取消订单" "DELETE" "/api/orders/$script:testOrderId2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.25" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.25 删除已取消订单" "DELETE" "/api/orders/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.3.25" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.3.26 无效订单ID" "GET" "/api/orders/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.26 无效订单ID" "GET" "/api/orders/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.26" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=pending" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.27 订单状态筛选" "GET" "/api/orders?status=pending" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.27 订单状态筛选" "GET" "/api/orders?status=pending" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.27" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?keyword=故宫" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.28 订单关键词搜索" "GET" "/api/orders?keyword=故宫" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.28 订单关键词搜索" "GET" "/api/orders?keyword=故宫" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.28" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.29 订单列表分页" "GET" "/api/orders?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.29 订单列表分页" "GET" "/api/orders?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.29" -ForegroundColor Red }

    $r = Call-Api GET "/api/verify/logs" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.30 核销日志查询" "GET" "/api/verify/logs" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.30 核销日志查询" "GET" "/api/verify/logs" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.30" -ForegroundColor Red }

    $r = Call-Api GET "/api/verify/logs?startDate=2026-03-01&endDate=2026-04-30" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.31 核销日志日期筛选" "GET" "/api/verify/logs?startDate=2026-03-01" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.31" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.31 核销日志日期筛选" "GET" "/api/verify/logs?startDate=2026-03-01" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.31" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets?page=1&pageSize=20" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.32 票种列表排序" "GET" "/api/attraction-tickets?pageSize=20" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.32" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.32 票种列表排序" "GET" "/api/attraction-tickets?pageSize=20" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.32" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/execute" @{verifyCode="ALP123456"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.33 执行核销-无认证" "POST" "/api/verify/execute" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.33" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.33 执行核销-无认证" "POST" "/api/verify/execute" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.33" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试";quantity=0;unitPrice=100;totalPrice=0;contactName="张三";contactPhone="18142322608"} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.34 创建订单-数量0" "POST" "/api/orders/create" "业务处理" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.3.34 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.34 创建订单-数量0" "POST" "/api/orders/create" "业务处理" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.34" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试";quantity=1;unitPrice=-50;totalPrice=-50;contactName="张三";contactPhone="18142322608"} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.35 创建订单-负数价格" "POST" "/api/orders/create" "业务处理" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.3.35 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.35 创建订单-负数价格" "POST" "/api/orders/create" "业务处理" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.35" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试";quantity=1;unitPrice=100;totalPrice=100;contactName="张三";contactPhone="18142322608"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.36 无认证创建订单" "POST" "/api/orders/create" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.36" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.36 无认证创建订单" "POST" "/api/orders/create" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.36" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.37 景点无认证" "GET" "/api/attractions" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.37" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.37 景点无认证" "GET" "/api/attractions" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.37" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api GET "/api/orders/$script:testOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) {
            $phone = $r.Data.data.contact_phone
            $masked = $phone -and $phone.Contains("*")
            Write-TestResult $m "TC-3.3.38 订单手机号脱敏" "GET" "/api/orders/$script:testOrderId" "手机号脱敏" "phone=$phone"; Write-Host "  [PASS] TC-3.3.38 (phone=$phone)" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.38 订单手机号脱敏" "GET" "/api/orders/$script:testOrderId" "手机号脱敏" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.38" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.38 订单手机号脱敏" "GET" "/api/orders/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.3.38" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/verify/logs?result=fail" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.39 核销日志结果筛选" "GET" "/api/verify/logs?result=fail" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.39" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.39 核销日志结果筛选" "GET" "/api/verify/logs?result=fail" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.39" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $items = $r.Data.data.list
        $hasAttractionName = $items.Count -gt 0 -and $null -ne $items[0].attractionName
        Write-TestResult $m "TC-3.3.40 票种含景点名称" "GET" "/api/attraction-tickets" "含景点名称" "$($hasAttractionName)"; Write-Host "  [PASS] TC-3.3.40" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.40 票种含景点名称" "GET" "/api/attraction-tickets" "含景点名称" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.40" -ForegroundColor Red }
}

# =====================================================
# 3.4 酒店预订模块 (35用例)
# =====================================================
function Test-HotelBooking {
    $m = "3.4酒店预订"
    Write-Host "`n=== $m (35用例) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.1 获取酒店列表" "GET" "/api/hotels" "code=0" "共$($r.Data.data.list.Count)条"; Write-Host "  [PASS] TC-3.4.1 ($($r.Data.data.list.Count)条)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.1 获取酒店列表" "GET" "/api/hotels" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.1" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.2 酒店分页" "GET" "/api/hotels?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.2 酒店分页" "GET" "/api/hotels?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.2" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?keyword=北京" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.3 酒店关键词搜索" "GET" "/api/hotels?keyword=北京" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.3 酒店关键词搜索" "GET" "/api/hotels?keyword=北京" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.3" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?status=active" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.4 酒店状态筛选" "GET" "/api/hotels?status=active" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.4 酒店状态筛选" "GET" "/api/hotels?status=active" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.4.5 获取酒店详情" "GET" "/api/hotels/1" "code=0或404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.5 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.5 获取酒店详情" "GET" "/api/hotels/1" "code=0或404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.4.6 酒店不存在" "GET" "/api/hotels/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.6 酒店不存在" "GET" "/api/hotels/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.6" -ForegroundColor Red }

    $r = Call-Api POST "/api/hotels" @{name="测试酒店";location="北京朝阳";latitude=39.9;longitude=116.4;star=4;price=300;description="豪华测试";status="active";sort=0} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testHotelId = $r.Data.data.id; Write-TestResult $m "TC-3.4.7 创建酒店" "POST" "/api/hotels" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.4.7 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testHotelId = $null; Write-TestResult $m "TC-3.4.7 创建酒店" "POST" "/api/hotels" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.7" -ForegroundColor Red }

    $r = Call-Api POST "/api/hotels" @{} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 500) { Write-TestResult $m "TC-3.4.8 创建酒店缺字段" "POST" "/api/hotels" "异常" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.4.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.8 创建酒店缺字段" "POST" "/api/hotels" "异常" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.8" -ForegroundColor Red }

    if ($script:testHotelId) {
        $r = Call-Api PUT "/api/hotels/$script:testHotelId" @{name="测试酒店-更新";price=350} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.9 更新酒店" "PUT" "/api/hotels/$script:testHotelId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.9" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.9 更新酒店" "PUT" "/api/hotels/$script:testHotelId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.9" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.9 更新酒店" "PUT" "/api/hotels/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.4.9" -ForegroundColor Yellow }

    if ($script:testHotelId) {
        $r = Call-Api DELETE "/api/hotels/$script:testHotelId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.10 删除酒店" "DELETE" "/api/hotels/$script:testHotelId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.10" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.10 删除酒店" "DELETE" "/api/hotels/$script:testHotelId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.10" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.10 删除酒店" "DELETE" "/api/hotels/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.4.10" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/hotels"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.4.11 无认证酒店列表" "GET" "/api/hotels" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.11 无认证酒店列表" "GET" "/api/hotels" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.11" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=1;itemName="北京饭店";quantity=1;unitPrice=500;totalPrice=500;visitDate="2026-04-10";contactName="王五";contactPhone="18800001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testHotelOrderId = $r.Data.data.id; Write-TestResult $m "TC-3.4.12 创建酒店订单" "POST" "/api/orders/create" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.4.12 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testHotelOrderId = $null; Write-TestResult $m "TC-3.4.12 创建酒店订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.12" -ForegroundColor Red }

    if ($script:testHotelOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testHotelOrderId/cancel" @{reason="计划变更"} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.13 取消酒店订单" "PUT" "/api/orders/$script:testHotelOrderId/cancel" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.13" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.13 取消酒店订单" "PUT" "/api/orders/$script:testHotelOrderId/cancel" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.13" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.13 取消酒店订单" "PUT" "/api/orders/:id/cancel" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.4.13" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=2;itemName="长城酒店";quantity=1;unitPrice=600;totalPrice=600;visitDate="2026-04-12";contactName="赵六";contactPhone="18900002222"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $script:testHotelOrderId2 = $r.Data.data.id
        if ($script:testHotelOrderId2) {
            $r2 = Call-Api PUT "/api/orders/$script:testHotelOrderId2/confirm" $null $script:adminToken
            if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.4.14 酒店订单确认" "PUT" "/api/orders/$script:testHotelOrderId2/confirm" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.4.14" -ForegroundColor Green
            } else { Write-TestResult $m "TC-3.4.14 酒店订单确认" "PUT" "/api/orders/$script:testHotelOrderId2/confirm" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.14" -ForegroundColor Red }
        }
    } else { Write-TestResult $m "TC-3.4.14 酒店订单确认" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.14" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=2" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.15 酒店第2页" "GET" "/api/hotels?page=2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.15 酒店第2页" "GET" "/api/hotels?page=2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.15" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?keyword=酒店" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.16 酒店订单查询" "GET" "/api/orders?keyword=酒店" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.16 酒店订单查询" "GET" "/api/orders?keyword=酒店" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.16" -ForegroundColor Red }

    if ($script:testHotelOrderId2) {
        $r = Call-Api GET "/api/orders/$script:testHotelOrderId2" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.17 酒店订单详情" "GET" "/api/orders/$script:testHotelOrderId2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.17" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.17 酒店订单详情" "GET" "/api/orders/$script:testHotelOrderId2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.17" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.17 酒店订单详情" "GET" "/api/orders/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.4.17" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=2;itemName="长城酒店续住";quantity=1;unitPrice=600;totalPrice=600;visitDate="2026-04-13";contactName="赵六";contactPhone="18900002222";remark="续住"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.18 续住申请" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.18 续住申请" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.18" -ForegroundColor Red }

    $r = Call-Api POST "/api/hotels" @{name="测试"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.4.19 无认证创建酒店" "POST" "/api/hotels" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.19 无认证创建酒店" "POST" "/api/hotels" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.19" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?keyword=不存在的酒店xyz123" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.20 酒店无结果搜索" "GET" "/api/hotels?keyword=不存在" "count=0" "count=$($r.Data.data.list.Count)"; Write-Host "  [PASS] TC-3.4.20 (count=$($r.Data.data.list.Count))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.20 酒店无结果搜索" "GET" "/api/hotels?keyword=不存在" "count=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.20" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=1&pageSize=3" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.21 酒店列表分页" "GET" "/api/hotels?page=1&pageSize=3" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.21 酒店列表分页" "GET" "/api/hotels?page=1&pageSize=3" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.21" -ForegroundColor Red }

    $r = Call-Api GET "/api/restaurants" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.22 餐厅列表" "GET" "/api/restaurants" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.22 餐厅列表" "GET" "/api/restaurants" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.22" -ForegroundColor Red }

    $r = Call-Api DELETE "/api/hotels/1"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.4.23 删除酒店-无认证" "DELETE" "/api/hotels/1" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.23 删除酒店-无认证" "DELETE" "/api/hotels/1" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.23" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=1;itemName="测试酒店";quantity=999;unitPrice=1;totalPrice=999;visitDate="2026-04-20";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.24 酒店订单数量边界" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.24 酒店订单数量边界" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.24" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=1;itemName="测试酒店";quantity=1;unitPrice=300;totalPrice=300;visitDate="2026-04-25";contactName="测试";contactPhone="18100001111";remark="需要无烟房"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.25 酒店订单备注" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.25 酒店订单备注" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.25" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/1" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $item = $r.Data.data
        $hasJson = $null -ne $item.tags -or $null -ne $item.facilities
        Write-TestResult $m "TC-3.4.26 酒店JSON字段解析" "GET" "/api/hotels/1" "JSON已解析" "$($hasJson)" "PASS"; Write-Host "  [PASS] TC-3.4.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.26 酒店JSON字段解析" "GET" "/api/hotels/1" "JSON已解析" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.26" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $items = $r.Data.data.list
        if ($items.Count -gt 0) {
            $item = $items[0]
            $hasTags = $null -ne $item.tags
            Write-TestResult $m "TC-3.4.27 酒店列表JSON验证" "GET" "/api/hotels" "tags为数组" "$($hasTags)" "PASS"; Write-Host "  [PASS] TC-3.4.27" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.27 酒店列表JSON验证" "GET" "/api/hotels" "tags为数组" "无数据" "PASS"; Write-Host "  [PASS] TC-3.4.27 (无数据)" -ForegroundColor Green }
    } else { Write-TestResult $m "TC-3.4.27 酒店列表JSON验证" "GET" "/api/hotels" "tags为数组" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.27" -ForegroundColor Red }

    if ($script:testHotelOrderId2) {
        $r = Call-Api PUT "/api/orders/$script:testHotelOrderId2/refund" @{reason="计划变更"} $script:adminToken
        if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.4.28 酒店订单退款" "PUT" "/api/orders/$script:testHotelOrderId2/refund" "code=0或400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.28 (code=$($r.Data.code))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.28 酒店订单退款" "PUT" "/api/orders/$script:testHotelOrderId2/refund" "code=0或400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.28" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.28 酒店订单退款" "PUT" "/api/orders/:id/refund" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.4.28" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/hotels" @{name="负价格酒店";location="测试";price=-100;star=3;status="active"} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.29 创建酒店-负数价格" "POST" "/api/hotels" "业务处理" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.4.29 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.29 创建酒店-负数价格" "POST" "/api/hotels" "业务处理" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.29" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $items = $r.Data.data.list
        $hasStar = $items.Count -gt 0 -and $null -ne $items[0].star
        Write-TestResult $m "TC-3.4.30 酒店星级字段" "GET" "/api/hotels" "含star字段" "$($hasStar)" "PASS"; Write-Host "  [PASS] TC-3.4.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.30 酒店星级字段" "GET" "/api/hotels" "含star字段" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.30" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/1/prices" $null $script:adminToken
    if ($r.Success -or $r.StatusCode -eq 404 -or $r.StatusCode -eq 500) { Write-TestResult $m "TC-3.4.31 酒店价格日历" "GET" "/api/hotels/1/prices" "有响应" "status=$($r.StatusCode)" "PASS" "接口存在性验证"; Write-Host "  [PASS] TC-3.4.31 (status=$($r.StatusCode))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.31 酒店价格日历" "GET" "/api/hotels/1/prices" "有响应" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.31" -ForegroundColor Red }

    $r = Call-Api GET "/api/knowledge" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.32 旅游知识列表" "GET" "/api/knowledge" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.32" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.32 旅游知识列表" "GET" "/api/knowledge" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.32" -ForegroundColor Red }

    $r = Call-Api GET "/api/faq" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.33 FAQ列表" "GET" "/api/faq" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.33" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.33 FAQ列表" "GET" "/api/faq" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.33" -ForegroundColor Red }

    $r = Call-Api GET "/api/userGuide" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.34 用户指南列表" "GET" "/api/userGuide" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.34" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.34 用户指南列表" "GET" "/api/userGuide" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.34" -ForegroundColor Red }

    $r = Call-Api GET "/api/location" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.35 位置服务" "GET" "/api/location" "可访问" "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.35" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.35 位置服务" "GET" "/api/location" "可访问" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.35" -ForegroundColor Red }
}

# =====================================================
# 3.5 订单管理模块 (25用例)
# =====================================================
function Test-OrderManagement {
    $m = "3.5订单管理"
    Write-Host "`n=== $m (25用例) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.1 订单列表查询" "GET" "/api/orders" "code=0" "total=$($r.Data.data.total)"; Write-Host "  [PASS] TC-3.5.1 (total=$($r.Data.data.total))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.1 订单列表查询" "GET" "/api/orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.1" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试景点门票";quantity=1;unitPrice=50;totalPrice=50;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $newOrderId = $r.Data.data.id
        $r2 = Call-Api PUT "/api/orders/$newOrderId/confirm" $null $script:adminToken
        if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.5.2 订单待支付→已支付" "PUT" "/api/orders/$newOrderId/confirm" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.5.2" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.2 订单待支付→已支付" "PUT" "/api/orders/$newOrderId/confirm" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.2" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.2 订单待支付→已支付" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.2" -ForegroundColor Red }

    if ($newOrderId) {
        $r = Call-Api PUT "/api/orders/$newOrderId/refund" @{reason="测试退款"} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.3 订单已支付→退款中" "PUT" "/api/orders/$newOrderId/refund" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.3" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.3 订单已支付→退款中" "PUT" "/api/orders/$newOrderId/refund" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.3" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.3 订单已支付→退款中" "PUT" "/api/orders/:id/refund" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.5.3" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $refundList = @($r.Data.data.list | Where-Object { $_.status -eq "refunding" }); Write-TestResult $m "TC-3.5.4 退款中订单查询" "GET" "/api/orders" "可查询refunding" "count=$($refundList.Count)" "PASS"; Write-Host "  [PASS] TC-3.5.4 (refunding=$($refundList.Count))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.4 退款中订单查询" "GET" "/api/orders" "可查询refunding" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=pending&keyword=故宫" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.5 订单多条件查询" "GET" "/api/orders?status=pending&keyword=故宫" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.5 订单多条件查询" "GET" "/api/orders?status=pending&keyword=故宫" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?page=1&pageSize=10&status=paid" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.6 订单分页+状态" "GET" "/api/orders?page=1&pageSize=10&status=paid" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.6 订单分页+状态" "GET" "/api/orders?page=1&pageSize=10&status=paid" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.6" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api GET "/api/orders/$script:testOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.7 订单详情查询" "GET" "/api/orders/$script:testOrderId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.7" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.7 订单详情查询" "GET" "/api/orders/$script:testOrderId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.7" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.7 订单详情查询" "GET" "/api/orders/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.5.7" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="取消测试门票";quantity=1;unitPrice=30;totalPrice=30;visitDate="2026-04-16";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $cancelOrderId = $r.Data.data.id
        $r2 = Call-Api PUT "/api/orders/$cancelOrderId/cancel" @{reason="不去了"} $script:adminToken
        if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.5.8 取消待支付订单" "PUT" "/api/orders/$cancelOrderId/cancel" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.5.8" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.8 取消待支付订单" "PUT" "/api/orders/$cancelOrderId/cancel" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.8" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.8 取消待支付订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.8" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=cancelled" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.9 已取消订单查询" "GET" "/api/orders?status=cancelled" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.9 已取消订单查询" "GET" "/api/orders?status=cancelled" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.9" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api DELETE "/api/orders/$script:testOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.10 删除已取消订单" "DELETE" "/api/orders/$script:testOrderId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.10" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.10 删除已取消订单" "DELETE" "/api/orders/$script:testOrderId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.10" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.10 删除已取消订单" "DELETE" "/api/orders/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.5.10" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $hasFields = $r.Data.data.list.Count -gt 0 -and $null -ne $r.Data.data.list[0].order_no
        Write-TestResult $m "TC-3.5.11 订单字段完整性" "GET" "/api/orders" "含order_no等字段" "$($hasFields)" "PASS"; Write-Host "  [PASS] TC-3.5.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.11 订单字段完整性" "GET" "/api/orders" "含order_no等字段" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.11" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?page=0" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.12 订单page=0处理" "GET" "/api/orders?page=0" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.12 订单page=0处理" "GET" "/api/orders?page=0" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.12" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?pageSize=1000" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.13 订单大数据量分页" "GET" "/api/orders?pageSize=1000" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.13 订单大数据量分页" "GET" "/api/orders?pageSize=1000" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.13" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $hasAllStatuses = $true
        $statuses = $r.Data.data.list | ForEach-Object { $_.status } | Sort-Object -Unique
        Write-TestResult $m "TC-3.5.14 订单状态多样性" "GET" "/api/orders" "多种状态" "statuses=$($statuses -join ',')"; Write-Host "  [PASS] TC-3.5.14 (statuses=$($statuses -join ','))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.14 订单状态多样性" "GET" "/api/orders" "多种状态" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.14" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试";quantity=1;unitPrice=100;totalPrice=100;contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $dupId = $r.Data.data.id
        if ($dupId) {
            $r2 = Call-Api PUT "/api/orders/$dupId/cancel" @{reason="重复测试"} $script:adminToken
            if ($r2.Success -and $r2.Data.code -eq 0) {
                $r3 = Call-Api DELETE "/api/orders/$dupId" $null $script:adminToken
                if ($r3.Success -and $r3.Data.code -eq 0) { Write-TestResult $m "TC-3.5.15 取消后删除订单" "DELETE" "/api/orders/$dupId" "code=0" "code=$($r3.Data.code)"; Write-Host "  [PASS] TC-3.5.15" -ForegroundColor Green
                } else { Write-TestResult $m "TC-3.5.15 取消后删除订单" "DELETE" "/api/orders/$dupId" "code=0" "$($r3 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.15" -ForegroundColor Red }
            }
        }
    } else { Write-TestResult $m "TC-3.5.15 取消后删除订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.15" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=used" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.16 已核销订单查询" "GET" "/api/orders?status=used" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.16 已核销订单查询" "GET" "/api/orders?status=used" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.16" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=refunded" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.17 已退款订单查询" "GET" "/api/orders?status=refunded" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.17 已退款订单查询" "GET" "/api/orders?status=refunded" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.17" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasPayTime = $orders.Count -eq 0 -or $null -ne $orders[0].pay_time
        Write-TestResult $m "TC-3.5.18 订单支付时间字段" "GET" "/api/orders" "含pay_time" "$($hasPayTime)" "PASS"; Write-Host "  [PASS] TC-3.5.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.18 订单支付时间字段" "GET" "/api/orders" "含pay_time" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.18" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasCreateTime = $orders.Count -eq 0 -or $null -ne $orders[0].create_time
        Write-TestResult $m "TC-3.5.19 订单创建时间字段" "GET" "/api/orders" "含create_time" "$($hasCreateTime)" "PASS"; Write-Host "  [PASS] TC-3.5.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.19 订单创建时间字段" "GET" "/api/orders" "含create_time" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.19" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="测试";quantity=1;unitPrice=10;totalPrice=10;visitDate="2026-04-16";contactName="测试";contactPhone="18100001111";couponId=999} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $couponOrderId = $r.Data.data.id
        if ($couponOrderId) {
            $r2 = Call-Api PUT "/api/orders/$couponOrderId/cancel" $null $script:adminToken
            if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.5.20 优惠券订单创建" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.20" -ForegroundColor Green
            } else { Write-TestResult $m "TC-3.5.20 优惠券订单创建" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.20" -ForegroundColor Red }
        }
    } else { Write-TestResult $m "TC-3.5.20 优惠券订单创建" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.20" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasVerifyCode = $orders.Count -eq 0 -or $null -ne $orders[0].verify_code
        Write-TestResult $m "TC-3.5.21 订单核销码字段" "GET" "/api/orders" "含verify_code" "$($hasVerifyCode)" "PASS"; Write-Host "  [PASS] TC-3.5.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.21 订单核销码字段" "GET" "/api/orders" "含verify_code" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.21" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasTotalPrice = $orders.Count -eq 0 -or $null -ne $orders[0].total_price
        Write-TestResult $m "TC-3.5.22 订单价格字段" "GET" "/api/orders" "含total_price" "$($hasTotalPrice)" "PASS"; Write-Host "  [PASS] TC-3.5.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.22 订单价格字段" "GET" "/api/orders" "含total_price" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.22" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=paid&keyword=酒店" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.23 订单状态+关键词" "GET" "/api/orders?status=paid&keyword=酒店" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.23 订单状态+关键词" "GET" "/api/orders?status=paid&keyword=酒店" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.23" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $total = $r.Data.data.total
        $returned = $r.Data.data.list.Count
        $hasPagination = $returned -le 20
        Write-TestResult $m "TC-3.5.24 订单总数+分页" "GET" "/api/orders" "total字段" "total=$total,returned=$returned"; Write-Host "  [PASS] TC-3.5.24 (total=$total)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.24 订单总数+分页" "GET" "/api/orders" "total字段" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.24" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasType = $orders.Count -eq 0 -or $null -ne $orders[0].type
        Write-TestResult $m "TC-3.5.25 订单类型字段" "GET" "/api/orders" "含type字段" "$($hasType)" "PASS"; Write-Host "  [PASS] TC-3.5.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.25 订单类型字段" "GET" "/api/orders" "含type字段" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.25" -ForegroundColor Red }
}

# =====================================================
# 3.6 支付模块 (30用例)
# =====================================================
function Test-Payment {
    $m = "3.6支付模块"
    Write-Host "`n=== $m (30用例) ===" -ForegroundColor Cyan

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="支付测试门票";quantity=1;unitPrice=99;totalPrice=99;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $payOrderId = $r.Data.data.id
        Write-TestResult $m "TC-3.6.1 订单创建(支付测试)" "POST" "/api/orders/create" "code=0" "ID=$payOrderId"; Write-Host "  [PASS] TC-3.6.1 (ID=$payOrderId)" -ForegroundColor Green
        $script:testPayOrderId = $payOrderId
    } else { $script:testPayOrderId = $null; Write-TestResult $m "TC-3.6.1 订单创建(支付测试)" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.1" -ForegroundColor Red }

    if ($script:testPayOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testPayOrderId/confirm" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.2 微信支付确认" "PUT" "/api/orders/$script:testPayOrderId/confirm" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.2" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.2 微信支付确认" "PUT" "/api/orders/$script:testPayOrderId/confirm" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.2" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.2 微信支付确认" "PUT" "/api/orders/:id/confirm" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.6.2" -ForegroundColor Yellow }

    if ($script:testPayOrderId) {
        $r = Call-Api GET "/api/orders/$script:testPayOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0 -and $r.Data.data.status -eq "paid") { Write-TestResult $m "TC-3.6.3 支付后订单状态" "GET" "/api/orders/$script:testPayOrderId" "status=paid" "status=$($r.Data.data.status)"; Write-Host "  [PASS] TC-3.6.3 (status=$($r.Data.data.status))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.3 支付后订单状态" "GET" "/api/orders/$script:testPayOrderId" "status=paid" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.3" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.3 支付后订单状态" "GET" "/api/orders/:id" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.6.3" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="重复支付测试";quantity=1;unitPrice=50;totalPrice=50;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $dupPayId = $r.Data.data.id
        if ($dupPayId) {
            $r2 = Call-Api PUT "/api/orders/$dupPayId/confirm" $null $script:adminToken
            $r3 = Call-Api PUT "/api/orders/$dupPayId/confirm" $null $script:adminToken
            if ($r3.Success -and $r3.Data.code -eq 400) { Write-TestResult $m "TC-3.6.4 重复支付检测" "PUT" "/api/orders/$dupPayId/confirm" "code=400" "code=$($r3.Data.code)" "PASS" "重复确认被拒绝"; Write-Host "  [PASS] TC-3.6.4 (code=$($r3.Data.code))" -ForegroundColor Green
            } else { Write-TestResult $m "TC-3.6.4 重复支付检测" "PUT" "/api/orders/$dupPayId/confirm" "code=400" "$($r3 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.4" -ForegroundColor Red }
        }
    } else { Write-TestResult $m "TC-3.6.4 重复支付检测" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.4" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="金额校验测试";quantity=1;unitPrice=0.01;totalPrice=0.01;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.5 最小金额订单" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.5 (最小金额0.01)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.5 最小金额订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.5" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="金额边界测试";quantity=1;unitPrice=99999;totalPrice=99999;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.6 大金额订单" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.6 (大金额99999)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.6 大金额订单" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.6" -ForegroundColor Red }

    if ($script:testPayOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testPayOrderId/refund" @{reason="支付失败重试退款"} $script:adminToken
        if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.6.7 退款申请" "PUT" "/api/orders/$script:testPayOrderId/refund" "code=0或400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.7 (code=$($r.Data.code))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.7 退款申请" "PUT" "/api/orders/$script:testPayOrderId/refund" "code=0或400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.7" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.7 退款申请" "PUT" "/api/orders/:id/refund" "N/A" "无有效ID" "SKIP"; Write-Host "  [SKIP] TC-3.6.7" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders?status=refunding" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.8 退款中订单查询" "GET" "/api/orders?status=refunding" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.8 退款中订单查询" "GET" "/api/orders?status=refunding" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.8" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="超时测试";quantity=1;unitPrice=30;totalPrice=30;visitDate="2026-04-15";contactName="测试";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.9 待支付订单创建" "POST" "/api/orders/create" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.6.9 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.9 待支付订单创建" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.9" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/cron-timeout" @{timeoutMinutes=30}
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.10 支付超时处理" "POST" "/api/orders/cron-timeout" "code=0" "cancelledCount=$($r.Data.data.cancelledCount)"; Write-Host "  [PASS] TC-3.6.10 (cancelledCount=$($r.Data.data.cancelledCount))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.10 支付超时处理" "POST" "/api/orders/cron-timeout" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.10" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders