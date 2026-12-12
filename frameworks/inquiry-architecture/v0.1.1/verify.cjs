"use strict";
const api=require("./reference.cjs"),g=require("./graph.json");
function run(api,g){const tests=[];function check(name,f){if(!f())throw new Error(name);tests.push(name)}function rejects(f){try{f();return false}catch{return true}}
 const op=(op,...args)=>({op,args});
 check("graph counts and references",()=>api.validateGraph(g).nodes===121);
 check("duplicate ID rejected",()=>rejects(()=>api.validateGraph({...g,nodes:[...g.nodes,g.nodes[0]]})));
 check("literal quote",()=>api.quoteSpan("could be",0,8,"could be").match);
 check("modal deletion detected",()=>!api.quoteSpan("could be",0,8,"is").match);
 check("invalid span rejected",()=>rejects(()=>api.quoteSpan("x",-1,1,"x")));
 check("900 percent error fails",()=>{let r=api.compare(10,100,0.5);return r.relative===9&&!r.pass});
 check("exact result passes",()=>api.compare(10,10).pass);
 check("zero baseline relative undefined",()=>api.compare(0,1).relative===null);
 check("nonfinite rejected",()=>rejects(()=>api.compare(Infinity,0)));
 check("modus ponens",()=>api.truthTable(["P",op("implies","P","Q")],"Q").valid);
 check("affirming consequent countermodel",()=>{let r=api.truthTable(["Q",op("implies","P","Q")],"P");return !r.valid&&!r.countermodel.P&&r.countermodel.Q});
 check("excluded middle",()=>api.truthTable([],op("or","P",op("not","P"))).valid);
 check("invalid AST rejected",()=>rejects(()=>api.truthTable([],op("execute","P","Q"))));
 check("incomplete bridge",()=>!api.bridgeCheck({target:"test"}).complete);
 check("complete bridge record",()=>api.bridgeCheck(Object.fromEntries(["target","source_boundary","target_boundary","timescale","mapping","invariants","loss","rivals","differential_prediction","test","failure_condition"].map(k=>[k,"declared"]))).complete);
 let claims=[{id:"a",active:true,supports:[]},{id:"b",active:true,supports:[]},{id:"c",supports:[["a"],["b"]]},{id:"d",supports:[["a"]]},{id:"e",supports:[["c"]]}];
 check("alternative support survives",()=>{let r=api.impact(claims,["a"]);return r.find(x=>x.id==="c").status==="support_path_retained"&&r.find(x=>x.id==="e").status==="support_path_retained"});
 check("dependent support flagged",()=>api.impact(claims,["a"]).find(x=>x.id==="d").status==="review_required");
 check("cycle rejected",()=>rejects(()=>api.impact([{id:"a",supports:[["a"]]}],[])));
 check("unknown withdrawal rejected",()=>rejects(()=>api.impact(claims,["z"])));
 check("unrecognized claim routes to review",()=>api.route("consciousness").operator===null);
 return tests;
}
const passed=run(api,g);console.log(JSON.stringify({passed:passed.length,tests:passed},null,2));
