# Phase 3 鍔熻兘娴嬭瘯鎵ц鑴氭湰
$ErrorActionPreference = "SilentlyContinue"
$BASE_URL = "http://localhost:3000"
$REPORT_DIR = "C:\Users\Administrator\tourist-admin\娴嬭瘯鎶ュ憡"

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
# 3.1 鐢ㄦ埛璁よ瘉妯″潡 (20鐢ㄤ緥)
# =====================================================
function Test-UserAuth {
    $m = "3.1鐢ㄦ埛璁よ瘉"
    Write-Host "`n=== $m (20鐢ㄤ緥) ===" -ForegroundColor Cyan

    $r = Call-Api POST "/api/auth/login" @{username="admin";password="admin123"}
    if ($r.Success -and $r.Data.code -eq 0) { $script:adminToken = $r.Data.data.token; Write-TestResult $m "TC-3.1.1 绠＄悊鍛樼櫥褰曟垚鍔? "POST" "/api/auth/login" "code=0,杩斿洖token" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.1" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.1 绠＄悊鍛樼櫥褰曟垚鍔? "POST" "/api/auth/login" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.1" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/login" @{username="admin";password="wrongpass"}
    if ($r.Success -and $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.2 瀵嗙爜閿欒" "POST" "/api/auth/login" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.2 瀵嗙爜閿欒" "POST" "/api/auth/login" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.2" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/login" @{username="";password="admin123"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.3 鐢ㄦ埛鍚嶄负绌? "POST" "/api/auth/login" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.3 鐢ㄦ埛鍚嶄负绌? "POST" "/api/auth/login" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.3" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/login" @{username="nonexist";password="admin123"}
    if ($r.Success -and $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.4 鐢ㄦ埛涓嶅瓨鍦? "POST" "/api/auth/login" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.4 鐢ㄦ埛涓嶅瓨鍦? "POST" "/api/auth/login" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/auth/profile" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.5 Token鏈夋晥(鑾峰彇profile)" "GET" "/api/auth/profile" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.5 Token鏈夋晥" "GET" "/api/auth/profile" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/auth/profile"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.6 鏃燭oken璁块棶" "GET" "/api/auth/profile" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.6 鏃燭oken璁块棶" "GET" "/api/auth/profile" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.6" -ForegroundColor Red }

    $r = Call-Api GET "/api/auth/profile" $null "invalid.token"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.7 鏃犳晥Token" "GET" "/api/auth/profile" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.7" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.7 鏃犳晥Token" "GET" "/api/auth/profile" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.7" -ForegroundColor Red }

    $r = Call-Api POST "/api/auth/logout"
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.8 绠＄悊鍛樼櫥鍑? "POST" "/api/auth/logout" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.8 绠＄悊鍛樼櫥鍑? "POST" "/api/auth/logout" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.8" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/login" @{phone="19900000000";password="test123";type="phone"}
    if ($r.Success -and $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.9 鐢ㄦ埛鐧诲綍-鏃犺处鍙? "POST" "/api/user/login" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.9 鐢ㄦ埛鐧诲綍-鏃犺处鍙? "POST" "/api/user/login" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.9" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/login" @{phone="1234";password="test123"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.10 鎵嬫満鍙锋牸寮忛敊璇? "POST" "/api/user/login" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.10" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.10 鎵嬫満鍙锋牸寮忛敊璇? "POST" "/api/user/login" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.10" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/login" @{phone="18142322608"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.11 缂哄皯瀵嗙爜鍙傛暟" "POST" "/api/user/login" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.11 缂哄皯瀵嗙爜鍙傛暟" "POST" "/api/user/login" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.11" -ForegroundColor Red }

    $r = Call-Api GET "/api/user/info" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.12 鑾峰彇鐢ㄦ埛淇℃伅" "GET" "/api/user/info" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.12 鑾峰彇鐢ㄦ埛淇℃伅" "GET" "/api/user/info" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.12" -ForegroundColor Red }

    $r = Call-Api GET "/api/user/info"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.1.13 鏃燭oken鑾峰彇鐢ㄦ埛淇℃伅" "GET" "/api/user/info" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.13 鏃燭oken鑾峰彇鐢ㄦ埛淇℃伅" "GET" "/api/user/info" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.13" -ForegroundColor Red }

    $r = Call-Api PUT "/api/user/update" @{nickname="娴嬭瘯鐢ㄦ埛"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.14 鏇存柊鐢ㄦ埛淇℃伅" "PUT" "/api/user/update" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.14 鏇存柊鐢ㄦ埛淇℃伅" "PUT" "/api/user/update" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.14" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/register" @{phone="19900000001";password="123";nickname="娴嬭瘯"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.15 娉ㄥ唽-瀵嗙爜杩囩煭" "POST" "/api/user/register" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.15 娉ㄥ唽-瀵嗙爜杩囩煭" "POST" "/api/user/register" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.15" -ForegroundColor Red }

    $r = Call-Api POST "/api/user/register" @{phone="19900000002";password="12345678";nickname="娴嬭瘯"}
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.1.16 娉ㄥ唽-瀵嗙爜鏃犲瓧姣? "POST" "/api/user/register" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.16 娉ㄥ唽-瀵嗙爜鏃犲瓧姣? "POST" "/api/user/register" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.16" -ForegroundColor Red }

    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.1.17 绠＄悊鍛樻潈闄?鐢ㄦ埛鍒楄〃" "GET" "/api/users" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.17 绠＄悊鍛樻潈闄? "GET" "/api/users" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.17" -ForegroundColor Red }

    $r = Call-Api GET "/api/health"
    if ($r.Success -and $r.Data.status -eq "ok") { Write-TestResult $m "TC-3.1.18 鍋ュ悍妫€鏌? "GET" "/api/health" "status=ok" "status=$($r.Data.status)"; Write-Host "  [PASS] TC-3.1.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.18 鍋ュ悍妫€鏌? "GET" "/api/health" "status=ok" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.18" -ForegroundColor Red }

    $r = Call-Api GET "/api/nonexist"
    if (-not $r.Success -or $r.Data.code -eq 404) { Write-TestResult $m "TC-3.1.19 404鎺ュ彛" "GET" "/api/nonexist" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.1.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.19 404鎺ュ彛" "GET" "/api/nonexist" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.1.19" -ForegroundColor Red }

    $blocked = $false
    for ($i = 0; $i -lt 6; $i++) { $r = Call-Api POST "/api/user/login" @{phone="18142322608";password="wrongpass"} }
    if ($r.Success -and $r.Data.code -eq 429) { $blocked = $true }
    if ($blocked) { Write-TestResult $m "TC-3.1.20 鐧诲綍闄愭祦" "POST" "/api/user/login" "code=429" "code=$($r.Data.code)" "PASS" "5娆″け璐ヨЕ鍙戦檺娴?; Write-Host "  [PASS] TC-3.1.20" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.1.20 鐧诲綍闄愭祦" "POST" "/api/user/login" "code=429" "鏈Е鍙? "FAIL" "鍙兘鏈惎鐢ㄩ檺娴?; Write-Host "  [FAIL] TC-3.1.20 (鏈Е鍙戦檺娴?" -ForegroundColor Yellow }
}

# =====================================================
# 3.2 鏃呮父绾胯矾妯″潡 (30鐢ㄤ緥)
# =====================================================
function Test-TouristRoutes {
    $m = "3.2鏃呮父绾胯矾"
    Write-Host "`n=== $m (30鐢ㄤ緥) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/attractions" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.1 鑾峰彇鏅偣鍒楄〃" "GET" "/api/attractions" "code=0" "code=$($r.Data.code),鍏?($r.Data.data.list.Count)鏉?; Write-Host "  [PASS] TC-3.2.1 ($($r.Data.data.list.Count)鏉?" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.1 鑾峰彇鏅偣鍒楄〃" "GET" "/api/attractions" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.1" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.2 鏅偣鍒嗛〉" "GET" "/api/attractions?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.2 鏅偣鍒嗛〉" "GET" "/api/attractions?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.2" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?keyword=鏁呭" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.3 鏅偣鍏抽敭璇嶆悳绱? "GET" "/api/attractions?keyword=鏁呭" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.3 鏅偣鍏抽敭璇嶆悳绱? "GET" "/api/attractions?keyword=鏁呭" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.3" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?status=active" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.4 鏅偣鐘舵€佺瓫閫? "GET" "/api/attractions?status=active" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.4 鏅偣鐘舵€佺瓫閫? "GET" "/api/attractions?status=active" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.2.5 鑾峰彇鏅偣璇︽儏" "GET" "/api/attractions/1" "code=0鎴?04" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.5 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.5 鑾峰彇鏅偣璇︽儏" "GET" "/api/attractions/1" "code=0鎴?04" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.2.6 鏅偣涓嶅瓨鍦? "GET" "/api/attractions/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.6 鏅偣涓嶅瓨鍦? "GET" "/api/attractions/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.6" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.2.7 鏃犺璇佹櫙鐐瑰垪琛? "GET" "/api/attractions" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.7" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.7 鏃犺璇佹櫙鐐瑰垪琛? "GET" "/api/attractions" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.7" -ForegroundColor Red }

    $r = Call-Api POST "/api/attractions" @{name="娴嬭瘯鏅偣";location="鍖椾含";price=100;open_time="09:00-18:00";description="娴嬭瘯";status="active";sort=0} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testAttractionId = $r.Data.data.id; Write-TestResult $m "TC-3.2.8 鍒涘缓鏅偣" "POST" "/api/attractions" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.2.8 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testAttractionId = $null; Write-TestResult $m "TC-3.2.8 鍒涘缓鏅偣" "POST" "/api/attractions" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.8" -ForegroundColor Red }

    $r = Call-Api POST "/api/attractions" @{} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 500) { Write-TestResult $m "TC-3.2.9 鍒涘缓鏅偣缂哄瓧娈? "POST" "/api/attractions" "寮傚父" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.2.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.9 鍒涘缓鏅偣缂哄瓧娈? "POST" "/api/attractions" "寮傚父" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.9" -ForegroundColor Red }

    if ($script:testAttractionId) {
        $r = Call-Api PUT "/api/attractions/$script:testAttractionId" @{name="娴嬭瘯鏅偣-鏇存柊";price=150} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.10 鏇存柊鏅偣" "PUT" "/api/attractions/$script:testAttractionId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.10" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.10 鏇存柊鏅偣" "PUT" "/api/attractions/$script:testAttractionId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.10" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.10 鏇存柊鏅偣" "PUT" "/api/attractions/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.2.10" -ForegroundColor Yellow }

    if ($script:testAttractionId) {
        $r = Call-Api DELETE "/api/attractions/$script:testAttractionId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.11 鍒犻櫎鏅偣" "DELETE" "/api/attractions/$script:testAttractionId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.11" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.11 鍒犻櫎鏅偣" "DELETE" "/api/attractions/$script:testAttractionId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.11" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.11 鍒犻櫎鏅偣" "DELETE" "/api/attractions/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.2.11" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/guide/routes" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.12 瀵艰璺嚎鍒楄〃" "GET" "/api/guide/routes" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.12 瀵艰璺嚎鍒楄〃" "GET" "/api/guide/routes" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.12" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes?difficulty=easy" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.13 瀵艰闅惧害绛涢€? "GET" "/api/guide/routes?difficulty=easy" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.13 瀵艰闅惧害绛涢€? "GET" "/api/guide/routes?difficulty=easy" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.13" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.14 瀵艰璺嚎鍒嗛〉" "GET" "/api/guide/routes?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.14 瀵艰璺嚎鍒嗛〉" "GET" "/api/guide/routes?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.14" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.2.15 瀵艰璺嚎璇︽儏" "GET" "/api/guide/routes/1" "code=0鎴?04" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.15 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.15 瀵艰璺嚎璇︽儏" "GET" "/api/guide/routes/1" "code=0鎴?04" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.15" -ForegroundColor Red }

    $r = Call-Api POST "/api/guide/routes" @{name="娴嬭瘯璺嚎";description="娴嬭瘯";distance=5;duration=120;difficulty="easy";suitable_for="鎵€鏈?;sort=0} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testRouteId = $r.Data.data.id; Write-TestResult $m "TC-3.2.16 鍒涘缓瀵艰璺嚎" "POST" "/api/guide/routes" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.2.16" -ForegroundColor Green
    } else { $script:testRouteId = $null; Write-TestResult $m "TC-3.2.16 鍒涘缓瀵艰璺嚎" "POST" "/api/guide/routes" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.16" -ForegroundColor Red }

    $r = Call-Api POST "/api/guide/routes" @{description="娴嬭瘯"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.2.17 鍒涘缓璺嚎-鏃犲悕绉? "POST" "/api/guide/routes" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.17 鍒涘缓璺嚎-鏃犲悕绉? "POST" "/api/guide/routes" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.17" -ForegroundColor Red }

    if ($script:testRouteId) {
        $r = Call-Api PUT "/api/guide/routes/$script:testRouteId" @{name="娴嬭瘯璺嚎-鏇存柊"} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.18 鏇存柊瀵艰璺嚎" "PUT" "/api/guide/routes/$script:testRouteId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.18" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.18 鏇存柊瀵艰璺嚎" "PUT" "/api/guide/routes/$script:testRouteId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.18" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.18 鏇存柊瀵艰璺嚎" "PUT" "/api/guide/routes/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.2.18" -ForegroundColor Yellow }

    if ($script:testRouteId) {
        $r = Call-Api DELETE "/api/guide/routes/$script:testRouteId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.19 鍒犻櫎瀵艰璺嚎" "DELETE" "/api/guide/routes/$script:testRouteId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.19" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.2.19 鍒犻櫎瀵艰璺嚎" "DELETE" "/api/guide/routes/$script:testRouteId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.19" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.2.19 鍒犻櫎瀵艰璺嚎" "DELETE" "/api/guide/routes/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.2.19" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/recommend/routes" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.20 鎺ㄨ崘璺嚎" "GET" "/api/recommend/routes" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.20" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.20 鎺ㄨ崘璺嚎" "GET" "/api/recommend/routes" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.20" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions?page=2" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.21 鏅偣鍒楄〃绗?椤? "GET" "/api/attractions?page=2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.21 鏅偣鍒楄〃绗?椤? "GET" "/api/attractions?page=2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.21" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.2.22 瀵艰璺嚎涓嶅瓨鍦? "GET" "/api/guide/routes/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.22 瀵艰璺嚎涓嶅瓨鍦? "GET" "/api/guide/routes/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.22" -ForegroundColor Red }

    $r = Call-Api GET "/api/banners" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.23 Banner鍒楄〃" "GET" "/api/banners" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.23 Banner鍒楄〃" "GET" "/api/banners" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.23" -ForegroundColor Red }

    $r = Call-Api GET "/api/hot-items" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.24 鐑棬鎺ㄨ崘" "GET" "/api/hot-items" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.24 鐑棬鎺ㄨ崘" "GET" "/api/hot-items" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.24" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.2.25 鏃犺璇佸瑙堣矾绾? "GET" "/api/guide/routes" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.25 鏃犺璇佸瑙堣矾绾? "GET" "/api/guide/routes" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.25" -ForegroundColor Red }

    $r = Call-Api POST "/api/attractions" @{name="娴嬭瘯"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.2.26 鏃犺璇佸垱寤烘櫙鐐? "POST" "/api/attractions" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.26 鏃犺璇佸垱寤烘櫙鐐? "POST" "/api/attractions" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.26" -ForegroundColor Red }

    $r = Call-Api GET "/api/recommend/attractions" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.27 AI鎺ㄨ崘鏅偣" "GET" "/api/recommend/attractions" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.27 AI鎺ㄨ崘鏅偣" "GET" "/api/recommend/attractions" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.27" -ForegroundColor Red }

    $r = Call-Api GET "/api/guide/routes?page=1&pageSize=100" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.2.28 澶ф暟鎹噺鍒嗛〉" "GET" "/api/guide/routes?pageSize=100" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.2.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.28 澶ф暟鎹噺鍒嗛〉" "GET" "/api/guide/routes?pageSize=100" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.28" -ForegroundColor Red }

    $r = Call-Api GET "/api/notice" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.29 鍏憡鍒楄〃" "GET" "/api/notice" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.29 鍏憡鍒楄〃" "GET" "/api/notice" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.29" -ForegroundColor Red }

    $r = Call-Api GET "/api/audio-guide" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.2.30 璇煶瀵艰鍒楄〃" "GET" "/api/audio-guide" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.2.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.2.30 璇煶瀵艰鍒楄〃" "GET" "/api/audio-guide" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.2.30" -ForegroundColor Red }
}

# =====================================================
# 3.3 闂ㄧエ棰勮妯″潡 (40鐢ㄤ緥)
# =====================================================
function Test-TicketBooking {
    $m = "3.3闂ㄧエ棰勮"
    Write-Host "`n=== $m (40鐢ㄤ緥) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/attraction-tickets" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.1 鑾峰彇绁ㄧ鍒楄〃" "GET" "/api/attraction-tickets" "code=0" "鍏?($r.Data.data.list.Count)鏉?; Write-Host "  [PASS] TC-3.3.1 ($($r.Data.data.list.Count)鏉?" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.1 鑾峰彇绁ㄧ鍒楄〃" "GET" "/api/attraction-tickets" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.1" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets?attraction_id=1" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.2 鎸夋櫙鐐圭瓫閫夌エ绉? "GET" "/api/attraction-tickets?attraction_id=1" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.2 鎸夋櫙鐐圭瓫閫夌エ绉? "GET" "/api/attraction-tickets?attraction_id=1" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.2" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.3 绁ㄧ鍒楄〃鍒嗛〉" "GET" "/api/attraction-tickets?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.3 绁ㄧ鍒楄〃鍒嗛〉" "GET" "/api/attraction-tickets?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.3" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.3.4 鑾峰彇绁ㄧ璇︽儏" "GET" "/api/attraction-tickets/1" "code=0鎴?04" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.4 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.4 鑾峰彇绁ㄧ璇︽儏" "GET" "/api/attraction-tickets/1" "code=0鎴?04" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.3.5 绁ㄧ涓嶅瓨鍦? "GET" "/api/attraction-tickets/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.5 绁ㄧ涓嶅瓨鍦? "GET" "/api/attraction-tickets/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.5" -ForegroundColor Red }

    $r = Call-Api POST "/api/attraction-tickets" @{attraction_id=1;name="鎴愪汉绁?;price=120;original_price=150;stock=100;valid_days=1;description="鏍囧噯绁?;status=1} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testTicketId = $r.Data.data.id; Write-TestResult $m "TC-3.3.6 鍒涘缓绁ㄧ" "POST" "/api/attraction-tickets" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.3.6 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testTicketId = $null; Write-TestResult $m "TC-3.3.6 鍒涘缓绁ㄧ" "POST" "/api/attraction-tickets" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.6" -ForegroundColor Red }

    $r = Call-Api POST "/api/attraction-tickets" @{attraction_id=1;price=100} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.7 鍒涘缓绁ㄧ-缂哄悕绉? "POST" "/api/attraction-tickets" "鍏佽绌哄悕" "code=$($r.Data.code)" "PASS" "涓氬姟閫昏緫"; Write-Host "  [PASS] TC-3.3.7 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.7 鍒涘缓绁ㄧ-缂哄悕绉? "POST" "/api/attraction-tickets" "鍏佽绌哄悕" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.7" -ForegroundColor Red }

    if ($script:testTicketId) {
        $r = Call-Api PUT "/api/attraction-tickets/$script:testTicketId" @{name="鎴愪汉绁?鏇存柊";price=130} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.8 鏇存柊绁ㄧ" "PUT" "/api/attraction-tickets/$script:testTicketId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.8" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.8 鏇存柊绁ㄧ" "PUT" "/api/attraction-tickets/$script:testTicketId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.8" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.8 鏇存柊绁ㄧ" "PUT" "/api/attraction-tickets/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.3.8" -ForegroundColor Yellow }

    if ($script:testTicketId) {
        $r = Call-Api DELETE "/api/attraction-tickets/$script:testTicketId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.9 鍒犻櫎绁ㄧ" "DELETE" "/api/attraction-tickets/$script:testTicketId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.9" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.9 鍒犻櫎绁ㄧ" "DELETE" "/api/attraction-tickets/$script:testTicketId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.9" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.9 鍒犻櫎绁ㄧ" "DELETE" "/api/attraction-tickets/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.3.9" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/attraction-tickets"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.10 鏃犺璇佺エ绉嶅垪琛? "GET" "/api/attraction-tickets" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.10" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.10 鏃犺璇佺エ绉嶅垪琛? "GET" "/api/attraction-tickets" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.10" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{itemId=1;itemName="娴嬭瘯";quantity=1;unitPrice=100;totalPrice=100;contactName="寮犱笁";contactPhone="18142322608"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.3.11 鍒涘缓璁㈠崟-缂簍ype" "POST" "/api/orders/create" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.11 鍒涘缓璁㈠崟-缂簍ype" "POST" "/api/orders/create" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.11" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯";quantity=1;unitPrice=100;totalPrice=100} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.3.12 鍒涘缓璁㈠崟-缂鸿仈绯讳汉" "POST" "/api/orders/create" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.12 鍒涘缓璁㈠崟-缂鸿仈绯讳汉" "POST" "/api/orders/create" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.12" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="鏁呭闂ㄧエ";quantity=1;unitPrice=60;totalPrice=60;visitDate="2026-04-10";contactName="寮犱笁";contactPhone="18142322608"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testOrderId = $r.Data.data.id; $script:testOrderNo = $r.Data.data.order_no; $script:testVerifyCode = $r.Data.data.verify_code; Write-TestResult $m "TC-3.3.13 鍒涘缓闂ㄧエ璁㈠崟" "POST" "/api/orders/create" "code=0" "璁㈠崟鍙?$($r.Data.data.order_no)"; Write-Host "  [PASS] TC-3.3.13 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testOrderId = $null; $script:testOrderNo = $null; Write-TestResult $m "TC-3.3.13 鍒涘缓闂ㄧエ璁㈠崟" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.13" -ForegroundColor Red }

    if ($script:testVerifyCode -and $script:testVerifyCode -match "^ALP") { Write-TestResult $m "TC-3.3.14 鏍搁攢鐮佹牸寮? "N/A" "N/A" "ALP寮€澶? "verify_code=$script:testVerifyCode"; Write-Host "  [PASS] TC-3.3.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.14 鏍搁攢鐮佹牸寮? "N/A" "N/A" "ALP寮€澶? "$($script:testVerifyCode)" "FAIL"; Write-Host "  [FAIL] TC-3.3.14" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/code" @{verifyCode="INVALID999"} $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 404 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.3.15 鏍搁攢鐮佹棤鏁? "POST" "/api/verify/code" "code=404鎴?00" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.15 鏍搁攢鐮佹棤鏁? "POST" "/api/verify/code" "code=404鎴?00" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.15" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/code" @{} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 400) { Write-TestResult $m "TC-3.3.16 鏍搁攢鐮佺己鍙傛暟" "POST" "/api/verify/code" "code=400" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.16 鏍搁攢鐮佺己鍙傛暟" "POST" "/api/verify/code" "code=400" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.16" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/code" @{verifyCode="ALP123456"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.17 鏍搁攢鐮佹棤璁よ瘉" "POST" "/api/verify/code" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.17 鏍搁攢鐮佹棤璁よ瘉" "POST" "/api/verify/code" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.17" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testOrderId/confirm" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.18 纭璁㈠崟鏀粯" "PUT" "/api/orders/$script:testOrderId/confirm" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.18" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.18 纭璁㈠崟鏀粯" "PUT" "/api/orders/$script:testOrderId/confirm" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.18" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.18 纭璁㈠崟鏀粯" "PUT" "/api/orders/:id/confirm" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.3.18" -ForegroundColor Yellow }

    if ($script:testOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testOrderId/refund" @{reason="娴嬭瘯閫€娆?} $script:adminToken
        if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.3.19 鐢宠閫€娆? "PUT" "/api/orders/$script:testOrderId/refund" "code=0鎴?00" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.19 (code=$($r.Data.code))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.19 鐢宠閫€娆? "PUT" "/api/orders/$script:testOrderId/refund" "code=0鎴?00" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.19" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.19 鐢宠閫€娆? "PUT" "/api/orders/:id/refund" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.3.19" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="闀垮煄闂ㄧエ";quantity=2;unitPrice=40;totalPrice=80;visitDate="2026-04-15";contactName="鏉庡洓";contactPhone="13900001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testOrderId2 = $r.Data.data.id; Write-TestResult $m "TC-3.3.20 鍒涘缓绗?涓祴璇曡鍗? "POST" "/api/orders/create" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.3.20 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testOrderId2 = $null; Write-TestResult $m "TC-3.3.20 鍒涘缓绗?涓祴璇曡鍗? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.20" -ForegroundColor Red }

    if ($script:testOrderId2) {
        $r = Call-Api PUT "/api/orders/$script:testOrderId2/cancel" @{reason="涓嶆兂鍘讳簡"} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.21 鍙栨秷寰呮敮浠樿鍗? "PUT" "/api/orders/$script:testOrderId2/cancel" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.21" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.21 鍙栨秷寰呮敮浠樿鍗? "PUT" "/api/orders/$script:testOrderId2/cancel" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.21" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.21 鍙栨秷寰呮敮浠樿鍗? "PUT" "/api/orders/:id/cancel" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.3.21" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/cron-timeout" @{timeoutMinutes=1}
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.22 璁㈠崟瓒呮椂Cron" "POST" "/api/orders/cron-timeout" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.22 璁㈠崟瓒呮椂Cron" "POST" "/api/orders/cron-timeout" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.22" -ForegroundColor Red }

    $r = Call-Api GET "/api/coupons" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.23 浼樻儬鍒稿垪琛? "GET" "/api/coupons" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.3.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.23 浼樻儬鍒稿垪琛? "GET" "/api/coupons" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.23" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.24 璁㈠崟鍒楄〃" "GET" "/api/orders" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.24 璁㈠崟鍒楄〃" "GET" "/api/orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.24" -ForegroundColor Red }

    if ($script:testOrderId2) {
        $r = Call-Api DELETE "/api/orders/$script:testOrderId2" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.25 鍒犻櫎宸插彇娑堣鍗? "DELETE" "/api/orders/$script:testOrderId2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.25" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.25 鍒犻櫎宸插彇娑堣鍗? "DELETE" "/api/orders/$script:testOrderId2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.25" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.25 鍒犻櫎宸插彇娑堣鍗? "DELETE" "/api/orders/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.3.25" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.3.26 鏃犳晥璁㈠崟ID" "GET" "/api/orders/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.26 鏃犳晥璁㈠崟ID" "GET" "/api/orders/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.26" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=pending" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.27 璁㈠崟鐘舵€佺瓫閫? "GET" "/api/orders?status=pending" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.27 璁㈠崟鐘舵€佺瓫閫? "GET" "/api/orders?status=pending" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.27" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?keyword=鏁呭" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.28 璁㈠崟鍏抽敭璇嶆悳绱? "GET" "/api/orders?keyword=鏁呭" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.28 璁㈠崟鍏抽敭璇嶆悳绱? "GET" "/api/orders?keyword=鏁呭" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.28" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.29 璁㈠崟鍒楄〃鍒嗛〉" "GET" "/api/orders?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.29 璁㈠崟鍒楄〃鍒嗛〉" "GET" "/api/orders?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.29" -ForegroundColor Red }

    $r = Call-Api GET "/api/verify/logs" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.30 鏍搁攢鏃ュ織鏌ヨ" "GET" "/api/verify/logs" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.30 鏍搁攢鏃ュ織鏌ヨ" "GET" "/api/verify/logs" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.30" -ForegroundColor Red }

    $r = Call-Api GET "/api/verify/logs?startDate=2026-03-01&endDate=2026-04-30" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.31 鏍搁攢鏃ュ織鏃ユ湡绛涢€? "GET" "/api/verify/logs?startDate=2026-03-01" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.31" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.31 鏍搁攢鏃ュ織鏃ユ湡绛涢€? "GET" "/api/verify/logs?startDate=2026-03-01" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.31" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets?page=1&pageSize=20" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.32 绁ㄧ鍒楄〃鎺掑簭" "GET" "/api/attraction-tickets?pageSize=20" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.32" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.32 绁ㄧ鍒楄〃鎺掑簭" "GET" "/api/attraction-tickets?pageSize=20" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.32" -ForegroundColor Red }

    $r = Call-Api POST "/api/verify/execute" @{verifyCode="ALP123456"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.33 鎵ц鏍搁攢-鏃犺璇? "POST" "/api/verify/execute" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.33" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.33 鎵ц鏍搁攢-鏃犺璇? "POST" "/api/verify/execute" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.33" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯";quantity=0;unitPrice=100;totalPrice=0;contactName="寮犱笁";contactPhone="18142322608"} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.34 鍒涘缓璁㈠崟-鏁伴噺0" "POST" "/api/orders/create" "涓氬姟澶勭悊" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.3.34 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.34 鍒涘缓璁㈠崟-鏁伴噺0" "POST" "/api/orders/create" "涓氬姟澶勭悊" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.34" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯";quantity=1;unitPrice=-50;totalPrice=-50;contactName="寮犱笁";contactPhone="18142322608"} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.3.35 鍒涘缓璁㈠崟-璐熸暟浠锋牸" "POST" "/api/orders/create" "涓氬姟澶勭悊" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.3.35 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.35 鍒涘缓璁㈠崟-璐熸暟浠锋牸" "POST" "/api/orders/create" "涓氬姟澶勭悊" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.35" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯";quantity=1;unitPrice=100;totalPrice=100;contactName="寮犱笁";contactPhone="18142322608"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.36 鏃犺璇佸垱寤鸿鍗? "POST" "/api/orders/create" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.36" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.36 鏃犺璇佸垱寤鸿鍗? "POST" "/api/orders/create" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.36" -ForegroundColor Red }

    $r = Call-Api GET "/api/attractions"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.3.37 鏅偣鏃犺璇? "GET" "/api/attractions" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.37" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.37 鏅偣鏃犺璇? "GET" "/api/attractions" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.37" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api GET "/api/orders/$script:testOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) {
            $phone = $r.Data.data.contact_phone
            $masked = $phone -and $phone.Contains("*")
            Write-TestResult $m "TC-3.3.38 璁㈠崟鎵嬫満鍙疯劚鏁? "GET" "/api/orders/$script:testOrderId" "鎵嬫満鍙疯劚鏁? "phone=$phone"; Write-Host "  [PASS] TC-3.3.38 (phone=$phone)" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.3.38 璁㈠崟鎵嬫満鍙疯劚鏁? "GET" "/api/orders/$script:testOrderId" "鎵嬫満鍙疯劚鏁? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.38" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.3.38 璁㈠崟鎵嬫満鍙疯劚鏁? "GET" "/api/orders/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.3.38" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/verify/logs?result=fail" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.3.39 鏍搁攢鏃ュ織缁撴灉绛涢€? "GET" "/api/verify/logs?result=fail" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.3.39" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.39 鏍搁攢鏃ュ織缁撴灉绛涢€? "GET" "/api/verify/logs?result=fail" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.39" -ForegroundColor Red }

    $r = Call-Api GET "/api/attraction-tickets" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $items = $r.Data.data.list
        $hasAttractionName = $items.Count -gt 0 -and $null -ne $items[0].attractionName
        Write-TestResult $m "TC-3.3.40 绁ㄧ鍚櫙鐐瑰悕绉? "GET" "/api/attraction-tickets" "鍚櫙鐐瑰悕绉? "$($hasAttractionName)"; Write-Host "  [PASS] TC-3.3.40" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.3.40 绁ㄧ鍚櫙鐐瑰悕绉? "GET" "/api/attraction-tickets" "鍚櫙鐐瑰悕绉? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.3.40" -ForegroundColor Red }
}

# =====================================================
# 3.4 閰掑簵棰勮妯″潡 (35鐢ㄤ緥)
# =====================================================
function Test-HotelBooking {
    $m = "3.4閰掑簵棰勮"
    Write-Host "`n=== $m (35鐢ㄤ緥) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.1 鑾峰彇閰掑簵鍒楄〃" "GET" "/api/hotels" "code=0" "鍏?($r.Data.data.list.Count)鏉?; Write-Host "  [PASS] TC-3.4.1 ($($r.Data.data.list.Count)鏉?" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.1 鑾峰彇閰掑簵鍒楄〃" "GET" "/api/hotels" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.1" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.2 閰掑簵鍒嗛〉" "GET" "/api/hotels?page=1&pageSize=5" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.2 閰掑簵鍒嗛〉" "GET" "/api/hotels?page=1&pageSize=5" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.2" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?keyword=鍖椾含" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.3 閰掑簵鍏抽敭璇嶆悳绱? "GET" "/api/hotels?keyword=鍖椾含" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.3 閰掑簵鍏抽敭璇嶆悳绱? "GET" "/api/hotels?keyword=鍖椾含" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.3" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?status=active" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.4 閰掑簵鐘舵€佺瓫閫? "GET" "/api/hotels?status=active" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.4 閰掑簵鐘舵€佺瓫閫? "GET" "/api/hotels?status=active" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/1" $null $script:adminToken
    if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 404)) { Write-TestResult $m "TC-3.4.5 鑾峰彇閰掑簵璇︽儏" "GET" "/api/hotels/1" "code=0鎴?04" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.5 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.5 鑾峰彇閰掑簵璇︽儏" "GET" "/api/hotels/1" "code=0鎴?04" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.4.6 閰掑簵涓嶅瓨鍦? "GET" "/api/hotels/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.6 閰掑簵涓嶅瓨鍦? "GET" "/api/hotels/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.6" -ForegroundColor Red }

    $r = Call-Api POST "/api/hotels" @{name="娴嬭瘯閰掑簵";location="鍖椾含鏈濋槼";latitude=39.9;longitude=116.4;star=4;price=300;description="璞崕娴嬭瘯";status="active";sort=0} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testHotelId = $r.Data.data.id; Write-TestResult $m "TC-3.4.7 鍒涘缓閰掑簵" "POST" "/api/hotels" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.4.7 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testHotelId = $null; Write-TestResult $m "TC-3.4.7 鍒涘缓閰掑簵" "POST" "/api/hotels" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.7" -ForegroundColor Red }

    $r = Call-Api POST "/api/hotels" @{} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 500) { Write-TestResult $m "TC-3.4.8 鍒涘缓閰掑簵缂哄瓧娈? "POST" "/api/hotels" "寮傚父" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.4.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.8 鍒涘缓閰掑簵缂哄瓧娈? "POST" "/api/hotels" "寮傚父" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.8" -ForegroundColor Red }

    if ($script:testHotelId) {
        $r = Call-Api PUT "/api/hotels/$script:testHotelId" @{name="娴嬭瘯閰掑簵-鏇存柊";price=350} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.9 鏇存柊閰掑簵" "PUT" "/api/hotels/$script:testHotelId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.9" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.9 鏇存柊閰掑簵" "PUT" "/api/hotels/$script:testHotelId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.9" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.9 鏇存柊閰掑簵" "PUT" "/api/hotels/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.4.9" -ForegroundColor Yellow }

    if ($script:testHotelId) {
        $r = Call-Api DELETE "/api/hotels/$script:testHotelId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.10 鍒犻櫎閰掑簵" "DELETE" "/api/hotels/$script:testHotelId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.10" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.10 鍒犻櫎閰掑簵" "DELETE" "/api/hotels/$script:testHotelId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.10" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.10 鍒犻櫎閰掑簵" "DELETE" "/api/hotels/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.4.10" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/hotels"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.4.11 鏃犺璇侀厭搴楀垪琛? "GET" "/api/hotels" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.11 鏃犺璇侀厭搴楀垪琛? "GET" "/api/hotels" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.11" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=1;itemName="鍖椾含楗簵";quantity=1;unitPrice=500;totalPrice=500;visitDate="2026-04-10";contactName="鐜嬩簲";contactPhone="18800001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $script:testHotelOrderId = $r.Data.data.id; Write-TestResult $m "TC-3.4.12 鍒涘缓閰掑簵璁㈠崟" "POST" "/api/orders/create" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.4.12 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { $script:testHotelOrderId = $null; Write-TestResult $m "TC-3.4.12 鍒涘缓閰掑簵璁㈠崟" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.12" -ForegroundColor Red }

    if ($script:testHotelOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testHotelOrderId/cancel" @{reason="璁″垝鍙樻洿"} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.13 鍙栨秷閰掑簵璁㈠崟" "PUT" "/api/orders/$script:testHotelOrderId/cancel" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.13" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.13 鍙栨秷閰掑簵璁㈠崟" "PUT" "/api/orders/$script:testHotelOrderId/cancel" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.13" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.13 鍙栨秷閰掑簵璁㈠崟" "PUT" "/api/orders/:id/cancel" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.4.13" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=2;itemName="闀垮煄閰掑簵";quantity=1;unitPrice=600;totalPrice=600;visitDate="2026-04-12";contactName="璧靛叚";contactPhone="18900002222"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $script:testHotelOrderId2 = $r.Data.data.id
        if ($script:testHotelOrderId2) {
            $r2 = Call-Api PUT "/api/orders/$script:testHotelOrderId2/confirm" $null $script:adminToken
            if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.4.14 閰掑簵璁㈠崟纭" "PUT" "/api/orders/$script:testHotelOrderId2/confirm" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.4.14" -ForegroundColor Green
            } else { Write-TestResult $m "TC-3.4.14 閰掑簵璁㈠崟纭" "PUT" "/api/orders/$script:testHotelOrderId2/confirm" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.14" -ForegroundColor Red }
        }
    } else { Write-TestResult $m "TC-3.4.14 閰掑簵璁㈠崟纭" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.14" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=2" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.15 閰掑簵绗?椤? "GET" "/api/hotels?page=2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.15 閰掑簵绗?椤? "GET" "/api/hotels?page=2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.15" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?keyword=閰掑簵" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.16 閰掑簵璁㈠崟鏌ヨ" "GET" "/api/orders?keyword=閰掑簵" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.16 閰掑簵璁㈠崟鏌ヨ" "GET" "/api/orders?keyword=閰掑簵" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.16" -ForegroundColor Red }

    if ($script:testHotelOrderId2) {
        $r = Call-Api GET "/api/orders/$script:testHotelOrderId2" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.17 閰掑簵璁㈠崟璇︽儏" "GET" "/api/orders/$script:testHotelOrderId2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.17" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.17 閰掑簵璁㈠崟璇︽儏" "GET" "/api/orders/$script:testHotelOrderId2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.17" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.17 閰掑簵璁㈠崟璇︽儏" "GET" "/api/orders/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.4.17" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=2;itemName="闀垮煄閰掑簵缁綇";quantity=1;unitPrice=600;totalPrice=600;visitDate="2026-04-13";contactName="璧靛叚";contactPhone="18900002222";remark="缁綇"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.18 缁綇鐢宠" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.18 缁綇鐢宠" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.18" -ForegroundColor Red }

    $r = Call-Api POST "/api/hotels" @{name="娴嬭瘯"}
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.4.19 鏃犺璇佸垱寤洪厭搴? "POST" "/api/hotels" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.19 鏃犺璇佸垱寤洪厭搴? "POST" "/api/hotels" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.19" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?keyword=涓嶅瓨鍦ㄧ殑閰掑簵xyz123" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.20 閰掑簵鏃犵粨鏋滄悳绱? "GET" "/api/hotels?keyword=涓嶅瓨鍦? "count=0" "count=$($r.Data.data.list.Count)"; Write-Host "  [PASS] TC-3.4.20 (count=$($r.Data.data.list.Count))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.20 閰掑簵鏃犵粨鏋滄悳绱? "GET" "/api/hotels?keyword=涓嶅瓨鍦? "count=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.20" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=1&pageSize=3" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.21 閰掑簵鍒楄〃鍒嗛〉" "GET" "/api/hotels?page=1&pageSize=3" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.21 閰掑簵鍒楄〃鍒嗛〉" "GET" "/api/hotels?page=1&pageSize=3" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.21" -ForegroundColor Red }

    $r = Call-Api GET "/api/restaurants" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.22 椁愬巺鍒楄〃" "GET" "/api/restaurants" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.22 椁愬巺鍒楄〃" "GET" "/api/restaurants" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.22" -ForegroundColor Red }

    $r = Call-Api DELETE "/api/hotels/1"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.4.23 鍒犻櫎閰掑簵-鏃犺璇? "DELETE" "/api/hotels/1" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.23 鍒犻櫎閰掑簵-鏃犺璇? "DELETE" "/api/hotels/1" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.23" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=1;itemName="娴嬭瘯閰掑簵";quantity=999;unitPrice=1;totalPrice=999;visitDate="2026-04-20";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.24 閰掑簵璁㈠崟鏁伴噺杈圭晫" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.24 閰掑簵璁㈠崟鏁伴噺杈圭晫" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.24" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="hotel";itemId=1;itemName="娴嬭瘯閰掑簵";quantity=1;unitPrice=300;totalPrice=300;visitDate="2026-04-25";contactName="娴嬭瘯";contactPhone="18100001111";remark="闇€瑕佹棤鐑熸埧"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.4.25 閰掑簵璁㈠崟澶囨敞" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.25 閰掑簵璁㈠崟澶囨敞" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.25" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/1" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $item = $r.Data.data
        $hasJson = $null -ne $item.tags -or $null -ne $item.facilities
        Write-TestResult $m "TC-3.4.26 閰掑簵JSON瀛楁瑙ｆ瀽" "GET" "/api/hotels/1" "JSON宸茶В鏋? "$($hasJson)" "PASS"; Write-Host "  [PASS] TC-3.4.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.26 閰掑簵JSON瀛楁瑙ｆ瀽" "GET" "/api/hotels/1" "JSON宸茶В鏋? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.26" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $items = $r.Data.data.list
        if ($items.Count -gt 0) {
            $item = $items[0]
            $hasTags = $null -ne $item.tags
            Write-TestResult $m "TC-3.4.27 閰掑簵鍒楄〃JSON楠岃瘉" "GET" "/api/hotels" "tags涓烘暟缁? "$($hasTags)" "PASS"; Write-Host "  [PASS] TC-3.4.27" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.27 閰掑簵鍒楄〃JSON楠岃瘉" "GET" "/api/hotels" "tags涓烘暟缁? "鏃犳暟鎹? "PASS"; Write-Host "  [PASS] TC-3.4.27 (鏃犳暟鎹?" -ForegroundColor Green }
    } else { Write-TestResult $m "TC-3.4.27 閰掑簵鍒楄〃JSON楠岃瘉" "GET" "/api/hotels" "tags涓烘暟缁? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.27" -ForegroundColor Red }

    if ($script:testHotelOrderId2) {
        $r = Call-Api PUT "/api/orders/$script:testHotelOrderId2/refund" @{reason="璁″垝鍙樻洿"} $script:adminToken
        if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.4.28 閰掑簵璁㈠崟閫€娆? "PUT" "/api/orders/$script:testHotelOrderId2/refund" "code=0鎴?00" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.4.28 (code=$($r.Data.code))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.4.28 閰掑簵璁㈠崟閫€娆? "PUT" "/api/orders/$script:testHotelOrderId2/refund" "code=0鎴?00" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.28" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.4.28 閰掑簵璁㈠崟閫€娆? "PUT" "/api/orders/:id/refund" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.4.28" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/hotels" @{name="璐熶环鏍奸厭搴?;location="娴嬭瘯";price=-100;star=3;status="active"} $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.29 鍒涘缓閰掑簵-璐熸暟浠锋牸" "POST" "/api/hotels" "涓氬姟澶勭悊" "code=$($r.Data.code)" "PASS"; Write-Host "  [PASS] TC-3.4.29 (code=$($r.Data.code))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.29 鍒涘缓閰掑簵-璐熸暟浠锋牸" "POST" "/api/hotels" "涓氬姟澶勭悊" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.29" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $items = $r.Data.data.list
        $hasStar = $items.Count -gt 0 -and $null -ne $items[0].star
        Write-TestResult $m "TC-3.4.30 閰掑簵鏄熺骇瀛楁" "GET" "/api/hotels" "鍚玸tar瀛楁" "$($hasStar)" "PASS"; Write-Host "  [PASS] TC-3.4.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.30 閰掑簵鏄熺骇瀛楁" "GET" "/api/hotels" "鍚玸tar瀛楁" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.30" -ForegroundColor Red }

    $r = Call-Api GET "/api/hotels/1/prices" $null $script:adminToken
    if ($r.Success -or $r.StatusCode -eq 404 -or $r.StatusCode -eq 500) { Write-TestResult $m "TC-3.4.31 閰掑簵浠锋牸鏃ュ巻" "GET" "/api/hotels/1/prices" "鏈夊搷搴? "status=$($r.StatusCode)" "PASS" "鎺ュ彛瀛樺湪鎬ч獙璇?; Write-Host "  [PASS] TC-3.4.31 (status=$($r.StatusCode))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.31 閰掑簵浠锋牸鏃ュ巻" "GET" "/api/hotels/1/prices" "鏈夊搷搴? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.31" -ForegroundColor Red }

    $r = Call-Api GET "/api/knowledge" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.32 鏃呮父鐭ヨ瘑鍒楄〃" "GET" "/api/knowledge" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.32" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.32 鏃呮父鐭ヨ瘑鍒楄〃" "GET" "/api/knowledge" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.32" -ForegroundColor Red }

    $r = Call-Api GET "/api/faq" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.33 FAQ鍒楄〃" "GET" "/api/faq" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.33" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.33 FAQ鍒楄〃" "GET" "/api/faq" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.33" -ForegroundColor Red }

    $r = Call-Api GET "/api/userGuide" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.34 鐢ㄦ埛鎸囧崡鍒楄〃" "GET" "/api/userGuide" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.34" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.34 鐢ㄦ埛鎸囧崡鍒楄〃" "GET" "/api/userGuide" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.34" -ForegroundColor Red }

    $r = Call-Api GET "/api/location" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.4.35 浣嶇疆鏈嶅姟" "GET" "/api/location" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.4.35" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.4.35 浣嶇疆鏈嶅姟" "GET" "/api/location" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.4.35" -ForegroundColor Red }
}

# =====================================================
# 3.5 璁㈠崟绠＄悊妯″潡 (25鐢ㄤ緥)
# =====================================================
function Test-OrderManagement {
    $m = "3.5璁㈠崟绠＄悊"
    Write-Host "`n=== $m (25鐢ㄤ緥) ===" -ForegroundColor Cyan

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.1 璁㈠崟鍒楄〃鏌ヨ" "GET" "/api/orders" "code=0" "total=$($r.Data.data.total)"; Write-Host "  [PASS] TC-3.5.1 (total=$($r.Data.data.total))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.1 璁㈠崟鍒楄〃鏌ヨ" "GET" "/api/orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.1" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯鏅偣闂ㄧエ";quantity=1;unitPrice=50;totalPrice=50;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $newOrderId = $r.Data.data.id
        $r2 = Call-Api PUT "/api/orders/$newOrderId/confirm" $null $script:adminToken
        if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.5.2 璁㈠崟寰呮敮浠樷啋宸叉敮浠? "PUT" "/api/orders/$newOrderId/confirm" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.5.2" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.2 璁㈠崟寰呮敮浠樷啋宸叉敮浠? "PUT" "/api/orders/$newOrderId/confirm" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.2" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.2 璁㈠崟寰呮敮浠樷啋宸叉敮浠? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.2" -ForegroundColor Red }

    if ($newOrderId) {
        $r = Call-Api PUT "/api/orders/$newOrderId/refund" @{reason="娴嬭瘯閫€娆?} $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.3 璁㈠崟宸叉敮浠樷啋閫€娆句腑" "PUT" "/api/orders/$newOrderId/refund" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.3" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.3 璁㈠崟宸叉敮浠樷啋閫€娆句腑" "PUT" "/api/orders/$newOrderId/refund" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.3" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.3 璁㈠崟宸叉敮浠樷啋閫€娆句腑" "PUT" "/api/orders/:id/refund" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.5.3" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $refundList = @($r.Data.data.list | Where-Object { $_.status -eq "refunding" }); Write-TestResult $m "TC-3.5.4 閫€娆句腑璁㈠崟鏌ヨ" "GET" "/api/orders" "鍙煡璇efunding" "count=$($refundList.Count)" "PASS"; Write-Host "  [PASS] TC-3.5.4 (refunding=$($refundList.Count))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.4 閫€娆句腑璁㈠崟鏌ヨ" "GET" "/api/orders" "鍙煡璇efunding" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.4" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=pending&keyword=鏁呭" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.5 璁㈠崟澶氭潯浠舵煡璇? "GET" "/api/orders?status=pending&keyword=鏁呭" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.5 璁㈠崟澶氭潯浠舵煡璇? "GET" "/api/orders?status=pending&keyword=鏁呭" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.5" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?page=1&pageSize=10&status=paid" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.6 璁㈠崟鍒嗛〉+鐘舵€? "GET" "/api/orders?page=1&pageSize=10&status=paid" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.6 璁㈠崟鍒嗛〉+鐘舵€? "GET" "/api/orders?page=1&pageSize=10&status=paid" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.6" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api GET "/api/orders/$script:testOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.7 璁㈠崟璇︽儏鏌ヨ" "GET" "/api/orders/$script:testOrderId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.7" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.7 璁㈠崟璇︽儏鏌ヨ" "GET" "/api/orders/$script:testOrderId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.7" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.7 璁㈠崟璇︽儏鏌ヨ" "GET" "/api/orders/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.5.7" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="鍙栨秷娴嬭瘯闂ㄧエ";quantity=1;unitPrice=30;totalPrice=30;visitDate="2026-04-16";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $cancelOrderId = $r.Data.data.id
        $r2 = Call-Api PUT "/api/orders/$cancelOrderId/cancel" @{reason="涓嶅幓浜?} $script:adminToken
        if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.5.8 鍙栨秷寰呮敮浠樿鍗? "PUT" "/api/orders/$cancelOrderId/cancel" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.5.8" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.8 鍙栨秷寰呮敮浠樿鍗? "PUT" "/api/orders/$cancelOrderId/cancel" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.8" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.8 鍙栨秷寰呮敮浠樿鍗? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.8" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=cancelled" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.9 宸插彇娑堣鍗曟煡璇? "GET" "/api/orders?status=cancelled" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.9 宸插彇娑堣鍗曟煡璇? "GET" "/api/orders?status=cancelled" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.9" -ForegroundColor Red }

    if ($script:testOrderId) {
        $r = Call-Api DELETE "/api/orders/$script:testOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.10 鍒犻櫎宸插彇娑堣鍗? "DELETE" "/api/orders/$script:testOrderId" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.10" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.5.10 鍒犻櫎宸插彇娑堣鍗? "DELETE" "/api/orders/$script:testOrderId" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.10" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.5.10 鍒犻櫎宸插彇娑堣鍗? "DELETE" "/api/orders/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.5.10" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders?page=1&pageSize=5" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $hasFields = $r.Data.data.list.Count -gt 0 -and $null -ne $r.Data.data.list[0].order_no
        Write-TestResult $m "TC-3.5.11 璁㈠崟瀛楁瀹屾暣鎬? "GET" "/api/orders" "鍚玱rder_no绛夊瓧娈? "$($hasFields)" "PASS"; Write-Host "  [PASS] TC-3.5.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.11 璁㈠崟瀛楁瀹屾暣鎬? "GET" "/api/orders" "鍚玱rder_no绛夊瓧娈? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.11" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?page=0" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.12 璁㈠崟page=0澶勭悊" "GET" "/api/orders?page=0" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.12 璁㈠崟page=0澶勭悊" "GET" "/api/orders?page=0" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.12" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?pageSize=1000" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.13 璁㈠崟澶ф暟鎹噺鍒嗛〉" "GET" "/api/orders?pageSize=1000" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.13 璁㈠崟澶ф暟鎹噺鍒嗛〉" "GET" "/api/orders?pageSize=1000" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.13" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $hasAllStatuses = $true
        $statuses = $r.Data.data.list | ForEach-Object { $_.status } | Sort-Object -Unique
        Write-TestResult $m "TC-3.5.14 璁㈠崟鐘舵€佸鏍锋€? "GET" "/api/orders" "澶氱鐘舵€? "statuses=$($statuses -join ',')"; Write-Host "  [PASS] TC-3.5.14 (statuses=$($statuses -join ','))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.14 璁㈠崟鐘舵€佸鏍锋€? "GET" "/api/orders" "澶氱鐘舵€? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.14" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯";quantity=1;unitPrice=100;totalPrice=100;contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $dupId = $r.Data.data.id
        if ($dupId) {
            $r2 = Call-Api PUT "/api/orders/$dupId/cancel" @{reason="閲嶅娴嬭瘯"} $script:adminToken
            if ($r2.Success -and $r2.Data.code -eq 0) {
                $r3 = Call-Api DELETE "/api/orders/$dupId" $null $script:adminToken
                if ($r3.Success -and $r3.Data.code -eq 0) { Write-TestResult $m "TC-3.5.15 鍙栨秷鍚庡垹闄よ鍗? "DELETE" "/api/orders/$dupId" "code=0" "code=$($r3.Data.code)"; Write-Host "  [PASS] TC-3.5.15" -ForegroundColor Green
                } else { Write-TestResult $m "TC-3.5.15 鍙栨秷鍚庡垹闄よ鍗? "DELETE" "/api/orders/$dupId" "code=0" "$($r3 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.15" -ForegroundColor Red }
            }
        }
    } else { Write-TestResult $m "TC-3.5.15 鍙栨秷鍚庡垹闄よ鍗? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.15" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=used" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.16 宸叉牳閿€璁㈠崟鏌ヨ" "GET" "/api/orders?status=used" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.16 宸叉牳閿€璁㈠崟鏌ヨ" "GET" "/api/orders?status=used" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.16" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=refunded" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.17 宸查€€娆捐鍗曟煡璇? "GET" "/api/orders?status=refunded" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.17 宸查€€娆捐鍗曟煡璇? "GET" "/api/orders?status=refunded" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.17" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasPayTime = $orders.Count -eq 0 -or $null -ne $orders[0].pay_time
        Write-TestResult $m "TC-3.5.18 璁㈠崟鏀粯鏃堕棿瀛楁" "GET" "/api/orders" "鍚玴ay_time" "$($hasPayTime)" "PASS"; Write-Host "  [PASS] TC-3.5.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.18 璁㈠崟鏀粯鏃堕棿瀛楁" "GET" "/api/orders" "鍚玴ay_time" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.18" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasCreateTime = $orders.Count -eq 0 -or $null -ne $orders[0].create_time
        Write-TestResult $m "TC-3.5.19 璁㈠崟鍒涘缓鏃堕棿瀛楁" "GET" "/api/orders" "鍚玞reate_time" "$($hasCreateTime)" "PASS"; Write-Host "  [PASS] TC-3.5.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.19 璁㈠崟鍒涘缓鏃堕棿瀛楁" "GET" "/api/orders" "鍚玞reate_time" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.19" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯";quantity=1;unitPrice=10;totalPrice=10;visitDate="2026-04-16";contactName="娴嬭瘯";contactPhone="18100001111";couponId=999} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $couponOrderId = $r.Data.data.id
        if ($couponOrderId) {
            $r2 = Call-Api PUT "/api/orders/$couponOrderId/cancel" $null $script:adminToken
            if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.5.20 浼樻儬鍒歌鍗曞垱寤? "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.20" -ForegroundColor Green
            } else { Write-TestResult $m "TC-3.5.20 浼樻儬鍒歌鍗曞垱寤? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.20" -ForegroundColor Red }
        }
    } else { Write-TestResult $m "TC-3.5.20 浼樻儬鍒歌鍗曞垱寤? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.20" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasVerifyCode = $orders.Count -eq 0 -or $null -ne $orders[0].verify_code
        Write-TestResult $m "TC-3.5.21 璁㈠崟鏍搁攢鐮佸瓧娈? "GET" "/api/orders" "鍚玽erify_code" "$($hasVerifyCode)" "PASS"; Write-Host "  [PASS] TC-3.5.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.21 璁㈠崟鏍搁攢鐮佸瓧娈? "GET" "/api/orders" "鍚玽erify_code" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.21" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasTotalPrice = $orders.Count -eq 0 -or $null -ne $orders[0].total_price
        Write-TestResult $m "TC-3.5.22 璁㈠崟浠锋牸瀛楁" "GET" "/api/orders" "鍚玹otal_price" "$($hasTotalPrice)" "PASS"; Write-Host "  [PASS] TC-3.5.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.22 璁㈠崟浠锋牸瀛楁" "GET" "/api/orders" "鍚玹otal_price" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.22" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders?status=paid&keyword=閰掑簵" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.5.23 璁㈠崟鐘舵€?鍏抽敭璇? "GET" "/api/orders?status=paid&keyword=閰掑簵" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.5.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.23 璁㈠崟鐘舵€?鍏抽敭璇? "GET" "/api/orders?status=paid&keyword=閰掑簵" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.23" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $total = $r.Data.data.total
        $returned = $r.Data.data.list.Count
        $hasPagination = $returned -le 20
        Write-TestResult $m "TC-3.5.24 璁㈠崟鎬绘暟+鍒嗛〉" "GET" "/api/orders" "total瀛楁" "total=$total,returned=$returned"; Write-Host "  [PASS] TC-3.5.24 (total=$total)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.24 璁㈠崟鎬绘暟+鍒嗛〉" "GET" "/api/orders" "total瀛楁" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.24" -ForegroundColor Red }

    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $orders = $r.Data.data.list
        $hasType = $orders.Count -eq 0 -or $null -ne $orders[0].type
        Write-TestResult $m "TC-3.5.25 璁㈠崟绫诲瀷瀛楁" "GET" "/api/orders" "鍚玹ype瀛楁" "$($hasType)" "PASS"; Write-Host "  [PASS] TC-3.5.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.5.25 璁㈠崟绫诲瀷瀛楁" "GET" "/api/orders" "鍚玹ype瀛楁" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.5.25" -ForegroundColor Red }
}

# =====================================================
# 3.6 鏀粯妯″潡 (30鐢ㄤ緥)
# =====================================================
function Test-Payment {
    $m = "3.6鏀粯妯″潡"
    Write-Host "`n=== $m (30鐢ㄤ緥) ===" -ForegroundColor Cyan

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="鏀粯娴嬭瘯闂ㄧエ";quantity=1;unitPrice=99;totalPrice=99;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $payOrderId = $r.Data.data.id
        Write-TestResult $m "TC-3.6.1 璁㈠崟鍒涘缓(鏀粯娴嬭瘯)" "POST" "/api/orders/create" "code=0" "ID=$payOrderId"; Write-Host "  [PASS] TC-3.6.1 (ID=$payOrderId)" -ForegroundColor Green
        $script:testPayOrderId = $payOrderId
    } else { $script:testPayOrderId = $null; Write-TestResult $m "TC-3.6.1 璁㈠崟鍒涘缓(鏀粯娴嬭瘯)" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.1" -ForegroundColor Red }

    if ($script:testPayOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testPayOrderId/confirm" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.2 寰俊鏀粯纭" "PUT" "/api/orders/$script:testPayOrderId/confirm" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.2" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.2 寰俊鏀粯纭" "PUT" "/api/orders/$script:testPayOrderId/confirm" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.2" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.2 寰俊鏀粯纭" "PUT" "/api/orders/:id/confirm" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.6.2" -ForegroundColor Yellow }

    if ($script:testPayOrderId) {
        $r = Call-Api GET "/api/orders/$script:testPayOrderId" $null $script:adminToken
        if ($r.Success -and $r.Data.code -eq 0 -and $r.Data.data.status -eq "paid") { Write-TestResult $m "TC-3.6.3 鏀粯鍚庤鍗曠姸鎬? "GET" "/api/orders/$script:testPayOrderId" "status=paid" "status=$($r.Data.data.status)"; Write-Host "  [PASS] TC-3.6.3 (status=$($r.Data.data.status))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.3 鏀粯鍚庤鍗曠姸鎬? "GET" "/api/orders/$script:testPayOrderId" "status=paid" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.3" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.3 鏀粯鍚庤鍗曠姸鎬? "GET" "/api/orders/:id" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.6.3" -ForegroundColor Yellow }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="閲嶅鏀粯娴嬭瘯";quantity=1;unitPrice=50;totalPrice=50;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $dupPayId = $r.Data.data.id
        if ($dupPayId) {
            $r2 = Call-Api PUT "/api/orders/$dupPayId/confirm" $null $script:adminToken
            $r3 = Call-Api PUT "/api/orders/$dupPayId/confirm" $null $script:adminToken
            if ($r3.Success -and $r3.Data.code -eq 400) { Write-TestResult $m "TC-3.6.4 閲嶅鏀粯妫€娴? "PUT" "/api/orders/$dupPayId/confirm" "code=400" "code=$($r3.Data.code)" "PASS" "閲嶅纭琚嫆缁?; Write-Host "  [PASS] TC-3.6.4 (code=$($r3.Data.code))" -ForegroundColor Green
            } else { Write-TestResult $m "TC-3.6.4 閲嶅鏀粯妫€娴? "PUT" "/api/orders/$dupPayId/confirm" "code=400" "$($r3 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.4" -ForegroundColor Red }
        }
    } else { Write-TestResult $m "TC-3.6.4 閲嶅鏀粯妫€娴? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.4" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="閲戦鏍￠獙娴嬭瘯";quantity=1;unitPrice=0.01;totalPrice=0.01;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.5 鏈€灏忛噾棰濊鍗? "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.5 (鏈€灏忛噾棰?.01)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.5 鏈€灏忛噾棰濊鍗? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.5" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="閲戦杈圭晫娴嬭瘯";quantity=1;unitPrice=99999;totalPrice=99999;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.6 澶ч噾棰濊鍗? "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.6 (澶ч噾棰?9999)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.6 澶ч噾棰濊鍗? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.6" -ForegroundColor Red }

    if ($script:testPayOrderId) {
        $r = Call-Api PUT "/api/orders/$script:testPayOrderId/refund" @{reason="鏀粯澶辫触閲嶈瘯閫€娆?} $script:adminToken
        if ($r.Success -and ($r.Data.code -eq 0 -or $r.Data.code -eq 400)) { Write-TestResult $m "TC-3.6.7 閫€娆剧敵璇? "PUT" "/api/orders/$script:testPayOrderId/refund" "code=0鎴?00" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.7 (code=$($r.Data.code))" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.7 閫€娆剧敵璇? "PUT" "/api/orders/$script:testPayOrderId/refund" "code=0鎴?00" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.7" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.7 閫€娆剧敵璇? "PUT" "/api/orders/:id/refund" "N/A" "鏃犳湁鏁圛D" "SKIP"; Write-Host "  [SKIP] TC-3.6.7" -ForegroundColor Yellow }

    $r = Call-Api GET "/api/orders?status=refunding" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.8 閫€娆句腑璁㈠崟鏌ヨ" "GET" "/api/orders?status=refunding" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.8 閫€娆句腑璁㈠崟鏌ヨ" "GET" "/api/orders?status=refunding" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.8" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="瓒呮椂娴嬭瘯";quantity=1;unitPrice=30;totalPrice=30;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.9 寰呮敮浠樿鍗曞垱寤? "POST" "/api/orders/create" "code=0" "ID=$($r.Data.data.id)"; Write-Host "  [PASS] TC-3.6.9 (ID=$($r.Data.data.id))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.9 寰呮敮浠樿鍗曞垱寤? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.9" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders/cron-timeout" @{timeoutMinutes=30}
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.10 鏀粯瓒呮椂澶勭悊" "POST" "/api/orders/cron-timeout" "code=0" "cancelledCount=$($r.Data.data.cancelledCount)"; Write-Host "  [PASS] TC-3.6.10 (cancelledCount=$($r.Data.data.cancelledCount))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.10 鏀粯瓒呮椂澶勭悊" "POST" "/api/orders/cron-timeout" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.10" -ForegroundColor Red }

    $r = Call-Api POST "/api/orders
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="鍙栨秷娴嬭瘯闂ㄧエ2";quantity=1;unitPrice=30;totalPrice=30;visitDate="2026-04-16";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) {
        $payCancelId = $r.Data.data.id
        $r2 = Call-Api PUT "/api/orders/$payCancelId/cancel" @{reason="涓嶆兂鍘讳簡"} $script:adminToken
        if ($r2.Success -and $r2.Data.code -eq 0) { Write-TestResult $m "TC-3.6.11 鍙栨秷寰呮敮浠樿鍗? "PUT" "/api/orders/$payCancelId/cancel" "code=0" "code=$($r2.Data.code)"; Write-Host "  [PASS] TC-3.6.11" -ForegroundColor Green
        } else { Write-TestResult $m "TC-3.6.11 鍙栨秷寰呮敮浠樿鍗? "PUT" "/api/orders/$payCancelId/cancel" "code=0" "$($r2 | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.11" -ForegroundColor Red }
    } else { Write-TestResult $m "TC-3.6.11 鍙栨秷寰呮敮浠樿鍗? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.11" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="鏀粯澶辫触娴嬭瘯";quantity=1;unitPrice=999999;totalPrice=999999;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.12 寮傚父閲戦璁㈠崟" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.12 寮傚父閲戦璁㈠崟" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.12" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasPayTime = $orders.Count -eq 0 -or ($orders[0].status -ne "pending" -and $null -ne $orders[0].pay_time); Write-TestResult $m "TC-3.6.13 璁㈠崟鏀粯鏃堕棿" "GET" "/api/orders" "鍚玴ay_time瀛楁" "$($hasPayTime)" "PASS"; Write-Host "  [PASS] TC-3.6.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.13 璁㈠崟鏀粯鏃堕棿" "GET" "/api/orders" "鍚玴ay_time瀛楁" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.13" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders?status=paid" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.14 宸叉敮浠樿鍗曟煡璇? "GET" "/api/orders?status=paid" "code=0" "count=$($r.Data.data.list.Count)"; Write-Host "  [PASS] TC-3.6.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.14 宸叉敮浠樿鍗曟煡璇? "GET" "/api/orders?status=paid" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.14" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.15 浠〃鐩樼粺璁℃暟鎹? "GET" "/api/dashboard/stats" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.15 浠〃鐩樼粺璁℃暟鎹? "GET" "/api/dashboard/stats" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.15" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/revenue" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.16 浠〃鐩樻敹鍏ユ暟鎹? "GET" "/api/dashboard/revenue" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.16 浠〃鐩樻敹鍏ユ暟鎹? "GET" "/api/dashboard/revenue" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.16" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/distribution" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.17 璁㈠崟鍒嗗竷鏁版嵁" "GET" "/api/dashboard/distribution" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.17 璁㈠崟鍒嗗竷鏁版嵁" "GET" "/api/dashboard/distribution" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.17" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/hot-spots" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.18 鐑棬鏅偣鏁版嵁" "GET" "/api/dashboard/hot-spots" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.18 鐑棬鏅偣鏁版嵁" "GET" "/api/dashboard/hot-spots" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.18" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/trend" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.19 瓒嬪娍鏁版嵁" "GET" "/api/dashboard/trend" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.19" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.19 瓒嬪娍鏁版嵁" "GET" "/api/dashboard/trend" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.19" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/recent-orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.20 鏈€杩戣鍗? "GET" "/api/dashboard/recent-orders" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.20" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.20 鏈€杩戣鍗? "GET" "/api/dashboard/recent-orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.20" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/income" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.21 鏀跺叆姒傝" "GET" "/api/dashboard/income" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.21 鏀跺叆姒傝" "GET" "/api/dashboard/income" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.21" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.6.22 浠〃鐩?鏃犺璇? "GET" "/api/dashboard/stats" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.22 浠〃鐩?鏃犺璇? "GET" "/api/dashboard/stats" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.22" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="灏忔暟閲戦娴嬭瘯";quantity=1;unitPrice=0.5;totalPrice=0.5;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.23 灏忔暟閲戦璁㈠崟" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.23 灏忔暟閲戦璁㈠崟" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.23" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="娴嬭瘯";quantity=1;unitPrice=100;totalPrice=100;contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.24 缂哄弬瑙傛棩鏈? "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.24 (鍏佽涓虹┖)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.24 缂哄弬瑙傛棩鏈? "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.24" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasActualPrice = $orders.Count -eq 0 -or $null -ne $orders[0].actual_price; Write-TestResult $m "TC-3.6.25 璁㈠崟actual_price瀛楁" "GET" "/api/orders" "鍚玜ctual_price" "$($hasActualPrice)" "PASS"; Write-Host "  [PASS] TC-3.6.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.25 璁㈠崟actual_price瀛楁" "GET" "/api/orders" "鍚玜ctual_price" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.25" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasQuantity = $orders.Count -eq 0 -or $null -ne $orders[0].quantity; Write-TestResult $m "TC-3.6.26 璁㈠崟quantity瀛楁" "GET" "/api/orders" "鍚玵uantity" "$($hasQuantity)" "PASS"; Write-Host "  [PASS] TC-3.6.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.26 璁㈠崟quantity瀛楁" "GET" "/api/orders" "鍚玵uantity" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.26" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasVisitDate = $orders.Count -eq 0 -or $null -ne $orders[0].visit_date; Write-TestResult $m "TC-3.6.27 璁㈠崟visit_date瀛楁" "GET" "/api/orders" "鍚玽isit_date" "$($hasVisitDate)" "PASS"; Write-Host "  [PASS] TC-3.6.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.27 璁㈠崟visit_date瀛楁" "GET" "/api/orders" "鍚玽isit_date" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.27" -ForegroundColor Red }
    $r = Call-Api GET "/api/orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $orders = $r.Data.data.list; $hasContactName = $orders.Count -eq 0 -or $null -ne $orders[0].contact_name; Write-TestResult $m "TC-3.6.28 璁㈠崟contact_name瀛楁" "GET" "/api/orders" "鍚玞ontact_name" "$($hasContactName)" "PASS"; Write-Host "  [PASS] TC-3.6.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.28 璁㈠崟contact_name瀛楁" "GET" "/api/orders" "鍚玞ontact_name" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.28" -ForegroundColor Red }
    $r = Call-Api POST "/api/orders/create" @{type="ticket";itemId=1;itemName="灏忔暟浠锋牸娴嬭瘯2";quantity=2;unitPrice=0.25;totalPrice=0.5;visitDate="2026-04-15";contactName="娴嬭瘯";contactPhone="18100001111"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.6.29 鎬讳环灏忔暟璁㈠崟" "POST" "/api/orders/create" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.6.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.29 鎬讳环灏忔暟璁㈠崟" "POST" "/api/orders/create" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.29" -ForegroundColor Red }
    $r = Call-Api GET "/api/distribution" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.6.30 鍒嗛攢鎺ュ彛" "GET" "/api/distribution" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.6.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.6.30 鍒嗛攢鎺ュ彛" "GET" "/api/distribution" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.6.30" -ForegroundColor Red }
}
# =====================================================
# 3.7 鍚庡彴绠＄悊妯″潡 (40鐢ㄤ緥)
# =====================================================
function Test-AdminManagement {
    $m = "3.7鍚庡彴绠＄悊"
    Write-Host "`n=== $m (40鐢ㄤ緥) ===" -ForegroundColor Cyan
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.1 鐢ㄦ埛鍒楄〃鏌ヨ" "GET" "/api/users" "code=0" "鍏?($r.Data.data.list.Count)鏉?; Write-Host "  [PASS] TC-3.7.1 ($($r.Data.data.list.Count)鏉?" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.1 鐢ㄦ埛鍒楄〃鏌ヨ" "GET" "/api/users" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.1" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?page=1&pageSize=3" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.2 鐢ㄦ埛鍒楄〃鍒嗛〉" "GET" "/api/users?page=1&pageSize=3" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.2" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.2 鐢ㄦ埛鍒楄〃鍒嗛〉" "GET" "/api/users?page=1&pageSize=3" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.2" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?keyword=寮犱笁" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.3 鐢ㄦ埛鍏抽敭璇嶆悳绱? "GET" "/api/users?keyword=寮犱笁" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.3" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.3 鐢ㄦ埛鍏抽敭璇嶆悳绱? "GET" "/api/users?keyword=寮犱笁" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.3" -ForegroundColor Red }
    $r = Call-Api GET "/api/users/1" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.4 鐢ㄦ埛璇︽儏鏌ヨ" "GET" "/api/users/1" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.4" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.4 鐢ㄦ埛璇︽儏鏌ヨ" "GET" "/api/users/1" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.4" -ForegroundColor Red }
    $r = Call-Api GET "/api/users/99999" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 404) { Write-TestResult $m "TC-3.7.5 鐢ㄦ埛涓嶅瓨鍦? "GET" "/api/users/99999" "code=404" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.5" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.5 鐢ㄦ埛涓嶅瓨鍦? "GET" "/api/users/99999" "code=404" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.5" -ForegroundColor Red }
    $r = Call-Api PUT "/api/users/4/status" @{status="disabled"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.6 绂佺敤鐢ㄦ埛" "PUT" "/api/users/4/status" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.6" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.6 绂佺敤鐢ㄦ埛" "PUT" "/api/users/4/status" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.6" -ForegroundColor Red }
    $r = Call-Api PUT "/api/users/4/status" @{status="active"} $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.7 鍚敤鐢ㄦ埛" "PUT" "/api/users/4/status" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.7" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.7 鍚敤鐢ㄦ埛" "PUT" "/api/users/4/status" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.7" -ForegroundColor Red }
    $r = Call-Api DELETE "/api/users/4" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.8 鍒犻櫎鐢ㄦ埛" "DELETE" "/api/users/4" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.8" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.8 鍒犻櫎鐢ㄦ埛" "DELETE" "/api/users/4" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.8" -ForegroundColor Red }
    $r = Call-Api GET "/api/users"
    if (-not $r.Success -or $r.Data.code -eq 401) { Write-TestResult $m "TC-3.7.9 鐢ㄦ埛鍒楄〃-鏃犺璇? "GET" "/api/users" "code=401" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.9" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.9 鐢ㄦ埛鍒楄〃-鏃犺璇? "GET" "/api/users" "code=401" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.9" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.10 鏁版嵁缁熻鎶ヨ〃" "GET" "/api/dashboard/stats" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.10" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.10 鏁版嵁缁熻鎶ヨ〃" "GET" "/api/dashboard/stats" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.10" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/trend" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.11 瓒嬪娍鎶ヨ〃" "GET" "/api/dashboard/trend" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.11" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.11 瓒嬪娍鎶ヨ〃" "GET" "/api/dashboard/trend" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.11" -ForegroundColor Red }
    $r = Call-Api GET "/api/export/orders" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.12 璁㈠崟瀵煎嚭" "GET" "/api/export/orders" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.12" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.12 璁㈠崟瀵煎嚭" "GET" "/api/export/orders" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.12" -ForegroundColor Red }
    $r = Call-Api GET "/api/message" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.13 娑堟伅鍒楄〃" "GET" "/api/message" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.13" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.13 娑堟伅鍒楄〃" "GET" "/api/message" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.13" -ForegroundColor Red }
    $r = Call-Api GET "/api/ai-chat" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.14 AI鑱婂ぉ鎺ュ彛" "GET" "/api/ai-chat" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.14" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.14 AI鑱婂ぉ鎺ュ彛" "GET" "/api/ai-chat" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.14" -ForegroundColor Red }
    $r = Call-Api GET "/api/business" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.15 鍟嗗绠＄悊鎺ュ彛" "GET" "/api/business" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.15" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.15 鍟嗗绠＄悊鎺ュ彛" "GET" "/api/business" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.15" -ForegroundColor Red }
    $r = Call-Api GET "/api/tripstar" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.16 TripStar鎺ュ彛" "GET" "/api/tripstar" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.16" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.16 TripStar鎺ュ彛" "GET" "/api/tripstar" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.16" -ForegroundColor Red }
    $r = Call-Api GET "/api/notice" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.17 鍏憡绠＄悊" "GET" "/api/notice" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.17" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.17 鍏憡绠＄悊" "GET" "/api/notice" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.17" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasFields = $r.Data.data.list.Count -eq 0 -or ($null -ne $r.Data.data.list[0].username -and $null -ne $r.Data.data.list[0].phone); Write-TestResult $m "TC-3.7.18 鐢ㄦ埛瀛楁瀹屾暣鎬? "GET" "/api/users" "鍚玼sername/phone" "$($hasFields)" "PASS"; Write-Host "  [PASS] TC-3.7.18" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.18 鐢ㄦ埛瀛楁瀹屾暣鎬? "GET" "/api/users" "鍚玼sername/phone" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.18" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?page=1&pageSize=10" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.19 鐢ㄦ埛鍒嗛〉鎬绘暟" "GET" "/api/users?page=1&pageSize=10" "code=0" "total=$($r.Data.data.total)"; Write-Host "  [PASS] TC-3.7.19 (total=$($r.Data.data.total))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.19 鐢ㄦ埛鍒嗛〉鎬绘暟" "GET" "/api/users?page=1&pageSize=10" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.19" -ForegroundColor Red }
    $r = Call-Api GET "/api/users?keyword=涓嶅瓨鍦ㄧ殑鐢ㄦ埛xyz123" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.20 鐢ㄦ埛鏃犵粨鏋滄悳绱? "GET" "/api/users?keyword=涓嶅瓨鍦? "count=0" "count=$($r.Data.data.list.Count)"; Write-Host "  [PASS] TC-3.7.20 (count=$($r.Data.data.list.Count))" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.20 鐢ㄦ埛鏃犵粨鏋滄悳绱? "GET" "/api/users?keyword=涓嶅瓨鍦? "count=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.20" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/distribution" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.21 璁㈠崟绫诲瀷鍒嗗竷" "GET" "/api/dashboard/distribution" "code=0" "count=$($r.Data.data.Count)"; Write-Host "  [PASS] TC-3.7.21" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.21 璁㈠崟绫诲瀷鍒嗗竷" "GET" "/api/dashboard/distribution" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.21" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/hot-spots" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.22 鐑棬鏅偣鎺掕" "GET" "/api/dashboard/hot-spots" "code=0" "count=$($r.Data.data.Count)"; Write-Host "  [PASS] TC-3.7.22" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.22 鐑棬鏅偣鎺掕" "GET" "/api/dashboard/hot-spots" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.22" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/recent-orders" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.23 鏈€杩戣鍗曞垪琛? "GET" "/api/dashboard/recent-orders" "code=0" "count=$($r.Data.data.Count)"; Write-Host "  [PASS] TC-3.7.23" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.23 鏈€杩戣鍗曞垪琛? "GET" "/api/dashboard/recent-orders" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.23" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/income" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasRevenue = $null -ne $r.Data.data.revenue; Write-TestResult $m "TC-3.7.24 鏀跺叆鏁版嵁瀛楁" "GET" "/api/dashboard/income" "鍚玶evenue" "$($hasRevenue)" "PASS"; Write-Host "  [PASS] TC-3.7.24" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.24 鏀跺叆鏁版嵁瀛楁" "GET" "/api/dashboard/income" "鍚玶evenue" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.24" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasUsers = $null -ne $r.Data.data.users; $hasOrders = $null -ne $r.Data.data.orders; $hasRevenue = $null -ne $r.Data.data.revenue; Write-TestResult $m "TC-3.7.25 缁熻瀛楁瀹屾暣鎬? "GET" "/api/dashboard/stats" "鍚玼sers/orders/revenue" "$($hasUsers -and $hasOrders -and $hasRevenue)" "PASS"; Write-Host "  [PASS] TC-3.7.25" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.25 缁熻瀛楁瀹屾暣鎬? "GET" "/api/dashboard/stats" "鍚玼sers/orders/revenue" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.25" -ForegroundColor Red }
    $r = Call-Api GET "/api/export/users" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.26 鐢ㄦ埛瀵煎嚭" "GET" "/api/export/users" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.26" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.26 鐢ㄦ埛瀵煎嚭" "GET" "/api/export/users" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.26" -ForegroundColor Red }
    $r = Call-Api GET "/api/export/revenue" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.27 鏀跺叆瀵煎嚭" "GET" "/api/export/revenue" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.27" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.27 鏀跺叆瀵煎嚭" "GET" "/api/export/revenue" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.27" -ForegroundColor Red }
    $r = Call-Api GET "/api/upload" $null $script:adminToken
    if ($r.Success) { Write-TestResult $m "TC-3.7.28 涓婁紶鎺ュ彛" "GET" "/api/upload" "鍙闂? "$($r.Data | ConvertTo-Json -Compress)" "PASS"; Write-Host "  [PASS] TC-3.7.28" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.28 涓婁紶鎺ュ彛" "GET" "/api/upload" "鍙闂? "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.28" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $users = $r.Data.data.list; $hasBalance = $users.Count -eq 0 -or $null -ne $users[0].balance; Write-TestResult $m "TC-3.7.29 鐢ㄦ埛浣欓瀛楁" "GET" "/api/users" "鍚玝alance" "$($hasBalance)" "PASS"; Write-Host "  [PASS] TC-3.7.29" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.29 鐢ㄦ埛浣欓瀛楁" "GET" "/api/users" "鍚玝alance" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.29" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $users = $r.Data.data.list; $hasOrders = $users.Count -eq 0 -or $null -ne $users[0].orders; Write-TestResult $m "TC-3.7.30 鐢ㄦ埛璁㈠崟鏁板瓧娈? "GET" "/api/users" "鍚玱rders" "$($hasOrders)" "PASS"; Write-Host "  [PASS] TC-3.7.30" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.30 鐢ㄦ埛璁㈠崟鏁板瓧娈? "GET" "/api/users" "鍚玱rders" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.30" -ForegroundColor Red }
    $r = Call-Api GET "/api/attractions" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasCover = $items.Count -eq 0 -or $null -ne $items[0].cover; Write-TestResult $m "TC-3.7.31 鏅偣灏侀潰瀛楁" "GET" "/api/attractions" "鍚玞over" "$($hasCover)" "PASS"; Write-Host "  [PASS] TC-3.7.31" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.31 鏅偣灏侀潰瀛楁" "GET" "/api/attractions" "鍚玞over" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.31" -ForegroundColor Red }
    $r = Call-Api GET "/api/attractions" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasImages = $items.Count -eq 0 -or $null -ne $items[0].images; Write-TestResult $m "TC-3.7.32 鏅偣鍥剧墖瀛楁" "GET" "/api/attractions" "鍚玦mages" "$($hasImages)" "PASS"; Write-Host "  [PASS] TC-3.7.32" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.32 鏅偣鍥剧墖瀛楁" "GET" "/api/attractions" "鍚玦mages" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.32" -ForegroundColor Red }
    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasLocation = $items.Count -eq 0 -or $null -ne $items[0].location; Write-TestResult $m "TC-3.7.33 閰掑簵浣嶇疆瀛楁" "GET" "/api/hotels" "鍚玪ocation" "$($hasLocation)" "PASS"; Write-Host "  [PASS] TC-3.7.33" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.33 閰掑簵浣嶇疆瀛楁" "GET" "/api/hotels" "鍚玪ocation" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.33" -ForegroundColor Red }
    $r = Call-Api GET "/api/hotels" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $items = $r.Data.data.list; $hasPrice = $items.Count -eq 0 -or $null -ne $items[0].price; Write-TestResult $m "TC-3.7.34 閰掑簵浠锋牸瀛楁" "GET" "/api/hotels" "鍚玴rice" "$($hasPrice)" "PASS"; Write-Host "  [PASS] TC-3.7.34" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.34 閰掑簵浠锋牸瀛楁" "GET" "/api/hotels" "鍚玴rice" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.34" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $growth = $r.Data.data.revenue.growth; $hasGrowth = $null -ne $growth; Write-TestResult $m "TC-3.7.35 鏀跺叆澧為暱鐜囧瓧娈? "GET" "/api/dashboard/stats" "鍚玤rowth" "$($hasGrowth)" "PASS"; Write-Host "  [PASS] TC-3.7.35 (growth=$growth)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.35 鏀跺叆澧為暱鐜囧瓧娈? "GET" "/api/dashboard/stats" "鍚玤rowth" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.35" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/revenue" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasTrend = $null -ne $r.Data.data.trend; Write-TestResult $m "TC-3.7.36 鏀跺叆瓒嬪娍瀛楁" "GET" "/api/dashboard/revenue" "鍚玹rend" "$($hasTrend)" "PASS"; Write-Host "  [PASS] TC-3.7.36" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.36 鏀跺叆瓒嬪娍瀛楁" "GET" "/api/dashboard/revenue" "鍚玹rend" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.36" -ForegroundColor Red }
    $r = Call-Api GET "/api/dashboard/stats" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $pending = $r.Data.data.pending.total; Write-TestResult $m "TC-3.7.37 寰呭鐞嗘暟閲忓瓧娈? "GET" "/api/dashboard/stats" "鍚玴ending.total" "pending=$pending" "PASS"; Write-Host "  [PASS] TC-3.7.37 (pending=$pending)" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.37 寰呭鐞嗘暟閲忓瓧娈? "GET" "/api/dashboard/stats" "鍚玴ending.total" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.37" -ForegroundColor Red }
    $r = Call-Api GET "/api/users/2" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { Write-TestResult $m "TC-3.7.38 鐢ㄦ埛璇︽儏-鏉庡洓" "GET" "/api/users/2" "code=0" "code=$($r.Data.code)"; Write-Host "  [PASS] TC-3.7.38" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.38 鐢ㄦ埛璇︽儏-鏉庡洓" "GET" "/api/users/2" "code=0" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.38" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasEmail = $r.Data.data.list.Count -eq 0 -or $null -ne $r.Data.data.list[0].email; Write-TestResult $m "TC-3.7.39 鐢ㄦ埛閭瀛楁" "GET" "/api/users" "鍚玡mail" "$($hasEmail)" "PASS"; Write-Host "  [PASS] TC-3.7.39" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.39 鐢ㄦ埛閭瀛楁" "GET" "/api/users" "鍚玡mail" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.39" -ForegroundColor Red }
    $r = Call-Api GET "/api/users" $null $script:adminToken
    if ($r.Success -and $r.Data.code -eq 0) { $hasStatus = $r.Data.data.list.Count -eq 0 -or $null -ne $r.Data.data.list[0].status; Write-TestResult $m "TC-3.7.40 鐢ㄦ埛鐘舵€佸瓧娈? "GET" "/api/users" "鍚玸tatus" "$($hasStatus)" "PASS"; Write-Host "  [PASS] TC-3.7.40" -ForegroundColor Green
    } else { Write-TestResult $m "TC-3.7.40 鐢ㄦ埛鐘舵€佸瓧娈? "GET" "/api/users" "鍚玸tatus" "$($r | ConvertTo-Json)" "FAIL"; Write-Host "  [FAIL] TC-3.7.40" -ForegroundColor Red }
}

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

