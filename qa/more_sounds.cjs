// Synthesis of the beast, gore and far-off samples. Plain node, nothing to install.
//   node qa/more_sounds.cjs [target folder] [name ...]
// Default target is game/sounds. New files then need one Godot --import.
// Each recipe owns its noise stream, so one sample can be made again alone.
const fs=require('fs'),path=require('path')
const RATE=22050,TAU=Math.PI*2
const target=process.argv[2]||path.join(__dirname,'../game/sounds'),only=process.argv.slice(3)
let seed=1
function n(){seed=seed+0x6D2B79F5|0;let t=Math.imul(seed^seed>>>15,1|seed);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/2147483648-1}
const {sin,cos,exp,abs,tanh,pow,max,min,sign,floor,sqrt}=Math
const smooth=(a,b,x)=>{x=min(1,max(0,(x-a)/(b-a)));return x*x*(3-2*x)}
const lerp=(a,b,x)=>a+(b-a)*x
// Straight lines through [x,y] points.
const curve=(p,x)=>{for(let i=1;i<p.length;i++)if(x<p[i][0])return lerp(p[i-1][1],p[i][1],max(0,(x-p[i-1][0])/(p[i][0]-p[i-1][0])));return p[p.length-1][1]}
const hit=(t,k,at=0,rise=.0009)=>t<at?0:smooth(0,rise,t-at)*exp(-(t-at)*k)
const low=()=>{let s=0;return(v,hz)=>s+=(v-s)*(1-exp(-TAU*min(hz,9000)/RATE))}
const high=()=>{const l=low();return(v,hz)=>v-l(v,hz)}
// State variable band pass, stays stable while the pitch moves.
const band=()=>{let a=0,b=0;return(v,hz,q)=>{const g=Math.tan(Math.PI*min(hz,9500)/RATE),k=1/q,d=1/(1+g*(g+k)),x=v-b,y=d*(a+g*x),z=b+g*y;a=2*y-a;b=2*z-b;return y*k}}
const osc=()=>{let p=0;return hz=>p=(p+hz/RATE)%1}
// Ringing body: a set of partials struck by the same blow.
const bell=(rows)=>(t,at=0)=>{if(t<at)return 0;let v=0;for(const [hz,k,a]of rows)v+=sin(TAU*hz*(t-at))*a*exp(-(t-at)*k);return v*smooth(0,.0012,t-at)}

const made=[]
// loud: rms of the loudest 50 ms in dB, the measure the older samples share.
function make(key,length,build,{loud=-8,peak=.9,loop=0,out=.02}={}){
	if(only.length&&!only.includes(key))return
	seed=1;for(const c of key)seed=Math.imul(seed^c.charCodeAt(0),16777619)
	const fn=build(),body=floor(length*RATE),over=floor(loop*RATE)
	// Loops start with filters that are already moving.
	const lead=loop?floor(.25*RATE):0
	let v=new Float64Array(body+over)
	for(let i=-lead;i<body+over;i++){const s=fn(i/RATE,i/RATE/length);if(i>=0)v[i]=s}
	// Rumble and offset below 28 Hz only move the cone.
	let a=0,b=0;const r=exp(-TAU*28/RATE);if(loop)a=v[0]
	for(let i=0;i<v.length;i++){const x=v[i];b=x-a+r*b;a=x;v[i]=b}
	if(loop){for(let i=0;i<over;i++){const x=i/over;v[i]=v[i]*sqrt(x)+v[body+i]*sqrt(1-x)}v=v.slice(0,body)}
	const W=floor(.05*RATE),level=()=>{let m=0;for(let i=0;i+W<=v.length||i==0;i+=W>>1){let s=0;for(let j=i;j<min(v.length,i+W);j++)s+=v[j]*v[j];m=max(m,s/W)}return sqrt(m)}
	const want=pow(10,loud/20)
	// Gain with a soft ceiling, twice, so sharp peaks give way before the body does.
	for(let k=0;k<3;k++){const g=want/max(1e-9,level());for(let i=0;i<v.length;i++){const x=v[i]*g/peak;v[i]=peak*(abs(x)<.6?x:sign(x)*(.6+.4*tanh((abs(x)-.6)/.4)))}}
	if(!loop){const f=floor(.0015*RATE),o=min(v.length,floor(out*RATE));for(let i=0;i<f;i++)v[i]*=i/f;for(let i=0;i<o;i++)v[v.length-1-i]*=pow(sin(Math.PI*.5*i/o),2)}
	const buf=Buffer.alloc(44+v.length*2)
	buf.write('RIFF',0);buf.writeUInt32LE(36+v.length*2,4);buf.write('WAVEfmt ',8);buf.writeUInt32LE(16,16);buf.writeUInt16LE(1,20);buf.writeUInt16LE(1,22);buf.writeUInt32LE(RATE,24);buf.writeUInt32LE(RATE*2,28);buf.writeUInt16LE(2,32);buf.writeUInt16LE(16,34);buf.write('data',36);buf.writeUInt32LE(v.length*2,40)
	for(let i=0;i<v.length;i++)buf.writeInt16LE(Math.round(max(-1,min(1,v[i]))*32000),44+i*2)
	fs.writeFileSync(path.join(target,key+'.wav'),buf);made.push(key)
}

