extends SceneTree
# Deterministic synthesis of the combat, ambience and score samples.
#   Godot --headless --path game --script ../qa/bake_sounds.gd [-- name ...]
# Then run Godot --headless --path game --import once.
const RATE=22050
var random=RandomNumberGenerator.new()
var only=[]

func _initialize():
	only=OS.get_cmdline_user_args()
	guns()
	feet()
	voices()
	impacts()
	answers()
	skills()
	elements()
	ambience()
	score()
	quit()

func n():return random.randf_range(-1.,1.)

# Every recipe owns its noise stream, so one sample can be baked again alone.
func make(key,length,fn,peak=.92,rate=RATE,loop=0.):
	if only and not key in only:return
	random.seed=hash(key)
	var out=PackedFloat32Array()
	var count=int((length+loop)*rate)
	out.resize(count)
	var mem=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.,0.]
	for i in count:out[i]=fn.call(float(i)/rate,mem)
	if loop>0.:
		# Fold the overhang into the start so the seam has no step.
		var body=int(length*rate)
		var over=count-body
		for i in over:
			var x=float(i)/over
			out[i]=out[i]*sqrt(x)+out[body+i]*sqrt(1.-x)
		out.resize(body)
	else:
		for i in mini(count,200):out[count-1-i]*=i/200.
	save(key,out,peak,rate)

func save(key,samples,peak,rate):
	var top=.001
	var energy=0.
	for v in samples:
		top=maxf(top,absf(v))
		energy+=v*v
	var bytes=PackedByteArray()
	bytes.resize(samples.size()*2)
	for i in samples.size():bytes.encode_s16(2*i,roundi(clampf(samples[i]/top*peak,-1.,1.)*32000.))
	var wave=AudioStreamWAV.new()
	wave.mix_rate=rate
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.data=bytes
	var err=wave.save_to_wav(ProjectSettings.globalize_path("res://sounds/"+key+".wav"))
	print("%-14s %.2f s  rms %.1f dB  %s"%[key,wave.get_length(),linear_to_db(sqrt(energy/samples.size())/top*peak),err])

# One-pole filters. The slot keeps the state between samples.
func low(m,slot,v,hz,rate=RATE):
	m[slot]+=(v-m[slot])*(1.-exp(-TAU*hz/rate))
	return m[slot]
func high(m,slot,v,hz,rate=RATE):return v-low(m,slot,v,hz,rate)
# Two-pole resonance. Uses the slot and the next one.
func ring(m,slot,v,hz,q,rate=RATE):
	var r=exp(-PI*hz/(q*rate))
	var y=v*(1.-r)*2.+2.*r*cos(TAU*hz/rate)*m[slot]-r*r*m[slot+1]
	m[slot+1]=m[slot]
	m[slot]=y
	return y
# Phase of a pitch falling from a to b with the given rate.
func drop(t,a,b,k):return TAU*(b*t+(a-b)*(1.-exp(-t*k))/k)
func hit(t,k,at=0.,rise=.0009):return smoothstep(0.,rise,t-at)*exp(-(t-at)*k) if t>=at else 0.
func drive(v,g):return tanh(v*g)

# Crack, body, thump and mechanism of one firearm.
func shot(key,length,crack,crack_hz,body,body_hz,body_k,thump,from,to,thump_k,clank=0.,clank_hz=2100.):
	make(key,length,func(t,m):
		var v=high(m,0,n(),crack_hz)*crack*hit(t,190.)
		v+=low(m,1,n(),body_hz)*body*hit(t,body_k)*2.2
		v+=sin(drop(t,from,to,38.))*thump*hit(t,thump_k)
		v+=high(m,2,n(),900.)*.16*hit(t,body_k*.55)
		if clank>0.:v+=(sin(TAU*clank_hz*t)+.6*sin(TAU*clank_hz*1.51*t))*clank*(hit(t,70.,.034)+.7*hit(t,85.,.071))
		return drive(v,1.9))

