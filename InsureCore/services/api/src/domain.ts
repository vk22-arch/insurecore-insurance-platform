export type Role='POLICYHOLDER'|'AGENT'|'UNDERWRITER'|'CLAIMS_OFFICER'|'FINANCE_OFFICER'|'ADMIN';
export function premium(coverage:string|number, rate:string|number, months:number):string {
 const amount=Number(coverage), r=Number(rate);
 if(!Number.isFinite(amount)||amount<=0||!Number.isFinite(r)||r<=0||!Number.isInteger(months)||months<1||months>60) throw new Error('Invalid premium inputs');
 return (Math.round((amount*r*months/12 + Number.EPSILON)*100)/100).toFixed(2);
}
export function canTransition(from:string,to:string):boolean {
 const transitions:Record<string,string[]>={SUBMITTED:['ASSESSING'],ASSESSING:['APPROVED','REJECTED'],REJECTED:['APPEALED'],APPROVED:['SETTLED'],APPEALED:['APPROVED','REJECTED']};
 return (transitions[from]||[]).includes(to);
}
