extends RefCounted
# One silhouette per specialist species and per elite strain. Drawn as a single
# extra mesh that takes the place of the old gear and hat, so nobody costs more
# draw calls than before. Rules, speed and hit width never read this file.
const G=preload("res://old/growths.gd")
const BONE=G.BONE
const IRON=G.IRON
const DARK=G.DARK
# id: width of the chest, both arms, head, stance.
# Stances: 1 stalk, 2 sprint, 3 ape, 4 waddle, 5 aim, 6 proud, 7 twitch,
# 8 shamble, 9 march, 10 raised club, 11 brawl, 12 sleepwalk.
# The plain walker, 0, has no row: he is the crowd the others stand out from.
const BUILD={
	1:[1.2,1.12,1.12,.92,8],2:[1.06,1.18,1.18,.95,0],3:[.92,.96,.96,1.04,0],4:[1.14,1.1,1.1,1.02,9],5:[1.1,1.02,1.02,1,9],6:[1.08,1,1.06,1.02,10],7:[1.1,1.2,1.2,.9,11],8:[1,1.08,1.08,.95,12],9:[.72,1.12,1.12,1.04,7],
	10:[.86,.95,.95,.9,2],11:[.8,.92,1.02,.86,13],12:[1.02,1.28,1.28,.88,1],13:[.95,1.05,1.05,.95,1],14:[.95,1.1,1.1,.92,1],15:[1.12,1.2,1.2,.82,1],17:[.88,1.22,1.22,.94,1],18:[.9,1,1,.9,2],19:[1.04,1.18,1.18,.9,1],
	20:[1.16,.95,1.42,.74,3],22:[1.16,1.12,1.12,.85,3],23:[1.1,1.,1.,.8,3],24:[1.14,1.1,1.1,.84,3],25:[1.04,1.,1.,.92,6],26:[1.06,1.06,1.06,.9,3],27:[1.04,1.,1.,.78,3],28:[1.1,1.1,1.1,.8,3],29:[1.18,1.22,1.22,.82,3],
	30:[1.04,.74,.74,1.25,5],31:[.95,.86,.86,.9,5],32:[1,.9,.9,1,5],33:[1.1,.84,.84,1,5],34:[1,1,1,.95,5],35:[.95,.95,.95,.92,7],36:[.9,.95,.95,1.1,5],37:[1.05,.9,.9,1,5],38:[1.05,1,1,.95,5],39:[1,.9,.9,1,5],
	40:[1.2,.84,.84,.74,4],41:[1.1,.9,.9,.8,4],42:[1.06,.95,.95,.9,4],43:[1.06,.95,.95,.9,4],44:[1.04,.95,.95,.88,7],45:[1.04,.95,.95,.8,4],46:[1,1,1,.92,7],47:[1.12,1,1,.86,4],48:[1.05,.92,.92,.88,4],49:[.96,.86,.86,.86,4],
	50:[.94,.95,.95,1.16,6],51:[1.08,1.05,1.05,.95,6],52:[1.06,1,1,.92,6],53:[1.06,.94,.94,.9,6],54:[1.02,.86,.86,.86,4],55:[.94,.95,.95,.9,6],56:[1.12,1.1,1.1,.95,6],57:[.92,1.08,1.08,.95,6],58:[.95,1.05,1.05,.95,6],59:[1.06,.8,.8,.7,4],
	60:[1,1,1,1,0],61:[1.1,.95,.95,.8,7],62:[1.14,1.36,1.36,.8,3],63:[1.12,.8,1.55,.86,7],64:[1.04,1.5,1.5,.95,3],65:[.92,.95,.95,1,1],66:[1,1,1,.92,6],67:[.92,1.05,1.05,.92,7],68:[1.12,.95,.95,.85,4],69:[1.14,1.1,1.1,.72,4],
	70:[1.04,1,1,.86,6],71:[1.1,1.06,1.06,.92,6],72:[1.06,1.08,1.08,.92,6],73:[1.1,1,1,1,4],74:[1.02,1.05,1.05,1,1],75:[1,1.1,1.1,.9,7],76:[1.1,1.05,1.3,.86,3],77:[1.14,1.1,1.1,.92,6],78:[1,1,1,1,1],79:[1.2,1.2,1.2,.86,3]}

# How tall and how wide a species and an elite stand. Read by rags.gd.
const STATURE={
	1:[1.12,.96],3:[.9,1.1],4:[1.1,.97],5:[1.,1.1],6:[1.12,1.05],7:[1.14,.93],9:[.8,1.22],
	10:[.9,1.02],11:[.86,1.12],13:[1.,.95],15:[1.22,.84],17:[.94,1.24],18:[.86,1.18],19:[1.16,1.1],
	20:[1.06,1.],22:[1.22,.98],23:[1.12,.92],24:[1.05,.88],25:[.9,1.05],26:[.88,1.14],27:[1.,1.1],28:[.94,1.16],29:[1.02,1.36],
	30:[1.14,.92],31:[.84,1.14],33:[1.2,.92],34:[.84,1.22],35:[.9,1.],36:[.9,1.12],37:[1.14,1.04],38:[1.24,.95],39:[.86,1.18],
	40:[1.16,.95],41:[1.,1.05],42:[.92,1.12],43:[1.1,1.],44:[1.04,.94],45:[1.02,.95],46:[1.,1.12],47:[1.2,1.],48:[.9,1.12],49:[.9,1.05],
	50:[.84,1.2],51:[1.12,1.18],52:[1.06,1.],54:[1.05,1.],55:[1.04,.86],56:[1.14,1.05],57:[.88,1.2],58:[.94,1.1],59:[1.1,1.],
	61:[1.12,.9],62:[1.22,1.],63:[1.28,.94],64:[1.,1.14],65:[1.02,.94],66:[.9,1.16],67:[.82,1.18],68:[1.1,1.],
	70:[1.04,1.16],71:[1.26,1.02],72:[1.14,1.12],73:[1.,1.1],74:[1.,1.06],75:[1.,1.12],76:[.92,1.14],77:[1.1,1.16],78:[.88,1.3],79:[1.2,1.16]}
# The frame of an elite says what it is good at: plates are wide, haste is
# tall and narrow, whatever bursts is thick. Its crest says the rest.
const RANK=[[1.12,1.24],[1.,1.36],[1.12,1.32],[1.3,1.2],[1.3,1.12],[1.42,1.06],[1.,1.32],[1.26,1.04],[1.42,1.18],[1.17,1.17],[1.36,1.26],[1.04,1.22],[1.5,1.06],[1.,1.2],[1.04,1.4],[1.5,1.24],
	[1.04,1.14],[1.36,1.24],[.94,1.4],[1.42,1.02],[1.6,1.16],[.94,1.26],[1.12,1.3],[1.32,1.12],[1.36,1.14],[1.1,1.2],[1.18,1.4],[1.5,1.],[1.,1.3],[.98,1.24],[1.02,1.12],[1.4,1.38]]
static func size(row):return Vector3(row[0],row[1],row[0])
static func stature(z):return size(STATURE.get(z.form,[1.,1.]))
static func rank(strain):return size(RANK[strain])
# Width of the trunk by kind, before a species changes it.
const GIRTH=[1.,.91,1.02,.82,.91,.99,1.31,1.47]
# The twenty old mutations of Story, Arcade and the range, and the species
# whose outline and stance each of them has.
const KIN=[0,44,50,5,2,14,61,48,42,8,57,53,35,51,40,41,15,58,68,62,34]

static func species(z,id):
	if id==16:
		# All legs: the belly of the wall crawler never fed.
		for n in z.torso.get_children():
			if str(n.get_meta("salvage",["",""])[1]).substr(1)=="growth27":n.scale=Vector3(.5,.62,.5)
		for n in z.limbs:n.scale=Vector3(1.22,1.,1.1)
	if not BUILD.has(id):return false
	strip(z,id)
	frame(z,id)
	# One arm of stone, the other withered.
	if id==27:
		z.limbs[0].scale=Vector3.ONE*.46
		z.limbs[1].scale=Vector3(1.3,1.14,1.3)
	# 1, 3 and 7 are told by their clothes, see rags.gd.
	if id not in [1,3,7,16,18,21]:add(z,"form%d"%id,func(g):body(g,id))
	return true

static func frame(z,id):
	var b=BUILD.get(id,[1.,1.,1.,1.,0])
	z.form=id
	z.build=0
	# Heavies grow up and back as well, sideways alone reads as a squashed body.
	var big=z.kind==6
	var size=Vector3(b[0]*(.9 if big else 1.),1.1 if big else 1.,1.2 if big else lerpf(1.,b[0],.8))
	z.torso.scale=Vector3(GIRTH[z.kind]*size.x,size.y,size.z)
	z.head.scale=Vector3(.906/pow(GIRTH[z.kind],.67),.94,.92)*b[3]/size
	for i in 2:z.arms[i].scale=Vector3.ONE*b[1+i]/size
	z.pivot.scale=stature(z)

static func role(z,type):
	var tint=["","a84427","bea53f","454c55","635848","9e4938","974735","804839","b55c31","463d2c","ac9470","728f82","3b4454","896535","748849","674432","5d5341","bc6b2a","682f36","685658","c49a39"][type]
	frame(z,KIN[type])
	if type in [3,8,10,17,18]:
		z.shield=48 if type!=3 else 89
		z.plate=z.piece(z.torso,"armor"+str(type),func(g):plate(g,type,tint))
	z.piece(z.torso,"gear"+str(type),func(g):gear(g,type,tint))
	if type in [3,8,17]:
		z.piece(z.head,"hat"+str(type),func(g):
			g.solid(Vector3(0,.201,0),Vector3(.461,.245,.48),tint,.727)
			g.solid(Vector3(0,.134,.028),Vector3(.498,.058,.553) if type!=17 else Vector3(.66,.05,.7),tint)
			if type in [3,8]:g.box(Vector3(0,.008,.232),Vector3(.422,.172,.063),"2f3c41",Vector3(-.153,0,0)))

