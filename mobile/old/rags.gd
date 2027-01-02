extends RefCounted
# Clothes, build, wounds and walk of ordinary infected. A look is baked into
# the six body meshes that already exist, so it adds no draw call. Meshes are
# shared by body kind and outfit. Specialists only take the plain colours and
# keep their own armour, tanks and growths in sight.
const Geo=preload("res://old/geometry.gd")
# name, shirt, trousers, garment, hat
const FITS=[
	["hoodie","3f5a78","2f3440","hood","hoodup"],
	["suit","33363f","2c2f38","jacket","bald"],
	["plaid","9c3b2c","48586b","plaid","cap"],
	["dress","c9a24b","c9a24b","skirt","long"],
	["tank","d8d2c2","5b6b80","bare","mohawk"],
	["coat","d9dcd6","6d7d86","longcoat","specs"],
	["gown","9fc4c2","b98d72","gown","wrap"],
	["scrubs","2f8a86","2f8a86","scrubs","surgeon"],
	["hivis","e07a22","3a4557","vest","hardhat"],
	["overall","c4b08a","3b5678","bib","beanie"],
	["welder","6b5136","403a35","apron","shield"],
	["soldier","5c6440","4d5338","webbing","helmet"],
	["camo","7c7a4e","5f5b3c","webbing","none"],
	["raincoat","d9b32c","3d4a4e","longcoat","hoodup"],
	["wader","6f8a5c","37433a","bib","straw"],
	["ranger","6d5a33","4a4029","jacket","brim"],
	["farmer","b5653a","43526b","bib","straw"],
	["hazmat","d8c43a","c4b038","suit","sealed"],
	["guard","2b3646","222a36","webbing","cap"],
	["police","2d4466","1f2a3c","jacket","peaked"],
	["prisoner","ff7d1c","f0701a","jump","bald"],
	["shroud","6a5a48","3a342e","shroud","none"]]
# Outfits that belong to one kind of infected. Nobody else wears them, so the
# clothes alone tell shambler, worker, soldier, police and prisoner apart.
const JOBS={1:21,4:8,5:11,6:19,7:20,9:4}
# The same goes for the walk: 1 drags a leg, 3 reaches out with both arms.
const WAYS={1:1,3:3,7:0}
# Town, industry, medical, military, flood, wild, containment.
const PLACES=[[0,1,2,3,4,19],[8,9,10,2,18],[6,7,5,6,0],[11,12,18,11,4],[13,14,0,2,3],[15,16,2,4,14],[17,5,18,17,7],[4,15,16,2,3],[13,14,3,0,2],[16,0,15,1,3]]
const SKINS=["a6a088","8c9a7c","9a8f96","7f8a86","b09a7e"]
const Actor=preload("res://old/actor.gd")
const Flesh=preload("res://old/flesh.gd")
static var bare={}

static func dress(g,z):
	var s=z.feel
	if s.has("seed"):return
	s.seed=int(z.get_meta("look",-1))
	if s.seed<0:s.seed=int(g.feel.looks.randi()%100000)
	z.set_meta("look",s.seed)
	# The drowned, the fused, beasts and horrors come in a skin of their own.
	if z.kind<1 or z.kind>6 or z.breed>=0 or z.has_meta("boss") or z.has_meta("nest"):
		if Flesh.on and z.flesh==null and z.kind>0 and z.kind<8 and not z.has_meta("nest"):Flesh.guide(z)
		return
	if z.flesh:
		s.fit=0
		return
	var place=g.feel.ambience.place
	var id=z.get_meta("type_id",-1)
	var ordinary=id>=0 and id<10
	var fits=PLACES[place].filter(func(f):return f not in JOBS.values() or f==4)
	var fit=JOBS[id] if JOBS.has(id) else fits[s.seed%fits.size()]
	var common=z.mutation==0 and id<10
	s.fit=fit
	var tone=s.seed/7%3
	var build=z.Builds.pick(z,id,s.seed)
	if z.kind<6 and not Flesh.on:wear(z,fit,tone,2 if id==3 else int(common or ordinary),build)
	# Build and height stay inside the shared pivot, away from the hit width.
	if z.mutation<21:
		if common and z.kind<6 and id<1:
			if Flesh.on:
				z.build=build
				z.pivot.scale=[Vector3.ONE,Vector3(.86,.8,.86)][int(build==z.Builds.SMALL)]*Vector3(1.,[1.,1.04,.97,1.02][s.seed/11%4],1.)
			else:z.Builds.fit(g,z,build,s.seed)
		else:z.pivot.scale=Vector3([1.,.95,1.05][s.seed/3%3],[1.,1.04,.97,1.02][s.seed/11%4],1.)*z.Forms.stature(z)
		s.gait=WAYS.get(id,[0,4,5,6][s.seed/5%4] if build==0 else int(build==z.Builds.LEGS)) if common and not z.crippled else 0
	# An elite stands a head above the crowd.
	if z.has_meta("elite"):z.pivot.scale*=z.Forms.rank(z.get_meta("elite"))
	if Flesh.on:Flesh.infect(z,fit,tone,s.seed)

