extends "res://old/area_campus_kit.gd"
# Set pieces of Silent Campus: the lawn with its tower, the library and the
# lecture theatre. The outer districts are in area_campus_life.gd. `b` is the
# builder in area_build.gd. Local x runs to the right and z towards the camera
# when the yaw is 0.
const Life=preload("res://old/area_campus_life.gd")
const SLATE="50555b"
const COPPER="5f7a6c"
const SEAT="6b7480"

static func furnish(b,plan):
	Pine.plant(b)
	quad(b)
	old_main(b)
	for v in plan.HALLS:
		var p=Vector2(v[0],v[1])
		var yaw=deg_to_rad(v[2])
		var half=Vector2(v[3],v[4])
		match v[6]:
			"stacks":Kit.block(b,p,yaw,half,v[5],"school",func(b2,r,q,y,h):stacks(b2,r,q,y,h),["8d7355","816849"],3.6)
			"reading":Kit.block(b,p,yaw,half,v[5],"school",func(b2,r,q,y,h):reading(b2,r,q,y,h),["7d6a55","8a775f"])
			"class":Kit.block(b,p,yaw,half,v[5],"office",func(b2,r,q,y,h):classroom(b2,r,q,y,h),["a3a79f","97a19b"])
			"canteen":Kit.block(b,p,yaw,half,v[5],"office",func(b2,r,q,y,h):Life.canteen(b2,r,q,y,h),["a79f8c","8f9a94"])
	library(b)
	theatre(b,plan)
	lecture(b)
	Life.dorms(b)
	Life.botany(b)
	Life.cars(b)
	Life.field(b,plan)
	Life.union(b)
	Life.sit_in(b)
	for v in plan.DRUMS:Pine.drum(b,Vector2(v[0],v[1]))
	for v in plan.SHUT:Life.gate(b,Vector2(v[0],v[1]))

static func edge(b):Life.edge(b)

static func chairs(g,n):
	for i in 4:
		if (i*3+n*5)%11==0:continue
		chair(g,(i-1.5)*.66,i+n*4)

static func bench(g,_n):
	for s in [-1,1]:g.box(Vector3(s*.95,.24,0),Vector3(.36,.48,.62),"8f897b")
	g.box(Vector3(0,.55,0),Vector3(2.7,.16,.74),STONE)
	g.box(Vector3(0,.95,-.3),Vector3(2.7,.62,.14),"a59d8b")