# What stops the bullets of the five that carry a shield. It breaks off.
static func plate(g,type,tint):
	match type:
		3:
			g.solid(Vector3(0,.375,.066),Vector3(.561,.484,.401),tint,1.18)
			g.box(Vector3(.047,.259,.536),Vector3(.786,1.048,.097),"34373d",Vector3(-.111,0,0))
			for j in [-1,1]:g.box(Vector3(.047+.32*j,.259,.598),Vector3(.035,.957,.052),"97999b",Vector3(-.111,0,0))
			g.box(Vector3(.047,.54,.566),Vector3(.511,.129,.05),"8d9b99")
		10:
			for j in 4:g.solid(Vector3(0,.16+.13*j,.12),Vector3(.68-.05*j,.1,.46),G.tone(BONE,j),.9,Vector3(.1,0,0),8)
		18:
			for j in 5:g.solid(Vector3(.14*sin(j*2.4),.14+.11*j,.18),Vector3(.44,.2,.22),G.tone(tint,j),.6,Vector3(.2,j*.7,.3*sin(j)),6)
		_:
			g.solid(Vector3(0,.34,.06),Vector3(.58,.56,.44),tint,1.1,Vector3.ZERO,8)
			for s in [-1,1]:g.box(Vector3(.16*s,.34,.27),Vector3(.07,.54,.05),"e8dfb4" if type==17 else DARK)

static func gear(g,type,tint):
	match type:
		4:
			body(g,2)
			g.solid(Vector3(0,.4,-.16),Vector3(.44,.4,.24),tint,.8,Vector3.ZERO,7)
		15:
			# Everything he could carry, in one sack higher than his head.
			g.solid(Vector3(.04,.3,-.52),Vector3(.86,.5,.7),"8a6a44",1.02,Vector3(.1,0,.08),9)
			g.solid(Vector3(.05,.78,-.5),Vector3(.88,.52,.72),"97754c",.36,Vector3(-.1,.3,.1),9)
			g.rod(Vector3(.05,.98,-.46),Vector3(.07,1.16,-.42),.09,"7a5b38",1.7,7)
			for s in [-1,1]:g.rod(Vector3(.1*s,.95,-.4),Vector3(.2*s,.42,.2),.035,"4a3626",1.,5)
			for v in [[-.3,.86,-.3,"9aa2a4"],[.42,.7,-.4,"b8452f"],[-.42,.4,-.5,"c9a24a"]]:g.box(Vector3(v[0],v[1],v[2]),Vector3(.2,.28,.12),v[3],Vector3(.3,.5,.4))
		17:
			# The sign went through him and stayed.
			g.rod(Vector3(-.06,-.3,-.12),Vector3(.12,1.5,-.42),.04,"8d9192",1.,7)
			g.rod(Vector3(.12,1.4,-.38),Vector3(.12,1.4,-.31),.42,"b13e2a",1.,8)
			g.rod(Vector3(.12,1.4,-.32),Vector3(.12,1.4,-.29),.36,"c4513a",1.,8)
			g.box(Vector3(.12,1.4,-.28),Vector3(.52,.14,.03),"eadbb5")
			g.solid(Vector3(0,.3,-.2),Vector3(.2,.22,.14),"6d2019",.6,Vector3.ZERO,6)
			g.solid(Vector3(0,.2,0),Vector3(.58,.09,.48),"f2efc2",1.,Vector3.ZERO,8)
		18:
			# Its own skin, coming off in sheets.
			G.cape(g,"b08a7c",1.02,.66,.26)
			for s in [-1,1]:
				for j in 3:g.solid(Vector3((.36+.17*j)*s,.36-.08*j,-.1),Vector3(.26,.8-.14*j,.04),G.tone("a87566",j),.2,Vector3(PI,0,.34*s),5)
			g.solid(Vector3(0,.4,-.22),Vector3(.44,.5,.2),"8e2b2a",.8,Vector3.ZERO,7)
		19:
			# Dragged out of somewhere by the chains it still wears.
			for s in [-1,1]:
				g.solid(Vector3(.3*s,.6,0),Vector3(.32,.24,.44),IRON,.7,Vector3(0,0,-.3*s),6)
				var p=Vector3(.32*s,.6,-.2)
				for j in 9:
					var q=p+Vector3(.09*s,-.17+.012*j,-.16)
					g.rod(p,q,.05 if j%2 else .032,"7d8285" if j%2 else "5b5f62",1.,5)
					p=q
				G.horn(g,p,Vector3(0,.2,-1),Vector3(0,1.,.2),.34,.06,"7d8285",3)
			g.rod(Vector3(0,.66,0),Vector3(0,.76,.02),.24,"5b5f62",1.,10)
		3:
			g.box(Vector3(0,.4,-.32),Vector3(.44,.5,.22),"2c3138")
			G.pauldron(g,-1,.3,"39414a")
			G.pauldron(g,1,.3,"39414a")
		_:body(g,KIN[type])

# Old overlays of the first twenty mutations. Shields stay, they are rules.
static func strip(z,id):
	for node in [z.torso,z.head]:
		for n in node.get_children():
			var key=str(n.get_meta("salvage",["",""])[1]).substr(1)
			if key.begins_with("gear") or key.begins_with("hat") or key.begins_with("strain") or (id<10 or id in [39,73]) and key.begins_with("growth"):
				n.visible=false
				n.queue_free()

static func add(z,key,fn):
	return z.piece(z.torso,key,fn)

# Called when a piece on the ground outlives the run that made it.
static func rebuild(temp,key):
	if key.begins_with("form"):add(temp,key,func(g):body(g,key.to_int()))
	else:add(temp,key,func(g):crest(g,key.to_int()))