# Reuse the actor's cache. Keys rebuild on their own after a load.
static func wear(z,fit,tone,common,build=0):
	var tag="/%d.%d.%d"%[fit,tone,int(common)]
	for row in [[z.torso,"body"],[z.head,"skull"],[z.arms[0],"arm-1"],[z.arms[1],"arm1"],[z.thighs[0],"leg"],[z.thighs[1],"leg"],[z.calves[0],"calf"],[z.calves[1],"calf"]]:
		if not row[0].has_meta("salvage"):continue
		var id=str(z.kind)+row[1]+tag
		# The tens of the last number are the body type, only a trunk has one.
		if row[1]=="body" and build in z.Builds.BAKED:id="%dbody/%d.%d.%d"%[z.kind,fit,tone,int(common)+10*build]
		row[0].mesh=mesh(z,id)
		row[0].set_meta("salvage",["body",id])

static func mesh(z,id):
	if Actor.models.has(id):return Actor.models[id]
	var part=id.substr(1).get_slice("/",0)
	var spec=id.get_slice("/",1).split(".")
	var fit=FITS[int(spec[0])]
	var g=Geo.new()
	var old=z.kind
	z.kind=int(id.left(1))
	match part:
		"body":z.body_mesh(g)
		"skull":z.skull_mesh(g)
		"leg":z.leg_mesh(g)
		"calf":z.shin_mesh(g)
		_:z.arm_mesh(g,-1 if part=="arm-1" else 1)
	var skin=SKINS[(int(spec[1])*2+z.kind)%5]
	recolour(g,z,fit,skin)
	var build=int(spec[2])/10
	if int(spec[2])%10:
		match part:
			"body":
				garment(g,fit,skin)
				if int(spec[2])%10==2:luggage(g,int(spec[1]))
				if build:z.Builds.bake(g,build,fit[1],skin)
			"skull":hat(g,fit,int(spec[1]),skin)
			"leg":trousers(g,fit,skin)
			"calf":boots(g,fit,skin)
			_:sleeve(g,fit,-1 if part=="arm-1" else 1,skin)
	z.kind=old
	Actor.models[id]=g.mesh(Geo.Paint.actor(int(id.left(1)),part))
	return Actor.models[id]

# Outfits of other regions leave the cache with the level. Keys rebuild.
static func trim(place):
	for id in Actor.models.keys():
		if id is String and id.contains("/") and id.get_slice("/",1).count(".")==2 and int(id.get_slice("/",1)) not in PLACES[place]:Actor.models.erase(id)

# Called by the wreckage store when a severed part outlives its first run.
static func restore(id):
	var temp=Actor.new()
	temp.create(int(id.left(1)))
	mesh(temp,id)
	temp.free()

