import fs from 'node:fs';
import path from 'node:path';
import {pathToFileURL} from 'node:url';
const [library,file,dir]=process.argv.slice(2);
const {Model,hex,add,mul,cross,unit,sub,ball}=await import(pathToFileURL(path.resolve(library)));
const base=path.resolve(dir);
fs.mkdirSync(path.join(base,'assets'),{recursive:true});
for (const {name,parts,scale=1} of JSON.parse(fs.readFileSync(file,'utf8'))){
 if(!/^[a-z0-9_-]+$/.test(name)||!(scale>0))throw Error(name);
 const model=new Model(name),m=model.stuff('paint',{rough:.68});
 const xyz=([x,y,z])=>[-x*scale,y*scale,-z*scale];
 for(const [kind,a,b,c,d,e=c] of parts){
 const color=kind==='rod'?d:c;
 if(!/^[0-9a-f]{6}$/i.test(color))throw Error(name+color);
 const col=hex(parseInt(color,16));
 const quad=(v,w,x,y)=>m.quad(...[v,w,x,y].map(xyz),col);
 const tri=(v,w,x)=>m.tri(...[v,w,x].map(xyz),col);
 if(kind==='box'){
 const v=Array.from({length:8},(_,i)=>a.map((x,j)=>x+(i&(1<<j)?1:-1)*b[j]/2));
 for(const f of ['0231','4576','0154','2673','0462','1375'])quad(...[...f].map(i=>v[i]));
 }else if(kind==='ball'){
 const point=(i,j)=>{const f=i*Math.PI/6,g=(j-4)*Math.PI/8;return add(a,[b[0]*Math.cos(f)*Math.cos(g),b[1]*Math.sin(g),b[2]*Math.sin(f)*Math.cos(g)])};
 for(let i=0;i<12;i++)for(let j=0;j<8;j++){
 const l=point(i,j),r=point(i+1,j),h=point(i,j+1),k=point(i+1,j+1);
 if(j>0)tri(l,h,r);if(j<7)tri(h,k,r)
 }
 }else if(kind==='rod'){
 if(a.every((x,j)=>x===b[j]))throw Error('zero length rod');
 const axis=unit(sub(b,a)),u=unit(cross(axis,Math.abs(axis[2])>.9?[0,1,0]:[0,0,1])),v=cross(axis,u);
 const edge=(o,j,r)=>add(o,add(mul(u,r*Math.cos(j*Math.PI/6)),mul(v,r*Math.sin(j*Math.PI/6))));
 for(let j=0;j<12;j++){
 const A=edge(a,j,c),B=edge(a,j+1,c),C=edge(b,j+1,e),D=edge(b,j,e);
 if(e>0){quad(A,B,C,D);tri(b,D,C)}else tri(A,B,b);
 tri(a,B,A)
 }
 }else throw Error(kind);
 }
 model.save(base);
}
