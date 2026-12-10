import { randomUUID } from 'node:crypto';
import { pool } from './pool.js';
const trains = [
 ['Haramain High Speed Railway','Makkah','Madinah','2027-01-10 08:00:00','2027-01-10 10:20:00',180],
 ['Haramain High Speed Railway','Madinah','Makkah','2027-01-11 13:00:00','2027-01-11 15:20:00',175],
];
for(const t of trains) await pool.execute('INSERT INTO train_schedules(id,operator_name,origin_city,destination_city,departure_at,arrival_at,price_sar) VALUES(?,?,?,?,?,?,?)',[randomUUID(),...t]);
const hotels = [
 ['Al Safwah Royale Orchid','Makkah','Abraj Al Bait, Makkah',21.4182,39.8257,620,4.4],
 ['Anwar Al Madinah Mövenpick','Madinah','Central Area, Madinah',24.4672,39.6111,540,4.5],
 ['Dar Al Tawhid Intercontinental','Makkah','Ibrahim Al Khalil Street, Makkah',21.4188,39.8242,950,4.7],
];
for(const h of hotels) await pool.execute('INSERT INTO hotels(id,name,city,address,latitude,longitude,price_per_night_sar,rating) VALUES(?,?,?,?,?,?,?,?)',[randomUUID(),...h]);
await pool.execute('INSERT INTO exchange_rates(id,base_currency,quote_currency,rate,effective_at) VALUES(?,?,?,?,UTC_TIMESTAMP())',[randomUUID(),'SAR','IDR',4250]);
const steps=[
 ['Ihram dan niat','Memulai ihram dari miqat dengan niat Umrah.',1],
 ['Tawaf','Mengelilingi Ka’bah sebanyak tujuh putaran.',2],
 ['Sa’i','Berjalan antara Safa dan Marwah sebanyak tujuh kali perjalanan.',3],
 ['Tahallul','Memotong atau mencukur rambut sebagai penanda selesainya Umrah.',4],
];
for(const s of steps) await pool.execute('INSERT INTO manasik_steps(id,title,description,step_order) VALUES(?,?,?,?)',[randomUUID(),...s]);
console.log('Seed jadwal kereta, hotel, kurs, dan manasik selesai.');
await pool.end();