# Facets keep their own shade. Only the dye below it changes.
static func recolour(g,z,fit,skin):
	var from=[Color(z.SHIRT[z.kind]),Color(z.PANTS[z.kind]),Color(z.SKIN[z.kind])]
	var to=[Color(fit[1]),Color(fit[2]),Color(skin)]
	var hues=from.map(func(c):return Vector3(c.r,c.g,c.b).normalized())
	var c=g.colors
	for i in range(0,c.size(),3):
		var v=Vector3(c[i].r,c[i].g,c[i].b)
		var level=v.length()
		if level<.01:continue
		var dir=v/level
		var best=-1
		var gap=.0052
		for k in 3:
			var d=dir.distance_squared_to(hues[k])
			var ratio=level/Vector3(from[k].r,from[k].g,from[k].b).length()
			if d<gap and ratio>.55 and ratio<1.3:
				gap=d
				best=k
		if best<0:continue
		for j in 3:
			var f=Vector3(c[i+j].r,c[i+j].g,c[i+j].b).length()/Vector3(from[best].r,from[best].g,from[best].b).length()
			c[i+j]=Color(to[best].r*f,to[best].g*f,to[best].b*f)
	g.colors=c

static func dark(c,k=.25):return Color(c).darkened(k)
static func light(c,k=.25):return Color(c).lightened(k)

