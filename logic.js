// Pure trip and money logic. All amounts are integer paise.
(function(g){
const paise=x=>Number(x.amount_paise??x.amount??0);
const toPaise=r=>Math.round(Number(r)*100);
function validateTrip({name,origin,destination,start,end,budgetPaise=0}){
  if(![name,origin,destination,start,end].every(v=>String(v??'').trim()))return 'Please fill in trip name, origin, destination and dates.';
  if(end<start)return 'End date cannot be before the start date.';
  if(!Number.isSafeInteger(budgetPaise)||budgetPaise<0)return 'Budget must be zero or more.';
  return '';
}
function budget(limit,expenses){const spent=expenses.reduce((a,x)=>a+paise(x),0);return{spent,remaining:limit-spent,over:limit>0&&spent>limit}}
// One pass over splits, so cost is O(expenses + splits).
function balances(members,expenses,splits,cols={user:'user_id',amount:'share_paise'}){
  const paid={},share={},totals=new Map();
  for(const m of members)paid[m.user_id]=share[m.user_id]=0;
  for(const s of splits){const v=Number(s[cols.amount]);totals.set(s.expense_id,(totals.get(s.expense_id)||0)+v);share[s[cols.user]]=(share[s[cols.user]]||0)+v}
  let valid=true;
  for(const e of expenses){if(totals.get(e.id)!==paise(e))valid=false;paid[e.paid_by]=(paid[e.paid_by]||0)+paise(e)}
  const net={};for(const id of new Set([...Object.keys(paid),...Object.keys(share)]))net[id]=(paid[id]||0)-(share[id]||0);
  return{paid,share,net,valid};
}
// Fewest transfers: split people into as many zero-sum groups as possible (exact up to 15 people)
function settle(net){const p=Object.entries(net).filter(x=>x[1]),n=p.length;let order=p;if(n<=15){const sum=[0],dp=[0];for(let m=1;m<1<<n;m++){const low=31-Math.clz32(m&-m);sum[m]=sum[m&(m-1)]+p[low][1];let best=0;for(let i=0;i<n;i++)if(m>>i&1)best=Math.max(best,dp[m^1<<i]);dp[m]=best+(sum[m]?0:1)}order=[];for(let m=(1<<n)-1;m;){let i=0;while(!(m>>i&1)||dp[m^1<<i]!==dp[m]-(sum[m]?0:1))i++;order.push(p[i]);m^=1<<i}}
const out=[];let group=[],total=0;for(const x of order){group.push([...x]);total+=x[1];if(total)continue;const d=group.filter(g=>g[1]<0),c=group.filter(g=>g[1]>0);while(d.length&&c.length){const v=Math.min(-d[0][1],c[0][1]);out.push({from:d[0][0],to:c[0][0],amount:v});d[0][1]+=v;c[0][1]-=v;if(!d[0][1])d.shift();if(!c[0][1])c.shift()}group=[]}return out}
g.RoammLogic={paise,toPaise,validateTrip,budget,balances,settle};
})(globalThis);
