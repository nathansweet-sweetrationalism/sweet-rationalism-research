"use strict";
// Bounded reference operators; no eval of supplied claim strings, no network, no implicit authorization.
function requireThat(ok,msg){if(!ok)throw new Error(msg)}
function validateGraph(g){
 const all=[...g.nodes,...g.supplemental], ids=new Set(all.map(n=>n.id));
 requireThat(ids.size===all.length,"Duplicate IDs");
 requireThat(g.nodes.length===121,"Taxonomy count");
 requireThat([1,3,9,27,81].every((n,i)=>g.nodes.filter(x=>x.level===i).length===n),"Level counts");
 for(const n of all){requireThat(typeof n.definition==="string"&&n.definition.length>0,"Definition missing");for(const s of n.source_refs)requireThat(g.sources[s],"Source missing");if(n.parent){const p=g.nodes.find(x=>x.id===n.parent);requireThat(p&&p.level===n.level-1,"Invalid parent")}}
 for(const e of g.edges)requireThat(ids.has(e.from)&&ids.has(e.to)&&e.entails===false,"Unresolved or overclaimed relation");
 return {nodes:g.nodes.length,supplemental:g.supplemental.length,edges:g.edges.length};
}
function quoteSpan(source,start,end,quote){
 requireThat(typeof source==="string"&&typeof quote==="string"&&Number.isSafeInteger(start)&&Number.isSafeInteger(end)&&start>=0&&end>=start&&end<=source.length,"Invalid UTF-16 span");
 return {match:source.slice(start,end)===quote,actual:source.slice(start,end),scope:"Literal substring only; attribution, context and source identity remain separate."}
}
function compare(expected,observed,tolerance=0){
 requireThat([expected,observed,tolerance].every(Number.isFinite)&&tolerance>=0,"Invalid numeric input");
 const absolute=Math.abs(expected-observed);
 requireThat(Number.isFinite(absolute),"Numeric overflow");
 const relative=expected===0?null:absolute/Math.abs(expected);
 return {absolute,relative,pass:absolute<=tolerance,unit:"input units",scope:"Absolute tolerance; relative error undefined at zero."}
}
function truthTable(premises,conclusion){
 const vars=new Set();
 function inspect(a,depth=0){requireThat(depth<64,"Expression too deep");if(typeof a==="string"){requireThat(/^[A-Za-z][A-Za-z0-9_]*$/.test(a),"Invalid variable");vars.add(a);return}requireThat(a&&typeof a==="object"&&Array.isArray(a.args),"Invalid AST");requireThat(["not","and","or","implies","iff"].includes(a.op)&&a.args.length===(a.op==="not"?1:2),"Invalid operator or arity");a.args.forEach(v=>inspect(v,depth+1))}
 requireThat(Array.isArray(premises)&&premises.length<=64,"Invalid premises");[...premises,conclusion].forEach(x=>inspect(x));requireThat(vars.size<=12,"Variable bound");
 const v=[...vars].sort();
 function ev(a,m){if(typeof a==="string")return m[a];const x=ev(a.args[0],m);if(a.op==="not")return !x;const y=ev(a.args[1],m);return a.op==="and"?x&&y:a.op==="or"?x||y:a.op==="implies"?!x||y:x===y}
 for(let i=0;i<2**v.length;i++){const m=Object.fromEntries(v.map((k,j)=>[k,Boolean(i&(1<<j))]));if(premises.every(a=>ev(a,m))&&!ev(conclusion,m))return {valid:false,countermodel:m,scope:"Classical propositional entailment"}}
 return {valid:true,countermodel:null,scope:"Classical propositional entailment, not premise truth"};
}
function bridgeCheck(b){const fields=["target","source_boundary","target_boundary","timescale","mapping","invariants","loss","rivals","differential_prediction","test","failure_condition"];const missing=fields.filter(k=>typeof b?.[k]!=="string"||!b[k].trim());return {complete:missing.length===0,missing,scope:"Completeness check, not proof of bridge validity"}}
function impact(claims,withdrawn){
 // Each nonempty support set is a conjunction; sets are alternative warrants.
 // Root claims need explicit active:true. Unknown and cycles are rejected.
 requireThat(Array.isArray(claims)&&claims.length<=2000&&Array.isArray(withdrawn),"Invalid claims");
 const by=new Map(claims.map(c=>[c.id,c]));requireThat(by.size===claims.length,"Duplicate claim");
 for(const c of claims){requireThat(typeof c.id==="string"&&c.id.length>0,"Invalid claim ID");requireThat(Array.isArray(c.supports)&&c.supports.every(s=>Array.isArray(s)&&s.length&&s.every(id=>by.has(id))),"Invalid support set");if(!c.supports.length)requireThat(typeof c.active==="boolean","Root status required")}
 const invalid=new Set(withdrawn);for(const id of invalid)requireThat(by.has(id),"Unknown withdrawal");
 const visiting=new Set(),done=new Map();
 function status(id){if(done.has(id))return done.get(id);requireThat(!visiting.has(id),"Cyclic dependency");visiting.add(id);let c=by.get(id),ss=c.supports.map(s=>s.map(status).every(Boolean));let ok=!invalid.has(id)&&(c.supports.length?ss.some(Boolean):c.active);visiting.delete(id);done.set(id,ok);return ok}
 for(const c of claims)status(c.id);
 return claims.map(c=>({id:c.id,status:done.get(c.id)?"support_path_retained":"review_required"}));
}
function route(type){const table={formal:"truthTable",quotation:"quoteSpan",numeric:"compare",bridge:"bridgeCheck",correction:"impact"};return Object.hasOwn(table,type)?{operator:table[type],status:"candidate"}:{operator:null,status:"requires_domain_specific_evidence_or_human_review"}}
module.exports={validateGraph,quoteSpan,compare,truthTable,bridgeCheck,impact,route};