static func garment(g,fit,skin):
	var c=fit[1]
	match fit[3]:
		"hood":
			g.solid(Vector3(0,.63,-.12),Vector3(.5,.27,.36),dark(c,.12),.8,Vector3(.35,0,0))
			g.box(Vector3(0,.3,.215),Vector3(.34,.17,.05),dark(c,.2))
			for s in [-1,1]:g.rod(Vector3(s*.06,.6,.2),Vector3(s*.07,.4,.24),.012,"e6e2d4",1.,4)
		"jacket":
			for s in [-1,1]:
				g.box(Vector3(s*.15,.4,.2),Vector3(.2,.56,.075),dark(c,.1),Vector3(0,s*.12,0))
				g.solid(Vector3(s*.095,.55,.235),Vector3(.09,.27,.03),light(c,.12),.4,Vector3(0,0,s*.33),4)
				g.solid(Vector3(s*.28,.57,0),Vector3(.16,.12,.34),c,.8)
			g.box(Vector3(0,.47,.205),Vector3(.13,.36,.05),"e3dcc9")
			g.solid(Vector3(0,.42,.24),Vector3(.075,.36,.03),"9b2f2a" if fit[0]=="suit" else "caa64a",.5,Vector3.ZERO,4)
			g.solid(Vector3(0,.09,-.03),Vector3(.52,.2,.4),c,.94)
		"plaid":
			for i in 3:
				g.box(Vector3(0,.24+i*.13,.006),Vector3(.5+.03*i,.035,.42),light(c,.35))
				g.box(Vector3((i-1)*.15,.4,.012),Vector3(.034,.5,.425),dark(c,.45))
			g.solid(Vector3(0,.07,0),Vector3(.51,.18,.39),c,.93)
		"skirt":
			g.loft([[-.3,.72,.62,0],[-.12,.63,.54,0],[.1,.5,.4,0],[.2,.44,.36,0]],c,10)
			for j in 8:g.solid(Vector3(.3*cos(j*.785),-.27,.26*sin(j*.785)),Vector3(.13,.16,.06),dark(c,.2),.2,Vector3(0,-j*.785,0),5)
			g.box(Vector3(0,.2,.0),Vector3(.48,.06,.39),"7a3a30")
		"bare":
			for s in [-1,1]:g.solid(Vector3(s*.24,.58,0),Vector3(.2,.19,.34),skin,.75)
			g.solid(Vector3(0,.63,.03),Vector3(.33,.15,.34),skin,.7)
			g.box(Vector3(.09,.4,.215),Vector3(.13,.11,.03),"2d2f38")
		"longcoat":
			g.loft([[-.4,.66,.56,-.02],[-.15,.58,.49,-.02],[.1,.52,.41,0],[.56,.6,.42,0],[.66,.46,.36,0]],c,8)
			g.box(Vector3(0,.12,.225),Vector3(.045,.95,.05),dark(c,.35))
			for s in [-1,1]:
				g.box(Vector3(s*.16,.14,.235),Vector3(.15,.13,.045),dark(c,.13))
				g.solid(Vector3(s*.1,.58,.2),Vector3(.12,.22,.05),light(c,.08),.35,Vector3(0,0,s*.4),4)
			g.solid(Vector3(-.14,-.16,.24),Vector3(.2,.33,.03),"7b2a22",.4,Vector3(0,0,.3),5)
		"gown":
			g.loft([[-.36,.6,.54,0],[-.05,.54,.46,0],[.25,.5,.4,0],[.58,.54,.4,0],[.65,.36,.32,0]],c,9)
			for i in 9:g.box(Vector3(.17*sin(i*2.4),-.2+i*.08,.21),Vector3(.045,.045,.045),dark(c,.4),Vector3(0,0,.78))
			g.solid(Vector3(0,.4,-.2),Vector3(.13,.62,.05),skin,.5,Vector3.ZERO,4)
			g.solid(Vector3(.1,.1,.235),Vector3(.24,.32,.04),"832a23",.5,Vector3(0,0,-.4),6)
		"scrubs":
			g.solid(Vector3(0,.63,.16),Vector3(.17,.17,.07),skin,.2,Vector3(0,0,PI),3)
			g.box(Vector3(-.13,.46,.215),Vector3(.12,.11,.03),dark(c,.25))
			g.box(Vector3(.12,.5,.215),Vector3(.1,.07,.03),"f0ece0")
			g.rod(Vector3(-.13,.68,.06),Vector3(-.07,.4,.24),.018,"2c2e33",1.,5)
			g.rod(Vector3(.13,.68,.06),Vector3(-.05,.4,.24),.018,"2c2e33",1.,5)
			g.solid(Vector3(0,.06,0),Vector3(.51,.2,.39),c,.94)
		"vest":
			g.loft([[.12,.56,.46,0],[.4,.6,.47,0],[.62,.5,.38,0]],c,8)
			for y in [.24,.42]:g.box(Vector3(0,y,0),Vector3(.61,.062,.49),"f2efc2")
			for s in [-1,1]:g.box(Vector3(s*.15,.44,.0),Vector3(.062,.42,.5),"f2efc2")
		"bib":
			g.box(Vector3(0,.33,.2),Vector3(.34,.4,.06),fit[2])
			g.box(Vector3(0,.4,.24),Vector3(.19,.13,.03),dark(fit[2],.2))
			for s in [-1,1]:
				g.rod(Vector3(s*.14,.51,.22),Vector3(s*.17,.67,.02),.035,fit[2],1.,5)
				g.rod(Vector3(s*.17,.67,.02),Vector3(s*.05,.3,-.23),.035,fit[2],1.,5)
				g.box(Vector3(s*.14,.5,.245),Vector3(.05,.05,.02),"d0a84c")
			g.solid(Vector3(0,.12,0),Vector3(.52,.24,.4),fit[2],.95)
		"apron":
			g.solid(Vector3(0,.15,.2),Vector3(.44,.95,.07),"7d5a38",.72,Vector3.ZERO,6)
			for j in 3:g.solid(Vector3(-.1+j*.1,-.05+j*.17,.24),Vector3(.09,.07,.02),"352a22",.6,Vector3(0,0,j),5)
			g.box(Vector3(0,.2,0),Vector3(.5,.05,.4),"3b2d22")
		"webbing":
			g.solid(Vector3(0,.43,0),Vector3(.53,.42,.47),dark(c,.28),.9)
			for i in 3:g.box(Vector3(-.15+i*.15,.28,.25),Vector3(.12,.17,.09),dark(c,.42))
			for s in [-1,1]:g.box(Vector3(s*.17,.55,.0),Vector3(.075,.2,.5),dark(c,.5))
			g.solid(Vector3(0,.42,-.29),Vector3(.4,.46,.2),dark(c,.18),.9)
			g.rod(Vector3(-.21,.65,-.29),Vector3(.21,.65,-.29),.075,light(c,.1),1.,8)
		"jump":
			g.solid(Vector3(0,.09,0),Vector3(.53,.24,.4),c,.94)
			g.solid(Vector3(0,.62,.15),Vector3(.24,.24,.1),skin,.2,Vector3(0,0,PI),3)
			g.box(Vector3(0,.42,-.22),Vector3(.38,.24,.04),"efe6cf",Vector3(.06,0,0))
			for x in [-.11,0,.11]:g.box(Vector3(x,.42,-.245),Vector3(.06,.15,.03),"26262a",Vector3(.06,0,0))
			for j in 7:g.solid(Vector3(.17*cos(j*.9),.66-.02*(j%2),.02+.17*sin(j*.9)),Vector3(.08,.06,.08),"8d9092",.8)
		"shroud":
			g.loft([[-.46,.86,.76,-.04],[-.2,.8,.7,-.06],[.1,.72,.62,-.08],[.4,.76,.6,-.1],[.6,.66,.54,-.1],[.76,.4,.4,-.04]],c,9)
			g.solid(Vector3(0,.64,-.22),Vector3(.72,.36,.48),dark(c,.14),.6,Vector3(-.2,0,0),8)
			for j in 9:g.solid(Vector3(.38*cos(j*.7),-.52,.33*sin(j*.7)-.04),Vector3(.3,.24,.05),dark(c,.1+.1*(j%3)),.15,Vector3(PI,PI*.5-j*.7,0),4)
			for v in [[-.2,.22,.3],[.24,-.1,.32],[.1,.4,-.4]]:g.box(Vector3(v[0],v[1],v[2]*.96),Vector3(.2,.17,.05),light(c,.16),Vector3(0,0,v[0]))
			g.solid(Vector3(0,.14,-.05),Vector3(.77,.07,.67),"3a2c20",.98,Vector3.ZERO,9)
		"suit":
			g.loft([[-.1,.62,.54,0],[.15,.6,.5,0],[.45,.66,.52,0],[.66,.5,.42,0]],c,9)
			g.rod(Vector3(0,.12,-.34),Vector3(0,.66,-.34),.14,"5a6a6e",1.,9)
			g.box(Vector3(0,.4,.27),Vector3(.3,.09,.02),"2e2f31")
			g.solid(Vector3(.12,.24,.27),Vector3(.16,.22,.03),"4b3a2a",.5,Vector3(0,0,.6),5)