func guns():
	shot("gun_pistol",.26,1.1,1900.,.9,3400.,34.,.9,310.,120.,30.,.05,2500.)
	shot("gun_revolver",.42,1.1,1300.,1.2,2300.,17.,1.3,240.,72.,17.)
	shot("gun_smg",.15,.9,2600.,.8,4600.,58.,.55,380.,170.,52.,.09,3100.)
	shot("gun_rifle",.27,1.3,2300.,1.,3700.,29.,.9,260.,88.,27.,.06,2700.)
	shot("gun_heavy",.28,.9,1500.,1.1,2100.,27.,1.4,190.,58.,24.,.14,1500.)
	shot("gun_sniper",.78,1.6,1700.,1.3,2600.,9.,1.4,260.,50.,11.,.05,1900.)
	shot("gun_shotgun",.52,.8,900.,1.7,1900.,13.,1.4,170.,47.,14.)
	make("gun_launcher",.46,func(t,m):
		var v=sin(drop(t,250.,78.,22.))*hit(t,13.)*1.3
		v+=ring(m,0,n(),330.,5.)*hit(t,17.)*2.
		return drive(v+high(m,2,n(),2200.)*.32*hit(t,120.),1.5))
	make("gun_rocket",.92,func(t,m):
		var v=low(m,0,n(),700.+2600.*exp(-t*5.))*(smoothstep(0.,.03,t)*exp(-t*3.6))*2.2
		v+=sin(drop(t,150.,48.,12.))*hit(t,9.)
		return drive(v,1.6))
	make("gun_energy",.34,func(t,m):
		var f=drop(t,1750.,210.,15.)
		var v=sin(f+2.6*sin(f*1.503)*exp(-t*9.))*hit(t,13.)
		return drive(v+high(m,0,n(),3500.)*.5*hit(t,40.),1.3))
	make("gun_rail",.86,func(t,m):
		var v=high(m,0,n(),1800.)*1.4*hit(t,60.)
		v+=sin(drop(t,2600.,95.,24.)+1.4*sin(TAU*61.*t))*hit(t,7.)
		v+=(sin(TAU*1290.*t)+.5*sin(TAU*1934.*t))*.17*hit(t,5.)
		return drive(v,1.5))
	make("gun_cryo",.28,func(t,m):
		var v=high(m,0,n(),3800.)*hit(t,14.,0.,.006)
		for k in 4:v+=sin(TAU*(2100.+k*713.)*t)*.12*hit(t,16.+k*4.,k*.017)
		return v)
	make("gun_sonic",.5,func(t,m):
		var v=sin(drop(t,148.,62.,8.))*(.65+.35*sin(TAU*31.*t))*hit(t,7.,0.,.008)
		return drive(v+low(m,0,n(),420.)*.7*hit(t,12.),2.1))
	make("gun_air",.17,func(t,m):
		var v=high(m,0,n(),1500.)*hit(t,38.,0.,.002)+ring(m,1,n(),950.,4.)*hit(t,46.)
		return v+sin(TAU*2350.*t)*.3*hit(t,120.,.03))
	make("gun_bow",.42,func(t,m):
		var v=0.
		for k in 5:v+=sin(TAU*(118.*(k+1)*(1.+.02*exp(-t*24.)))*t)*hit(t,9.+k*5.)/(k+1.)
		return v+high(m,0,n(),2400.)*.33*hit(t,22.,.012,.02))
	make("gun_saw",.4,func(t,m):
		var teeth=pow(absf(sin(TAU*46.*t)),6.)
		var v=(ring(m,0,n(),2300.,14.)*3.+high(m,2,n(),2600.)*.4)*teeth*hit(t,7.)
		return v+sin(drop(t,300.,110.,20.))*.6*hit(t,24.))
	make("gun_bio",.32,func(t,m):
		var v=ring(m,0,n(),290.+500.*exp(-t*18.),6.)*3.*hit(t,15.,0.,.007)
		return v+low(m,2,n(),900.)*(.5+.5*sin(TAU*39.*t))*hit(t,12.))
	# Outdoors a shot returns from the tree line and the far houses.
	make("tail_out",1.5,func(t,m):
		var v=0.
		for k in 5:
			var at=[.05,.19,.34,.57,.83][k]
			v+=hit(t,[9.,8.,7.,6.,5.][k],at,.018)*[1.,.62,.45,.28,.17][k]
		return low(m,0,low(m,1,n(),1300.*exp(-t*1.1)),900.)*v*3.,.8)
	make("tail_in",.34,func(t,m):
		var x=n()*hit(t,30.,.006,.003)
		return ring(m,0,x,190.,7.)*2.4+ring(m,2,x,412.,9.)*1.5+ring(m,4,x,705.,9.)*.8,.8)
	make("casing",.24,func(t,m):
		var v=0.
		for at in [0.,.071,.118,.151]:v+=(sin(TAU*4300.*(t-at))+.6*sin(TAU*6710.*(t-at)))*hit(t,75.,at)*(1.-at*4.)
		return v,.7)