static func quad(b):
	# Rows fan out between the two diagonals, with an aisle up to the stage.
	for j in 5:
		var y=-11.4-2.05*j
		var far=absf(y)*1.5-5.4
		var n=int((far-1.5)/2.75)
		for s in [-1,1]:
			for i in n:
				var p=Vector2(s*(3.1+i*2.75),y+.02*i*i)
				if Kit.wear(p,3.7)<.07 or b.area.road_gap(p)<1.3:continue
				lay(b,"chairs %d"%((i+j*2+int(s>0))%5),func(g):chairs(g,(i+j*2+int(s>0))%5),p,PI+s*.035*i)
	# South of the middle they were knocked over on the way out.
	for k in 26:
		var p=Vector2(sin(k*2.4)*(4.+k*.62),15.5+4.*cos(k*1.7)+k*.28)
		if b.area.road_gap(p)<.6 or p.length()<11.5 or p.y>28.5 or not b.open(p,[.6,.6],0.,.2):continue
		lay(b,"stray %d"%(k%4),func(g):
			chair(g,0.,3+(k%4)*7)
			chair(g,.8,1+(k%4)*2),p,k*1.7)
	# Six stone seats around the middle give cover, with open ground between.
	for a in [4.,64.,116.,176.,244.,296.]:
		var q=Vector2.from_angle(deg_to_rad(a))*7.6
		var yaw=atan2(-q.x,-q.y)
		lay(b,"bench",func(g):bench(g,0),q,yaw,"cast")
		b.low(q,yaw,Vector2(1.35,.4))
	var g=Kit.cast(b,Vector2.ZERO)
	P.ring(g,Vector3(0,.03,0),10.2,.14,STONE,36,Vector3.UP,0.,TAU,4)
	P.ring(g,Vector3(0,.03,0),5.,.1,"7d6a58",28,Vector3.UP,0.,TAU,4)
	for k in 8:g.box(Vector3(cos(k*PI*.25)*4.2,.03,sin(k*PI*.25)*4.2),Vector3(1.5,.03,.2),"7d6a58",Vector3(0,-k*PI*.25,0))
	# The stage: boards, a lectern, the guests' chairs, two towers of speakers.
	var p=Vector2(0,-30.2)
	g=shells(b,p)
	g.box(Vector3(0,.4,0),Vector3(13.,.8,4.6),"6a5238")
	for i in 16:g.box(Vector3((i-7.5)*.81,.84,0),Vector3(.77,.08,4.7),["8f7350","85694a","9a7e59"][i%3])
	for i in 11:g.box(Vector3((i-5)*1.2,.42,2.36),Vector3(1.16,.72,.06),["39465a","33405a"][i%2])
	for k in 3:g.box(Vector3(0,.13+.26*k,3.3-.36*k),Vector3(2.2,.26,.4),"8f7350")
	g=Kit.hard(b,p)
	g.solid(Vector3(0,1.42,1.5),Vector3(.8,1.1,.5),"6b4630",.9,Vector3.ZERO,4)
	g.box(Vector3(0,2.02,1.46),Vector3(.9,.06,.6),"7d563a",Vector3(.3,0,0))
	g.rod(Vector3(0,2.,1.3),Vector3(.05,2.4,1.55),.02,Kit.DARK,1.,4)
	for s in [-1,1]:
		for i in 3:
			var old=Kit.turned(g,Vector3(s*(1.6+i*.8),.88,-.6),.1*sin(i*3.))
			chair(g,0.,5+i*2+int(s>0))
			g.frame=old
		for k in 3:
			g.box(Vector3(s*5.7,1.45+k*1.1,-1.1),Vector3(1.2,1.04,.9),"26292c",Vector3(0,s*.12,.05*k*s))
			g.solid(Vector3(s*5.7,1.45+k*1.1,-.62),Vector3(.74,.06,.74),"4a4e50",1.,Vector3(PI*.5,0,0),10)
	b.low(p,0.,Vector2(6.5,2.35))
	b.low(p+Vector2(0,2.9),0.,Vector2(1.1,.5))
	# Bunting from the stage to the trees, some of it down.
	for s in [-1,1]:
		var from=Vector2(s*6.6,-29.)
		var to=Vector2(s*17.,-26.8)
		b.wall(to,0.,Vector2(.14,.14))
		Kit.hard(b,to).rod(Vector3.ZERO,Vector3(0,4.6,0),.08,"6c7274",.7,6)
		for k in 11:
			var u=(k+.5)/11.
			var q=from.lerp(to,u)
			g=Kit.hard(b,q)
			g.box(Vector3(0,4.4-1.3*sin(u*PI),0),Vector3(1.02,.03,.03),"d0cbbb",Vector3(0,0,cos(u*PI)*.4*-s))
			if k%5!=3:g.solid(Vector3(0,4.1-1.3*sin(u*PI),0),Vector3(.5,.5,.03),["39465a","c39a37","d0cbbb"][k%3],0.,Vector3(PI,0,0),4)
	# Two brick piers and an iron arch carry the name of the place.
	p=Vector2(0,39.6)
	g=shells(b,p)
	for s in [-1,1]:
		g.box(Vector3(s*3.4,1.5,0),Vector3(1.2,3.,1.2),BRICK)
		b.wall(p+Vector2(s*3.4,0),0.,Vector2(.66,.66))
	g=Kit.cast(b,p)
	for s in [-1,1]:
		g.box(Vector3(s*3.4,.2,0),Vector3(1.4,.4,1.4),STONE)
		g.box(Vector3(s*3.4,3.1,0),Vector3(1.5,.24,1.5),STONE)
		g.solid(Vector3(s*3.4,3.6,0),Vector3(.8,.8,.8),STONE,.3,Vector3.ZERO,8)
	g=Kit.hard(b,p)
	for r in [0.,.5]:
		var last=null
		for k in 9:
			var q=Vector3(-3.+k*.75,3.3+r+.9*sin(k*PI/8.),0)
			if last!=null:g.rod(last,q,.06,"2b3234",1.,5)
			last=q
	for k in 8:g.rod(Vector3(-2.6+k*.75,3.3+.9*sin((k+.5)*PI/8.),0),Vector3(-2.6+k*.75,3.8+.9*sin((k+.5)*PI/8.),0),.035,"2b3234",1.,4)
	plate(b,Vector3(0,4.55,39.68),"HOLLOWAY COLLEGE","d8d2bd",.0085)
	Kit.brick(b,[[-39,40.4],[-3.4,40.4]],[[7,5],[25,4]])
	Kit.brick(b,[[4.2,40.4],[42,40.4]],[[12,4],[31,5]])
	Kit.zebra(b,Vector2(0,47.4),0.,5.6,7.4)
	Kit.manhole(b,Vector2(9,-36))

