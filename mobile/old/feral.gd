extends RefCounted
# Mutation IDs remain independent of the boss attack table.
const NAMES=["DRAGGER","HOPPER","HEMLOCK","ACID TOAD","VAULTER","FOURFOLD","WEAVER","SICKLE"]
const HINTS=["Crawls on its forearms","Jumps on one leg","Sidestep the red volley","Leave the acid pools","Dodge the marked landing","Back away from the slam","Six legs and a pouncing bite","Dodge the twin claws"]
const HP=[51,62,76,96,79,235,142,155]
const SCALE=[1.08,1.05,1.08,1.16,1.06,1.48,1.16,1.29]
const BASE=[1,2,4,5,3,6,4,3]
const COLOR=["b18c62","d7ac64","ad3232","a8bc38","c48746","845346","786086","bdb37c"]

static func dress(z,id):
	var idx=id-21
	var skin=COLOR[idx]
	z.scale=Vector3.ONE*SCALE[idx]
	# Toads are squat, whatever hops or vaults is long in the leg.
	z.pivot.scale=[Vector3.ONE,Vector3(.9,1.12,.9),Vector3(.88,1.2,.88),Vector3(1.34,.84,1.3),Vector3(.86,1.16,.86),Vector3.ONE,Vector3.ONE,Vector3(1.05,1.1,1.05)][idx]
	z.stride=[1.15,1.12,.91,.85,1.09,.74,1.13,.97][idx]
	if id==21:z.crippled=true
	if id in [21,22]:
		z.lost_leg=1 if id==21 else 0
		z.calves[z.lost_leg].visible=false
		z.piece(z.thighs[z.lost_leg],"binding",func(g):
			for j in 3:g.rod(Vector3(0,-.325-j*.048,0),Vector3(0,-.381-j*.048,0),.113,"bda788" if j!=1 else "6b604e",.94)
			g.solid(Vector3(0,-.485,0),Vector3(.16,.089,.155),"544236",.65))
	if id==27:
		for leg in z.thighs:leg.visible=false
		for arm in z.arms:arm.visible=false
	for side in [-1,1]:
		if id==26:
			var arm=z.piece(z.torso,"heavy"+str(side),func(g):
				# Shoulder, two muscles, a forearm thicker than the elbow, a fist.
				g.solid(Vector3(side*.05,.03,-.01),Vector3(.44,.42,.46),skin,.86,Vector3(0,0,-side*.5),8)
				g.rod(Vector3(side*.04,-.02,.05),Vector3(side*.3,-.35,.13),.165,Color(skin).lightened(.05),.8,8)
				g.rod(Vector3(side*.08,-.02,-.06),Vector3(side*.33,-.36,.03),.14,Color(skin).darkened(.12),.75,8)
				g.rod(Vector3(side*.31,-.33,.08),Vector3(side*.39,-.66,.38),.135,"725145",1.42,8)
				g.solid(Vector3(side*.39,-.7,.46),Vector3(.4,.36,.4),"603c33",.9,Vector3(.5,0,0),8)
				for j in 4:
					var x=side*(.24+j*.1)
					g.solid(Vector3(x,-.66,.63),Vector3(.125,.13,.15),"6d463a",.9,Vector3.ZERO,7)
					g.rod(Vector3(x,-.7,.66),Vector3(x+side*.02,-.85,.83),.052,"c2ab86",.06,6)
				# Warts of bone along the back of it.
				for j in 3:g.rod(Vector3(side*(.36+.04*j),-.36-.1*j,.04+.1*j),Vector3(side*(.5+.03*j),-.27-.1*j,-.06+.1*j),.055,"b39c78",.06,6))
			arm.position=Vector3(side*.26,.28,-.1)
			z.limbs.append(arm)
		if id==27:
			for j in 3:
				var leg=z.piece(z.torso,"spider"+str(side)+str(j),func(g):
					var knee=Vector3(.61*side,.44,(j-1)*.55)
					var tip=Vector3(1.04*side,-.44,(j-1)*.96)
					g.rod(Vector3.ZERO,knee*.55,.12,skin,1.15)
					g.rod(knee*.5,knee,.138,skin,.6)
					g.solid(knee,Vector3(.215,.196,.23),"423242")
					g.rod(knee,knee.lerp(tip,.45),.098,"4e3b50",.7)
					g.rod(knee.lerp(tip,.42),tip,.074,"3a2c3c",.06)
					g.rod(knee,knee+Vector3(.13*side,.23,.04),.084,"d7c193",.04))
				leg.position=Vector3(side*.15,.15+(j-1)*.21,0.)
				z.limbs.append(leg)
		if id in [25,28]:
			z.piece(z.arms[int(side>0)],"talon"+str(side)+str(id),func(g):
				for j in (1 if id==28 else 3):
					var start=Vector3(.06*(j-1),-.61,.17)
					var elbow=start+Vector3(.23*side,-.36,.18)
					g.rod(start,elbow,.123 if id==28 else .047,"916749")
					g.rod(elbow,elbow+Vector3(-side*.18,-.23,.53 if id==28 else .24),.136 if id==28 else .046,"e0c99d",.04))
	var growth=z.piece(z.torso,"growth"+str(id),func(g):
		if id in [23,24]:
			for j in 11:
				var a=j*2.4
				g.solid(Vector3(.32*cos(a),.44+.31*sin(a),-.27-.05*(j%3)),Vector3(.32,.4,.36),Color(skin).lightened(.07*(j%4)),.79,Vector3(0,a,0),7)
			for s in [-1,1]:
				g.rod(Vector3(.36*s,.39,-.26),Vector3(.21*s,.73,.21),.083,skin,.68)
			for j in 7:
				var a=j*2.4+.9
				g.solid(Vector3(.36*cos(a),.47+.33*sin(a),-.42-.05*(j%2)),Vector3.ONE*(.13+.03*(j%3)),Color(skin).lightened(.3),.8,Vector3.ZERO,7)
		elif id==27:
			# A waist, a full belly in rings and the point it ends in.
			g.solid(Vector3(0,.2,-.16),Vector3(.42,.4,.4),"392839",.9,Vector3(1.4,0,0),8)
			for j in 4:
				var wide=[.82,1.06,.98,.66][j]
				g.solid(Vector3(0,.24-.03*j,-.36-.23*j),Vector3(wide,.36,wide*.82),Color("443047").lightened(.05*(j%2)),.94,Vector3(-PI*.5,0,0),9)
			g.rod(Vector3(0,.14,-1.14),Vector3(0,.02,-1.44),.17,"2c1f2d",.08,8)
			for j in 4:g.solid(Vector3(0,.63-.03*absf(j-1.),-.34-j*.21),Vector3(.44-j*.07,.12,.17),skin,.6,Vector3(-.08*j,0,.12*(j%2)),7)
		else:
			for s in [-1,1]:
				g.solid(Vector3(s*.25,.52,0),Vector3(.31,.29,.37),skin,.72)
				if id>=25:
					for i in 3:g.rod(Vector3(.26*s,.54,-i*.13),Vector3(.48*s,.82+.057*i,-.21-i*.12),.097,"d7bd91",.04)
		)
	if id==27:growth.rotation.x=-1.34
	z.piece(z.head,"face"+str(id),func(g):
		if id in [23,24]:
			g.solid(Vector3(0,-.02,.02),Vector3(.5,.46,.46),Color(skin).darkened(.12),.72,Vector3.ZERO,8)
			g.rod(Vector3(0,-.07,.1),Vector3(0,-.08,.4),.21,skin,.86,9)
			g.rod(Vector3(0,-.08,.36),Vector3(0,-.08,.43),.142,"341f25",1.12,10)
			for s in [-1,1]:g.solid(Vector3(.15*s,.12,.2),Vector3.ONE*.1,"f0d77a",.8,Vector3.ZERO,7)
			for n in 8:
				var a=n*TAU/8
				g.rod(Vector3(.133*cos(a),-.08+.133*sin(a),.415),Vector3(.086*cos(a),-.08+.086*sin(a),.485),.032,"ecdaaf",.06)
		elif id in [26,27,28]:
			g.solid(Vector3(0,.1,-.04),Vector3(.47,.4,.5),skin,.74)
			g.rod(Vector3(-.15,.115,.2),Vector3(.15,.115,.2),.082,Color(skin).darkened(.2),1.,7)
			for j in 3:g.solid(Vector3(.05*sin(j*2.),.3-.045*j,.05-.14*j),Vector3(.1,.1,.17),Color(skin).lightened(.14),.5,Vector3(-.5,0,0),6)
			for s in [-1,1]:
				for n in (3 if id==27 else 1):
					g.solid(Vector3(s*(.057+n*.065),.06+n*.042,.299),Vector3(.083,.068,.065),"edb952")
				g.rod(Vector3(.171*s,-.086,.176),Vector3(.233*s,-.335,.391),.085,"d6c29d",.04)
		else:
			crown(g,id,skin)
		)