func feet():
	for k in 2:
		var bend=1.+k*.13
		make("step_road%d"%k,.13,func(t,m):return low(m,0,n(),1500.*bend)*hit(t,52.)+high(m,1,n(),2800.)*.27*(hit(t,90.)+.7*hit(t,80.,.031))+sin(TAU*92.*t)*.4*hit(t,48.))
		make("step_dirt%d"%k,.16,func(t,m):return low(m,0,n(),520.*bend)*1.6*hit(t,34.,0.,.004)+high(m,1,n(),1900.)*.13*hit(t,38.,.017,.01))
		make("step_grass%d"%k,.2,func(t,m):return high(m,0,low(m,1,n(),4200.*bend),1100.)*(hit(t,24.,0.,.017)+.6*hit(t,27.,.061,.016))+low(m,2,n(),300.)*.7*hit(t,38.))
		make("step_wood%d"%k,.19,func(t,m):
			var x=n()*hit(t,120.)
			return ring(m,0,x,178.*bend,8.)*3.+ring(m,2,x,391.*bend,9.)*1.8+low(m,4,n(),1300.)*.27*hit(t,60.))
		make("step_metal%d"%k,.27,func(t,m):
			var x=n()*hit(t,170.)
			return ring(m,0,x,523.*bend,22.)*2.+ring(m,2,x,1187.*bend,28.)*1.7+low(m,4,n(),900.)*.5*hit(t,50.))
		make("step_water%d"%k,.3,func(t,m):return ring(m,0,n(),760.*bend+900.*t,3.)*1.6*hit(t,16.,0.,.01)+high(m,2,n(),2500.)*.4*hit(t,14.,.026,.024))

# Glottal pulses through two formants. The noise share makes a throat hoarse.
func throat(key,length,base,sweep,wobble,f1,f2,air,rough,env):
	make(key,length,func(t,m):
		var x=t/length
		m[8]+=(n()-m[8])*.004
		var f=base*(1.+sweep*sin(PI*x)+wobble*sin(TAU*5.3*t)+rough*m[8]*9.)
		m[9]+=TAU*f/RATE
		var pulse=pow(maxf(0.,sin(m[9])),7.)*(.7+.4*cos(m[9]*.5))
		var raw=pulse*(1.-air*.5)+high(m,0,n(),500.)*air*(.28+pulse)
		var v=ring(m,1,raw,f1*(1.+.24*sin(PI*x)),5.)*2.+ring(m,3,raw,f2*(1.-.13*x),7.)*1.3+raw*.24
		return drive(v,1.6+rough*4.)*env.call(x))

