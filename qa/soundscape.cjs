// The sound of the places, synthesised offline. No samples, no packages. Uses the filters, hall and meters of score.cjs.
//   node qa/soundscape.cjs                 everything into game/soundscape/*.ogg, two at a time
//   node qa/soundscape.cjs bed_rail maw    only these
//   node qa/soundscape.cjs check           decode the files and measure them
//   node qa/soundscape.cjs picture out.png [names]   spectrum pictures, 40 Hz to 16 kHz from bottom to top
// bed_*  stereo loops of 17 to 23 s. All lengths differ, so two of them never meet the same way twice.
// pt_*   mono loops with a place in the world. far_*  mono calls from a distance.
const {spawn,spawnSync}=require('child_process'),fs=require('fs'),path=require('path'),zlib=require('zlib')
const {FF,SR,Song,biquad,run,samples,modes,click,bowed,lufs,limit,report,decode,rnd,noise,fft}=require('./score.cjs')
const OUT=process.env.SCAPE_DIR||path.join(__dirname,'../game/soundscape')
const TAU=Math.PI*2,{sin,cos,exp,pow,min,max,abs,tanh,floor,round,sqrt,log10}=Math
const clamp=(v,a,b)=>v<a?a:v>b?b:v,lerp=(a,b,t)=>a+(b-a)*t,ease=t=>{t=clamp(t,0,1);return t*t*(3-2*t)},db=v=>pow(10,v/20)
const span=(a,b)=>a*pow(b/a,rnd())          // even on the ear's scale
const loose=(a,b)=>a+(b-a)*rnd()

// Every layer to its loudness, but a rare knock may stand out by no more than 15 dB, or it would be a click.
function blend(s,rows){const m=s.bus('master');for(const[name,want]of rows){const b=s.buses[name];if(!b)continue;const l=lufs(b.L,b.R).all;let pk=1e-9;for(const x of[b.L,b.R])for(const v of x)pk=max(pk,abs(v));const v=min(l<-90?1e9:db(want-l),db(want+15)/pk);for(let i=0;i<s.n;i++){m.L[i]+=b.L[i]*v;m.R[i]+=b.R[i]*v}}}
// ---------------------------------------------------------------- slow movement
// A curve from 0 to 1 that closes on itself: no two swells alike inside the loop.
function drift(s,parts=7,sharp=1){
	const m=512,y=new Float32Array(m+2),h=[];for(let k=1;k<=parts;k++)h.push([k,pow(k,-.45)*(.6+.8*rnd()),rnd()*TAU])
	let lo=9,hi=-9;for(let i=0;i<m;i++){let v=0;for(const[k,g,p]of h)v+=g*sin(TAU*k*i/m+p);y[i]=v;lo=min(lo,v);hi=max(hi,v)}
	for(let i=0;i<m;i++)y[i]=pow(max(0,y[i]-lo)/(hi-lo),sharp);y[m]=y[m+1]=y[0]
	return t=>{const x=((t/s.n)%1+1)%1*m,q=floor(x);return max(0,y[q]+(y[q+1]-y[q])*(x-q))}   // t in samples
}
// Noise through one moving resonance. The gust reaches the right ear a little later.
function air(s,bus,gust,{lo=220,hi=900,q=1.2,floor:base=.12,power=1.5,late=.35,shared=.35,pink=900}={}){
	const b=s.bus(bus),n=s.n,common=new Float32Array(n);for(let i=0;i<n;i++)common[i]=noise()
	const k=1/q,soft=1-exp(-TAU*pink/SR)
	for(let c=0;c<2;c++){
		const own=new Float32Array(n);for(let i=0;i<n;i++)own[i]=noise()*(1-shared)+common[i]*shared
		const y=c?b.R:b.L;let s1=0,s2=0,z=0,a1=0,a2=0,a3=0,amp=0
		for(let i=s.loop?-SR:0;i<n;i++){
			const p=(i+n)%n
			if((i&31)===0||a1===0){const g0=gust(p-(c?late*SR:0)),f=lo*pow(hi/lo,g0),g=Math.tan(Math.PI*f/SR);a1=1/(1+g*(g+k));a2=g*a1;a3=g*a2;amp=base+(1-base)*pow(g0,power)}
			z+=(own[p]-z)*soft
			const v3=z+own[p]*.12-s2,v1=a1*s1+a2*v3,v2=s2+a2*s1+a3*v3;s1=2*v1-s1;s2=2*v2-s2
			if(i>=0)y[p]+=v1*k*amp*3
		}
	}
	return s
}
// Many small things: rate(t) tells how many a second, make() gives [note, gain, pan].
function scatter(s,bus,rate,make){
	let t=0;const top=s.n
	while(t<top){
		const r=typeof rate==='number'?rate:rate(t);t+=max(20,-Math.log(1-rnd())/max(.05,r)*SR)
		if(typeof rate==='function'&&rate(t)<.02)continue
		if(t<top){const[x,g,p]=make(t);s.put(bus,t/SR,x,g,p)}
	}
	return s
}
const wide=(v=.9)=>(rnd()*2-1)*v
// ---------------------------------------------------------------- small things
const puff=(f,len,q=1.5)=>{const n=floor(len*SR*6),x=new Float32Array(n);for(let i=0;i<n;i++)x[i]=noise()*exp(-i/(len*SR))*min(1,i/(len*SR*.25+1));return run(x,biquad('bp',f,q))}
const leaf=(lo,hi)=>puff(span(lo,hi),loose(.002,.014),1.2)
const spark=()=>{const x=puff(span(700,6500),span(.0006,.006),span(.8,4));return x}
// A bubble closing: a sine that rises as it dies.
const bubble=(f,up=.35,d=26)=>{const x=samples(5/d);let p=0;for(let i=0;i<x.length;i++){const t=i/SR;p+=TAU*f*(1+up*t*d*.5)/SR;x[i]=sin(p)*exp(-t*d)*min(1,i/60)*(1-i/x.length)}return x}
const drop=(f=1100,ring=14)=>{const x=samples(.5);click(x,0,.0009,.5,f*3,.9);const b=bubble(f,.5,ring);for(let i=0;i<b.length;i++)x[i+floor(.007*SR)]+=b[i];return x}
const glass=(f,d=8)=>{const x=modes(f,.9,[[1,.6,d],[2.71,.4,d*1.5],[5.15,.2,d*2.6],[8.2,.08,d*4]],.01);click(x,0,.0006,.2,6000);return x}
const ticktock=(f,d=55)=>modes(f,.16,[[1,.5,d],[1.83,.45,d*1.2],[2.94,.3,d*1.5],[4.3,.16,d*2]],.03)
const clink=(f,d=9)=>{const x=modes(f,1.,[[1,.5,d],[1.47,.4,d*1.2],[2.09,.42,d*1.5],[2.86,.26,d*2],[4.13,.14,d*3]],.012);click(x,0,.0007,.25,5200);return x}
const knock=(f=190,d=26)=>{const x=modes(f,.4,[[1,.8,d],[1.62,.55,d*1.3],[2.43,.45,d*1.7],[3.9,.25,d*2.3],[6.1,.12,d*3]],.02);click(x,0,.0016,.5,1500,.6);return x}
// Stick and slip: one body dragged over another, heard through what it is made of.
function creak(len,r0,r1,body,q=14,rough=.25){
	const hit=samples(len);let ph=0,next=1;for(let i=0;i<hit.length;i++){const x=i/hit.length;ph+=lerp(r0,r1,ease(x))*(1+.35*sin(x*9+r0))/SR;if(ph>=next){next+=1+noise()*rough;hit[i]=(.6+.4*rnd())*pow(sin(Math.PI*clamp(x*1.04,0,1)),.7)}}
	const y=samples(len+.12);for(const[f,g]of body){const z=new Float32Array(y.length);z.set(hit);run(z,biquad('bp',f,q));for(let i=0;i<y.length;i++)y[i]+=z[i]*g*8}
	return y
}
const WOOD=[[310,.8],[540,1],[870,.8],[1390,.5],[2300,.25]],IRON=[[240,.6],[517,1],[911,1],[1530,.8],[2470,.5],[3800,.25]]
// Voiced breath: a rough pulse through a throat. pitch and form are functions of 0..1.
function cry(len,pitch,form,{rough=.02,air:hiss=.15,shape=x=>pow(sin(Math.PI*pow(x,.6)),.8)}={}){
	const x=samples(len);let p=0,w=0;for(let i=0;i<x.length;i++){const t=i/x.length;w+=(noise()-w)*.02;p+=pitch(t)*(1+w*rough*8)/SR;p-=floor(p);x[i]=((1-2*p)*.7+(p<.18?1:-.2)*.4+noise()*hiss)*shape(t)}
	const y=samples(len);const st=form(0).map(()=>[0,0]);
	for(let i=0;i<x.length;i++){let v=0;const t=i/x.length,F=(i&31)===0?form(t):null;for(let k=0;k<st.length;k++){const z=st[k];if(F){const g=Math.tan(Math.PI*min(F[k][0],16000)/SR),K=1/F[k][1];z[2]=1/(1+g*(g+K));z[3]=g*z[2];z[4]=g*z[3];z[5]=F[k][2]*K}
		const v3=x[i]-z[1],v1=z[2]*z[0]+z[3]*v3,v2=z[1]+z[3]*z[0]+z[4]*v3;z[0]=2*v1-z[0];z[1]=2*v2-z[1];v+=v1*z[5]}y[i]=v}
	return y
}
// Partials that close over the loop. list: [Hz, level]; each has a slow life of its own.
function hum(s,bus,list,depth=.4){
	const b=s.bus(bus),T=s.n/SR
	for(const[f,g]of list){const slow=drift(s,5);for(let c=0;c<2;c++){const w=TAU*round((f+(c?.13:-.13)*f/100)*T)/s.n,p=rnd()*TAU,y=c?b.R:b.L;for(let i=0;i<s.n;i++)y[i]+=sin(w*i+p)*g*(1-depth*slow(i+(c?SR:0)))}}
	return s
}
// Air pushed by blades: the noise beats with the wheel, two wheels beat with each other.
function blades(s,bus,rate,{f=420,q=.8,deep=.6,g=1,pan=0}={}){
	const x=new Float32Array(s.n),T=s.n/SR,k=round(rate*T),wob=drift(s,4);for(let i=0;i<s.n;i++)x[i]=noise();run(x,biquad('bp',f,q),true)
	const y=new Float32Array(s.n);for(let i=0;i<s.n;i++){const a=sin(TAU*k*i/s.n+1.2*sin(TAU*2*i/s.n));y[i]=x[i]*(1-deep+deep*pow(.5+.5*a,2))*(.7+.3*wob(i))}
	s.put(bus,0,y,g,pan);return s
}
function cricket(s,bus,f,g,pan,per=.62){
	const pulse=k=>{const n=floor(.0155*SR),x=samples(.115);for(let j=0;j<k;j++)for(let i=0;i<n;i++){const q=floor(j*.029*SR)+i;if(q<x.length)x[q]=sin(TAU*f*(1-.02*i/n)*i/SR)*pow(sin(Math.PI*i/n),1.4)*(.7+.15*j)}return x}
	const calm=drift(s,4),x=pulse(3+floor(rnd()*2));let t=rnd()*per,T=s.n/SR;while(t<T){if(calm(t*SR)>.3)s.put(bus,t,x,g*(.6+.4*calm(t*SR)),pan);t+=per*(1+noise()*.07)+(rnd()<.06?loose(.8,2.4):0)}
}
const frog=(f,r,len)=>{const x=samples(len);let p=0;for(let i=0;i<x.length;i++){const t=i/x.length;p+=r*(1-.25*t)/SR;if(p>=1){p-=1;x[i]=pow(sin(Math.PI*min(1,t*1.1)),.6)}}const y=samples(len+.05);for(const[a,g]of[[1,1],[2.3,.55],[3.9,.2]]){const z=new Float32Array(y.length);z.set(x);run(z,biquad('bp',f*a,9));for(let i=0;i<y.length;i++)y[i]+=z[i]*g*9}return y}
// Water against something: a push of air, then what it swallowed.
function lap(s,bus,at,size,pan){
	s.put(bus,at,puff(span(380,900)/sqrt(size),.055*size,1.1),.9*size,pan);s.put(bus,at+.05*size,puff(span(1500,2900),.05*size,.8),.22*size,pan)
	for(let i=0;i<9+12*size;i++)s.put(bus,at+.04+pow(rnd(),1.6)*.55*size,bubble(span(340,1500)/sqrt(size),loose(.2,.6),loose(22,50)),.3*rnd()*size,clamp(pan+noise()*.3,-1,1))
}
// Ice, rails and long wires let the high part run ahead: a falling chirp.
const ping=(top,end,len)=>{const x=samples(len);let p=0;for(let i=0;i<x.length;i++){const t=i/SR;p+=TAU*(end+(top-end)*exp(-t*22/len*.35))/SR;x[i]=sin(p)*exp(-t*5/len)*min(1,i/30)}return x}
const bell=(f,len=5,soft=1)=>{const x=modes(f,len,[[.5,.35,.55],[1,.6,.8],[1.19,.5,1.1],[1.5,.3,1.5],[2,.55*soft,1.7],[2.51,.22*soft,2.6],[2.66,.2*soft,2.9],[3.01,.24*soft,3.4],[4.17,.14*soft,5],[5.43,.08*soft,7]],.002);click(x,0,.002,.25*soft,1900);for(let i=0;i<4000;i++)x[x.length-1-i]*=i/4000;return x}
const cloth=(f,len)=>{const x=puff(f,len,.9),y=puff(f*4.2,len*.35,.8);for(let i=0;i<y.length;i++)x[i]+=y[i]*.5;return x}
const far=(s,from,{t=2.6,size=1.4,damp=2600,g=1}={})=>s.hall(from,'wet',{t,size,damp,low:140,pre:.03,g})
const flat=(...t)=>s=>{for(const[at,fn]of t)fn(s,at)}