// An animal's throat. Folds open and snap shut, every other beat weaker when the
// voice is rough, breath rides on the open phase, four resonances shape it.
// pitch, env, gape are functions of 0..1; f lists [hz, q, gain] at a closed mouth.
function throat({pitch,env,f,gape=()=>.5,rough=.2,air=.3,split=.3,growl=0,growl_hz=27,drive=1.6,bright=.35}){
	const p=osc(),g=osc(),w=low(),w2=low(),hiss=high(),tilt=low(),r=f.map(band)
	let beat=0,last=0
	return(t,x)=>{
		const shake=w(n(),14)*9+w2(n(),90)*1.4
		const hz=max(18,pitch(x,t)*(1+rough*shake*.32))
		const ph=p(hz);if(ph<last)beat^=1;last=ph
		const open=ph<.62?pow(sin(Math.PI*ph/.62),2)*(.4+ph):0,snap=ph>=.62&&ph<.7?-(1-(ph-.62)/.08)*.9:0
		let raw=(open+snap)*(beat?1-split:1)
		raw=tilt(raw,1400+5200*bright)
		raw+=hiss(n(),700)*air*(.22+open*.9)
		if(growl)raw*=1-growl*(.5+.5*cos(TAU*g(growl_hz*(1+shake*.12))))
		const o=gape(x);let v=raw*.12
		f.forEach(([c,q,a],i)=>{v+=r[i](raw,c*(1+(i<2?.55:.18)*(o-.5)),q)*a})
		return tanh(v*drive*2.2)*env(x,t)
	}
}
const arc=(up,down,k=1)=>x=>smooth(0,up,x)*pow(1-smooth(down,1,x),k)
const snap=(up,k)=>x=>smooth(0,up,x)*exp(-x*k)*(1-smooth(.8,1,x))

