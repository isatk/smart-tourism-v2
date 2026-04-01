const mysql = require('mysql2/promise');

(async () => {
  const conn = await mysql.createConnection({
    host: 'localhost', user: 'root', password: 'root', database: 'tourist_db', charset: 'utf8mb4'
  });

  // Fix ticket_types: old attraction IDs 1-5 -> new IDs 6-10
  await conn.execute('UPDATE ticket_types SET attraction_id = attraction_id + 5 WHERE attraction_id BETWEEN 1 AND 5');
  console.log('✅ ticket_types attraction_ids updated (1-5 -> 6-10)');

  // Fix room_types: old hotel IDs 1-4 -> new IDs 5-8
  await conn.execute('UPDATE room_types SET hotel_id = hotel_id + 4 WHERE hotel_id BETWEEN 1 AND 4');
  console.log('✅ room_types hotel_ids updated (1-4 -> 5-8)');

  // Fix hot_attractions
  await conn.execute('UPDATE hot_attractions SET item_id = item_id + 5 WHERE item_id BETWEEN 1 AND 5');
  console.log('✅ hot_attractions item_ids updated');

  // Fix hot_hotels
  await conn.execute('UPDATE hot_hotels SET item_id = item_id + 4 WHERE item_id BETWEEN 1 AND 4');
  console.log('✅ hot_hotels item_ids updated');

  // Fix hot_restaurants
  await conn.execute('UPDATE hot_restaurants SET item_id = item_id + 4 WHERE item_id BETWEEN 1 AND 4');
  console.log('✅ hot_restaurants item_ids updated');

  // Fix banners link_value: attraction -> 6 (故宫)
  await conn.execute("UPDATE banners SET link_value = '6' WHERE link_type = 'attraction'");
  // Fix banners link_value: hotel -> 5 (王府半岛)
  await conn.execute("UPDATE banners SET link_value = '5' WHERE link_type = 'hotel'");
  // Fix banners link_value: restaurant -> 5 (全聚德)
  await conn.execute("UPDATE banners SET link_value = '5' WHERE link_type = 'restaurant'");
  console.log('✅ banners link_value updated');

  // Final verification
  console.log('\n--- Final Verification ---');
  
  const [attrs] = await conn.execute('SELECT id, name FROM attractions ORDER BY id');
  console.log('Attractions:', attrs.map(a => `${a.id}:${a.name}`).join(', '));

  const [tickets] = await conn.execute('SELECT id, attraction_id, name FROM ticket_types ORDER BY attraction_id, id');
  console.log('Ticket Types:');
  tickets.forEach(t => console.log(`  [${t.attraction_id}] ${t.name}`));

  const [rooms] = await conn.execute('SELECT id, hotel_id, name FROM room_types ORDER BY hotel_id, id');
  console.log('Room Types:');
  rooms.forEach(r => console.log(`  [Hotel ${r.hotel_id}] ${r.name}`));

  const [banners] = await conn.execute('SELECT id, title, link_type, link_value FROM banners ORDER BY sort');
  console.log('Banners:');
  banners.forEach(b => console.log(`  ${b.title}: ${b.link_type} -> ${b.link_value}`));

  await conn.end();
  console.log('\n✅ All IDs fixed!');
})().catch(e => { console.error('❌', e.message); process.exit(1); });