func voices():
	var swell=func(x):return smoothstep(0.,.16,x)*(1.-smoothstep(.52,1.,x))
	var bark=func(x):return smoothstep(0.,.03,x)*exp(-x*5.)
	throat("voice_hunter",.72,205.,.5,.05,870.,2350.,.7,.2,func(x):return smoothstep(0.,.06,x)*(1.-smoothstep(.4,1.,x)))
	throat("voice_heavy",1.5,46.,.21,.04,290.,760.,.35,.3,swell)
	throat("voice_spit",.95,82.,-.2,.19,430.,1180.,.95,.45,func(x):return swell.call(x)*(.45+.55*absf(sin(x*41.))))
	throat("voice_caller",1.7,150.,.72,.025,640.,1620.,.4,.1,swell)
	throat("voice_mutant",1.25,63.,-.3,.12,520.,1430.,.6,.6,swell)
	throat("voice_hound",.36,118.,.6,.0,560.,1340.,.55,.35,bark)
	throat("die0",.86,121.,-.44,.03,610.,1230.,.7,.2,func(x):return smoothstep(0.,.03,x)*pow(1.-x,1.6))
	throat("die1",.63,92.,-.5,.06,480.,1010.,.8,.35,func(x):return smoothstep(0.,.04,x)*pow(1.-x,1.3))
	throat("die_heavy",1.42,55.,-.4,.03,300.,690.,.45,.4,func(x):return smoothstep(0.,.05,x)*pow(1.-x,1.2))
	throat("die_hound",.55,265.,-.55,.04,900.,1800.,.4,.1,func(x):return smoothstep(0.,.04,x)*pow(1.-x,1.5))
	make("feed",1.6,func(t,m):
		var v=0.
		for at in [.02,.31,.52,.94,1.17]:v+=hit(t,21.,at,.011)
		return (ring(m,0,n(),510.+260.*sin(t*17.),4.)*2.+low(m,2,n(),1300.)*.5)*v)

# What the hero's own hands and a kill sound like.
func answers():
	make("dash",.34,func(t,m):
		var swell=smoothstep(0.,.05,t)*exp(-t*11.)
		return ring(m,0,n(),420.+900.*swell,1.6)*1.6*swell+high(m,2,n(),2400.)*.3*swell+low(m,3,n(),260.)*2.6*hit(t,32.,.0)+low(m,4,n(),700.)*1.1*hit(t,30.,.19))
	make("last",.34,func(t,m):
		var x=n()*hit(t,210.)
		return high(m,0,x,1500.)*.8+(sin(TAU*1870.*t)+.55*sin(TAU*2790.*t)+.3*sin(TAU*4410.*t))*.42*hit(t,13.)+high(m,1,n(),1200.)*.5*hit(t,120.,.052))
	make("kill",.17,func(t,m):
		var x=n()*hit(t,240.)
		return ring(m,0,x,520.,11.)*3.4+ring(m,2,x,1040.,13.)*1.5+sin(drop(t,210.,90.,40.))*.7*hit(t,30.))
	make("alpha_hit",.36,func(t,m):
		return sin(drop(t,165.,52.,30.))*1.2*hit(t,17.)+low(m,0,n(),620.)*2.*hit(t,34.)+ring(m,1,n()*hit(t,120.),233.,8.)*2.4+high(m,3,n(),1700.)*.24*hit(t,90.))

func impacts():
	make("thud",.32,func(t,m):return sin(drop(t,130.,48.,20.))*hit(t,18.)+low(m,0,n(),420.)*1.5*hit(t,26.)+low(m,1,n(),1700.)*.24*hit(t,28.,.043))
	make("splat",.27,func(t,m):return ring(m,0,n(),420.+700.*exp(-t*30.),3.)*1.9*hit(t,20.,0.,.003)+high(m,2,n(),2100.)*.4*hit(t,27.,.018))
	make("crack_ice",.62,func(t,m):
		var v=0.
		for k in 9:v+=(sin(TAU*(1700.+k*431.)*t)*.5+high(m,0,n(),3000.))*hit(t,52.+k*6.,[0.,.02,.034,.09,.13,.19,.24,.33,.41][k])*(1.-k*.085)
		return v)
	make("sizzle",1.1,func(t,m):return high(m,0,n(),2900.)*(.35+.65*pow(absf(low(m,1,n(),28.)*9.),.8))*smoothstep(0.,.07,t)*exp(-t*2.6))
	make("planks",.72,func(t,m):
		var v=0.
		for k in 5:
			var at=[0.,.045,.12,.21,.35][k]
			v+=n()*hit(t,64.,at)*(1.-k*.14)
		return ring(m,0,v,240.,7.)*2.4+ring(m,2,v,613.,9.)*1.7+high(m,4,v,1400.)*.7)
	make("knock",.3,func(t,m):
		var x=n()*hit(t,90.)
		return ring(m,0,x,131.,9.)*3.+ring(m,2,x,287.,9.)*1.6+low(m,4,x,1900.)*.5)
	make("rattle",.66,func(t,m):
		var v=0.
		for k in 7:v+=n()*hit(t,95.,k*.076+.011*sin(k*7.))*(1.-k*.1)
		return ring(m,0,v,1330.,24.)*2.+ring(m,2,v,2210.,28.)*1.6+high(m,4,v,2600.)*.3)
	make("scrape",.8,func(t,m):return ring(m,0,n(),350.+120.*sin(t*19.),3.)*(.4+.6*absf(sin(t*13.)))*smoothstep(0.,.1,t)*(1.-smoothstep(.55,.8,t)))

