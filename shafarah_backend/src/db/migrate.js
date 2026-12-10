import fs from 'node:fs/promises';
import { pool } from './pool.js';
const sql = await fs.readFile(new URL('./schema.sql', import.meta.url), 'utf8');
const cleanSql = sql.split('\n').filter(line => !line.trim().startsWith('--')).join('\n');
const statements = cleanSql.split(';').map(s=>s.trim()).filter(Boolean);
for (const statement of statements) await pool.query(statement);
console.log('Migrasi SHAFARAH selesai.');
await pool.end();
