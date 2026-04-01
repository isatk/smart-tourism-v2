<?php
// 订单数据生成 - 修复tradepaytype版
error_reporting(0);
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');
echo "开始生成40条订单数据...\n";
$count = 0;
try {
    for ($i = 1; $i <= 40; $i++) {
        $ordersn = 'ORD' . date('Ymd') . str_pad($i, 6, '0', STR_PAD_LEFT);
        $openid = 'oTest' . substr(md5('user_' . (101+$i%20)), 0, 28);
        $price = rand(10, 1000) + (rand(0, 99)/100);
        $status = $i % 8;
        $createtime = time() - rand(0, 2592000);
        $sql = "INSERT INTO ims_ewei_shop_order (
            uniacid, openid, ordersn, price, goodsprice, status, createtime,
            sendtype, ismr, liveid, ordersn_trade, tradepaytype
        ) VALUES (
            1, '$openid', '$ordersn', $price, $price, $status, $createtime,
            0, 0, 0, '', 0
        )";
        if ($mysqli->query($sql)) {
            $count++;
        }
    }
    echo "[OK] 订单: $count 条\n";
} catch(Exception $e) {
    echo "[ERROR] " . $e->getMessage() . "\n";
}
$mysqli->close();