static func body(g,id):
	var up=Vector3.UP
	var back=Vector3(0,.35,-1)
	match id:
		2:
			# Half a man: open back, bare spine, what is left of the rest drags behind.
			g.solid(Vector3(0,0,-.02),Vector3(.5,.24,.4),"7a2a26",.8,Vector3.ZERO,8)
			G.ribs(g,Vector3(0,.2,-.08),3,.33,.14)
			for j in 6:g.solid(Vector3(0,.08+.12*j,-.25),Vector3(.1,.1,.2),G.tone(BONE,j,.05),.5,Vector3(-.3,0,0),5)
			G.rope(g,[Vector3(0,.02,-.05),Vector3(.15,-.3,-.03),Vector3(-.1,-.62,.03),Vector3(.09,-.96,.06)],.1,"8f3034",.45)
			G.rope(g,[Vector3(-.1,.0,-.05),Vector3(-.2,-.34,0),Vector3(-.06,-.7,.05)],.07,"a4484a",.4)
		4:
			# A scaffold pipe went in at the hip and out at the shoulder.
			g.rod(Vector3(-.34,.02,-.52),Vector3(.44,1.12,.34),.04,"a9aa9e",1.,7)
			g.rod(Vector3(.4,1.06,.3),Vector3(.45,1.13,.35),.075,G.RUST,1.,7)
			g.solid(Vector3(-.08,.4,-.24),Vector3(.24,.26,.08),"6d2019",.6,Vector3.ZERO,6)
			g.box(Vector3(.06,.3,-.34),Vector3(.46,.3,.2),"c9962c",Vector3(0,0,.12))
			g.rod(Vector3(-.06,.5,-.34),Vector3(.16,.52,-.34),.025,DARK,1.,5)
			for x in [-.26,.02,.27]:g.box(Vector3(x,.02,.22-.14*absf(x)),Vector3(.15,.2,.13),"5a3d28")
			g.rod(Vector3(.28,.04,.24),Vector3(.34,-.24,.28),.028,IRON,1.6,5)
		5:
			g.box(Vector3(0,.46,-.38),Vector3(.5,.62,.3),"4a5236")
			g.box(Vector3(0,.34,-.56),Vector3(.34,.28,.1),"3a402b")
			for s in [-1,1]:g.box(Vector3(.3*s,.34,-.38),Vector3(.13,.32,.22),"3f462f")
			g.rod(Vector3(-.36,.84,-.38),Vector3(.36,.84,-.38),.12,"8a7c52",1.,8)
			for s in [-1,1]:g.rod(Vector3(.2*s,.84,-.38),Vector3(.25*s,.84,-.38),.13,DARK,1.,8)
			g.rod(Vector3(-.42,.12,-.62),Vector3(.38,1.16,-.6),.032,DARK,1.,6)
			g.box(Vector3(-.3,.27,-.62),Vector3(.12,.36,.07),"5a4531",Vector3(0,0,-.66))
		6:
			for s in [-1,1]:
				g.solid(Vector3(.34*s,.6,0),Vector3(.3,.16,.42),"24375a",.8,Vector3(0,0,-.3*s),7)
				g.box(Vector3(.35*s,.69,0),Vector3(.1,.06,.3),"d8dcd8",Vector3(0,0,-.3*s))
				g.box(Vector3(.2*s,.7,.12),Vector3(.12,.08,.1),G.lit("ff3a34" if s>0 else "4a86ff",1.))
			# His riot shield hangs on his back now.
			g.box(Vector3(.04,.42,-.36),Vector3(.74,1.16,.05),"30363c",Vector3(0,0,.5))
			g.box(Vector3(.04,.42,-.375),Vector3(.62,1.04,.05),"8fa3ac",Vector3(0,0,.5))
			g.box(Vector3(.04,.48,-.395),Vector3(.6,.2,.03),"e8ebe6",Vector3(0,0,.5))
		8:
			# It stood in one place for so long that things grew on it.
			for s in [-1,1]:g.solid(Vector3(.27*s,.6,-.03),Vector3(.36,.22,.44),G.tone("5c6b36",s+1),.66,Vector3(0,0,-.3*s),7)
			g.solid(Vector3(0,.5,-.24),Vector3(.5,.46,.2),"4d5a30",.7,Vector3.ZERO,8)
			G.rope(g,[Vector3(-.06,.5,-.28),Vector3(-.12,.86,-.36),Vector3(.02,1.16,-.3),Vector3(-.04,1.4,-.34)],.05,"5a4531",.4,5)
			for v in [[-.24,1.12,-.4,.3],[.16,1.24,-.26,.32],[-.06,1.46,-.34,.36]]:g.solid(Vector3(v[0],v[1],v[2]),Vector3(v[3],v[3]*.7,v[3]),G.tone("6f7f3a",int(v[1]*10.)),.5,Vector3(.2,v[1],.1),6)
			for s in [-1,1]:G.rope(g,[Vector3(.2*s,.5,-.2),Vector3(.32*s,.2,.08),Vector3(.1*s,.02,.22),Vector3(-.16*s,-.2,.1)],.04,"5a4531",.5,5)
		9:
			G.ribs(g,Vector3(0,.2,-.04),4,.34,.11,"d6c8a4")
			g.solid(Vector3(0,.12,.14),Vector3(.3,.2,.08),"4a2a28",.7,Vector3.ZERO,6)
			for j in 6:g.solid(Vector3(0,.12+.11*j,-.24),Vector3(.09,.08,.15),"d6c8a4",.4,Vector3(-.3,0,0),5)
			for s in [-1,1]:
				g.rod(Vector3(.08*s,.62,.14),Vector3(.36*s,.64,.0),.035,"d6c8a4",1.,5)
				g.solid(Vector3(.2*s,.02,.06),Vector3(.16,.2,.22),"b3a486",.6,Vector3(0,0,.3*s),6)
		10:
			G.fan(g,Vector3(0,.6,-.14),Vector3(0,.7,-.8),up,4,.7,.34,.05,"b9674a",BONE)
			g.box(Vector3(0,.38,-.215),Vector3(.3,.27,.03),"e9e2cb",Vector3(.12,0,.05))
			g.box(Vector3(0,.38,-.235),Vector3(.07,.2,.03),"8b2f28",Vector3(.12,0,.05))
		11:
			for j in 4:g.solid(Vector3(0,.22+.13*j,-.27-.03*j),Vector3(.07,.36-.03*j,.3),G.tone("c4472f",j),.1,Vector3(-.9,0,0),4)
			for s in [-1,1]:g.solid(Vector3(.25*s,.58,.0),Vector3(.24,.2,.3),"8f3a30",.7,Vector3(0,0,-.3*s),7)
		12:
			for s in [-1,1]:
				G.sac(g,Vector3(.27*s,.55,-.08),Vector3(.2,.24,.22),"9ea053",0.,2)
				G.horn(g,Vector3(.3*s,.72,-.1),Vector3(s*.6,1,-.4),Vector3(s*.2,.6,1),.34,.06,BONE)
			for j in 4:g.solid(Vector3(0,.2+.12*j,-.24),Vector3(.2,.1,.13),"6f7440",.6,Vector3(-.4,0,0),6)
		13:
			G.cape(g,"2f3440",.86,.5,.16)
			g.solid(Vector3(0,.74,-.05),Vector3(.62,.34,.52),"353b48",.62,Vector3(.25,0,0),8)
			g.solid(Vector3(0,.98,-.02),Vector3(.44,.36,.46),"2a2f3a",.2,Vector3(.2,0,0),8,Vector3(0,0,-.16))
			for s in [-1,1]:g.solid(Vector3(.075*s,.86,.26),Vector3(.07,.045,.04),G.lit("ffe27a",1.),.8)
		14:
			G.fan(g,Vector3(0,.6,-.12),Vector3(0,.8,-.5),Vector3.RIGHT,9,1.35,.42,.055,"b04a2c","f0b45a")
			G.fan(g,Vector3(0,.42,-.18),Vector3(0,.4,-1),Vector3.RIGHT,7,1.2,.34,.05,"8d3a26","d99a4c")
		15:
			for j in 5:g.solid(Vector3(0,.08+.15*j,-.2-.05*sin(j*.8)),Vector3(.66-.05*absf(j-2),.2,.34),G.tone("8a5f4d",j),.78,Vector3(-.42,0,0),8)
			for s in [-1,1]:for j in 3:G.horn(g,Vector3(.3*s,.52-.05*j,.12),Vector3(.5*s,.1,1),Vector3(.1*s,-.8,.6),.42-.06*j,.06,BONE,3)
		17:
			for s in [-1,1]:
				G.horn(g,Vector3(.13*s,.9,.0),Vector3(.45*s,1,-.2),Vector3(.3*s,1,-.7),.56,.11,"3c3350",3)
				g.solid(Vector3(.09*s,.84,.27),Vector3(.09,.05,.04),G.lit("c58bff",1.),.8)
				for j in 3:g.solid(Vector3((.3+.12*j)*s,.36-.13*j,-.16),Vector3(.3,.42-.07*j,.03),G.tone("3f3752",j),.15,Vector3(PI,0,.5*s),4)
		19:
			for j in 6:g.solid(Vector3(0,.12+.13*j,-.26-.02*j),Vector3(.09,.42+.05*(j%2),.2),G.tone("e3d9bd",j,.04),.05,Vector3(-.85,0,0),5)
			for s in [-1,1]:
				G.horn(g,Vector3(.1*s,.94,.02),Vector3(.3*s,.5,-1),Vector3(.5*s,.8,-.4),.62,.08,BONE,5)
				g.solid(Vector3(.29*s,.6,0),Vector3(.3,.22,.42),"b8ad93",.62,Vector3(0,0,-.35*s),6)
			G.rope(g,[Vector3(0,.02,-.2),Vector3(.05,-.1,-.5),Vector3(-.05,-.2,-.78),Vector3(.08,-.12,-1.02)],.1,"a59a80",.15)
		20:
			g.solid(Vector3(0,.56,-.2),Vector3(.86,.44,.56),"8d6f78",.62,Vector3(-.2,0,.06),8)
			G.boulder(g,Vector3(.42,.62,-.02),Vector3(.52,.42,.56),"a07b80")
			for j in 3:g.solid(Vector3(.46,.36-.2*j,.05),Vector3(.33,.11,.35),"5c6063",.95,Vector3(0,0,.2),8)
			G.rope(g,[Vector3(-.3,.7,.1),Vector3(0,.32,.3),Vector3(.34,.1,.2)],.045,IRON,1.)
		22:
			for s in [-1,1]:G.pauldron(g,s,.44,"767d70","c9a24a",.62,.36)
			g.solid(Vector3(0,.4,.1),Vector3(.72,.6,.46),"6a7166",.82,Vector3.ZERO,8)
			g.solid(Vector3(0,.4,-.26),Vector3(.62,.56,.24),"596055",.8,Vector3.ZERO,8)
			g.solid(Vector3(0,.9,.02),Vector3(.44,.42,.46),"7d8476",.72,Vector3(.2,0,0),8)
			g.box(Vector3(0,.88,.26),Vector3(.32,.06,.05),G.lit("ff5a3c",1.),Vector3(.2,0,0))
			for s in [-1,1]:g.rod(Vector3(.2*s,.5,-.36),Vector3(.24*s,1.02,-.5),.07,DARK,1.15,8)
		23:
			for s in [-1,1]:G.horn(g,Vector3(.3*s,.66,-.05),Vector3(s,.4,0),Vector3(.2*s,1,.5),.5,.1,BONE)
			# The boss of a bull between the horns, cracked down the middle.
			for s in [-1,1]:
				g.solid(Vector3(.14*s,.9,.08),Vector3(.32,.2,.4),"8a7a5e" if s>0 else "7c6d54",.72,Vector3(.3,0,-.22*s),8)
				g.solid(Vector3(.29*s,.84,.02),Vector3(.2,.18,.26),"a3926f",.7,Vector3(.2,0,-.6*s),7)
			g.solid(Vector3(0,.84,.28),Vector3(.2,.16,.14),"6b5c47",.7,Vector3(.5,0,0),7)
		24:
			g.solid(Vector3(0,.6,-.06),Vector3(.9,.46,.62),"7c4a38",.6,Vector3(.2,0,0),8)
			for s in [-1,1]:G.horn(g,Vector3(.17*s,.88,.16),Vector3(s,.15,.1),Vector3(-.1*s,.5,1),.72,.115,BONE,5)
			G.fan(g,Vector3(0,.66,-.2),Vector3(0,1,-.6),Vector3.RIGHT,5,.9,.3,.055,"4f2c22")
			g.solid(Vector3(0,.72,.3),Vector3(.36,.24,.26),"a08b6c",.8,Vector3(.3,0,0),7)
		25:
			g.solid(Vector3(0,.38,.06),Vector3(.6,.52,.46),"5d6748",.88,Vector3.ZERO,8)
			for s in [-1,1]:G.pauldron(g,s,.32,"66704e","3a4030",.58,.33)
			for x in [-.17,0,.17]:g.box(Vector3(x,.27,.3),Vector3(.13,.2,.09),"4b5239")
			g.solid(Vector3(0,1.,-.02),Vector3(.5,.26,.54),"65704d",.7,Vector3(.1,0,0),9)
			g.box(Vector3(0,.9,.24),Vector3(.4,.13,.06),"20282b")
			g.box(Vector3(0,.4,-.32),Vector3(.44,.4,.2),"4b5239")
			g.rod(Vector3(.16,.5,-.4),Vector3(.2,1.3,-.46),.016,DARK,.5,4)
		26:
			G.ribs(g,Vector3(0,.1,-.12),4,.42,.14)
			for s in [-1,1]:for j in 3:G.horn(g,Vector3(.32*s,.62,-.14+.13*j),Vector3(.6*s,1,0),Vector3(.1*s,1,.1),.34+.08*(j%2),.06,BONE,3)
			g.solid(Vector3(0,.95,.08),Vector3(.42,.34,.42),BONE,.7,Vector3.ZERO,7)
			for s in [-1,1]:g.solid(Vector3(.09*s,.93,.28),Vector3(.1,.1,.05),DARK,.8)
		27:
			G.boulder(g,Vector3(0,.66,-.2),Vector3(.8,.46,.56),"8b8780",4)
			for j in 5:
				var x=-.3+.15*j
				g.rod(Vector3(x,.7,-.25),Vector3(x*1.3,1.16+.07*(j%2),-.3),.022,G.RUST,1.,5)
			G.boulder(g,Vector3(.76,-.2,.52),Vector3(.86,.84,.86),"97928a",4)
			g.rod(Vector3(.7,-.5,.5),Vector3(.86,.2,.5),.05,G.RUST,1.,5)
		28:
			g.rod(Vector3(.36,.72,-.75),Vector3(.36,.66,.8),.16,"6d4e34",1.,9)
			for z in [-.6,-.1,.4]:g.rod(Vector3(.36,.7,z),Vector3(.36,.7,z+.07),.18,IRON,1.,9)
			g.solid(Vector3(.36,.66,.86),Vector3(.38,.38,.26),IRON,.6,Vector3(PI*.5,0,0),7)
			G.pauldron(g,-1,.36,"7a5a3c")
		29:
			g.solid(Vector3(0,.6,-.16),Vector3(.94,.5,.62),"6d4540",.6,Vector3(-.15,0,0),8)
			for s in [-1,1]:
				for j in 3:G.horn(g,Vector3((.2+.13*j)*s,.78-.08*j,-.18),Vector3(.5*s,1,-.3),Vector3(.1*s,.8,.7),.52-.09*j,.09,"d8c69c")
				G.horn(g,Vector3(.14*s,.94,.0),Vector3(.8*s,.7,0),Vector3(.1*s,1,.2),.86,.11,"d8c69c",5)
				g.solid(Vector3(.2*s,.46,.24),Vector3(.18,.22,.08),G.lit("ff7a34",.8),.5,Vector3.ZERO,5)
			for j in 4:g.solid(Vector3(0,.2+.14*j,-.42),Vector3(.24,.05,.08),G.lit("ff7a34",.8),.7,Vector3(0,0,.3*(j%2)-.15),5)
		30:
			# One throat, wider than the man.
			G.sac(g,Vector3(0,.5,.34),Vector3(.37,.42,.34),"8fa42c",.4,5)
			G.maw(g,Vector3(0,.98,.3),Vector3(.34,.36,.18),Vector3(0,.4,1),"8fa83a",8)
			for s in [-1,1]:G.sac(g,Vector3(.3*s,.72,.02),.15,G.ACID,.5,0)
		31:
			g.solid(Vector3(0,.42,-.36),Vector3(.6,.7,.5),"e6e4da",.62,Vector3(-.2,0,0),9)
			for j in 5:g.rod(Vector3(-.28,.2+.12*j,-.4),Vector3(.28,.28+.1*j,-.44),.03,"bdbbb0",1.,4)
			for s in [-1,1]:
				for j in 2:G.rope(g,[Vector3(.2*s,.6-.1*j,-.2),Vector3((.6+.12*j)*s,.95-.12*j,-.25),Vector3((.86+.1*j)*s,.3-.25*j,.12)],.06,"4b4454",.15,5)
		32:
			G.fan(g,Vector3(0,.55,-.14),Vector3(0,.55,-.7),Vector3.RIGHT,11,1.4,.72,.038,"6f3f7a","f2e6c8")
			G.fan(g,Vector3(0,.36,-.18),Vector3(0,.25,-1),Vector3.RIGHT,8,1.1,.6,.036,"5c3468","f2e6c8")
		33:
			for s in [-1,1]:G.sac(g,Vector3(.3*s,.68,-.16),Vector3(.24,.28,.24),"8f9c34",.34,3)
			G.sac(g,Vector3(0,.4,-.4),Vector3(.26,.3,.24),"7e8c30",.3,3)
		34:
			g.box(Vector3(0,.38,-.3),Vector3(.44,.5,.22),"3e464e")
			for s in [-1,1]:G.coil(g,Vector3((.2+.1*s)*s,.56,-.34),.9+.16*s,.125,G.SPARK,5)
			G.arc(g,Vector3(-.1,1.34,-.34),Vector3(.3,1.64,-.34),G.SPARK,.036)
			g.solid(Vector3(0,1.,-.02),Vector3(.44,.24,.48),"d9a92e",.68,Vector3.ZERO,9)
		35:
			g.box(Vector3(0,.4,-.28),Vector3(.4,.46,.2),"4a4f52")
			G.dish(g,Vector3(.1,.98,-.38),.6,Vector3(.4,.7,.6))
			g.rod(Vector3(.05,.5,-.34),Vector3(.1,.96,-.38),.05,IRON,1.,6)
			g.rod(Vector3(-.2,.5,-.34),Vector3(-.3,1.36,-.4),.018,DARK,1.,4)
			for j in 3:g.rod(Vector3(-.42+.03*j,1.06+.11*j,-.38),Vector3(-.14-.03*j,1.08+.11*j,-.38),.014,"b9bcb0",1.,4)
		36:
			G.maw(g,Vector3(0,.96,.34),Vector3(.62,.72,.36),Vector3(0,.25,1),"c0607a",12)
			for j in 4:g.solid(Vector3(0,.52+.09*j,.16+.03*j),Vector3(.24+.05*j,.07,.24+.05*j),"b8707f",.94,Vector3(.5,0,0),9)
		37:
			# Winter grew out of one shoulder and took the arm.
			G.crystals(g,Vector3(.32,.58,-.1),Vector3(.75,1,-.3),6,1.02,.17)
			G.crystals(g,Vector3(.42,.4,.04),Vector3(1,.1,.2),3,.6,.13)
			G.crystals(g,Vector3(0,.76,.3),Vector3(0,-.1,1),4,.34,.07)
			g.solid(Vector3(0,.42,.18),Vector3(.34,.36,.12),G.lit(G.FROST,.35),.7,Vector3.ZERO,7)
		38:
			for s in [-1,1]:G.drum(g,Vector3(.23*s,.44,-.4),.88,.21,"a8432c",Vector3(.12,0,-.16*s),"e8c25a" if s>0 else "")
			G.rope(g,[Vector3(.16,.9,-.34),Vector3(.42,.7,-.1),Vector3(.3,.72,.3),Vector3(.08,.8,.4)],.045,DARK,1.)
			G.flames(g,Vector3(0,.82,.42),2,.3,.05)
		39:
			g.rod(Vector3(.3,.82,-.66),Vector3(.3,.74,.94),.085,"c9b88f",.8,7)
			for s in [-1,1]:G.rope(g,[Vector3(.3,.74,.74),Vector3(.3+.48*s,.84,.6),Vector3(.3+.86*s,.8,.1)],.085,BONE,.3)
			g.rod(Vector3(-.54,.8,.1),Vector3(.3,.8,-.5),.022,"efe6cc",1.,4)
			g.rod(Vector3(1.14,.8,.1),Vector3(.3,.8,-.5),.022,"efe6cc",1.,4)
			for j in 4:g.rod(Vector3(-.2+.08*j,.2,-.28),Vector3(-.25+.1*j,.86,-.4),.03,BONE,.2,5)
		40:
			g.solid(Vector3(0,.14,.14),Vector3(.96,.42,.92),"b99a78",.94,Vector3.ZERO,10)
			g.solid(Vector3(0,.42,.13),Vector3(.92,.36,.88),"c9ab84",.66,Vector3.ZERO,10)
			g.solid(Vector3(0,-.12,.12),Vector3(.66,.2,.62),"9f8262",1.4,Vector3.ZERO,10)
			for j in 7:
				var a=j*2.4
				G.sac(g,Vector3(.4*cos(a),.24+.16*sin(a*1.7),.16+.36*sin(a)),.085,"e8a03c",.6,0)
			g.box(Vector3(0,.2,.6),Vector3(.03,.42,.03),"7a3a2c")
		41:
			G.cluster(g,Vector3(0,.48,-.34),Vector3(.32,.3,.2),7,.17,"8a9a4a",.25)
			for s in [-1,1]:
				g.rod(Vector3(.24*s,.6,-.2),Vector3(.5*s,1.1,-.26),.028,"5a4531",1.,5)
				g.rod(Vector3(.5*s,1.1,-.26),Vector3(.62*s,1.06,-.2),.02,"5a4531",1.,4)
				G.jar(g,Vector3(.62*s,.88,-.2),.24,.085,"cfe04a",.9)
			g.solid(Vector3(0,.98,.0),Vector3(.44,.3,.46),"5c6140",.5,Vector3(.1,0,0),8)
		42:
			g.rod(Vector3(0,.1,-.36),Vector3(0,.76,-.4),.25,"6a3d2a",1.08,11)
			for y in [.2,.42,.66]:g.rod(Vector3(0,y,-.37),Vector3(0,y+.05,-.375),.285,DARK,1.,11)
			for j in 4:g.box(Vector3(-.16+.11*j,.32,-.62),Vector3(.05,.16,.03),G.lit(G.FLAME,1.))
			G.flames(g,Vector3(0,.76,-.4),5,.62,.16)
		43:
			for s in [-1,1]:G.jar(g,Vector3(.22*s,.62,-.38),1.02,.19,G.ACID,.8)
			G.rope(g,[Vector3(-.22,1.13,-.38),Vector3(0,1.32,-.32),Vector3(.22,1.13,-.38)],.05,DARK,1.)
			G.rope(g,[Vector3(.3,.3,-.3),Vector3(.4,.05,.0),Vector3(.24,-.1,.24)],.04,"5d6b2a",.5)
			g.box(Vector3(0,.5,-.54),Vector3(.12,.4,.04),"d8c43a")
		44:
			for j in 7:
				var a=-1.3+j*.43+PI
				var p=Vector3(sin(a)*.34,.36,cos(a)*.3)
				g.rod(p-Vector3(0,.2,0),p+Vector3(0,.2,0),.075,"c23a2a",1.,8)
				g.rod(p+Vector3(0,.2,0),p+Vector3(.03,.34,-.03),.014,"e8dcc0",1.,4)
			g.box(Vector3(0,.36,.28),Vector3(.26,.2,.08),"2f3338")
			g.box(Vector3(0,.39,.325),Vector3(.18,.09,.02),G.lit("ff3a2c",1.))
			G.drum(g,Vector3(0,.74,-.3),.7,.13,"b8382a",Vector3(0,0,PI*.5),"f0c23c")
		45:
			G.cap(g,Vector3(-.02,.62,-.14),.42,"c9793f",Vector3(0,.12,0))
			G.cap(g,Vector3(.34,.52,-.16),.22,"d99a58")
			G.cap(g,Vector3(-.34,.46,-.18),.25,"b86a3a")
			G.cap(g,Vector3(.1,.24,-.3),.18,"d99a58",Vector3(0,0,-.1))
		46:
			for s in [-1,1]:
				g.box(Vector3(.17*s,.34,-.32),Vector3(.28,.34,.24),"2d3f5c")
				g.box(Vector3(.17*s,.53,-.32),Vector3(.26,.05,.22),"c9ccc4")
				G.rope(g,[Vector3(.17*s,.55,-.32),Vector3(.5*s,.86,-.2),Vector3(.52*s,.3,.1),Vector3(.3*s,.04,.25)],.035,"c43a2c" if s>0 else DARK,1.)
				G.horn(g,Vector3(.26*s,.62,-.1),Vector3(.3*s,1,0),Vector3(-.3*s,1,0),.5,.04,"c98a4c",3)
			G.arc(g,Vector3(-.26,1.08,-.1),Vector3(.26,1.08,-.1),G.SPARK,.034)
		47:
			g.solid(Vector3(0,.5,-.44),Vector3(1.04,.98,.62),G.lit("9fdcf2",.35),.72,Vector3(-.1,.1,.05),6)
			G.crystals(g,Vector3(.22,.7,-.34),Vector3(.4,1,-.1),4,.44,.09)
			G.crystals(g,Vector3(-.26,.62,-.32),Vector3(-.6,1,-.1),4,.38,.09)
			for s in [-1,1]:for j in 3:g.solid(Vector3(.3*s,.3-.0*j,.1-.16*j),Vector3(.07,.3+.05*j,.07),G.lit(G.FROST,.4),1.,Vector3(PI,0,0),5)
		48:
			G.maw(g,Vector3(0,.5,-.26),Vector3(.52,.62,.2),Vector3(0,.4,-1),"9a4a5c",10)
			for j in 6:
				var a=j*2.4
				var p=Vector3(.13*cos(a),.5+.16*sin(a),-.28)
				G.rope(g,[p,p+Vector3(.2*cos(a),.34,-.28),p+Vector3(.5*cos(a),.62+.1*(j%2),-.1),p+Vector3(.58*cos(a),.46,.2)],.075,"e2a0a6",.55)
		49:
			G.sac(g,Vector3(0,1.02,-.3),Vector3(.4,.46,.4),"a9b58a",.3,4)
			for s in [-1,1]:G.sac(g,Vector3(.42*s,.74,-.2),Vector3(.26,.32,.26),"98a878",.3,2)
			for j in 3:g.rod(Vector3(-.2+.2*j,.42,-.24),Vector3(-.16+.16*j,.76,-.3),.035,"6d7450",1.,5)
		50:
			G.maw(g,Vector3(0,.98,.24),Vector3(.38,.66,.3),Vector3(0,.55,1),"d0533e",12)
			g.rod(Vector3(0,.3,-.26),Vector3(0,1.2,-.42),.04,"5a4531",1.,5)
			for s in [-1,1]:g.rod(Vector3(.04*s,1.18,-.4),Vector3(.44*s,1.3,-.2),.06,"d98a2e",3.1,9)
		51:
			G.pole(g,Vector3(-.2,.3,-.32),1.36,"a42f28",BONE,Vector3(0,0,-.1),.72)
			for s in [-1,1]:g.solid(Vector3(.33*s,.64,0),Vector3(.34,.09,.42),"c9a24a",.86,Vector3(0,0,-.25*s),7)
			g.solid(Vector3(0,1.04,0),Vector3(.52,.16,.54),"39424b",1.12,Vector3(-.1,0,0),9)
			g.box(Vector3(0,.98,.26),Vector3(.36,.04,.2),DARK)
		52:
			for j in 5:
				var a=PI*.5+(j-2)*.62
				var p=Vector3(cos(a)*.72,.72+.34*sin(a),-.24)
				g.solid(p,Vector3(.27,.4,.05),G.lit("67cfe0",.55),.8,Vector3(0,0,a-PI*.5),6)
			g.rod(Vector3(0,.3,-.24),Vector3(0,1.02,-.3),.05,IRON,1.,6)
		53:
			G.sac(g,Vector3(.02,.48,.3),Vector3(.21,.24,.17),"e0302c",.9,4)
			for s in [-1,1]:
				g.rod(Vector3(.24*s,.4,-.24),Vector3(.34*s,1.26,-.3),.02,"c9ccc4",1.,4)
				g.solid(Vector3(.34*s,1.12,-.3),Vector3(.2,.3,.1),G.lit("e8584a" if s>0 else "8fe07a",.6),.8,Vector3.ZERO,6)
				G.rope(g,[Vector3(.34*s,.96,-.3),Vector3(.4*s,.6,0),Vector3(.08*s,.5,.28)],.022,"b03a34",1.,4)
		54:
			g.solid(Vector3(0,.24,-.6),Vector3(.94,.72,1.),"8a5a62",.66,Vector3(-1.2,0,0),9)
			for j in 9:
				var a=j*2.4
				G.sac(g,Vector3(.34*cos(a),.5+.05*(j%2),-.6+.36*sin(a)),.13,"efa23e",.65,0)
			for s in [-1,1]:G.rope(g,[Vector3(.3*s,.3,-.4),Vector3(.7*s,.4,-.6),Vector3(.76*s,-.4,-.6)],.07,"5e3a42",.3)
		55:
			g.box(Vector3(0,.36,-.28),Vector3(.38,.42,.2),"5d5340")
			for s in [-1,1]:g.rod(Vector3(.2*s,.4,-.3),Vector3(.03*s,1.96,-.34),.03,IRON,1.,4)
			for j in 6:g.rod(Vector3(-.15+.02*j,.6+.21*j,-.31),Vector3(.13-.02*j,.72+.21*j,-.31),.02,IRON,1.,4)
			g.rod(Vector3(-.34,1.5,-.33),Vector3(.34,1.5,-.33),.022,IRON,1.,4)
			g.solid(Vector3(0,2.08,-.34),Vector3(.36,.34,.36),G.lit("ff4030",1.),.7,Vector3.ZERO,8)
			g.solid(Vector3(0,2.28,-.34),Vector3(.42,.08,.42),DARK,.7,Vector3.ZERO,8)
		56:
			for s in [-1,1]:
				var tip=G.horn(g,Vector3(.12*s,1.,-.02),Vector3(.9*s,.7,-.2),Vector3(.1*s,1,.1),.74,.07,BONE,4)
				for j in 2:G.horn(g,Vector3((.36+.14*j)*s,1.18+.14*j,-.1),Vector3(.2*s,1,.4),Vector3(0,1,.5),.26,.045,BONE,2)
			g.rod(Vector3(0,.3,-.26),Vector3(0,.42,-.56),.36,"7a4a32",1.,11)
			g.rod(Vector3(0,.42,-.56),Vector3(0,.43,-.585),.33,"dccdaa",1.,11)
			for j in 6:g.rod(Vector3(.34*cos(j*1.05),.3+.34*sin(j*1.05),-.26),Vector3(.34*cos(j*1.05+.5),.42+.34*sin(j*1.05+.5),-.56),.018,"dccdaa",1.,4)
		57:
			for j in 5:
				for s in [-1,1]:
					var h=.5+.13*j
					G.rope(g,[Vector3(.06*s,.18+.12*j,-.24),Vector3(.5*s,h+.1,-.4),Vector3((.62-.05*j)*s,h+.42,-.2),Vector3((.36-.04*j)*s,h+.62,.02)],.05,G.tone(BONE,j,.04),.2,5)
			g.solid(Vector3(0,.95,.02),Vector3(.38,.36,.42),BONE,.66,Vector3.ZERO,7)
		58:
			g.rod(Vector3(.44,-.62,.24),Vector3(.44,1.2,.1),.04,"6d5236",1.,6)
			G.rope(g,[Vector3(.44,1.18,.1),Vector3(.44,1.44,.02),Vector3(.44,1.46,.28),Vector3(.44,1.2,.36)],.045,"6d5236",.6)
			for j in 3:G.rope(g,[Vector3(.3+.14*j,1.1-.05*j,.1),Vector3(.28+.16*j,.84-.05*j,.12),Vector3(.32+.14*j,.66-.07*j,.18)],.05,"9d4a72",.5)
			g.solid(Vector3(0,1.04,0),Vector3(.9,.2,.9),"a58a52",.24,Vector3(.1,0,0),10)
			g.solid(Vector3(0,.94,0),Vector3(.92,.04,.92),"7f6839",1.,Vector3(.1,0,0),10)
		59:
			for j in 5:g.solid(Vector3(.03*sin(j*2.),.2+.27*j,-.24),Vector3(.82-.14*j,.34,.66-.1*j),G.tone("a5744a",j),.8,Vector3(.06,j*.5,.05),8)
			for j in 8:
				var a=j*2.4
				g.solid(Vector3((.36-.028*j)*cos(a),.26+.14*j,-.24+(.3-.02*j)*sin(a)),Vector3(.13,.13,.13),G.lit("ffb23c",.9),.7,Vector3.ZERO,6)
		60:
			# The trunk lies flat, so up is -Z here. Somebody stands in the abdomen
			# up to the hips, arms wide, and a sting comes over his head.
			g.solid(Vector3(0,.06,-.86),Vector3(.52,.4,.7),"a08a7c",1.2,Vector3.ZERO,8)
			g.solid(Vector3(0,.08,-1.24),Vector3(.86,.44,.3),"b39a88",.8,Vector3.ZERO,8)
			g.solid(Vector3(0,.18,-1.5),Vector3(.32,.36,.32),"b7a28f",.8,Vector3(.3,0,0),8)
			G.maw(g,Vector3(0,.34,-1.48),Vector3(.24,.24,.12),Vector3(0,1,-.1),"9a4a4c",7)
			for s in [-1,1]:
				G.rope(g,[Vector3(.36*s,.1,-1.24),Vector3(.84*s,.2,-1.46),Vector3(1.06*s,.62,-1.2)],.12,"a08a7c",.6,7)
				for j in 3:G.horn(g,Vector3(1.06*s,.62,-1.2),Vector3((.3*(j-1)+.2)*s,1,.2),Vector3(0,.6,.8),.34,.045,BONE,3)
			G.rope(g,[Vector3(0,-1.,-.5),Vector3(.1,-1.5,-1.),Vector3(.1,-1.3,-1.7),Vector3(0,-.7,-2.1),Vector3(-.04,-.1,-2.)],.17,"5a3e5e",.4,7)
			G.horn(g,Vector3(-.04,-.1,-2.),Vector3(0,1,.1),Vector3(0,.4,1),.4,.09,BONE,3)
		61:
			G.maw(g,Vector3(0,.42,-.24),Vector3(.62,.8,.24),Vector3(0,.5,-1),"8d3a48",12)
			G.rope(g,[Vector3(0,.3,-.3),Vector3(.12,.4,-.66),Vector3(-.1,.62,-.9)],.09,"d86a78",.3)
			for s in [-1,1]:g.solid(Vector3(.3*s,.6,.0),Vector3(.26,.16,.34),"6e5f41",.7,Vector3(0,0,-.3*s),6)
		62:
			for s in [-1,1]:
				g.solid(Vector3(.36*s,.62,-.02),Vector3(.44,.4,.5),"b0483a",.66,Vector3(0,0,-.2*s),8)
				G.rope(g,[Vector3(.4*s,.5,.2),Vector3(.5*s,.1,.3),Vector3(.44*s,-.3,.36)],.045,IRON,1.)
				for j in 3:g.rod(Vector3(.42*s,.66,-.16+.14*j),Vector3(.62*s,.84,-.18+.16*j),.03,IRON,.2,5)
			for j in 4:g.solid(Vector3(0,.24+.13*j,-.25),Vector3(.32,.06,.09),"d8604a",.8,Vector3.ZERO,6)
		63:
			for j in 6:
				var a=j*2.4
				g.solid(Vector3(.18+.2*cos(a),.48+.18*sin(a),-.12+.1*sin(a*2.)),Vector3(.36,.32,.38),G.tone("c98a86",j),.66,Vector3(.2,a,.2),7)
			G.eye(g,Vector3(.42,.74,.16),.1,"9fe07a",Vector3(.3,.5,1))
			G.eye(g,Vector3(.16,.82,-.1),.07,"9fe07a",Vector3(0,1,.2))
		64:
			for j in 4:g.solid(Vector3(0,.16+.16*j,-.18),Vector3(.86-.06*j,.17,.5),G.tone(BONE,j,.05),.86,Vector3(-.1,0,0),8)
			G.ribs(g,Vector3(0,.12,-.06),4,.5,.14)
			# Two great skulls for shoulders and a slab where the head was.
			for s in [-1,1]:
				g.solid(Vector3(.62*s,.74,-.02),Vector3(.56,.5,.62),"e8dcb8",.7,Vector3(.1,0,-.2*s),8)
				g.solid(Vector3(.66*s,.52,.2),Vector3(.34,.2,.3),"cfc096",.8,Vector3.ZERO,7)
				for e in [-1,1]:g.solid(Vector3(.62*s+.12*e,.78,.27),Vector3(.13,.13,.06),DARK,.8)
			g.solid(Vector3(0,.98,-.04),Vector3(.5,.56,.44),G.tone(BONE,1),.5,Vector3(.15,0,0),6)
		65:
			G.maw(g,Vector3(0,.94,.26),Vector3(.5,.5,.24),Vector3(0,.5,1),"a02c38",13)
			for j in 6:g.solid(Vector3(.03*sin(j*2.),.1+.13*j,-.26+.02*j),Vector3(.46-.03*absf(j-3),.17,.36),G.tone("6d2a3c",j),.8,Vector3(-.3,0,0),8)
		66:
			G.sac(g,Vector3(0,.42,.24),.17,"8a5ae0",1.,0)
			for j in 9:
				var a=j*TAU/9.
				G.boulder(g,Vector3(.78*cos(a),.5+.16*sin(a*2.),.78*sin(a)),Vector3.ONE*(.2+.07*(j%3)),"6a6378",2)
			for j in 3:g.solid(Vector3(0,.86+.16*j,-.12),Vector3(.16,.2,.16),G.lit("9a6cf0",.8),.3,Vector3(.2,j*1.,0),5)
		67:
			for j in 7:
				var a=j*2.4
				var p=Vector3(.42*cos(a),.46+.3*sin(a*1.3),-.12+.26*sin(a))
				g.solid(p,Vector3(.16,.46,.05),G.lit("8ff0e2",.75),.1,Vector3(.3*sin(a),a,.4*cos(a)),4)
			g.solid(Vector3(0,.42,-.3),Vector3(.5,.62,.05),G.lit("6fd8cc",.5),.7,Vector3(-.1,0,0),6)
		68:
			g.loft([[.4,.42,.36,-.24],[.62,.46,.4,-.32],[.84,.52,.36,-.42],[.95,.3,.24,-.46]],"a08a7c",9)
			g.solid(Vector3(-.04,1.1,-.42),Vector3(.3,.34,.32),"b7a28f",.8,Vector3(-.2,.3,.25),8)
			for s in [-1,1]:
				g.solid(Vector3(-.04+.07*s,1.12,-.25),Vector3(.07,.06,.04),DARK,.8)
				G.rope(g,[Vector3(.24*s,.9,-.44),Vector3(.52*s,1.08,-.3),Vector3(.62*s,.92,.02)],.085,"a08a7c",.55)
		69:
			g.solid(Vector3(0,.22,.12),Vector3(.86,.68,.72),"8a5058",.84,Vector3.ZERO,9)
			G.maw(g,Vector3(0,.24,.5),Vector3(.72,.6,.32),Vector3(0,.35,1),"b8404a",13)
			G.rope(g,[Vector3(0,.18,.4),Vector3(.1,.1,.74),Vector3(-.08,-.1,.92)],.09,"e0707c",.4)
		70:
			g.solid(Vector3(0,.4,-.28),Vector3(.62,.56,.3),"39424b",.84,Vector3.ZERO,8)
			for x in [-.3,0,.3]:G.coil(g,Vector3(x,.62,-.3),.54+.2*float(x==0),.1)
			G.arc(g,Vector3(-.3,1.16,-.3),Vector3(0,1.36,-.3),G.SPARK,.035)
			G.arc(g,Vector3(.3,1.16,-.3),Vector3(0,1.36,-.3),G.SPARK,.035)
			for s in [-1,1]:g.solid(Vector3(.36*s,.6,.0),Vector3(.3,.14,.4),"39424b",.8,Vector3(0,0,-.3*s),7)
		71:
			for s in [-1,1]:G.crystals(g,Vector3(.34*s,.62,-.06),Vector3(1.*s,1,-.2),6,.84,.14)
			for j in 6:
				var a=j*TAU/6.
				g.rod(Vector3(.17*sin(a),.98,.17*cos(a)),Vector3(.28*sin(a),1.3+.1*(j%2),.28*cos(a)),.05,G.lit(G.FROST,.6),.08,5)
			g.solid(Vector3(0,.4,.14),Vector3(.52,.46,.24),G.lit("8fd4ee",.25),.8,Vector3.ZERO,7)
		72:
			for s in [-1,1]:
				G.horn(g,Vector3(.13*s,1.,.04),Vector3(s,.6,0),Vector3(.0,1,.5),.6,.09,"3a2822")
				G.flames(g,Vector3(.32*s,.62,-.12),3,.48,.09)
				g.solid(Vector3(.3*s,.58,0),Vector3(.32,.2,.42),"3a2a26",.7,Vector3(0,0,-.3*s),7)
			for j in 5:g.solid(Vector3(.1*sin(j*2.3),.14+.12*j,-.23),Vector3(.3,.045,.08),G.lit(G.FLAME,1.),.7,Vector3(0,0,.5*sin(j*1.9)),5)
		73:
			# Below the ribs it has already run down to the road.
			g.loft([[-.96,1.3,1.16,-.06],[-.86,1.04,.94,-.05],[-.5,.78,.7,-.04],[-.1,.66,.58,-.02],[.24,.58,.5,0],[.4,.4,.38,0]],"5d6238",10)
			for j in 11:
				var a=j*2.4
				var out=Vector3(cos(a),0,sin(a))
				var low=-.5-.44*absf(sin(j*1.9))
				G.rope(g,[out*.29+Vector3(0,.28,0),out*.39+Vector3(0,-.3+.2*sin(j),0),out*(.46-.16*low)+Vector3(0,low,0)],.05+.03*(j%2),G.lit("a9cc34",.55) if j%3==0 else Color(G.tone("747c3e",j)),1.2,5)
			G.cluster(g,Vector3(0,.66,-.2),Vector3(.3,.2,.2),5,.15,"a8cc2a",.7)
		74:
			G.cluster(g,Vector3(0,.58,-.22),Vector3(.36,.24,.2),6,.17,"c22a30",.6)
			for j in 5:G.rope(g,[Vector3(-.28+.14*j,.5,-.28),Vector3(-.4+.2*j,.42,-.62),Vector3(-.36+.18*j,.12,-.92),Vector3(-.42+.21*j,.2,-1.12)],.05,"8d1a22",.2,5)
		75:
			for j in 8:
				var a=PI+(j-3.5)*.42
				var p=Vector3(sin(a)*.24,.42+.05*(j%3),cos(a)*.2)
				var out=Vector3(sin(a),0,cos(a))
				G.rope(g,[p,p+out*.34+Vector3(0,.34,0),p+out*.6+Vector3(0,.5+.1*(j%2),0),p+out*.66+Vector3(.1*sin(j*2.),.3,.18)],.075,"2f2a3c",.25,6)
			for j in 4:G.eye(g,Vector3(-.21+.14*j,.62+.07*(j%2),-.22),.07,"4fe0e8",Vector3(0,.8,-.6))
		76:
			g.box(Vector3(0,.42,-.34),Vector3(.62,.5,.36),"6f7467")
			for j in 4:g.box(Vector3(-.2+.13*j,.72,-.34),Vector3(.08,.1,.3),IRON)
			for s in [-1,1]:g.rod(Vector3(.24*s,.64,-.44),Vector3(.32*s,1.16,-.56),.075,DARK,1.1,8)
			for s in [-1,1]:g.box(Vector3(.24*s,.34,-.53),Vector3(.09,.2,.03),G.lit("ffae3c",1.))
			# The arm of a small excavator, elbow over his head.
			g.rod(Vector3(.36,.56,-.1),Vector3(.7,1.36,-.16),.12,"c9862e",.9,8)
			g.rod(Vector3(.7,1.36,-.16),Vector3(.98,.74,.42),.1,"c9862e",.8,8)
			g.rod(Vector3(.44,.6,.04),Vector3(.8,1.16,.06),.045,"d8dad2",1.,6)
			g.solid(Vector3(1.,.6,.48),Vector3(.42,.3,.4),"8a8d86",1.25,Vector3(.3,0,0),6)
			for j in 3:G.horn(g,Vector3(.86+.14*j,.46,.58),Vector3(0,-1,.3),Vector3(0,-.6,-.4),.3,.05,IRON,3)
		77:
			G.cape(g,"35507c",.92,.62,.1)
			for s in [-1,1]:G.pauldron(g,s,.4,"c0a04c","f0dc9a",.64,.36)
			for j in 5:g.solid(Vector3(0,1.02+.05*sin(j*.8),.16-.12*j),Vector3(.06,.36,.14),"3f62a0",.7,Vector3(-.2*j,0,0),5)
			g.solid(Vector3(0,.93,.04),Vector3(.42,.3,.46),"c0a04c",.8,Vector3.ZERO,8)
		78:
			G.cape(g,"1f1d24",1.05,.6,.24)
			g.solid(Vector3(0,.98,-.02),Vector3(.5,.5,.52),"26232c",.12,Vector3(.2,0,0),8,Vector3(0,0,-.22))
			g.solid(Vector3(0,.88,.22),Vector3(.24,.28,.1),"e6dcc0",.7,Vector3.ZERO,7)
			for s in [-1,1]:
				g.solid(Vector3(.06*s,.9,.28),Vector3(.07,.06,.04),G.lit("ff4a3c",1.),.8)
				for j in 4:G.horn(g,Vector3(.2*s,.62-.06*j,-.24),Vector3(.8*s,.9-.4*j,-.5),Vector3(.5*s,-.3,-.6),.72-.1*j,.055,BONE,3)
		79:
			g.solid(Vector3(0,.6,-.18),Vector3(1.02,.56,.66),"5a3634",.58,Vector3(-.15,0,0),8)
			for s in [-1,1]:
				G.horn(g,Vector3(.17*s,.96,.0),Vector3(s,.7,-.3),Vector3(.1*s,.9,.7),.84,.12,"d8c69c",5)
				for j in 3:G.horn(g,Vector3((.3+.1*j)*s,.76-.1*j,-.26),Vector3(.5*s,1,-.5),Vector3(.2*s,1,-.1),.46,.08,"d8c69c",3)
			for j in 5:g.solid(Vector3(.16*sin(j*2.1),.3+.12*j,-.46+.02*j),Vector3(.34,.05,.08),G.lit("ff5a2c",1.),.7,Vector3(0,0,.5*sin(j*2.)),5)


