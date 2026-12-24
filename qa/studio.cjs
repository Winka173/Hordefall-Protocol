// The loud half of the game's sound: guns, blasts, hits, metal, bodies.
//   node qa/studio.cjs [target folder] [name prefix ...]
// Plain node, nothing to install. 44.1 kHz, stereo where the ear gains from it.
// A shot is built the way it happens: the shock (a Friedlander wave), torn gas,
// the push in the chest, the mechanism, then what the surroundings throw back.
// New files need one Godot --import.
const fs=require('fs'),path=require('path')
const R=44100,TAU=Math.PI*2
const target=process.argv[2]||path.join(__dirname,'../game/sounds'),only=process.argv.slice(3)
const {sin,cos,exp,abs,tanh,pow,max,min,sign,floor,sqrt,PI}=Math
let seed=1
function u(){seed=seed+0x6D2B79F5|0;let t=Math.imul(seed^seed>>>15,1|seed);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}
const n=()=>u()*2-1,rr=(a,b)=>a+(b-a)*u(),lerp=(a,b,x)=>a+(b-a)*x
const smooth=(a,b,x)=>{x=min(1,max(0,(x-a)/(b-a)));return x*x*(3-2*x)}
const N=s=>floor(s*R),zeros=s=>new Float64Array(max(1,N(s)))
const tone=(len,fn)=>{const o=zeros(len);for(let i=0;i<o.length;i++)o[i]=fn(i/R,i/o.length);return o}

// ---- parts
function biquad(type,f,q=.707,gain=0){
	const w=TAU*min(f,R*.47)/R,c=cos(w),s=sin(w),a=s/(2*q),A=pow(10,gain/40)
	let b0,b1,b2,a0,a1,a2
	if(type=='lp'){b1=1-c;b0=b2=b1/2;a0=1+a;a1=-2*c;a2=1-a}
	else if(type=='hp'){b1=-(1+c);b0=b2=-b1/2;a0=1+a;a1=-2*c;a2=1-a}
	else if(type=='bp'){b0=a;b1=0;b2=-a;a0=1+a;a1=-2*c;a2=1-a}
	else if(type=='peak'){b0=1+a*A;b1=-2*c;b2=1-a*A;a0=1+a/A;a1=-2*c;a2=1-a/A}
	else{const k=2*sqrt(A)*a,h=type=='hs'?1:-1;b0=A*((A+1)+h*(A-1)*c+k);b1=-2*h*A*((A-1)+h*(A+1)*c);b2=A*((A+1)+h*(A-1)*c-k);a0=(A+1)-h*(A-1)*c+k;a1=2*h*((A-1)-h*(A+1)*c);a2=(A+1)-h*(A-1)*c-k}
	b0/=a0;b1/=a0;b2/=a0;a1/=a0;a2/=a0
	let x1=0,x2=0,y1=0,y2=0
	return x=>{const y=b0*x+b1*x1+b2*x2-a1*y1-a2*y2;x2=x1;x1=x;y2=y1;y1=y;return y}
}
const eq=(v,...rows)=>{for(const row of rows){const f=biquad(...row);for(let i=0;i<v.length;i++)v[i]=f(v[i])}return v}
// State variable filter for moving bands.
function sweep(mode){let a=0,b=0;return(v,hz,q)=>{const g=Math.tan(PI*min(hz,R*.45)/R),k=1/q,d=1/(1+g*(g+k)),x=v-b,y=d*(a+g*x),z=b+g*y;a=2*y-a;b=2*z-b;return mode=='lp'?z:mode=='bp'?y*k:v-k*y-z}}
const drive=(v,k,bias=0)=>{const o=tanh(k),c=tanh(k*bias);for(let i=0;i<v.length;i++)v[i]=(tanh(k*(v[i]+bias))-c)/o;return v}
const amp=(v,g)=>{for(let i=0;i<v.length;i++)v[i]*=g;return v}
const norm=(v,p=1)=>{let m=1e-9;for(const x of v)m=max(m,abs(x));return amp(v,p/m)}
const put=(o,v,at=0,g=1)=>{const s=N(at);for(let i=0;i<v.length&&i+s<o.length;i++)if(i+s>=0)o[i+s]+=v[i]*g;return o}
const shock=(T,k=1.1,rise=.00004)=>tone(T*7,t=>min(1,t/rise)*(1-t/T)*exp(-k*t/T))
const hiss=(len,fall,rise=.0004)=>tone(len,t=>n()*min(1,t/rise)*exp(-t/fall))
function drop(from,to,tau,fall,len,rise=.0012){let p=0;return tone(len,t=>{p+=(to+(from-to)*exp(-t/tau))/R;return sin(TAU*p)*min(1,t/rise)*exp(-t/fall)})}
// Struck solid: [hz, seconds to fade, level]
const modal=(rows,len)=>{const o=zeros(len);for(const [f,d,g]of rows){const p=u()*TAU*.1;for(let i=0;i<o.length;i++){const t=i/R;o[i]+=sin(TAU*f*t+p)*g*exp(-t/d)*min(1,t/.0003)}}return o}
const metalrows=(base,count,d,spread=1)=>Array.from({length:count},(_,i)=>[base*pow(i+1,.92+.25*u())*rr(.96,1.07),d*rr(.45,1.1)/pow(i+1,.35*spread),rr(.4,1)/pow(i+1,.45)])
// Many tiny events, dense at first: grit, glass, falling dirt, crackle.
function grains(len,count,shape,make){const o=zeros(len);for(let i=0;i<count;i++){const x=shape(u());put(o,make(x),x*len*.92,rr(.25,1)*(1-.6*x))}return o}

