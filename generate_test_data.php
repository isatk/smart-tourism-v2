<?php
/**
 * 智慧旅游综合服务平台 - 测试数据生成脚本
 * 生成100条模拟数据
 */

error_reporting(0);
header('Content-Type: text/plain; charset=utf-8');

$host = '127.0.0.1';
$user = 'root';
$pass = 'Tourist2024!';
$dbname = 'weiqing';

$mysqli = new mysqli($host, $user, $pass, $dbname);
if ($mysqli->connect_error) {
    die("连接失败: " . $mysqli->connect_error);
}
$mysqli->set_charset('utf8mb4');

// 启用事务
$mysqli->begin_transaction();

try {
    $count = 0;
    $results = [];

    // ==================== 1. 用户数据 (20条) ====================
    $users = [];
    for ($i = 1; $i <= 20; $i++) {
        $uid = 100 + $i;
        $username = 'user_' . str_pad($i, 4, '0', STR_PAD_LEFT);
        $mobile = '181' . str_pad($i, 8, '0', STR_PAD_LEFT);
        $openid = 'oTest' . md5('user_' . $i);
        $salt = bin2hex(random_bytes(4));
        $password = md5(md5('test123') . $salt);
        $nickname = '测试用户' . $i;
        $avatar = 'https://i.pravatar.cc/150?img=' . ($i % 70);
        $status = ($i % 10 == 0) ? 0 : 1;
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_users (uid, username, password, salt, mobile, openid, nickname, avatar, status, createtime, uniacid) 
                VALUES ($uid, '$username', '$password', '$salt', '$mobile', '$openid', '$nickname', '$avatar', $status, $createtime, 1)
                ON DUPLICATE KEY UPDATE username=username";
        $mysqli->query($sql);
        $users[] = $uid;
        $count++;
    }
    $results[] = "✅ 用户数据: 20条 (UID: 101-120)";

    // ==================== 2. 景区数据 (20条) ====================
    $scenic_names = [
        '黄山风景区', '故宫博物院', '张家界国家森林公园', '九寨沟景区', '峨眉山',
        '桂林山水', '西湖风景区', '泰山景区', '华山风景区', '漓江景区',
        '丽江古城', '凤凰古城', '平遥古城', '颐和园', '长城八达岭',
        '鼓浪屿风景区', '武夷山', '青城山', '都江堰', '庐山风景区'
    ];
    
    foreach ($scenic_names as $i => $name) {
        $id = 100 + $i;
        $price = rand(30, 300);
        $total = rand(100, 1000);
        $sales = rand(50, 500);
        $star = rand(3, 5);
        $province = ['安徽', '北京', '湖南', '四川', '广西', '浙江', '山东', '福建', '云南', '江西'][$i % 10];
        $city = ['黄山', '北京', '张家界', '成都', '桂林', '杭州', '泰安', '厦门', '武夷山', '九江'][$i % 10];
        $address = $province . $city . $name . '路1号';
        $description = '欢迎来到' . $name . '，这里是著名的旅游景点，拥有得天独厚的自然风光和深厚的历史文化底蕴。';
        $thumb = 'https://picsum.photos/800/600?random=' . $i;
        $createtime = time() - rand(86400, 2592000);
        
        // 尝试插入到景区表
        $sql = "INSERT INTO ims_hawk_scenic_spot (id, title, price, total, sales, star, province, city, address, description, thumb, status, createtime, uniacid) 
                VALUES ($id, '$name', $price, $total, $sales, $star, '$province', '$city', '$address', '$description', '$thumb', 1, $createtime, 1)
                ON DUPLICATE KEY UPDATE title=title";
        if ($mysqli->query($sql)) {
            $count++;
        }
    }
    $results[] = "✅ 景区数据: 20条";

    // ==================== 3. 酒店/民宿数据 (20条) ====================
    $hotel_names = [
        '黄山云谷酒店', '故宫旁边客栈', '张家界山景民宿', '九寨沟藏式酒店', '峨眉山金顶饭店',
        '桂林漓江饭店', '西湖柳浪宾馆', '泰山山顶酒店', '华山脚下客栈', '丽江古城客栈',
        '凤凰吊脚楼酒店', '平遥古城客栈', '颐和园招待所', '长城脚下民宿', '鼓浪屿海边客栈',
        '武夷山茶韵民宿', '青城山道家客栈', '都江堰景区酒店', '庐山云海宾馆', '黄山光明顶酒店'
    ];
    
    foreach ($hotel_names as $i => $name) {
        $id = 100 + $i;
        $price = rand(88, 688);
        $total = rand(10, 100);
        $sales = rand(5, 200);
        $province = ['安徽', '北京', '湖南', '四川', '广西', '浙江', '山东', '福建', '云南', '江西'][$i % 10];
        $city = ['黄山', '北京', '张家界', '成都', '桂林', '杭州', '泰安', '厦门', '武夷山', '九江'][$i % 10];
        $address = $province . $city . '景区路' . ($i + 1) . '号';
        $thumb = 'https://picsum.photos/800/600?random=' . ($i + 100);
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_hotel_room (id, title, price, total, sales, province, city, address, thumb, status, createtime, uniacid) 
                VALUES ($id, '$name', $price, $total, $sales, '$province', '$city', '$address', '$thumb', 1, $createtime, 1)
                ON DUPLICATE KEY UPDATE title=title";
        if ($mysqli->query($sql)) {
            $count++;
        }
    }
    $results[] = "✅ 酒店数据: 20条";

    // ==================== 4. 订单数据 (20条) ====================
    $order_status = [0, 0, 1, 1, 1, 2, 2, -1]; // 待支付、已支付、已完成、已取消
    for ($i = 1; $i <= 20; $i++) {
        $uid = 101 + ($i % 20);
        $openid = 'oTest' . md5('user_' . $uid);
        $ordersn = 'ORD' . date('Ymd') . str_pad($i, 6, '0', STR_PAD_LEFT);
        $price = rand(10, 1000) + (rand(0, 99) / 100);
        $status = $order_status[$i % count($order_status)];
        $paytype = ($status > 0) ? rand(1, 2) : 0;
        $createtime = time() - rand(0, 2592000);
        $paytime = ($status > 0) ? $createtime + rand(60, 3600) : 0;
        
        $sql = "INSERT INTO ims_ewei_shop_order (id, ordersn, openid, uid, price, status, paytype, createtime, paytime, uniacid) 
                VALUES ($i, '$ordersn', '$openid', $uid, $price, $status, $paytype, $createtime, $paytime, 1)
                ON DUPLICATE KEY UPDATE ordersn=ordersn";
        $mysqli->query($sql);
        $count++;
    }
    $results[] = "✅ 订单数据: 20条";

    // ==================== 5. 商户数据 (10条) ====================
    $merchant_names = [
        '黄山旅游集团', '北京景区管理公司', '张家界旅游股份', '四川文旅集团', '广西旅游投资',
        '浙江旅游集团', '山东文旅公司', '福建旅游集团', '云南旅游股份', '江西旅游投资'
    ];
    
    foreach ($merchant_names as $i => $name) {
        $id = 100 + $i;
        $mobile = '400' . str_pad($i, 7, '0', STR_PAD_LEFT);
        $address = '景区路' . ($i + 1) . '号';
        $logo = 'https://picsum.photos/200/200?random=' . ($i + 200);
        $status = 1;
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_ewei_shop_merchant (id, name, logo, mobile, address, status, createtime, uniacid) 
                VALUES ($id, '$name', '$logo', '$mobile', '$address', $status, $createtime, 1)
                ON DUPLICATE KEY UPDATE name=name";
        if ($mysqli->query($sql)) {
            $count++;
        }
    }
    $results[] = "✅ 商户数据: 10条";

    // ==================== 6. 商品数据 (10条) ====================
    $goods_names = [
        '景区门票成人票', '景区门票学生票', '酒店标准间', '酒店豪华间', '景区+酒店套餐',
        '特色餐饮券', '景区交通票', '导游服务', '旅游纪念品', '保险服务'
    ];
    
    foreach ($goods_names as $i => $name) {
        $id = 100 + $i;
        $title = $name;
        $price = rand(50, 500) + (rand(0, 99) / 100);
        $total = rand(100, 1000);
        $sales = rand(10, 500);
        $status = 1;
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_ewei_shop_goods (id, title, price, total, sales, status, createtime, uniacid) 
                VALUES ($id, '$title', $price, $total, $sales, $status, $createtime, 1)
                ON DUPLICATE KEY UPDATE title=title";
        $mysqli->query($sql);
        $count++;
    }
    $results[] = "✅ 商品数据: 10条";

    // ==================== 7. 分销数据 (5条) ====================
    for ($i = 1; $i <= 5; $i++) {
        $uid = 101 + $i;
        $openid = 'oTest' . md5('distributor_' . $i);
        $commission = rand(100, 5000) + (rand(0, 99) / 100);
        $withdraw = rand(50, $commission);
        $status = rand(0, 2);
        $createtime = time() - rand(86400, 2592000);
        
        $sql = "INSERT INTO ims_ewei_shop_member (uid, openid, nickname, agentid, commission, withdraw, status, createtime, uniacid) 
                VALUES ($uid, '$openid', '分销商$i', 0, $commission, $withdraw, $status, $createtime, 1)
                ON DUPLICATE KEY UPDATE openid=openid";
        $mysqli->query($sql);
        $count++;
    }
    $results[] = "✅ 分销数据: 5条";

    // 提交事务
    $mysqli->commit();

    // 输出结果
    echo "====================================\n";
    echo "智慧旅游综合服务平台 - 测试数据生成完成\n";
    echo "====================================\n\n";
    echo "生成记录统计:\n";
    foreach ($results as $r) {
        echo "$r\n";
    }
    echo "\n📊 总记录数: $count 条\n";
    echo "\n测试账号:\n";
    echo "- 用户: user_0001 ~ user_0020\n";
    echo "- 密码: test123\n";
    echo "- 手机: 18100000001 ~ 18100000020\n";
    echo "\n状态说明:\n";
    echo "- 订单status: 0=待支付, 1=已支付, 2=已完成, -1=已取消\n";
    echo "- 用户status: 0=禁用, 1=正常\n";

} catch (Exception $e) {
    $mysqli->rollback();
    echo "生成失败: " . $e->getMessage() . "\n";
}

$mysqli->close();