function beasts(){
	for(let i=0;i<2;i++)make('hound_growl'+i,[1.15,.95][i],()=>throat({pitch:x=>[74,86][i]*(1+.16*sin(Math.PI*x)),env:x=>arc(.12,.62)(x)*(.75+.25*sin(x*[19,27][i])),f:[[430,4,1.4],[1180,6,1.1],[2500,7,.7],[3600,8,.35]],gape:x=>.3+.3*x,rough:.5,air:.55,split:.55,growl:.7,growl_hz:[29,33][i]}),{loud:-8})
	// Bark: the jaw opens and shuts inside a tenth of a second, then a short tail of breath.
	for(let i=0;i<3;i++)make('hound_bark'+i,[.3,.34,.42][i],()=>{
		const two=i==2,one=k=>throat({pitch:x=>curve([[0,190],[.18,[430,375,460][k]],[.6,210],[1,140]],x),env:snap(.05,5.2),f:[[640,4,1.5],[1420,5,1.3],[2700,7,.8]],gape:x=>sin(Math.PI*min(1,x*2.1)),rough:.35,air:.6,split:.4,growl:.3,growl_hz:46,drive:2.2})
		const a=one(i),b=one(1),c=low()
		return(t,x)=>a(t,min(1,t/(two?.2:[.28,.32][i])))*(two&&t>.2?0:1)+(two&&t>.19?b(t,(t-.19)/.23)*1.05:0)+c(n(),500)*hit(t,45)*.8
	},{loud:-6.5})
	// Bite: teeth meet on wet meat, a snarl behind them.
	for(let i=0;i<2;i++)make('hound_bite'+i,.36,()=>{const a=band(),b=band(),c=high(),s=throat({pitch:x=>150-60*x,env:snap(.04,4),f:[[520,4,1.3],[1500,6,1]],rough:.5,air:.6,growl:.5,growl_hz:38}),teeth=bell([[1730+i*210,90,.7],[2620,110,.5],[3910,130,.3]]);return(t,x)=>teeth(t,.045)+teeth(t,.062)*.6+a(n(),420+600*exp(-t*22),2.4)*2.4*hit(t,17,.05,.004)+b(n(),1100-600*x,4)*1.6*hit(t,13,.1+.03*i,.012)+c(n(),2600)*.3*hit(t,40,.045)+s(t,x)*.45},{loud:-8})
	for(let i=0;i<2;i++)make('hound_pain'+i,[.42,.5][i],()=>{const a=throat({pitch:x=>curve([[0,520],[.1,[980,880][i]],[.45,[700,760][i]],[1,360]],x),env:x=>smooth(0,.05,x)*pow(1-x,1.2)*(i&&x>.42&&x<.54?.35:1),f:[[980,4,1.4],[1900,6,1],[3300,8,.6]],gape:x=>1-x,rough:.14,air:.28,split:.12,drive:1.5});return a},{loud:-8})
	for(let i=0;i<2;i++)make('mastiff_bark'+i,[.48,.56][i],()=>{const a=throat({pitch:x=>curve([[0,84],[.14,[172,150][i]],[.5,96],[1,62]],x),env:snap(.05,4.3),f:[[390,4,1.6],[900,5,1.2],[2050,7,.6]],gape:x=>sin(Math.PI*min(1,x*1.9)),rough:.4,air:.45,split:.5,growl:.4,growl_hz:31,drive:2.4}),c=low();return(t,x)=>a(t,x)+c(n(),240)*2.6*hit(t,17)},{loud:-5.5})
	// A swarm: many small throats, none of them on the same beat.
	for(let i=0;i<2;i++)make('rats'+i,[.95,.8][i],()=>{const calls=[];for(let k=0;k<17;k++)calls.push([.02+abs(n())*[.76,.62][i],.025+.055*abs(n()),2300+1900*abs(n()),n(),osc(),.4+.6*abs(n())]);const scratch=high(),gate=low(),b=band();return(t,x)=>{let v=0;for(const c of calls){const y=(t-c[0])/c[1];if(y<0||y>1)continue;const ph=c[4](c[2]*(1+.24*c[3]*(y-.5)+.1*sin(Math.PI*y))*(1+.03*sin(t*340)));v+=(sin(TAU*ph)+.35*sin(TAU*ph*2))*pow(sin(Math.PI*y),.7)*c[5]*.55}const claws=pow(max(0,gate(n(),60)*7),2);return v+b(n(),3100,2)*claws*.9*arc(.05,.7)(x)+scratch(n(),5000)*.05*arc(.1,.6)(x)}},{loud:-11})
	for(let i=0;i<2;i++)make('boar_squeal'+i,[1,.8][i],()=>throat({pitch:x=>curve([[0,240],[.12,[720,640][i]],[.45,[880,930][i]],[.72,610],[1,290]],x)*(1+.03*sin(x*70)),env:x=>arc(.06,.6)(x),f:[[820,4,1.4],[1650,5,1.4],[2900,7,.9],[4300,8,.4]],gape:x=>.4+.6*sin(Math.PI*x),rough:.42,air:.5,split:.45,growl:.45,growl_hz:62,drive:2.4}),{loud:-7})
	for(let i=0;i<2;i++)make('boar_grunt'+i,.62,()=>{const g=k=>throat({pitch:x=>[92,78][i]*(1-.3*x),env:snap(.12,4),f:[[310,4,1.6],[820,5,1.1],[1900,7,.5]],gape:x=>.6-.4*x,rough:.5,air:.7,split:.6,growl:.6,growl_hz:36}),a=g(),b=g();return t=>a(t,min(1,t/.27))+b(t,min(1,max(0,t-.3)/.3))*(t>.3?.8:0)},{loud:-8.5})
	// Roar: opens slowly, tears in the middle, sinks into the chest.
	for(let i=0;i<2;i++)make('bear_roar'+i,[1.75,1.5][i],()=>{const a=throat({pitch:x=>curve([[0,52],[.25,[104,92][i]],[.55,[96,108][i]],[1,44]],x),env:x=>arc(.14,.5,1.2)(x),f:[[330,3.5,1.8],[760,4.5,1.4],[1700,6,.8],[2900,7,.4]],gape:x=>.15+.85*sin(Math.PI*pow(x,.75)),rough:.55,air:.7,split:.6,growl:.55,growl_hz:[23,26][i],drive:2.8}),c=low(),o=osc();return(t,x)=>a(t,x)+sin(TAU*o(46+14*sin(Math.PI*x)))*.4*arc(.2,.5)(x)+c(n(),300)*.9*arc(.2,.4)(x)},{loud:-4.5})
	for(let i=0;i<2;i++)make('bear_huff'+i,[.7,.85][i],()=>{const a=throat({pitch:x=>[58,51][i]*(1+.2*sin(Math.PI*x)),env:arc(.1,.35,1.3),f:[[280,3.5,1.8],[690,5,1],[1500,6,.4]],rough:.5,air:1.2,split:.6,growl:.6,growl_hz:21}),b=band();return(t,x)=>a(t,x)+b(n(),620-240*x,1.6)*.7*arc(.05,.25,1.6)(x)},{loud:-8})
	// Centipede: plates and feet, quicker and quicker until the snap at one second.
	for(let i=0;i<2;i++)make('centi_click'+i,[1.08,.7][i],()=>{const a=bell([[1540,130,.8],[2870,170,.6],[4630,220,.4]]),b=bell([[1180,120,.8],[2390,160,.6],[5210,240,.3]]),h=high(),at=[];let t0=.01,g=[.105,.062][i];while(t0<[.98,.6][i]){at.push([t0+n()*.006,.35+.35*abs(n())+.3*t0]);t0+=g;g=max(.024,g*[.93,.985][i])}return(t,x)=>{let v=0,e=0;at.forEach((c,k)=>{if(t<c[0]||t>c[0]+.07)return;v+=(k%2?a:b)(t,c[0])*c[1];e+=hit(t,130,c[0])*c[1]});if(!i)v+=a(t,1)*1.5+b(t,1.008)*1.4;return v+h(n(),2300)*e*.8+h(n(),4200)*.03}},{loud:-10.5})
	for(let i=0;i<2;i++)make('spider_hiss'+i,[1.05,.8][i],()=>{const h=high(),b=band(),c=band(),o=osc();return(t,x)=>{const e=arc(.1,.45,1.4)(x),buzz=.62+.38*pow(abs(sin(Math.PI*o(lerp(58,34,x)+i*9))),.6);return(h(n(),3300)*.55+b(n(),4600-1500*x,2.2)*1.6+c(n(),1700+500*sin(x*8),4)*.8)*e*buzz}},{loud:-10.5})
	// Web: spinnerets draw thread for the windup, then the glob leaves at .88 s.
	make('spider_web',1.3,()=>{const b=band(),h=high(),c=band(),l=low(),tick=low();return t=>{const draw=smooth(0,.5,t)*(1-smooth(.84,.88,t)),pull=pow(max(0,tick(n(),44)*7),1.5);return b(n(),900+1700*smooth(0,.86,t),7)*2.2*draw*(.25+pull)+h(n(),4200)*.12*draw+c(n(),380+1500*exp(-max(0,t-.88)*16),2.6)*3.4*hit(t,15,.88,.004)+l(n(),500)*2*hit(t,28,.88)+h(n(),3000)*.4*hit(t,13,.9,.02)}},{loud:-9})
	// Maw: air rushes in for a second and a half, the throat closes over it.
	make('maw_inhale',2.05,()=>{const a=band(),b=band(),c=low(),d=band(),f=throat({pitch:x=>38+30*x,env:arc(.3,.7),f:[[240,4,1.6],[560,5,1]],rough:.6,air:.6,split:.6,growl:.5,growl_hz:17}),o=osc();return(t,x)=>{const e=pow(smooth(0,1.45,t),1.4)*(1-smooth(1.5,1.6,t)),fl=1+.22*sin(TAU*o(11+7*t));return a(n(),240+980*smooth(0,1.5,t),2.6)*3*e*fl+b(n(),1500+1500*smooth(0,1.5,t),3)*1.2*e+f(t,x)*.4*(1-smooth(1.45,1.6,t))+c(n(),150)*3.4*hit(t,12,1.66,.006)+sin(TAU*(95*(t-1.66)+7*(1-exp(-max(0,t-1.66)*26))))*1.5*hit(t,14,1.66,.004)+d(n(),760-430*smooth(1.66,1.95,t),5)*2.2*hit(t,11,1.7,.015)}},{loud:-7.5})
	for(let i=0;i<2;i++)make('maw_gulp'+i,[.75,.9][i],()=>{const a=band(),l=low(),b=band(),pops=[];for(let k=0;k<7;k++)pops.push([.1+k*[.075,.095][i]+n()*.02,470-44*k+50*n(),.5+.5*abs(n())]);return t=>{let v=a(n(),330+260*sin(t*21),4)*1.5*hit(t,6.5,0,.03)+l(n(),220)*2.4*hit(t,15,.02,.008);for(const p of pops)if(t>p[0])v+=sin(TAU*(p[1]*(t-p[0])+p[1]*1.5*pow(t-p[0],2)))*hit(t,38,p[0],.006)*p[2]*.8;return v+b(n(),1200,3)*.4*hit(t,16,.33,.02)}},{loud:-9})
	// Stag: a long bellow that breaks upward, coughs at the end.
	for(let i=0;i<2;i++)make('stag_bellow'+i,[1.7,1.35][i],()=>{const a=throat({pitch:x=>curve([[0,96],[.2,[148,170][i]],[.5,[236,205][i]],[.74,[212,232][i]],[1,104]],x)*(1+.012*sin(x*62)),env:x=>arc(.1,.7)(x)*(x>.76&&x<.8?.25:1),f:[[520,5,1.8],[1040,6,1.3],[2350,8,.6],[3300,8,.3]],gape:x=>.2+.7*sin(Math.PI*x),rough:.26,air:.42,split:.28,growl:.22,growl_hz:29,drive:2});return a},{loud:-6})
	for(let i=0;i<2;i++)make('bat_screech'+i,[.7,.55][i],()=>{const a=throat({pitch:x=>curve([[0,1250],[.1,[2350,2050][i]],[.5,[1800,2300][i]],[1,980]],x)*(1+.05*sin(x*95)),env:x=>smooth(0,.04,x)*pow(1-x,1.1),f:[[2300,3,1.5],[3900,5,1.2],[5600,6,.6]],gape:x=>.7-.4*x,rough:.2,air:.7,split:.35,growl:.5,growl_hz:71,drive:1.9});return a},{loud:-9})
	for(let i=0;i<2;i++)make('bat_wing'+i,[.62,.5][i],()=>{const l=low(),b=band(),h=high(),at=i?[.01,.24]:[.01,.21,.41];return t=>{let e=0,s=0;at.forEach((q,k)=>{e+=hit(t,19,q,.03)*(1-.18*k);s+=hit(t,55,q+.028)*(1-.2*k)});return l(n(),330)*3*e+b(n(),640,1.4)*1.1*e+h(n(),2400)*.34*s}},{loud:-11})
}

