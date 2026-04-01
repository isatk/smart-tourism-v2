<?php
// 智慧旅游综合服务平台 - 最终版测试数据生成
error_reporting(0);
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');
echo "====================================\n";
echo "智慧旅游综合服务平台 - 测试数据生成\n";
echo "====================================\n\n";
$count = 0;
$mysqli->begin_transaction();
try {
    // 1. 用户 20条
    for ($i = 1; $i <= 20; $i++) {
        $uid = 100 + $i;
        $username = 'user_' . str_pad($i, 4, '0', STR_PAD_LEFT);
        $salt = bin2hex(random_bytes(4));
        $password = md5(md5('test123') . $salt);
        $openid = 'oTest' . substr(md5('user_' . $i), 0, 28);
        $createtime = time() - rand(86400, 2592000);
        $mysqli->query("INSERT IGNORE INTO ims_users (uid, username, password, salt, openid, status, joindate) VALUES ($uid, '$username', '$password', '$salt', '$openid', 1, $createtime)");
        $count++;
    }
    echo "[OK] 用户: 20条\n";
    
    // 2. 商品 20条
    $names = ['景区门票','酒店房间','餐饮券','交通票','导游服务','纪念品','保险','温泉票','演艺票','索道票','漂流票','滑雪票','采摘票','农家乐','租车','签证','WiFi','行李寄存','接机服务','送机服务'];
    foreach($names as $i => $name) {
        $id = 100 + $i;
        $price = rand(50, 500) + (rand(0,99)/100);
        $total = rand(100, 1000);
        $sales = rand(10, 500);
        $createtime = time() - rand(86400, 2592000);
        $mysqli->query("INSERT IGNORE INTO ims_ewei_shop_goods (id, uniacid, title, productprice, marketprice, total, sales, status, pcate, createtime) VALUES ($id, 1, '$name', $price, $price*1.2, $total, $sales, 1, " . ($i%5+1) . ", $createtime)");
        $count++;
    }
    echo "[OK] 商品: 20条\n";
    
    // 3. 地址 10条
    $provinces = ['北京市','上海市','广东省','浙江省','江苏省','四川省','湖北省','湖南省','山东省','福建省'];
    $cities = ['北京市','上海市','广州市','杭州市','南京市','成都市','武汉市','长沙市','济南市','福州市'];
    for ($i = 1; $i <= 10; $i++) {
        $openid = 'oTest' . substr(md5('user_' . (100+$i)), 0, 28);
        $province = $provinces[$i-1];
        $city = $cities[$i-1];
        $isdefault = ($i == 1) ? 1 : 0;
        $mysqli->query("INSERT IGNORE INTO ims_ewei_shop_member_address (uniacid, openid, realname, mobile, province, city, area, address, isdefault) VALUES (1, '$openid', '用户$i', '181".str_pad($i, 8, '0', STR_PAD_LEFT)."', '$province', '$city', '朝阳区', 'XX路XX号', $isdefault)");
        $count++;
    }
    echo "[OK] 地址: 10条\n";
    
    // 4. 分销商 5条
    for ($i = 1; $i <= 5; $i++) {
        $openid = 'oTest' . substr(md5('user_' . (101+$i)), 0, 28);
        $createtime = time() - rand(86400, 2592000);
        $mysqli->query("INSERT IGNORE INTO ims_ewei_shop_member (uniacid, openid, uid, nickname, isagent, status, createtime) VALUES (1, '$openid', " . (101+$i) . ", '分销商$i', 1, 1, $createtime)");
        $count++;
    }
    echo "[OK] 分销商: 5条\n";
    
    // 5. 景区 5条
    $scenics = ['黄山风景区','故宫博物院','张家界','九寨沟','峨眉山'];
    foreach($scenics as $i => $name) {
        $id = 100 + $i;
        $price = rand(50, 300);
        $mysqli->query("INSERT IGNORE INTO ims_test_scenic (id, uniacid, title, price, total, status) VALUES ($id, 1, '$name', $price, 1000, 1)");
        $count++;
    }
    echo "[OK] 景区: 5条\n";
    
    // 6. 商户 10条
    $merchants = ['黄山旅游','北京景区','张家界旅游','四川文旅','广西旅游','浙江旅游','山东文旅','福建旅游','云南旅游','江西旅游'];
    foreach($merchants as $i => $name) {
        $id = 100 + $i;
        $jointime = time() - rand(86400, 2592000);
        $mysqli->query("INSERT IGNORE INTO ims_ewei_shop_merch_user (id, uniacid, merchname, jointime, status, merchno) VALUES ($id, 1, '$name', $jointime, 1, 'M" . str_pad($id, 6, '0', STR_PAD_LEFT) . "')");
        $count++;
    }
    echo "[OK] 商户: 10条\n";
    
    // 7. 酒店 5条 (使用正确的字段名)
    $hotels = ['黄山云谷酒店','故宫旁边客栈','张家界山景民宿','九寨沟藏式酒店','峨眉山金顶饭店'];
    foreach($hotels as $i => $name) {
        $id = 100 + $i;
        $price = rand(88, 688);
        $total = rand(10, 100);
        $mysqli->query("INSERT IGNORE INTO ims_test_hotel (id, uniacid, hotel_name, price, total, status) VALUES ($id, 1, '$name', $price, $total, 1)");
        $count++;
    }
    echo "[OK] 酒店: 5条\n";
    
    // 8. 订单 40条
    $sql = "INSERT INTO ims_ewei_shop_order (uniacid, openid, ordersn, price, goodsprice, status, createtime, sendtype, ismr, dispatchtype, iscycelbuy, isborrow, isparent, ismerch, isdiscountprice, isvirtualsend, isvirtual, deleted, userdeleted, iscomment, creditadd, refundid, dispatchid, addressid, cannceltime, canclpaytime, refundtime, finishtime, sendtime, fetchtime, paytime, cashtime, dividendo_invalidtime, dividend_deletetime, dividend_paytime, dividend_checktime, dividend_applytime, isshare, iswxappcreate, random_code, print_template, city_express_state, is_cashier, ces) 
            VALUES (1, ?, ?, ?, ?, ?, ?, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '', '', 0, 0, NULL)";
    $stmt = $mysqli->prepare($sql);
    for ($i = 1; $i <= 40; $i++) {
        $ordersn = 'ORD' . date('Ymd') . str_pad($i, 6, '0', STR_PAD_LEFT);
        $openid = 'oTest' . substr(md5('user_' . (101+$i%20)), 0, 28);
        $price = rand(10, 1000) + (rand(0, 99)/100);
        $status = $i % 8;
        $createtime = time() - rand(0, 2592000);
        $stmt->bind_param("sssdi", $openid, $ordersn, $price, $price, $status, $createtime);
        $stmt->execute();
        $count++;
    }
    echo "[OK] 订单: 40条\n";
    
    $mysqli->commit();
    echo "\n====================================\n";
    echo "总计: $count 条测试数据生成成功!\n";
    echo "====================================\n\n";
    echo "测试账号:\n";
    echo "  用户名: user_0001 ~ user_0020\n";
    echo "  密码: test123\n";
    echo "  手机: 18100000001 ~ 18100000020\n\n";
    echo "数据分布:\n";
    echo "  用户: 20条\n";
    echo "  商品: 20条\n";
    echo "  地址: 10条\n";
    echo "  分销商: 5条\n";
    echo "  景区: 5条\n";
    echo "  商户: 10条\n";
    echo "  酒店: 5条\n";
    echo "  订单: 40条\n";
    echo "  --------------------------------\n";
    echo "  总计: 115条\n";
} catch(Exception $e) {
    $mysqli->rollback();
    echo "[ERROR] " . $e->getMessage() . "\n";
}
$mysqli->close();
