import jwt from 'jsonwebtoken';
import { env } from '../config/env.js';
import { DomainRepo } from '../repositories/domain.repository.js';

export function attachLocationSocket(io) {
 io.use((socket,next)=>{
  try { const token=socket.handshake.auth?.token; if(!token) return next(new Error('AUTH_REQUIRED')); socket.user=jwt.verify(token,env.accessSecret); next(); }
  catch { next(new Error('TOKEN_INVALID')); }
 });
 io.on('connection',socket=>{
  socket.on('location:join',async({journeyId}={})=>{
   if(typeof journeyId!=='string'||!await DomainRepo.activeMember(socket.user.sub,journeyId)||!await DomainRepo.hasLocationConsent(socket.user.sub,journeyId)) return socket.emit('location:error',{code:'FORBIDDEN',message:'Anda bukan anggota aktif perjalanan ini.'});
   socket.join(`journey:${journeyId}`); socket.data.journeyId=journeyId;
   const locations=await DomainRepo.activeLocations(socket.user.sub,journeyId);
   socket.emit('location:snapshot',{journeyId,locations});
  });
  socket.on('location:update',async payload=>{
   const {journeyId,latitude,longitude,accuracy}=payload??{};
   if(socket.data.journeyId!==journeyId||!Number.isFinite(latitude)||!Number.isFinite(longitude)||latitude < -90||latitude>90||longitude < -180||longitude>180) return socket.emit('location:error',{code:'INVALID_LOCATION',message:'Data lokasi tidak valid atau room belum diikuti.'});
   if(!await DomainRepo.activeMember(socket.user.sub,journeyId)||!await DomainRepo.hasLocationConsent(socket.user.sub,journeyId)) return socket.emit('location:error',{code:'FORBIDDEN',message:'Akses lokasi tidak diizinkan.'});
   await DomainRepo.saveLocation(socket.user.sub,journeyId,{latitude,longitude,accuracy});
   socket.to(`journey:${journeyId}`).emit('location:updated',{userId:socket.user.sub,latitude,longitude,accuracy,updatedAt:new Date().toISOString()});
  });
  socket.on('location:stop',async({journeyId}={})=>{
   await DomainRepo.stopLocation(socket.user.sub);
   if(journeyId) socket.leave(`journey:${journeyId}`);
   socket.to(`journey:${journeyId}`).emit('location:stopped',{userId:socket.user.sub});
  });
  socket.on('disconnect',async()=>{ /* Posisi dihapus eksplisit lewat location:stop; disconnect jaringan tidak otomatis berarti persetujuan dicabut. */ });
 });
}