function gore(){
	// Tear: fibres give one after another, quicker towards the end.
	for(let i=0;i<2;i++)make('gore_tear'+i,[.46,.38][i],()=>{const b=band(),c=band(),h=high(),l=low(),at=[];let q=.01;while(q<[.3,.23][i]){at.push([q,.4+.6*abs(n())]);q+=lerp(.026,.007,q/.3)*(1+.5*n())}return(t,x)=>{let e=0;for(const a of at)if(t>a[0]&&t<a[0]+.06)e+=hit(t,105,a[0])*a[1];const v=n();return b(v,1500-1050*x,1.8)*2*e+h(v,2600)*.4*e+c(n(),520+380*sin(t*47),4)*1.7*smooth(.03,.16,t)*exp(-t*7)+l(n(),420)*1.6*hit(t,20,[.29,.22][i],.004)}},{loud:-9.5})
	for(let i=0;i<2;i++)make('gore_bone'+i,[.3,.26][i],()=>{const a=bell([[[610,520][i],55,1],[1380,75,.8],[2490,105,.55],[4020,150,.35]]),h=high(),l=low();return t=>{let v=a(t)+a(t,[.019,.033][i])*.7+a(t,[.052,.047][i])*.35;return v+h(n(),1700)*(hit(t,120)+.8*hit(t,140,[.019,.033][i])+.4*hit(t,120,.052))*1.1+l(n(),380)*1.6*hit(t,38)}},{loud:-9})
	// A limb lands: dull, soft, one small bounce.
	for(let i=0;i<2;i++)make('gore_limb'+i,[.36,.42][i],()=>{const l=low(),m=low(),b=band(),two=[.13,.17][i];return t=>sin(TAU*(62*t+1.7*(1-exp(-t*34))))*.62*hit(t,26)+l(n(),420)*1.9*hit(t,30)+m(n(),1900)*.7*hit(t,50)+b(n(),620,2.4)*2.2*hit(t,20,.012,.008)+(sin(TAU*88*t)*.4+l(0,360)*1.2)*hit(t,36,two,.003)},{loud:-10})
	for(let i=0;i<2;i++)make('squish'+i,[.32,.4][i],()=>{const b=band(),c=band(),h=high(),o=osc();return(t,x)=>{const e=hit(t,13,0,.014),w=.45+.55*abs(sin(Math.PI*o(lerp([34,26][i],14,x))));return b(n(),lerp([880,700][i],300,smooth(0,.8,x)),4.5)*2.6*e*w+c(n(),1700+700*sin(t*60),5)*.9*e*w+h(n(),3000)*.14*hit(t,24,.02,.01)}},{loud:-11})
	const body=(t,l)=>sin(TAU*(47*t+2.4*(1-exp(-t*24))))*hit(t,15)+l(n(),330)*1.9*hit(t,20)
	make('fall_metal',1.1,()=>{const l=low(),h=high(),a=bell([[174,5.5,.55],[291,6.5,.5],[437,8,.4],[718,10,.28],[1163,14,.2],[1874,22,.12]]),b=bell([[203,9,.4],[522,13,.3],[905,18,.2]]);return t=>body(t,l)+a(t)*(1+.12*sin(t*51))+b(t,.17)*.6+h(n(),1900)*.25*(hit(t,60)+.5*hit(t,60,.17))},{loud:-8})
	make('fall_wood',.62,()=>{const l=low(),b=band(),c=band(),d=band();return t=>{const v=n()*(hit(t,60)+.55*hit(t,65,.14)+.3*hit(t,70,.21));return body(t,l)*.45+b(v,178,5)*2.6+c(v,391,6)*4.4+d(v,840,7)*3.4+v*.16}},{loud:-8})
	make('fall_water',1.15,()=>{const l=low(),b=band(),h=high(),drops=[];for(let k=0;k<13;k++)drops.push([.16+abs(n())*.75,520+900*abs(n()),.3+.5*abs(n())]);return t=>{let v=sin(TAU*(70*t+2*(1-exp(-t*20))))*.9*hit(t,16)+l(n(),900)*1.6*hit(t,13,0,.006)+b(n(),900+700*exp(-t*6),1.3)*1.5*hit(t,5.5,.03,.05)+h(n(),2700)*.4*hit(t,5,.05,.07);for(const d of drops)if(t>d[0])v+=sin(TAU*(d[1]*(t-d[0])+d[1]*5*pow(t-d[0],2)))*hit(t,52,d[0],.003)*d[2]*(1.1-t);return v}},{loud:-9})
}