# ---- the clock tower and the old hall --------------------------------------
# The hall behind is as deep as the tower's shadow for the camera, so the tower
# hides no ground one can stand on. Nobody can go in.
static func old_main(b):
	var p=Vector2(0,-51)
	var hx=16.
	var hz=9.4
	var look=Kit.LOOKS.school
	var g=Kit.cast(b,p)
	g.box(Vector3(0,.35,0),Vector3(hx*2.+.7,.7,hz*2.+.7),STONE)
	g.box(Vector3(0,3.4,0),Vector3(hx*2.-.2,6.4,hz*2.-.2),BRICK)
	for f in 2:
		var low=.6+f*3.1
		for s in [-1,1]:
			Kit.bays(g,Vector3(s*9.4,0,hz),0.,13.,"wwbwww" if s+f else "wwwwbw",look,f*3+s+1,low,low+3.)
			Kit.bays(g,Vector3(s*hx,0,0),s*PI*.5,hz*2.-.4,"wwwwwww",look,f+s+2,low,low+3.)
		Kit.bays(g,Vector3(0,0,-hz),PI,hx*2.-.4,"wwwbwwwwwwwbww" if f else "wwwwwdwwwwwwww",look,f+4,low,low+3.)
		g.box(Vector3(0,low+3.05,0),Vector3(hx*2.+.5,.22,hz*2.+.5),STONE)
	for x in [-hx,-2.9,2.9,hx]:g.box(Vector3(x,3.4,hz),Vector3(.7,6.6,.5),"a59d8b")
	# Slate roof with dormers, and a hole burned through its west end.
	g.solid(Vector3(0,8.1,0),Vector3(hx*2.+.6,2.6,hz*2.+.6),SLATE,.72,Vector3.ZERO,4)
	g.box(Vector3(0,9.45,0),Vector3(hx*1.42,.12,hz*1.4),"5d6166")
	for s in [-1,1]:
		for k in 2:
			var x=s*(6.+k*5.2)
			g.box(Vector3(x,7.9,hz-1.2),Vector3(1.8,1.7,1.8),STONE)
			g.box(Vector3(x,7.9,hz-.28),Vector3(1.1,1.1,.06),Kit.GLASS[k])
			g.solid(Vector3(x,9.1,hz-1.2),Vector3(2.3,.8,2.2),SLATE,.1,Vector3.ZERO,4)
		g.box(Vector3(s*8.,10.2,-2.),Vector3(1.4,2.,1.),BRICK)
		g.box(Vector3(s*8.,11.25,-2.),Vector3(1.7,.2,1.3),STONE)
	for k in 7:g.solid(Vector3(-11.6+1.1*sin(k*2.4),8.+.12*k,3.6+1.*cos(k*2.4)),Vector3(2.3-.2*k,.5,1.9-.1*k),["26211f","1d1a19"][k%2],.8,Vector3(.3,k,.1),7)
	for k in 4:g.rod(Vector3(-13.4+k*1.2,8.2,5.4),Vector3(-13.+k*1.1,9.7,2.4),.09,"241f1d",1.,4)
	b.wall(p,0.,Vector2(hx+.2,hz+.2))
	# Ivy up the front.
	var e=Pine.earth(b,p+Vector2(0,hz))
	for k in 34:
		var x=[-14.6,-6.,12.8,8.2][k%4]+1.5*sin(k*2.7)
		e.solid(Vector3(x,.4+(k/4)*.72,.22),Vector3(1.5-.09*(k/4),1.,.34),["4a5a30","5a6838","3f4f2c"][k%3],.6,Vector3(.1,0,k),6)
	# Tower.
	var q=Vector2(0,-38.8)
	g=Kit.cast(b,q)
	g.box(Vector3(0,.5,0),Vector3(5.8,1.,5.8),STONE)
	g.box(Vector3(0,6.2,0),Vector3(4.8,11.4,4.8),BRICK)
	for k in 9:
		for s in [-1,1]:
			for z in [-1,1]:g.box(Vector3(s*2.3,1.4+k*1.25,z*2.3),Vector3(.7 if k%2 else .5,.8,.7 if k%2 else .5),STONE)
	for y in [4.4,8.4,11.9]:g.box(Vector3(0,y,0),Vector3(5.2,.3,5.2),STONE)
	for y in [6.2,10.1]:
		for s in [-1,1]:
			g.box(Vector3(s*.7,y,2.42),Vector3(.62,2.4,.08),"1f2628")
			g.box(Vector3(s*2.42,y,0),Vector3(.08,2.4,.8),"1f2628")
	g.box(Vector3(0,2.,2.5),Vector3(2.5,3.1,.4),STONE)
	g.box(Vector3(0,1.8,2.68),Vector3(1.8,2.6,.1),"4a3427")
	for k in 5:g.box(Vector3(0,1.+k*.42,2.76),Vector3(2.4,.16,.07),"8d6d49",Vector3(0,0,.12*sin(k*4.)))
	g.box(Vector3(0,13.7,0),Vector3(5.4,3.4,5.4),STONE)
	for s in [-1,1]:
		for z in [-1,1]:
			if s>0 and z<0:continue
			g.box(Vector3(s*2.2,17.,z*2.2),Vector3(.8,3.2,.8),STONE)
	g.box(Vector3(0,15.5,0),Vector3(5.8,.3,5.8),"a59d8b")
	# The spire leans where its fourth post broke away.
	var old=P.turn(g,Vector3(.3,18.5,-.2),Vector3(.05,0,-.08))
	g.box(Vector3.ZERO,Vector3(5.6,.36,5.6),STONE)
	g.solid(Vector3(0,2.1,0),Vector3(5.2,4.,5.2),COPPER,.04,Vector3.ZERO,4)
	for k in 4:g.box(Vector3(0,.6+k*.8,0),Vector3(4.6-k*1.02,.07,4.6-k*1.02),"6f8a7a")
	g.rod(Vector3(0,3.6,0),Vector3(0,5.4,0),.06,Kit.DARK,.5,5)
	g.box(Vector3(.1,5.1,0),Vector3(1.1,.07,.07),"b59a4a")
	g.frame=old
	g=Kit.hard(b,q)
	g.loft([[15.9,1.9,1.9,0.],[16.2,1.6,1.6,0.],[17.,1.15,1.15,0.],[17.5,.7,.7,0.]],"8a6f3c",12)
	g.rod(Vector3(-2.4,17.7,0),Vector3(2.4,17.7,0),.12,"4a3427",1.,6)
	g.solid(Vector3(0,15.75,0),Vector3(.3,.4,.3),Kit.DARK,.7,Vector3.ZERO,7)
	b.wall(q,0.,Vector2(2.9,2.9))
	# Stopped at eighteen minutes past ten.
	shine(b,q,0.,func(g2):
		for f in 3:
			var turn=[0.,PI*.5,-PI*.5][f]
			var was=Kit.turned(g2,Vector3.ZERO,turn)
			g2.solid(Vector3(0,13.7,2.74),Vector3(2.8,.08,2.8),"e4d9b2",1.,Vector3(PI*.5,0,0),22)
			g2.frame=was)
	for f in 3:
		var was=Kit.turned(g,Vector3.ZERO,[0.,PI*.5,-PI*.5][f])
		P.ring(g,Vector3(0,13.7,2.8),1.42,.09,Kit.DARK,20,Vector3.BACK,0.,TAU,4)
		for k in 12:g.box(Vector3(cos(k*PI/6.)*1.16,13.7+sin(k*PI/6.)*1.16,2.8),Vector3(.26,.07,.03),Kit.DARK,Vector3(0,0,k*PI/6.))
		g.box(Vector3(-.3,13.88,2.83),Vector3(.72,.12,.03),Kit.DARK,Vector3(0,0,2.6))
		g.box(Vector3(.32,13.4,2.83),Vector3(1.05,.08,.03),Kit.DARK,Vector3(0,0,-.72))
		g.frame=was
	# The class banner, torn down one side.
	g=Kit.cast(b,q)
	for k in 7:g.box(Vector3(.05*k,11.3-.62*k,2.56),Vector3(1.9-.16*k,.6,.05),["39465a","c39a37"][int(k==2 or k==3)],Vector3(.03*sin(k),0,.02*k))

