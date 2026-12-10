import { randomUUID } from 'node:crypto';
import { AuthService } from '../services/auth.service.js';
import { AuthRepo } from '../repositories/auth.repository.js';
import { DomainRepo } from '../repositories/domain.repository.js';
import { ok, fail } from '../utils/http.js';
export const auth={
 register:async(req,res)=>ok(res,await AuthService.register(req.body),201),
 login:async(req,res)=>ok(res,await AuthService.login(req.body)),
 forgot:async(req,res)=>ok(res,await AuthService.forgot(req.body.email)),
 reset:async(req,res)=>{await AuthService.reset(req.body.token,req.body.password);ok(res,{message:'Kata sandi berhasil diperbarui.'});},
 refresh:async(req,res)=>ok(res,await AuthService.refresh(req.body.refreshToken)),
 logout:async(req,res)=>{await AuthService.logout(req.body.refreshToken);ok(res,{message:'Anda telah keluar.'});},
 profile:async(req,res)=>{const user=await AuthRepo.byId(req.user.sub);ok(res,user);},
 updateProfile:async(req,res)=>{const {pool}=await import('../db/pool.js');await pool.execute('UPDATE users SET name=?,phone=? WHERE id=?',[req.body.name,req.body.phone,req.user.sub]);ok(res,await AuthRepo.byId(req.user.sub));}
};
export const travel={
 itinerary:async(req,res)=>ok(res,await DomainRepo.itinerary(req.user.sub,req.query)),
 addItinerary:async(req,res)=>ok(res,await DomainRepo.addItinerary(req.user.sub,req.body),201),
 deleteItinerary:async(req,res)=>{const yes=await DomainRepo.deleteItinerary(req.user.sub,req.params.id);yes?ok(res,{deleted:true}):fail(res,404,'NOT_FOUND','Agenda tidak ditemukan.');},
 trains:async(req,res)=>ok(res,await DomainRepo.trains(req.query)),
 hotels:async(req,res)=>{const rows=await DomainRepo.hotels(req.query);const result=rows.map(h=>{const lat=Number.isFinite(Number(req.query.latitude))?Number(req.query.latitude):(h.city==='Makkah'?21.4225:24.4672);const lng=Number.isFinite(Number(req.query.longitude))?Number(req.query.longitude):(h.city==='Makkah'?39.8262:39.6111);return {...h,distanceKm:haversine(lat,lng,Number(h.latitude),Number(h.longitude))};});ok(res,result);},
 currentJourney:async(req,res)=>ok(res,await DomainRepo.currentJourney(req.user.sub)),
 members:async(req,res)=>ok(res,await DomainRepo.members(req.user.sub,req.query)),
 invite:async(req,res)=>ok(res,await DomainRepo.invite(req.user.sub,req.body.contact),201),
 invitationAction:async(req,res)=>{const yes=await DomainRepo.invitationAction(req.user.sub,req.body.inviteCode,req.body.status);yes?ok(res,{status:req.body.status}):fail(res,404,'INVITATION_NOT_FOUND','Undangan tidak ditemukan atau kedaluwarsa.');},
 documents:async(req,res)=>ok(res,await DomainRepo.documents(req.user.sub,req.query)),
 manasik:async(req,res)=>ok(res,await DomainRepo.manasik(req.user.sub,req.query)),
};
function haversine(a,b,c,d){const R=6371,rad=x=>x*Math.PI/180;const x=Math.sin(rad(c-a)/2)**2+Math.cos(rad(a))*Math.cos(rad(c))*Math.sin(rad(d-b)/2)**2;return 2*R*Math.asin(Math.sqrt(x));}
export const finance={
 budgets:async(req,res)=>ok(res,await DomainRepo.budgets(req.user.sub,req.query)),
 updateBudget:async(req,res)=>ok(res,await DomainRepo.updateBudget(req.user.sub,req.body.category,req.body.amount)),
 expenses:async(req,res)=>ok(res,await DomainRepo.expenses(req.user.sub,req.query)),
 addExpense:async(req,res)=>ok(res,await DomainRepo.addExpense(req.user.sub,req.body),201),
 updateExpense:async(req,res)=>{const r=await DomainRepo.updateExpense(req.user.sub,req.params.id,req.body);r?ok(res,r):fail(res,404,'NOT_FOUND','Pengeluaran tidak ditemukan.');},
 deleteExpense:async(req,res)=>{const r=await DomainRepo.deleteExpense(req.user.sub,req.params.id);r?ok(res,{deleted:true}):fail(res,404,'NOT_FOUND','Pengeluaran tidak ditemukan.');},
 fx:async(req,res)=>ok(res,await DomainRepo.fx()),
};
export const crowd={
 list:async(req,res)=>ok(res,await DomainRepo.crowdReports(req.query)),
 create:async(req,res)=>ok(res,await DomainRepo.addCrowd(req.user.sub,req.body),201),
};
export const location={
 consent:async(req,res)=>ok(res,await DomainRepo.grantLocationConsent(req.user.sub,req.body.journeyId)),
 stop:async(req,res)=>{await DomainRepo.stopLocation(req.user.sub);req.app.get('io').to(`user:${req.user.sub}`).emit('location:stopped',{userId:req.user.sub});ok(res,{sharing:false});},
};
