import { Pool } from 'pg';
export const pool = new Pool({ connectionString: process.env.DATABASE_URL, max: 12, idleTimeoutMillis: 30000, connectionTimeoutMillis: 5000 });
pool.on('error', err => console.error(JSON.stringify({level:'error',event:'db_pool_error',message:err.message})));
export async function query<T=any>(sql:string, params:any[]=[]):Promise<{rows:T[];rowCount:number|null}> {
 const r=await pool.query(sql,params); return {rows:r.rows as T[],rowCount:r.rowCount};
}
export async function transaction<T>(fn:(client:any)=>Promise<T>):Promise<T>{
 const c=await pool.connect(); try{await c.query('BEGIN'); const out=await fn(c); await c.query('COMMIT'); return out;}
 catch(e){await c.query('ROLLBACK'); throw e;} finally{c.release();}
}