# What a civilian grabbed on the way out. Three kinds, baked into the coat.
static func luggage(g,tone):
	match tone:
		0:
			g.solid(Vector3(0,.42,-.4),Vector3(.58,.82,.4),"b8452f",.84,Vector3.ZERO,7)
			g.box(Vector3(0,.25,-.61),Vector3(.36,.28,.09),"d98a3c")
			g.rod(Vector3(-.44,.92,-.4),Vector3(.44,.92,-.4),.13,"5d7f86",1.,8)
			for s in [-1,1]:g.rod(Vector3(s*.16,.64,-.2),Vector3(s*.19,.22,.22),.034,"3a2c26",1.,5)
		1:
			g.rod(Vector3(-.16,.7,.02),Vector3(.33,.12,.05),.03,"3a2c26",1.,5)
			for s in [-1,1]:
				g.solid(Vector3(.5*s,-.1,.04),Vector3(.32,.54,.54),"ded2ae",1.1,Vector3.ZERO,4)
				for j in 3:g.solid(Vector3(.5*s,.22,-.12+.15*j),Vector3(.2,.26,.17),["6f8a3c","c8a24a","b8452f"][j],.6,Vector3.ZERO,6)
			g.solid(Vector3(0,.66,.02),Vector3(.42,.15,.4),"b8452f",.86,Vector3.ZERO,8)
		2:
			g.solid(Vector3(-.16,.16,-.34),Vector3(.66,.54,.2),"5a3a26",.8,Vector3(0,0,.5),8)
			g.solid(Vector3(.02,.5,-.35),Vector3(.46,.4,.18),"64432c",.7,Vector3(0,0,.5),8)
			g.rod(Vector3(.12,.66,-.36),Vector3(.62,1.4,-.38),.075,"5a3a26",1.2,6)
			g.rod(Vector3(-.2,.12,.2),Vector3(.18,.66,.16),.03,"c9a24a",1.,5)

