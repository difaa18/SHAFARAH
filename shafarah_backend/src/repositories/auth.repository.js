import { pool } from '../db/pool.js';
export const AuthRepo={
 async byEmail(email){const [r]=await pool.execute('SELECT * FROM users WHERE email=?',[email]);return r[0];},
 async byId(id){const [r]=await pool.execute('SELECT id,name,email,phone FROM users WHERE id=?',[id]);return r[0];},
 async create(id,name,email,phone,hash){await pool.execute('INSERT INTO users(id,name,email,phone,password_hash) VALUES(?,?,?,?,?)',[id,name,email,phone,hash]);},
 async saveRefresh(id,userId,hash,expires){await pool.execute('INSERT INTO refresh_tokens(id,user_id,token_hash,expires_at) VALUES(?,?,?,?)',[id,userId,hash,expires]);},
 async refresh(hash){const [r]=await pool.execute('SELECT * FROM refresh_tokens WHERE token_hash=? AND revoked_at IS NULL AND expires_at>UTC_TIMESTAMP()',[hash]);return r[0];},
 async revokeRefresh(hash){await pool.execute('UPDATE refresh_tokens SET revoked_at=UTC_TIMESTAMP() WHERE token_hash=?',[hash]);},
 async saveReset(id,userId,hash,expires){await pool.execute('INSERT INTO password_resets(id,user_id,token_hash,expires_at) VALUES(?,?,?,?)',[id,userId,hash,expires]);},
 async reset(hash){const [r]=await pool.execute('SELECT * FROM password_resets WHERE token_hash=? AND used_at IS NULL AND expires_at>UTC_TIMESTAMP()',[hash]);return r[0];},
 async updatePassword(userId,hash){await pool.execute('UPDATE users SET password_hash=? WHERE id=?',[hash,userId]);}
};