// Distance: the air takes the top, two or three returns come late from the hills.
function away(fn,cut,taps=[[.23,.4],[.51,.24],[.87,.13]]){const a=low(),b=low(),mem=new Float64Array(RATE*2),duller=low();let i=0;return(t,x)=>{const v=fn(t,x);mem[i%mem.length]=v;let s=0;for(const[d,g]of taps){const j=i-floor(d*RATE);if(j>=0)s+=mem[j%mem.length]*g}i++;return a(b(v+duller(s,cut*.55),cut),cut*1.6)}}
const FAR={loud:-11,peak:.6,out:.25}

function world(){
	// Four of them, each enters on its own note and lets go at its own time.
	make('far_pack',4.6,()=>{const dogs=[[0,2.5,392],[.55,2.4,523],[1.05,2.5,466],[1.75,1.9,330]].map(([at,len,hz],k)=>[at,len,throat({pitch:x=>hz*curve([[0,.62],[.16,1],[.6,1.03+.02*k],[.85,.94],[1,.7]],x)*(1+.008*sin(x*len*34)),env:arc(.2,.65,1.3),f:[[hz*1.05,2.5,1.8],[1150,5,.5]],rough:.05,air:.14,split:.06,drive:1,bright:.1}),1-.13*k]);return away(t=>{let v=0;for(const[at,len,f,g]of dogs)if(t>at&&t<at+len)v+=f(t,(t-at)/len)*g;return v},1300)},{...FAR,loud:-10})
	make('amb_generator',4,()=>{const o=osc(),l=low(),m=band(),h=high(),r=band(),w=low();let v0=0;return t=>{const lope=1+.012*sin(TAU*t*.75),ph=o(27*lope),fire=pow(max(0,1-ph*2.6),2)*(1+.18*sin(TAU*t*3.375));v0=l(fire,420)*2.6;return v0*.6+m(fire+n()*.05,236,3)*2.6+r(fire+n()*.3,610,2.5)*1.5*(.4+.8*fire)+h(n(),2200)*.09*(.4+fire)+sin(TAU*108*t)*.07+w(n(),200)*.35}},{loud:-14,peak:.55,loop:.5})
	for(let i=0;i<2;i++)make('sign_creak'+i,[1.5,1.8][i],()=>{const o=osc(),a=band(),b=band(),c=band(),w=low(),k=bell([[430,16,.4],[1010,24,.3],[1720,34,.2]]);return away((t,x)=>{const swing=sin(Math.PI*min(1,t/.62)),back=t>.8?sin(Math.PI*min(1,(t-.8)/[.5,.8][i])):0,e=pow(max(0,swing),1.5)*(t<.62?1:0)+pow(max(0,back),1.5)*.7,f=[310,250][i]*(1+.5*e)*(t>.8?.86:1)*(1+w(n(),30)*1.5),p=o(f),saw=(p*2-1)*(p<.5?1:.4);return(a(saw,f*3.1,7)*2.2+b(saw,1480,8)*1.6+c(saw,2600,9)*.8)*e+k(t,[.63,.7][i])*.5},3400,[[.11,.16]])},{loud:-12,peak:.7,out:.15})
	make('amb_wires',8,()=>{const r=[196,293.7,392.6,587].map(()=>band()),l=low(),b=band();return t=>{const u=TAU*t/8,gust=.5+.3*sin(u)+.2*sin(3*u+1.3),v=n();let s=0;[196,293.7,392.6,587].forEach((hz,k)=>{s+=r[k](v,hz*(1+.012*sin(u*(k+1)+k)),60)*[7,6,5,3][k]*pow(max(0,.5+.5*sin(u*[1,2,3,2][k]+k*1.9)),1.5)});return s*(.4+.8*gust)+b(l(n(),900),300+160*gust,1.5)*1.3*gust}},{loud:-13,peak:.6,loop:1})
	// Rain on tin: every drop strikes the sheet, the sheet answers low.
	make('amb_tin',5,()=>{const a=band(),b=band(),c=band(),h=high(),l=low();return t=>{let d=0;if(abs(n())<.013)d=n()*7;if(abs(n())<.0012)d+=n()*22;return a(d,1240,9)*2.6+b(d,2310,11)*2+c(d,560,7)*2.2+h(d,3000)*.12+h(n(),2400)*.055+l(n(),420)*.35}},{loud:-14,peak:.6,loop:.5})
	for(let i=0;i<2;i++)make('shutter'+i,[1.1,1.35][i],()=>{const a=band(),b=band(),c=band(),h=high(),at=i?[.02,.42,.61,.98]:[.02,.31,.74];return away(t=>{let e=0;at.forEach((q,k)=>{e+=hit(t,70,q)*[1,.5,.72,.35][k]+hit(t,90,q+.031)*.3});const v=n()*e;return a(v,170,5)*4+b(v,455,8)*2.6+c(v,1230,15)*1.6+h(v,2400)*.3},2900,[[.16,.22],[.33,.1]])},{loud:-10,peak:.7,out:.15})
	const tone=(v,k)=>sin(TAU*v)+k*sin(TAU*v*2)
	// Town: a music box that has nearly run down.
	make('far_box',4.4,()=>{const notes=[[0,880],[.42,1046.5],[.86,987.8],[1.34,659.3],[1.98,880],[2.78,830.6]];return away(t=>{let v=0;for(const[at,hz]of notes)if(t>at)v+=(sin(TAU*hz*.992*(t-at))+.4*sin(TAU*hz*3.01*(t-at))*exp(-(t-at)*9)+.3*sin(TAU*hz*1.007*(t-at)))*hit(t,3.4,at,.002);return v},2600)},{...FAR,loud:-13})
	// Industry: a press nobody switched off, three slow strokes.
	make('far_press',4.2,()=>{const l=low(),b=band(),h=band(),c=bell([[88,6,.6],[176,8,.6],[291,10,.55],[467,13,.45],[742,18,.3]]);return away(t=>{let v=0;for(const q of[.35,1.65,2.95]){v+=c(t,q)*1.3+l(n(),260)*2*hit(t,10,q,.004);v+=h(n(),1500,2)*.7*smooth(q-.35,q-.06,t)*(t<q-.04?1:0)}return v+b(n(),110,4)*.12},1500)},FAR)
	// Medical: a monitor that finds a beat, then loses it.
	make('far_monitor',4.6,()=>away(t=>{let v=0;for(const q of[0,.72,1.44,2.3])if(t>q&&t<q+.12)v+=tone(988*(t-q),.2)*sin(Math.PI*(t-q)/.12);if(t>3)v+=tone(988*(t-3),.2)*smooth(3,3.03,t)*(1-smooth(4,4.5,t))*.7;return v},1900,[[.09,.3],[.19,.2],[.34,.1]]),{...FAR,loud:-14})
	// Military: a loudspeaker still reads its orders. No word survives the distance.
	make('far_tannoy',4.4,()=>{const f=throat({pitch:(x,t)=>118*(1+.12*sin(t*5.1)+.08*sin(t*11.3)),env:(x,t)=>{const s=[.1,.34,.52,.9,1.08,1.3,1.85,2.05,2.3,2.52,3.05,3.28];let e=0;for(const q of s)e=max(e,sin(Math.PI*min(1,max(0,(t-q)/.2))));return e},f:[[560,5,1.6],[1350,6,1.6],[2500,8,.8]],gape:x=>.5+.5*sin(x*61)*cos(x*23),rough:.06,air:.2,split:.1,drive:2.6}),b=band();return away((t,x)=>b(tanh(f(t,x)*2),1050,1.3)*2+(t<.07?tone(740*t,.3)*.5:0),1700,[[.17,.5],[.36,.34],[.66,.2]])},{...FAR,loud:-12})
	// Flood: the plates of a drowned hull shift.
	make('far_hull',4.2,()=>{const o=osc(),a=band(),b=band(),c=band(),w=low(),l=low();return away((t,x)=>{const e=arc(.25,.55,1.3)(x),f=curve([[0,41],[.3,58],[.55,49],[.8,66],[1,38]],x)*(1+w(n(),9)*3),p=o(f),s=(p*2-1);return(a(s,185+60*sin(x*5),9)*2.6+b(s,410+130*sin(x*7+1),12)*1.8+c(s,790-200*x,14)*.8)*e+l(n(),160)*1.4*hit(t,4,2.9,.03)},1100)},FAR)
	// Wild: something heavy steps on a branch, waits, steps again.
	make('far_branch',2.6,()=>{const a=bell([[340,38,1],[830,60,.7],[1560,90,.4]]),h=high(),l=low();return away(t=>{let v=a(t,.04)+a(t,.07)*.6+a(t,1.32)*.45+h(n(),1200)*(hit(t,60,.04)+.6*hit(t,70,.07)+.4*hit(t,60,1.32))*1.2;for(const q of[.42,1.0,1.62])v+=l(n(),130)*2.2*hit(t,14,q,.015);return v},1700)},{...FAR,loud:-12})
	// Containment: fists on the inside of a steel door.
	make('far_door',3.2,()=>{const c=bell([[112,8,.7],[231,10,.75],[389,13,.65],[683,18,.4]]),l=low();return away(t=>{let v=0;for(const[q,g]of[[.05,.8],[.33,.9],[.58,1],[1.5,.55],[1.72,1.1]])v+=c(t,q)*g+l(n(),300)*1.4*g*hit(t,32,q);return v},1500)},FAR)
	// Mesa: stones start down a slope that was quiet.
	make('far_stones',3.4,()=>{const b=band(),c=band(),l=low(),at=[];for(let k=0;k<34;k++)at.push([.05+2.5*pow(abs(n()),.8),.25+.75*abs(n()),600+900*abs(n())]);return away(t=>{let e=0,f=900;for(const a of at)if(t>a[0]&&t<a[0]+.09){e+=hit(t,70,a[0])*a[1];f=a[2]}const v=n()*e*arc(.05,.45)(t/3.4);return b(v,f,4)*3+c(v,320,3)*2.4+l(n(),180)*.6*arc(.2,.4)(t/3.4)},2000)},{...FAR,loud:-13})
	// Coast: a bell buoy in a swell.
	make('far_buoy',4.8,()=>{const c=bell([[466,1.5,.8],[938,2.4,.5],[1262,3.4,.4],[1879,5,.2]]);return away(t=>c(t,.02)+c(t,.86)*.55+c(t,2.35)*.85,1800)},{...FAR,loud:-13})
	// Hills: knocking on timber. Two, a pause, and two again from elsewhere.
	make('far_knocks',3.4,()=>{const a=bell([[205,26,1],[498,38,.6],[1130,60,.3]]),b=bell([[158,24,1],[391,36,.6],[870,60,.3]]);return away(t=>a(t,.03)+a(t,.4)*.9+b(t,1.75)*.55+b(t,2.12)*.5,1500,[[.31,.4],[.62,.22],[1.02,.1]])},FAR)
	// Any place by night: many throats at once, too far to count.
	make('far_moan',4.4,()=>{const v=[[0,3.4,88],[.35,3.6,104],[.7,3.2,79],[1.1,3,131]].map(([at,len,hz],k)=>[at,len,throat({pitch:x=>hz*curve([[0,.9],[.3,1.1],[.7,1],[1,.78]],x),env:arc(.35,.55,1.2),f:[[430+40*k,4,1.6],[840+70*k,6,1]],gape:x=>.3+.4*sin(Math.PI*x),rough:.18,air:.35,split:.2,drive:1.2})]);return away(t=>{let s=0;for(const[at,len,f]of v)if(t>at&&t<at+len)s+=f(t,(t-at)/len);return s},800)},{...FAR,loud:-12})
	// Stings. drift.wav keeps a drone near D, so both stay on that chord.
	const string=(hz,cut)=>{const a=osc(),b=osc(),c=osc(),l=low();return()=>l((a(hz)*2-1)+(b(hz*1.004)*2-1)*.8+(c(hz*.5)*2-1)*.5,cut)}
	make('sting_find',2.3,()=>{const s=[146.8,220,293.7].map(h=>string(h,900)),notes=[[.0,587.3],[.09,880],[.18,1174.7],[.32,1480],[.32,1760]];return t=>{let v=0;for(const f of s)v+=f()*.16;v*=smooth(0,.3,t)*exp(-max(0,t-.4)*1.9);for(const[q,hz]of notes)if(t>q)v+=(sin(TAU*hz*(t-q))+.3*sin(TAU*hz*2*(t-q))+.14*sin(TAU*hz*3.01*(t-q))*exp(-(t-q)*8))*hit(t,2.9,q,.003)*.42;return v}},{loud:-10,peak:.8,out:.3})
	make('sting_alpha',3.4,()=>{const s=[73.4,77.8,110,155.6].map((h,k)=>string(h,[1500,1700,1900,2400][k])),l=low(),b=band(),c=bell([[73.4,1.6,.5],[220,2.6,.5],[311,3.6,.45],[587,5.5,.3]]);return t=>{let v=0;s.forEach((f,k)=>v+=f()*[.34,.22,.24,.2][k]);v*=1.7*(smooth(.0,.75,t)*.75+.5*hit(t,2.2,.8,.01))*(1-smooth(1.7,3.3,t))*(1+.18*sin(TAU*6.2*t)*smooth(.2,.8,t));for(const[q,g]of[[0,.75],[.8,1.25]])v+=(c(t,q)+sin(TAU*(38*(t-q)+1.9*(1-exp(-max(0,t-q)*18))))*.8*hit(t,3.6,q,.003)+l(n(),700)*1.5*hit(t,11,q))*g;return tanh((v+b(n(),900+2600*smooth(0,.8,t),2)*.7*smooth(.1,.78,t)*(t<.8?1:0))*1.2)}},{loud:-6,peak:.88,out:.4})
}
beasts();gore();world()
console.log(made.length+' samples in '+target)