static func hat(g,fit,tone,skin):
	var c=fit[1]
	match fit[4]:
		"hoodup":
			g.loft([[-.14,.42,.38,-.05],[.05,.46,.45,-.04],[.2,.4,.42,-.05],[.31,.18,.22,-.09]],c,9)
			g.solid(Vector3(0,.01,.18),Vector3(.27,.28,.05),"241d1c",.8)
			for s in [-1,1]:g.solid(Vector3(s*.067,.024,.215),Vector3(.045,.035,.02),"ffd27a",.7,Vector3.ZERO,6)
		"cap","peaked":
			var paint="8a2f26" if fit[4]=="cap" else dark(c,.1)
			g.solid(Vector3(0,.2,-.02),Vector3(.42,.18,.43) if fit[4]=="cap" else Vector3(.52,.13,.5),paint,.8)
			g.box(Vector3(0,.13,.25),Vector3(.3,.035,.2),dark(paint,.3),Vector3(.12,0,0))
			if fit[4]=="peaked":g.box(Vector3(0,.2,.24),Vector3(.09,.09,.03),"d8b65a")
		"long":
			g.loft([[-.36,.4,.16,-.17],[-.05,.46,.3,-.1],[.16,.42,.42,-.03],[.25,.2,.24,-.03]],["5a3522","c9a25c","2a2224"][tone],9)
			for s in [-1,1]:g.solid(Vector3(s*.2,-.14,.05),Vector3(.09,.44,.17),["5a3522","c9a25c","2a2224"][tone],.4,Vector3(.1,0,-s*.1),6)
		"mohawk":
			for j in 5:g.solid(Vector3(0,.25+.03*sin(j*1.1),.13-j*.08),Vector3(.06,.24,.1),["3f8f5a","b0412f","6d4a99"][tone],.3,Vector3(-.25+j*.12,0,0),5)
		"specs":
			for s in [-1,1]:g.box(Vector3(s*.08,.03,.215),Vector3(.12,.085,.02),"cfe4e6")
			g.box(Vector3(0,.04,.225),Vector3(.3,.02,.02),"23262b")
			g.solid(Vector3(0,.19,-.05),Vector3(.38,.16,.36),"c8c2b4",.6)
		"wrap":
			for j in 4:g.solid(Vector3(0,.08+j*.05,-.01),Vector3(.37-j*.03,.058,.39-j*.03),"e8e0cc" if j%2 else "d6cbb2",.98,Vector3(.09*sin(j*2.),0,.12*cos(j*3.)))
			g.solid(Vector3(.12,.14,.17),Vector3(.13,.12,.06),"9b2f27",.6,Vector3.ZERO,6)
		"surgeon":
			g.solid(Vector3(0,.17,-.02),Vector3(.37,.18,.39),dark(c,.1),.7)
			g.solid(Vector3(0,-.09,.15),Vector3(.25,.15,.15),"cfe0dc",.9)
		"hardhat":
			g.solid(Vector3(0,.13,.02),Vector3(.52,.045,.58),"efc02f")
			g.solid(Vector3(0,.22,0),Vector3(.43,.2,.45),"efc02f",.62)
			g.box(Vector3(0,.31,0),Vector3(.07,.06,.4),"fae08a")
		"beanie":
			g.solid(Vector3(0,.13,0),Vector3(.4,.09,.41),"8d3d2c")
			g.solid(Vector3(0,.23,-.01),Vector3(.37,.17,.38),"6b2f25",.55)
		"shield":
			g.solid(Vector3(0,.18,-.02),Vector3(.43,.16,.44),"3b3d40",.8)
			g.solid(Vector3(0,.26,.22),Vector3(.38,.36,.07),"2b2d30",.9,Vector3(-.9,0,0))
			g.box(Vector3(0,.31,.31),Vector3(.2,.09,.05),"54907a",Vector3(-.9,0,0))
		"helmet":
			g.solid(Vector3(0,.2,-.01),Vector3(.48,.25,.5),dark(c,.12),.62)
			g.solid(Vector3(0,.1,-.01),Vector3(.5,.07,.52),dark(c,.3))
			for s in [-1,1]:g.rod(Vector3(s*.2,.08,.04),Vector3(s*.08,-.2,.13),.016,"2d2a22",1.,4)
			g.box(Vector3(0,.2,.23),Vector3(.2,.05,.06),"2a2c2b")
		"straw","brim":
			var hay="cfa95a" if fit[4]=="straw" else "6b5330"
			g.solid(Vector3(0,.15,0),Vector3(.8,.04,.8),hay,.96,Vector3(.05,0,.06),11)
			g.solid(Vector3(0,.25,0),Vector3(.38,.2,.39),dark(hay,.1),.78)
			g.solid(Vector3(0,.19,0),Vector3(.39,.05,.4),"4b2e22")
		"sealed":
			g.loft([[-.2,.4,.4,-.01],[0,.5,.5,0],[.18,.47,.47,-.01],[.31,.24,.26,-.03]],c,9)
			g.solid(Vector3(0,.03,.2),Vector3(.34,.25,.11),"31444a",.92)
			g.solid(Vector3(.07,.06,.255),Vector3(.14,.17,.02),"7fa9ae",.2,Vector3(0,0,.5),4)
			g.rod(Vector3(.1,-.13,.2),Vector3(.13,-.17,.33),.065,"3a3b3d",1.,8)
		"bald":
			g.solid(Vector3(0,.2,-.01),Vector3(.33,.13,.35),skin,.7)
	# One wound in three is visible from the play camera.
	if tone==1:
		g.solid(Vector3(.14,-.08,.15),Vector3(.12,.17,.09),"6d2019",.7,Vector3(0,.3,.3),6)
		for j in 3:g.box(Vector3(.12+.03*j,-.09,.2-.02*j),Vector3(.022,.06,.02),"e8d8ac")