# ---- library ---------------------------------------------------------------
static func bookcase(g,n,tint="6b4b34"):
	g.box(Vector3(0,1.05,-.2),Vector3(2.4,2.1,.05),Color(tint).darkened(.3))
	for s in [-1,1]:g.box(Vector3(s*1.2,1.05,0),Vector3(.08,2.12,.46),tint)
	for j in 5:g.box(Vector3(0,.08+j*.5,0),Vector3(2.36,.06,.46),tint)
	for j in 4:
		for i in 6:
			var v=(i*5+j*7+n*3)%11
			if v<3:continue
			var h=.3+.03*(v%4)
			g.box(Vector3((i-2.5)*.38+.02*v-.1,.11+j*.5+h*.5,.03),Vector3(.32 if v%3 else .2,h,.3),SPINES[(v+i+j)%8],Vector3(0,0,.0 if v%4 else .22))

# One and a half metres of wall made of piled books.
static func books(g,n):
	for j in 5:
		var x=-.74
		var i=0
		while x<.6:
			var w=.3+.09*((i*3+j+n)%4)
			if j<4 or (i+n)%3:g.box(Vector3(x+w*.5,.11+j*.22,.05*sin(i*3.+j+n)),Vector3(w-.02,.21,.56+.05*sin(i+j*2.)),SPINES[(i*3+j*5+n)%8],Vector3(0,.12*sin(i*5.+j*3.+n),0))
			if (i+j)%3==0:g.box(Vector3(x+w*.5,.11+j*.22,.29),Vector3(w*.8,.13,.02),"cfc7ae")
			x+=w
			i+=1
	for k in 4:g.box(Vector3(sin(k*2.+n)*.7,.04,.55+.2*cos(k*3.+n)),Vector3(.3,.07,.22),SPINES[(k*2+n)%8],Vector3(0,k*1.4+n,0))

