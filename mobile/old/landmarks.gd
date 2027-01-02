extends RefCounted
# Hand-built props that identify one region. Each function draws around the
# origin with the ground at Y = 0 and the readable side toward +Z.
const Geo=preload("res://old/geometry.gd")
const IRON="3d3b3a"
const CAST="6d6a64"
const RUST="7b4a30"
const CHROME="a9aaa2"
const RED="8d4a3a"
const RUBBER="26232a"

# Flat links alternate by a quarter turn, so the chain reads from above.
static func chain(g,a,b,size=.05):
	var count=maxi(2,roundi(a.distance_to(b)/(size*1.45)))
	var up=(b-a).normalized()
	var old=g.frame
	for i in count:
		var p=a.lerp(b,(i+.5)/count)
		g.frame=old*Transform3D(Basis(Quaternion(Vector3.UP,up))*Basis(Vector3.UP,PI*.5*(i%2)),p)
		for s in [-1,1]:g.box(Vector3(s*size*.36,0,0),Vector3(size*.3,size*1.7,size*.34),IRON if i%3 else CAST)
		g.box(Vector3(0,size*.74,0),Vector3(size,size*.3,size*.34),IRON)
	g.frame=old

static func bolt(g,p,axis,r=.026,tint=CHROME):
	g.rod(p,p+axis*r*1.25,r,tint,.86,6)

static func castor(g,p):
	g.box(p+Vector3(0,.166,0),Vector3(.135,.03,.15),CAST)
	for s in [-1,1]:g.box(p+Vector3(.052*s,.108,0),Vector3(.018,.115,.085),IRON)
	g.rod(p+Vector3(-.036,.075,-.018),p+Vector3(.036,.075,-.018),.075,RUBBER,1.,12)
	g.rod(p+Vector3(-.046,.075,-.018),p+Vector3(.046,.075,-.018),.031,CHROME,1.,8)

