// node qa/analyze.cjs ffmpeg movie.mp4 output.csv
const {spawnSync}=require("node:child_process")
const [, ,ff,input,out,rate=''] = process.argv
const filter=(rate==='60to30'?"select='mod(n,2)',":"")+'scale=160:90,format=gray'
const r=spawnSync(ff,["-v","error","-i",input,"-vf",filter,"-fps_mode","passthrough","-f","rawvideo","-"],{maxBuffer:128*1024*1024})
if(r.status!==0) throw r.error||Error(String(r.stderr))
const pixels=160*90, a=r.stdout, stats=[]
for(let k=0;k<a.length;k+=pixels){
  let y=0,d=0,white=0
  for(let j=k;j<k+pixels;j++){y+=a[j];white+=Number(a[j]>235);if(k)d+=Math.abs(a[j]-a[j-pixels])}
  stats.push([k/pixels,y/pixels,d/pixels,white/pixels])
}
require("fs").writeFileSync(out,"frame,mean_luma,mean_abs_delta,bright_fraction\n"+stats.map(row=>row.join(",")).join("\n")+"\n")
console.log(input,stats.length,"frames. Identical to previous",stats.slice(1).filter(r=>!r[2]).length)
for(const i of [2,3]) console.log(i===2?"largest changes":"bright area",stats.slice().sort((a,b)=>b[i]-a[i]).slice(0,15).map(r=>r[0]+"="+r[i].toFixed(3)).join(" "))