func skills():
	make("pw_power",.9,func(t,m):return drive(sin(drop(t,58.,176.,4.))*(1.-exp(-t*9.))*exp(-t*3.1)+low(m,0,n(),900.+2600.*t)*.7*smoothstep(0.,.2,t)*exp(-t*4.),2.2))
	make("pw_tech",.8,func(t,m):
		var v=0.
		for k in 5:v+=sign(sin(TAU*[392.,523.,659.,784.,1175.][k]*t))*.24*hit(t,13.,k*.068)
		return low(m,0,v,3600.)+high(m,1,n(),4000.)*.12*hit(t,8.))
	make("pw_heal",1.2,func(t,m):
		var v=0.
		for k in 4:v+=(sin(TAU*[523.,659.,784.,1047.][k]*t)+.3*sin(TAU*[523.,659.,784.,1047.][k]*2.01*t))*hit(t,4.2,k*.09,.02)*.4
		return v)
	make("pw_dark",1.3,func(t,m):
		var v=0.
		for k in 4:v+=sin(TAU*[73.4,77.8,110.,155.6][k]*(1.+.014*sin(t*6.+k))*t)*.4
		return drive(v+ring(m,0,n(),480.-190.*t,8.)*1.3,1.6)*smoothstep(0.,.2,t)*exp(-t*2.4))
	make("pw_slam",.85,func(t,m):return drive(sin(drop(t,120.,31.,11.))*hit(t,6.)*1.5+low(m,0,n(),800.)*hit(t,12.)+ring(m,1,n()*hit(t,50.),610.,30.)*2.,1.9))
	make("pw_ghost",.7,func(t,m):return high(m,0,low(m,1,n(),400.+5200.*sin(PI*minf(1.,t/.6))),300.)*sin(PI*minf(1.,t/.68))+sin(drop(t,880.,1480.,5.))*.13*sin(PI*minf(1.,t/.6)))
	make("pw_coin",.7,func(t,m):
		var v=0.
		for k in 5:v+=(sin(TAU*(1975.+k*211.)*(t-k*.07))+.5*sin(TAU*(3120.+k*340.)*(t-k*.07)))*hit(t,19.,k*.07)*(1.-k*.12)
		return v)
	make("loot",.62,func(t,m):
		var v=0.
		for k in 3:v+=(sin(TAU*[587.,880.,1175.][k]*t)+.24*sin(TAU*[587.,880.,1175.][k]*3.*t))*hit(t,9.,k*.055,.003)
		return v)