# Block, heads and accessories. The hook point is the origin; the crank runs along Z.
static func v8(g):
	var y=-.94
	# Skirt, main block and a dented oil pan with its drain plug.
	g.solid(Vector3(0,y,0),Vector3(.45,.31,.94),CAST,.86)
	g.solid(Vector3(0,y-.245,.045),Vector3(.35,.2,.79),"4a4744",1.16,Vector3.ZERO,8,Vector3(0,0,-.03))
	g.solid(Vector3(0,y-.365,-.17),Vector3(.29,.12,.37),"413e3c",1.13)
	g.box(Vector3(0,y-.146,.0),Vector3(.44,.024,.93),"8d8878")
	bolt(g,Vector3(.146,y-.375,-.17),Vector3.RIGHT)
	for s in [-1,1]:
		for i in 7:bolt(g,Vector3(.215*s,y-.146,-.405+i*.135),Vector3(s,0,0),.018)
		var lean=Vector3(0,0,-s*.74)
		var out=Vector3(s*.675,.738,0)
		var bank=Vector3(0,y+.06,0)+out*.245
		g.box(bank,Vector3(.27,.27,.88),CAST,lean)
		g.box(bank+out*.128,Vector3(.293,.028,.9),"2e2c2d",lean)
		g.box(bank+out*.2,Vector3(.285,.128,.89),"7f7b72",lean)
		# Pressed valve cover: raised crown, ribs, hold-downs and flaking paint.
		g.solid(bank+out*.315,Vector3(.245,.115,.85),RED,.77,lean,8)
		for i in 5:g.box(bank+out*.376+Vector3(0,0,-.26+i*.13),Vector3(.15,.017,.035),"9c5b49",lean)
		for i in 3:bolt(g,bank+out*.377+Vector3(0,0,-.34+i*.34),out,.024)
		g.box(bank+out*.374+Vector3(.03*s,.0,.21),Vector3(.09,.011,.11),RUST,lean)
		# Four siamesed runners drop into one rusted collector.
		var side=Vector3(s*.42,y+.095,0)
		for i in 4:
			var z=-.315+i*.21
			g.box(side+Vector3(-s*.05,.02,z),Vector3(.055,.115,.11),"5f4032",Vector3(0,0,-s*.74))
			g.rod(side+Vector3(s*.085,-.13,z*.86),side+Vector3(-s*.03,.015,z),.047,RUST,.93,8)
			# Plug and lead route from the head over the cover to the distributor.
			var plug=bank+out*.165+Vector3(s*.115,-.108,z+.05)
			g.rod(plug,plug+Vector3(s*.055,.012,0),.021,"d9d2bb",.8,6)
			# Hug the outer edge, then gather in a loom along the inner edge.
			var across=Vector3(s*.738,-.675,0)
			var points=[plug+Vector3(s*.05,.012,0),bank+out*.345+across*.142+Vector3(0,0,z+.045),bank+out*.402+across*.04+Vector3(0,0,z+.02),bank+out*.385-across*.125+Vector3(0,0,z*.8-.03),Vector3(s*.13,y+.6,-.2-.03*i),Vector3(s*(.025+.012*i),y+.615,-.335+.016*i)]
			for k in 5:g.rod(points[k],points[k+1],.0115,RUBBER,1.,5)
		g.rod(side+Vector3(s*.085,-.135,-.36),side+Vector3(s*.085,-.135,.31),.062,"6b3f2b",.95,8)
		g.rod(side+Vector3(s*.085,-.36,-.37),side+Vector3(s*.085,-.15,-.31),.055,"5c3a2c",1.,8)
		g.solid(side+Vector3(s*.085,-.37,-.37),Vector3(.17,.03,.17),CAST,1.,Vector3.ZERO,8)
		# Engine mount with torn rubber.
		g.box(Vector3(s*.262,y-.06,.13),Vector3(.1,.16,.17),IRON,Vector3(0,0,s*.2))
		g.solid(Vector3(s*.335,y-.1,.13),Vector3(.09,.11,.12),RUBBER,.78,Vector3(0,0,s*.35))
	# Valley, intake runners, carburettor and an air cleaner missing its lid nut.
	g.box(Vector3(0,y+.235,0),Vector3(.24,.13,.82),"8c8a80")
	for s in [-1,1]:
		for i in 4:g.rod(Vector3(s*.19,y+.255,-.3+i*.2),Vector3(s*.035,y+.335,-.105+i*.07),.045,"96948a",.9,7)
	g.solid(Vector3(0,y+.365,0),Vector3(.21,.09,.27),"7a7970",.93)
	g.solid(Vector3(0,y+.452,0),Vector3(.165,.09,.215),"9b8a5c",.95)
	g.rod(Vector3(-.13,y+.45,.05),Vector3(.13,y+.45,.05),.013,CHROME,1.,5)
	g.solid(Vector3(.012,y+.525,.012),Vector3(.45,.075,.45),"2f3032",1.,Vector3(.05,0,-.035),16)
	g.solid(Vector3(.012,y+.532,.012),Vector3(.42,.082,.42),"b7a680",1.,Vector3(.05,0,-.035),16)
	g.solid(Vector3(.014,y+.578,.013),Vector3(.47,.026,.47),RED,.93,Vector3(.05,0,-.035),16)
	g.rod(Vector3(.014,y+.585,.013),Vector3(.014,y+.622,.013),.018,CHROME,.8,6)
	# Distributor at the bellhousing end.
	g.rod(Vector3(0,y+.3,-.355),Vector3(0,y+.52,-.355),.046,CAST,1.,8)
	g.solid(Vector3(0,y+.57,-.355),Vector3(.145,.1,.145),"382a28",.82,Vector3.ZERO,8)
	# Front cover, water pump, three pulleys, belts and a bent cooling fan.
	g.solid(Vector3(0,y+.015,.485),Vector3(.37,.4,.055),"85827a",.82)
	for p in [Vector2(-.13,.12),Vector2(.13,.12),Vector2(-.15,-.1),Vector2(.15,-.1)]:bolt(g,Vector3(p.x,y+p.y,.512),Vector3.BACK,.019)
	var crank=Vector3(0,y-.07,.5)
	var pump=Vector3(0,y+.2,.5)
	var dynamo=Vector3(.34,y+.27,.46)
	g.rod(crank,crank+Vector3(0,0,.1),.118,IRON,1.,14)
	g.rod(crank+Vector3(0,0,.1),crank+Vector3(0,0,.122),.066,CAST,.9,10)
	bolt(g,crank+Vector3(0,0,.122),Vector3.BACK,.034)
	g.rod(pump-Vector3(0,0,.03),pump+Vector3(0,0,.1),.093,"77746b",1.,12)
	g.rod(dynamo-Vector3(0,0,.23),dynamo+Vector3(0,0,.04),.092,"8e8c84",1.,12)
	for i in 5:g.rod(dynamo+Vector3(0,0,-.2+i*.047),dynamo+Vector3(0,0,-.186+i*.047),.097,IRON,1.,12)
	g.rod(dynamo+Vector3(0,0,.04),dynamo+Vector3(0,0,.1),.056,IRON,1.,10)
	g.box(Vector3(.23,y+.24,.44),Vector3(.2,.035,.05),CAST,Vector3(0,0,.35))
	for pair in [[crank+Vector3(-.112,0,.072),pump+Vector3(-.089,0,.072)],[crank+Vector3(.112,0,.072),dynamo+Vector3(.05,-.03,.072)],[pump+Vector3(.02,.09,.072),dynamo+Vector3(-.015,.054,.072)]]:
		g.rod(pair[0],pair[1],.0135,RUBBER,1.,5)
	g.rod(pump+Vector3(0,0,.1),pump+Vector3(0,0,.155),.052,CHROME,1.,10)
	for i in 5:
		var old=g.frame
		g.frame=old*Transform3D(Basis(Vector3.BACK,i*TAU/5.+.2)*Basis(Vector3.UP,.42 if i!=3 else .95),pump+Vector3(0,0,.148))
		g.box(Vector3(0,.155,0),Vector3(.1,.23,.013),"a6a294" if i!=3 else RUST)
		g.box(Vector3(0,.265,0),Vector3(.1,.028,.015),"b9793a")
		g.frame=old
	# Bellhousing, ring gear, starter, oil filter and cut hoses.
	g.solid(Vector3(0,y+.01,-.515),Vector3(.53,.48,.09),"817e75",.93)
	g.rod(Vector3(0,y-.05,-.605),Vector3(0,y-.05,-.56),.217,IRON,1.,20)
	g.rod(Vector3(0,y-.05,-.622),Vector3(0,y-.05,-.605),.145,"8c8577",1.,16)
	for i in 6:
		var a=Vector2.from_angle(i*TAU/6.)*.095
		bolt(g,Vector3(a.x,y-.05+a.y,-.622),Vector3.FORWARD,.018)
	g.rod(Vector3(.265,y-.19,-.5),Vector3(.265,y-.19,-.2),.066,"34343a",1.,10)
	g.rod(Vector3(.265,y-.095,-.46),Vector3(.265,y-.095,-.31),.036,"8b8a7e",1.,8)
	g.rod(Vector3(-.29,y-.25,-.33),Vector3(-.23,y-.13,-.31),.062,"c08b35",1.,10)
	g.rod(pump+Vector3(-.07,.0,-.02),pump+Vector3(-.23,-.05,.03),.04,RUBBER,1.,8)
	g.rod(pump+Vector3(-.23,-.05,.03),pump+Vector3(-.3,-.2,.06),.04,RUBBER,1.,8)
	g.rod(pump+Vector3(-.2,-.043,.02),pump+Vector3(-.222,-.049,.027),.046,CHROME,1.,8)
	g.rod(Vector3(.22,y+.0,-.02),Vector3(.44,y+.46,-.06),.0085,CHROME,1.,5)
	# Seeping oil on the pan and a load leveller with two lifting chains.
	for i in 5:g.box(Vector3(.178-.071*i,y-.27-.02*(i%2),.45-.02*i),Vector3(.034,.15+.05*(i%3),.012),"1d1a1b",Vector3(-.12,0,0))
	g.box(Vector3(0,-.13,0),Vector3(.075,.055,.72),"b98a32")
	for i in 3:g.box(Vector3(0,-.13,-.21+i*.21),Vector3(.079,.059,.045),IRON)
	g.rod(Vector3(0,-.13,.36),Vector3(0,-.13,.49),.016,CHROME,1.,6)
	g.rod(Vector3(0,-.22,.485),Vector3(0,-.115,.485),.013,CHROME,1.,6)
	for s in [-1,1]:
		var lug=Vector3(.15*s,y+.33,.33*s)
		g.box(lug+Vector3(0,-.025,0),Vector3(.03,.09,.07),IRON)
		chain(g,lug,Vector3(0,-.155,.31*s),.047)
	g.rod(Vector3(0,-.105,0),Vector3(0,-.03,0),.02,CHROME,1.,7)

