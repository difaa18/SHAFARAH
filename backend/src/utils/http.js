export const ok = (res, data, status=200) => res.status(status).json({data});
export const fail = (res, status, code, message) => res.status(status).json({error:{code,message}});
export const asyncHandler = fn => (req,res,next)=>Promise.resolve(fn(req,res,next)).catch(next);