# What grew on the skulls of the three lean ones, seen from above.
static func crown(g,id,skin):
	match id:
		21:
			# Split scalp: two swollen halves and the bone between them.
			for s in [-1,1]:g.solid(Vector3(.115*s,.13,-.03),Vector3(.25,.24,.42),Color(skin).darkened(.04 if s>0 else .14),.76,Vector3(0,0,-.2*s),8)
			for j in 4:g.solid(Vector3(0,.2-.035*absf(j-1.),.13-.11*j),Vector3(.075,.13,.11),"dccda4",.45,Vector3(-.3,0,0),6)
		22:
			# A crest swept back, for something that lives in the air.
			g.solid(Vector3(0,.12,-.03),Vector3(.36,.22,.42),skin,.7,Vector3.ZERO,8)
			for j in 3:g.rod(Vector3(.09*(j-1),.17,.04-.05*absf(j-1.)),Vector3(.2*(j-1),.33-.05*absf(j-1.),-.44+.09*absf(j-1.)),.075,Color(skin).lightened(.08*j),.07,7)
		_:
			# Knots of horn over a heavy brow.
			g.solid(Vector3(0,.1,-.04),Vector3(.42,.26,.44),skin,.74,Vector3.ZERO,8)
			g.rod(Vector3(-.14,.09,.19),Vector3(.14,.09,.19),.07,Color(skin).darkened(.22),1.,7)
			for j in 5:
				var a=j*TAU/5+.3
				g.rod(Vector3(.12*cos(a),.17,.12*sin(a)-.05),Vector3(.2*cos(a),.33,.2*sin(a)-.13),.055,"d7bd91",.08,6)