// ---------------------------------------------------------------- beds: [seconds, seed, build, master eq]
const BED={
	// A quiet street with a wind that still finds a loose shutter and the wire of a fence.
	suburb:[19,101,s=>{const g=drift(s,8,1.3);air(s,'wind',g,{lo:260,hi:820,q:1});air(s,'eaves',g,{lo:520,hi:1180,q:9,power:2.6,floor:.02})
		scatter(s,'leaves',t=>5+90*pow(g(t),2),()=>[leaf(1300,4800),pow(rnd(),2.2),wide()])
		for(const[t,v]of[[3.1,.5],[3.42,.3],[9.8,.7],[10.07,.35],[10.9,.25],[16.2,.4]])s.put('wood',t+noise()*.1,knock(loose(150,205),24),v,-.55)
		s.put('wood',9.2,creak(.55,34,58,WOOD),.5,-.55);s.put('wood',15.5,creak(.6,52,30,WOOD),.4,-.5)
		scatter(s,'wire',t=>.2+2.4*pow(g(t),3),()=>[clink(span(1500,2600),16),pow(rnd(),2)*.5,.5+.3*noise()])
		s.send('wood','rev',.5).send('wire','rev',.6);far(s,'rev',{t:1.3,size:1,damp:3200});blend(s,[['wind',-23],['eaves',-31],['leaves',-31],['wood',-27],['wire',-33],['wet',-34]])}],
	// Streets like organ pipes, paper on the ground, and one car that will not stop calling.
	city:[23,102,s=>{const g=drift(s,6),h=drift(s,9,1.4);air(s,'low',g,{lo:120,hi:260,q:2.2,late:.8});air(s,'mid',h,{lo:380,hi:760,q:5,power:2});air(s,'high',h,{lo:900,hi:1900,q:3,power:3,floor:.03})
		hum(s,'hum',[[100,.5],[150,.2],[200,.4],[300,.22],[400,.13],[600,.06]],.7)
		for(let i=0;i<11;i++){const t=2.5+i*.62,x=samples(.5);let p=0;for(let k=0;k<x.length;k++){const u=k/x.length;p+=TAU*(760+300*(i&1?1-u:u))/SR;x[k]=tanh(sin(p)*1.6)*sin(Math.PI*u)}s.put('alarm',t,x,sin(Math.PI*(i+.5)/11),.6)}
		scatter(s,'paper',t=>2+46*pow(h(t),3),()=>[puff(span(1700,5200),loose(.004,.03),.9),pow(rnd(),2),wide()]);s.put('tin',13.4,creak(.9,19,33,IRON,30),.6,-.7);s.put('tin',19.1,knock(260,12),.4,-.6)
		s.eq('alarm',['lp',1100,.6]);s.send('alarm','rev',1.4).send('tin','rev',1).send('mid','rev',.2);far(s,'rev',{t:3.8,size:1.9,damp:2200});blend(s,[['low',-30],['mid',-24],['high',-29],['hum',-33],['alarm',-42],['paper',-34],['tin',-36],['wet',-32]])}],
	// The ventilators never stopped. A monitor counts for nobody, a curtain runs on its rail.
	clinic:[21,103,s=>{blades(s,'fan',5.8,{f:300,q:.7,deep:.45,pan:-.4});blades(s,'fan',6.35,{f:520,q:.9,deep:.55,g:.7,pan:.5});blades(s,'fan',11.2,{f:1100,q:1.4,deep:.3,g:.22})
		hum(s,'hum',[[100,.7],[200,.5],[300,.35],[348,.2],[500,.14],[696,.07]],.5)
		for(let i=0;i<14;i++)if(i%7<5){const x=modes(988,.13,[[1,.6,6],[2,.15,9]]);for(let k=0;k<x.length;k++)x[k]*=min(1,k/200)*min(1,(x.length-k)/700);s.put('beep',.9+i*1.43,x,.6,.65)}
		for(const t of[6.4,17.3])for(let k=0;k<9;k++)s.put('rail',t+k*.045*(1+k*.06),clink(span(2300,3400),30),.35*rnd()+.15,-.6)
		s.put('valve',12.1,puff(1700,.12,1.2),.6,-.2);s.put('valve',12.5,puff(900,.2,1),.5,-.2)
		s.send('beep','rev',1).send('rail','rev',.8).send('valve','rev',.7);far(s,'rev',{t:1.7,size:1.1,damp:3600});blend(s,[['fan',-23],['hum',-30],['beep',-39],['rail',-37],['valve',-36],['wet',-35]])}],
	// Steel giving back its heat: ticks that come closer together, a chain, breath in the ducts.
	works:[22,104,s=>{const g=drift(s,6);air(s,'duct',g,{lo:140,hi:330,q:3});air(s,'draft',drift(s,8),{lo:420,hi:980,q:2.4,power:2});hum(s,'hum',[[50,.4],[100,.6],[147,.3],[200,.3],[294,.24],[441,.12]],.7)
		for(let k=0;k<9;k++){const f=span(700,2900),p=wide(),t0=rnd()*22,n=3+floor(rnd()*7),st=loose(.12,.5);let t=t0;for(let i=0;i<n;i++){s.put('tick',t,ticktock(f*(1+noise()*.03),loose(28,70)),.25+.6*rnd(),p);t+=st*pow(1.22,i)*(1+noise()*.15)}}
		for(const t of[4.2,14.8])for(let k=0;k<6;k++)s.put('chain',t+k*.13+rnd()*.07,clink(span(1100,2100),20),.5*rnd()+.2,.5);s.put('plate',9.1,modes(118,2.4,[[1,.6,2],[1.58,.6,2.4],[2.31,.5,3],[3.6,.3,5],[5.1,.2,8]]),.8,-.4);s.put('plate',18.7,creak(1.3,14,24,IRON,34),.5,.3)
		for(const b of['tick','chain','plate'])s.send(b,'rev',1);far(s,'rev',{t:3.2,size:1.8,damp:3000});blend(s,[['duct',-25],['draft',-30],['hum',-29],['tick',-28],['chain',-37],['plate',-30],['wet',-29]])}],
	// Loose couplings, a rail that sings before nothing comes, wind through empty wagons.
	rail:[20,105,s=>{const g=drift(s,8,1.2);air(s,'wind',g,{lo:240,hi:700,q:1.3});air(s,'wagon',g,{lo:170,hi:240,q:8,power:2});air(s,'slot',drift(s,9),{lo:640,hi:1300,q:12,power:3,floor:0})
		for(const[t,p]of[[2.2,-.6],[7.9,.5],[8.25,.55],[15.4,-.2]])s.put('sing',t,ping(3600,span(420,700),loose(.4,.9)),.5,p)
		for(const[t,v]of[[5.3,.9],[5.52,.5],[12.4,.7],[12.75,.45]])s.put('buffer',t,modes(loose(96,140),1.6,[[1,.7,4],[1.71,.6,4.6],[2.6,.6,6],[3.9,.4,9],[5.7,.25,14]],.02),v,.35);s.put('buffer',11.4,creak(.9,26,44,IRON,26),.4,.35)
		scatter(s,'gravel',t=>.4+7*pow(g(t),3),()=>[puff(span(1800,4800),.003,1.5),pow(rnd(),2),wide()])
		for(const b of['sing','buffer'])s.send(b,'rev',.9);far(s,'rev',{t:2.4,size:1.6,damp:2800});blend(s,[['wind',-26],['wagon',-26],['slot',-30],['sing',-33],['buffer',-28],['gravel',-38],['wet',-32]])}],
	// Water under a quay, halyards against masts, a rope that takes the strain.
	harbour:[22.6,106,s=>{const g=drift(s,7);air(s,'wind',g,{lo:300,hi:900,q:1.1,power:1.8});for(let t=.3;t<22.4;t+=loose(.55,1.5))lap(s,'water',t,loose(.5,1.5),wide(.85))
		const m=[[1480,-.7],[1730,.2],[2020,.75]];for(const[f,p]of m)scatter(s,'mast',t=>.15+3.4*pow(g(t+f*300),2.2),()=>[clink(f*(1+noise()*.008),11),.2+.6*pow(rnd(),2),p])
		for(const[t,p]of[[4.4,-.4],[13.2,.4],[19.5,-.3]])s.put('rope',t,creak(loose(.9,1.6),loose(16,22),loose(26,40),WOOD,11),.6,p);s.put('hull',9.6,modes(82,2.6,[[1,.5,2],[2.1,.6,2.2],[3.3,.6,3],[4.9,.3,5]]),.7,.1)
		air(s,'swell',drift(s,5),{lo:180,hi:420,q:.8,power:1.2});s.send('mast','rev',.6).send('hull','rev',.8).send('rope','rev',.4);far(s,'rev',{t:1.8,size:1.5,damp:3000});blend(s,[['water',-25],['swell',-27],['wind',-31],['mast',-30],['rope',-31],['hull',-35],['wet',-35]])}],
	// Pines do not rustle, they pour. Trunks rub, a cone falls.
	forest:[21.4,107,s=>{const g=drift(s,7,1.2),h=drift(s,6,1.4);air(s,'crown',g,{lo:520,hi:1250,q:.9,late:1.1,power:1.7});air(s,'crown2',h,{lo:1100,hi:2600,q:.8,late:-1.4,power:2.4,floor:.05});air(s,'trunk',g,{lo:150,hi:300,q:1.6})
		scatter(s,'needles',t=>8+130*pow(h(t),2),()=>[leaf(2200,6200),pow(rnd(),2.5),wide()])
		for(const[t,a,b,p]of[[3.6,17,29,-.5],[11.7,31,18,.6],[12.9,22,27,.6],[18.2,15,21,-.1]])s.put('branch',t,creak(loose(.7,1.3),a,b,WOOD,12),.5,p);for(const[t,p]of[[7.2,.3],[7.31,.33],[16.5,-.7]])s.put('branch',t,knock(loose(300,420),38),.3,p)
		s.send('branch','rev',1);far(s,'rev',{t:1.5,size:1.7,damp:2300});blend(s,[['crown',-23],['crown2',-28],['trunk',-30],['needles',-35],['branch',-30],['wet',-35]])}],
	// Everything small is awake. Gas comes up through black water.
	marsh:[20.7,108,s=>{const c=drift(s,5);for(let i=0;i<9;i++)cricket(s,'crick',span(3100,4500),.15+.7*rnd()*rnd(),wide(1),loose(.42,.95))
		const b=s.bus('drone'),T=s.n/SR;for(const[f,am,p]of[[2650,43,-.5],[2890,51,.6]]){const w=TAU*round(f*T)/s.n,a=TAU*round(am*T)/s.n,l=drift(s,6,2);for(let i=0;i<s.n;i++){const v=sin(w*i)*pow(.5+.5*sin(a*i),2)*l(i);b.L[i]+=v*(1-p)*.5;b.R[i]+=v*(1+p)*.5}}
		for(const[t,f,r,p]of[[1.7,460,38,-.6],[2.3,455,37,-.6],[6.8,620,55,.7],[7.2,620,54,.7],[7.6,615,52,.7],[13.1,390,31,.1],[14.9,470,38,-.6],[15.5,460,37,-.6]])s.put('frog',t+noise()*.05,frog(f,r,loose(.24,.38)),.6,p)
		for(let k=0;k<7;k++){const t=rnd()*20,p=wide(.7),f=span(190,420);for(let i=0;i<4+rnd()*7;i++)s.put('gas',t+i*loose(.05,.13),bubble(f*(1+i*.05),.5,loose(14,24)),.4+.4*rnd(),p)}
		air(s,'reed',drift(s,8,1.5),{lo:700,hi:1700,q:.9,power:2.2});air(s,'low',c,{lo:160,hi:300,q:1.2});s.send('gas','rev',.5).send('frog','rev',.6);far(s,'rev',{t:1.4,size:1.4,damp:2600});blend(s,[['crick',-32],['drone',-35],['frog',-31],['gas',-29],['reed',-29],['low',-28],['wet',-35]])}],
	// Rock makes the wind speak. Sand runs, a stone lets go.
	canyon:[22.2,109,s=>{const g=drift(s,6,1.1),h=drift(s,8,1.3);air(s,'mouth',g,{lo:210,hi:420,q:4.5,late:.9});air(s,'slot',h,{lo:480,hi:860,q:11,power:2.4,late:-.7,floor:.02});air(s,'wide',g,{lo:300,hi:900,q:.8,power:1.9})
		scatter(s,'sand',t=>10+260*pow(h(t),3),()=>[puff(span(3200,8000),.0016,1.2),pow(rnd(),2),wide()]);for(const[t,p]of[[5.1,.7],[16.6,-.5]]){let u=t,g0=.7;for(let i=0;i<7;i++){s.put('stone',u,ticktock(span(700,1500),60),g0,p+i*.03);u+=loose(.09,.3);g0*=.78}}
		s.send('stone','rev',1.3).send('slot','rev',.6);far(s,'rev',{t:3.4,size:2.1,damp:2600});blend(s,[['mouth',-23],['slot',-26],['wide',-28],['sand',-35],['stone',-32],['wet',-31]])}],
	// Thin air over hard snow, and under it the lake that works against its own ice.
	snow:[23.4,110,s=>{const g=drift(s,7,1.4),h=drift(s,9,1.6);air(s,'thin',g,{lo:900,hi:1750,q:5,power:2,late:.7});air(s,'body',g,{lo:320,hi:640,q:1.1,power:1.4});air(s,'edge',h,{lo:2100,hi:3400,q:3,power:3,floor:.01})
		scatter(s,'grain',t=>20+240*pow(h(t),2),()=>[puff(span(3800,9000),.0011,1.4),pow(rnd(),2.4),wide()])
		for(const[t,a,l,p]of[[4.3,1900,.9,-.6],[4.52,1500,.7,-.4],[13.9,2400,1.2,.7],[20.1,1300,.8,.1]])s.put('ice',t,ping(a,span(120,210),l),.6,p);s.put('ice',13.5,modes(61,2.6,[[1,.6,1.8],[2.3,.6,2.2],[3.7,.5,3],[5.9,.2,5]]),.7,.5)
		s.send('ice','rev',1.6);far(s,'rev',{t:4.5,size:2.3,damp:3200});blend(s,[['thin',-25],['body',-27],['edge',-33],['grain',-37],['ice',-30],['wet',-32]])}],
	// Embers that have not finished. The draft feeds them, a beam settles.
	burnt:[19.6,111,s=>{const g=drift(s,8),h=drift(s,6);air(s,'draft',g,{lo:180,hi:460,q:1.1});air(s,'hollow',h,{lo:560,hi:1050,q:7,power:2.4,floor:.03})
		scatter(s,'crackle',t=>9+46*pow(g(t),2),()=>[spark(),min(1.4,.05*pow(rnd()+.02,-.9)),wide()]);scatter(s,'ash',t=>12+80*pow(h(t),2),()=>[leaf(2600,7000),pow(rnd(),3),wide()])
		for(const[t,f,p]of[[2.9,240,.5],[8.8,170,-.6],[14.1,300,.2]]){s.put('beam',t,knock(f,22),.6,p);s.put('beam',t+.05,creak(.4,60,24,WOOD),.3,p);for(let i=0;i<14;i++)s.put('beam',t+.1+rnd()*.8,spark(),.4*rnd(),p+noise()*.2)}
		s.send('beam','rev',.7).send('hollow','rev',.4);far(s,'rev',{t:1.6,size:1.4,damp:2400});blend(s,[['draft',-27],['hollow',-31],['crackle',-25],['ash',-37],['beam',-30],['wet',-35]])}],
	// A flag line on its pole, a generator two walls away, wire that hums when it blows.
	base:[21.8,112,s=>{const g=drift(s,7,1.2);air(s,'wind',g,{lo:280,hi:780,q:1});air(s,'wire',g,{lo:560,hi:940,q:14,power:2.2,floor:.02});const e=[];for(let i=1;i<=12;i++)e.push([25*i,(i%2?.28:.6)/pow(i,.55)*(i===4||i===7?1.7:1)]);hum(s,'engine',e,.45)
		for(let k=0;k<10;k++){let t=rnd()*21.8;const v=pow(g(t*SR),1.4);for(let i=0;i<2+floor(rnd()*4);i++){s.put('pole',t,clink(1240*(1+noise()*.006),7),(.25+.5*rnd())*(.3+v),-.5);t+=loose(.16,.42)}}
		scatter(s,'canvas',t=>.6+7*pow(g(t),2),()=>[cloth(span(170,360),loose(.02,.05)),.3+.6*rnd(),.55]);s.put('gate',12.6,creak(1.1,20,31,IRON,24),.5,.3);s.put('gate',13.9,modes(210,1.2,[[1,.6,5],[1.7,.6,6],[2.9,.4,9],[4.4,.3,13]]),.6,.3)
		s.eq('engine',['lp',900,.6]);s.send('pole','rev',.7).send('gate','rev',1).send('engine','rev',.4);far(s,'rev',{t:1.9,size:1.6,damp:2700});blend(s,[['wind',-26],['wire',-31],['engine',-29],['pole',-28],['canvas',-30],['gate',-34],['wet',-34]])}],
	// Cold rooms: a pump, glass that still fills drop by drop, a lid that will not seal.
	lab:[20.2,113,s=>{hum(s,'hum',[[120,.5],[240,.42],[360,.2],[480,.24],[727,.1],[1210,.05]],.7);blades(s,'fan',8.9,{f:760,q:.8,deep:.3,pan:.3});blades(s,'fan',3.1,{f:340,q:.9,deep:.5,pan:-.4})
		for(const[f,per,p]of[[1720,2.9,-.6],[2310,3.7,.6],[1290,5.1,.1]])for(let t=rnd()*2;t<20;t+=per*(1+noise()*.16)){s.put('glass',t,glass(f*(1+noise()*.02),9),.5+.3*rnd(),p);s.put('glass',t+.012,bubble(f*.62,.4,24),.4,p)}
		for(const t of[5.2,15.6]){for(let i=0;i<16;i++)s.put('tube',t+i*loose(.035,.075),bubble(span(520,900)*(1+i*.02),.5,30),.4*rnd()+.1,-.2)}
		s.put('pump',9.7,puff(1300,.16,1),.5,.5);s.put('pump',10.1,knock(230,30),.4,.5);s.put('pump',18.4,puff(1000,.2,1),.4,.5)
		for(const b of['glass','tube','pump'])s.send(b,'rev',1.2);far(s,'rev',{t:2.6,size:1.2,damp:5200});blend(s,[['hum',-28],['fan',-29],['glass',-28],['tube',-36],['pump',-36],['wet',-30]])}],
	// Heavy current. The low tone beats against itself, a counter ticks, water falls back in the tower.
	reactor:[23.8,114,s=>{hum(s,'hum',[[50,.5],[50.7,.4],[100,.8],[101.1,.6],[150,.32],[200,.42],[201.5,.3],[300,.24],[400,.16],[600,.08]],.55);const g=drift(s,5);air(s,'tower',g,{lo:260,hi:480,q:1.2,late:1.2});air(s,'steam',drift(s,7,1.6),{lo:1300,hi:2300,q:1.6,power:2.4,floor:.05})
		scatter(s,'count',t=>.7+4.5*pow(g(t),3),()=>[puff(2300,.0009,1.6),.5+.4*rnd(),.55]);scatter(s,'fall',55,()=>[bubble(span(500,1800),.4,50),pow(rnd(),2.5),wide()])
		for(const[t,f]of[[6.7,196],[17.4,174]])s.put('groan',t,bowed(f,4.2,{bend:26,list:[[1,1],[2.2,.5],[3.4,.35]]}),.5,-.3);s.send('groan','rev',1).send('count','rev',.3);far(s,'rev',{t:3.6,size:2.2,damp:2100});blend(s,[['hum',-25],['tower',-26],['steam',-34],['count',-35],['fall',-36],['groan',-35],['wet',-34]])}],
	// It breathes. Six seconds in and out, never quite the same, and something shifts in its sleep.
	hive:[24,115,s=>{let t=.2;for(const[inn,out,v]of[[2.3,3.4,.9],[2.6,3.7,1],[2.,3.1,.75],[2.4,3.3,.95]]){
			const breath=(len,a,b,up)=>[0,1].map(c=>{const x=samples(len);for(let i=0;i<x.length;i++)x[i]=noise();const y=samples(len);for(const[f,q,g]of[[a,3,1],[b,5,.7],[b*2.1,6,.25]]){const z=Float32Array.from(x);run(z,biquad('bp',f*(1+c*.04),q));for(let i=0;i<y.length;i++)y[i]+=z[i]*g}for(let i=0;i<y.length;i++){const u=i/y.length;y[i]*=pow(sin(Math.PI*pow(u,up)),1.3)*(1+.35*sin(TAU*(17+5*u)*i/SR))}return y})
			s.put('breath',t,breath(inn,430,980,1.35),.8*v);for(let i=0;i<26;i++)s.put('wet',t+inn*(.3+.7*rnd()),bubble(span(260,900),.7,loose(16,40)),.3*rnd()*v,wide(.7));t+=inn+.05;s.put('breath',t,breath(out,250,610,.7),v);for(let i=0;i<34;i++)s.put('wet',t+out*rnd()*.9,bubble(span(180,620),.6,loose(14,32)),.34*rnd()*v,wide(.7));t+=out+.12}
		for(const[t,p]of[[4.8,-.7],[10.6,.6],[16.4,.1],[22.1,-.4]])for(let k=0;k<12;k++)s.put('skin',t+k*.05*(1+rnd()),puff(span(420,1500),.012,2.6),.5*rnd(),p);hum(s,'hum',[[58,.5],[87.5,.4],[116.6,.35],[175,.2],[233,.14]],.9)
		for(let k=0;k<4;k++)for(const d of[0,.34])s.put('heart',1.5+k*6+d,modes(d?64:56,.5,[[1,.8,11],[2.1,.6,14],[3.2,.3,18]]),d?.5:.8);s.eq('heart',['lp',500,.7]);s.send('breath','r',.4).send('wet','r',.6).send('skin','r',.8)
		s.hall('r','tail',{t:1.9,size:1.1,damp:1900,low:120,g:1});blend(s,[['breath',-24],['wet',-29],['skin',-35],['hum',-30],['heart',-33],['tail',-32]])}],
	// A mountain overhead. Big slow fans, tubes that stutter somewhere, water finding its way.
	bunker:[22.9,116,s=>{blades(s,'fan',1.9,{f:230,q:1,deep:.6,pan:-.3});blades(s,'fan',2.35,{f:360,q:1.1,deep:.55,g:.6,pan:.4});hum(s,'hum',[[50,.4],[100,.6],[200,.36],[300,.22],[500,.1]],.6)
		const b=s.bus('tube'),T=s.n/SR,on=drift(s,40,1);let q=1;for(let i=0;i<s.n;i++){const a=on(i);q+=((a>.42?1:0)*(a>.55||rnd()<.7?1:.3)-q)*.004;const ph=(100*i/SR)%1,v=(pow(1-ph,6)-.14)*q;b.L[i]+=v*.4;b.R[i]+=v}s.eq('tube',['hp',900,.7],['bp',2400,.8]);const e=s.bus('tube');for(let i=0;i<900;i++){const g=i/900;for(const x of[e.L,e.R]){x[i]*=g;x[s.n-1-i]*=g}}
		for(const[f,per,p]of[[880,4.3,-.7],[1240,6.7,.6]])for(let t=rnd()*3;t<22;t+=per*(1+noise()*.2))s.put('drip',t,drop(f*(1+noise()*.03),17),.6,p);air(s,'hollow',drift(s,5),{lo:150,hi:250,q:6});s.put('door',8.3,modes(74,3.2,[[1,.7,1.7],[1.9,.7,2],[2.8,.5,2.6],[4.3,.35,4],[6.6,.2,7]]),.8,.5);s.put('door',18.9,creak(1.4,12,20,IRON,34),.35,-.6)
		for(const k of['drip','door','tube'])s.send(k,'rev',k==='tube'?.2:1.3);far(s,'rev',{t:4.6,size:2.2,damp:2300});blend(s,[['fan',-24],['hum',-30],['hollow',-29],['tube',-39],['drip',-31],['door',-31],['wet',-30]])}],
	// Dry leaves on their wires, crickets that keep the heat, a vane that wants oil.
	country:[20.9,117,s=>{const g=drift(s,8,1.4);air(s,'wind',g,{lo:340,hi:860,q:.9,power:1.7});scatter(s,'leaves',t=>14+190*pow(g(t),2),()=>[leaf(900,4200),pow(rnd(),2),wide()]);air(s,'field',g,{lo:1500,hi:2900,q:.9,power:2.4,late:1.2,floor:.04})
		for(let i=0;i<6;i++)cricket(s,'crick',span(3600,4700),.2+.6*rnd()*rnd(),wide(1),loose(.5,1.1));for(const[t,a,b]of[[5.7,46,70],[6.5,66,42],[15.9,50,74]])s.put('vane',t,creak(loose(.4,.7),a,b,[[620,.6],[1130,1],[1880,.8],[2900,.4]],22),.5,.6)
		scatter(s,'post',t=>.12+1.2*pow(g(t),3),()=>[knock(span(330,560),34),.3*rnd()+.1,-.5]);s.send('vane','rev',.7);far(s,'rev',{t:1.2,size:1.3,damp:3000});blend(s,[['wind',-27],['leaves',-26],['field',-31],['crick',-31],['vane',-33],['post',-37],['wet',-38]])}],
	// An open road: the wind has nothing to stop it, a sign swings, pennants beat over the pumps.
	road:[18.6,118,s=>{const g=drift(s,7,1.1),h=drift(s,9,1.5);air(s,'wide',g,{lo:330,hi:760,q:.8,late:1.3});air(s,'post',h,{lo:430,hi:620,q:13,power:2.2,floor:.02})
		let t=0;while(t<18.4){const v=pow(h(t*SR),1.2);if(v>.12)s.put('pennant',t,cloth(span(420,900),loose(.008,.02)),(.2+.6*rnd())*v,.5+.2*noise());t+=lerp(.19,.055,v)*(1+noise()*.3)}
		for(const[t0,a,b]of[[2.4,24,38],[3.6,37,25],[10.3,26,42],[11.5,40,24],[12.6,25,33]])s.put('sign',t0,creak(loose(.6,.9),a,b,[[420,.8],[760,1],[1270,.7],[2100,.4]],20),.5,-.6);scatter(s,'grit',u=>1+30*pow(g(u),3),()=>[puff(span(2400,6400),.002,1.3),pow(rnd(),2),wide()])
		s.send('sign','rev',.7);far(s,'rev',{t:1.3,size:1.6,damp:2700});blend(s,[['wide',-25],['post',-28],['pennant',-27],['sign',-31],['grit',-37],['wet',-38]])}],
	// Cables under tension. Each has its own note and the wind chooses.
	wires:[22.7,119,s=>{const a=[[196,.0],[262,-.6],[330,.6],[441,-.3],[588,.4],[784,0]];for(const[f,p]of a){const g=drift(s,9,2.2),x=new Float32Array(s.n);for(let i=0;i<s.n;i++)x[i]=noise();run(x,biquad('bp',f,34),true);run(x,biquad('bp',f*1.003,20),true);for(let i=0;i<s.n;i++)x[i]*=.05+g(i);s.put('wire',0,x,pow(f/196,-.35),p)}
		const g=drift(s,7,1.2);air(s,'wind',g,{lo:300,hi:720,q:.9});air(s,'grass',g,{lo:1200,hi:2300,q:.9,power:2.2,floor:.03});for(const[t,p]of[[5.6,-.6],[13.3,.6],[13.5,.6],[19.7,0]])s.put('mast',t,modes(loose(150,230),1.8,[[1,.5,3],[1.6,.5,4],[2.5,.5,5],[4.1,.3,8],[6.2,.2,12]],.02),.5,p)
		for(const t of[9.2,17.4])s.put('stay',t,ping(4200,900,.35),.5,.3);s.send('wire','rev',.5).send('mast','rev',1).send('stay','rev',1);far(s,'rev',{t:2.8,size:1.8,damp:2700});blend(s,[['wire',-23],['wind',-28],['grass',-33],['mast',-32],['stay',-39],['wet',-33]])}],
	// Laid over the others after dark in the open: air that has cooled, crickets near and far.
	night:[17.8,120,s=>{const g=drift(s,5);air(s,'air',g,{lo:210,hi:380,q:1});for(let i=0;i<8;i++)cricket(s,'near',span(3300,4300),.1+.8*pow(rnd(),2.5),wide(1),loose(.55,1.2))
		const b=s.bus('choir'),T=s.n/SR;for(const[f,am,p]of[[3480,31,-.6],[3720,27,.5],[4120,35,.1]]){const w=TAU*round(f*T)/s.n,m=TAU*round(am*T)/s.n,l=drift(s,5,1.3);for(let i=0;i<s.n;i++){const v=sin(w*i)*pow(.5+.5*sin(m*i),3)*(.3+.7*l(i));b.L[i]+=v*(1-p)*.5;b.R[i]+=v*(1+p)*.5}}
		air(s,'leaf',drift(s,8,1.8),{lo:800,hi:1700,q:1,power:2.4,floor:.03});blend(s,[['air',-26],['near',-30],['choir',-34],['leaf',-31]])}]}