static func trousers(g,fit,skin):
	match fit[3]:
		"gown","skirt":
			# Bare legs under the hem.
			g.loft([[-.46,.15,.16,.01],[-.2,.18,.19,0],[.03,.2,.21,-.02]],skin,7)
		"suit":g.solid(Vector3(0,-.2,0),Vector3(.27,.46,.29),fit[1],.94)
		"webbing":
			g.box(Vector3(.0,-.17,.0),Vector3(.27,.17,.2),dark(fit[2],.3))
			g.solid(Vector3(0,-.41,.08),Vector3(.18,.15,.1),"2c2d2a",.85)
		"bib":g.box(Vector3(0,-.32,.1),Vector3(.15,.16,.03),light(fit[2],.15),Vector3(0,0,.2))
		"bare":g.solid(Vector3(0,-.36,.09),Vector3(.13,.12,.05),skin,.6,Vector3.ZERO,6)

static func boots(g,fit,skin):
	match fit[3]:
		"gown","skirt":g.loft([[-.36,.12,.13,0],[-.1,.16,.17,-.01],[0,.15,.17,0]],skin,7)
		"bib","suit","vest":
			g.solid(Vector3(0,-.27,0),Vector3(.21,.3,.22),"2f3a2e" if fit[3]=="bib" else ("3a3a36" if fit[3]=="suit" else "8a6433"),.95)

static func sleeve(g,fit,s,skin):
	var c=fit[1]
	match fit[3]:
		"jump":
			g.rod(Vector3(-.03*s,-.6,.12),Vector3(-.035*s,-.67,.14),.105,"8d9092",1.,8)
			for j in 3:g.solid(Vector3(-.05*s,-.74-.08*j,.1-.01*j),Vector3(.05,.08,.05),"6d7072",.8)
		"longcoat","jacket","hood","suit","plaid","shroud":
			g.rod(Vector3(0,-.24,0),Vector3(-.03*s,-.6,.11),.115,c,.9,7)
			g.rod(Vector3(-.03*s,-.58,.105),Vector3(-.035*s,-.64,.13),.12,light(c,.14) if fit[3]!="suit" else Color("2e3133"),1.,7)
			if fit[3]=="plaid":g.rod(Vector3(0,-.36,.03),Vector3(0,-.41,.045),.119,light(c,.35),1.,7)
		"bare":
			g.solid(Vector3(0,-.1,0),Vector3(.21,.38,.22),skin,.95)
			g.solid(Vector3(.09*s,-.13,.03),Vector3(.05,.2,.13),"30475a",.6,Vector3.ZERO,5)
		"vest":g.rod(Vector3(0,-.18,0),Vector3(0,-.24,0),.12,"f2efc2",1.,8)
		"webbing":g.solid(Vector3(0,-.42,.03),Vector3(.18,.13,.19),"33352f",.9)