static func book_wall(b,points,gaps):
	for v in Kit.along(points,1.5):
		if Kit.gap(v[2],v[3],gaps) or not Kit.fits(b,v[0],.7,v[1],.4):continue
		var n=int(v[2]*1.7)%4
		lay(b,"books %d"%n,func(g):books(g,n),v[0],v[1])
		b.low(v[0],v[1],Vector2(v[3]*.5,.3))

static func stacks(b,r,p,yaw,half):
	for i in 3:
		var q=off(p,yaw,(i-1)*half.x*.62,-.9)
		if not b.open(q,[.35,1.2],yaw,.5) or Kit.wear(q,3.)<.1:continue
		lay(b,"case %d"%((i+r)%3),func(g):bookcase(g,(i+r)%3),q,yaw+PI*.5)
		b.wall(q,yaw+PI*.5,Vector2(1.22,.25))
	for k in 5:
		var q=off(p,yaw,sin(k*2.4+r)*half.x*.7,1.4+.9*cos(k*3.))
		Kit.hard(b,q,k*1.3).box(Vector3(0,.09,0),Vector3(.3,.07,.22),SPINES[(k+r)%8])

static func reading(b,r,p,yaw,half):
	# Long tables with green lamps. One is still switched on.
	var q=off(p,yaw,0,-.4)
	var g=Kit.hard(b,q,yaw)
	g.box(Vector3(0,.76,0),Vector3(4.4,.09,1.1),"6b4b34")
	for s in [-1,1]:g.box(Vector3(s*1.9,.38,0),Vector3(.14,.76,.9),"553a28")
	for i in 3:
		g.rod(Vector3((i-1)*1.4,.8,0),Vector3((i-1)*1.4,1.12,0),.025,"b59a4a",1.,5)
		g.solid(Vector3((i-1)*1.4,1.2,0),Vector3(.5,.16,.26),"47705a",.7,Vector3.ZERO,8)
		g.box(Vector3((i-1)*1.4+.3,.83,.2),Vector3(.4,.03,.28),"d6cfb6",Vector3(0,i*.7,0))
	b.low(q,yaw,Vector2(2.2,.55))
	for s in [-1,1]:
		for i in 3:
			var at=off(q,yaw,(i-1)*1.4,s*.95)
			lay(b,"stool %d"%((i+r)%2),func(g2):chair(g2,0.,[0,5][(i+r)%2]),at,yaw+(PI if s>0 else 0.))