// What the place answers: a few slaps, then thinning noise that loses its top.
function space(v,{len=1.1,fall=.32,bright=5200,dark=420,early=[[.021,.5],[.037,.42],[.058,.33],[.083,.24]],late=.03,density=2600,level=1}={}){
	const out=[zeros(v.length/R+len),zeros(v.length/R+len)]
	for(let c=0;c<2;c++){
		for(const [at,g]of early){const s=eq(Float64Array.from(v),['lp',lerp(bright,dark,min(1,at/.15)),.6]);put(out[c],s,at*(c?1.13:.93)*rr(.97,1.03),g*level*(u()<.5?-1:1))}
		const parts=6
		for(let k=0;k<parts;k++){
			const a=late+(len-late)*pow(k/parts,1.5),b=late+(len-late)*pow((k+1)/parts,1.5),o=zeros((v.length)/R+b-a+.01),taps=floor((b-a)*density/(1+k*.6))
			for(let i=0;i<taps;i++){const t=(b-a)*(i+u())/taps,g=exp(-(a+t)/fall)*(u()<.5?-1:1)*.09*sqrt(1+k*.6),s=N(t);for(let j=0;j<v.length;j++)o[s+j]+=v[j]*g}
			put(out[c],eq(o,['lp',bright*pow(dark/bright,k/(parts-1)),.6]),a,level)
		}
	}
	return out
}

// ---- writing
const made=[]
const loudest=(ch)=>{const W=N(.05),L=ch[0].length;let m=0;for(let i=0;i==0||i+W<=L;i+=W>>1){let s=0;for(const v of ch)for(let j=i;j<min(L,i+W);j++)s+=v[j]*v[j];m=max(m,s/W/ch.length)}return sqrt(m)}
// loud: rms of the loudest 50 ms in dB. The ceiling rounds the peak, so the
// first millisecond keeps its edge and the body still comes up.
function save(key,ch,{loud=-9,peak=.96,fade=.03,loop=false,hard=.62,air=0}={}){
	if(!Array.isArray(ch))ch=[ch]
	const L=max(...ch.map(v=>v.length))
	// Presence: what a phone speaker has left of a low sound.
	if(air)ch=ch.map(v=>eq(v,['hs',1900,.7,air],['lp',17000,.6]))
	ch=ch.map(v=>{if(v.length<L){const o=new Float64Array(L);o.set(v);v=o}return loop?v:eq(v,['hp',26,.7])})
	const want=pow(10,loud/20)
	for(let k=0;k<4;k++){const g=want/max(1e-9,loudest(ch));for(const v of ch)for(let i=0;i<L;i++){const x=v[i]*g/peak,a=abs(x);v[i]=peak*(a<hard?x:sign(x)*(hard+(1-hard)*tanh((a-hard)/(1-hard))))}}
	let end=L
	if(!loop){
		// Cut silence, then fade.
		while(end>N(.05)&&ch.every(v=>abs(v[end-1])<.0011))end--
		const o=min(end,N(fade))
		for(const v of ch)for(let i=0;i<o;i++)v[end-1-i]*=pow(sin(PI*.5*i/o),2)
	}
	const C=ch.length,buf=Buffer.alloc(44+end*2*C)
	buf.write('RIFF',0);buf.writeUInt32LE(36+end*2*C,4);buf.write('WAVEfmt ',8);buf.writeUInt32LE(16,16);buf.writeUInt16LE(1,20);buf.writeUInt16LE(C,22);buf.writeUInt32LE(R,24);buf.writeUInt32LE(R*2*C,28);buf.writeUInt16LE(2*C,32);buf.writeUInt16LE(16,34);buf.write('data',36);buf.writeUInt32LE(end*2*C,40)
	for(let i=0;i<end;i++)for(let c=0;c<C;c++)buf.writeInt16LE(Math.round(max(-1,min(1,ch[c][i]))*32500),44+(i*C+c)*2)
	fs.writeFileSync(path.join(target,key+'.wav'),buf);made.push(key)
}
function job(key,build){
	if(only.length&&!only.some(k=>key.startsWith(k)))return
	seed=1;for(const c of key)seed=Math.imul(seed^c.charCodeAt(0),16777619)
	build()
}
const both=(v)=>[Float64Array.from(v),Float64Array.from(v)]
const widen=(ch,v,at,g,pan)=>{put(ch[0],v,at,g*sqrt(.5-pan*.5)*1.41);put(ch[1],v,at,g*sqrt(.5+pan*.5)*1.41);return ch}

// ---- guns
// T: length of the shock in ms. body: centre of the torn gas, its fade in ms.
// chest: from, to, fade ms, level. mech: when the bolt comes back in ms, pitch, level.
const GUNS={
	pistol:{T:1.5,crack:.9,body:[760,42,1.],chest:[190,74,62,.9],mech:[34,2700,.2],drive:2.6,len:.34,loud:-9.5},
	revolver:{T:3.1,crack:1.,body:[470,78,1.],chest:[150,52,120,1.2],mech:[0,1700,.12],drive:3.4,len:.5,loud:-8},
	smg:{T:1.1,crack:.8,body:[930,30,1.],chest:[200,88,42,.8],mech:[27,3300,.26],drive:2.4,len:.24,loud:-10},
	rifle:{T:1.7,crack:1.25,body:[640,52,1.],chest:[175,62,72,1.],mech:[38,2400,.2],drive:3.1,len:.36,loud:-9},
	heavy:{T:2.5,crack:1.,body:[430,64,1.],chest:[150,50,92,1.2],mech:[44,1500,.26],drive:3.6,len:.4,loud:-8.5},
	sniper:{T:3.6,crack:1.7,body:[360,120,1.],chest:[135,40,210,1.4],mech:[0,900,0.],drive:4.,len:.8,loud:-7.5},
	shotgun:{T:4.,crack:.7,body:[400,105,1.25],chest:[140,42,170,1.35],mech:[0,900,0.],drive:4.2,len:.62,loud:-7.5},
}
function gun(g,take){
	const j=()=>rr(.94,1.06),len=g.len,o=zeros(len)
	const [bf,bd,bl]=g.body
	put(o,norm(shock(g.T*.001*j(),1.05)),0,1.35)
	// The crack: the top of the shock, twice, a hair apart.
	put(o,eq(hiss(.03,.0035*j()),['hp',2600],['peak',5200,1.1,6]),.0002,g.crack*1.5)
	put(o,eq(hiss(.05,.0085*j()),['bp',3100*j(),.7]),.0011,g.crack*1.3)
	// Torn gas: noise in two bands that sinks while it fades.
	const lo=sweep('bp'),hi=sweep('bp'),low=sweep('lp')
	put(o,tone(min(len,bd*.007),t=>{const e=exp(-t/(bd*.001)),x=n();return(lo(x,bf*(.55+.75*exp(-t/.022)),.75)*1.7+hi(n(),bf*3.3*(.5+.5*exp(-t/.012)),.8)*.75)*e*min(1,t/.0005)}),.0004,bl*1.15)
	drive(o,g.drive,.08)
	// The push in the chest stays clean under the distortion, with a harmonic for small speakers.
	const [a,b,f,l]=g.chest,c=drop(a*j()*1.35,b*j(),.021,f*.001,len)
	for(let i=0;i<c.length;i++)c[i]=c[i]+.32*tanh(2.4*c[i])
	put(o,c,.0007,l*.56)
	const [at,mf,ml]=g.mech
	if(ml)for(const [d,k]of[[0,1],[.013*j(),.7]])put(o,eq(modal(metalrows(mf*k*j(),6,.012),.07),['hp',1200]),at*.001*j()+d,ml*.5)
	eq(o,['peak',240,.9,2.5],['lp',15500,.6])
	const dry=norm(o),room=space(dry.slice(0,N(.05)),{len:.22,fall:.07,bright:6500,dark:900,early:[[.0072,.34],[.0129,.27],[.0214,.2]],late:.02,density:3200,level:.55})
	const ch=both(dry);for(let c=0;c<2;c++)put(ch[c],room[c],0,.6)
	return ch.map(v=>v.slice(0,N(len)))
}
for(const key in GUNS)for(let i=0;i<3;i++)job('gun_'+key+i,()=>save('gun_'+key+i,gun(GUNS[key],i),{loud:GUNS[key].loud+2.6,air:6.5,hard:.5}))