// ---------------------------------------------------------------- places: [seconds, seed, build, LUFS]
const PT={
	falls:[9.7,201,s=>{const g=drift(s,9);air(s,'low',g,{lo:150,hi:240,q:.7,floor:.7});air(s,'mid',drift(s,11),{lo:480,hi:800,q:.7,floor:.65});air(s,'spray',drift(s,13),{lo:2100,hi:3300,q:.7,floor:.5});scatter(s,'white',230,()=>[bubble(span(280,1700),.4,loose(24,60)),.2+.8*pow(rnd(),2),0]);scatter(s,'slap',5,()=>[puff(span(300,900),loose(.03,.09),1),.3+.7*rnd(),0]);blend(s,[['low',-26],['mid',-24],['spray',-31],['white',-24],['slap',-26]])}],
	maw:[12.6,202,s=>{for(const[t,l,a,b,v]of[[.1,2.6,330,760,.8],[2.8,3.4,170,430,1],[6.4,2.5,360,820,.75],[9,3.3,160,400,1]]){const x=cry(l,u=>lerp(46,38,u)+4*sin(u*9),u=>[[lerp(a,b,sin(u*Math.PI)*.4),4,1],[b*1.6,6,.5],[b*3.2,7,.15]],{rough:.5,air:1.3});s.put('throat',t,x,v);for(let i=0;i<30;i++)s.put('wet',t+l*rnd(),bubble(span(150,760),.7,loose(10,30)),.5*rnd()*v)}
		for(let i=0;i<4;i++)for(const d of[0,.36])s.put('heart',1+i*3.15+d,modes(d?70:60,.6,[[1,.8,9],[2.1,.7,12],[3.3,.35,16]]),d?.5:.9);s.put('close',5.9,puff(260,.13,1.2),1);s.put('close',6.02,puff(900,.05,1.6),.5);for(const b of['throat','wet','close'])s.send(b,'rev',.6);far(s,'rev',{t:2.2,size:1.5,damp:1800});blend(s,[['throat',-23],['wet',-27],['heart',-28],['close',-28],['wet',-30]])}],
	fire:[8.3,203,s=>{const g=drift(s,22,1.1),h=drift(s,40);air(s,'tongue',h,{lo:190,hi:420,q:1,floor:.25,power:1.2,late:0});air(s,'draw',g,{lo:600,hi:1100,q:1.2,power:2,late:0});scatter(s,'crackle',t=>12+50*g(t),()=>[spark(),min(1.6,.06*pow(rnd()+.015,-.95)),0]);for(const t of[2.1,5.9])for(let i=0;i<9;i++)s.put('pop',t+rnd()*.3,spark(),1.2*rnd());blend(s,[['tongue',-24],['draw',-30],['crackle',-24],['pop',-28]])}],
	transformer:[7.4,204,s=>{const l=[];for(let i=1;i<=11;i++)l.push([100*i,[1,.7,.55,.6,.3,.34,.2,.16,.12,.08,.05][i-1]]);hum(s,'hum',l,.3);const x=new Float32Array(s.n),a=drift(s,12,1.6);for(let i=0;i<s.n;i++)x[i]=noise();run(x,biquad('bp',4200,1),true);for(let i=0;i<s.n;i++)x[i]*=pow(abs(sin(TAU*50*i/SR)),6)*(.2+.8*a(i));s.put('corona',0,x)
		for(const t of[1.8,4.9,5.02]){const y=samples(.16);for(let i=0;i<y.length;i++)y[i]=noise()*(sin(TAU*100*i/SR)>.3?1:.1)*exp(-i/SR*20);run(y,biquad('bp',2600,.8));s.put('arc',t,y,1)}blend(s,[['hum',-22],['corona',-32],['arc',-29]])}],
	genset:[6.1,205,s=>{const n=round(50*6.1);let k=0;for(;k<n;k++){const v=1+.25*[.4,-.2,.1,-.3][k%4]+noise()*.12;s.put('fire',k/50*(6.1*50/n)+noise()*.0006,modes(118,.09,[[1,.8,38],[2.2,.7,46],[3.9,.5,60],[6.4,.3,90]],.02),v*.5)}scatter(s,'valve',t=>50,()=>[ticktock(span(1500,2600),160),.2*rnd(),0]);for(let i=0;i<6.1*12.5;i++)s.put('rattle',i*.08,ticktock(690,70),.25+.2*rnd());const g=drift(s,9);air(s,'fan',g,{lo:500,hi:720,q:1,floor:.6,late:0});blend(s,[['fire',-21],['valve',-34],['rattle',-31],['fan',-29]])}],
	flag:[8.9,206,s=>{const g=drift(s,8);let t=0;while(t<8.7){const v=.15+g(t*SR);s.put('cloth',t,cloth(span(200,520),loose(.014,.05)),v*(.4+.6*rnd()));t+=lerp(.3,.085,g(t*SR))*(1+noise()*.35)}for(let i=0;i<9;i++)s.put('pole',rnd()*8.9,clink(1320*(1+noise()*.005),6),.3+.5*rnd());for(let i=0;i<3;i++)s.put('pole',4.3+i*.23,clink(1320,6),.7-.15*i);air(s,'wind',g,{lo:300,hi:600,q:1.2,late:0});blend(s,[['cloth',-22],['pole',-28],['wind',-31]])}],
	drip:[13.3,207,s=>{for(const[f,per]of[[820,2.3],[1180,3.4],[1560,4.9]])for(let t=rnd()*2;t<13;t+=per*(1+noise()*.22))s.put('drop',t,drop(f*(1+noise()*.04),loose(13,22)),.5+.4*rnd());for(let i=0;i<8;i++)s.put('drop',7.1+i*.11,bubble(span(420,760),.5,30),.35*rnd());s.send('drop','rev',1.6);far(s,'rev',{t:3.8,size:1.9,damp:3600});blend(s,[['drop',-24],['wet',-24]])}],
	tunnel:[15.1,208,s=>{const g=drift(s,6,1.2);for(const[f,q,l]of[[94,9,1],[188,12,.9],[283,14,.8],[471,16,.5],[660,18,.3]]){const b=`m${f}`;air(s,b,g,{lo:f*.985,hi:f*1.03,q,power:1.5,late:0});s.gain(b,l).send(b,'pipe',1)}air(s,'breath',g,{lo:380,hi:620,q:1.4,power:2,late:0});for(const t of[3.7,9.9])s.put('drop',t,drop(980,16),.6);s.put('steel',12.2,modes(140,2,[[1,.5,2.4],[1.7,.5,3],[2.8,.4,4],[4.6,.25,7]]),.6);for(const b of['drop','steel','breath'])s.send(b,'rev',1.2);far(s,'rev',{t:4.8,size:2.2,damp:1900});blend(s,[['pipe',-23],['breath',-29],['drop',-33],['steel',-32],['wet',-28]])}],
	static:[11.9,209,s=>{const a=drift(s,18,1.4),x=new Float32Array(s.n);for(let i=0;i<s.n;i++)x[i]=noise()*(.25+.75*a(i));s.put('hiss',0,x);scatter(s,'crack',t=>3+16*a(t),()=>[puff(span(900,2600),span(.0008,.006),2),.3+.7*rnd(),0]);const y=samples(3.6);let p=0;for(let i=0;i<y.length;i++){const u=i/y.length;p+=TAU*(1450-900*sin(u*2.6)+30*sin(u*40))/SR;y[i]=sin(p)*sin(Math.PI*u)}s.put('whistle',6.2,y,.5)
		for(const t0 of[1.4,4.6])for(let i=0;i<7;i++)s.put('voice',t0+i*.21+noise()*.03,cry(loose(.12,.2),u=>118*(1+.12*sin(i*2.1+u)),u=>[[lerp(320,700,rnd()),6,1],[lerp(950,1900,rnd()),9,.8],[2500,9,.3]],{rough:.1,air:.3}),.5+.4*rnd());s.eq('hiss',['bp',1300,.8]).eq('voice',['hp',420,.8],['lp',2300,.8]).drive('voice',5);blend(s,[['hiss',-26],['crack',-29],['whistle',-34],['voice',-27]]);s.eq('master',['hp',350,.8],['lp',3200,.9])}],
	bell:[20.3,210,s=>{for(const[t,v]of[[.8,.5],[2.3,.28],[9.1,.7],[10.5,.42],[12.2,.24],[17.3,.33]]){s.put('bell',t,bell(233,6.5,.35+.5*v),v)}for(const[t,a,b]of[[.1,17,26],[8.3,16,28],[9.9,27,18],[16.6,18,24]])s.put('yoke',t,creak(.7,a,b,WOOD,13),.5);s.send('bell','rev',.7);far(s,'rev',{t:3.4,size:2,damp:2400});blend(s,[['bell',-22],['yoke',-33],['wet',-28]])}],
	steam:[6.7,211,s=>{const g=drift(s,26,1.1);air(s,'jet',g,{lo:1500,hi:2900,q:1.1,floor:.4,late:0,pink:5000});air(s,'pipe',g,{lo:560,hi:680,q:8,floor:.3,late:0});scatter(s,'spit',9,()=>[puff(span(700,2400),loose(.004,.02),1.6),pow(rnd(),2),0]);blend(s,[['jet',-24],['pipe',-29],['spit',-29]])}],
	fan:[8.1,212,s=>{for(let i=0;i<9;i++){const t=i*.9,x=samples(.95);for(let k=0;k<x.length;k++)x[k]=noise();run(x,biquad('bp',300,1.1));for(let k=0;k<x.length;k++)x[k]*=pow(sin(Math.PI*k/x.length),2.2);s.put('sweep',t,x,.8+.25*(i%3===0));s.put('bear',t+.31+noise()*.01,creak(.16,70,95,[[870,1],[1430,.8],[2240,.5]],24),.4)}hum(s,'motor',[[100,.6],[148,.5],[200,.4],[296,.3],[444,.15]],.3);blend(s,[['sweep',-22],['motor',-28],['bear',-33]])}],
	neon:[9.3,213,s=>{const on=drift(s,60,1),x=new Float32Array(s.n);let q=1;for(let i=0;i<s.n;i++){const a=on(i);q+=((a>.36?1:.05)-q)*.006;const ph=(100*i/SR)%1;x[i]=(pow(1-ph,5)-.166+.3*sin(TAU*200*i/SR))*q}s.put('tube',0,x);scatter(s,'tink',.9,()=>[glass(span(2400,3600),30),.3*rnd()+.1,0]);s.eq('tube',['hp',260,.7],['lp',5200,.7]);blend(s,[['tube',-22],['tink',-34]])}],
	water:[10.9,214,s=>{for(let t=.1;t<10.8;t+=loose(.4,1.1))lap(s,'lap',t,loose(.4,1.2),0);scatter(s,'run',42,()=>[bubble(span(420,1900),.4,loose(28,60)),pow(rnd(),2.2),0]);air(s,'bed',drift(s,8),{lo:320,hi:560,q:.9,floor:.4,late:0});blend(s,[['lap',-22],['run',-27],['bed',-29]])}],
	// A music tape nobody turned off. Its figure is the one the score is built on.
	tune:[24.6,215,s=>{const vib=(f,v)=>{const x=modes(f,2.6,[[1,.7,1.5],[3.98,.18,6],[9.2,.05,14]]);for(let i=0;i<x.length;i++)x[i]*=(1+.35*sin(TAU*4.6*i/SR))*min(1,i/90)*min(1,(x.length-i)/6000)*v;return x},N={D4:293.7,E4:329.6,F4:349.2,A3:220,Bb3:233.1,C4:261.6,G4:392,A4:440,D3:146.8,G3:196,F3:174.6,C5:523.3,Bb4:466.2}
		const mel=[[0,'D4'],[.6,'E4'],[1.2,'F4'],[2.4,'A3'],[4.8,'D4'],[5.4,'E4'],[6,'F4'],[6.6,'G4'],[7.2,'A4'],[9,'F4'],[10.2,'E4'],[11.4,'D4'],[13.2,'Bb3'],[13.8,'D4'],[14.4,'F4'],[15.6,'A4'],[16.8,'G4'],[18,'E4'],[19.2,'F4'],[20.4,'D4']],bass=[[0,'D3'],[2.4,'A3'],[4.8,'Bb3'],[7.2,'F3'],[9.6,'G3'],[12,'D3'],[14.4,'Bb3'],[16.8,'C4'],[19.2,'A3'],[21.6,'D3']]
		for(const[t,k]of mel)if(!(t>12.8&&t<13.5))s.put('vibes',t+noise()*.03,vib(N[k],.7));for(const[t,k]of bass){s.put('bass',t,vib(N[k],.5));for(const d of[.6,1.2,1.8])s.put('brush',t+d,puff(5200,.02,.8),d===1.2?.5:.3)}
		s.send('vibes','tape',1).send('bass','tape',.7).send('brush','tape',.25);s.wow('tape',5.5,.42);const d=drift(s,30,.5),b=s.bus('tape');for(const x of[b.L,b.R])for(let i=0;i<s.n;i++)x[i]*=clamp(d(i)*2.2,.08,1);s.eq('tape',['hp',330,.8],['lp',2600,.8],['pk',1300,1.2,5]).drive('tape',2.2);s.send('tape','rev',.8);far(s,'rev',{t:2.8,size:1.7,damp:2400});blend(s,[['tape',-23],['wet',-26]])}],
	clock:[8,216,s=>{for(let i=0;i<8;i++){const a=i%2;s.put('tick',i+(a?.03:0),modes(a?520:610,.35,[[1,.6,16],[1.7,.5,20],[2.6,.5,28],[4.4,.3,40]],.01),a?.7:.9);s.put('tick',i+.07+(a?.03:0),knock(150,30),.35);s.put('gear',i+.5,ticktock(1700,120),.2)}s.put('gear',5.6,creak(.5,30,22,IRON,20),.25);s.send('tick','rev',.7);far(s,'rev',{t:1.8,size:1.3,damp:2600});blend(s,[['tick',-23],['gear',-34],['wet',-28]])}],
	creak:[9.2,217,s=>{for(let i=0;i<2;i++){const t=i*4.6;s.put('arm',t+.2,creak(1.25,15,27,IRON,20),.8);s.put('arm',t+2.3,creak(1.05,30,17,IRON,20),.65);s.put('arm',t+1.75,modes(108,1.3,[[1,.6,5],[1.8,.6,6],[2.9,.4,9],[4.6,.25,14]]),.45);s.put('arm',t+3.7+i*.2,knock(220,24),.3)}s.send('arm','rev',.5);far(s,'rev',{t:1.4,size:1.3,damp:2700});blend(s,[['arm',-22],['wet',-31]])}],
	flies:[6.4,218,s=>{for(let k=0;k<3;k++){const f=[196,221,247][k],d=drift(s,14),l=drift(s,9,2),x=new Float32Array(s.n);const T=s.n;let ph=0;const w=new Float64Array(T);for(let i=0;i<T;i++)w[i]=f*(1+.16*(d(i)-.5));let tot=0;for(let i=0;i<T;i++)tot+=w[i]/SR;const fix=round(tot)/tot;for(let i=0;i<T;i++){ph+=w[i]*fix/SR;const u=ph%1;x[i]=((1-2*u)*.6+sin(TAU*u*3)*.3)*(.05+l(i))}s.put('fly',0,x,1)}s.eq('fly',['hp',380,.7],['lp',3400,.7]);blend(s,[['fly',-22]])}]}

