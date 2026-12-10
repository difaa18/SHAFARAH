import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { createHash, randomBytes, randomUUID } from 'node:crypto';
import { env } from '../config/env.js';
import { AuthRepo } from '../repositories/auth.repository.js';
import { DomainRepo } from '../repositories/domain.repository.js';
const hash = value => createHash('sha256').update(value).digest('hex');
function access(user){return jwt.sign({sub:user.id,email:user.email},env.accessSecret,{expiresIn:env.accessTtl});}
async function tokens(user){const accessToken=access(user),refreshToken=randomBytes(48).toString('hex');const expires=new Date(Date.now()+env.refreshDays*86400000);await AuthRepo.saveRefresh(randomUUID(),user.id,hash(refreshToken),expires);return {accessToken,refreshToken};}
export const AuthService={
 async register(d){if(await AuthRepo.byEmail(d.email))throw Object.assign(new Error('Email sudah terdaftar.'),{status:409,code:'EMAIL_EXISTS'});const id=randomUUID(),passwordHash=await bcrypt.hash(d.password,12);await AuthRepo.create(id,d.name,d.email,d.phone,passwordHash);await DomainRepo.ensureJourney(id);const user=await AuthRepo.byId(id);return {user,...await tokens(user)};},
 async login(d){const row=await AuthRepo.byEmail(d.email);if(!row||!await bcrypt.compare(d.password,row.password_hash))throw Object.assign(new Error('Email atau password salah.'),{status:401,code:'INVALID_CREDENTIALS'});const user=await AuthRepo.byId(row.id);return {user,...await tokens(user)};},
 async refresh(token){const row=await AuthRepo.refresh(hash(token));if(!row)throw Object.assign(new Error('Refresh token tidak valid.'),{status:401,code:'REFRESH_INVALID'});await AuthRepo.revokeRefresh(hash(token));const user=await AuthRepo.byId(row.user_id);return {user,...await tokens(user)};},
 async logout(token){if(token)await AuthRepo.revokeRefresh(hash(token));},
 async forgot(email){const user=await AuthRepo.byEmail(email);if(!user)return {message:'Jika email terdaftar, instruksi pemulihan akan dikirim.'};const raw=randomBytes(32).toString('hex');await AuthRepo.saveReset(randomUUID(),user.id,hash(raw),new Date(Date.now()+env.resetMinutes*60000));return {message:'Instruksi pemulihan dibuat.',resetToken:env.nodeEnv==='development'?raw:undefined};},
 async reset(token,password){const row=await AuthRepo.reset(hash(token));if(!row)throw Object.assign(new Error('Token reset tidak valid atau kedaluwarsa.'),{status:400,code:'RESET_INVALID'});await AuthRepo.updatePassword(row.user_id,await bcrypt.hash(password,12));const {pool}=await import('../db/pool.js');await pool.execute('UPDATE password_resets SET used_at=UTC_TIMESTAMP() WHERE id=?',[row.id]);},
};
