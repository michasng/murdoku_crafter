const fs=require('fs');
global.sub=(p,a,b)=>{let s=fs.readFileSync(p,'utf8');if(!s.includes(a))throw new Error(p+': '+a);fs.writeFileSync(p,s.replace(a,()=>b));};