static func pose(z,dt,speed):
	z.run_cycle+=dt*(4.4+speed*2.6)
	var a=z.run_cycle
	var phase=sin(a)
	var w=clampf(z.windup/maxf(.01,z.wind_total),0.,1.)
	var prep=sin(PI*(1.-w)*.75) if w>0. else 0.
	var leap=sin(PI*clampf(z.airborne/maxf(.01,z.launch_time),0.,1.))
	if z.crippled or z.mutation==27:
		var spider=z.mutation==27
		z.pivot.position.y=-.69 if not spider else -.52
		z.torso.position.y=.932+.034*absf(phase)
		z.torso.rotation=Vector3(1.34+.053*cos(a*2),.105*phase,-.11*phase)
		z.head.rotation.x=-1.03+.135*prep
		if spider:
			for j in z.limbs.size():
				var leg=z.limbs[j]
				var wave=a+PI*(j%2)
				# Undo the torso pitch so the six feet sweep along the ground.
				leg.rotation=Vector3(-1.34,.32*cos(wave),.226*maxf(0.,sin(wave))*(-1. if j<3 else 1.))
		else:
			for i in 2:
				var side=i*2-1
				z.thighs[i].rotation=Vector3(1.25+.112*phase*side,0,.23*side)
				z.calves[i].rotation.x=.35+.16*side*phase
				z.arms[i].rotation=Vector3(-2.11+.52*side*phase,.24*side,.47*side)
	elif z.mutation==22:
		var hop=pow(maxf(0.,sin(a)),.78)
		z.pivot.position.y=.24*hop-.099*(1.-hop)
		z.thighs[0].rotation.x=-.91+.29*phase
		z.thighs[1].rotation.x=-.24-.51*(1.-hop)
		z.calves[1].rotation.x=.39+.65*(1.-hop)
		z.torso.rotation.z=.17+.09*phase
		for i in 2:z.arms[i].rotation.z=(2*i-1)*(.64+hop*.43)
	elif z.mutation in [23,24]:
		z.torso.rotation.x=.52-.57*prep+.33*z.pattern
		z.head.rotation.x=-.35-.42*prep
		z.head.scale.y=1.+.39*prep
		for i in 2:z.arms[i].rotation.x=-.36-1.06*prep
	elif z.mutation==26:
		z.torso.rotation.x=.38-.56*prep+.83*z.pattern
		for i in 2:
			z.limbs[i].rotation.x=-.18-2.43*prep+.34*phase*(2*i-1)
			z.arms[i].rotation.x=-.58-1.74*prep+.57*z.pattern
	elif z.mutation in [5,25,28]:
		z.pivot.position.y=-.31*prep
		z.torso.rotation.x=.43+.56*prep+.29*leap
		for i in 2:
			z.arms[i].rotation.x=-.93-.88*leap-.45*prep
			z.arms[i].rotation.z=(2*i-1)*(.36+.84*prep-.27*z.pattern)
			z.thighs[i].rotation.x-=prep*.84+leap*(.62+.47*i)
			z.calves[i].rotation.x+=prep*1.21+.62*leap
	z.pivot.position.y+=leap*(1.38 if z.mutation!=22 else .91)