static func classroom(b,r,p,yaw,half):
	for j in 2:
		for i in 3:
			var q=off(p,yaw,(i-1)*half.x*.58,(j-.5)*2.4-.1)
			if not b.open(q,[.6,.35],yaw,.6) or Kit.wear(q,2.)<.12:continue
			lay(b,"desk %d"%((i+j)%3),func(g):desk(g,(i+j)%3),q,yaw+.2*sin(i*3.+j))
			b.low(q,yaw,Vector2(.62,.32))
	var g=Kit.cast(b,off(p,yaw,0,-half.y+.3),yaw)
	g.box(Vector3(0,1.7,0),Vector3(3.6,1.3,.07),"34473f" if r%2 else "d3d4cb")
	for k in 4:g.box(Vector3(-1.2+k*.7,1.95-.22*(k%3),.05),Vector3(.5,.04,.01),"c9c9bf" if r%2 else "46566a",Vector3(0,0,.05*sin(k*4.)))

static func library(b):
	# Barricades before every door, broken where people got out.
	book_wall(b,[[-80,-13.2],[-74,-10.6],[-66,-10.2]],[[5,2.8]])
	book_wall(b,[[-60,-10.2],[-52,-10.8],[-47,-14.4]],[[8,2.8]])
	book_wall(b,[[-77,7.4],[-68,9.8]],[[2.4,2.6]])
	book_wall(b,[[-60,9.6],[-50,7.4],[-47,12]],[[6,2.8]])
	book_wall(b,[[-46.6,-22],[-46.6,-31]],[[5,2.6]])
	# Shelves went over one after the other, from the door out onto the square.
	for k in 7:
		var q=Vector2(-57.2+k*1.28,3.2)
		if b.area.road_gap(q)<.4:continue
		var g=Kit.hard(b,q,PI*.5)
		var old=P.turn(g,Vector3(0,.06*k,0),Vector3(-1.32+.17*k,0,0))
		bookcase(g,k%3)
		g.frame=old
	b.low(Vector2(-53.2,3.2),0.,Vector2(4.8,1.15))
	# What nobody wanted to save was burned.
	var p=Vector2(-81,8)
	var g=Kit.hard(b,p)
	for k in 26:
		var a=k*2.4
		var d=.34*sqrt(float(k))
		g.box(Vector3(cos(a)*d,.14+.5*maxf(0.,1.-d/1.6)+.03*(k%4),sin(a)*d),Vector3(.5,.12,.34),["231f1e","332a26","4a3a30",SPINES[k%8]][k%4],Vector3(.3*sin(k),k,.3*cos(k)))
	b.low(p,0.,Vector2(1.3,1.2))
	light(b,"embers",p,0.)
	shine(b,p,0.,func(g2):
		for k in 7:g2.solid(Vector3(cos(k*2.4)*.6,.42,sin(k*2.4)*.5),Vector3(.24,.1,.2),"d8692c",.6,Vector3(0,k,0),5))
	Kit.pylon(b,Vector2(-45,-7.2),-.3,"LIBRARY","school",4.6)
	Kit.brick(b,[[-84.6,40],[-84.6,24],[-84.6,2]],[[8,4],[24,4]])
	Kit.brick(b,[[-83,41],[-46,41]],[[8,4],[26,5]])
	Kit.brick(b,[[-83.6,-10],[-82.6,-40],[-79.4,-66]],[[10,5],[34,5]])
	Kit.kerb(b,[[-86,26],[-46,26],[-46,37],[-86,37],[-86,26]],[[20,4],[70,4]])

# ---- the open lecture theatre ----------------------------------------------
static func row_of(g,n):
	# Four tip-up seats on a riser, seen from behind.
	g.box(Vector3(0,.09,0),Vector3(2.62,.18,1.),"6f5c46")
	g.box(Vector3(0,.95,-.42),Vector3(2.6,.06,.34),"8a6c4b")
	for i in 5:g.box(Vector3((i-2)*.64,.52,-.1),Vector3(.06,.76,.5),"33383c")
	for i in 4:
		var x=(i-1.5)*.64
		if (i*5+n*3)%9==0:continue
		g.box(Vector3(x,.92,.3),Vector3(.52,.72,.08),SEAT if (i+n)%4 else "7d4a3e",Vector3(.14,0,0))
		if (i+n)%3:g.box(Vector3(x,.56,.02),Vector3(.52,.1,.5),Color(SEAT).darkened(.15))
		else:g.box(Vector3(x,.74,.2),Vector3(.52,.5,.09),Color(SEAT).darkened(.15),Vector3(.1,0,0))