// ---------------------------------------------------------------- distant calls: [seconds, seed, build]
// Little of the sound itself, much of the ground between: no highs, a long answer from the walls.
const away=(s,cut=1700,o={})=>{for(const k of Object.keys(s.buses))if(!['master','rev','wet'].includes(k))s.eq(k,['lp',cut,.6],['lp',cut*1.4,.6],['hp',130,.7]).send(k,'rev',1.2);far(s,'rev',{t:2.6,size:1.9,damp:cut*1.2,...o})}
const dog=(s,list,f)=>{for(const[t,v]of list)s.put('dog',t,cry(.17,u=>f*(1+.35*sin(Math.PI*pow(u,.7))),u=>[[720+300*sin(u*3),4,1],[1500,6,.7],[2600,7,.3]],{rough:.35,air:.5,shape:u=>min(1,u*18)*pow(1-u,1.1)}),v);away(s,1900);blend(s,[['dog',-24],['wet',-24]])}
const scream=(s,f,len)=>{s.put('cry',.2,cry(len,u=>f*(1+.42*sin(Math.PI*pow(u,.55))-.3*u)*(1+.03*sin(u*70)),u=>[[950+300*u,6,1],[1650,8,.8],[2900,9,.3]],{rough:.25,air:.25}),.8);away(s,1300,{t:3.6,size:2.2});blend(s,[['cry',-31],['wet',-22]])}
const shots=(s,list,cut=1350)=>{for(const[t,v]of list){s.put('gun',t,puff(620,.02,.6),v);s.put('gun',t,modes(130,.4,[[1,.8,16],[2.2,.5,22]],.05),v*.6);for(const[d,g]of[[.21,.4],[.37,.3],[.66,.2]])s.put('gun',t+d+rnd()*.02,puff(300,.045,.6),v*g)}away(s,cut,{t:3.4,size:2.3});blend(s,[['gun',-25],['wet',-24]])}
const gull=(s,list,f)=>{for(const[t,l,v]of list)s.put('gull',t,cry(l,u=>f*(1+.5*sin(Math.PI*pow(u,.5))-.25*u),u=>[[1300,4,1],[2300,6,.8],[3500,7,.4]],{rough:.08,air:.12}),v);away(s,2600,{t:1.6});blend(s,[['gull',-24],['wet',-28]])}
const FARS={
	far_dog0:[3.6,301,s=>dog(s,[[.1,.8],[.42,.7],[1.1,.9]],330)],far_dog1:[4.4,302,s=>dog(s,[[.1,.7],[.36,.6],[.62,.8],[1.6,.5],[1.9,.6]],250)],
	far_scream0:[4.6,303,s=>scream(s,610,1.25)],far_scream1:[4.8,304,s=>scream(s,470,1.6)],
	far_groan0:[5,305,s=>{s.put('steel',.1,creak(2.1,9,21,[[110,.8],[236,1],[421,1],[690,.6],[1130,.4]],38,.4),.9);s.put('low',.3,bowed(98,2.6,{bend:60,list:[[1,1],[2.3,.7],[3.7,.5],[5.9,.25]]}),.7);away(s,1500,{t:3.8,size:2.3});blend(s,[['steel',-25],['low',-26],['wet',-24]])}],
	far_groan1:[4.6,306,s=>{s.put('steel',.1,creak(1.3,26,11,[[142,.8],[301,1],[556,1],[930,.5]],36,.4),.9);s.put('steel',1.6,modes(92,2,[[1,.7,2.2],[1.7,.7,2.6],[2.7,.5,3.4],[4.4,.3,6]]),.8);away(s,1400,{t:3.6,size:2.3});blend(s,[['steel',-24],['wet',-23]])}],
	far_guns0:[4.4,307,s=>shots(s,[[.1,.9],[.24,.8],[.37,.85],[1.05,.7],[1.2,.75]])],far_guns1:[4.2,308,s=>shots(s,[[.1,1],[1.3,.8]],1100)],far_guns2:[5,309,s=>shots(s,[.1,.2,.31,.4,.52,.61,.73,1.7,1.8,1.9].map(t=>[t,.55+.35*rnd()]))],
	far_roof0:[5.6,310,s=>{for(let i=0;i<5;i++)s.put('beam',.1+i*i*.09,knock(loose(120,220),14),.5+.12*i);s.put('beam',.2,creak(.9,14,40,WOOD,12),.5);const x=samples(2.6);for(let i=0;i<x.length;i++){const u=i/x.length;x[i]=noise()*pow(u,.35)*pow(1-u,1.6)*2}run(x,biquad('lp',420,.7));s.put('fall',1.6,x,1);for(let i=0;i<70;i++)s.put('bits',1.7+pow(rnd(),1.5)*2.4,rnd()<.3?ticktock(span(400,1200),40):knock(span(180,600),40),.5*pow(rnd(),2));away(s,1300,{t:3,size:2.2});blend(s,[['beam',-28],['fall',-23],['bits',-28],['wet',-24]])}],
	far_roof1:[4.9,311,s=>{const x=samples(1.9);for(let i=0;i<x.length;i++){const u=i/x.length;x[i]=noise()*pow(u,.2)*pow(1-u,2)*2}run(x,biquad('lp',520,.7));s.put('fall',.5,x,1);for(let i=0;i<4;i++)s.put('sheet',.3+i*.38+rnd()*.1,modes(loose(130,210),1.3,[[1,.5,4],[1.4,.5,4.5],[2.2,.5,6],[3.1,.4,8],[4.7,.3,12]],.03),.8-.13*i);away(s,1500,{t:2.8,size:2.1});blend(s,[['fall',-25],['sheet',-26],['wet',-24]])}],
	far_gull0:[3.4,312,s=>gull(s,[[.1,.42,.9],[.62,.3,.7],[.98,.28,.6],[1.3,.26,.5]],880)],far_gull1:[2.9,313,s=>gull(s,[[.1,.7,.9],[1.1,.35,.5]],760)],
	far_ice0:[5.4,314,s=>{s.put('ice',.1,ping(2600,150,1.3),.9);s.put('ice',.35,ping(1900,120,1),.6);s.put('ice',.12,modes(66,2.4,[[1,.7,2],[2.2,.7,2.4],[3.6,.5,3.4]]),.9);away(s,2300,{t:4.6,size:2.4});blend(s,[['ice',-25],['wet',-24]])}],
	far_ice1:[5,315,s=>{for(let i=0;i<5;i++)s.put('ice',.1+i*.17+rnd()*.08,ping(span(1500,3200),span(130,260),loose(.5,1)),.8-.12*i);away(s,2500,{t:4.4,size:2.4});blend(s,[['ice',-26],['wet',-23]])}],
	far_bird0:[2.9,316,s=>{const w=(f,l)=>{const x=samples(l);let p=0;for(let i=0;i<x.length;i++){const u=i/x.length;p+=TAU*f*(1+.02*sin(u*5))/SR;x[i]=sin(p)*pow(sin(Math.PI*u),.5)}return x};for(const t of[.1,1.15]){s.put('bird',t,w(3150,.28),.8);s.put('bird',t+.36,w(2680,.36),.7)}away(s,4200,{t:1.5});blend(s,[['bird',-25],['wet',-30]])}],
	far_bird1:[2.4,317,s=>{for(let i=0;i<9;i++){const x=samples(.075);let p=0;for(let k=0;k<x.length;k++){const u=k/x.length;p+=TAU*(2300+1500*(i%2?1-u:u)-i*70)/SR;x[k]=sin(p)*sin(Math.PI*u)}s.put('bird',.1+i*.095,x,.8-.05*i)}away(s,4200,{t:1.5});blend(s,[['bird',-25],['wet',-30]])}],
	far_boomer:[4.2,318,s=>{for(let i=0;i<3;i++){const x=samples(.55);let p=0;for(let k=0;k<x.length;k++){const u=k/x.length;p+=TAU*(148+26*sin(Math.PI*u))/SR;x[k]=(sin(p)+.5*sin(2*p)+.3*sin(3*p))*pow(sin(Math.PI*u),1.5)}s.put('bird',.1+i*.95,x,.6+.15*i)}away(s,900,{t:2.2});blend(s,[['bird',-24],['wet',-28]])}],
	far_call0:[5.8,319,s=>{s.put('call',.1,cry(2.8,u=>96*(1+.3*sin(Math.PI*u))+7*sin(u*50),u=>[[340+220*sin(u*3),5,1],[820+300*u,7,.8],[1900,8,.2]],{rough:.3,air:.4,shape:u=>pow(sin(Math.PI*u),1.4)}),.9);s.put('call',.5,cry(2.6,u=>143*(1+.24*sin(Math.PI*u)),u=>[[520,5,.8],[1100,7,.5]],{rough:.35,air:.3,shape:u=>pow(sin(Math.PI*u),1.6)}),.5);away(s,1200,{t:4.2,size:2.4});blend(s,[['call',-27],['wet',-22]])}],
	far_call1:[4.6,320,s=>{for(let i=0;i<14;i++)s.put('click',.1+i*lerp(.13,.055,i/14)*1.2,puff(span(500,1100),.007,5),.9-.03*i);s.put('call',1.6,cry(1.2,u=>210*(1-.4*u),u=>[[600,6,1],[1300,8,.6]],{rough:.5,air:.5}),.5);away(s,1500,{t:3.6,size:2.2});blend(s,[['click',-27],['call',-30],['wet',-23]])}],
	far_bell:[7.4,321,s=>{s.put('bell',.1,bell(196,6,.35),.9);s.put('bell',1.9,bell(196,5,.2),.45);away(s,1500,{t:3.8,size:2.3});blend(s,[['bell',-24],['wet',-27]])}],
	far_tone:[5.2,322,s=>{for(const[t,f,l]of[[.1,440,.9],[1.15,349,1.2]])for(const k of[1,1.006]){const x=samples(l);let p=0;for(let i=0;i<x.length;i++){const u=i/x.length;p+=f*k*(1-.03*u*u)/SR;x[i]=tanh(sin(TAU*p)*2)*min(1,u*20)*min(1,(1-u)*9)}s.put('horn',t,x,.4)}s.eq('horn',['hp',420,.8]).drive('horn',2);away(s,1500,{t:3.4,size:2.2});blend(s,[['horn',-29],['wet',-23]])}]}

