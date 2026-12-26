const assert=require('node:assert/strict');
const n=require('./workflow-agente-rag.json').nodes;
const check=new Function('$json','return '+n[23].parameters.conditions.conditions[0].leftValue.slice(3,-2));
const paso=(i,x)=>new Function('$json','$execution',n[i].parameters.jsCode)(x,{id:'21'})[0].json;
for(const [x,valid] of [[{output:' Respuesta '},true],[{},false],[{output:null},false],[{output:'  '},false],[{output:'null'},false],[{error:'timeout',output:'dato parcial'},false]]){
 assert.equal(check(x),valid);
 const result=paso(valid?24:25,x);
 assert.equal(valid?result.output==='Respuesta':result.output.includes('equipo'),true)
}
assert.equal(paso(12,{error:'falló'}).estado,'registro_no_confirmado');
assert.equal(paso(12,{id_consulta:'MFD-21',revision:'pendiente'}).estado,'registrada');
console.log('8 casos locales correctos');