const strange={
	launcher:()=>{const o=zeros(.55);put(o,norm(shock(.0055)),0,.8);put(o,drop(420*rr(.95,1.05),92,.026,.1,.4),0,1.);put(o,eq(hiss(.4,.06),['bp',310,2.4]),0,2.2);put(o,modal([[196,.09,.5],[402,.06,.35],[655,.05,.2],[1240,.02,.18]],.4),.001,.6);drive(o,2.2,.1);put(o,modal(metalrows(1900,5,.02),.1),.12,.14);return o},
	rocket:()=>{const o=zeros(1.),b=sweep('bp'),c=sweep('bp');put(o,norm(shock(.006)),0,1.2);put(o,drop(160,44,.03,.16,.6),0,1.1);put(o,tone(1.,t=>(b(n(),500+2600*smooth(0,.35,t)*exp(-t*1.3),.8)*2.+c(n(),260,.7)*2.)*smooth(0,.03,t)*exp(-t/.26)*(1+.35*sin(TAU*43*t+n()*.4))),.004,.95);return drive(o,3.,.08)},
	energy:()=>{const o=zeros(.34);let p=0,q=0;put(o,tone(.3,t=>{const f=230+2900*exp(-t/.028);p+=f/R;q+=f*1.503/R;return tanh(3*sin(TAU*p+2.6*sin(TAU*q)*exp(-t/.05)))*exp(-t/.062)*min(1,t/.0006)}),0,.9);put(o,norm(shock(.0012)),0,.7);put(o,eq(hiss(.2,.02),['hp',3800]),0,.7);put(o,drop(240,82,.02,.06,.2),0,.9);return drive(o,1.9)},
	rail:()=>{const o=zeros(.95);put(o,norm(shock(.0031)),0,1.5);put(o,eq(hiss(.1,.009),['hp',2400]),0,1.5);put(o,eq(hiss(.4,.09),['bp',420,.7]),0,2.2);drive(o,3.8,.08);put(o,drop(170,38,.03,.22,.8),0,1.15);let p=0;put(o,tone(.9,t=>{p+=(640+5400*exp(-t/.075))/R;return(sin(TAU*p)+.5*sin(TAU*p*2.76))*exp(-t/.17)*min(1,t/.002)}),.004,.3);put(o,grains(.7,38,x=>x*x,()=>eq(hiss(.012,.0016),['hp',3500])),.02,.45);return o},
	cryo:()=>{const o=zeros(.5),b=sweep('bp');put(o,tone(.45,t=>b(n(),5200*exp(-t*2.4)+900,.9)*exp(-t/.085)*min(1,t/.003)),0,1.9);put(o,modal([[2093,.09,.4],[3322,.07,.35],[4978,.05,.3],[7040,.03,.2]],.4),.002,.35);put(o,drop(210,96,.02,.05,.2),0,.7);put(o,grains(.4,16,x=>x,()=>modal([[rr(3800,8200),.014,1]],.06)),.03,.2);return o},
	sonic:()=>{const o=zeros(.8);let p=0;put(o,tone(.75,t=>{p+=(46+210*exp(-t/.05))/R;return tanh(2.6*sin(TAU*p)+.8*sin(TAU*p*3.01))*exp(-t/.15)*(.72+.28*cos(TAU*31*t))*min(1,t/.002)}),0,1.2);const b=sweep('bp');put(o,tone(.5,t=>b(n(),240+1700*exp(-t/.07),2.2)*exp(-t/.11)),0,1.8);put(o,norm(shock(.005)),0,.8);return drive(o,1.8)},
	air:()=>{const o=zeros(.3),b=sweep('bp');put(o,tone(.25,t=>b(n(),2100*exp(-t*5)+700,.8)*exp(-t/.034)*min(1,t/.0008)),0,2.);put(o,drop(310,120,.012,.03,.12),0,.9);put(o,modal(metalrows(1650,5,.012),.08),.001,.35);put(o,modal(metalrows(2300,4,.01),.06),.052,.16);return drive(o,1.5)},
	bow:()=>{const o=zeros(.5),L=floor(R/131),line=Float64Array.from({length:L},n);let k=0,a=0;put(o,tone(.45,t=>{const x=line[k],y=.5*(x+a)*.984;a=x;line[k]=y;k=(k+1)%L;return x*exp(-t/.09)}),0,.8);const b=sweep('bp');put(o,tone(.3,t=>b(n(),900+3000*smooth(0,.1,t),1.1)*smooth(0,.03,t)*exp(-t/.06)),.004,1.5);put(o,modal([[240,.03,.8],[620,.02,.5],[1490,.01,.4]],.12),0,.9);return o},
	saw:()=>{const o=zeros(.7);put(o,modal(metalrows(740,9,.14,.6),.65),0,.55);for(let i=0;i<o.length;i++)o[i]*=.6+.4*sin(TAU*86*i/R);put(o,norm(shock(.003)),0,.9);put(o,drop(190,70,.02,.07,.3),0,1.);const b=sweep('bp');put(o,tone(.6,t=>b(n(),3400,1.4)*exp(-t/.13)*(.5+.5*sin(TAU*86*t))),0,1.);return drive(o,2.)},
	bio:()=>{const o=zeros(.5);put(o,drop(260,70,.03,.07,.3),0,1.);put(o,grains(.42,22,x=>x*x,()=>{const f=rr(260,900);let p=0;return tone(.05,t=>{p+=f*(1+9*t)/R;return sin(TAU*p)*exp(-t/.014)*min(1,t/.002)})}),0,.8);const b=sweep('bp');put(o,tone(.4,t=>b(n(),700+900*exp(-t/.05),1.2)*exp(-t/.075)*(.6+.4*sin(TAU*37*t))),0,1.6);return drive(o,1.7)},
}
const STRANGE={launcher:-8.5,rocket:-7.5,energy:-10.5,rail:-7.5,cryo:-13,sonic:-8.5,air:-11,bow:-12,saw:-10.5,bio:-11}
for(const key in strange)for(let i=0;i<2;i++)job('gun_'+key+i,()=>{const v=eq(strange[key](),['lp',15500,.6]),r=space(v.slice(0,N(.09)),{len:.2,fall:.06,level:.4,density:2400}),ch=both(v);for(let c=0;c<2;c++)put(ch[c],r[c],0,.55);save('gun_'+key+i,ch,{loud:STRANGE[key]+1.8,air:["launcher","sonic","bio"].includes(key)?7:3,hard:.55})})

