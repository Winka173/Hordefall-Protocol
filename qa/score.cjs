// The game's score, composed and synthesised offline. No samples, no packages.
//   node qa/score.cjs                 every piece, in parallel, into game/music/*.ogg
//   node qa/score.cjs day tense       only these
//   node qa/score.cjs check           decode the files and measure them
// Theme: D E F and a fall to A, two short notes and a long one. It opens every piece.
// day, night, tense and assault share tempo, chords and length, so they can play on top of each other.
const {spawn,spawnSync}=require('child_process'),fs=require('fs'),path=require('path'),os=require('os')
const FF=process.env.FFMPEG||path.join(process.env.LOCALAPPDATA||'','DreadveinDev/ffmpeg-python/imageio_ffmpeg/binaries/ffmpeg-win-x86_64-v9.0.2.exe')
const OUT=process.env.SCORE_DIR||path.join(__dirname,'../game/music')
const SR=44100,TAU=Math.PI*2
const {sin,cos,exp,pow,min,max,abs,tanh,floor,round,sqrt,log10}=Math
const clamp=(v,a,b)=>v<a?a:v>b?b:v
const lerp=(a,b,t)=>a+(b-a)*t
const ease=t=>{t=clamp(t,0,1);return t*t*(3-2*t)}
const db=v=>pow(10,v/20)
let seed=1
const rnd=()=>{seed=(seed+0x6D2B79F5)|0;let t=Math.imul(seed^seed>>>15,1|seed);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}
const noise=()=>rnd()*2-1
const vary=(v,by)=>v*(1+noise()*by)
const cents=c=>pow(2,c/1200)
const KEY={C:0,D:2,E:4,F:5,G:7,A:9,B:11}
// "Eb3", "C#4" to a frequency
const hz=n=>{if(typeof n==='number')return n;const m=/^([A-G])([b#]?)(-?\d)$/.exec(n);return 440*pow(2,(KEY[m[1]]+(m[2]==='#')-(m[2]==='b')+12*(+m[3]+1)-69)/12)}

// ---------------------------------------------------------------- filters
const biquad=(type,f,q=.707,g=0)=>{
	const A=pow(10,g/40),w=TAU*min(f,SR*.49)/SR,c=cos(w),s=sin(w),al=s/(2*q),r=2*sqrt(A)*al
	let b0,b1,b2,a0,a1,a2
	if(type==='lp'){b1=1-c;b0=b2=b1/2;a0=1+al;a1=-2*c;a2=1-al}
	else if(type==='hp'){b1=-1-c;b0=b2=-b1/2;a0=1+al;a1=-2*c;a2=1-al}
	else if(type==='bp'){b0=al;b1=0;b2=-al;a0=1+al;a1=-2*c;a2=1-al}
	else if(type==='pk'){b0=1+al*A;b1=a1=-2*c;b2=1-al*A;a0=1+al/A;a2=1-al/A}
	else if(type==='ls'){b0=A*((A+1)-(A-1)*c+r);b1=2*A*((A-1)-(A+1)*c);b2=A*((A+1)-(A-1)*c-r);a0=(A+1)+(A-1)*c+r;a1=-2*((A-1)+(A+1)*c);a2=(A+1)+(A-1)*c-r}
	else{b0=A*((A+1)+(A-1)*c+r);b1=-2*A*((A-1)+(A+1)*c);b2=A*((A+1)+(A-1)*c-r);a0=(A+1)-(A-1)*c+r;a1=2*((A-1)-(A+1)*c);a2=(A+1)-(A-1)*c-r}
	return[b0/a0,b1/a0,b2/a0,a1/a0,a2/a0]
}
// Runs a filter over a buffer. A loop is primed with its own end, so the join carries no step.
const run=(x,k,loop=false)=>{
	const[b0,b1,b2,a1,a2]=k,n=x.length
	let s1=0,s2=0
	if(loop)for(let i=max(0,n-SR);i<n;i++){const v=x[i],y=b0*v+s1;s1=b1*v-a1*y+s2;s2=b2*v-a2*y}
	for(let i=0;i<n;i++){const v=x[i],y=b0*v+s1;s1=b1*v-a1*y+s2;s2=b2*v-a2*y;x[i]=y}
	return x
}
const filt=(x,...list)=>{for(const k of list)run(x,biquad(...k));return x}

// ---------------------------------------------------------------- a piece
class Bus{constructor(n){this.L=new Float32Array(n);this.R=new Float32Array(n)}}
class Song{
	constructor({bpm=120,bars=0,seconds=0,seed:s}){
		seed=s;this.beat=60/bpm;this.loop=bars>0
		this.n=round((bars?bars*4*this.beat:seconds)*SR)
		this.buses={};this.kicks=[]
	}
	bus(name){return this.buses[name]||(this.buses[name]=new Bus(this.n))}
	// Adds a rendered note at a time in beats. In a loop the tail runs on into the start.
	put(name,at,note,gain=1,pan=0,late=0){
		const b=this.bus(name),n=this.n,two=Array.isArray(note),l=two?note[0]:note,r=two?note[1]:note
		const gl=gain*(two?min(1,1-pan):cos((pan+1)*Math.PI/4)*1.2),gr=gain*(two?min(1,1+pan):sin((pan+1)*Math.PI/4)*1.2)
		let p=round((at*this.beat+late)*SR)
		if(!this.loop&&p<0)p=0
		p=((p%n)+n)%n
		for(let i=0;i<l.length;i++){
			if(p>=n){if(!this.loop)break;p-=n}
			b.L[p]+=l[i]*gl;b.R[p]+=r[i]*gr;p++
		}
	}
	each(name,fn){const b=this.bus(name);b.L=fn(b.L,0)||b.L;b.R=fn(b.R,1)||b.R;return this}
	eq(name,...list){for(const k of list){const c=biquad(...k);this.each(name,x=>run(x,c,this.loop))}return this}
	gain(name,g){return this.each(name,x=>{for(let i=0;i<x.length;i++)x[i]*=g})}
	drive(name,g,mix=1){return this.each(name,x=>{for(let i=0;i<x.length;i++)x[i]=x[i]*(1-mix)+tanh(x[i]*g)/g*mix})}
	send(from,to,g){const a=this.bus(from),b=this.bus(to);for(let i=0;i<this.n;i++){b.L[i]+=a.L[i]*g;b.R[i]+=a.R[i]*g}return this}
	// Everything named steps back for each kick.
	pump(names,depth,rel=.13){
		const g=new Float32Array(this.n).fill(1)
		for(const at of this.kicks){let p=round(at*this.beat*SR);for(let i=-90;i<rel*4*SR;i++){const q=((p+i)%this.n+this.n)%this.n,v=1-depth*(i<0?1+i/90:exp(-i/(rel*SR)));if(v<g[q])g[q]=v}}
		for(const name of names)this.each(name,x=>{for(let i=0;i<x.length;i++)x[i]*=g[i]})
		return this
	}
	compress(name,{thr=-18,ratio=3,att=.012,rel=.16,knee=6,make=0,low=90}={}){
		const b=this.bus(name),n=this.n,ca=exp(-1/(att*SR)),cr=exp(-1/(rel*SR)),h=1-exp(-TAU*low/SR)
		let e=0,hl=0,hr=0,g=0
		for(let i=this.loop?-min(n,2*SR):0;i<n;i++){
			const p=i<0?i+n:i,l=b.L[p],r=b.R[p]
			hl+=(l-hl)*h;hr+=(r-hr)*h
			const v=max(abs(l-hl),abs(r-hr));e=v>e?v+(e-v)*ca:v+(e-v)*cr
			if((p&7)===0){const o=20*log10(e+1e-9)-thr;g=o<-knee/2?0:o>knee/2?-o*(1-1/ratio):-(1-1/ratio)*pow(o+knee/2,2)/(2*knee);g=db(g+make)}
			if(i>=0){b.L[p]=l*g;b.R[p]=r*g}
		}
		return this
	}
	// Slow uneven pitch of worn tape. The wobble closes on itself over the loop.
	wow(name,ms=1.6,rate=.55){
		const n=this.n,k=max(1,round(rate*n/SR)),j=max(1,round(rate*6.7*n/SR))
		return this.each(name,x=>{
			const y=new Float32Array(n),d=ms*SR/1000
			for(let i=0;i<n;i++){
				const t=i-d*(1.2+sin(TAU*k*i/n)+.08*sin(TAU*j*i/n)),q=floor(t),f=t-q,a=((q%n)+n)%n
				y[i]=(this.loop||q>=0)?x[a]*(1-f)+x[(a+1)%n]*f:0
			}
			return y
		})
	}
	echo(from,to,beats,feed=.4,g=.4,cut=2400){
		const a=this.bus(from),b=this.bus(to),n=this.n,d=round(beats*this.beat*SR),L=new Float32Array(d),R=new Float32Array(d),k=1-exp(-TAU*cut/SR)
		let p=0,l=0,r=0
		for(let i=this.loop?-min(n,d*8):0;i<n;i++){
			const q=i<0?i+n:i,ol=L[p],or=R[p];l+=(ol-l)*k;r+=(or-r)*k
			L[p]=(a.L[q]+a.R[q])*.5+r*feed;R[p]=l*(feed>0?1:0);p=(p+1)%d
			if(i>=0){b.L[q]+=ol*g;b.R[q]+=or*g*feed*1.6}
		}
		return this
	}
	// Sixteen damped delay lines behind four diffusers a side.
	hall(from,to,{t=2.8,size=1,damp=4200,low=160,pre=.022,g=1}={}){
		const a=this.bus(from),b=this.bus(to),n=this.n
		const len=[1423,1597,1777,1949,2153,2333,2539,2729,2953,3163,3371,3571,3779,3989,4211,4409].map(v=>floor(v*size)),SZ=8192*(size>1.2?2:1)*(size>2?2:1),MK=SZ-1,lines=len.map(()=>new Float32Array(SZ))
		const fall=len.map(v=>pow(10,-3*v/(t*SR))),lpf=new Float64Array(16),hpf=new Float64Array(16),kd=1-exp(-TAU*damp/SR),kl=1-exp(-TAU*low/SR)
		const dif=[[142,107,379,277],[151,113,367,269]].map(s=>s.map(v=>({b:new Float32Array(floor(v*size)+1),p:0})))
		const pr=[new Float32Array(floor(pre*SR)+1),new Float32Array(floor(pre*SR)+1)],v=new Float64Array(16),mod=len.map((_,i)=>max(1,round((.31+.07*i)*n/SR)))
		const off=new Float64Array(16)
		let pp=0,head=0
		const spread=(x,s)=>{for(let j=0;j<4;j++){const d=s[j],o=d.b[d.p],y=o-.62*x;d.b[d.p]=x+.62*y;if(++d.p===d.b.length)d.p=0;x=y}return x}
		for(let i=this.loop?-min(n,floor((t+2)*SR)):0;i<n;i++){
			const q=i<0?i+n:i
			let l=pr[0][pp],r=pr[1][pp];pr[0][pp]=a.L[q];pr[1][pp]=a.R[q];pp=(pp+1)%pr[0].length
			l=spread(l,dif[0]);r=spread(r,dif[1])
			if((q&31)===0)for(let k=0;k<16;k++)off[k]=8+7*sin(TAU*(mod[k]*q/n+k*.13))
			for(let k=0;k<16;k++){
				const line=lines[k],z=head-len[k]-off[k]+SZ*2,f0=z|0,f=z-f0,o=line[f0&MK]*(1-f)+line[(f0+1)&MK]*f
				lpf[k]+=(o-lpf[k])*kd;hpf[k]+=(lpf[k]-hpf[k])*kl;v[k]=(lpf[k]-hpf[k]*.7)*fall[k]
			}
			let ol=0,or=0
			for(let k=0;k<16;k+=4){ol+=v[k]-v[k+2];or+=v[k+1]-v[k+3]}
			for(let w=1;w<16;w<<=1)for(let k=0;k<16;k++)if((k&w)===0){const x=v[k],y=v[k|w];v[k]=x+y;v[k|w]=x-y}
			for(let k=0;k<16;k++)lines[k][head]=v[k]*.25+(k&1?r:l)*.5
			head=(head+1)&MK
			if(i>=0){b.L[q]+=ol*g;b.R[q]+=or*g}
		}
		return this
	}
	// Sets a part to a loudness, counted only while it sounds.
	level(name,want){const b=this.bus(name),l=lufs(b.L,b.R).all;return l>-90?this.gain(name,db(want-l)):this}
	mix(rows){const m=this.bus('master');for(const[name,want]of rows){const b=this.buses[name];if(!b)continue;const l=lufs(b.L,b.R).all;if(l<-90)continue;const v=db(want-l);for(let i=0;i<this.n;i++){m.L[i]+=b.L[i]*v;m.R[i]+=b.R[i]*v}}return this}
}

// ---------------------------------------------------------------- instruments, each returns one note
const samples=s=>new Float32Array(max(1,floor(s*SR)))
// Any number of bowed or blown players on one note: band-limited saws with their own tuning, drift and vibrato.
function players(note,dur,o={}){
	const{n=6,det=7,att=.6,rel=1.2,cut=1500,open=0,peak=.7,q=.6,vib=6,rate=5.4,late=.5,spread=.9,air=.02,trem=0,scoop=0,swell=0,sub=0}=o
	const f=hz(note),len=floor((dur+rel)*SR),L=new Float32Array(len),R=new Float32Array(len),env=new Float32Array(len)
	for(let i=0;i<len;i++){const t=i/SR;env[i]=(att>.05?ease(t/att):min(1,t/att))*(t>dur?pow(max(0,1-(t-dur)/rel),2):1)*(swell?1-swell+swell*sin(Math.PI*clamp(t/(dur+rel*.4),0,1)):1)}
	for(let v=0;v<n;v++){
		const pan=n>1?spread*(v/(n-1)*2-1)*(v&1?1:-1)*.98:0,gl=cos((clamp(pan,-1,1)+1)*Math.PI/4)/sqrt(n),gr=sin((clamp(pan,-1,1)+1)*Math.PI/4)/sqrt(n)
		const tune=cents(noise()*det),r1=.13+rnd()*.3,p1=rnd()*TAU,vr=rate*(1+noise()*.12),p2=rnd()*TAU,tr=trem*(1+noise()*.16),p3=rnd()*TAU,wait=floor((n>1?rnd()*.018:0)*SR),half=sub&&v%3===0?.5:1
		let ph=rnd(),inc=0,am=1
		for(let i=wait;i<len;i++){
			if(((i-wait)&31)===0){
				const t=i/SR
				inc=f*half*tune*cents(det*.55*sin(TAU*r1*t+p1)+vib*ease((t-late*.4)/max(.05,late))*sin(TAU*vr*t+p2)-scoop*exp(-t*22))/SR
				if(trem)am=.45+.55*abs(sin(Math.PI*tr*t+p3))
			}
			ph+=inc;if(ph>=1)ph-=1
			let s=2*ph-1
			if(ph<inc){const x=ph/inc;s-=x+x-x*x-1}else if(ph>1-inc){const x=(ph-1)/inc;s-=x*x+x+x+1}
			s*=am;L[i]+=s*gl;R[i]+=s*gr
		}
	}
	// one moving low-pass per side, a trace of bow or breath in it
	const st=[0,0,0,0];let a1=0,a2=0,a3=0
	for(let i=0;i<len;i++){
		if((i&31)===0){const e=env[i],c=clamp(cut*(open?(1-open)+open*pow(e,1.4)*(1+peak*exp(-i/SR*5)):1),40,16000),g=Math.tan(Math.PI*c/SR);a1=1/(1+g*(g+1/q));a2=g*a1;a3=g*a2}
		for(let c=0;c<2;c++){
			const x=c?R:L,z=c*2,v0=x[i]+noise()*air,v3=v0-st[z+1],v1=a1*st[z]+a2*v3,v2=st[z+1]+a2*st[z]+a3*v3
			st[z]=2*v1-st[z];st[z+1]=2*v2-st[z+1];x[i]=v2*env[i]
		}
	}
	return[L,R]
}
const pad=(f,d,o)=>players(f,d,{att:1.7,rel:2.6,cut:1100,air:.012,...o})
const cello=(f,d,o)=>players(f,d,{n:2,det:3,att:.16,rel:.4,cut:2300,open:.55,peak:.1,vib:13,rate:5.1,late:.7,spread:.25,air:.05,swell:.35,scoop:14,...o})
const spic=(f,v=1,o)=>players(f,.055,{n:5,det:9,att:.006,rel:.16,cut:900+3200*v,open:.7,peak:.6,vib:0,air:.35,spread:.8,...o})
const horn=(f,d,v=1,o)=>{const x=players(f,d,{n:5,det:8,att:.05,rel:.3,cut:500+2700*v,open:.85,peak:.8,vib:4,scoop:55,air:.04,spread:.7,...o});for(const s of x)for(let i=0;i<s.length;i++)s[i]=tanh(s[i]*(1+2*v))*.7;return x}
// Voices: the same players through the resonances of a mouth.
const VOWEL={oo:[[320,5,1],[780,8,.4],[2400,10,.05]],oh:[[430,5,1],[880,8,.6],[2550,11,.12]],ah:[[640,5,1],[1080,8,.7],[2650,11,.22]]}
function choir(f,d,vowel='oh',o){
	const x=players(f,d,{n:8,det:13,att:1.1,rel:1.8,cut:5200,vib:19,rate:5.2,late:.8,air:.06,...o})
	return x.map(s=>{const y=new Float32Array(s.length);for(const[c,q,g]of VOWEL[vowel]){const z=run(Float32Array.from(s),biquad('bp',c,q));for(let i=0;i<y.length;i++)y[i]+=z[i]*g*2.2}return y})
}
// A struck or bowed solid: a list of [ratio, level, decay rate].
function modes(f,len,list,det=0){
	const x=samples(len)
	for(const[r,g,d]of list){
		const w=f*r*(1+noise()*det);if(w>15000)continue
		const c=2*cos(TAU*w/SR),fall=exp(-d/SR);let y1=0,y2=-sin(TAU*w/SR),e=g
		for(let i=0;i<x.length;i++){const y=c*y1-y2;y2=y1;y1=y;x[i]+=y*e;e*=fall}
	}
	return x
}
const click=(x,at,len,g,cut,q=.7)=>{const b=biquad('bp',cut,q),n=floor(len*SR*5),y=new Float32Array(min(n,x.length-at));for(let i=0;i<y.length;i++)y[i]=noise()*exp(-i/(len*SR));run(y,b);for(let i=0;i<y.length;i++)x[at+i]+=y[i]*g*2;return x}
// Upright piano with a strip of felt: soft hammer, stretched partials, two strings that beat.
function piano(note,dur,v=.6,o={}){
	const f=hz(note),{tone=1,rel=.35,bell=0}=o,len=min(dur,9)+rel,two=[],B=.00022*pow(f/200,1.1)
	for(const side of[-1,1]){
		const list=[]
		for(let n=1;n<=18;n++){
			const h=f*n;if(h>8500)break
			const g=abs(sin(Math.PI*n*.118))*pow(n,-.55)*exp(-h/((620+1500*v)*tone))
			const d=(.42+f/900)*(1+.16*n)
			for(const k of[-1,1])list.push([n*sqrt(1+B*n*n)*cents(k*.55+side*.35+noise()*.3),g*.7,d*(k>0?2.6:.8)])
		}
		if(bell)list.push([3.93,.1*bell,3.5],[8.2,.05*bell,7])
		const x=modes(f,len,list)
		click(x,0,.006,.16*v,900*tone,.8);click(x,0,.02,.12*v,170,1.2)
		for(let i=0;i<x.length;i++){const t=i/SR;x[i]*=min(1,t/.0022)*(t>len-rel?pow((len-t)/rel,2):1)}
		two.push(x)
	}
	// hammer and strings lean a little to one side
	return two
}
// Plucked string: a delay line that loses its high partials. Mute is the heel of the hand.
function pluck(note,dur,v=.7,o={}){
	const{bright=.5,mute=0,where=.17,rel=.12,sustain=1,twin=1.4}=o,f=hz(note),len=samples(dur+rel),out=len
	for(let s=0;s<(twin?2:1);s++){
		const w=f*cents(s?twin:-twin*.4),per=SR/w,damp=clamp(.5-.42*bright+mute*.3,.04,.5),dly=per-damp-1,di=floor(dly-.2),fr=dly-di,ap=(1-fr)/(1+fr)
		const line=new Float32Array(di+1),t60=mute?lerp(.7,.16,mute):sustain*lerp(9,2.2,clamp(f/700,0,1)),g=pow(10,-3/(t60*w))
		const src=new Float32Array(di+1),k=1-exp(-TAU*(700+7000*v*bright+500)/SR);let z=0,zz=0
		for(let i=0;i<=di;i++){z+=(noise()-z)*k;src[i]=z}
		const pk=max(1,floor(di*where));for(let i=0;i<=di;i++)line[i]=(src[i]-src[(i-pk+di+1)%(di+1)])*.9
		let p=0,x1=0,ax=0,ay=0
		for(let i=0;i<out.length;i++){
			const x=line[p],y=g*((1-damp)*x+damp*x1);x1=x
			const a=ap*y+ax-ap*ay;ax=y;ay=a;line[p]=a;p=p===di?0:p+1
			out[i]+=x*(s?.55:.8)*v
		}
	}
	for(let i=0;i<40;i++)out[i]*=i/40
	for(let i=0;i<out.length;i++){const t=i/SR;if(t>dur)out[i]*=pow(max(0,1-(t-dur)/rel),2)}
	return out
}
const guitar=(f,d,v,o)=>{const x=pluck(f,d,v,{bright:.55,...o});click(x,0,.0015,.2*v,2600,.8);return x}
// Bowed metal and glass: slow partials that swell one after another.
function bowed(note,dur,o={}){
	const{list=[[1,1],[2.76,.5],[5.4,.28],[8.93,.12]],bend=0,att=.45}=o,f=hz(note),len=floor(dur*SR),L=new Float32Array(len),R=new Float32Array(len)
	for(const[r,g]of list)for(const k of[-1,1]){
		const w=f*r*cents(k*(2+3*rnd()));if(w>12000)continue
		const top=clamp(att+noise()*.18,.12,.85),p=.4+rnd()*1.4,pan=clamp(.5+k*.35*rnd(),0,1);let ph=rnd()*TAU
		for(let i=0;i<len;i++){const x=i/len;ph+=TAU*w*(bend?cents(bend*sin(TAU*.7*x+r)):1)/SR;const e=(x<top?ease(x/top):ease((1-x)/(1-top)))*(1+.3*sin(TAU*p*i/SR+r)),s=sin(ph)*e*g*.5;L[i]+=s*(1-pan);R[i]+=s*pan}
	}
	return[L,R]
}
// ---- drums, tuned to D, F and A so that no skin fights a chord
function drum(f,o={}){
	const{len=1.1,drop=.28,fall=26,body=5.5,stick=.5,cut=900,skin=1,knock=.35}=o,x=samples(len),M=[[1,1,1],[1.59,.5*skin,1.7],[2.14,.32*skin,2.2],[2.3,.2*skin,2.6],[2.92,.14*skin,3.2],[3.6,.08*skin,4]]
	for(const[r,g,d]of M){let ph=0;const w=f*r*(1+noise()*.006);for(let i=0;i<x.length;i++){const t=i/SR;ph+=TAU*w*(1+drop*exp(-t*fall))/SR;x[i]+=sin(ph)*g*exp(-t*body*d)}}
	click(x,0,.011,stick*2.6,cut,.6);click(x,0,.004,stick*1.7,cut*3.2,.6)
	if(knock){let ph=0;for(let i=0;i<SR*.12;i++){const t=i/SR;ph+=TAU*(250+190*exp(-t*70))/SR;x[i]+=sin(ph)*knock*exp(-t*42)}}
	for(let i=0;i<x.length;i++)x[i]=tanh(x[i]*1.25)*min(1,i/20)*min(1,(x.length-i)/2000)
	return x
}
const kick=(v=1)=>{const x=samples(.5);let ph=0;for(let i=0;i<x.length;i++){const t=i/SR;ph+=TAU*(55+110*exp(-t*38)+190*exp(-t*210))/SR;x[i]=sin(ph)*exp(-t*11)*1.1}
	click(x,0,.004,3.4*v,3600,.6);click(x,0,.012,1.7*v,480,.7);for(let i=0;i<x.length;i++)x[i]=tanh(x[i]*1.7)*min(1,i/12)*min(1,(x.length-i)/1500);return x}
function snare(v=1,o={}){
	const{len=.42,f=146.8,wires=1}=o,x=samples(len);let a=0,b=0
	for(let i=0;i<x.length;i++){const t=i/SR,bend=1+.5*exp(-t*60);a+=TAU*f*bend/SR;b+=TAU*f*1.78*bend/SR;x[i]=(sin(a)*.5*exp(-t*19)+sin(b)*.34*exp(-t*24))*(.6+.4*v)}
	const w=samples(len);for(let i=0;i<w.length;i++){const t=i/SR;w[i]=noise()*(exp(-t*(15-3*v))*.62+exp(-t*95)*.8)*wires}
	filt(w,['hp',1300-400*v,.7],['pk',4800,.8,5],['lp',7000+4500*v,.7])
	click(x,0,.002,1.8*v,2600,.6)
	for(let i=0;i<x.length;i++)x[i]=tanh((x[i]+w[i]*1.9)*1.4)*min(1,(x.length-i)/1200)
	return x
}
const METAL=[205.3,304.4,369.6,522.7,540,800]
function plate(len,fall,o={}){
	const{high=6500,top=14000,ring=.5,scale=1.7}=o,two=[]
	for(let c=0;c<2;c++){
		const x=samples(len),ph=METAL.map(()=>rnd()),w=METAL.map(v=>v*scale*(1+noise()*.02)/SR)
		for(let i=0;i<x.length;i++){let s=0;for(let k=0;k<6;k++){ph[k]+=w[k];if(ph[k]>=1)ph[k]-=1;s+=ph[k]<.5?1:-1}const t=i/SR;x[i]=(s*.16*ring+noise()*.55)*(exp(-t*fall)+.8*exp(-t*fall*6))*min(1,i/16)*min(1,(x.length-i)/900)}
		two.push(filt(x,['hp',high,.7],['hp',high*.7,.6],['lp',top,.6]))
	}
	return two
}
const hat=(open=0,v=1)=>plate(open?.34:.075,open?11:62,{high:5600+1800*(1-v),ring:.7})
const crash=(len=3.2)=>plate(len,1.9,{high:2300,top:12500,ring:.34,scale:2.6})
const ride=()=>{const x=plate(1.1,4.2,{high:4200,ring:.8,scale:2.1}),b=modes(1,1.1,[[3150,.22,7],[4730,.13,9],[2210,.08,8]],.01);for(const s of x)for(let i=0;i<s.length;i++)s[i]=s[i]*.5+b[i];return x}
const flip=x=>x.map(s=>Float32Array.from(s).reverse())
// A cymbal rolled from nothing. It ends on the beat it is written for.
const swellof=(len,o={})=>{const x=plate(len,.001,{high:1500,top:11000,ring:.25,scale:2.3,...o});for(const s of x)for(let i=0;i<s.length;i++){const t=i/s.length;s[i]*=pow(t,2.6)*(t>.985?(1-t)/.015:1)}return x}
const rise=(len,a=300,b=5200)=>[0,1].map(()=>{const x=samples(len);let s1=0,s2=0;for(let i=0;i<x.length;i++){const t=i/x.length,f=a*pow(b/a,t*t),g=Math.tan(Math.PI*f/SR),k=.35,a1=1/(1+g*(g+k)),v3=noise()-s2,v1=a1*s1+g*a1*v3,v2=s2+g*v1;s1=2*v1-s1;s2=2*v2-s2;x[i]=v1*pow(t,1.7)*(t>.985?(1-t)/.015:1)*.5}return x})
const breath=(len,f)=>{const x=samples(len);for(let i=0;i<x.length;i++)x[i]=noise();filt(x,['bp',f,1.6],['hp',f*.5,.7]);const p=rnd()*9;for(let i=0;i<x.length;i++){const t=i/x.length;x[i]*=pow(sin(Math.PI*t),2)*(.7+.3*sin(t*31+p))}return x}
const anvil=(f=620)=>{const x=modes(f,1.3,[[1,.5,5],[1.51,.42,6],[2.34,.5,7.5],[2.96,.4,9],[4.1,.36,12],[5.43,.26,16],[6.8,.2,20],[8.9,.12,28]],.012);click(x,0,.004,.6,3000,.6);return x}
// Sheet metal and chain, the sound of a yard rather than a stage.
const scrapof=(f=190)=>{const x=modes(f,.9,[[1,.6,9],[1.37,.5,10],[1.93,.5,8],[2.71,.45,12],[3.3,.35,13],[4.87,.3,17],[6.1,.25,22]],.03);click(x,0,.012,.8,1700,.5);click(x,floor(.021*SR),.01,.4,2400,.6);for(let i=0;i<x.length;i++)x[i]=tanh(x[i]*1.6);return x}
const boom=(f=36,len=3)=>{const x=samples(len);let ph=0;for(let i=0;i<x.length;i++){const t=i/SR;ph+=TAU*(f+70*exp(-t*9))/SR;x[i]=tanh(sin(ph)*2.2)*exp(-t*1.7)*.8*min(1,i/40)}filt(x,['lp',420,.7]);click(x,0,.03,.8,240,.6);click(x,0,.01,.5,1300,.5);for(let i=0;i<x.length;i++)x[i]*=min(1,(x.length-i)/6000);return x}

// Four-fold oversampled valve stages, then a closed-back cabinet.
const TAPS=(()=>{const n=48,h=new Float64Array(n);let s=0;for(let i=0;i<n;i++){const t=i-(n-1)/2,w=.42-.5*cos(TAU*i/(n-1))+.08*cos(2*TAU*i/(n-1));h[i]=(t===0?1:sin(Math.PI*t*.23)/(Math.PI*t*.23))*w;s+=h[i]}return h.map(v=>v/s)})()
function amp(x,loop,gain=7,tone={}){
	const{scoop=-3,bite=3,cut=4900,low=4,gate=.5}=tone,y=new Float32Array(x.length),n=x.length
	run(x,biquad('hp',95,.7),loop);run(x,biquad('pk',780,.7,3),loop)
	let e=0;for(let i=0;i<n;i+=3)e+=x[i]*x[i];const norm=.2/sqrt(e/n*3+1e-9)
	const up=new Float64Array(24),buf=new Float64Array(96),shut=gate*.2;let q=0,u=0,last=0,env=0,g=0
	for(let i=loop?-SR:0;i<n;i++){
		const p=i<0?i+n:i,v0=x[p]*norm,a=abs(v0);up[u]=up[u+12]=v0;u=u===11?0:u+1
		// the gate keeps the rests between muted notes black
		env=a>env?env+(a-env)*.2:env*.9994;const want=env>shut?1:pow(env/shut,2);g+=(want-g)*(want>g?.05:.002)
		for(let s=0;s<4;s++){
			let v=0;for(let k=0;k<12;k++)v+=up[u+11-k]*TAPS[k*4+s]
			v=tanh(v*4*gain);last+=(v-last)*.52
			const w=last*1.5+.16;buf[q]=buf[q+48]=(w>0?tanh(w):tanh(w*1.25)*.86)-.155;q=q===47?0:q+1
		}
		if(i>=0){let v=0;for(let k=0;k<48;k++)v+=buf[q+47-k]*TAPS[k];y[i]=v*g}
	}
	for(const k of[['hp',68,.8],['pk',125,.9,low],['pk',430,.9,scoop],['pk',2400,1,bite],['lp',cut,.75],['lp',cut*1.15,.8]])run(y,biquad(...k),loop)
	return y
}

// ---------------------------------------------------------------- harmony shared by the field pieces
const SCALE=['D','E','F','G','A','Bb','C']
// v a voicing, m the theme's figure on that chord: up, up, up and a fall
const CH={
	Dm:{r:'D',v:['D3','A3','D4','F4'],m:['D4','E4','F4','A3']},Bb:{r:'Bb',v:['D3','Bb3','D4','F4'],m:['Bb3','C4','D4','F3']},
	Gm:{r:'G',v:['D3','Bb3','D4','G4'],m:['G3','A3','Bb3','D3']},As:{r:'A',v:['E3','A3','D4','E4'],m:['A3','Bb3','D4','E3']},
	A:{r:'A',v:['E3','A3','C#4','E4'],m:['A3','Bb3','C#4','E3']},F:{r:'F',v:['C3','A3','C4','F4'],m:['F4','G4','A4','C4']},
	C:{r:'C',v:['C3','G3','C4','E4'],m:['C4','D4','E4','G3']},Eb:{r:'Eb',v:['Eb3','Bb3','Eb4','G4'],m:['Eb4','F4','G4','Bb3']}}
const LOW={D:'D2',Bb:'Bb1',G:'G1',A:'A1',F:'F1',C:'C2',Eb:'Eb2'}
// One chord every two bars, 48 bars at 120: statement, answer, and a bare last third.
const ROAD='Dm Dm Bb Bb Gm Gm As A | F C Dm Bb Gm Dm Eb A | Dm Dm Bb Gm Eb Eb As A'.replace(/\|/g,'').split(/\s+/)
const FIELD={bpm:120,bars:48}
// [beat, note, beats, level]
const THEME=[[0,'D4',1,.62],[1,'E4',1,.6],[2,'F4',4,.8],[6,'A3',9,.66],[16,'D4',1,.62],[17,'E4',1,.62],[18,'F4',4,.8],[22,'Bb4',4,.84],[26,'A4',6,.7],
	[32,'G4',1,.62],[33,'A4',1,.64],[34,'Bb4',4,.86],[38,'D4',9,.62],[48,'G4',1,.66],[49,'F4',1,.6],[50,'E4',4,.76],[54,'D4',2,.55],[56,'C#4',7,.66]]
const ANSWER=[[0,'F4',1,.6],[1,'G4',1,.64],[2,'A4',4,.84],[6,'C4',2,.56],[8,'E4',1,.6],[9,'F4',1,.62],[10,'G4',4,.8],[14,'C4',2,.55],[16,'D4',1,.6],[17,'E4',1,.62],[18,'F4',4,.84],[22,'A4',2,.7],[24,'Bb4',4,.86],[28,'A4',2,.7],[30,'F4',2,.62],
	[32,'G4',1,.62],[33,'A4',1,.66],[34,'Bb4',4,.92],[38,'G4',2,.66],[40,'A4',3,.8],[43,'F4',5,.7],[48,'G4',4,.86],[52,'Bb4',4,.8],[56,'A4',4,.76],[60,'E4',2,.62],[62,'C#4',2,.58]]
const oct=(n,k)=>n.replace(/-?\d$/,d=>+d+k)
const human=(ms=9)=>noise()*ms/1000

function exploration(s,night){
	const at=(from,rows,fn)=>{for(const[b,n,d,v]of rows)fn(from+b,n,d,v)}
	ROAD.forEach((c,i)=>{
		const h=CH[c],t=i*8,sec=floor(i/8),hold=8*s.beat
		// a slow bed that breathes with the chord, darker by night
		h.v.forEach((n,k)=>{
			if(night){if(k!==3||sec===1)s.put('pad',t,pad(n,hold,{n:5,att:2.4,rel:3.4,cut:520+140*sin(i*1.7)+(sec===1?260:0),vib:3,swell:.4}),.15*(k===3?.7:1),noise()*.3)}
			else s.put('pad',t,pad(n,hold,{n:6,att:1.8,rel:3,cut:[900,1350,820][sec]+180*sin(i*2.1),swell:.3}),(sec===2&&k===3?.07:.13),noise()*.2)
		})
		// the ground note moves only when the chord does
		if(i===0||ROAD[i-1]!==c)s.put('low',t,players(LOW[h.r],hold*(ROAD[i+1]===c?2:1)-.4,{n:3,det:4,att:1.4,rel:2,cut:night?210:260,vib:0,air:.01,spread:.4}),night?.34:.26)
	})
	if(!night){
		// A lone steel-string guitar carries the theme, the felt piano answers it.
		at(0,THEME,(b,n,d,v)=>s.put('gtr',b,guitar(n,d*s.beat+1.4,vary(v,.07),{bright:.5}),.62,-.22,human(12)))
		ROAD.slice(0,8).forEach((c,i)=>{const h=CH[c],t=i*8;[[0,oct(h.v[0],h.r==='D'?0:0),.4],[3,h.v[1],.3],[5,h.v[2],.27],[6.5,h.v[1],.22]].forEach(([b,n,v],k)=>{if(i%2===0?k<2:k>0)s.put('gtr',t+b,guitar(n,3.2,vary(v,.12),{bright:.36,where:.24}),.5,-.3,human(16))})
			s.put('gtr',t,guitar(oct(LOW[h.r],h.r==='F'?1:0),4.5,.42,{bright:.3}),.55,-.25,human(10))})
		;[[10,'A4',3],[12.5,'D5',5],[28,'D5',2],[30,'C5',4],[42,'G4',2],[44,'F4',5],[60,'E5',3]].forEach(([b,n,d])=>s.put('pno',b,piano(n,d*s.beat+1.2,.34),.5,.24,human(14)))
		// The answer: cello over broken piano chords.
		at(64,ANSWER,(b,n,d,v)=>s.put('solo',b,cello(oct(n,-1),d*s.beat*1.02,{att:d<2?.09:.2}),.3*v,.12,human(10)))
		ROAD.slice(8,16).forEach((c,i)=>{const h=CH[c],t=64+i*8,v=h.v;s.put('pno',t,piano(LOW[h.r],4.2,.4),.5,-.05,human());[v[1],v[2],v[3],v[2],oct(v[1],1),v[3],v[2]].forEach((n,k)=>s.put('pno',t+1+k,piano(n,1.5,vary(.24+.05*(k%3===0),.2)),.44,.2+.1*(k%2),human(13)))
			if(i%2)s.put('gtr',t+4,guitar(v[3],3,.3,{bright:.5}),.42,-.34,human(14))})
		// The bare third: fragments with room around them.
		;[[128,'D4',1],[129,'E4',1],[130,'F4',5],[139,'A3',6],[162,'G4',1],[163,'F4',1],[164,'Eb4',7],[178,'D4',1],[179,'E4',4]].forEach(([b,n,d])=>s.put('pno',b,piano(n,d*s.beat+2,.4),.56,.1,human(12)))
		;[[144,'D4',1],[145,'E4',1],[146,'F4',4],[150,'Bb4',6],[184,'C#4',6],[188,'A3',5]].forEach(([b,n,d])=>s.put('gtr',b,guitar(n,d*s.beat+2,.5,{bright:.42}),.6,-.2,human(12)))
		for(const[b,n,d]of[[136,'A4',7],[152,'D5',7],[168,'Bb4',7],[184,'E4',7]])s.put('air',b,players(n,d*s.beat,{n:4,det:5,att:1.6,rel:2.4,cut:2600,vib:9,swell:.6,air:.1}),.05,.3)
	}else{
		// By night the theme is only remembered: single high notes, far apart, over bowed metal.
		;[[0,'D5',2,.36],[1.5,'E5',2,.32],[3,'F5',6,.42],[11,'A4',6,.34],[34,'G4',2,.34],[35.5,'A4',2,.32],[37,'Bb4',7,.4],[52,'G5',1.5,.3],[53.5,'F5',1.5,.28],[55,'E5',7,.36],
			[80,'D5',2,.32],[81.5,'E5',2,.32],[83,'F5',6,.42],[88,'Bb4',6,.32],[112,'G4',5,.36],[116,'Eb5',5,.3],[121,'C#5',6,.34],[130,'D4',2,.4],[131.5,'E4',2,.38],[133,'F4',7,.46],[141,'A3',7,.38],[164,'Eb4',7,.4],[170,'D4',6,.34],[185,'C#5',6,.3]]
			.forEach(([b,n,d,v])=>s.put('pno',b,piano(n,d*s.beat+2.6,v,{bell:.6,tone:.85}),.62,sin(b)*.4,human(20)))
		ROAD.forEach((c,i)=>{const h=CH[c],t=i*8
			if(i%2===0)s.put('metal',t+(i%4?2:.5),bowed(oct(h.v[2],i%4?1:0),7.4+rnd()*2,{bend:c==='Eb'?22:9}),.105,sin(i*2.3)*.5)
			if(i%3===1)s.put('metal',t+3,bowed(oct(h.v[3],1),6.5,{list:[[1,.8],[1.007,.6],[2.01,.3],[3.4,.16]],att:.7}),.055,-sin(i)*.6)})
		for(const[b,n,d]of[[64,'A3',8],[72,'G3',8],[80,'F3',8],[88,'D3',7],[96,'G3',8],[104,'A3',7],[112,'G3',8],[120,'E3',7]])s.put('choir',b,choir(n,d*s.beat,'oo',{att:1.8,rel:2.6}),.2,noise()*.2)
		for(const[b,n,d]of[[16,'D3',6],[22,'F3',7],[56,'A2',7],[130,'D3',6],[148,'Bb2',9],[160,'Eb3',14],[178,'E3',10]])s.put('solo',b,cello(n,d*s.beat,{att:.9,rel:1.4,vib:7,cut:1300,swell:.7,air:.12}),.17,.25)
		for(let i=0;i<12;i++)s.put('air',i*16+rnd()*5,breath(9+rnd()*4,[2100,3300,1500,4600][i%4]),1,sin(i*2.6)*.7)
		// a door somewhere, a pipe, a very low heartbeat of the ground
		for(const[b,f,g]of[[14,233,.05],[46,311,.04],[77,196,.05],[110,277,.045],[158,175,.055],[175,233,.04]])s.put('metal',b,scrapof(f),g,sin(b*1.3)*.7)
		for(const b of[8,40,72,104,136,168])s.put('low',b,boom(37,3.4),.2)
	}
}

// Low pulse, small drums and a string figure made of the theme's own notes.
function tension(s){
	const tk=[0,1,2,3].map(k=>drum(73.4*(1+k*.006),{len:1,stick:.32,cut:620,knock:.3})),sm=[0,1,2,3].map(k=>drum([146.8,146.8,110,174.6][k],{len:.5,body:9,stick:.5,cut:1100,knock:.2})),sh=[0,1,2,3,4].map(()=>plate(.07,55,{high:5200,top:11000,ring:.1})),tick=[0,1,2].map(k=>filt(modes(1900+k*210,.12,[[1,.5,60],[2.3,.4,80],[3.9,.3,110]]),['hp',900,.7]))
	const any=a=>a[floor(rnd()*a.length)]
	ROAD.forEach((c,i)=>{
		const h=CH[c],t=i*8,sec=floor(i/8),last=i%4===3
		// bass pulse in eighths, accents 3+3+2, heard on a phone through its upper partials
		for(let k=0;k<16;k++){
			const acc=[1,.45,.5,.9,.45,.5,.8,.5][k%8]*(sec===2&&i<20?.8:1)
			const x=players(oct(LOW[h.r],h.r==='F'?1:0),.13,{n:2,det:5,att:.004,rel:.12,cut:620+900*acc,open:.8,peak:1,vib:0,spread:.3,air:.02});for(const y of x)for(let j=0;j<y.length;j++)y[j]=tanh(y[j]*2.6)*.6
			s.put('pulse',t+k*.5,x,.42*acc,0,human(3))
		}
		// strings: eighths first, then sixteenths, then a held tremolo
		const fig=[0,1,2,3,0,1,2,0,3,0,1,2,3,2,1,0],steps=sec===1?32:16,len=8/steps
		if(sec<2||i>=20)for(let k=0;k<steps;k++){
			const deg=fig[k%16],n=h.m[deg],acc=(k%8===0||k%8===3||k%8===6)?1:.52,swellto=.75+.25*sin(Math.PI*(k/steps))
			s.put('ost',t+k*len,spic(n,acc*.8*swellto),.36*acc*swellto,-.25,human(6))
			if(sec===1&&k%2===0||i>=6&&i<8||i>=22)s.put('ost',t+k*len,spic(oct(n,1),acc*.7),.2*acc*swellto,.4,human(8))
		}
		if(sec===2||i%4>1)[h.v[2],h.v[3]].forEach((n,k)=>s.put('trem',t,players(oct(n,sec===2?1:0),8*s.beat-.3,{n:7,det:12,att:sec===2?1.8:2.6,rel:.7,cut:2400,vib:0,trem:12.5,air:.12,swell:sec===2?.5:.85}),sec===2?.09:.055,k?.3:-.3))
		// drums
		const pat=[[0,1],[1.5,.55],[3,.8],[4,.9],[5.5,.5],[6.5,.45],[7,.75]]
		for(const[b,v]of pat)if(sec!==2||i>19||b===0||b===4)s.put('drums',t+b,any(tk),.5*vary(v,.1),noise()*.12,human(5))
		if(sec!==2)for(let k=0;k<16;k++)if([2,5,7,10,13,15].includes(k)||last&&k>11)s.put('drums',t+k*.5,any(sm),.2*(last&&k>11?.8+.12*(k-11):vary(.8,.25)),k%2?.45:-.4,human(6))
		for(let k=0;k<(sec===1?32:16);k++){const w=sec===1?.25:.5,g=(k%4===2?1:.5)*vary(1,.25);s.put('hats',t+k*w,any(sh),.13*g,.35,human(5))}
		for(let k=0;k<8;k++)s.put('hats',t+k,tick[k%3===0?0:1+k%2],(sec===2?.12:.06)*(k%2?.7:1),-.5,human(2))
		if(last)s.put('fx',t+8-4,swellof(4*s.beat),.17)
		if(i%8===7)for(let k=0;k<8;k++)s.put('drums',t+6+k*.25,any(sm),.2+.045*k,.5-k*.13,human(4))
	})
	// celli say the theme underneath, once a loop
	THEME.forEach(([b,n,d,v])=>{if(b>=32)s.put('low',b,cello(oct(n,-2),d*s.beat*.96,{n:4,det:7,cut:1500,spread:.5}),.2*v,-.1)})
	for(const[b,f]of[[0,'D2'],[64,'F2'],[128,'D2'],[160,'Eb2']])s.put('low',b,horn(f,3.2,.22,{att:.6,rel:1.6,n:4}),.22)
}

// Riffs: C a ringing power chord, 0 the muted root, 2 3 5 scale steps above it, - lets it ring.
const degree=(root,k)=>{const f=hz(root),near=SCALE.map(n=>root[0]==='A'&&n==='C'?'C#':root[0]==='E'&&n==='E'?'Eb':n).flatMap(n=>[0,1,2,3].map(o=>hz(n+o))).filter(v=>v>f*1.01).sort((a,b)=>a-b);return k<=1?f:near[k-2]}
function riff(s,at,root,text,o={}){
	const{step=.25,gain=1,v=1}=o
	for(let k=0;k<text.length;k++){
		const c=text[k];if(c==='.'||c==='-')continue
		let ring=1;while(text[k+ring]==='-')ring++
		const held=c==='C'||ring>1,base=/\d/.test(c)&&c!=='0'?degree(root,+c):hz(root),dur=ring*step*s.beat*(held?.97:.8)
		for(const side of['gl','gr']){
			const say=held?[1,1.4983,2]:[1,1.4983],late=human(4)+(side==='gr'?.004:0)
			for(const r of say)s.put(side,at+k*step,pluck(base*r*cents(noise()*3+(side==='gr'?5:-4)),dur,vary(v*(held?1:.8),.08),{mute:held?0:.7,bright:.85,rel:.025,twin:0,where:.11}),(r===1?1:.72)*gain,0,late)
		}
		const b=pluck(base*(base>75?.5:1),dur,.95,{bright:.75,rel:.03,twin:0,mute:held?0:.35})
		s.put('bass',at+k*step,b,1*gain,0,human(2))
	}
}
function kit(s,o={}){
	const set={k:[0,1,2,3].map(()=>kick(vary(1,.1))),s:[0,1,2,3].map(()=>snare(vary(1,.1),{f:vary(146.8,.01)})),g:[0,1,2].map(()=>snare(.35,{len:.2})),h:[0,1,2,3,4].map(()=>hat(0,vary(.8,.2))),o:[0,1].map(()=>hat(1)),
		c:[crash(3.4),crash(2.8)],r:[ride(),ride()],t:[drum(110,{len:.7,body:7,stick:.7,cut:1500}),drum(87.3,{len:.8,body:6,stick:.7,cut:1300}),drum(73.4,{len:1,body:5,stick:.7,cut:1100})],
		b:[0,1,2].map(k=>drum(55*(1+k*.006),{len:1.2,body:5.5,stick:.75,cut:800,knock:.55})),a:[anvil(587),anvil(698)],m:[scrapof(174.6),scrapof(220),scrapof(146.8)]}
	const pick=k=>set[k][floor(rnd()*set[k].length)]
	const hit=(at,k,v=1,pan=0)=>{
		const[bus,g]={k:['kick',1],s:['snare',1.15],g:['snare',.4],h:['cym',.3],o:['cym',.3],c:['cym',.5],r:['cym',.32],t:['toms',.62],b:['big',.62],a:['scrap',.2],m:['scrap',.34]}[k[0]]
		const x=k[1]!==undefined?set[k[0]][+k[1]]:pick(k[0])
		s.put(bus,at,x,g*vary(v,.06),pan||(k[0]==='b'?noise()*.55:k[0]==='s'?-.06:0),k[0]==='k'?human(1.5):human(4));if(k[0]==='k')s.kicks.push(at)
	}
	// "x" hit, "o" half, "." rest
	const row=(at,k,text,step=.25,pan=0,v=1)=>{for(let i=0;i<text.length;i++)if(text[i]!=='.')hit(at+i*step,k,v*(text[i]==='o'?.5:1),pan)}
	// a fall down the toms over the last beats of a phrase
	const fill=(at,n=8,v=1)=>{for(let i=0;i<n;i++){const k=floor(i/n*3);hit(at+i*.25,i%4===0?'s':'t'+k,v*(.7+.3*i/n),.5-k*.5)}hit(at,'k',.9);hit(at+n*.125,'k',.9)}
	return{hit,row,fill}
}
const stab=(s,at,notes,d,v=1,o={})=>notes.forEach((n,k)=>s.put('brass',at,horn(n,d*s.beat,v,o),.26,[-.3,.3,0,-.5,.5][k%5],human(8)))
const voiced=(c,top=0)=>{const h=CH[c];return[oct(LOW[h.r],h.r==='F'?1:0),...h.v.slice(0,3).map(n=>oct(n,0)),...(top?[oct(h.v[3],0)]:[])]}

function assault(s){
	const d=kit(s)
	const R={a:'C-00C-00C-0023-0',b:'C-00C-0000C-5-3-',c:'000C-000C-00C-C-',d:'0000C-000000C-3-',e:'C---..C---..C---',f:'C-------C---C-C-',g:'00C-00C-00C-0000'}
	ROAD.forEach((c,i)=>{
		const h=CH[c],t=i*8,sec=floor(i/8),root=h.r==='F'?'F2':LOW[h.r],last=i%4===3,turn=i%8===7
		const pair=sec===0?(i%2?['a','b']:['a','a']):sec===1?(i%2?['c','d']:['c','g']):i<20?['f','f']:['g','d']
		const stop=i===7||i===15
		riff(s,t,root,R[pair[0]]);riff(s,t+4,root,stop?'C-C-....C-C-0000':R[pair[1]])
		for(let b=0;b<2;b++){
			const u=t+b*4,end=b===1
			if(stop&&end){d.row(u,'k','x.x.....x.x.xxxx');d.row(u,'s','..x.......x.....');d.row(u,'b','x.x.....x.x.....');d.row(u,'a','......x.........',.25,.5,.7);continue}
			if(sec===0){
				d.row(u,'k','x..x..x.x.x...x.');d.row(u,'s','....x.......x...');d.row(u,'g','.......o.o.....o',.25,.1,.6)
				d.row(u,'h','x.o.x.o.x.o.x.o.',.25,.35);d.row(u,'b',b?'x.....x...x.....':'x.........x..x..',.25,0,.8)
			}else if(sec===1){
				d.row(u,'k',end?'xx.xx.xx.x.xxxxx':'xx.x..xxx.xx..x.',.25,0,.94);d.row(u,'s','....x..o....x.o.');d.row(u,'r','x...x...x...x...',.25,.35);d.row(u,'h','..x...x...x...x.',.25,-.3,.8)
				d.row(u,'b','x.......x..x....',.25,0,.75)
			}else if(i<20){
				// half time: everything lands together and leaves a hole
				d.row(u,'k',end?'x.....x.......xx':'x.........x.x...');d.row(u,'s','........x.......',.25,0,1.1);d.row(u,'b',end?'x..x..x.xxx.x.x.':'x.....x...x...x.',.25,0,1);d.row(u,'o','x...x...x...x...',.25,.35,.7)
				d.row(u,'m','............x..x',.25,-.5,.8)
			}else{
				d.row(u,'k','x...x...x...x...');d.row(u,'h','x.x.x.x.x.x.x.x.',.25,.35);d.row(u,'b','x..x..x.x..x..x.',.25,0,.85)
				const w=(i-20)*4+b*2;for(let k=0;k<16;k++)if(i>=22||k%2===0)d.hit(u+k*.25,k%4===0?'s':'g',.35+.075*w+.02*k)
			}
			if(i%2===0&&!b)d.row(u,'m','..............x.',.25,.5,.8)
		}
		if(i%4===0){d.hit(t,'c0',1,-.2);d.hit(t,'k');s.put('big',t,boom(38,2.4),.5)}
		else if(i%2===0)d.hit(t,'c1',.6,.35)
		if(last)d.fill(t+6,8,turn?1.1:.9)
		if(turn)s.put('fx',t,rise(8*s.beat),.3)
		if(last)s.put('fx',t+4,swellof(4*s.beat),.22)
		if(i%4===1)d.hit(t+6,'a',.9,.45)
	})
	// Brass: the theme's rhythm as an order. Two short, one long.
	const call=(t,c,v=1)=>{const n=voiced(c,1);stab(s,t,n,.36,v);stab(s,t+1,n,.36,v);stab(s,t+2,n,2.6,v,{rel:.5})}
	for(const i of[2,6,8,10,12,14])call(i*8,ROAD[i],i>7?.95:.8)
	// The answer, sung by horns over the second third.
	ANSWER.forEach(([b,n,dd,v])=>s.put('brass',64+b,horn(oct(n,0),dd*s.beat*.94,.45*v+.25,{att:.07,n:6}),.3,.1,human(8)))
	// Low blasts in the half-time bars.
	for(const[b,n]of[[128,'D2'],[136,'D2'],[144,'Bb1'],[152,'G1']]){stab(s,b,[n,oct(n,1),degreeName(n)],3.2,1,{rel:1.1,att:.03,n:7,det:14});}
	for(let i=20;i<24;i++){const h=CH[ROAD[i]];for(let k=0;k<4;k++)stab(s,i*8+k*2,[oct(h.v[1],0),oct(h.v[2],0),oct(h.v[3],0)],.4,.45+.06*k+.08*(i-20))}
}
const degreeName=n=>({D:'A',Bb:'F',G:'D',A:'E',F:'C',C:'G',Eb:'Bb'})[n.replace(/\d/,'')]+(+n.slice(-1)+(/^(D|C|Eb)/.test(n)?0:1))

// The Alpha: 150 beats, a flat second and a tritone in place of the sad sixth.
function alpha(s){
	const d=kit(s)
	// 8 riff | 8 with the theme in brass | 8 climbing | 8 half time with voices | 4 build | 8 everything
	const A=['C-0000C-0000b-a-','C-0000C-00t-g-f-'],B=['00C-00C-00C-b-a-','C-C-000000t-t-g-'],TONE={a:'D2',b:'Eb2',t:'Ab2',g:'G2',f:'F2',c:'C2'}
	const play=(at,text,root='D2',v=1)=>{let u=text.replace(/[abtgfc]/g,'.');riff(s,at,root,u.replace(/\.-/g,'..'),{v});for(let k=0;k<text.length;k++)if(TONE[text[k]]){const m=hz(TONE[text[k]])*hz(root)/hz('D2');riff(s,at+k*.25,m,'C-',{v})}}
	const drive=(u,n,o={})=>{
		d.row(u,'k',o.k||(n%2?'x.xxx.xxx.xxxxxx':'x.xxx.xxx.xxx.x.'),.25,0,.95);d.row(u,'s','....x.......x...');d.row(u,o.c||'h','x...x...x...x...',.25,.35);d.row(u,'h','..x...x...x...x.',.25,.3,.6)
		d.row(u,'b',n%2?'x.....x...x...x.':'x.......x..x....',.25,0,.8)
	}
	const M=[[0,'D3',1],[1,'Eb3',1],[2,'F3',5],[7,'Ab2',1],[8,'D3',1],[9,'Eb3',1],[10,'F3',3],[13,'Ab3',1],[14,'G3',2],[16,'D3',1],[17,'Eb3',1],[18,'F3',4],[22,'Bb3',2],[24,'Ab3',2],[26,'G3',2],[28,'F3',2],[30,'Eb3',2]]
	const theme=(at,k,v)=>M.forEach(([b,n,x])=>{s.put('brass',at+b,horn(oct(n,k),x*s.beat*.92,v,{n:7,det:11}),.34,-.1,human(7));s.put('brass',at+b,horn(oct(n,k-1),x*s.beat*.92,v*.9,{n:5,det:9}),.3,.15,human(7))})
	for(let b=0;b<44;b++){
		const t=b*4,phrase=b%8
		if(b===15||b===23||b===43){const w=b===43?'C-C-..C-C-..0000':'C-C-....C-C-....';riff(s,t,b===43?'A1':'D2',w);d.row(t,'k',w.replace(/-/g,'.').replace(/[C0]/g,'x'));d.row(t,'s',w.replace(/C-C-/g,'..x.').replace(/[-0]/g,'.'));d.row(t,'b','x.......x...x.x.');if(b!==43)d.row(t,'a','......x.......x.',.25,.5,.7)}
		else if(b<8){play(t,A[b%2]);drive(t,b);if(phrase===0||phrase===4)d.hit(t,'c0',1,-.2)}
		else if(b<16){play(t,b%4===3?B[1]:A[0]);drive(t,b,{c:'r'});if(b%2===0)d.hit(t,'c1',.7,.3)}
		else if(b<24){const root=['D2','D2','F2','F2','G2','G2','Ab2','A2'][phrase];play(t,B[b%2],root);drive(t,b,{k:'xxxxxxxxxxxxxxxx',c:'r'});if(b%2===0)d.hit(t,'c1',.8,-.3);d.row(t,'m','......x.......x.',.25,.5,.8)}
		else if(b<32){
			const root=['D2','D2','Bb1','Bb1','Eb2','Eb2','Ab1','A1'][phrase]
			riff(s,t,root,b%2?'C-----C-0000C-0-':'C-------------0-');d.row(t,'k',b%2?'x.....x.x.....x.':'x.........x.....');d.row(t,'s','........x.......',.25,0,1.1);d.row(t,'b',b%2?'x..x..x.x.xxx.xx':'x.....x...x..x..',.25,0,1);d.row(t,'o','x...x...x...x...',.25,.3,.7);d.row(t,'m','....x.......x...',.25,-.5,.7)
			if(b%2===0){d.hit(t,'c0',.9);s.put('big',t,boom(37,2.6),.55)}
		}else if(b<36){
			const q=b-32;d.row(t,'b','x..x..x.x..x..x.',.25,0,.8+.06*q);for(let k=0;k<16;k++)if(q>1||k%2===0)d.hit(t+k*.25,k%4===0?'s':'g',.4+.1*q+.02*k)
			riff(s,t,['D2','Eb2','F2','Ab2'][q],q===3?'C-C-C-C-C-C-C-C-':'0000000000000000',{v:.8+.06*q});d.row(t,'k',q>1?'x.x.x.x.x.x.x.x.':'x...x...x...x...')
		}else{play(t,b%4===3?B[1]:A[b%2]);drive(t,b,{k:b%2?'xxxxxxxxxxxxxxxx':undefined,c:'r'});if(b%2===0)d.hit(t,'c0',.9,b%4?.3:-.3);d.row(t,'a','....x.......x...',.25,.5,.35)}
		if(phrase===7&&b<32||b===43)d.fill(t+2,8,1.1)
		if([7,15,23,43].includes(b))s.put('fx',t,swellof(4*s.beat),.24)
	}
	s.put('fx',31.5*4,rise(18*s.beat,200,6000),.34)
	theme(32,0,.85);theme(144,1,1)
	// voices over the half-time bars, with the flat second pulling at them
	for(const[b,n,x]of[[96,'D4',8],[96,'A3',8],[104,'D4',8],[104,'Bb3',8],[112,'Eb4',8],[112,'Bb3',8],[120,'D4',4],[120,'Ab3',4],[124,'C#4',4],[124,'A3',4]])s.put('choir',b,choir(n,x*s.beat,'ah',{att:.25,rel:.9}),.42,noise()*.3)
	for(const[b,n,x]of[[144,'D4',8],[152,'F4',8],[160,'F4',6],[166,'Bb4',2],[168,'Ab4',2],[170,'G4',2],[172,'F4',2],[174,'Eb4',2]])for(const k of[0,-1])s.put('choir',b,choir(oct(n,k),x*s.beat*.95,'ah',{att:.12,rel:.5}),.3)
	for(let b=24;b<32;b+=2)stab(s,b*4,[['D2','D3','A3'],['Bb1','F3','D3'],['Eb2','Bb2','G3'],['Ab1','Eb3','D3']][(b-24)/2],3,1,{rel:.8,att:.03,n:7,det:13})
	// racing strings above riff and climb
	for(let b=16;b<36;b++){if(b>=24&&b<32)continue;const r=b<24?['D','D','F','F','G','G','Ab','A'][b-16]:['D','Eb','F','Ab'][b-32],f=hz(r+'4');for(let k=0;k<16;k++)s.put('ost',b*4+k*.25,spic(f*[1,1.0595,1.1892,1.0595][k%4]*(k%8>5?.75:1),k%4===0?.9:.55),k%4===0?.34:.2,k%2?.4:-.4,human(4))}
	for(const[b,v]of[[0,1],[4,.8],[36,1],[40,.8]])stab(s,b*4,['D2','D3','Ab3'],1.4,v,{rel:.6,n:6})
}

// Menu: the whole theme. Piano alone, then cello and strings, then everybody, and back to one piano.
function title(s){
	const W='Dm Bb Gm A | F C Dm Bb | Dm Bb Gm A'.replace(/\|/g,'').split(/\s+/),U=.5
	const say=(from,rows,fn)=>rows.forEach(([b,n,d,v])=>fn(from+b*U,n,d*U*s.beat,v))
	const arp=(t,c,v,up=0)=>{const h=CH[c],q=h.v;s.put('pno',t,piano(oct(LOW[h.r],h.r==='F'?1:0),5.5,v+.1),.5,-.1,human());[0,1,2,3,2,1,3,2,1,2,3,2,1,2,1].forEach((k,j)=>{if(j%2===0||v>.24)s.put('pno',t+.5+j*.5,piano(oct(q[k],up),1.9,vary(v*(j%4===1?1.15:.9),.14)),.42,-.25+.1*k,human(12))})}
	say(0,THEME,(b,n,d,v)=>s.put('pno',b,piano(n,d+1.6,v*.85),.72,.15,human(14)))
	for(let i=0;i<4;i++){const c=W[i],h=CH[c];s.put('pno',i*8,piano(oct(LOW[h.r],0),6.5,.36),.5,-.1);if(i)arp(i*8,c,.17);else[h.v[1],h.v[2]].forEach((n,k)=>s.put('pno',4+k*1.5,piano(n,3.5,.24),.45,-.2))
		h.v.forEach((n,k)=>s.put('pad',i*8,pad(n,8*s.beat,{att:3,rel:3.4,cut:620+110*i,swell:.4}),.09+.012*i,k%2?.2:-.2))}
	// second verse, over F C Dm Bb, then Gm Dm Eb A in half the time
	const V=[...ANSWER.filter(r=>r[0]<32)]
	say(32,V,(b,n,d,v)=>{s.put('solo',b,cello(oct(n,-1),d*1.04,{att:d<1?.09:.2}),.34*v,.1,human(9));if(d>1.2)s.put('solo',b,cello(oct(n,0),d,{att:.4,cut:3000,n:4,det:8,spread:.9}),.09*v,-.2)})
	for(let i=0;i<4;i++){const c=W[4+i],t=32+i*4;const h=CH[c];s.put('pno',t,piano(oct(LOW[h.r],h.r==='F'?1:0),3.6,.4),.5,-.1);[1,2,3,2,3,2,1].forEach((k,j)=>s.put('pno',t+.5+j*.5,piano(h.v[k],1.7,vary(.24,.14)),.42,-.25+.12*k,human(11)));h.v.forEach((n,k)=>s.put('pad',t,pad(n,4*s.beat,{att:1.2,rel:2,cut:1250}),.13,k%2?.3:-.3));s.put('low',t,players(LOW[h.r],4*s.beat-.2,{n:4,att:.7,rel:1.2,cut:420,vib:3}),.32)}
	say(48,ANSWER.filter(r=>r[0]>=32).map(r=>[r[0]-32,...r.slice(1)]),(b,n,d,v)=>{s.put('solo',b,cello(n,d*1.03,{att:.14,n:3,det:5,cut:2800}),.27*v,.1,human(9));s.put('brass',b,horn(oct(n,-1),d*.96,.28+.1*v,{att:.14,rel:.5}),.24*v,-.15)})
	;['Gm','Dm','Eb','A'].forEach((c,i)=>{const h=CH[c],t=48+i*4;h.v.forEach((n,k)=>s.put('pad',t,pad(n,4*s.beat,{att:1,rel:1.8,cut:1500+150*i,n:7}),.15,k%2?.35:-.35));s.put('low',t,players(LOW[h.r],4*s.beat-.2,{n:4,att:.5,rel:1.2,cut:480,vib:3}),.36);arp4(t,h)})
	function arp4(t,h){[0,1,2,3,2,3,1,2].forEach((k,j)=>s.put('pno',t+j*.5,piano(h.v[k],1.6,vary(.3,.12)),.42,-.25+.12*k,human(10)))}
	// the theme in full, over slow drums
	say(64,THEME,(b,n,d,v)=>{const w=b<88?1:.55;s.put('brass',b,horn(n,d*.97,.42+.2*v,{att:.1,rel:.6,n:6}),.33*v*w,.1,human(8));s.put('solo',b,cello(oct(n,1),d*1.03,{att:.14,n:6,det:9,cut:3400,spread:1}),.2*v*w,-.1,human(9));if(b>=88)s.put('pno',b,piano(n,d+1.5,v*.8),.6,.15,human(10))})
	const tk=[0,1,2].map(k=>drum(73.4*(1+k*.006),{len:1.6,body:3.6,stick:.4,cut:600}))
	for(let i=0;i<4;i++){const c=W[8+i],h=CH[c],t=64+i*8,g=i===3?.62:1
		h.v.forEach((n,k)=>s.put('pad',t,pad(n,8*s.beat,{att:.9,rel:3,cut:(i===3?1000:1900),n:7}),.16*g,k%2?.4:-.4));s.put('low',t,players(LOW[h.r],8*s.beat-.2,{n:4,att:.4,rel:1.6,cut:520,vib:3}),.4*g)
		if(i<3){[h.v[1],h.v[2],oct(h.v[1],1)].forEach((n,k)=>s.put('choir',t,choir(n,8*s.beat-.3,'oh'),.2,[-.4,.4,0][k]));for(const[b,v]of[[0,1],[1.5,.4],[3,.55],[4,.8],[6,.5],[7,.45],[7.5,.55]])s.put('big',t+b,tk[floor(rnd()*3)],.5*v,noise()*.2,human(7))
			for(let j=0;j<16;j++)s.put('ost',t+j*.5,spic(h.m[[0,1,2,3,0,2,1,3][j%8]],j%4===0?.8:.5),(j%4===0?.2:.12),-.3,human(7))}
		else arp(t,c,.2)}
	s.put('fx',60,swellof(4*s.beat),.2);s.put('fx',64,crash(4.5),.16);s.put('big',64,boom(37,3.6),.45);s.put('fx',84,swellof(4*s.beat),.12)
}

// ---------------------------------------------------------------- mixdown
// name: [setup, compose, mix, loudness, true peak ceiling]
const HISS=(s,g)=>{const b=s.bus('hiss');for(let i=0;i<s.n;i++){b.L[i]=noise()*g;b.R[i]=noise()*g}s.eq('hiss',['hp',900,.7],['lp',7500,.6])}
const BODY=[['hp',62,.7],['pk',280,1.4,3],['pk',620,1.6,-2.5],['pk',1250,1.5,2.5],['pk',2700,1.2,3],['hs',7000,.7,-5]]
const quiet=(s,night)=>{
	s.eq('pad',['hp',130,.7],['pk',330,.9,-2],['hs',5000,.7,-3]);s.eq('low',['hp',34,.7],['pk',190,.8,3])
	s.eq('gtr',['hp',85,.7],['pk',112,2.2,2.5],['pk',215,2,3],['pk',430,1.4,-2],['pk',2900,.9,2.5]).eq('pno',['hp',70,.7],['pk',260,.9,-1.5],['pk',1900,.8,1.5],['lp',6800,.6]).eq('solo',...BODY)
	s.wow('pno',1.1,.5).compress('gtr',{thr:-22,ratio:2.5,make:2}).compress('pno',{thr:-24,ratio:2.2,make:2})
	s.send('gtr','rev',.3).send('pno','rev',night?.85:.42).send('solo','rev',.55).send('pad','rev',.35).send('air','rev',.8).send('metal','rev',.9).send('choir','rev',.7)
	s.echo('gtr','rev',1.5,.42,.2).echo('pno','rev',1.5,.5,night?.4:.18)
	s.hall('rev','wet',night?{t:5.2,size:1.35,damp:3000,pre:.035,g:.8}:{t:3.2,size:1.1,damp:4300,pre:.026,g:.75}).eq('wet',['hp',150,.7])
	HISS(s,.0035)
	s.mix(night?[['pad',-27],['low',-31],['pno',-20],['metal',-26.5],['choir',-26],['solo',-24],['air',-42],['wet',-23.5],['hiss',-55]]:[['pad',-27.5],['low',-29],['gtr',-20],['pno',-20.5],['solo',-20],['air',-33],['wet',-25.5],['hiss',-55]])
	s.eq('master',['hp',30,.7],['pk',240,.8,-1],['hs',3800,.6,night?4:3.5]).level('master',-18).compress('master',{thr:-18,ratio:1.7,att:.03,rel:.3}).drive('master',1.1)
}
const heavy=(s,o={})=>{
	const{room=1.5,riffs=-18.5,horns=-19}=o
	if(s.buses.gl){
		// two different takes, hard left and right
		const l=amp(mono(s.bus('gl')),s.loop,5),r=amp(mono(s.bus('gr')),s.loop,4.4,{scoop:-2,bite:4,cut:5200})
		const g=s.bus('gtrs');for(let i=0;i<s.n;i++){g.L[i]=l[i]*.92+r[i]*.12;g.R[i]=r[i]*.92+l[i]*.12}
		const b=s.bus('bass'),low=mono(b),dirt=amp(Float32Array.from(low),s.loop,4,{scoop:0,bite:3,cut:3200,low:0,gate:.2});run(low,biquad('lp',260,.7),s.loop)
		for(let i=0;i<s.n;i++)b.L[i]=b.R[i]=tanh(low[i]*1.8)*.62+dirt[i]*.34
		s.eq('gtrs',['pk',300,1,-2],['pk',1700,.8,2]).compress('bass',{thr:-14,ratio:4,low:30})
		s.pump(['bass'],.6,.09).pump(['gtrs'],.22,.08)
	}
	s.eq('kick',['pk',60,1,2],['pk',300,1,-4],['pk',3600,.9,4]).eq('snare',['hp',120,.7],['pk',210,1.2,3],['pk',5200,.8,2]).eq('brass',['hp',75,.7],['pk',420,.9,-2],['pk',1500,.8,2.5]).eq('ost',['hp',170,.7],['pk',1300,.9,2],['pk',3000,.9,2]).eq('big',['hp',52,.7],['pk',165,1,3])
	for(const[n,g]of[['kick',1],['snare',1],['cym',1],['toms',1],['big',1],['scrap',1]])if(s.buses[n])s.send(n,'drums',g)
	s.eq('drums',['ls',80,.7,-4.5],['pk',1900,.6,3.5]).level('drums',-15).compress('drums',{thr:-9,ratio:3,att:.022,rel:.1}).drive('drums',1.1)
	s.send('snare','room',.4).send('toms','room',.35).send('big','room',.4).send('scrap','room',.5).send('cym','room',.12).send('kick','room',.06)
	s.send('brass','rev',.42).send('choir','rev',.7).send('ost','rev',.35).send('scrap','rev',.3).send('fx','rev',.3).send('big','rev',.12)
	s.hall('room','wet',{t:room*.75,size:.62,damp:6000,pre:.004,g:.6,low:220}).hall('rev','wet',{t:2.4,size:1.1,damp:4200,pre:.02,g:.75}).eq('wet',['hp',180,.7])
	s.pump(['wet','brass','choir'],.2,.1)
	s.mix([['drums',-14],['bass',-20.5],['gtrs',riffs],['brass',horns],['choir',-20],['ost',-22.5],['fx',-26],['wet',-25]])
	s.eq('master',['hp',32,.7],['pk',260,.8,-1.5],['hs',7000,.7,1.5]).level('master',-14).compress('master',{thr:-9,ratio:2,att:.025,rel:.14}).drive('master',1)
}
const mono=b=>{const x=new Float32Array(b.L.length);for(let i=0;i<x.length;i++)x[i]=(b.L[i]+b.R[i])*.6;return x}
const PIECES={
	day:[{...FIELD,seed:11},s=>exploration(s,false),s=>quiet(s,false),-18,-6.5],
	night:[{...FIELD,seed:23},s=>exploration(s,true),s=>quiet(s,true),-18.5,-6],
	tense:[{...FIELD,seed:37},tension,s=>{
		s.eq('pulse',['hp',45,.7],['pk',240,.9,2],['pk',900,.8,2]).eq('ost',['hp',150,.7],['pk',1300,.9,2.5],['pk',3100,1,2.5]).eq('trem',['hp',300,.7]).eq('low',...BODY).eq('drums',['hp',48,.7],['ls',90,.7,-4],['pk',200,.9,3],['hs',1200,.7,3])
		s.level('drums',-20).compress('drums',{thr:-15,ratio:2.5}).send('ost','rev',.3).send('trem','rev',.5).send('drums','rev',.18).send('hats','rev',.15).send('low','rev',.4).send('fx','rev',.4)
		s.hall('rev','wet',{t:2.2,size:.95,damp:4600,pre:.018,g:.75}).eq('wet',['hp',190,.7])
		s.mix([['pulse',-24.5],['ost',-21],['trem',-27],['drums',-22],['hats',-32],['low',-27],['fx',-30],['wet',-27]]).eq('master',['hp',38,.7],['pk',300,.8,-1],['hs',4500,.7,2.5]).level('master',-18).compress('master',{thr:-14,ratio:2})},-20.5,-9.5],
	assault:[{...FIELD,seed:53},assault,s=>heavy(s),-17.8,-7.5],
	alpha:[{bpm:150,bars:44,seed:71},alpha,s=>heavy(s,{riffs:-18.5}),-15,-1.6],
	menu:[{bpm:72,bars:24,seed:97},title,s=>{
		s.eq('pad',['hp',120,.7],['pk',330,.9,-2]).eq('solo',...BODY).eq('pno',['hp',60,.7],['pk',260,.9,-1.5],['pk',2100,.8,2],['lp',7600,.6]).eq('brass',['hp',80,.7],['pk',420,.9,-2]).eq('low',['hp',34,.7],['pk',180,.8,2]).eq('ost',['hp',180,.7],['pk',1800,.9,2])
		s.wow('pno',.8,.45).compress('pno',{thr:-23,ratio:2.4,make:2})
		s.send('pno','rev',.4).send('solo','rev',.5).send('pad','rev',.3).send('brass','rev',.5).send('choir','rev',.6).send('ost','rev',.4).send('big','rev',.3).send('fx','rev',.4)
		s.hall('rev','wet',{t:3.6,size:1.2,damp:4300,pre:.03,g:.75}).eq('wet',['hp',150,.7]);HISS(s,.003)
		s.mix([['pno',-18.5],['pad',-25],['solo',-19.5],['low',-25],['brass',-21],['choir',-25],['ost',-26],['big',-23],['fx',-28],['wet',-24.5],['hiss',-56]])
		s.eq('master',['hp',30,.7],['pk',250,.8,-1],['hs',3600,.6,5]).level('master',-17).compress('master',{thr:-15,ratio:1.8,att:.03,rel:.3})},-17,-1.6],
	// Stings. "arrives" and "begins" end on a downbeat: 3.2 s and 2 s.
	sting_alpha:[{bpm:150,seconds:5.2,seed:113},s=>{
		s.put('fx',0,rise(3.2,160,6500),.55);s.put('fx',1.6,swellof(3.2-1.6*.4),.3)
		for(const[b,n,v]of[[0,['D2','D3','A3'],1],[4,['Eb2','Eb3','Bb3'],1],[6,['Ab2','Ab3','D3'],1]]){stab(s,b,n,b===0?3.2:1.7,v,{n:8,det:15,att:.02,rel:.35});s.put('big',b,boom(38,2),.8);s.put('scrap',b,scrapof(146.8),.4,.3)}
		const k=kit(s);for(const[b,v]of[[6,.7],[6.5,.75],[7,.85],[7.25,.9],[7.5,.95],[7.75,1]])k.hit(b,'b',v);k.hit(8,'c0',1);k.hit(8,'k');k.hit(8,'b',1.1);s.put('big',8,boom(36,2),.9)},s=>heavy(s,{horns:-13}),-14,-2.6],
	sting_assault:[{bpm:120,seconds:4.6,seed:127},s=>{
		s.put('fx',0,rise(2,220,5200),.4);s.put('fx',0,swellof(2),.34);const k=kit(s);for(const[b,v]of[[0,1],[1,.6],[2,.8],[2.5,.7],[3,.85],[3.25,.8],[3.5,.95],[3.75,1]])k.hit(b,'b',v)
		for(const b of[0,1])stab(s,b,['D2','D3','A3'],.4,.75);stab(s,2,['D2','D3','A3','D4'],2,.9,{rel:.9,att:.05});k.hit(4,'c0');k.hit(4,'k');s.put('big',4,boom(37,2.4),.9)},s=>heavy(s,{horns:-15}),-15,-2.2],
	sting_survived:[{bpm:80,seconds:5.6,seed:131},s=>{
		s.put('big',0,boom(36,3),.7);s.put('fx',0,crash(3.6),.22)
		for(const[b,n,d]of[[0,'D2',1.6],[2,'Bb1',2.6]])s.put('low',b,players(n,d,{n:4,att:.2,rel:1.6,cut:420}),.4);[['D3','A3','F4'],['D3','F3','Bb3','C4']].forEach((c,i)=>c.forEach((n,k)=>s.put('pad',i*2,pad(n,i?2:1.3,{att:.4,rel:1.8,cut:1500}),.17,k%2?.4:-.4)))
		for(const[b,n,d,v]of[[.25,'F4',.5,.6],[.75,'E4',.5,.56],[1.25,'D4',1,.62],[2,'A3',.5,.5],[2.5,'Bb3',3,.6]]){s.put('solo',b,cello(n,d*.75,{rel:1}),.32*v);s.put('pno',b,piano(n,3,v),.6,.1)}},null,-17,-1.6],
	sting_clear:[{bpm:92,seconds:6,seed:139},s=>{
		// the theme, and for once it rises: D E F, A, then the major third
		for(const[b,n,d,v]of[[0,'D4',.5,.7],[.5,'E4',.5,.7],[1,'F4',1.4,.85],[2.5,'A4',.5,.8],[3,'C5',1,.85],[4,'D5',3.4,1]]){s.put('brass',b,horn(oct(n,-1),d*.64,.5*v+.1,{att:.06,rel:.7,n:6}),.42*v);s.put('solo',b,cello(n,d*.65,{n:5,det:8,cut:3200,rel:.8,spread:1}),.2*v);s.put('pno',b,piano(n,2.4,v*.8),.42,.1)}
		;[[0,['D2','A3','D4','F4'],1.6],[2.5,['Bb1','F3','Bb3','D4'],.4],[3,['C2','G3','C4','E4'],.6],[4,['D2','A3','D4','F#4','A4'],1.7]].forEach(([b,c,d])=>c.forEach((n,k)=>s.put(k?'pad':'low',b,pad(n,d,{att:.18,rel:1.5,cut:k?2000:600,n:7}),k?.17:.5,k%2?.4:-.4)))
		s.put('fx',2.7,swellof(1.3*s.beat),.3);s.put('fx',4,crash(2.6),.26);for(const[b,v]of[[0,.8],[3,.6],[3.5,.7],[3.75,.8],[4,1]])s.put('big',b,drum(62,{len:1.6,body:3.6,stick:.5}),.6*v)},null,-15.5,-1.6],
	sting_death:[{bpm:60,seconds:6.4,seed:149},s=>{
		s.put('big',0,boom(33,3.6),.8);s.put('scrap',0,scrapof(120),.14)
		for(const[b,n,v]of[[.15,'F4',.6],[1.05,'E4',.52],[2.05,'D4',.56],[3.4,'A3',.44]]){s.put('pno',b,piano(n,4,v,{tone:.8}),.8,.1);s.put('pno',b+.02,piano(oct(n,-2),4,v*.7),.4)}
		for(const[n,d]of[['D3',3.6],['Ab3',2],['Eb3',1.6]])s.put('pad',0,players(n,d,{n:7,det:16,att:.05,rel:2,cut:1100,trem:0}),.17);s.put('solo',2,cello('D3',2.2,{rel:1.6,att:.5}),.24);s.put('metal',1.2,bowed('D5',4.6,{bend:-60}),.07);s.put('low',0,players('D2',3.8,{n:4,att:.1,rel:2,cut:300}),.45)},null,-17.5,-1.6],
	sting_find:[{bpm:120,seconds:3.4,seed:151},s=>{
		for(const[b,n,v]of[[0,'D5',.6],[.25,'E5',.62],[.5,'F5',.7],[1,'A5',.8],[1.5,'D6',.72]]){s.put('pno',b,piano(n,2.2,v,{bell:1.6,tone:1.5}),.62,b*.3-.2);s.put('metal',b,modes(hz(n),1.8,[[1,.5,2.4],[2.76,.22,5],[5.4,.1,9]]),.2*v,.3-b*.3)}
		for(const n of['D3','A3','D4','E4','A4'])s.put('pad',0,pad(n,1.3,{att:.3,rel:1.6,cut:2100}),.12)},null,-17,-1.6]}
const small=s=>{
	s.eq('pad',['hp',90,.7]).eq('solo',...BODY).eq('brass',['hp',75,.7],['pk',420,.9,-2]);for(const[n,g]of[['pno',.45],['pad',.35],['solo',.5],['brass',.45],['metal',.6],['big',.25],['scrap',.5],['fx',.3]])if(s.buses[n])s.send(n,'rev',g)
	s.hall('rev','wet',{t:3,size:1.1,damp:4600,g:.8}).eq('wet',['hp',150,.7]);s.mix([['pno',-18],['pad',-22],['solo',-19],['brass',-17.5],['low',-23],['metal',-24],['big',-20],['scrap',-24],['fx',-24],['wet',-22]])
	s.eq('master',['hp',32,.7],['hs',4000,.6,3]).level('master',-16).compress('master',{thr:-13,ratio:2,att:.03,rel:.2})
}
// ---------------------------------------------------------------- measuring
const KW=[[1.53512485958697,-2.69169618940638,1.19839281085285,-1.69065929318241,.73248077421585],[1,-2,1,-1.99004745483398,.99007225036621]]
// BS.1770: K-weighted, gated. Coefficients are for 48 kHz, near enough at 44.1 (under .1 dB here).
function lufs(L,R){
	const sq=[L,R].map(x=>{const y=Float32Array.from(x);for(const k of KW)run(y,k);return y}),h=floor(.1*SR),blocks=[]
	for(let i=0;i+4*h<=L.length;i+=h){let e=0;for(const y of sq)for(let j=i;j<i+4*h;j++)e+=y[j]*y[j];blocks.push(e/(4*h))}
	const mean=a=>a.reduce((p,c)=>p+c,0)/max(1,a.length),lv=e=>-.691+10*log10(e+1e-12)
	const a=blocks.filter(e=>lv(e)>-70),g=lv(mean(a))-10
	return{all:lv(mean(a.filter(e=>lv(e)>g))),short:blocks.map(lv)}
}
const PEAK=(()=>{const rows=[];for(let s=0;s<4;s++){const r=[];for(let k=-6;k<6;k++){const t=k+s/4,w=.5+.5*cos(Math.PI*t/6.5);r.push((abs(t)<1e-9?1:sin(Math.PI*t)/(Math.PI*t))*w)}rows.push(r)}return rows})()
function peaks(L,R){const n=L.length,p=new Float32Array(n);for(const x of[L,R])for(let i=0;i<n;i++){let m=abs(x[i]);if(m>.2)for(let s=1;s<4;s++){let v=0;const r=PEAK[s];for(let k=0;k<12;k++)v+=x[(i-(k-6)+n)%n]*r[k];v=abs(v);if(v>m)m=v}if(m>p[i])p[i]=m}return p}
// Look-ahead limiter on the true peak, circular for loops.
function limit(b,ceil){
	const n=b.L.length,p=peaks(b.L,b.R),w=floor(.004*SR),need=new Float32Array(n),g=new Float32Array(n);let most=1
	for(let i=0;i<n;i++)need[i]=p[i]>ceil?ceil/p[i]:1
	const hold=new Float32Array(n),dq=[];let head=0
	for(let i=0;i<n+2*w;i++){const v=need[i%n];while(dq.length>head&&dq[dq.length-1][1]>=v)dq.pop();dq.push([i,v]);while(dq[head][0]<=i-2*w)head++;if(i>=w)hold[(i-w)%n]=dq[head][1];if(head>4096){dq.splice(0,head);head=0}}
	let e=1;const rel=1-exp(-1/(.09*SR));for(let i=-min(n,SR);i<n;i++){const q=(i+n)%n,v=hold[q];e=v<e?v:e+(v-e)*rel;if(i>=0)g[i]=min(e,v)}
	let sum=0;for(let i=-w;i<0;i++)sum+=g[(i+n)%n];for(let i=0;i<n;i++){sum+=g[(i)%n]-g[(i-w+n)%n];const v=min(sum/w,need[i]);b.L[i]*=v;b.R[i]*=v;if(v<most)most=v}
	return 20*log10(most)
}
function fft(re,im){const n=re.length;for(let i=1,j=0;i<n;i++){let k=n>>1;for(;j&k;k>>=1)j^=k;j^=k;if(i<j){[re[i],re[j]]=[re[j],re[i]];[im[i],im[j]]=[im[j],im[i]]}}
	for(let l=2;l<=n;l<<=1){const w=-TAU/l,h=l>>1;for(let k=0;k<h;k++){const c=cos(w*k),s=sin(w*k);for(let i=k;i<n;i+=l){const j=i+h,a=re[j]*c-im[j]*s,b=re[j]*s+im[j]*c;re[j]=re[i]-a;im[j]=im[i]-b;re[i]+=a;im[i]+=b}}}}
function octaves(L,R){const N=8192,out=new Float64Array(10);for(let i=0;i+N<=L.length;i+=N*2){const re=new Float64Array(N),im=new Float64Array(N);for(let k=0;k<N;k++)re[k]=(L[i+k]+R[i+k])*.5*(.5-.5*cos(TAU*k/N));fft(re,im);for(let k=2;k<N/2;k++){const o=floor(Math.log2(k*SR/N/22));if(o>=0&&o<10)out[o]+=re[k]*re[k]+im[k]*im[k]}}const t=out.reduce((a,b)=>a+b);return[...out].map(v=>round(10*log10(v/t+1e-9)))}
function punch(L,R){const x=new Float32Array(L.length);for(let i=0;i<x.length;i++)x[i]=L[i]+R[i];run(x,biquad('hp',200,.7));const h=441,e=[];for(let i=0;i+h<=x.length;i+=h){let s=0;for(let j=i;j<i+h;j++)s+=x[j]*x[j];e.push(s)}e.sort((a,b)=>a-b);return 10*log10(e[floor(e.length*.95)]/(e[floor(e.length*.3)]+1e-12))}
function report(name,L,R,loop){
	const n=L.length,l=lufs(L,R),p=peaks(L,R);let pk=0,ll=0,rr=0,lr=0,dl=0,dr=0
	for(let i=0;i<n;i++){if(p[i]>pk)pk=p[i];ll+=L[i]*L[i];rr+=R[i]*R[i];lr+=L[i]*R[i];dl+=L[i];dr+=R[i]}
	// the join, against the ordinary step from sample to sample around it
	let seam='';if(loop){const at=x=>{let m=0,k=0;for(let i=1;i<SR/2;i++){m+=pow(x[i]-x[i-1],2)+pow(x[n-i]-x[n-i-1],2);k+=2}return abs(x[0]-x[n-1])/sqrt(m/k+1e-12)};const e=(a,b)=>{let s=0;for(let i=a;i<b;i++)s+=L[i]*L[i]+R[i]*R[i];return 10*log10(s/(b-a)+1e-12)};seam=` join ${max(at(L),at(R)).toFixed(2)}x step, ${(e(0,2205)-e(n-2205,n)).toFixed(1)} dB`}
	const hush=l.short.filter(v=>v<l.all-22).length*.1
	const quart=[0,1,2,3,4,5].map(k=>{const a=l.short.slice(k*l.short.length/6,(k+1)*l.short.length/6);return round(10*log10(a.reduce((s,v)=>s+pow(10,v/10),0)/a.length))})
	console.log(`${name.padEnd(16)} ${(n/SR).toFixed(3)} s ${n}  ${l.all.toFixed(1)} LUFS  tp ${(20*log10(pk)).toFixed(1)}  corr ${(lr/sqrt(ll*rr)).toFixed(2)}  punch ${punch(L,R).toFixed(1)}  dc ${(max(abs(dl),abs(dr))/n).toExponential(0)}  quiet ${hush.toFixed(1)} s${seam}\n${' '.repeat(17)}octaves 22..11k ${octaves(L,R).join(' ')}   sixths ${quart.join(' ')}`)
}
const decode=file=>{const r=spawnSync(FF,['-v','error','-i',file,'-f','f32le','-ac','2','-'],{maxBuffer:1<<29});const f=new Float32Array(r.stdout.buffer.slice(r.stdout.byteOffset,r.stdout.byteOffset+r.stdout.length)),n=f.length/2,L=new Float32Array(n),R=new Float32Array(n);for(let i=0;i<n;i++){L[i]=f[i*2];R[i]=f[i*2+1]}return[L,R]}

// ---------------------------------------------------------------- run
function render(name){
	const t0=Date.now(),[setup,compose,mixdown,target,ceil]=PIECES[name],s=new Song(setup)
	compose(s);const t1=Date.now();(mixdown||small)(s)
	const m=s.bus('master')
	if(process.env.STEMS)for(const[k,b]of Object.entries(s.buses))if(k!=='master')report('  '+k,b.L,b.R,false)
	if(!s.loop){const f=floor(.9*SR);for(let i=0;i<f;i++){const g=pow(i/f,1.5);m.L[s.n-1-i]*=g;m.R[s.n-1-i]*=g}}
	let cut=0
	for(let k=0;k<3;k++){const g=db(target-lufs(m.L,m.R).all);for(let i=0;i<s.n;i++){m.L[i]*=g;m.R[i]*=g}cut=min(cut,limit(m,db(ceil)))}
	const f=new Float32Array(s.n*2);for(let i=0;i<s.n;i++){f[i*2]=m.L[i];f[i*2+1]=m.R[i]}
	fs.mkdirSync(OUT,{recursive:true})
	const r=spawnSync(FF,['-v','error','-y','-f','f32le','-ar',''+SR,'-ac','2','-i','pipe:0','-c:a','libvorbis','-q:a',['assault','alpha'].includes(name)?'5.5':s.loop?'4.5':'5',path.join(OUT,name+'.ogg')],{input:Buffer.from(f.buffer)})
	if(r.status)throw new Error(''+r.stderr)
	console.log(`${name} notes ${((t1-t0)/1000).toFixed(1)} s, mix ${((Date.now()-t1)/1000).toFixed(1)} s, limiter ${cut.toFixed(1)} dB`)
}
function check(names){
	const got={};for(const n of names){const f=path.join(OUT,n+'.ogg');if(!fs.existsSync(f))continue;got[n]=decode(f);report(n,...got[n],!n.startsWith('sting'));console.log(' '.repeat(17)+round(fs.statSync(f).size/1024)+' KB, '+round(fs.statSync(f).size*8/1000/(got[n][0].length/SR))+' kbit/s')}
	// The layers as game/score.gd stacks them: exploration steps back 2 dB for the pulse, 5 for the drums.
	const stack=(name,rows)=>{if(rows.some(r=>!got[r[0]]))return;const n=got[rows[0][0]][0].length,x=[0,1].map(c=>{const y=new Float32Array(n);for(const[k,g]of rows){const z=got[k][c],v=db(g);for(let i=0;i<n;i++)y[i]+=z[i]*v}return y});report(name,...x,true)}
	for(const k of['day','night']){stack(k+'+tense',[[k,-2],['tense',0]]);stack(k+'+all',[[k,-5],['tense',0],['assault',0]]);stack(k+'+all flat',[[k,0],['tense',0],['assault',0]])}
}
module.exports={hz,amp,piano,pluck,players,cello,horn,choir,spic,fft,SR,FF,Song,biquad,run,samples,modes,click,bowed,lufs,limit,report,octaves,decode,rnd,noise}
if(require.main===module)main()
function main(){
const args=process.argv.slice(2)
if(args[0]==='check')check(args.length>1?args.slice(1):Object.keys(PIECES))
else if(args.length===1)render(args[0])
else{
	const todo=args.length?args:Object.keys(PIECES);let busy=0,bad=0
	const next=()=>{while(busy<min(6,os.cpus().length)&&todo.length){busy++;spawn(process.execPath,[__filename,todo.shift()],{stdio:'inherit'}).on('exit',c=>{busy--;bad|=c;if(!todo.length&&!busy)process.exitCode=bad;next()})}}
	next()
}
}
