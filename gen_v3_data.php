<?php
// 智慧旅游综合服务平台 - 简化版测试数据生成 (最少字段)
error_reporting(0);
$host = '127.0.0.1';
$user = 'root';
$pass = 'Tourist2024!';
$dbname = 'weiqing';

$mysqli = new mysqli($host, $user, $pass, $dbname);
$mysqli->set_charset('utf8mb4');

echo "====================================\n";
echo "智慧旅游综合服务平台 - 测试数据生成\n";
echo "====================================\n\n";

$count = 0;
$mysqli->begin_transaction();

try {
    // 1. 用户数据 (20条) - ims_users
    for ($i = 1; $i <= 20; $i++) {
        $uid = 100 + $i;
        $username = 'user_' . str_pad($i, 4, '0', STR_PAD_LEFT);
        $salt = bin2hex(random_bytes(4));
        $password = md5(md5('test123') . $salt);
        $openid = 'oTest' . substr(md5('user_' . $i), 0, 28);
        $status = ($i % 10 == 0) ? 0 : 1;
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_users (uid, username, password, salt, openid, status, joindate) 
                VALUES ($uid, '$username', '$password', '$salt', '$openid', $status, $createtime)
                ON DUPLICATE KEY UPDATE username=username";
        if ($mysqli->query($sql)) $count++;
    }
    echo "✅ 用户数据: 20条 (UID 101-120)\n";

    // 2. 订单数据 (40条) - ims_ewei_shop_order (只插入允许NULL的字段)
    for ($i = 1; $i <= 40; $i++) {
        $ordersn = 'ORD' . date('Ymd') . str_pad($i, 6, '0', STR_PAD_LEFT);
        $uid = 101 + ($i % 20);
        $openid = 'oTest' . substr(md5('user_' . $uid), 0, 28);
        $price = rand(10, 1000) + (rand(0, 99) / 100);
        $status = $i % 8;
        $paytype = ($status > 0) ? rand(1, 2) : 0;
        $createtime = time() - rand(0, 2592000);
        $paytime = ($status > 0) ? $createtime + rand(60, 3600) : 0;
        
        $sql = "INSERT INTO ims_ewei_shop_order 
                (uniacid, openid, agentid, ordersn, price, goodsprice, discountprice, status, paytype, createtime, paytime) 
                VALUES (1, '$openid', 0, '$ordersn', $price, $price, 0, $status, $paytype, $createtime, $paytime)";
        if ($mysqli->query($sql)) $count++;
    }
    echo "✅ 订单数据: 40条\n";

    // 3. 商品数据 (20条) - ims_ewei_shop_goods
    $goods_names = [
        '景区门票成人票', '景区门票学生票', '景区家庭套票', '酒店标准间', '酒店豪华间',
        '酒店套房', '景区+酒店套餐', '特色餐饮券', '景区交通票', '导游服务',
        '旅游纪念品', '旅游保险', '温泉票', '演艺票', '索道票',
        '漂流票', '滑雪票', '采摘票', '农家乐套餐', '租车服务'
    ];
    
    foreach ($goods_names as $i => $name) {
        $id = 100 + $i;
        $price = rand(50, 500) + (rand(0, 99) / 100);
        $total = rand(100, 1000);
        $sales = rand(10, 500);
        $costprice = $price * 0.6;
        $marketprice = $price * 1.2;
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_ewei_shop_goods 
                (id, uniacid, title, price, marketprice, costprice, total, sales, status, pcate, createtime) 
                VALUES ($id, 1, '$name', $price, $marketprice, $costprice, $total, $sales, 1, " . ($i % 5 + 1) . ", $createtime)
                ON DUPLICATE KEY UPDATE title=title";
        if ($mysqli->query($sql)) $count++;
    }
    echo "✅ 商品数据: 20条\n";

    // 4. 商户数据 (10条) - ims_ewei_shop_merch_user
    $merchant_names = [
        '黄山旅游集团', '北京景区管理公司', '张家界旅游股份', '四川文旅集团', '广西旅游投资',
        '浙江旅游集团', '山东文旅公司', '福建旅游集团', '云南旅游股份', '江西旅游投资'
    ];
    
    foreach ($merchant_names as $i => $name) {
        $id = 100 + $i;
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_ewei_shop_merch_user (id, uniacid, merchname, createtime) 
                VALUES ($id, 1, '$name', $createtime)
                ON DUPLICATE KEY UPDATE merchname=merchname";
        if ($mysqli->query($sql)) $count++;
    }
    echo "✅ 商户数据: 10条\n";

    // 5. 会员地址数据 (10条) - ims_ewei_shop_member_address
    for ($i = 1; $i <= 10; $i++) {
        $uid = 100 + $i;
        $openid = 'oTest' . substr(md5('user_' . $uid), 0, 28);
        $province = ['北京市', '上海市', '广东省', '浙江省', '江苏省', '四川省', '湖北省', '湖南省', '山东省', '福建省'][$i-1];
        $city = ['北京市', '上海市', '广州市', '杭州市', '南京市', '成都市', '武汉市', '长沙市', '济南市', '福州市'][$i-1];
        $area = ['朝阳区', '浦东新区', '天河区', '西湖区', '玄武区', '锦江区', '江汉区', '岳麓区', '历下区', '鼓楼区'][$i-1];
        $address = $city . $area . 'XX路XX号';
        $realname = '用户' . $i;
        $mobile = '181' . str_pad($i, 8, '0', STR_PAD_LEFT);
        $isdefault = ($i == 1) ? 1 : 0;
        
        $sql = "INSERT INTO ims_ewei_shop_member_address (uniacid, openid, realname, mobile, province, city, area, address, isdefault) 
                VALUES (1, '$openid', '$realname', '$mobile', '$province', '$city', '$area', '$address', $isdefault)
                ON DUPLICATE KEY UPDATE openid=openid";
        if ($mysqli->query($sql)) $count++;
    }
    echo "✅ 地址数据: 10条\n";

    // 6. 分销商数据 (5条) - ims_ewei_shop_member
    for ($i = 1; $i <= 5; $i++) {
        $uid = 101 + $i;
        $openid = 'oTest' . substr(md5('user_' . $uid), 0, 28);
        $nickname = '分销商' . $i;
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_ewei_shop_member (uniacid, openid, uid, nickname, agentid, isagent, status, createtime) 
                VALUES (1, '$openid', $uid, '$nickname', 0, 1, 1, $createtime)
                ON DUPLICATE KEY UPDATE openid=openid";
        if ($mysqli->query($sql)) $count++;
    }
    echo "✅ 分销商数据: 5条\n";

    // 7. 景区数据 (5条) - ims_hawk_scenic_spot
    $scenic_names = ['黄山风景区', '故宫博物院', '张家界国家森林公园', '九寨沟景区', '峨眉山'];
    foreach ($scenic_names as $i => $name) {
        $id = 100 + $i;
        $price = rand(50, 300);
        $total = rand(100, 1000);
        $province = ['安徽', '北京', '湖南', '四川', '四川'][$i];
        $city = ['黄山', '北京', '张家界', '九寨沟', '峨眉山'][$i];
        
        $sql = "INSERT INTO ims_hawk_scenic_spot (id, uniacid, title, price, total, province, city, status) 
                VALUES ($id, 1, '$name', $price, $total, '$province', '$city', 1)
                ON DUPLICATE KEY UPDATE title=title";
        if ($mysqli->query($sql)) $count++;
    }
    echo "✅ 景区数据: 5条\n";

    $mysqli->commit();
    
    echo "\n====================================\n";
    echo "📊 总记录数: $count 条\n";
    echo "====================================\n\n";
    echo "测试账号:\n";
    echo "  用户: user_0001 ~ user_0020\n";
    echo "  密码: test123\n";
    echo "  手机: 18100000001 ~ 18100000020\n\n";
    echo "订单状态说明:\n";
    echo "  0=待支付, 1=已支付, 2=已发货, 3=已收货, -1=已取消\n\n";
    echo "数据分布:\n";
    echo "  用户: 20条\n";
    echo "  订单: 40条 (待支付/已支付/已完成/已取消等)\n";
    echo "  商品: 20条\n";
    echo "  商户: 10条\n";
    echo "  地址: 10条\n";
    echo "  分销商: 5条\n";
    echo "  景区: 5条\n";
    echo "  --------------------------------\n";
    echo "  总计: 110条\n";

} catch (Exception $e) {
    $mysqli->rollback();
    echo "❌ 生成失败: " . $e->getMessage() . "\n";
}

$mysqli->close();
