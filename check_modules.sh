#!/bin/bash
echo '=== 模块列表 ==='
mysql -uroot -pTourist2024! weiqing -e 'SELECT name, identifie, version, author FROM ims_modules ORDER BY name;'

echo ''
echo '=== 各模块表数量 ==='
for prefix in ewei_shopv2 we7_wmall hawk_scenic kundian_farm fyly_sun; do
  count=$(mysql -uroot -pTourist2024! weiqing -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='weiqing' AND table_name LIKE 'ims_${prefix}%';")
  echo "$prefix: $count tables"
done

echo ''
echo '=== 总表数量 ==='
mysql -uroot -pTourist2024! weiqing -N -e 'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema="weiqing";'