# --- Elites ------------------------------------------------------------------
# The first strain takes the whole upper outline and one loud colour.
static func crest(g,id):
	match id:
		0:for s in [-1,1]:G.flames(g,Vector3(.27*s,.6,-.12),4,.66,.1)
		1:
			for s in [-1,1]:G.coil(g,Vector3(.27*s,.56,-.14),.58,.1)
			G.arc(g,Vector3(-.27,1.16,-.14),Vector3(.27,1.16,-.14),G.SPARK,.04)
		2:
			G.cluster(g,Vector3(0,.62,-.24),Vector3(.38,.3,.2),6,.21,"7f9a2c",.6)
			G.jar(g,Vector3(0,1.02,-.32),.3,.12,"d6f04a",.9)
		3:for s in [-1,1]:G.crystals(g,Vector3(.24*s,.58,-.14),Vector3(.55*s,1,-.25),5,.74,.12)
		4:
			G.jar(g,Vector3(0,.62,-.34),.72,.21,G.ACID,.85)
			for j in 5:G.rope(g,[Vector3(-.28+.14*j,.5,-.36),Vector3(-.3+.15*j,.12,-.42),Vector3(-.3+.15*j,-.14-.08*(j%2),-.36)],.05,G.lit(G.ACID,.8),.4,5)
		5:
			for s in [-1,1]:G.drum(g,Vector3(0,.58,-.36),1.05,.14,"c8402a",Vector3(0,0,s*.85),"")
			g.solid(Vector3(0,.58,-.52),Vector3(.24,.24,.1),G.lit("ffd23c",1.),.7,Vector3.ZERO,6)
		6:
			for j in 7:
				var a=PI+(j-3)*.5
				var o=Vector3(sin(a),0,cos(a))
				G.rope(g,[Vector3(0,.55,-.1)+o*.2,Vector3(0,1.,-.1)+o*.42,Vector3(0,.8,-.1)+o*.72,Vector3(0,.42,-.1)+o*.76],.065,"b3202a",.2)
		7:
			G.cap(g,Vector3(.26,.56,-.12),.36,"d98a4a")
			G.cap(g,Vector3(-.28,.54,-.1),.3,"c26f3a")
			G.cap(g,Vector3(0,.5,-.3),.26,"e8a860",Vector3(0,.2,-.05))
		8:
			for s in [-1,1]:G.pauldron(g,s,.5,"8b949a","d8c27a",.64,.36)
			for j in 4:g.solid(Vector3(0,.96+.1*float(j==1),.14-.12*j),Vector3(.07,.34,.14),"d8c27a",.7,Vector3(-.2*j,0,0),5)
		9:
			for j in 6:
				var a=j*TAU/6.
				g.solid(Vector3(.62*sin(a),.44,.62*cos(a)),Vector3(.44,.62,.06),G.lit("69b8e8",.55),.84,Vector3(0,a,0),6)
		10:
			G.sac(g,Vector3(0,.7,-.3),Vector3(.26,.3,.24),"6fd06a",.9,5)
			for j in 7:g.solid(Vector3(.36*sin(j*2.4),.66+.24*cos(j*2.4),-.28),Vector3(.2,.34,.05),G.tone("4f9a48",j),.1,Vector3(.4,j*2.4,.4),5)
		11:
			for j in 7:
				var t=(j-3)*.42
				g.solid(Vector3(sin(t)*.5,.62+cos(t)*.42,-.24),Vector3(.24,.62,.05),G.lit("dfeaf0",.35),.3,Vector3(-.15,0,-t),4)
		12:
			for s in [-1,1]:G.boulder(g,Vector3(.36*s,.7,-.06),Vector3(.5,.46,.54),"9a9386",4)
			G.boulder(g,Vector3(0,.5,-.34),Vector3(.56,.5,.4),"857f74",3)
		13:
			for j in 9:
				var a=j*2.4
				g.solid(Vector3(.36*sin(a),.56+.26*cos(a),-.2),Vector3(.32,.3,.07),["5fae8f","d9b44a","4f6f9f"][j%3],.9,Vector3(-.2,0,j*.5),5)
		14:
			G.ribs(g,Vector3(0,.3,-.2),4,.56,.16)
			for s in [-1,1]:G.horn(g,Vector3(.26*s,.7,-.08),Vector3(.6*s,1,0),Vector3(-.2*s,1,.4),.6,.08,BONE)
		15:
			for j in 4:g.solid(Vector3(0,.34+.17*j,-.26+.05*j),Vector3(.94-.13*j,.24,.6-.05*j),G.tone("7d6a88",j),.74,Vector3(-.35,0,0),9)
		16:
			for x in [-.32,0.,.32]:
				g.rod(Vector3(x-.03,.82-.3*absf(x),-.34),Vector3(x+.03,.82-.3*absf(x),-.34),.3,"c9ced0",1.,12)
				for j in 9:g.box(Vector3(x,.82-.3*absf(x)+.31*sin(j*.7),-.34+.31*cos(j*.7)),Vector3(.05,.1,.1),"e8541e",Vector3(j*.7,0,0))
		17:
			for s in [-1,1]:G.horn(g,Vector3(.2*s,.78,.02),Vector3(s,.5,-.1),Vector3(-.1*s,.9,.7),.95,.13,"d4382a",6)
		18:
			for s in [-1,1]:
				for j in 3:
					var tip=Vector3((.92-.18*j)*s,.96-.34*j,-.44)
					G.rope(g,[Vector3(.14*s,.6,-.22),Vector3(.5*s,1.06-.12*j,-.36),tip],.045,"5a1822",.3,5)
					g.solid((Vector3(.42*s,.72-.1*j,-.34)),Vector3(.5,.46,.03),G.tone("8d2232",j),.12,Vector3(PI,0,.45*s),4)
		19:
			for j in 5:
				var a=PI+(j-2)*.6
				var p=Vector3(sin(a)*.42,.62+.1*(j%2),cos(a)*.34)
				g.solid(p,Vector3.ONE*.32,"3c3a3c",.72,Vector3.ZERO,9)
				g.solid(p+Vector3(0,.2,0),Vector3(.09,.14,.09),G.lit(G.FLAME,1.),.2,Vector3.ZERO,6)
		20:
			g.solid(Vector3(0,.74,-.2),Vector3(1.1,.5,.62),"7d5a4a",.7,Vector3(-.1,0,0),7)
			for s in [-1,1]:g.solid(Vector3(.5*s,.72,-.1),Vector3(.24,.24,.7),IRON,.9,Vector3(PI*.5,0,0),8)
		21:
			for s in [-1,1]:for j in 3:g.solid(Vector3((.16+.14*j)*s,.68-.08*j,-.42),Vector3(.05,.92-.14*j,.24),G.tone("58d0a8",j),.1,Vector3(-1.05,0,-.2*s),4)
		22:G.fan(g,Vector3(0,.55,-.1),Vector3(0,.75,-.6),Vector3.RIGHT,13,1.45,.74,.05,"7a5a2e","f5e2a8")
		23:
			for s in [-1,1]:for j in 4:G.horn(g,Vector3(.1*s,.24+.14*j,-.2),Vector3(s,.3,-.7),Vector3(.6*s,.8,-.2),.56,.055,"ead9b4",3)
			G.sac(g,Vector3(0,.46,-.26),Vector3(.15,.3,.14),"d8342c",.8,0)
		24:
			for s in [-1,1]:
				G.rope(g,[Vector3(.12*s,.62,-.1),Vector3(.36*s,.86,-.1),Vector3(.44*s,1.02,.02)],.12,"b09a86",.8)
				g.solid(Vector3(.46*s,1.14,.05),Vector3(.3,.32,.32),"c4ae98",.78,Vector3(.2,.4*s,-.2*s),8)
				for e in [-1,1]:g.solid(Vector3((.46+.02*s)*s+.06*e,1.15,.21),Vector3(.07,.06,.05),G.lit("ffd25a",1.),.8)
		25:
			G.sac(g,Vector3(0,1.12,-.16),.2,"8a5ae0",1.,0)
			for j in 8:
				var a=j*TAU/8.
				G.boulder(g,Vector3(.6*cos(a),1.02+.1*sin(a*2.),-.16+.6*sin(a)),Vector3.ONE*.2,"7a7290",2)
		26:
			G.pole(g,Vector3(0,.3,-.32),1.5,"c23a2a","f0d890",Vector3(0,0,-.12),.8)
			for s in [-1,1]:g.solid(Vector3(.33*s,.66,0),Vector3(.34,.1,.44),"e0b84a",.86,Vector3(0,0,-.25*s),7)
		27:
			g.solid(Vector3(0,.42,-.4),Vector3(.72,.6,.5),"7d4a55",.7,Vector3(-.3,0,0),9)
			G.cluster(g,Vector3(0,.62,-.5),Vector3(.32,.3,.2),7,.16,"f0a8c0",.55)
		28:
			G.dish(g,Vector3(0,.98,-.32),.5,Vector3(0,.8,.6),"b0b6ae","ff4a30")
			g.rod(Vector3(0,.3,-.3),Vector3(0,1.,-.34),.05,IRON,1.,6)
		29:
			for s in [-1,1]:for j in 3:g.solid(Vector3((.36+.14*j)*s,.62+.06*j,-.2-.1*j),Vector3(.3,.8-.14*j,.04),G.lit("8fd8f0",.7-.12*j),.16,Vector3(.1,0,-.35*s),4)
		30:
			for j in 5:
				var a=j*1.25
				G.rope(g,[Vector3(.2*cos(a),.5,-.24),Vector3(.4*cos(a+.5),.76,-.36),Vector3(.3*cos(a+1.),1.04,-.2+.2*sin(a)),Vector3(.12*cos(a+1.4),1.06,.02+.2*sin(a))],.085,"7a2f58" if j%2 else "a04a72",.6)
		31:
			for j in 7:
				var a=(j-3)*.42
				G.horn(g,Vector3(.24*sin(a),.94,.02+.1*cos(a)),Vector3(sin(a),1.4,-.1),Vector3(sin(a)*.4,1,.1),.52-.05*absf(j-3),.06,"f0c04a",3)
			for s in [-1,1]:G.horn(g,Vector3(.32*s,.66,-.08),Vector3(s,.8,-.3),Vector3(.3*s,1,.2),.66,.1,"f0c04a")
			G.cape(g,"6a2030",.8,.56)