# Four matters, told apart by texture before pitch: fire breathes and crackles,
# current buzzes on a hard edge, ice rings high and dry, acid gulps and fizzes.
func crackle(m,slot,rate):return n()*float(random.randf()<rate)*9.+0.*m[slot]
func elements():
	make("el_shot_fire",.34,func(t,m):return ring(m,0,n(),300.+900.*exp(-t*9.),1.6)*2.2*smoothstep(0.,.03,t)*exp(-t*9.)+high(m,2,crackle(m,3,.012),900.)*.5*exp(-t*8.),.9)
	make("el_shot_shock",.2,func(t,m):return drive(sign(sin(drop(t,1900.,190.,26.)))*.5*hit(t,17.)+high(m,0,n(),3200.)*.8*hit(t,48.)*(.4+.6*float(fmod(t,.012)<.006)),1.7),.9)
	make("el_shot_ice",.3,func(t,m):
		var v=0.
		for k in 3:v+=sin(TAU*[2637.,3520.,4699.][k]*t)*hit(t,19.+k*7.,k*.012)*[.8,.6,.4][k]
		return v+high(m,0,n(),4200.)*.7*hit(t,70.),.9)
	make("el_shot_acid",.28,func(t,m):return ring(m,0,n(),260.+980.*smoothstep(0.,.13,t),5.)*3.*smoothstep(0.,.012,t)*exp(-t*13.)+sin(drop(t,190.,520.,16.))*.5*hit(t,17.,.02,.01),.9)
	make("el_hit_fire",.42,func(t,m):return low(m,0,n(),620.)*2.*hit(t,16.,0.,.004)+high(m,1,crackle(m,3,.02),1300.)*.6*exp(-t*7.)+high(m,2,n(),2600.)*.22*exp(-t*9.),.9)
	make("el_hit_shock",.24,func(t,m):
		var v=0.
		for at in [0.,.05,.083,.13]:v+=(sign(sin(TAU*118.*t))*.4+high(m,0,n(),2500.))*hit(t,85.,at)
		return drive(v,1.6),.9)
	make("el_hit_ice",.34,func(t,m):
		var v=0.
		for k in 5:v+=(sin(TAU*(2300.+k*613.)*t)*.7+high(m,0,n(),3600.)*.7)*hit(t,44.+k*9.,k*.031)*(1.-k*.15)
		return v,.9)
	make("el_hit_acid",.4,func(t,m):
		var v=ring(m,0,n(),340.+260.*sin(t*61.),7.)*2.6*hit(t,15.,0.,.006)
		return v+high(m,2,n(),4000.)*.3*smoothstep(0.,.05,t)*exp(-t*7.),.9)
	# Overload: a zap that is swallowed by its own thunder.
	make("re_overload",.95,func(t,m):return drive(sign(sin(drop(t,2400.,90.,9.)))*.55*hit(t,8.)+low(m,0,n(),700.)*2.6*hit(t,5.5,.07,.006)+sin(drop(maxf(0.,t-.07),110.,34.,9.))*1.5*hit(t,5.,.07,.006),1.8))
	# Steam: a valve that opens.
	make("re_steam",1.25,func(t,m):return high(m,0,n(),1500.)*smoothstep(0.,.05,t)*exp(-t*2.7)+ring(m,1,n(),2900.-900.*t,7.)*1.8*smoothstep(0.,.1,t)*exp(-t*3.2)+sin(drop(t,150.,60.,14.))*.8*hit(t,14.))
	# Chemical blast: a gulp, then a fat burning blast with a fizz behind.
	make("re_chem",1.2,func(t,m):return drive(sin(drop(t,420.,70.,22.))*.8*hit(t,18.)+low(m,0,n(),480.)*3.*hit(t,5.,.06,.008)+ring(m,1,n(),190.,2.)*2.*hit(t,4.,.06,.01)+high(m,3,n(),3800.)*.34*smoothstep(.1,.3,t)*exp(-t*2.6),1.7))
	# Shatter: a pane goes, and the pieces come down one by one.
	make("re_shatter",1.1,func(t,m):
		var v=high(m,0,n(),2600.)*1.3*hit(t,24.)+sin(drop(t,300.,80.,30.))*.7*hit(t,22.)
		for k in 14:v+=sin(TAU*(1900.+fmod(k*977.,3700.))*t)*hit(t,20.+k*2.,.04+k*.052+.02*sin(k*3.))*(.62-k*.03)
		return v)
	# Live acid: wet boil with mains hum in it.
	make("re_live",1.15,func(t,m):return drive((sign(sin(TAU*100.*t))*.35+sin(TAU*201.*t)*.4)*(.5+.5*float(fmod(t,.09)<.055))*exp(-t*2.4)+ring(m,0,n(),300.+240.*sin(t*23.),8.)*2.6*exp(-t*3.)+high(m,2,n(),3000.)*.5*hit(t,40.),1.5))
	# Brittle: a deep crack, then plates on the ground.
	make("re_brittle",.9,func(t,m):
		var x=0.
		for k in 6:x+=n()*hit(t,60.,[0.,.03,.16,.27,.35,.48][k])*(1.-k*.13)
		return ring(m,0,x,870.,14.)*2.+ring(m,2,x,1510.,18.)*1.7+low(m,4,x,300.)*2.+high(m,5,x,3000.)*.5)
	# What still burns on the ground, as loops.
	make("hum_fire",3.,func(t,m):return ring(m,0,n(),150.+40.*sin(TAU*t/1.5),1.4)*1.8+low(m,2,n(),500.)*.5+high(m,3,crackle(m,4,.0035),800.)*.7,.6,RATE,.4)
	make("hum_shock",2.,func(t,m):return (sin(TAU*100.*t)*.6+sin(TAU*200.*t)*.5+sign(sin(TAU*100.*t))*.12)*(.8+.2*sin(TAU*4.*t))+high(m,0,n(),3500.)*.3*float(random.randf()<.02),.5,RATE,.3)
	make("hum_ice",3.,func(t,m):return ring(m,0,n(),2090.,60.)*2.4+ring(m,2,n(),3135.,70.)*1.6+high(m,4,n(),5000.)*.05,.45,RATE,.4)
	make("hum_acid",3.,func(t,m):return high(m,0,n(),3600.)*.35*(.7+.3*sin(TAU*t/1.5))+ring(m,1,n()*float(random.randf()<.003)*40.,520.+300.*random.randf(),11.)*1.2,.6,RATE,.4)
	# Finds: one dry note, two, three, then a chord that stays.
	for k in 4:make("find%d"%k,[.22,.4,.62,1.15][k],func(t,m):
		var v=high(m,0,n(),1800.)*.35*hit(t,80.)
		for i in k+1:
			var hz=[587.3,880.,1174.7,1760.][i]
			v+=(sin(TAU*hz*t)+.3*sin(TAU*hz*2.*t)+.12*sin(TAU*hz*3.01*t))*hit(t,[17.,11.,7.5,3.6][k],i*.07,.003)*(1.-.12*i)
		return v,.8)

