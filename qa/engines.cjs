const fs=require('fs')
for(const name of ['motor','flyby']){
const fly=name==='flyby', n=44100*(fly?4:2), buf=Buffer.alloc(n*2+44)
buf.write('RIFF');buf.writeUInt32LE(buf.length-8,4);buf.write('WAVEfmt ',8);buf.writeUInt32LE(16,16)
buf.writeUInt16LE(1,20);buf.writeUInt16LE(1,22);buf.writeUInt32LE(44100,24);buf.writeUInt32LE(88200,28);buf.writeUInt16LE(2,32);buf.writeUInt16LE(16,34)
buf.write('data',36);buf.writeUInt32LE(n*2,40)
let phase=0,noise=0,seed=392
for(let i=0;i<n;i++){
const t=i/44100, distance=t-1.28
seed=seed*16807%2147483647
noise+=.14*(seed/1073741824-1-noise)
phase+=Math.PI*2/44100*(fly?68-16*Math.tanh(distance*5):37+.7*Math.cos(t*Math.PI*4))
const amp=fly?Math.min(1,t*4,(4-t)*2)/(1+distance*distance*2.1):1
let v=Math.sin(phase)*.35+Math.sin(phase*2+.29)*.32+Math.sin(phase*4)*.15+Math.sin(phase*7)*.09+noise*(fly?1.5:.6)
if(fly)v+=.21*Math.sin(phase*3.018)+.08*Math.sin(phase*13)
buf.writeInt16LE(Math.round(amp*28200*Math.tanh(v)),44+i*2)
}
fs.writeFileSync('game/sounds/'+name+'.wav',buf)
}