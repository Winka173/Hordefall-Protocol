extends "res://old/area_country_parts.gd"
# Set pieces of Red Mesa.
const Fill=preload("res://old/area_fill_parts.gd")
const Yards=preload("res://old/area_fill_yards.gd")
const Town=preload("res://old/area_fill_town.gd")
const Plots=preload("res://old/area_plots.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Wells=preload("res://old/landmarks_far.gd")
const Street=preload("res://old/street_props.gd")
const RED=["8f4f35","9c5a3c","84452f","a56544"]
const FONT={"A":["010","101","111","101","101"],"E":["111","100","110","100","111"],"H":["101","101","111","101","101"],"L":["100","100","100","100","111"],"M":["101","111","111","101","101"],"O":["111","101","101","101","111"],"P":["111","101","111","100","100"],"S":["111","100","111","001","111"],"T":["111","010","010","010","010"]}

static func furnish(b,plan):
	Dawn.weeds(b)
	plan.relief.dress(b)
	for h in b.arena.get_meta("district").buildings:
		var name=b.area.district(h[0]).name
		if name!="MESA SQUARE" and name!="SIESTA COURT":Yards.house(b,h,"works" if name in ["BLACK FIELD","LETTER YARD","THE BONEYARD"] else "farm")
	# The square and its first well.
	for i in plan.MUD.size():
		var v=plan.MUD[i]
		closed(b,"adobe",vec(v),deg_to_rad(v[2]),v[3],v[4],v[5],i)
	well_ring(b,vec(plan.MARK))
	Town.bunting(b,Vector2(-7,-20),Vector2(10,-22),4.8)
	Town.bunting(b,Vector2(-26,-2),Vector2(-14,12),4.8,true)
	Town.bunting(b,Vector2(30,-16),Vector2(38,1),4.8)
	Yards.boundary(b,"rope",[[-26,24],[-10,20],[8,15],[24,10],[40,4]],[[10,3.],[30,3.4],[52,3.]],.2)
	supper(b,Vector2(-11,3),.5)
	# Pump station: the one plot of the modern world.
	Fill.canopy(b,Vector2(18,42),[-2.6,2.6],[0.],Vector2(6.6,3.6),4.6,"8f3d2c",false)
	Yards.slabs(b,[[-2,40],[24,26],[38,24],[36,34],[24,48],[6,58]],-.4,4.)
	Yards.boundary(b,"chain",[[-1,54],[8,60.6],[27,49.6],[40,33]],[[8,1.8],[26,2.,"slide"]])
	Yards.boundary(b,"bollard",[[2,35.4],[20,29.6],[36,25]],[[9,3.6],[27,3.4]])
	# Motel court.
	for i in plan.WINGS.size():cabins(b,vec(plan.WINGS[i]),deg_to_rad(plan.WINGS[i][2]),plan.WINGS[i][3],i)
	basin(b,Vector2(-92,5),0.)
	arcade(b,Vector2(-93,17.6),0.,3)
	Yards.boundary(b,"stone",[[-114,22],[-110,42],[-94,41],[-78,36.4]],[[10,1.8],[30,3.2]],.1)
	Yards.boundary(b,"stone",[[-114,-14],[-106,-22],[-88,-21],[-70,-14]],[[14,1.8],[34,2.]],.1)
	Yards.bays(b,Vector2(-101,31),.1,6,2.9,4.8)
	Fill.neon(b,Vector2(-66,31),-.3,"SIESTA")
	# Drive-in.
	Fill.screen(b,Vector2(-140,-116),12.,8.8)
	pierced(b,Vector2(-137,-112))
	Fill.ramps(b,Vector2(-140,-116),[22.,29.,36.,43.,50.],PI*.5-.72,PI*.5+.6)
	Fill.booth(b,Vector2(-134,-63),PI)
	Yards.boundary(b,"board",[[-166,-60],[-150,-52.4],[-134,-47],[-118,-39],[-108,-46],[-102,-62],[-94,-78]],[[17,2.6,"swing"],[44,3.,"swing"],[70,2.4]])
	Fill.neon(b,Vector2(-122,-33),.2,"STARLIGHT","ffc45a")
	for v in [[-150,-78,170,"7a4438"],[-138,-79,-176,"5b7378"],[-130,-72,-160,"a08a5c"],[-156,-70,150,"6b7052"],[-144,-70,176,"8f5a3c"],[-124,-80,-150,"4f6b72"],[-133,-65.5,-170,"b8a27a"]]:car(b,v)
	# Letters.
	for v in plan.LETTERS:letters(b,vec(v),deg_to_rad(v[2]),v[3],v[4])
	Yards.slabs(b,[[-96,-66],[-86,-84],[-56,-86],[-50,-74],[-52,-46],[-64,-36],[-88,-44]],.1,4.2)
	Yards.boundary(b,"chain",[[-92,-40],[-98,-62],[-88,-86],[-56,-89],[-48,-76],[-49,-48],[-60,-35],[-74,-33]],[[12,2.2,"slide"],[36,1.8],[64,2.4,"slide"],[98,2.2],[124,2.4,"slide"]])
	glow(b,Vector2(-72,-60),"ff7a4a")
	# Mission.
	nave(b,Vector2(44,-104),0.)
	belfry(b,Vector2(44,-113.4),0.)
	Yards.boundary(b,"stone",[[24,-90],[22,-108],[32,-116]],[[9,2.,"swing"]],.1)
	Yards.boundary(b,"stone",[[62,-114],[80,-112],[84,-98],[66,-93]],[[12,2.],[29,2.2,"swing"]],.1)
	# Oil.
	for v in plan.WELLS:jack(b,vec(v),deg_to_rad(v[2]))
	for v in plan.SEEPS:seep(b,vec(v),v[2])
	for i in plan.TANKS.size():barrel(b,vec(plan.TANKS[i]),i)
	for v in [[121,-29,132,-41],[127,-19,133,-30],[156,-29,154,-43],[136,-43,139,-46]]:Dawn.pipe(b,vec(v),Vector2(v[2],v[3]))
	Yards.boundary(b,"palisade",[[134,-43],[139,-56],[158,-59]],[[7,1.8]])
	Yards.boundary(b,"chain",[[100,-12],[99,-28],[108,-42]],[[9,2.4],[24,2.2]])
	# Trailers drawn into a ring, noses to tails, with three ways in.
	ring(b,plan.CIRCLE)
	Yards.boundary(b,"pale",[[-84,56],[-80,74],[-68,86]],[[9,2.],[26,2.,"swing"]])
	# Canyon.
	span(b,plan)
	hanging(b,Vector2(75.6,40.2),.5)
	lookout(b,Vector2(93,29.4),.32)
	# Aeroplanes.
	for v in plan.HULLS:hull(b,vec(v),deg_to_rad(v[2]),v[3],v[4],v[5])
	for v in plan.FINS:fin(b,vec(v),deg_to_rad(v[2]),v[3],int(v[0])%3)
	Dawn.plane(b,Vector2(120,73),2.3,true)
	Dawn.plane(b,Vector2(153,109),-2.,true)
	for v in [[112,78,.2],[88,65.8,-.3],[118,109,.6],[70,104,1.2]]:pods(b,Vector2(v[0],v[1]),v[2])
	for v in [[136,82,.1],[104,93.6+6.,.2]]:wings(b,Vector2(v[0],v[1]),v[2])
	Yards.slabs(b,[[68,78],[92,70],[124,64],[150,64],[152,77],[112,80],[80,85]],.12,4.6)
	Yards.boundary(b,"chain",[[60,86],[70,75],[92,65],[110,58.6]],[[12,2.4,"slide"],[34,2.]])
	Yards.boundary(b,"chain",[[126,57],[146,55],[164,57]],[[8,2.4],[28,2.]])
	Yards.boundary(b,"chain",[[130,94],[154,92.6],[158,106],[150,116]],[[10,2.2,"swing"],[32,2.]])
	stranded(b,"Route 30",[[70,1.7,4,["car","8f5a3c"]],[78,1.9,-6,["hulk"]],[112,-1.8,8,["car","5b7378"]],[156,1.8,-4,["car","a08a5c"]],[186,-1.6,12,["hulk"]],[262,1.7,6,["car","6b7052"]],[300,-1.8,-8,["car","7a4438"]],[334,1.6,4,["hulk"]]])
	for v in plan.SHUT:Fill.gate(b,vec(v))
	for v in plan.DRUMS:Pine.drum(b,vec(v))
	Pine.wires(b,b.area.roads[0],[Vector2(900,900),Vector2(900,900)])

static func car(b,v):
	if b.open(vec(v),[1.2,2.5],deg_to_rad(v[2]),.15):b.arena.car(vec(v),deg_to_rad(v[2]),v[3])
	else:b.missed.append(["car",vec(v)])

# Warm light of one sign that still hums.
static func glow(b,p,tint):
	var lamp=OmniLight3D.new()
	lamp.light_color=Color(tint)
	lamp.light_energy=2.2 if b.arena.night else .0
	lamp.omni_range=17.
	lamp.shadow_enabled=false
	lamp.position=Vector3(p.x,4.,p.y+2.)
	lamp.visible=b.arena.night
	b.arena.add_child(lamp)

# ---- square ---------------------------------------------------------------------
# Tiles and a kerb of painted stones around Old Betty, the well the town grew from.
static func well_ring(b,p):
	for k in 26:
		var a=k*TAU/26.
		var q=p+Vector2(cos(a)*8.4,sin(a)*5.6)
		if b.area.road_gap(q)<.6:continue
		var g=earth(b,q,-a)
		g.box(Vector3(0,.05,0),Vector3(.7,.1,1.5),["c2b9a2","a5432f"][k%2])
		if k%13==4:
			at(b,q).rod(Vector3.ZERO,Vector3(0,1.1,0),.06,"6b4c35",1.,6)
	words(b,"OLD BETTY 1911",Vector3(p.x-1.,.9,p.y+5.9),0.,.009,"e2cf9d")
	var g=wood(b,p+Vector2(-1,5.8))
	for s in [-1,1]:g.rod(Vector3(s*1.,0,0),Vector3(s*1.,1.2,0),.07,"6b4c35",1.,6)
	g.box(Vector3(0,.9,-.04),Vector3(2.4,.56,.06),"5f412c")

# A long table laid for a feast, half of the chairs thrown back.
static func supper(b,p,yaw):
	if not room(b,p,yaw,3.4,1.2,.1,"table"):return
	var g=wood(b,p,yaw)
	for k in 3:
		g.box(Vector3((k-1)*2.1,.78,0),Vector3(2.06,.08,1.),"8a6a48" if k%2 else "7a5b3e")
		for s in [-1,1]:g.box(Vector3((k-1)*2.1+s*.8,.38,0),Vector3(.1,.76,.8),"5f4833")
	g.box(Vector3(-.6,.83,0),Vector3(4.4,.02,.7),"a5432f")
	for k in 9:
		g.solid(Vector3(k*.7-2.8,.88,.28*sin(k*2.)),Vector3(.26,.06,.26),"cfc3a4" if k%3 else "8c4a33",1.,Vector3.ZERO,9)
		if k%2:g.rod(Vector3(k*.7-2.6,.82,-.2),Vector3(k*.7-2.6,1.1,-.2),.05,"4f5f3f",.6,6)
	for k in 6:
		var s=-1. if k%2 else 1.
		var t=Vector3(1.4*float(k%3==1),k*.4,0)
		g.box(Vector3((k/2-1)*2.1,.42 if t.x==0. else .25,s*1.),Vector3(.45,.06,.45),"6b4c35",t)
		g.box(Vector3((k/2-1)*2.1,.72 if t.x==0. else .2,s*(1.22 if t.x==0. else 1.4)),Vector3(.45,.6,.06),"6b4c35",t)
	b.low(p,yaw,Vector2(3.1,.6))

# ---- motel ----------------------------------------------------------------------
# A wing of mud-brick rooms. The roofs fell in long ago; round piers stand
# between the doors and every room keeps its bed and its own bad story.
static func cabins(b,p,yaw,n,no):
	var w=4.5
	var d=5.2
	var half=n*w*.5
	for i in n:
		var x=(i+.5)*w-half
		var q=off(p,yaw,x,0)
		var g=earth(b,q,yaw)
		for k in 6:g.box(Vector3((k%2-.5)*w*.5,.02,(k/2-1)*d*.33),Vector3(w*.5-.03,.05,d*.33-.03),Color(["a2583f","93765a","8d6048"][(i+no)%3]).darkened(.06*(k%3)))
		var s=1. if (i+no)%2 else -1.
		g=wood(b,q,yaw)
		if (i+no)%4!=2:
			g.box(Vector3(s*1.25,.3,-1.2),Vector3(1.4,.5,2.1),"6b4c35",Vector3(0,.06*sin(i*3.),0))
			g.box(Vector3(s*1.25,.6,-1.1),Vector3(1.36,.16,1.9),["a5432f","4f7a78","c2a35a"][(i+no)%3],Vector3(0,.06*sin(i*3.),0))
			g.box(Vector3(s*1.25,.72,-1.9),Vector3(1.1,.14,.4),"cfc3a4")
			b.low(off(q,yaw,s*1.25,-1.2),yaw,Vector2(.7,1.05))
		if (i+no)%4==2:
			for k in 7:g.solid(Vector3(sin(k*2.4)*1.4,.2,-1.3+cos(k*1.9)*.9),Vector3(.9,.4+.1*(k%3),.7),RED[k%4],.6,Vector3(0,k,0),6)
		if (i+no)%4==3:
			for k in 9:g.box(Vector3(-s*1.4+.13*k-.5,1.5+.05*(k%2),-d*.5+.28),Vector3(.04,.7,.02),"3b2a22",Vector3(0,0,1.1 if k%5==4 else 0.))
		if i%3==1:g.solid(Vector3(-s*1.2,.03,.3),Vector3(1.3,.02,1.7),"5a2a22",.7,Vector3(0,.4,0),9)
	var c=Color(MUD[no%4])
	# Back and party walls, then the piers of the front.
	var back=2.7 if front_z(yaw)>-.5 else 1.3
	for i in n:mud(b,p,yaw,(i+.5)*w-half,-d*.5,w*.5,.2,back,c,i)
	for i in n+1:
		mud(b,p,yaw,i*w-half,-d*.12,.2,d*.38,1.9 if i%2 else 2.3,c,i+3)
		mud(b,p,yaw,i*w-half,d*.5,.75 if i>0 and i<n else .6,.24,1.5 if yaw<1. and yaw>-1. else 1.9,c.lightened(.03),i+5)
	for i in n:
		if (i+no)%3==1:continue
		wood(b,off(p,yaw,(i+.5)*w-half,d*.5+.7),yaw).box(Vector3(0,.05,0),Vector3(w-.3,.1,1.1),"9a7a5a" if i%2 else "8d6d50")
	for i in n:words(b,str(no+1,i+1),Vector3(0,1.15,0)+to3(off(p,yaw,i*w-half,d*.5+.27)),yaw,.007,"4a3024")

static func front_z(yaw):return cos(yaw)
static func to3(p):return Vector3(p.x,0,p.y)

# A thick mud wall with a round, uneven crown.
static func mud(b,p,yaw,x,z,hx,hz,h,c,n):
	var q=off(p,yaw,x,z)
	if b.area.road_gap(q)<.4:return
	var g=wood(b,q,yaw)
	var long=maxf(hx,hz)*2.
	var m=maxi(1,int(long/1.2))
	for k in m:
		var u=(k+.5)/m*2.-1.
		var y=h*(1.-.16*absf(sin(k*2.1+n)))
		var s=Vector3(hx*2./m+.04 if hx>hz else hx*2.1,y,hz*2./m+.04 if hz>=hx else hz*2.1)
		var at_=Vector3(u*hx if hx>hz else 0.,y*.5,u*hz if hz>=hx else 0.)
		g.solid(at_,s,c.darkened(.05*((k+n)%3)),.94,Vector3.ZERO,4)
		g.solid(at_+Vector3(0,y*.5,0),Vector3(s.x*1.02,.24,s.z*1.08),c.lightened(.05),.7,Vector3.ZERO,4)
		if (k+n)%3==0:g.box(at_+Vector3(0,-.1,s.z*.5+.005),Vector3(.5,.13,.02),"7a4a33")
	b.wall(q,yaw,Vector2(hx,hz))

# The pool holds sand, a mattress and three sunbeds.
static func basin(b,p,yaw):
	var g=earth(b,p,yaw)
	for k in 30:
		var a=k*TAU/30.
		g.box(Vector3(cos(a)*6.3,.09,sin(a)*3.7),Vector3(1.,.18,.7),"4f7a78" if k%3==0 else "c2b59a",Vector3(0,-a+PI*.5,0))
	g.solid(Vector3(0,.03,0),Vector3(12.,.05,6.8),"7fa09a",.98,Vector3.ZERO,22)
	g.solid(Vector3(-1.4,.05,.4),Vector3(8.6,.14,5.2),"b08a62",.7,Vector3.ZERO,14)
	g.solid(Vector3(2.,.09,.8),Vector3(4.4,.3,3.2),"b9946c",.35,Vector3(0,.5,0),10)
	g=wood(b,p,yaw)
	g.box(Vector3(-2.6,.32,.2),Vector3(1.4,.2,2.),"9a8f86",Vector3(.06,.7,.05))
	for v in [[1.6,-1.2,.3],[3.4,.2,-.5]]:
		g.box(Vector3(v[0],.42,v[1]),Vector3(.7,.07,1.7),"c2a35a",Vector3(.12,v[2],0))
		g.box(Vector3(v[0],.7,v[1]-.9),Vector3(.7,.6,.06),"c2a35a",Vector3(-.6,v[2],0))
	b.low(p,yaw,Vector2(6.2,2.2))
	b.low(p,yaw,Vector2(4.2,3.5))
	b.keep(p,Vector2(7.4,4.8),yaw)

# Free-standing arches at the entrance of the court.
static func arcade(b,p,yaw,n):
	for k in n+1:
		mud(b,p,yaw,(k-n*.5)*4.2,0,.45,.45,2.6,Color(MUD[1]),k)
	for k in n:
		if k==1:continue
		var g=wood(b,off(p,yaw,(k-n*.5+.5)*4.2,0),yaw)
		for j in 7:
			var a=PI*(j+.5)/7.
			g.box(Vector3(cos(a)*1.65,2.3+sin(a)*.75,0),Vector3(.75,.42,.7),Color(MUD[(j+k)%2]),Vector3(0,0,a-PI*.5))
	words(b,"SIESTA COURT",to3(off(p,yaw,-4.2,.5))+Vector3(0,3.35,0),yaw,.008,"5f412c")

# ---- drive-in --------------------------------------------------------------------
# It came in from the north, too low. The nose lies among the first row, the tail
# still sticks out of the sky in the picture.
static func pierced(b,p):
	var yaw=.16
	hull(b,off(p,yaw,1.,6.6),yaw+PI*.5,6.,1,"a9a698",false)
	var g=wood(b,p,yaw)
	g.rod(Vector3(-.3,3.6,-5.6),Vector3(.9,1.9,.6),1.5,"a9a698",1.2,12)
	b.wall(off(p,yaw,.4,-1.6),yaw,Vector2(1.6,2.))
	nose(g,Vector3(1.3,1.3,15.4),"a9a698")
	b.wall(off(p,yaw,1.3,15.4),yaw,Vector2(1.7,1.7))
	# Edges of the hole, bent forward around the hull.
	for k in 11:
		var a=k*TAU/11.
		g.solid(Vector3(cos(a)*2.9,3.+sin(a)*2.5,-3.3),Vector3(1.1,1.5,.07),["b9b3a0","7d6a58","3b3431"][k%3],.2,Vector3(.7,0,a-PI*.5),4)
	var f=P.turn(g,Vector3(-.4,5.4,-5.4),Vector3(.42,0,.1))
	Dawn.plate(g,[Vector3(0,0,2.6),Vector3(0,4.6,-.6),Vector3(0,4.7,-2.),Vector3(0,0,-1.8)],.34,"a9a698")
	Dawn.plate(g,[Vector3(.02,2.6,.6),Vector3(.02,3.8,-.2),Vector3(.02,3.8,-1.95),Vector3(.02,2.6,-1.9)],.38,"a5432f")
	for s in [-1,1]:Dawn.plate(g,[Vector3(s*.2,.3,1.2),Vector3(s*4.2,.5,0),Vector3(s*4.2,.5,-1.3),Vector3(s*.2,.3,-1.6)],.2,"9a978a")
	g.frame=f
	# One wing was wiped off and lies over the kerb of the playground.
	wings(b,off(p,yaw,-9.5,9.),.9)
	pods(b,off(p,yaw,9.,6.),.5)
	light(b,"embers",off(p,yaw,-2.,13.),0.)
	for k in 9:earth(b,off(p,yaw,sin(k*2.4)*3.,4.+k*1.5),k).solid(Vector3(0,.03,0),Vector3(2.4,.04,1.8),"3b3431",.7,Vector3.ZERO,8)

# ---- letters ----------------------------------------------------------------------
# Steel letters off old roofs, taller than a man, on their frames. Missing ones
# leave a way through.
static func letters(b,p,yaw,text,tint):
	var step=2.7
	for i in text.length():
		var q=off(p,yaw,(i-(text.length()-1)*.5)*step,.25*sin(i*2.+p.x))
		var k=(i*3+int(absf(p.x)))%7
		if k==2 or not b.open(q,[1.,.35],yaw,.02):continue
		var lying=k==4
		lay(b,"letter %s %s %s"%[text[i],tint,lying],func(g):letter(g,text[i],tint,lying),off(q,yaw,0,1. if lying else 0.),yaw+.06*sin(i*5.),"shells")
		if lying:b.low(off(q,yaw,0,1.2),yaw,Vector2(1.,1.4))
		else:b.wall(q,yaw,Vector2(1.05,.32))

static func letter(g,ch,tint,lying):
	var f=g.frame
	if lying:g.frame=f*Transform3D(Basis.from_euler(Vector3(-PI*.5+.08,0,0)),Vector3(0,.3,2.))
	var c=Color(tint)
	var rows=FONT.get(ch,FONT.O)
	for j in 5:
		for i in 3:
			if rows[j][i]=="0":continue
			var q=Vector3((i-1)*.66,3.-j*.62,0)
			g.box(q,Vector3(.67,.63,.42),c.darkened(.05*((i+j)%3)))
			g.box(q+Vector3(0,0,.2),Vector3(.5,.48,.08),"c9bfa4" if (i*3+j)%5 else "5f5448")
			g.solid(q+Vector3(0,0,.27),Vector3(.13,.13,.1),"ffd98a" if (i+j*2)%4 else "3b3431",.8,Vector3.ZERO,6)
	if not lying:
		for s in [-1,1]:
			g.rod(Vector3(s*.7,0,-.3),Vector3(s*.7,3.2,-.3),.06,"5d5b56",1.,5)
			g.rod(Vector3(s*.7,0,-1.1),Vector3(s*.7,2.1,-.3),.045,"5d5b56",1.,4)
			g.box(Vector3(s*.7,.08,-.7),Vector3(.3,.16,1.1),"7d776b")
	for k in 4:P.grime(g,Vector3(-.9+k*.5,3.2,.25),Vector3(-.5+k*.5,3.2,.25),.8,2,P.RUST)
	g.frame=f

# ---- mission -----------------------------------------------------------------------
static func nave(b,p,yaw):
	var half=Vector2(9.,4.6)
	b.own(p)
	for i in 9:
		for j in 4:
			var g=earth(b,off(p,yaw,(i-4)*2.,(j-1.5)*2.25),yaw)
			g.box(Vector3(0,.02,0),Vector3(1.96,.05,2.2),Color("a2684a").darkened(.05*((i*3+j)%4)) if (i*5+j)%7 else Color("8a7358"))
	var c=Color(MUD[2])
	for v in [[-5.6,3.4],[5.6,3.4]]:mud(b,p,yaw,v[0],half.y,v[1],.4,1.1,c,int(v[0])+9)
	for v in [[-6.,3.],[1.,2.6],[7.2,1.8]]:mud(b,p,yaw,v[0],-half.y,v[1],.45,3.4,c,int(v[0])+12)
	for s in [-1,1]:
		mud(b,p,yaw,s*half.x,-2.7,.4,1.9,3.,c,s+4)
		mud(b,p,yaw,s*half.x,3.4,.4,1.2,1.6,c,s+7)
	# Pews both ways, an altar piled with candles, painted saints on the back wall.
	for k in 5:
		if k==2:continue
		for s in [-1,1]:
			if (k+s)%4==3:continue
			var q=off(p,yaw,-5.4+k*2.4,s*2.5)
			var g=wood(b,q,yaw)
			g.box(Vector3(0,.45,0),Vector3(.55,.08,2.),"6b4c35")
			g.box(Vector3(-.26,.75,0),Vector3(.08,.7,2.),"5f412c",Vector3(0,0,.12))
			b.low(q,yaw,Vector2(.35,1.))
	var q=off(p,yaw,6.8,-.4)
	var g=wood(b,q,yaw)
	g.box(Vector3(0,.5,0),Vector3(1.,1.,2.6),"8f8573")
	g.box(Vector3(0,1.04,0),Vector3(1.2,.12,2.9),"a5432f")
	for k in 7:g.rod(Vector3(.2*sin(k*2.),1.1,k*.36-1.1),Vector3(.2*sin(k*2.),1.25+.1*(k%3),k*.36-1.1),.04,"d8cfa8",1.,6)
	b.low(q,yaw,Vector2(.6,1.4))
	g=wood(b,off(p,yaw,-6.,-half.y+.5),yaw)
	for k in 4:
		g.solid(Vector3(k*1.3-1.9,1.7,0),Vector3(.8,1.7,.06),["4f7a78","a5432f","c2a35a","5f6b4c"][k],.8,Vector3.ZERO,4)
		g.solid(Vector3(k*1.3-1.9,2.6,.02),Vector3(.42,.42,.06),"d9b98a",1.,Vector3(PI*.5,0,0),9)
	light(b,"embers",off(p,yaw,5.4,1.8),yaw)

# The wall of bells behind it is what one steers by in the north.
static func belfry(b,p,yaw):
	if not room(b,p,yaw,3.6,.7,.0,"belfry"):return
	var g=wood(b,p,yaw)
	var c=Color(MUD[2])
	for s in [-1,0,1]:g.solid(Vector3(s*2.6,3.2,0),Vector3(1.2 if s else 1.,6.4,1.1),c.darkened(.05*absf(s)),.9,Vector3.ZERO,4)
	g.box(Vector3(0,2.1,0),Vector3(6.,1.,1.),c.darkened(.06))
	g.box(Vector3(0,6.2,0),Vector3(6.6,.7,1.15),c)
	g.solid(Vector3(0,7.1,0),Vector3(4.4,1.3,1.),c.lightened(.04),.42,Vector3.ZERO,4)
	g.box(Vector3(0,8.5,0),Vector3(.16,1.5,.16),"5f412c")
	g.box(Vector3(0,8.7,0),Vector3(.9,.16,.16),"5f412c")
	for s in [-1,1]:
		if s<0:
			g.solid(Vector3(-1.35,4.6,0),Vector3(1.2,1.1,1.2),"7a6a42",.55,Vector3(0,0,.12),12)
			g.rod(Vector3(-1.35,5.1,0),Vector3(-1.35,5.9,0),.05,P.IRON,1.,5)
	g.solid(Vector3(2.4,.55,2.2),Vector3(1.2,1.1,1.2),"7a6a42",.55,Vector3(1.4,.3,0),12)
	b.low(off(p,yaw,2.4,2.2),yaw,Vector2(.6,.6))
	b.wall(p,yaw,Vector2(3.3,.6))

# ---- oil --------------------------------------------------------------------------
static func jack(b,p,yaw):
	if not b.stamps.has("mesa jack"):b.stamps["mesa jack"]=Pine.stamp(func(g):Wells.pumpjack(g),[])
	b.own(p)
	b.copy(b.stamps["mesa jack"],b.hard,p,yaw)
	for w in [[-1.2,0,5.8,2.],[3.05,.2,1.3,1.6]]:Street.wall(b.arena,p,yaw,w)

# Tar that comes up by itself: a black, shining lens with whatever walked in.
static func seep(b,p,r):
	var g=earth(b,p,r*3.)
	P.stain(g,Vector3.ZERO,Vector2(r*3.2,r*2.5),"3a302b",r)
	g=at(b,p,r*3.)
	g.solid(Vector3(0,.03,0),Vector3(r*2.1,.05,r*1.6),"191618",.95,Vector3.ZERO,16)
	g.solid(Vector3(.2,.05,.1),Vector3(r*1.5,.03,r*1.1),"2b2830",.9,Vector3(0,.5,0),13)
	for k in 5:g.solid(Vector3(sin(k*2.4)*r*.7,.07,cos(k*1.9)*r*.5),Vector3(.34+.1*(k%3),.2,.34+.1*(k%3)),"211d20",.4,Vector3.ZERO,8)
	g=earth(b,p,r*3.)
	if r>2.3:
		# Ribs of a steer and a sign that came too late.
		for k in 5:
			P.tube(g,[Vector3(k*.36-.8,.04,-.5),Vector3(k*.36-.8,.75,-.3),Vector3(k*.36-.75,.8,.1)],.045,"c9bd9c",5)
		g.solid(Vector3(1.3,.2,-.2),Vector3(.4,.34,.6),"c9bd9c",.6,Vector3(0,.4,.2),7)
	for k in 7:
		if k%2:P.rock(g,Vector3(cos(k*.9)*r*1.45,0,sin(k*.9)*r*1.15),Vector3(.5,.35,.4),RED[k%4],k)
	b.keep(p,Vector2(r*1.2,r))

static func barrel(b,p,n):
	if not room(b,p,0.,1.9,1.9,.0,"oil tank"):return
	lay(b,"oil tank %d"%(n%2),func(g):barrel_(g,n%2),p,0.)
	b.wall(p,0.,Vector2(1.6,1.6))
static func barrel_(g,n):
	var c=Color(["7f8a80","9a7a5a"][n])
	g.solid(Vector3(0,.12,0),Vector3(4.2,.24,4.2),"857e70",1.,Vector3.ZERO,16)
	g.solid(Vector3(0,2.,0),Vector3(3.7,3.7,3.7),c,1.,Vector3.ZERO,18)
	g.solid(Vector3(0,4.05,0),Vector3(3.8,.5,3.8),c.lightened(.07),.25,Vector3.ZERO,18)
	for y in [.7,1.9,3.1]:P.ring(g,Vector3(0,y,0),1.87,.04,c.darkened(.25),18)
	P.ladder(g,Vector3(0,.2,2.1),Vector3(0,3.9,1.9),.44,10)
	for k in 7:P.grime(g,Vector3(-1.1+k*.32,3.7,1.86-absf(k-3)*.14),Vector3(-.9+k*.32,3.7,1.86-absf(k-3)*.14),1.9,2,"231d1c")
	g.box(Vector3(.9,1.6,1.72),Vector3(.8,.5,.04),"c9b05a",Vector3(0,.5,0))

# ---- trailers ----------------------------------------------------------------------
static func ring(b,v):
	var mid=vec(v)
	var tints=["a9aca5","9ba3a0","b0a893"]
	for k in 10:
		if k in [1,4,8]:continue
		var a=k*TAU/10.+.32
		var p=mid+Vector2(cos(a),sin(a)*.94)*v[2]
		# The awning looks at the fire.
		var yaw=atan2(mid.x-p.x,mid.y-p.y)
		if not b.open(p,[3.,1.2],yaw,.05) or b.area.road_gap(p)<1.6:
			b.missed.append(["trailer",p.round()])
			continue
		lay(b,"trailer %d"%(k%3),func(g):Far.trailer(g,tints[k%3]),p,yaw)
		b.wall(off(p,yaw,-.15,0),yaw,Vector2(2.65,1.05))
	# Between them doors, sheets and a fridge close what the drawbars left open.
	for k in [0,3,6]:
		var a=k*TAU/10.+.63
		var p=mid+Vector2(cos(a),sin(a)*.94)*(v[2]+.4)
		var yaw=atan2(mid.x-p.x,mid.y-p.y)
		if not b.open(p,[1.,.2],yaw,.0) or b.area.road_gap(p)<1.:continue
		var g=wood(b,p,yaw)
		for j in 3:g.box(Vector3(j*.8-.8,.8-.1*j,.05*j),Vector3(.76,1.6-.2*j,.08),["7a4438","8a8d84","6b5a44"][j],Vector3(.06,0,.05*sin(j*3.)))
		b.low(p,yaw,Vector2(1.2,.2))
	var g=earth(b,mid)
	for k in 12:g.solid(Vector3(cos(k*.52)*1.5,.14,sin(k*.52)*1.5),Vector3(.5,.3,.44),RED[k%4],.6,Vector3(0,k,0),6)

# ---- canyon ------------------------------------------------------------------------
static func span(b,plan):
	var a=Vector2(117.2,22.6)
	var c=Vector2(117.8,51.6)
	var way=a.direction_to(c)
	var yaw=-way.angle()
	var long=a.distance_to(c)
	var n=int(long/.44)
	for k in n:
		if k%19==11:continue          # a plank is gone here and there
		var t=(k+.5)/n
		var g=wood(b,a+way*long*t,yaw)
		g.box(Vector3(0,-.03,.05*sin(k*2.3)),Vector3(.36,.09,3.7-.25*float(k%7==3)),["8a7050","7a6247","6c553d","927a58"][(k*3)%4],Vector3(0,.03*sin(k*5.),.02*sin(k)))
	var g=wood(b,(a+c)*.5,yaw)
	for s in [-1,1]:
		var last=null
		for k in 15:
			var t=k/14.
			var v=Vector3((t-.5)*long,1.55-.8*sin(t*PI),s*1.95)
			if last!=null:g.rod(last,v,.05,"b09a70",1.,5)
			last=v
			g.rod(v,Vector3(v.x,-.05,s*1.85),.022,"9a865f",1.,3)
			if k%2:g.rod(v,Vector3(v.x+long/14.,-.05,s*1.85),.018,"9a865f",1.,3)
		g.rod(Vector3(-long*.5,-.12,s*1.5),Vector3(long*.5,-.12,s*1.5),.07,"8a7450",1.,5)
		b.low((a+c)*.5+way.orthogonal()*s*1.95,yaw,Vector2(long*.5,.1))
		for e in [a,c]:
			var q=e+way.orthogonal()*s*2.1
			var h=wood(b,q,yaw)
			h.rod(Vector3(0,-.4,0),Vector3(0,2.5,0),.2,"5f4833",.85,8)
			for y in [.5,1.45,1.6]:P.ring(h,Vector3(0,y,0),.23,.05,"b09a70",8)
			b.wall(q,yaw,Vector2(.22,.22))
	words(b,"ONE AT A TIME",Vector3(a.x-3.4,1.3,a.y-1.2),0.,.008,"d8c9a0")
	var h=wood(b,a+Vector2(-3.4,-1.3))
	h.rod(Vector3(0,0,-.08),Vector3(0,1.6,-.08),.07,"5f4833",1.,6)
	h.box(Vector3(0,1.3,-.03),Vector3(1.9,.5,.06),"5f412c",Vector3(0,0,.04))
	if plan.has_method("ravine"):floor_(b,plan)

# What one sees when looking down: boulders, a dry stream, two wrecks.
static func floor_(b,plan):
	var line=[[64,57],[76,51],[90,44],[106,40],[122,33],[138,29],[154,34],[172,33]]
	for i in line.size()-1:
		var a=vec(line[i])
		var c=vec(line[i+1])
		for k in 5:
			var p=a.lerp(c,k/5.)
			var y=plan.depth(p)
			earth(b,p,-(c-a).angle(),y).solid(Vector3(0,.05,0),Vector3(3.9,.08,2.1+.5*sin(k*2.+i)),"c09a72",.8,Vector3.ZERO,9)
			var side=Vector2(1.,2.2) if k%2 else Vector2(-.6,-2.4)
			if k==0 or k==4 or plan.relief.on_way(p+side,1.6):continue
			P.rock(earth(b,p+side,k,plan.depth(p+side)),Vector3.ZERO,Vector3(1.7,1.1,1.4) if k%2 else Vector3(1.3,.9,1.6),RED[(k+i)%4],k+i)
			if p.x<112.:b.low(p+side,-float(k),Vector2(.8,.65))
	for v in [[129,32.4,-.4,"5b7378"]]:
		var p=vec(v)
		var g=at(b,p,v[2],plan.depth(p))
		var f=P.turn(g,Vector3(0,.8,0),Vector3(.1,0,2.7))
		g.box(Vector3.ZERO,Vector3(4.1,.7,1.8),v[3])
		g.solid(Vector3(-.2,.6,0),Vector3(2.4,.6,1.6),Color(v[3]).darkened(.2),.8,Vector3.ZERO,4)
		for x in [-1.3,1.3]:
			for s in [-1,1]:g.rod(Vector3(x,-.4,s*.8),Vector3(x,-.4,s*1.),.34,P.RUBBER,1.,10)
		g.frame=f

# The tour bus did not stop in time. Its rear wheels still hold the rim.
static func hanging(b,p,yaw):
	var g=at(b,p,yaw)
	var f=P.turn(g,Vector3(0,-1.5,.6),Vector3(0,-PI*.5,0))
	g.frame=g.frame*Transform3D(Basis(Vector3(0,0,1),-.34),Vector3(0,.55,0))
	Plots.bus(g,1,"5f7f86")
	g.frame=f
	b.wall(off(p,yaw,0,-2.4),yaw,Vector2(1.3,2.4))
	# What its nose brought down lies under it, so nobody walks through the cab.
	if b.area.height(off(p,yaw,0,3.))<0.:
		for k in 6:
			var q=off(p,yaw,sin(k*2.2)*.9,.9+k*.85)
			P.rock(earth(b,q,k,b.area.height(q)),Vector3.ZERO,Vector3(1.9-.12*k,1.3-.1*k,1.7),RED[k%4],k)
		b.wall(off(p,yaw,0,2.9),yaw,Vector2(1.35,2.9))
	for k in 5:
		var q=off(p,yaw,sin(k*2.4)*2.,-6.-k*.7)
		P.suitcase(at(b,q,k),Vector3.ZERO,["7a4438","4f6b72","a08a5c"][k%3],Vector3(0,k,0))
	words(b,"CANYON TOURS",to3(off(p,yaw,-1.3,-3.))+Vector3(0,1.9,0),yaw-PI*.5,.008,"e2cf9d")

static func lookout(b,p,yaw):
	for k in 7:
		var q=off(p,yaw,(k-3)*1.7,0)
		if not b.area.inside(q) or not b.open(q,[.7,.1],yaw,.0):continue
		var g=wood(b,q,yaw)
		g.rod(Vector3(-.8,0,0),Vector3(-.8,1.1,0),.08,"6b4c35",1.,6)
		if k!=4:
			for y in [.55,1.]:g.rod(Vector3(-.8,y,0),Vector3(.9,y,0),.06,"7a5b3e",1.,5)
			b.low(q,yaw,Vector2(.85,.1))
	var q=off(p,yaw,-1.6,-1.2)
	if b.open(q,[.3,.3],yaw,.1):
		var g=at(b,q,yaw+.3)
		g.rod(Vector3(0,0,0),Vector3(0,1.2,0),.1,"4f5f63",.8,8)
		g.rod(Vector3(0,1.35,-.4),Vector3(0,1.25,.5),.16,"8d9693",1.1,10)
		g.box(Vector3(0,1.1,-.16),Vector3(.2,.24,.12),"a5432f")
		b.low(q,yaw,Vector2(.2,.2))

# ---- aeroplanes ----------------------------------------------------------------------
# A length of cabin with both ends open and the roof cut away. One can run
# through it along x, and out through a gap in either side.
const SIDES=12
static func hull(b,p,yaw,half,n,tint,fixed=true):
	if fixed and not room(b,p,yaw,half,2.1,.0,"hull"):return
	var gate=[-half*.35,half*.3]
	b.own(p)
	var g=b.shells
	g.at(Vector3(p.x,0,p.y),yaw)
	cabin(g,half,Color(tint),n,gate)
	b.hard.at(Vector3(p.x,0,p.y),yaw)
	for k in int(half*.9):
		if (k*3+n)%4==1:continue
		var x=-half+1.4+k*2.
		if x>half-1.:break
		for s in [-1,1]:
			if absf(x-gate[0 if s>0 else 1])<2.1:continue
			Dawn.seat(b.hard,Vector3(x,.1,s*1.25),1.)
	for s in [-1,1]:
		var hole=gate[0 if s>0 else 1]
		var a=[-half,hole-1.6]
		var c=[hole+1.6,half]
		for r in [a,c]:
			if r[1]-r[0]>.5:wall(b,p,yaw,(r[0]+r[1])*.5,s*2.,(r[1]-r[0])*.5,.2)

static func cabin(g,half,c,n,gate):
	var r=2.15
	var mid=1.45
	var count=int(half*2./1.45)
	for i in count:
		var x0=-half+half*2.*i/count
		var x1=-half+half*2.*(i+1)/count
		var x=(x0+x1)*.5
		for j in SIDES:
			var a0=j*TAU/SIDES
			var a1=(j+1)*TAU/SIDES
			var a=(a0+a1)*.5
			var near=cos(a)>0.
			if sin(a)<-.75 or sin(a)>.62 and (i*5+j+n)%9:continue
			if near and sin(a)>.3 and (i*3+n)%4:continue
			if absf(x-gate[0 if near else 1])<1.5 or (i*7+j*3+n)%17==4:continue
			var q=[Vector3(x0,mid+sin(a0)*r,cos(a0)*r),Vector3(x0,mid+sin(a1)*r,cos(a1)*r),Vector3(x1,mid+sin(a1)*r,cos(a1)*r),Vector3(x1,mid+sin(a0)*r,cos(a0)*r)]
			var out=Vector3(0,sin(a),cos(a))
			var tint=c.darkened(.04*((i*3+j)%4))
			if absf(sin(a))<.3 and sin(a)<0.:tint=Color(["a5432f","4f6b72","b08a3a","5f6b4c"][n%4]).darkened(.05*(i%3))
			elif (i*5+j*7+n)%11==0:tint=tint.lerp(Color("7b4a30"),.5)
			Garage.face(g,q,tint,out)
			Garage.face(g,q.map(func(v):return v-out*.06),Color("7d7a5f").darkened(.1*(j%3)),-out)
			if sin(a)>0. and sin(a)<.35 and i%2:g.box((q[0]+q[2])*.5+out*.02,Vector3(.4,.44,.07),"2b3a40")
		if i%2==0:
			var last=null
			for j in SIDES+1:
				var a=j*TAU/SIDES
				var v=Vector3(x0+.04,mid+sin(a)*r*.98,cos(a)*r*.98)
				if last!=null and v.y>.1 and last.y>.1 and (i%4==0 or v.y<mid+1.2):g.rod(last,v,.055,"66675a",1.,4)
				last=v if v.y>.1 else null
	g.box(Vector3(0,.06,0),Vector3(half*2.-.2,.1,3.1),"6b6a60")
	for k in int(half):g.box(Vector3(-half+1.+k*2.,.13,0),Vector3(1.8,.03,.9),"5a4a44" if (k+n)%3 else "44403c")
	# Red sand has blown in at one end.
	g.solid(Vector3(-half+.8,.14,.5),Vector3(3.2,.5,2.6),"a5683f",.3,Vector3(0,.4,0),9)
	for k in 5:g.solid(Vector3(-half+k*half*.45,.12,2.3),Vector3(2.4,.4,1.1),"a5683f",.4,Vector3(0,k,0),7)

static func nose(g,p,tint):
	var f=P.turn(g,p,Vector3(PI*.5,0,0))
	g.loft([[-1.2,4.1,4.1,0],[.4,4.,3.9,0],[1.6,3.1,2.9,.2],[2.5,1.8,1.6,.4],[3.,.5,.5,.55]],tint,12)
	g.frame=f
	for k in 4:g.box(p+Vector3((k-1.5)*.72,1.55-.12*absf(k-1.5),1.1),Vector3(.6,.6,.08),"26333a",Vector3(-.75,0,0))
	g.box(p+Vector3(0,-.2,-1.),Vector3(4.2,.5,.3),"a5432f")

static func fin(b,p,yaw,text,n):
	if not room(b,p,yaw,2.3,.4,.0,"fin"):return
	lay(b,"fin %d"%n,func(g):fin_(g,n),p,yaw,"shells")
	b.wall(p,yaw,Vector2(2.,.28))
	words(b,text,to3(off(p,yaw,-.4,.26))+Vector3(0,1.1,0),yaw,.011,"e6dcc0")
static func fin_(g,n):
	var c=Color(["a39c8e","8f978f","b0a48c"][n])
	Dawn.plate(g,[Vector3(-2.2,0,0),Vector3(1.9,0,0),Vector3(2.5,3.9+.4*n,0),Vector3(.9,3.9+.4*n,0)],.34,c)
	Dawn.plate(g,[Vector3(-.5,1.9,.01),Vector3(2.2,1.9,.01),Vector3(2.4,3.1,.01),Vector3(.55,3.1,.01)],.38,["a5432f","4f6b72","b08a3a"][n])
	g.solid(Vector3(0,.1,0),Vector3(4.6,.5,1.5),"96623f",.5,Vector3.ZERO,9)
	for k in 6:P.scab(g,Vector3(-1.4+k*.6,.8+.4*(k%3),.2),.6,.2,P.RUST,k,k)
	for k in 3:P.rock(g,Vector3(k*1.4-1.4,0,.8),Vector3(.5,.3,.4),RED[k],k)

# Engines on blocks, tarred over.
static func pods(b,p,yaw):
	if not room(b,p,yaw,2.2,1.6,.1,"engines"):return
	var g=at(b,p,yaw)
	for s in [-.85,.85]:
		g.rod(Vector3(-1.6,.95,s),Vector3(1.2,.95,s),.68,"8f978f" if s<0. else "a39c8e",1.05,12)
		g.rod(Vector3(1.2,.95,s),Vector3(1.75,.95,s),.72,"5d6266",.86,12)
		g.rod(Vector3(1.6,.95,s),Vector3(1.9,.95,s),.5,"2b2a2c",.3,12)
		g.rod(Vector3(-1.6,.95,s),Vector3(-2.2,.95,s),.45,P.RUST,.6,10)
		for x in [-.9,.7]:g.box(Vector3(x,.14,s),Vector3(.4,.28,1.2),"6b5640")
	b.wall(p,yaw,Vector2(2.,1.5))

# Three wings laid on trestles: cover to the waist.
static func wings(b,p,yaw):
	if not room(b,p,yaw,3.6,1.5,.1,"wings"):return
	var g=wood(b,p,yaw)
	for k in 3:Dawn.plate(g,[Vector3(-3.8,.35+k*.36,1.4-.1*k),Vector3(3.6-.3*k,.35+k*.36,.7),Vector3(3.6-.3*k,.35+k*.36,-.6),Vector3(-3.8,.35+k*.36,-1.3)],.24,["a39c8e","8f978f","b0a48c"][k])
	for x in [-2.6,2.2]:g.box(Vector3(x,.14,0),Vector3(.3,.28,2.6),"6b5640")
	b.low(p,yaw,Vector2(3.5,1.2))

# ---- the rim -------------------------------------------------------------------------
# Broken red ledges close the land. Along the canyon the same ledges go down.
static func edge(b,plan):
	var hole=plan.gulf()
	round_(b,2.8,func(p,out,yaw,w,k,i):
		if Geometry2D.is_point_in_polygon(p+out*2.,hole):
			if b.area.shapes.slice(1).any(func(s):return s.size()>2 and Geometry2D.is_point_in_polygon(p,s)):return
			for j in 3:
				var q=p+out*(.5+j*.95)
				var g=earth(b,q,yaw)
				g.solid(Vector3(.3*sin(k*3.+j),-.55-j*1.25,0),Vector3(w+.7,1.35,1.9),Far.BANDS[(k+j*3+i)%8],.82,Vector3(.05*sin(k),.12*sin(k*2.+j),0),6)
			if k%5==2:P.rock(earth(b,p-out*.3),Vector3.ZERO,Vector3(.8,.5,.6),RED[k%4],k)
			return
		if b.area.height(p-out*.3)<-1.:
			# A slide of boulders shuts the bed below the ropes.
			for j in 3:P.rock(earth(b,p+out*(j*.8-.5)+out.orthogonal()*.7*sin(j*2.+k),k+j*2.,b.area.height(p-out*.3)-.1),Vector3.ZERO,Vector3(2.5,1.5+.7*j+.3*sin(k*2.),2.1),RED[(k+j)%4],k+j)
			return
		if gated(b,p):return
		var low_=out.y>.3
		var g=earth(b,p+out*1.1,yaw)
		var h=(.9 if low_ else 2.1)*(1.+.35*sin(k*2.3+i))
		for j in 2:g.solid(Vector3((j-.5)*w*.5,h*(.5-.22*j),0),Vector3(w*.75,h*(1.-.4*j),1.9+.3*sin(k+j)),Far.BANDS[(k*3+j+i)%8],.66,Vector3(.05*sin(k*2.),k*.7,.04),6)
		g.solid(Vector3(.2,h*.98,0),Vector3(w*.6,.24,1.2),"bd7a4c",.8,Vector3(0,k*.7,0),6)
		if k%3==1:P.rock(earth(b,p+out*.1),Vector3.ZERO,Vector3(.9,.5,.7),RED[k%4],k)
		if k%2==0:
			var q=p+out*(5.+2.*sin(k*3.))
			if b.area.edge_gap(q)>3.6 and b.area.road_gap(q)>3.:b.vista("mesa",true,q,k*1.3)
		elif k%4==1:
			var q=p+out*(17.+4.*sin(k*2.))
			if b.area.edge_gap(q)>11. and b.area.road_gap(q)>9. and not Geometry2D.is_point_in_polygon(q,hole):b.vista("mesa",false,q,k*1.3))