# Somebody who stayed in the seat. Looks along -z, towards the screen.
static func sitter(g,n):
	var coat=["4b5a66","6e4a3c","5d6348","6a5a6a"][n%4]
	g.solid(Vector3(0,.98,.08),Vector3(.46,.66,.3),coat,.82,Vector3(.1+.18*(n%3),0,.12*sin(n*3.)),8)
	g.solid(Vector3(.05*sin(n*2.),1.4,-.02-.07*(n%3)),Vector3(.24,.28,.26),"9aa28f",.86,Vector3(.5,.3*sin(n),0),8)
	g.solid(Vector3(.05*sin(n*2.),1.5,.03),Vector3(.26,.16,.27),["3a2f28","7a6648","26262a"][n%3],.7,Vector3(.3,0,0),7)
	for s in [-1,1]:
		g.rod(Vector3(s*.12,.7,.02),Vector3(s*.13,.68,-.42),.08,"33373d",.9,6)
		g.rod(Vector3(s*.13,.68,-.42),Vector3(s*.13,.22,-.46),.065,"33373d",.8,6)
		g.rod(Vector3(s*.26,1.2,.06),Vector3(s*.3,.76,-.12),.055,coat,.8,6)

static func theatre(b,plan):
	var box=plan.PIT
	# Rim, and retaining walls where the floor is deep.
	for e in [[box.position,Vector2(box.end.x,box.position.y),Vector2(0,1)],[box.position,Vector2(box.position.x,box.end.y),Vector2(1,0)],[Vector2(box.end.x,box.position.y),box.end,Vector2(-1,0)],[Vector2(box.position.x,box.end.y),box.end,Vector2(0,-1)]]:
		var yaw=atan2(e[2].x,e[2].y)
		for v in Kit.along([e[0],e[1]],1.7):
			var q=v[0]
			if e[2].x<0. and absf(q.y+43.)<2.2:continue
			var deep=-b.area.height(q+e[2]*1.1)
			var g=Kit.cast(b,q,yaw)
			g.box(Vector3(0,.05,0),Vector3(v[3],.16,.6),STONE if int(v[2])%4 else "9b9483")
			if deep>.12:g.box(Vector3(0,-deep*.5,.28),Vector3(v[3],deep+.12,.18),"8f8878")
			if deep>.4:b.low(q+e[2]*.2,yaw,Vector2(v[3]*.5,.2))
	# Tiers. Three blocks of seats with two aisles.
	for j in 4:
		var y=-27.4-2.75*j
		for v in [[57.2,2],[67.6,4],[80.6,2]]:
			for i in v[1]:
				var p=Vector2(v[0]+i*2.64+(.0 if v[1]==4 else .6),y+[.5,0.,.5][int(v[0]>60.)+int(v[0]>70.)])
				var n=(i*3+j*2+int(v[0]))%5
				if Kit.wear(p,5.1)<.06:continue
				lay(b,"row %d"%n,func(g):row_of(g,n),p,0.)
				if (i*5+j*3+int(v[0]))%4==1:
					var at=p+Vector2([-.96,-.32,.32,.96][(i+j)%4],.02)
					lay(b,"sitter %d"%((i+j*3)%6),func(g):sitter(g,(i+j*3)%6),at,0.)
		for v in [[59.16,2.64],[71.56,5.28],[82.52,2.64]]:b.low(Vector2(v[0],y+(.5 if v[1]<3. else 0.)),0.,Vector2(v[1],.36))
	# The desk in the pit, a skeleton of a lecture on it.
	var p=Vector2(66,-43.4)
	var y0=b.area.height(p)
	var g=Kit.hard(b,p,0.,y0)
	g.box(Vector3(0,.48,0),Vector3(3.6,.96,.9),"6b4b34")
	g.box(Vector3(0,1.,0),Vector3(3.8,.08,1.1),"85684a")
	for k in 4:g.box(Vector3(-1.2+k*.7,1.08,.1*sin(k*2.)),Vector3(.3,.08,.24),SPINES[k*2],Vector3(0,k,0))
	b.low(p,0.,Vector2(1.85,.5))
	# North wall with the screen. The projector never stopped.
	var w=Vector2(71,-47.)
	g=Kit.cast(b,w)
	for i in 8:
		var x=(i-3.5)*4.2
		var h=[2.,3.4,5.9,5.9,5.9,5.9,3.8,2.6][i]
		g.box(Vector3(x,h*.5,0),Vector3(4.16,h,.5),["8a5a48","7d5142"][i%2])
		g.box(Vector3(x,h+.06,0),Vector3(4.2,.16,.7),STONE)
		if h<5.:
			for k in 3:g.box(Vector3(x-1.4+k*1.3,h+.24,0),Vector3(.8,.4,.44),"7d5142",Vector3(0,.2*k,.1*sin(k*2.+i)))
	b.wall(w,0.,Vector2(16.8,.3))
	g.box(Vector3(0,3.4,.32),Vector3(12.6,4.7,.12),"2b2e31")
	shine(b,w,0.,func(g2):
		g2.box(Vector3(0,3.4,.4),Vector3(12.1,4.2,.04),"aebdc4")
		g2.box(Vector3(0,5.,.43),Vector3(12.1,1.,.02),"5b7688")
		for k in 3:g2.box(Vector3(-3.4,3.9-k*.7,.43),Vector3(3.6-.6*k,.22,.02),"6d8190")
		for k in 5:g2.box(Vector3(1.4+k*.95,2.1+.28*k*k*.5,.43),Vector3(.6,.5+.56*k*k*.5,.02),"a8473a"))
	plate(b,Vector3(w.x,5.02,w.y+.5),"LECTURE 9:  WHAT WE KNOW SO FAR","dfe6e6",.011)
	g=Kit.hard(b,Vector2(71,-25.6),0.,b.area.height(Vector2(71,-25.6)))
	g.box(Vector3(0,.55,0),Vector3(.7,1.1,.7),"33383c")
	g.box(Vector3(0,1.24,0),Vector3(.7,.26,.8),"8b9092")
	g.rod(Vector3(.1,1.26,-.4),Vector3(.1,1.27,-.52),.1,"dfe6e6",1.,10)
	b.low(Vector2(71,-25.6),0.,Vector2(.4,.4))
	light(b,"flood",Vector2(71,-41.6),0.)
	# Steel of the lost roof: two bents stand clear of the seats, one has folded.
	for v in [[52.6,-24],[52.6,-36],[89.6,-24],[89.6,-36]]:
		g=Kit.cast(b,Vector2(v[0],v[1]))
		var s=1. if v[0]<70. else -1.
		g.box(Vector3(0,2.6,0),Vector3(.5,5.2,.5),"97968f")
		b.wall(Vector2(v[0],v[1]),0.,Vector2(.3,.3))
		P.truss(Kit.hard(b,Vector2(v[0],v[1])),Vector3(0,5.,0),Vector3(s*(7. if v[1]<-30. else 3.6),5.7 if v[1]<-30. else 3.8,0),.6,5,"7f8d90",.05)
	Kit.ramp(b,Vector2(90.6,-43),PI*.5,2.6,1.7,.3)