static func hoist_frame(g):
	var pale="a2705c"
	for s in [-1,1]:
		# Folding legs open toward the engine.
		var a=Vector3(.33*s,.215,-.93)
		var b=Vector3(.66*s,.2,1.23)
		var yaw=atan2(b.x-a.x,b.z-a.z)
		g.box((a+b)*.5,Vector3(.115,.115,a.distance_to(b)),RED,Vector3(0,yaw,0))
		g.box(b.lerp(a,.25)+Vector3(0,.06,0),Vector3(.095,.008,.31),RUST,Vector3(0,yaw,0))
		g.box(b.lerp(a,.62)+Vector3(0,.06,0),Vector3(.07,.008,.17),pale,Vector3(0,yaw,0))
		g.box(b+Vector3(0,0,.005),Vector3(.123,.123,.02),IRON,Vector3(0,yaw,0))
		for i in 3:g.box(b.lerp(a,.035+.04*i)+Vector3(0,.003,0),Vector3(.12,.121,.034),"d9a13f" if i%2==0 else RUBBER,Vector3(0,yaw,0))
		castor(g,Vector3(b.x,0,b.z-.09))
		castor(g,Vector3(.42*s,0,-1.02))
		bolt(g,a+Vector3(0,.058,.07),Vector3.UP,.04)
		# Mast gussets, welded plate feet.
		g.rod(Vector3(.36*s,.25,-1.02),Vector3(.055*s,.93,-.98),.036,RED,1.,6)
		g.box(Vector3(.09*s,.36,-.98),Vector3(.022,.3,.2),pale,Vector3(0,0,s*.24))
	g.box(Vector3(0,.215,-1.0),Vector3(1.02,.13,.14),RED)
	g.box(Vector3(0,.215,-1.072),Vector3(.5,.075,.012),"d6c8a0")
	g.box(Vector3(-.12,.217,-1.08),Vector3(.17,.028,.008),IRON)
	g.box(Vector3(0,1.03,-.98),Vector3(.14,1.62,.15),RED)
	g.box(Vector3(.0,.69,-.899),Vector3(.1,.2,.012),RUST)
	g.box(Vector3(.0,1.36,-.899),Vector3(.09,.29,.012),pale)
	for s in [-1,1]:
		g.box(Vector3(.088*s,1.79,-.95),Vector3(.026,.27,.25),RED)
		bolt(g,Vector3(.1*s,1.83,-.94),Vector3(s,0,0),.045)
	# Boom, telescoping arm, the row of pin holes and its retaining pin.
	var root=Vector3(0,1.83,-1.06)
	var tip=Vector3(0,2.24,.52)
	var tilt=-atan2(tip.y-root.y,tip.z-root.z)
	g.box((root+tip)*.5,Vector3(.13,.14,root.distance_to(tip)),RED,Vector3(tilt,0,0))
	g.box(root.lerp(tip,.62)+Vector3(0,.075,0),Vector3(.1,.008,.42),RUST,Vector3(tilt,0,0))
	g.box(root.lerp(tip,.3)+Vector3(0,.075,0),Vector3(.115,.008,.2),pale,Vector3(tilt,0,0))
	g.box(root.lerp(tip,.965),Vector3(.15,.16,.055),IRON,Vector3(tilt,0,0))
	var far=root.lerp(tip,1.25)
	g.box(tip.lerp(far,.5),Vector3(.092,.1,tip.distance_to(far)),"8a8578",Vector3(tilt,0,0))
	for i in 3:
		var hole=tip.lerp(far,.2+.27*i)
		g.rod(hole-Vector3(.05,0,0),hole+Vector3(.05,0,0),.019,"191719",1.,8)
	var pin=root.lerp(tip,.93)
	g.rod(pin-Vector3(.11,0,0),pin+Vector3(.12,0,0),.018,CHROME,1.,6)
	g.rod(pin+Vector3(.115,-.07,0),pin+Vector3(.115,.005,0),.01,CHROME,1.,5)
	# Hydraulic jack: barrel, polished ram, clevis, release valve and pump lever.
	var foot=Vector3(0,.98,-.84)
	var ram=Vector3(0,1.91,-.24)
	g.box(foot+Vector3(0,-.015,-.03),Vector3(.13,.09,.12),IRON)
	g.rod(foot,foot.lerp(ram,.56),.067,"37424b",1.,12)
	g.rod(foot.lerp(ram,.53),foot.lerp(ram,.58),.075,"c0963f",1.,12)
	g.rod(foot.lerp(ram,.56),ram,.034,"c6c8c0",1.,10)
	g.box(ram+Vector3(0,.035,.015),Vector3(.09,.1,.09),IRON,Vector3(tilt,0,0))
	g.rod(foot+Vector3(.06,.06,.03),foot+Vector3(.13,.075,.05),.033,CAST,1.,8)
	g.rod(foot+Vector3(.12,.075,.05),foot+Vector3(.33,.5,.17),.0175,CHROME,1.,6)
	g.rod(foot+Vector3(.28,.4,.141),foot+Vector3(.335,.51,.173),.028,RUBBER,1.,8)
	# Hook at the boom tip. The suspended load starts right below it.
	g.box(far+Vector3(0,-.07,-.03),Vector3(.05,.09,.05),IRON)