static func attack(game,z,p,dir,dist,dt):
	var id=z.mutation
	z.pattern=maxf(0.,z.pattern-dt*3.8)
	if id==21:return .54+maxf(0.,cos(z.run_cycle))*.93
	if z.airborne>0.:
		z.airborne=maxf(0.,z.airborne-dt)
		if z.airborne<=0.:
			game.sound.warning("crush",p-game.flat(game.player),-11.,.79)
			game.pyro.debris_hit(game,z.position,5.7,false)
			var at=game.flat(game.player)
			var gap=p.distance_to(at)
			if gap<1.41 and game.shot_limit(p,p.direction_to(at),gap)>=gap-.06:game.injure(13,"POUNCE",p,game.attack_id(z))
			game.op.team.strike(game,p,1.41,13,"leap",game.attack_id(z))
		return 0.
	if z.frozen>0. and z.windup<=0.:return 1.
	if z.windup>0.:
		z.windup=maxf(0.,z.windup-dt)
		if z.windup>0.:return 0.
		z.pattern=1.
		if id in [23,24]:
			var shot=p.direction_to(z.focus_point)
			var length=p.distance_to(z.focus_point)
			game.sound.warning("spit",p-game.flat(game.player),-9.,.83 if id==23 else 1.23)
			for j in (3 if id==23 else 2):
				var axis=shot.rotated((j-(1. if id==23 else .5))*(.18 if id==23 else .35))
				var reach=game.shot_limit(p,axis,length)
				var goal=p+axis*maxf(0.,reach-.09)
				if id==24:
					game.pools.append([p,goal,game.disc(goal,1.96,"bcf945",.24,"pool"),game.object("abef38"),1.34,game.attack_id(z)])
				else:
					var tint="ca3224" if game.blood else "efa849"
					var time=.28+reach*.062
					launch_volley(game,p,goal,time,time,tint,game.attack_id(z))
		elif id in [26,28]:
			game.sound.warning("boom",p-game.flat(game.player),-15.,.74)
		else:
			z.airborne=z.launch_time
			z.rush=z.launch_time
		return 0.
	z.variant_timer-=dt
	var ranged=id in [23,24]
	var heavy=id in [26,28]
	var radius=2.88 if id==26 else 2.16
	var reach=11. if ranged else (radius if heavy else (3.8 if id==22 else 6.4))
	if dist>reach or game.shot_limit(p,dir,dist)<dist-.1:return 1.
	if id==24 and z.variant_timer<=0.:
		# Allow a path out of the previous pair before another toad fires.
		for other in game.enemies:
			if other!=z and other.mutation==24 and other.windup>0.:
				z.variant_timer=.4
				break
		for pool in game.pools:
			if pool[4]>-.45 and pool[1].distance_to(game.flat(game.player))<4.:
				z.variant_timer=.4
				break
	if z.variant_timer>0. or (ranged and game.pools.size()>=4):
		if ranged and dist>4.:return .08
		return 1.
	if not ranged and not heavy and dist<1.54:return 1.
	z.focus_point=game.op.team.sense.aimed(game,z,.59 if ranged else .16)
	z.wind_total=.79 if ranged else (.86 if heavy else .46)
	z.windup=z.wind_total
	z.variant_timer=4.9 if ranged else (3.4 if heavy else 2.45)
	z.cooldown=maxf(z.cooldown,z.windup+.28)
	if heavy:
		var center=p if id==26 else p+dir*.92
		game.incidents.append([z.windup,"smash",center,game.disc(center,radius,"f59643",.23,"crack"),z,radius,22 if id==26 else 16])
	elif not ranged:
		z.focus_point=game.resolve(z.focus_point,.31*z.scale.x)
		z.launch_time=.43 if id!=22 else .34
		var ring=game.disc(z.focus_point,1.41,"ff9741",.11,"crack")
		ring.position=game.surface(z.focus_point,.045)
		game.incidents.append([z.windup+z.launch_time,"landing",ring,z,z.windup+z.launch_time])
		game.beam(game.surface(p,.11),game.surface(z.focus_point,.11),.041,"ff9741",z.windup)
	else:
		game.beam(z.position+Vector3.UP*1.55,game.surface(z.focus_point,.12),.032,"ff7044" if id==23 else "bef552",z.windup)
	game.sound.warning("howl",p-game.flat(game.player),-18.,.55 if heavy else 1.24)
	return 0.