func ambience():
	make("amb_wind",9.,func(t,m):
		var gust=.55+.3*sin(TAU*t/9.)+.2*sin(TAU*3.*t/9.+1.)
		var v=ring(m,0,low(m,2,n(),700.),230.+110.*gust,2.)*1.3+ring(m,3,low(m,5,n(),1500.),610.+240.*gust,5.)*.5
		return v*gust,.7,RATE,1.)
	make("amb_night",8.,func(t,m):
		var v=0.
		for k in 4:
			var beat=[1.,1.25,.75,1.5][k]
			var chirp=pow(maxf(0.,sin(TAU*beat*t+k*1.7)),5.)
			v+=sin(TAU*[3890.,4370.,3420.,4810.][k]*t)*chirp*(.5+.5*sin(TAU*[31.,37.,27.,42.][k]*t))*[.5,.32,.27,.2][k]
		return v+low(m,0,n(),260.)*.35,.6,RATE,.5)
	make("amb_hum",6.,func(t,m):
		var v=0.
		for k in 6:v+=sin(TAU*50.*(k+1)*t)*[.6,1.,.27,.5,.12,.22][k]
		var tick=pow(maxf(0.,low(m,0,n(),16.)*11.-.5),2.)
		return v*(.85+.15*sin(TAU*t/3.))+high(m,1,n(),2500.)*clampf(tick,0.,1.5)*.7,.5,RATE,.5)
	make("amb_water",7.,func(t,m):
		var v=low(m,0,n(),1500.)*.8+ring(m,1,n(),520.+130.*sin(TAU*t*2./7.),2.)*.7
		return v*(.8+.2*sin(TAU*3.*t/7.))+ring(m,3,n()*float(random.randf()<.004)*40.,1150.,16.)*.8,.6,RATE,.8)
	make("far_horn",2.6,func(t,m):
		var v=sign(sin(TAU*277.*t))*.4+sign(sin(TAU*349.*t))*.4
		return low(m,0,low(m,1,v,520.),700.)*smoothstep(0.,.09,t)*(1.-smoothstep(1.4,2.5,t)),.6)
	make("far_siren",5.,func(t,m):
		m[5]+=TAU*(520.+190.*sin(TAU*t/2.5))/RATE
		return low(m,0,low(m,1,sign(sin(m[5])),640.),800.)*sin(PI*t/5.),.6)
	make("far_boom",2.2,func(t,m):return low(m,0,low(m,1,n(),240.),180.)*4.*hit(t,2.3,0.,.05)+sin(drop(t,62.,31.,4.))*hit(t,3.2,0.,.03),.7)
	make("far_metal",1.9,func(t,m):
		var x=n()*(hit(t,40.)+.5*hit(t,35.,.31))
		return low(m,6,ring(m,0,x,211.,40.)*2.+ring(m,2,x,347.,46.)*1.5+ring(m,4,x,566.,40.),900.),.6)
	make("crow",1.1,func(t,m):
		var v=0.
		for at in [0.,.38,.7]:
			var x=t-at
			if x<0. or x>.26:continue
			v+=(sin(TAU*(610.-420.*x)*x+3.*sin(TAU*171.*x))+ring(m,0,n(),1500.,4.))*sin(PI*x/.26)
		return v,.6)
	make("owl",1.9,func(t,m):
		var v=0.
		for row in [[0.,.2],[.34,.13],[.55,.6],[1.27,.55]]:
			var x=t-row[0]
			if x<0. or x>row[1]:continue
			v+=sin(TAU*(392.-26.*x)*x)*sin(PI*x/row[1])
		return v+low(m,0,n(),500.)*.04*absf(v),.6)