# Oil tray, a dropped spanner, sockets, a rag and an open tool chest.
static func hoist_floor(g):
	g.solid(Vector3(.02,.012,.66),Vector3(1.02,.014,1.16),"3b3a40",.86,Vector3(0,.3,0),9)
	g.solid(Vector3(0,.055,.63),Vector3(.72,.07,.86),"6f6d66",1.09)
	g.solid(Vector3(0,.094,.63),Vector3(.68,.007,.82),"34363e",1.)
	g.solid(Vector3(.06,.099,.7),Vector3(.3,.004,.24),"5d646c",.7,Vector3(0,.5,0),7)
	g.rod(Vector3(.79,.03,.12),Vector3(.98,.03,.45),.018,CHROME,1.,5)
	for p in [Vector3(.785,.03,.11),Vector3(.985,.03,.46)]:g.solid(p,Vector3(.082,.026,.072),CHROME,1.,Vector3(0,.5,0),6)
	for i in 5:g.rod(Vector3(-.86+.03*(i%2),0,.55+i*.085),Vector3(-.86+.03*(i%2),.05+.01*i,.55+i*.085),.026,CAST,.95,7)
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.UP,.38),Vector3(-.98,0,-.28))
	g.box(Vector3(0,.27,0),Vector3(.47,.45,.68),"49636a")
	for i in 3:
		var slide=.17 if i==2 else .0
		g.box(Vector3(.236+slide,.125+.137*i,0),Vector3(.02,.122,.63),"577680")
		g.box(Vector3(.252+slide,.15+.137*i,0),Vector3(.018,.02,.33),CHROME)
	# The top drawer is pulled out, so give it a floor and two sides.
	g.box(Vector3(.33,.35,0),Vector3(.18,.016,.6),IRON)
	for s in [-1,1]:g.box(Vector3(.33,.395,.302*s),Vector3(.18,.1,.016),"577680")
	for i in 6:g.rod(Vector3(.29,.385,-.24+i*.09),Vector3(.375,.385,-.23+i*.09),.018,CHROME if i%2 else "a8432c",1.,6)
	# Raised lid, dark well and rim. Loose tools rest inside the well.
	g.box(Vector3(0,.499,0),Vector3(.41,.01,.62),"33343a")
	for s in [-1,1]:
		g.box(Vector3(0,.513,.33*s),Vector3(.47,.04,.022),"577680")
		g.box(Vector3(.225*s,.513,0),Vector3(.022,.04,.68),"577680")
	g.box(Vector3(-.262,.64,0),Vector3(.028,.27,.68),"49636a",Vector3(0,0,.22))
	g.box(Vector3(-.243,.64,0),Vector3(.012,.2,.58),"577680",Vector3(0,0,.22))
	for i in 4:g.box(Vector3(-.1+.075*i,.522,-.17+.11*(i%3)),Vector3(.05,.045,.26-.03*i),[CHROME,"a8432c",IRON,"c29a45"][i],Vector3(0,.4-.27*i,0))
	g.box(Vector3(0,.035,0),Vector3(.45,.04,.66),IRON)
	g.frame=old
	# Rag across the leg.
	g.solid(Vector3(-.53,.268,.42),Vector3(.19,.02,.24),"b09b78",.82,Vector3(0,.4,.05),7)
	g.box(Vector3(-.615,.19,.42),Vector3(.018,.17,.19),"9c8764",Vector3(0,.15,-.16))

# Returns [root, load]. Only the load moves, so the static frame stays one mesh.
static func engine_hoist(parent):
	var base=Geo.new()
	hoist_floor(base)
	hoist_frame(base)
	var root=base.build(parent,Geo.Paint.VEHICLE)
	var load=Geo.new()
	v8(load)
	var hanging=load.build(root,Geo.Paint.VEHICLE)
	hanging.position=Vector3(0,2.2,.875)
	return [root,hanging]