# --- Movement ----------------------------------------------------------------
# Layered over the common walk. Attack poses run afterwards and win.
static func pose(z,dt,speed):
	var way=BUILD[z.form][4]
	if not way or z.crippled or z.mutation==27:return
	var c=z.clock
	var move=z.stride_weight
	var step=sin(c)*move
	match way:
		1:
			# Low, elbows out, head level: about to jump.
			z.torso.rotation.x+=.2
			z.head.rotation.x-=.34
			z.torso.position.y-=.1
			for i in 2:
				var s=i*2-1
				z.arms[i].rotation.x+=.28+.1*step*s
				z.arms[i].rotation.z+=s*.34
				z.thighs[i].rotation.x-=.2
				z.calves[i].rotation.x+=.36
		2:
			z.torso.rotation.x+=.24*move
			z.head.rotation.x-=.3*move
			for i in 2:
				z.arms[i].rotation.x+=1.1*move
				z.arms[i].rotation.z+=(i*2-1)*.3*move
		3:
			# Weight drops on every step and the shoulders roll over it.
			var load=absf(sin(c))*move
			z.torso.position.y-=.07*load
			z.torso.rotation.x-=.16
			z.head.rotation.x+=.1
			z.torso.rotation.z+=.13*step
			z.torso.rotation.y+=.2*step
			z.head.rotation.y-=.2*step
			for i in 2:
				z.arms[i].rotation.x+=.24
				z.arms[i].rotation.z+=(i*2-1)*.2
		4:
			z.torso.rotation.x-=.26
			z.torso.rotation.z+=.2*step
			z.torso.position.y+=.03*absf(step)
			for i in 2:
				z.arms[i].rotation.z+=(i*2-1)*(.5+.1*sin(c*.5))
				z.arms[i].rotation.x+=.34
		5:
			z.torso.rotation.x-=.3+.05*sin(z.breath)
			z.head.rotation.x+=.1
			for i in 2:
				z.arms[i].rotation.x+=.3
				z.arms[i].rotation.z+=(i*2-1)*.42
		6:
			z.torso.rotation.x-=.4
			z.head.rotation.x+=.06+.06*sin(z.breath*.7)
			z.arms[0].rotation.z-=.3
			z.arms[1].rotation.x-=.5+.12*sin(z.breath)
			z.arms[1].rotation.z+=.3
		7:
			var beat=sin(c*1.9+z.form)
			z.torso.rotation.z+=.16
			if beat>.6:
				z.head.rotation.y+=.7*sin(c*21.)*(beat-.6)
				z.torso.rotation.y+=.5*sin(c*17.)*(beat-.6)
				z.arms[0].rotation.x-=1.6*(beat-.6)
		8:
			# Folded over its own weight, hands almost on the road.
			z.torso.rotation.x+=.3+.05*sin(c*.5)
			z.torso.rotation.z+=.15*step
			z.head.rotation.x-=.2
			for i in 2:z.arms[i].rotation.x=lerpf(z.arms[i].rotation.x,-.75+.2*step*(i*2-1),.8)
		9:
			# Drill outlives the man: straight back, arms at the sides.
			z.torso.rotation.x-=.38
			z.head.rotation.x+=.2
			for i in 2:
				z.arms[i].rotation.x=lerpf(z.arms[i].rotation.x,-.1+.55*step*(i*2-1),.75)
				z.thighs[i].rotation.x-=.12*maxf(0.,step*(i*2-1))
		10:
			z.torso.rotation.x-=.26
			z.torso.rotation.y+=.24
			z.head.rotation.y-=.2
			z.arms[0].rotation.x-=.5
			z.arms[1].rotation.x=lerpf(z.arms[1].rotation.x,-2.45+.16*sin(c),.85)
			z.arms[1].rotation.z+=.3
		11:
			# Shoulders up, fists first.
			z.torso.rotation.x+=.1
			z.torso.rotation.y+=.3*step
			z.torso.rotation.z+=.06*step
			z.head.rotation.y-=.3*step
			for i in 2:
				z.arms[i].rotation.x=lerpf(z.arms[i].rotation.x,-1.35+.5*step*(i*2-1),.7)
				z.arms[i].rotation.z+=(i*2-1)*.42
		13:
			# On all fours, hands and feet by turns.
			var beat=sin(c*1.0)
			z.pivot.position.y-=.16
			z.torso.rotation.x+=.82+.14*beat*move
			z.head.rotation.x-=1.05
			for i in 2:
				var s=i*2-1
				z.arms[i].rotation.x=-1.62-.75*sin(c+.5*s)*move
				z.arms[i].rotation.z=.16*s
				z.thighs[i].rotation.x-=.55
				z.calves[i].rotation.x+=.7
		12:
			z.torso.rotation.x-=.12
			z.torso.rotation.z+=.1*sin(z.breath*.6)
			z.head.rotation.x+=.5
			z.head.rotation.z+=.24
			for i in 2:z.arms[i].rotation.x=lerpf(z.arms[i].rotation.x,-.42+.1*sin(z.breath*.6+i),.85)