# Percussion layers share the 24 s length of drift.wav: ten bars at 100 beats a minute.
func score():
	var beat=.6
	var root=bass_note()
	make("score_tense",24.,func(t,m):
		var bar=fposmod(t,beat*4.)
		var v=sin(drop(bar,74.,41.,16.))*hit(bar,7.)+.55*sin(drop(maxf(0.,bar-beat*1.5),70.,41.,16.))*hit(bar,8.,beat*1.5)
		var tick=fposmod(t,beat)
		v+=high(m,0,n(),5200.)*.09*hit(tick,46.,beat*.5)
		var swell=smoothstep(.2,1.,fposmod(t,beat*8.)/(beat*8.))
		v+=ring(m,1,n(),root*4.,24.)*swell*swell*.5
		return v+sin(TAU*root*t)*.24*(.7+.3*sin(TAU*t/4.8)),.8)
	make("score_drive",24.,func(t,m):
		var step=fposmod(t,beat)
		var index=int(t/(beat*.5))
		var half=fposmod(t,beat*.5)
		var v=sin(drop(step,150.,46.,28.))*hit(step,11.)*1.2
		if index%8 in [3,6]:v+=(low(m,0,n(),1900.)*.8+sin(drop(half,230.,140.,20.))*.6)*hit(half,17.)
		if index%16==14:v+=ring(m,1,n()*hit(half,50.),870.,26.)*1.4
		var note=root*[1.,1.,1.5,1.,1.,1.189,1.,.891][index%8]
		v+=low(m,3,sign(sin(TAU*note*2.*t)),330.)*.62*hit(half,6.5)
		v+=high(m,4,n(),6000.)*(.17 if index%2 else .08)*hit(half,40.)
		return drive(v,1.3),.8)

# Strongest low partial of the existing score, so the bass line agrees with it.
func bass_note():
	var file=FileAccess.open(ProjectSettings.globalize_path("res://sounds/drift.wav"),FileAccess.READ)
	file.seek(44)
	var raw=file.get_buffer(22050*2*8)
	var best=0.
	var found=41.2
	for semi in 14:
		var hz=36.71*pow(2.,semi/12.)
		var level=0.
		for octave in [1.,2.]:
			var a=0.
			var b=0.
			for i in range(0,raw.size()/2,3):
				var v=raw.decode_s16(i*2)/32768.
				a+=v*cos(TAU*hz*octave*i/22050.)
				b+=v*sin(TAU*hz*octave*i/22050.)
			level+=sqrt(a*a+b*b)
		if level>best:
			best=level
			found=hz
	print("score root %.1f Hz"%found)
	return found
