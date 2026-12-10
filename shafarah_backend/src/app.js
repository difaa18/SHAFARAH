import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import router from './routes/index.js';
import { fail } from './utils/http.js';
const app=express();
app.use(helmet());
app.use(cors({origin:true,credentials:true}));
app.use(express.json({limit:'200kb'}));
app.get('/health',(_req,res)=>res.json({data:{status:'ok',service:'shafarah-api'}}));
app.use('/api',router);
app.use((_req,res)=>fail(res,404,'NOT_FOUND','Endpoint tidak ditemukan.'));
app.use((err,_req,res,_next)=>{
 console.error(err);
 const status=err.status??500;
 fail(res,status,err.code??'INTERNAL_ERROR',status>=500?'Terjadi kesalahan pada server.':err.message);
});
export default app;
