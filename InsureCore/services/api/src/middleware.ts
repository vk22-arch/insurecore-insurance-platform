import {Request,Response,NextFunction} from 'express';
import jwt from 'jsonwebtoken';
import {Role} from './domain';
export interface AuthRequest extends Request { user?:{id:string;email:string;role:Role}; requestId?:string }
export function auth(req:AuthRequest,res:Response,next:NextFunction){
 const token=req.headers.authorization?.replace(/^Bearer\s+/i,'');
 if(!token) return res.status(401).json({error:{code:'UNAUTHENTICATED',message:'Bearer token required'}});
 try{req.user=jwt.verify(token,process.env.JWT_SECRET||'local_only_change_this_secret_123456789') as any; next();}
 catch{return res.status(401).json({error:{code:'INVALID_TOKEN',message:'Token is invalid or expired'}});}
}
export function roles(...allowed:Role[]){return (req:AuthRequest,res:Response,next:NextFunction)=>{if(!req.user||!allowed.includes(req.user.role))return res.status(403).json({error:{code:'FORBIDDEN',message:'Insufficient role'}});next();};}
export function ownerOrStaff(req:AuthRequest,ownerId:string){return req.user?.id===ownerId||['ADMIN','AGENT','UNDERWRITER','CLAIMS_OFFICER','FINANCE_OFFICER'].includes(req.user?.role||'');}