// ---------------------------------------------------------------- making
const ALL={};for(const k in BED)ALL['bed_'+k]=['bed',BED[k]];for(const k in PT)ALL['pt_'+k]=['pt',PT[k]];for(const k in FARS)ALL[k]=['far',FARS[k]]
function render(name){
	const t0=Date.now(),[kind,[seconds,seed,build]]=ALL[name],s=new Song({bpm:60,seconds,seed});s.loop=kind!=='far';build(s)
	const m=s.bus('master');s.eq('master',['hp',kind==='bed'?70:85,.7])
	if(kind==='bed')s.eq('master',['pk',650,.6,1.5],['hs',7000,.7,-2],['lp',13500,.7])
	else for(let i=0;i<s.n;i++)m.L[i]=m.R[i]=(m.L[i]+m.R[i])*.5
	if(kind==='far'){const f=floor(.7*SR);for(let i=0;i<f;i++){const g=pow(i/f,1.5);m.L[s.n-1-i]*=g;m.R[s.n-1-i]*=g}for(let i=0;i<200;i++){m.L[i]*=i/200;m.R[i]*=i/200}}
	const want={bed:-23,pt:-20,far:-19}[kind],ceil={bed:-7,pt:-4,far:-4}[kind];let cut=0
	for(let k=0;k<3;k++){const g=db(want-lufs(m.L,m.R).all);for(let i=0;i<s.n;i++){m.L[i]*=g;m.R[i]*=g}cut=min(cut,limit(m,db(ceil)))}
	const C=kind==='bed'?2:1,f=new Float32Array(s.n*C);for(let i=0;i<s.n;i++){f[i*C]=m.L[i];if(C===2)f[i*2+1]=m.R[i]}
	fs.mkdirSync(OUT,{recursive:true});const r=spawnSync(FF,['-v','error','-y','-f','f32le','-ar',''+SR,'-ac',''+C,'-i','pipe:0','-c:a','libvorbis','-q:a',{bed:'1',pt:'2',far:'2'}[kind],path.join(OUT,name+'.ogg')],{input:Buffer.from(f.buffer)})
	if(r.status)throw new Error(''+r.stderr);console.log(`${name.padEnd(16)} ${((Date.now()-t0)/1000).toFixed(1)} s, limiter ${cut.toFixed(1)} dB`)
}
function check(names){let sum=0;for(const n of names){const f=path.join(OUT,n+'.ogg'),size=fs.statSync(f).size;sum+=size;report(n,...decode(f),!n.startsWith('far'));console.log(' '.repeat(17)+round(size/1024)+' KB')}console.log(names.length+' files, '+(sum/1048576).toFixed(2)+' MB')}