static func lecture(b):
	Kit.brick(b,[[43.6,-46],[43.6,-62],[43.4,-74]],[[10,5]])
	Kit.brick(b,[[103,-14],[103.4,8],[103.2,40]],[[14,6],[40,5]])
	Kit.brick(b,[[46,43.4],[60,44],[100,44.6]],[[8,5],[30,5],[48,4]])
	for v in [[62,-10.4,2.,1],[86,-10.4,2.,1],[92.4,7,1.6,1]]:Kit.island(b,Vector2(v[0],v[1]),0. if v[2]>1.8 else PI*.5,Vector2(v[2],1.),v[3])
	Kit.kerb(b,[[46,-1],[56,-1],[56,24],[46,24],[46,-1]],[[14,4],[40,4]])
	Kit.words(b,Vector2(71,-18.4),0.,"HALL A",Kit.PAINT,1.4)
	Kit.tactile(b,Vector2(64,-22.4),Vector2(78,-22.4))
	Kit.drain(b,Vector2(56,-20.9),Vector2(86,-20.9))
	Kit.pylon(b,Vector2(46,-9.4),.2,"SCIENCES","lab",4.6)
	Kit.parking(b,Vector2(82,36),0.,3,.6,2.9,5.)
	Kit.arrow(b,Vector2(92,41),PI*.5)