# ---- props used by arrivals

static func shared(key,fn,category=Geo.Paint.MACHINE):
	if not bare.has(key):
		var g=Geo.new()
		fn.call(g)
		bare[key]=g.mesh(category)
	return bare[key]

static func node(g,mesh_value,at,yaw):
	var n=MeshInstance3D.new()
	n.mesh=mesh_value
	g.level.add_child(n)
	n.position=at
	n.rotation.y=yaw
	return n

static func door(g,row):
	var wood=shared("door",func(m):
		for i in 5:m.box(Vector3(-.92+i*.46,1.12,0),Vector3(.44,2.2-.1*(i%2),.09),["6d4b30","7b5636","5f4029"][i%3])
		for y in [.45,1.72]:m.box(Vector3(0,y,.07),Vector3(2.3,.2,.07),"4f3625",Vector3(0,0,.05 if y<1. else -.04))
		m.box(Vector3(.7,1.08,.1),Vector3(.09,.24,.07),"a9a08a")
		m.solid(Vector3(-.2,1.2,.06),Vector3(.5,.36,.03),"2a1c15",.4,Vector3(PI*.5,0,.4),6),Geo.Paint.STRUCTURE)
	var n=node(g,wood,g.surface(row.door,.03),row.yaw)
	n.scale.x=row.wide
	row.home=n.position
	return n

static func smash(g,row):
	if is_instance_valid(row.node):row.node.queue_free()
	var out=(row.p-row.from).normalized()
	for i in 5:
		var board=node(g,g.arena.wreckage.model(5,"7b5636" if i%2 else "5f4029"),g.surface(row.door+out.orthogonal()*(i-2)*.4,.7+.2*(i%3)),row.yaw)
		board.scale=Vector3(1.1,1.,1.5)
		board.set_meta("salvage",["fragment",5,"7b5636" if i%2 else "5f4029"])
		g.arena.wreckage.launch(g,board,out.rotated((i-2)*.35)*(2.2+i%3),2.4+.6*(i%2),0.,.11)
	for i in 5:g.pyro.emit(g.Pyro.DUST,g.surface(row.door+out*.3,.3+.3*i),g.world(out*1.1,.4),1.1,.9,.04,.6)

static func carcass(g,p,yaw):
	var gore=g.blood
	var body=shared("carcass%d"%int(gore>0),func(m):
		m.solid(Vector3(0,.16,0),Vector3(.46,.26,.74),"5b6b7c",.86)
		m.solid(Vector3(.02,.14,-.52),Vector3(.24,.22,.27),"a58f7a",.8)
		m.solid(Vector3(.03,.2,-.6),Vector3(.25,.16,.2),"3a2a22",.7)
		for s in [-1,1]:
			m.rod(Vector3(s*.12,.12,.36),Vector3(s*.24,.1,.83),.1,"39414c",.8)
			m.rod(Vector3(s*.24,.1,.83),Vector3(s*(.2 if s<0 else .42),.09,1.2),.075,"39414c",.8)
			m.solid(Vector3(s*(.2 if s<0 else .42),.1,1.28),Vector3(.13,.13,.24),"2c2522")
			m.rod(Vector3(s*.24,.16,-.26),Vector3(s*.58,.07,-.05-.3*float(s>0)),.07,"5b6b7c",.75)
		if gore:
			m.solid(Vector3(.03,.29,.02),Vector3(.3,.05,.4),"6d1712",.7,Vector3.ZERO,7)
			for j in 4:m.rod(Vector3(-.13,.29,-.12+j*.085),Vector3(.02,.4,-.12+j*.085),.017,"e3d6b2",.5,4)
			for j in 5:m.solid(Vector3(.36*cos(j*2.4),.09,.4*sin(j*2.4)),Vector3(.13,.07,.16),"58140f",.6,Vector3(0,j,0),5),Geo.Paint.HOST)
	if gore:g.feel.gore.pool(g,p,.95,"6b1713",.0)
	var n=node(g,body,g.surface(p,.02),yaw)
	return n
