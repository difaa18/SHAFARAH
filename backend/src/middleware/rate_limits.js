import rateLimit from 'express-rate-limit';
export const authLimiter=rateLimit({windowMs:15*60*1000,limit:10,standardHeaders:true,legacyHeaders:false,message:{error:{code:'RATE_LIMITED',message:'Terlalu banyak percobaan. Coba lagi nanti.'}}});
export const crowdLimiter=rateLimit({windowMs:60*60*1000,limit:8,standardHeaders:true,legacyHeaders:false,message:{error:{code:'RATE_LIMITED',message:'Batas laporan per jam tercapai.'}}});