// ---------------------------------------------------------------- pictures
const crc=(()=>{const t=[];for(let n=0;n<256;n++){let c=n;for(let k=0;k<8;k++)c=c&1?0xEDB88320^c>>>1:c>>>1;t[n]=c>>>0}return b=>{let c=~0;for(const v of b)c=t[(c^v)&255]^c>>>8;return~c>>>0}})()
function png(file,w,h,rgb){const row=Buffer.alloc((w*3+1)*h);for(let y=0;y<h;y++)rgb.copy(row,y*(w*3+1)+1,y*w*3,(y+1)*w*3);const chunk=(t,d)=>{const b=Buffer.alloc(12+d.length);b.writeUInt32BE(d.length,0);b.write(t,4,'latin1');d.copy(b,8);b.writeUInt32BE(crc(b.subarray(4,8+d.length)),8+d.length);return b},head=Buffer.alloc(13);head.writeUInt32BE(w,0);head.writeUInt32BE(h,4);head[8]=8;head[9]=2
	fs.writeFileSync(file,Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',head),chunk('IDAT',zlib.deflateSync(row)),chunk('IEND',Buffer.alloc(0))]))}
function picture(file,names){
	const cols=min(4,names.length),W=380,H=150,G=6,rows=Math.ceil(names.length/cols),w=cols*(W+G),h=rows*(H+G),rgb=Buffer.alloc(w*h*3,40),N=4096
	names.forEach((name,k)=>{const[L,R]=decode(fs.existsSync(name)?name:path.join(OUT,name+'.ogg')),x0=(k%cols)*(W+G),y0=floor(k/cols)*(H+G)
		for(let x=0;x<W;x++){const at=floor(x/W*max(1,L.length-N)),re=new Float64Array(N),im=new Float64Array(N);for(let i=0;i<N;i++)re[i]=((L[at+i]||0)+(R[at+i]||0))*.5*(.5-.5*cos(TAU*i/N));fft(re,im)
			for(let y=0;y<H;y++){const a=40*pow(400,y/H)*N/SR,b=40*pow(400,(y+1)/H)*N/SR;let e=0,c=0;for(let i=max(1,floor(a));i<=min(N/2-1,max(floor(a),Math.ceil(b)-1));i++){e+=re[i]*re[i]+im[i]*im[i];c++}
				const v=clamp((10*log10(e/c/(N*N/16)+1e-14)+20*log10(a+1)*.5-10+88)/72,0,1),p=((y0+H-1-y)*w+x0+x)*3;rgb[p]=255*clamp(v*2.2-.5,0,1);rgb[p+1]=255*clamp(v*1.7-.75,0,1);rgb[p+2]=255*clamp(v<.45?v*1.6:1.25-v*1.2+max(0,v-.85)*5,0,1)}}})
	png(file,w,h,rgb);console.log(file,'\n'+Array.from({length:rows},(_,r)=>names.slice(r*cols,r*cols+cols).join(' | ')).join('\n'))
}
module.exports={ALL,OUT,picture}
if(require.main===module)main()
function main(){
	const a=process.argv.slice(2)
	if(a[0]==='check')check(a.length>1?a.slice(1):Object.keys(ALL).filter(n=>fs.existsSync(path.join(OUT,n+'.ogg'))))
	else if(a[0]==='picture')picture(a[1],a.length>2?a.slice(2):Object.keys(ALL).filter(n=>n.startsWith('bed')))
	else if(a.length===1)render(a[0])
	else{const todo=a.length?a:Object.keys(ALL);let busy=0;const next=()=>{while(busy<2&&todo.length){busy++;spawn(process.execPath,[__filename,todo.shift()],{stdio:'inherit'}).on('exit',c=>{busy--;if(c)process.exitCode=1;next()})}};next()}
}
