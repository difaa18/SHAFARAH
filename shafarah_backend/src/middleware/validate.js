import { fail } from '../utils/http.js';
export const validate = schema => (req,res,next)=>{
 const result=schema.safeParse({body:req.body ?? {},query:req.query ?? {},params:req.params ?? {}});
 if(!result.success) return fail(res,422,'VALIDATION_ERROR',result.error.issues.map(i=>`${i.path.join('.')}: ${i.message}`).join('; '));
 req.validated=result.data;next();
};