static func landing(event):
	var z=event[3]
	if event[0]<=0. or not is_instance_valid(z) or z.health<=0:
		event[0]=0.
		event[2].queue_free()
		return
	# The tint stays at the hit radius while the fissures open until impact.
	preload("res://old/ground_marks.gd").open(event[2],1.-event[0]/event[4])

static func launch_volley(game,p,goal,duration,remaining,tint,attacker):
	var event=[remaining,"volley",game.object(tint),p,goal,duration,game.disc(goal,.94,tint,.29,"crack"),tint,attacker]
	position_volley(game,event)
	game.incidents.append(event)

static func position_volley(game,event):
	var t=clampf(1.-event[0]/event[5],0.,1.)
	event[2].position=game.world(event[3].lerp(event[4],t),1.68*(1.-t)+.68*sin(PI*t))
	event[2].scale=Vector3.ONE*.27

static func volley(game,event):
	position_volley(game,event)
	var tip=event[2]
	if event[0]>0.:
		game.particle(tip.position,Vector3.ZERO,.107,event[7],.17,false)
		return
	tip.queue_free()
	event[6].queue_free()
	var point=event[4]
	var offset=game.flat(game.player)-point
	if offset.length()<.94 and game.shot_limit(point,offset.normalized(),.94)>=offset.length()-.04:
		game.injure(11,"HEMLOCK",point,event[8] if event.size()>8 else "","volley")
	game.op.team.strike(game,point,.94,11,"volley",event[8] if event.size()>8 else "")
	for i in 9:
		game.particle(game.surface(point,.16),game.world(Vector2.from_angle(i*2.4)*1.7,.78+.37*(i%4)),.115,event[7],.37,true)
	if game.blood:game.stain(point,.67,"912322",2.6)

static func smash(game,event):
	event[3].queue_free()
	var z=event[4]
	if not is_instance_valid(z) or z.health<=0:return
	var center=event[2]
	var radius=event[5]
	var delta=game.flat(game.player)-center
	var source=game.flat(z)
	if source.distance_to(center)>radius:return
	game.op.team.strike(game,center,radius,event[6],"slam",game.attack_id(z))
	for j in 13:
		var axis=Vector2.from_angle(j*TAU/13)
		game.pyro.emit(game.Pyro.DUST,game.surface(center,.11),game.world(axis*radius,.41),.95,.45,.05,.62)
		game.particle(game.surface(center+axis*.4,.25),game.world(axis*3.4,2.+j%3),.12,"986743",.72,true)
	game.sound.warning("crush",source-game.flat(game.player),-7.,.62)
	game.shake=maxf(.057,game.shake)
	var line=game.flat(game.player)-source
	if delta.length()<radius and game.shot_limit(source,line.normalized(),line.length())>=line.length()-.04:
		game.injure(event[6],"GROUND SLAM",source,game.attack_id(z))