// The street, the walls. Played under a big shot, never under every round.
for(let i=0;i<3;i++)job('tail_out'+i,()=>{const v=zeros(.05);put(v,norm(shock(.004)),0,1);put(v,eq(hiss(.05,.012),['bp',600,.6]),0,1.4);save('tail_out'+i,space(v,{len:2.3,fall:.52,bright:3600,dark:240,early:[[.061,.5],[.118,.45],[.187,.4],[.291,.32],[.43,.2]],late:.05,density:900}).map(c=>eq(c,['hp',90],['peak',320,.8,3])),{loud:-15,fade:.4})})
for(let i=0;i<2;i++)job('tail_in'+i,()=>{const v=zeros(.03);put(v,norm(shock(.003)),0,1);put(v,eq(hiss(.03,.006),['bp',1100,.6]),0,1.2);save('tail_in'+i,space(v,{len:.8,fall:.15,bright:5200,dark:700,early:[[.009,.5],[.016,.5],[.026,.42],[.041,.34],[.06,.25]],late:.02,density:3000}).map(c=>eq(c,['hp',110])),{loud:-14,fade:.15})})

// ---- blasts
function boom(size,close=1){
	const len=1.1+1.9*size,o=zeros(len)
	put(o,norm(shock(.005+.011*size,1.)),0,2.6)
	put(o,eq(hiss(.09,.008),['hp',1900]),0,2.4*close)
	put(o,eq(hiss(.4,.035+.03*size),['bp',1100,.5]),.001,3.4)
	// The fire itself: roaring noise that opens and then sinks.
	const a=sweep('lp'),b=sweep('bp');let br=0,wob=0
	put(o,tone(len,t=>{br=br*.996+n()*.09;wob+=(n()-wob)*.0016;const e=exp(-t/(.17+.33*size))*min(1,t/.004);return(a(n(),130+2600*exp(-t/(.09+.12*size)),.7)*1.5+br*1.6+b(n(),330*(1+.5*wob*20)*exp(-t*.5)+90,1.1)*1.6)*e*(1+wob*14)}),.002,1.25)
	drive(o,4.6,.1)
	// Second push: the ball of fire breathes in and out.
	put(o,drop(150-40*size,30+8*(1-size),.05+.05*size,.17+.24*size,len),.001,1.25)
	put(o,drop(74,30,.09,.2+.2*size,len-.13),.12,.55*size)
	const crackle=grains(len,floor(90*size+30),x=>pow(x,1.4),()=>eq(hiss(.02,rr(.001,.004)),['bp',rr(900,4200),1.2]))
	const dirt=grains(len,floor(60*size),x=>.22+.78*pow(x,.8),()=>{const k=u();return k<.6?eq(hiss(.03,rr(.003,.009)),['bp',rr(260,1500),1.]):k<.85?modal([[rr(300,900),.02,1],[rr(1000,2400),.012,.6]],.07):modal(metalrows(rr(700,1900),4,.05),.2)})
	eq(o,['peak',210,.8,3.],['lp',13500,.6])
	const dry=norm(o),ch=both(dry)
	for(let i=0;i<3;i++){widen(ch,crackle,rr(0,.05),.16,[-.8,0,.8][i]);}
	widen(ch,dirt,.05,.3,-.6);widen(ch,grains(len,floor(50*size),x=>.25+.75*x,()=>eq(hiss(.03,rr(.003,.01)),['bp',rr(300,1900),1.])),.05,.3,.6)
	const r=space(dry.slice(0,N(.12)),{len:.9+1.3*size,fall:.2+.3*size,bright:2900,dark:180,early:[[.034,.4],[.071,.36],[.129,.3],[.21,.22]],late:.04,density:700,level:.32})
	return ch.map((v,c)=>{const w=new Float64Array(max(v.length,r[c].length));w.set(v);return put(w,r[c],0,1)})
}
for(let i=0;i<4;i++)job('boom'+i,()=>save('boom'+i,boom(rr(.85,1.05)),{loud:-4.8,fade:.6,hard:.45,air:7.5}))
for(let i=0;i<3;i++)job('boom_small'+i,()=>save('boom_small'+i,boom(rr(.22,.36)),{loud:-5.8,fade:.3,hard:.45,air:7}))
// The pressure wave alone: felt more than heard.
job('pressure',()=>{const o=zeros(1.1);put(o,drop(96,27,.09,.3,1.1),0,1.);put(o,drop(190,60,.03,.08,.4),0,.5);put(o,eq(hiss(.8,.16),['lp',170,.7]),0,1.6);drive(o,1.8);save('pressure',o,{loud:-7})})
job('wreck',()=>{const ch=boom(.8);for(let i=0;i<9;i++)widen(ch,modal(metalrows(rr(140,620),8,rr(.08,.3)),.9),.03+.9*pow(u(),1.4)*1.6,rr(.12,.32),rr(-.8,.8));save('wreck',ch,{loud:-5,fade:.5,air:7})})
// Dirt and scrap coming down again.
for(let i=0;i<3;i++)job('debris'+i,()=>{const len=2.,ch=[zeros(len),zeros(len)];for(let k=0;k<70;k++){const x=pow(u(),.75),kind=u(),v=kind<.62?eq(hiss(.05,rr(.004,.014)),['bp',rr(220,1700),1.]):kind<.86?modal([[rr(260,800),.03,1],[rr(900,2300),.014,.6]],.1):modal(metalrows(rr(600,2100),5,.09),.35);widen(ch,v,.1+x*1.6,rr(.15,1)*(1-.75*x),rr(-.9,.9))}save('debris'+i,ch,{loud:-17,fade:.4})})
// Fire breath, played over and over by the flamethrower.
job('flame',()=>{const o=zeros(.5),a=sweep('lp'),b=sweep('bp');let w=0;put(o,tone(.5,t=>{w+=(n()-w)*.004;return(a(n(),900+700*w*9,.8)*1.3+b(n(),2600,.6)*.5)*(1+w*11)*smooth(0,.03,t)*(1-smooth(.2,.5,t))}));put(o,drop(130,70,.05,.12,.4),0,.35);save('flame',drive(o,1.8),{loud:-11,fade:.1})})

