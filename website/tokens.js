'use strict';
// Raw counts are retained for ranking. Each price is per million tokens.
// The site builder checks that every request is in this price tier.
const tokenKinds=[
 ['ordinary','Fresh input',8],['read','Cache reads',.40],
 ['write','Cache writes',10],['output','Output',40]
];
const millions=n=>n>0&&n<1000?'<0.001M':(n/1e6).toFixed(n>0&&n<100000?3:2)+'M';
function usageOf(items,divisor=1){
 const usage={};
 for(const field of ['tokens','estimated_usd','ordinary','read','write','output','reasoning']){
   usage[field]=items.reduce((sum,item)=>sum+(field in item?item[field]:item.usage[field]),0)/divisor;
 }
 return usage;
}
function tokenHint(row,div=1){
 const u=row.usage, incoming=row.tokens-u.output;
 return millions(incoming/div)+' input (including '+millions(u.read/div)+' cache reads and '+millions(u.write/div)+' cache writes) + '+millions(u.output/div)+' output';
}
function tokenBreakdown(items,div=1,basis=''){
 const u=usageOf(items,div),pct=value=>(100*value).toFixed(1)+'%';
 const money=n=>n>0&&n<.005?'&lt;$0.01':usd(n);
 const categories=tokenKinds.map(([id,label,rate])=>({id,label,n:u[id],cost:u[id]*rate/1e6}));
 const input=u.tokens-u.output;
 const column=(label,field,total,numText)=>'<div class="usageBar">'+
   '<div class="usageTop"><span>'+label+'</span><b>'+numText+'</b></div>'+
   '<div class="usageStripe" aria-hidden="true">'+categories.map(c=>'<i class="kind-'+c.id+'" style="width:'+100*c[field]/total+'%"></i>').join('')+'</div></div>';
 const byPart=categories.map(c=>'<tr><th scope="row"><i class="kind-'+c.id+'"></i>'+c.label+'</th><td>'+esc(millions(c.n))+'</td><td>'+money(c.cost)+'</td></tr>').join('');
 return '<div class="usageBody">'+(basis?'<div class="usageBasis">'+esc(basis)+'</div>':'')+
   column('Input + output','n',u.tokens,esc(millions(u.tokens)))+
   column('Estimated cost','cost',u.estimated_usd,usd(u.estimated_usd))+
   '<table class="usageTable"><thead><tr><th>Type</th><th>Tokens</th><th>AI cost</th></tr></thead><tbody>'+byPart+'</tbody></table>'+
   '<p class="usageWhy">Cache reads account for <b>'+pct(u.read/u.tokens)+'</b> of tokens and <b>'+pct(u.read*.4/1e6/u.estimated_usd)+'</b> of estimated cost.</p>'+
   '<p class="usageNote">Input ('+esc(millions(input))+') includes fresh input, cache reads and cache writes. Each reuse of cached input counts again. Output includes '+esc(millions(u.reasoning))+' reasoning tokens, counted once.</p>'+
   '</div>';
}
function showUsage(title,items,div,basis){
 modal(title,tokenBreakdown(items,div,basis),'usageDialog');
}
