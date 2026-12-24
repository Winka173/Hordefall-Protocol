// What the ear would meter: node qa/ears.cjs file.wav ...
// length, peak, rms of the loudest 50 ms, ms until the peak, share of energy per band in dB.
const fs=require('fs'),path=require('path')
const BANDS=[[30,120],[120,300],[300,800],[800,2500],[2500,6000],[6000,11000],[11000,18000]]
console.log('name'.padEnd(18),'  sec  peak   L50  tPk ','  '+BANDS.map(b=>String(b[0]).padStart(6)).join(''))
for(const f of process.argv.slice(2)){
	const b=fs.readFileSync(f);let o=12,C,R,d;while(o<b.length){const id=b.toString('latin1',o,o+4),l=b.readUInt32LE(o+4);if(id=='fmt '){C=b.readUInt16LE(o+10);R=b.readUInt32LE(o+12)}if(id=='data'){d=b.subarray(o+8,o+8+l);break}o+=8+l+(l&1)}
	const n=d.length/2/C,v=new Float64Array(n);let pk=0,at=0
	for(let i=0;i<n;i++){let s=0;for(let c=0;c<C;c++)s+=d.readInt16LE((i*C+c)*2)/32768;v[i]=s/C;if(Math.abs(v[i])>pk){pk=Math.abs(v[i]);at=i}}
	const W=R*.05|0;let m=0;for(let i=0;i+W<=n||i==0;i+=W>>1){let s=0;for(let j=i;j<Math.min(n,i+W);j++)s+=v[j]*v[j];m=Math.max(m,s/W)}
	const db=x=>(10*Math.log10(x+1e-12)),row=BANDS.map(([lo,hi])=>{if(lo>R*.48)return '   -  ';hi=Math.min(hi,R*.48);const q=Math.sqrt(lo*hi)/(hi-lo),w=2*Math.PI*Math.sqrt(lo*hi)/R,a=Math.sin(w)/(2*q);let x1=0,x2=0,y1=0,y2=0,e=0;for(let i=0;i<Math.min(n,R*.5);i++){const y=(a*v[i]-a*x2+2*Math.cos(w)*y1-(1-a)*y2)/(1+a);x2=x1;x1=v[i];y2=y1;y1=y;e+=y*y}return db(e/Math.min(n,R*.5)).toFixed(0).padStart(6)})
	console.log(path.basename(f,'.wav').padEnd(18),(n/R).toFixed(2),(20*Math.log10(pk)).toFixed(1).padStart(6),db(m).toFixed(1).padStart(6),(at/R*1000).toFixed(0).padStart(4),' ',row.join(''))
}