// ---- what a round meets
// Meat: a dull knock, a wet tear, now and then bone.
function meat(k){
	const o=zeros(.26),b=sweep('bp'),f=rr(.88,1.14)
	put(o,drop(230*f,74*f,.012,.036+.012*k,.2),0,1.2)
	put(o,eq(hiss(.03,.0032),['bp',2100*f,.8]),0,1.5)
	put(o,tone(.2,t=>b(n(),(480+1500*exp(-t/.018))*f,1.5)*exp(-t/(.026+.016*k))*(.55+.45*sin(TAU*rr(58,60)*t*1.4+u()*.9))),.002,2.4)
	put(o,grains(.16,7+floor(6*k),x=>x,()=>{const q=rr(420,1500);let p=0;return tone(.018,t=>{p+=q*(1+16*t)/R;return sin(TAU*p)*exp(-t/.005)*min(1,t/.001)})}),.008,.5)
	return drive(o,2.2,.12)
}
for(let i=0;i<4;i++)job('crush'+i,()=>save('crush'+i,eq(meat(i%2*.6),['peak',300,.9,2]),{loud:-9,air:10}))
// A strong or lucky hit: the same with a dry crack on top. This is the hit the ear waits for.
for(let i=0;i<3;i++)job('crit'+i,()=>{const o=zeros(.42);put(o,meat(1),0,.9);for(const at of[0,rr(.006,.011),rr(.017,.026)])put(o,modal([[rr(1500,1900),.007,1],[rr(2700,3500),.005,.8],[rr(4700,6000),.003,.6],[rr(620,800),.011,.7]],.05),at,.8*(at?.6:1));put(o,eq(hiss(.04,.0024),['hp',3000]),0,1.1);put(o,modal([[1318,.055,.35],[2637,.035,.2]],.3),.001,.5);save('crit'+i,drive(o,1.9,.06),{loud:-7.5,air:7})})
for(let i=0;i<2;i++)job('hit'+i,()=>{const o=meat(1.4);put(o,drop(140,48,.02,.08,.26),0,1.1);save('hit'+i,o,{loud:-8,air:9})})
for(let i=0;i<3;i++)job('splat'+i,()=>{const o=zeros(.6);put(o,meat(2),0,1);for(let k=0;k<9;k++)put(o,meat(rr(0,1)),.02+.4*pow(u(),1.6),rr(.12,.5));const b=sweep('bp');put(o,tone(.4,t=>b(n(),300+800*exp(-t/.06),1.1)*exp(-t/.09)*(.5+.5*sin(TAU*(24+30*t)*t))),.01,1.8);save('splat'+i,o,{loud:-11,air:8,fade:.12})})
// A body meeting the ground: weight first, then cloth and limbs.
for(let i=0;i<3;i++)job('thud'+i,()=>{const o=zeros(.55),f=rr(.9,1.1);put(o,drop(130*f,46*f,.02,.075,.4),0,1.3);put(o,eq(hiss(.2,.03),['lp',520,.8]),0,2.4);const at=rr(.07,.12);put(o,drop(170,70,.014,.04,.2),at,.55);put(o,eq(hiss(.16,.022),['bp',420,.8]),at,1.2);put(o,eq(hiss(.35,.07,.02),['bp',1700,.6]),.02,.32);save('thud'+i,drive(o,1.7),{loud:-11,fade:.1})})
// Sheet and plate, one with a round flying off.
for(let i=0;i<4;i++)job('metal'+i,()=>{const o=zeros(.6),f=[620,870,480,1080][i]*rr(.95,1.05);put(o,modal(metalrows(f,10,.075,1.1),.5),0,.5);put(o,eq(hiss(.03,.002),['hp',2600]),0,1.3);put(o,drop(420,170,.008,.018,.08),0,.7);drive(o,1.8);if(i==3){let p=0;put(o,tone(.45,t=>{p+=(2100+1500*exp(-t/.12)+120*sin(TAU*23*t))/R;return sin(TAU*p)*exp(-t/.12)*smooth(0,.02,t)}),.012,.22)}save('metal'+i,o,{loud:-13,fade:.12})})
for(let i=0;i<3;i++)job('casing'+i,()=>{const o=zeros(.5),f=rr(4100,5200);let at=0,g=1;for(let k=0;k<5;k++){put(o,modal([[f*rr(.99,1.01),.028,1],[f*1.47,.019,.6],[f*2.31,.01,.35]],.12),at,g);at+=[.085,.062,.044,.03,.02][k]*rr(.8,1.2);g*=.62}save('casing'+i,o,{loud:-20,fade:.05})})
// Hands on a gun: magazine out, in, bolt.
job('reload',()=>{const o=zeros(.8);const clack=(f,d,g,at)=>{put(o,modal(metalrows(f,7,d),.15),at,g);put(o,eq(hiss(.03,.004),['bp',f*1.6,.8]),at,g*1.4);put(o,drop(240,120,.01,.02,.08),at,g*.6)};clack(1500,.014,.5,0);put(o,eq(hiss(.12,.04,.02),['bp',2400,.8]),.03,.35);clack(1050,.02,.8,.31);clack(1900,.012,.5,.336);put(o,eq(hiss(.08,.03,.02),['bp',3000,1.]),.5,.4);clack(1300,.022,.9,.56);clack(2300,.014,.6,.63);save('reload',drive(o,1.5),{loud:-13,fade:.08})})
job('click',()=>{const o=zeros(.14);put(o,modal(metalrows(2100,6,.01),.1),0,.7);put(o,eq(hiss(.02,.002),['hp',2400]),0,1.);put(o,modal(metalrows(1500,5,.014),.1),.026,.6);put(o,drop(260,140,.008,.012,.05),.026,.5);save('click',o,{loud:-15})})
job('last',()=>{const o=zeros(.5);put(o,modal([[2960,.12,1],[4430,.08,.6],[7390,.04,.4],[1480,.05,.3]],.45),.0,.6);put(o,modal(metalrows(1300,6,.016),.12),0,.8);put(o,drop(300,150,.01,.02,.08),0,.6);save('last',o,{loud:-15,fade:.15})})
// The body thrown aside: cloth, air, one boot.
job('dash',()=>{const ch=[zeros(.36),zeros(.36)];for(let c=0;c<2;c++){const b=sweep('bp');put(ch[c],tone(.32,t=>b(n(),500+2100*smooth(0,.09,t)*exp(-t*5.),.9)*smooth(0,.05,t)*exp(-t/.075)),c*.006,2.);put(ch[c],drop(150,70,.02,.04,.2),0,.7);put(ch[c],eq(hiss(.1,.02),['bp',900,.7]),.0,.6)}save('dash',ch,{loud:-13,fade:.08})})
// Pain of the hero: a blow, breath knocked out.
job('hurt',()=>{const o=zeros(.42),b=sweep('bp'),c=sweep('bp');put(o,meat(1.2),0,1.);put(o,drop(120,44,.02,.09,.35),0,1.2);put(o,tone(.3,t=>{const x=n();return(b(x,620,3.)*1.2+c(x,1280,4.)*.7)*smooth(0,.03,t)*exp(-t/.08)}),.03,1.4);save('hurt',drive(o,1.7),{air:8,loud:-7,air:8,fade:.1})})
// A kill: low knock with a clean fifth above. The game climbs a scale with it.
job('kill',()=>{const o=zeros(.4);put(o,drop(230,98,.014,.05,.3),0,1.1);put(o,modal([[392,.07,.7],[588,.055,.45],[1176,.03,.25]],.35),.001,.55);put(o,eq(hiss(.03,.003),['bp',2500,.8]),0,1.);save('kill',drive(o,1.5),{air:9,loud:-13,air:9,fade:.1})})

