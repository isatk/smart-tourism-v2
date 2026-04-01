<?php
// 订单数据生成 - 使用Prepared Statement
error_reporting(0);
$mysqli = new mysqli('127.0.0.1', 'root', 'Tourist2024!', 'weiqing');
$mysqli->set_charset('utf8mb4');
echo "开始生成40条订单数据...\n";
$count = 0;
try {
    $sql = "INSERT INTO ims_ewei_shop_order (
        uniacid, openid, ordersn, price, goodsprice, discountprice, status, 
        createtime, sendtype, ismr, dispatchtype, iscycelbuy, isborrow, isparent, 
        ismerch, isdiscountprice, isvirtualsend, isvirtual, deleted, userdeleted, 
        iscomment, creditadd, refundid, dispatchid, addressid, cannceltime, 
        canclpaytime, refundtime, finishtime, sendtime, fetchtime, paytime, 
        cashtime, dividendo_invalidtime, dividend_deletetime, dividend_paytime, 
        dividend_checktime, dividend_applytime, isshare, iswxappcreate, 
        random_code, print_template, city_express_state, is_cashier, ces,
        liveid, expresscom, expresssn, apppay, taskdiscountprice, verifyendtime, 
        lotterydiscountprice, dispatchkey, quickid, istrade, isnewstore, 
        ordersn_trade, tradepaytype, dowpayment, betweenprice, isshare, 
        officcode, city_express_state, is_cashier, headsid, dividend_applytime, 
        dividend_checktime, dividend_paytime, dividend_invalidtime, dividend_deletetime, dividend_status
    ) VALUES (
        1, ?, ?, ?, ?, 0, ?, ?, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, '', '', 0, 0, NULL,
        '', '', 0, 0, 0, 0, '', 0, 0, 0, '', NULL, 0, 0, 0, '', 0, 0, 0, 0, 0, 0, 0, 0
    )";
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
    echo "[OK] 订单: $count 条\n";
    echo "总计生成 $count 条订单数据!\n";
} catch(Exception $e) {
    echo "[ERROR] " . $e->getMessage() . "\n";
}
$mysqli->close();