// ---- the four elements. Each has one voice, whatever it does: arcs snap and
// buzz, ice rings like glass, acid bubbles and hisses, fire breathes.
// A discharge is a row of tiny shocks that hunt for a path, over a hum.
function arc(len,fall,{rate=170,hum=.4,low=.7}={}){const o=zeros(len);let t=0;while(t<len*.9){const e=exp(-t/fall);put(o,norm(shock(rr(.00012,.0005),1.,.00001)),t,rr(.35,1)*e);if(u()<.35)put(o,eq(hiss(.012,.0018),['hp',2600]),t,e*.8);t+=(u()<.12?rr(.012,.035):1/(rate*rr(.6,1.9)))}
	let p=0;const f=eq(tone(len,x=>{p=(p+118*(1+.02*n())/R)%1;return(p*2-1)*exp(-x/(fall*.9))*(.55+.45*(u()<.98?1:0))}),['hp',300],['bp',1500,.5]);put(o,f,0,hum*2.4)
	put(o,drop(260,70,.02,.05,min(len,.3)),0,low);return drive(o,2.6)}
function glass(len,count,base,fall,crack=1){const o=zeros(len);put(o,eq(hiss(.03,.0022),['hp',3000]),0,1.5*crack);for(let i=0;i<count;i++){const f=base*pow(2,rr(0,2.1)),at=i<4?rr(0,.006):len*.6*pow(u(),1.7),d=fall*rr(.3,1.1)*pow(base/f,.35);put(o,modal([[f,d,1],[f*2.76,d*.45,.45],[f*5.4,d*.2,.22]],min(len-at,d*6)),at,rr(.15,.6)*(i<4?1:.6))}return o}
function liquid(len,count,lo,hi,fall){return grains(len,count,x=>pow(x,1.5),x=>{const f=rr(lo,hi);let p=0;return tone(.07,t=>{p+=f*(1+7*t)/R;return sin(TAU*p)*exp(-t/rr(.008,.02))*min(1,t/.0015)*(1-.5*x)})})}
function breath(len,rise,fall,f0,f1,flutter=26){const a=sweep('lp'),b=sweep('bp');let w=0;return tone(len,t=>{w+=(n()-w)*.006;return(a(n(),lerp(f0,f1,smooth(0,rise*2,t))*exp(-t*.9)*(1+w*7),.8)*1.4+b(n(),2400,.6)*.3)*smooth(0,rise,t)*exp(-max(0,t-rise)/fall)*(1+w*9+.22*sin(TAU*flutter*t))})}
const crackle=(len,c)=>grains(len,c,x=>x,()=>eq(hiss(.015,rr(.0006,.003)),['bp',rr(1200,5200),1.1]))
const airy=(v,o={})=>{const r=space(v.slice(0,min(v.length,N(.12))),{len:.5,fall:.14,level:.45,density:1800,...o}),ch=[zeros(v.length/R+.25),zeros(v.length/R+.25)];for(let c=0;c<2;c++){put(ch[c],v,0,1);put(ch[c],r[c],0,.7)}return ch}
for(let i=0;i<3;i++){
	job('shock'+i,()=>save('shock'+i,airy(arc(.42,.11,{rate:[170,210,140][i]})),{loud:-8.5,air:8,fade:.1}))
	job('ice'+i,()=>{const o=glass(.6,15,[1500,1850,1300][i],.09);put(o,drop(300,120,.012,.03,.15),0,.7);save('ice'+i,airy(o),{loud:-12.5,fade:.15})})
	job('spit'+i,()=>{const o=zeros(.42),b=sweep('bp');put(o,liquid(.38,20,240,1100),0,.9);put(o,tone(.3,t=>b(n(),520+1300*exp(-t/.04),1.2)*exp(-t/.06)*min(1,t/.004)),0,2.);put(o,eq(hiss(.35,.09,.03),['hp',4200]),.02,.35);put(o,drop(210,80,.02,.04,.15),0,.8);save('spit'+i,drive(o,1.6),{loud:-10.5,air:5,fade:.1})})
	job('el_hit_fire'+i,()=>{const o=breath(.42,.02,.1,500,1900,31);put(o,crackle(.38,18),0,.5);put(o,drop(170,70,.02,.05,.2),0,.6);save('el_hit_fire'+i,o,{loud:-20,fade:.1})})
	job('el_hit_shock'+i,()=>save('el_hit_shock'+i,arc(.26,.055,{rate:240,hum:.25}),{loud:-10,air:8}))
	job('el_hit_ice'+i,()=>save('el_hit_ice'+i,glass(.36,8,[2100,2500,1750][i],.06),{loud:-11}))
	job('el_hit_acid'+i,()=>{const o=liquid(.36,14,300,1300);put(o,eq(hiss(.34,.1,.02),['hp',4600]),0,.45);const b=sweep('bp');put(o,tone(.16,t=>b(n(),900,1.1)*exp(-t/.03)),0,1.6);save('el_hit_acid'+i,o,{loud:-10,air:3})})
}
for(let i=0;i<2;i++){
	job('el_shot_fire'+i,()=>{const o=breath(.36,.03,.09,380,2600,24);put(o,crackle(.3,8),0,.3);save('el_shot_fire'+i,o,{loud:-10.5,fade:.1})})
	job('el_shot_shock'+i,()=>{const o=arc(.24,.045,{rate:300,hum:.5,low:.4});let p=0;put(o,tone(.2,t=>{p+=(700+3100*exp(-t/.03))/R;return sin(TAU*p+2*sin(TAU*p*.51))*exp(-t/.04)}),0,.35);save('el_shot_shock'+i,o,{loud:-7,air:5})})
	job('el_shot_ice'+i,()=>{const o=glass(.34,7,[2300,2700][i],.07,.6),b=sweep('bp');put(o,tone(.25,t=>b(n(),6200-9000*t,1.)*exp(-t/.05)*min(1,t/.004)),0,.8);save('el_shot_ice'+i,o,{loud:-10})})
	job('el_shot_acid'+i,()=>{const o=liquid(.3,10,420,1500);put(o,drop(420,150,.03,.04,.2),0,.9);put(o,eq(hiss(.2,.04,.004),['bp',1500,.8]),0,1.);save('el_shot_acid'+i,o,{loud:-11,air:3})})
	job('crack_ice'+i,()=>{const o=glass(.8,22,[1150,1400][i],.13,1.6);for(const at of[.03,.09,.16])put(o,eq(hiss(.03,.002),['hp',1900]),at*rr(.8,1.2),rr(.5,1.1));put(o,drop(210,70,.02,.05,.2),0,1.);save('crack_ice'+i,airy(o),{loud:-11,fade:.2})})
	job('splash'+i,()=>{const o=zeros(.95),b=sweep('bp');put(o,tone(.9,t=>b(n(),700+2400*exp(-t/.09),.6)*(exp(-t/.11)+.3*smooth(.1,.25,t)*exp(-t/.22))*min(1,t/.003)),0,2.2);put(o,liquid(.85,34,260,1500),.02,.6);put(o,drop(150,55,.03,.08,.3),0,1.);save('splash'+i,airy(o),{loud:-11,air:3,fade:.2})})
}
job('sizzle',()=>{const o=zeros(1.15),b=sweep('hp');put(o,tone(1.1,t=>b(n(),3600,.8)*smooth(0,.05,t)*exp(-t/.4)*(.7+.3*n())),0,.8);put(o,crackle(1.05,90),0,.6);put(o,liquid(1.,16,500,1600),0,.25);save('sizzle',o,{loud:-11,fade:.25})})
// Reactions: two voices that turn into something larger. The biggest sounds a gun can make.
const wide=(key,ch,loud,o={})=>save(key,ch,{loud,fade:.5,hard:.5,...o})
const over=(ch,v,at,g,pan=0)=>widen(ch,v,at,g,pan)
job('re_overload',()=>{const ch=boom(.7);for(const [at,p]of[[0,0],[.05,-.8],[.11,.8],[.2,-.4],[.31,.5]])over(ch,arc(.5,.13,{rate:200}),at,.55-at,p);wide('re_overload',ch,-3.4,{air:4})})
job('re_steam',()=>{const ch=boom(.3);for(let c=0;c<2;c++){const b=sweep('bp'),h=sweep('hp');put(ch[c],tone(1.3,t=>(b(n(),5200*exp(-t*1.1)+900,.6)*1.4+h(n(),5200,.7)*.5)*smooth(0,.02,t)*exp(-t/.36)),0,1.3)}wide('re_steam',ch,-8.5)})
job('re_chem',()=>{const ch=boom(.85);over(ch,liquid(1.5,70,200,1300),.06,.7,-.5);over(ch,liquid(1.5,70,200,1300),.09,.7,.5);over(ch,eq(hiss(1.6,.5,.1),['hp',4200]),.1,.28);wide('re_chem',ch,-3,{air:4})})
job('re_shatter',()=>{const ch=[zeros(1.4),zeros(1.4)];for(const p of[-.8,0,.8])over(ch,glass(1.3,34,rr(900,1500),.16,1.6),abs(p)*.02,.8,p);over(ch,drop(180,44,.03,.12,.5),0,1.6);over(ch,norm(shock(.004)),0,1.4);wide('re_shatter',ch,-7.5,{hard:.55})})
job('re_live',()=>{const ch=[zeros(1.4),zeros(1.4)];for(const [at,p]of[[0,-.6],[.08,.6],[.19,0],[.34,-.7],[.5,.7]])over(ch,arc(.55,.12,{rate:130,hum:.6}),at,1-at,p);over(ch,liquid(1.2,50,220,1200),0,.7,-.3);over(ch,drop(130,38,.05,.25,.9),0,1.5);wide('re_live',ch,-5)})
job('re_brittle',()=>{const ch=[zeros(1.1),zeros(1.1)];over(ch,glass(1.,24,1050,.13,1.3),0,1,-.3);over(ch,crackle(.9,80),.02,.8,.5);over(ch,liquid(.8,18,500,1700),.03,.4);over(ch,drop(220,60,.02,.07,.3),0,1.2);wide('re_brittle',ch,-9.5)})
// ---- wood, plaster, water, hands
for(let i=0;i<3;i++)job('planks'+i,()=>{const ch=[zeros(1.),zeros(1.)];const snap=(f)=>{const o=zeros(.2);put(o,modal([[f,.035,1],[f*1.83,.02,.7],[f*2.9,.012,.5],[f*4.4,.007,.35]],.16),0,.8);put(o,eq(hiss(.05,.004),['bp',f*5,.7]),0,1.8);return o};over(ch,snap(rr(190,260)),0,1.3);over(ch,drop(150,55,.02,.06,.25),0,1.);for(let k=0;k<9;k++)over(ch,snap(rr(230,720)),.02+.6*pow(u(),1.5),rr(.2,.8),rr(-.8,.8));over(ch,grains(.8,30,x=>x,()=>eq(hiss(.03,rr(.002,.008)),['bp',rr(300,2200),1])),.05,.5,.3);save('planks'+i,ch,{loud:-10,air:3,fade:.2})})
for(let i=0;i<2;i++)job('knock'+i,()=>{const o=zeros(.32),f=[172,146][i];put(o,modal([[f,.05,1],[f*2.1,.03,.7],[f*3.7,.018,.4],[f*6.1,.009,.3]],.3),0,1.);put(o,eq(hiss(.03,.004),['bp',900,.7]),0,1.2);save('knock'+i,airy(o,{len:.35,fall:.09}),{loud:-9})})
// Finds climb a chord; the note of the score's home key (D) stays the root.
const chime=(f,d,len)=>modal([[f,d,1],[f*2.004,d*.6,.4],[f*3.01,d*.32,.22],[f*4.23,d*.16,.14],[f*.5,d*.7,.25]],len)
const FIND=[[[587.3,0]],[[587.3,0],[880,.075]],[[587.3,0],[880,.07],[1174.7,.14]],[[587.3,0],[740,.07],[880,.14],[1174.7,.21],[1480,.3],[1760,.3]]]
FIND.forEach((row,i)=>job('find'+i,()=>{const len=[.35,.55,.8,1.5][i],ch=[zeros(len),zeros(len)];row.forEach(([f,at],k)=>over(ch,chime(f,[.07,.1,.14,.3][i],len-at),at,.5,(k%2?.5:-.5)*min(1,i)));over(ch,eq(hiss(.03,.003),['hp',3500]),0,.5);over(ch,drop(300,150,.01,.02,.1),0,.5);if(i==3){over(ch,grains(1.2,40,x=>x,()=>modal([[rr(3500,9000),.02,1]],.08)),.2,.12,-.7);over(ch,grains(1.2,40,x=>x,()=>modal([[rr(3500,9000),.02,1]],.08)),.24,.12,.7)}const r=space(ch[0].slice(0,N(.35)),{len:.9,fall:.24,level:.25,density:700,bright:7000});for(let c=0;c<2;c++)put(ch[c],r[c],0,.5);save('find'+i,ch,{loud:-10,fade:.2})}))
job('pickup',()=>{const ch=[zeros(.4),zeros(.4)];over(ch,eq(hiss(.09,.025,.01),['bp',1500,.7]),0,.9);over(ch,chime(880,.06,.35),.035,.45,-.3);over(ch,chime(1318.5,.05,.3),.075,.35,.3);over(ch,drop(260,140,.01,.02,.1),0,.7);save('pickup',ch,{loud:-11,fade:.1})})
job('loot',()=>{const ch=[zeros(.8),zeros(.8)];over(ch,modal(metalrows(900,6,.03),.2),0,.4);[[587.3,.05],[880,.11],[1174.7,.18]].forEach(([f,at],k)=>over(ch,chime(f,.12,.55),at,.45,k*.5-.5));save('loot',ch,{loud:-9,fade:.2})})
job('pw_slam',()=>{const ch=boom(.55);over(ch,drop(110,30,.06,.3,.9),0,1.3);wide('pw_slam',ch,-3.5)})
job('alpha_hit',()=>{const o=zeros(.4);put(o,meat(1.6),0,.8);put(o,drop(118,40,.02,.09,.35),0,1.3);put(o,modal([[210,.05,.7],[470,.03,.5],[980,.014,.4]],.2),0,.6);save('alpha_hit',drive(o,2.),{loud:-9,air:7})})
console.log(made.length+' files: '+made.join(' '))
