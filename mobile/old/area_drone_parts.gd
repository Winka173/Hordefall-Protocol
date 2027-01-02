extends RefCounted
# Set pieces of the Drone Factory. `b` is the builder in area_build.gd. Local x
# runs right and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Parts=preload("res://old/area_parts.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const M=preload("res://old/area_modern.gd")
const Own=preload("res://old/area_depot_kit.gd")
# One can stand in these, so furniture may.
const ROOMY=["line","press","cage","tunnel","tip","plinth"]
# Half the ground each piece needs, for the checks of the plan.
const FOOT={"line":Vector2(30.,11.),"press":Vector2(17.,8.5),"cage":Vector2(20.,13.),"tunnel":Vector2(24.,14.),"tip":Vector2(14.,14.),"rack":Vector2(4.4,1.2),"catapult":Vector2(8.,1.6),"plinth":Vector2(4.,4.),"grab":Vector2(2.2,2.2),"stack":Vector2(2.,2.),"sentry":Vector2(.9,.9),"gantry":Vector2(3.,8.6),"barrack":Vector2(8.,3.4),"post":Vector2(1.7,1.7),"tower":Vector2(8.,5.),"shelter":Vector2(3.,1.2)}
const HULL=["8f958f","a3a79d","7d857f"]
const DARK="2f3436"
const STEEL="7d8480"
const ORANGE="c0702f"
const AMBER="c39a3a"
const BLUE="4d7486"
const RED="a5432f"
const LOOK=["8d9596","7e8788","4a5456","84847c",AMBER]

# ---- machines that fly -----------------------------------------------------
static func rotor(g,p,r,broken=0):
	g.rod(p,p+Vector3(0,.16,0),.09,DARK,1.,7)
	for k in 3:
		if k<broken:continue
		g.box(p+Vector3(cos(k*2.1)*r*.5,.18,sin(k*2.1)*r*.5),Vector3(r,.02,.09),"3c4244",Vector3(.12,-k*2.1,0))

# Six arms, a camera ball, struts. About 1.7 across.
static func quad(g,n):
	var tint=[HULL[0],"5d6b56",ORANGE][n%3]
	g.solid(Vector3(0,.42,0),Vector3(.62,.2,.5),tint,.75,Vector3.ZERO,8)
	g.box(Vector3(0,.55,-.04),Vector3(.3,.1,.36),DARK)
	g.solid(Vector3(0,.26,.2),Vector3(.2,.2,.2),"54757a",.8,Vector3.ZERO,8)
	for k in 6:
		var a=k*TAU/6.+.3
		var q=Vector3(cos(a)*.72,.46,sin(a)*.72)
		g.rod(Vector3(0,.44,0),q,.035,DARK,1.,5)
		rotor(g,q,.3,3 if (k+n)%5==4 else 0)
	for s in [-1,1]:
		g.rod(Vector3(s*.3,.03,-.4),Vector3(s*.3,.03,.4),.025,STEEL,1.,4)
		for z in [-.2,.2]:g.rod(Vector3(s*.16,.36,z),Vector3(s*.3,.03,z),.022,STEEL,1.,4)

# Four ducted rotors on a frame, a crate hung below. 3.6 across.
static func cargo(g,n):
	g.solid(Vector3(0,1.1,0),Vector3(1.6,.5,2.6),HULL[n%3],.8,Vector3.ZERO,8)
	g.box(Vector3(0,1.38,-.2),Vector3(.7,.1,1.4),ORANGE)
	for x in [-1,1]:
		for z in [-1,1]:
			var q=Vector3(x*1.6,1.25,z*1.35)
			g.rod(Vector3(x*.5,1.15,z*.7),q,.09,DARK,1.,6)
			P.ring(g,q,.86,.06,AMBER if z>0 else "5f6664",14)
			rotor(g,q,.78,1 if (n+x)%2==0 else 0)
	for s in [-1,1]:
		g.rod(Vector3(s*.7,.05,-1.1),Vector3(s*.7,.05,1.1),.05,STEEL,1.,5)
		for z in [-.7,.7]:g.rod(Vector3(s*.5,1.,z),Vector3(s*.7,.05,z),.04,STEEL,1.,5)
	if n%2:g.box(Vector3(0,.5,0),Vector3(1.1,.8,1.3),"77654a")

# A long-winged scout, nose along -z here so that it points away at yaw 0.
static func scout(g,n,stage=4):
	var c=HULL[n%3]
	var y=.95
	if stage>0:
		g.rod(Vector3(0,y,-1.9),Vector3(0,y,1.1),.34,c,.8,10)
		g.rod(Vector3(0,y,-1.9),Vector3(0,y-.04,-2.6),.34,c if stage>2 else DARK,.35,10)
		g.solid(Vector3(0,y-.3,-2.),Vector3(.34,.34,.34),"33474a",.8,Vector3.ZERO,8)
	else:
		for k in 5:P.ring(g,Vector3(0,y,-1.7+k*.7),.32,.03,AMBER,9,Vector3.BACK)
		for a in [0.,1.6,3.1,4.7]:g.rod(Vector3(cos(a)*.32,y+sin(a)*.32,-1.9),Vector3(cos(a)*.3,y+sin(a)*.3,1.1),.025,STEEL,1.,4)
	if stage>1:
		for s in [-1,1]:
			if stage==2 and s>0:
				for k in 5:g.box(Vector3(.5+k*.5,y+.12,-.3),Vector3(.04,.08,.7),AMBER)
				g.rod(Vector3(.2,y+.12,-.3),Vector3(2.8,y+.16,-.3),.03,STEEL,1.,4)
				continue
			g.solid(Vector3(s*1.75,y+.14,-.3),Vector3(3.2,.09,.85),Color(c).lightened(.05),.85,Vector3(0,s*-.05,s*.04),4)
			g.box(Vector3(s*2.9,y+.21,-.24),Vector3(.5,.02,.6),RED)
	if stage>2:
		for s in [-1,1]:g.solid(Vector3(s*.42,y+.42,1.2),Vector3(.9,.07,.55),c,.7,Vector3(0,0,s*.7),4)
	if stage>3:
		g.rod(Vector3(0,y,1.1),Vector3(0,y,1.35),.2,DARK,.7,8)
		for k in 3:g.box(Vector3(cos(k*2.1)*.36,y+sin(k*2.1)*.36,1.36),Vector3(.72,.1,.03),"3c4244",Vector3(0,0,k*2.1))
		for v in [[0,-1.5],[-.6,.2],[.6,.2]]:
			g.rod(Vector3(v[0]*.4,y-.2,v[1]),Vector3(v[0],.16,v[1]),.035,STEEL,1.,5)
			g.solid(Vector3(v[0],.14,v[1]),Vector3(.26,.1,.26),DARK,1.,Vector3(0,0,PI*.5),9)

const SIZE={"quad":Vector2(.85,.85),"cargo":Vector2(2.1,1.9),"scout":Vector2(1.6,1.9)}
static func fly(b,kind,p,yaw,margin=.1):
	var s=SIZE[kind]
	if b.area.road_gap(p)<s.y*.6 or not b.open(p,[s.x,s.y],yaw,margin):
		b.missed.append([kind,p.round()])
		return false
	var n=int(absf(p.x*1.7+p.y))%4
	Own.lay(b,"%s %d"%[kind,n],func(g):
		if kind=="quad":quad(g,n)
		elif kind=="cargo":cargo(g,n)
		else:scout(g,n),p,yaw)
	if kind=="quad":return true
	b.low(p,yaw,Vector2(.9,1.4) if kind=="cargo" else Vector2(.5,1.9))
	return true

# Down hard: a scout on its nose with one wing off, or a quad on its back.
static func crashed(b,p,yaw,big=true):
	if not b.open(p,[1.2,1.2],yaw,.05):return
	var g=Own.at(b,p,yaw)
	Own.earth(b,p,yaw).solid(Vector3(0,.012,0),Vector3(4.4,.014,3.4),"3a342e",.8,Vector3(0,yaw,0),10)
	var old=P.turn(g,Vector3(0,-.25 if big else .5,.3),Vector3(.36,0,.2) if big else Vector3(2.9,0,.2))
	if big:scout(g,int(absf(p.x)),2)
	else:cargo(g,int(absf(p.x)))
	g.frame=old
	b.low(p,yaw,Vector2(.6,1.7))

# ---- the line ----------------------------------------------------------------
# A six-axis arm over a belt. `reach` turns it, `down` lets it hang.
static func arm(g,n):
	var a=Vector3(0,1.05,0)
	var up=Vector3(0,2.6+.3*(n%2),-.5)
	var c=Vector3(0,2.4+.35*((n+1)%3),-2.)
	var d=Vector3(.1,1.75,-2.5)
	g.solid(Vector3(0,.16,0),Vector3(1.7,.32,1.7),DARK,.95,Vector3.ZERO,12)
	g.solid(Vector3(0,.6,0),Vector3(1.1,.7,1.1),ORANGE,.84,Vector3.ZERO,12)
	g.rod(a-Vector3(.5,0,0),a+Vector3(.5,0,0),.32,DARK,1.,12)
	for s in [-1,1]:g.rod(a+Vector3(s*.28,0,0),up+Vector3(s*.24,0,0),.16,ORANGE,.8,8)
	g.rod(up-Vector3(.42,0,0),up+Vector3(.42,0,0),.26,DARK,1.,12)
	g.solid(up+Vector3(0,.1,.3),Vector3(.5,.46,.7),ORANGE,.85)
	g.rod(up,c,.2,ORANGE,.7,8)
	g.solid(c,Vector3(.38,.38,.38),DARK,.9)
	g.rod(c,d,.13,ORANGE,.9,8)
	for s in [-1,1]:P.tube(g,[d,d+Vector3(s*.2,-.16,0),d+Vector3(s*.14,-.4,0)],.045,P.CHROME,5)
	P.tube(g,[a+Vector3(.4,.3,.2),up+Vector3(.4,.35,.1),c+Vector3(.1,.3,0)],.045,P.RUBBER,5)
	P.hazard(g,Vector3(0,.2,.87),1.5,.2,6)

static func belt(g,n):
	g.box(Vector3(0,.5,0),Vector3(5.6,.16,1.5),DARK)
	for i in 14:g.rod(Vector3(-2.65+i*.41,.6,-.66),Vector3(-2.65+i*.41,.6,.66),.07,STEEL,1.,6)
	for s in [-1,1]:
		g.box(Vector3(0,.62,s*.78),Vector3(5.7,.2,.1),AMBER if s>0 else "5f6664")
		for x in [-2.4,0.,2.4]:g.box(Vector3(x,.22,s*.66),Vector3(.14,.44,.14),"5f6664")
	if n%2:g.box(Vector3(2.,.9,.9),Vector3(.5,.6,.2),AMBER)

static func line(b,p,yaw):
	var half=Vector2(30.,11.)
	Own.steel_hall(b,p,yaw,half,LOOK,func(_b,_p,_y,_h):
		for s in [-1,1]:
			for i in 9:
				if i in ([2,6] if s<0 else [1,4,7]):continue
				var x=(i-4)*6.2
				var q=Own.off(p,yaw,x,s*4.6)
				var n=(i+int(s>0))%2
				Own.lay(b,"belt %d"%n,func(g):belt(g,n),q,yaw)
				b.low(q,yaw,Vector2(2.85,.85))
				# The further along, the more there is of the machine.
				var stage=clampi(i/2 if s<0 else 4-i/2,0,4)
				var tilt=int(Own.hash_(i,s)*4.)
				if Own.hash_(i,s+2.)>.16:Own.lay(b,"stage %d %d"%[stage,tilt%3],func(g):scout(g,tilt%3,stage),q,yaw+PI*.5+(.0 if tilt else .3),"hard",-.05)
				if i%2==0 or s>0:
					var r=Own.off(p,yaw,x+2.2*(1 if i%2 else -1),s*2.3)
					Own.lay(b,"arm %d"%(i%3),func(g):arm(g,i%3),r,yaw+(PI if s>0 else 0.)+.3*sin(i*2.))
					b.wall(r,yaw,Vector2(.75,.75))
		# Stands along both walls: parts in boxes, tool walls.
		for i in 12:
			var q=Own.off(p,yaw,(i-5.5)*4.8,-9.7)
			if b.open(q,[1.5,.6],yaw,.1):
				Own.lay(b,"shelf %d"%(i%3),func(g):shelf(g,i%3),q,yaw)
				b.low(q,yaw,Vector2(1.5,.5))
		,6.4,[.12,.37,.63,.88])
	M.words(b,Own.off(p,yaw,0,half.y+1.9),yaw,"LINE 1",AMBER,1.7)
	for x in [-20.,-7.,8.,21.]:Own.light(b,"glow",Own.off(p,yaw,x,.4),yaw,["dbe8ff" if x<20. else "ff8a4a",3.2,5.6])

static func shelf(g,n):
	for x in [-1.45,1.45]:
		for z in [-.4,.4]:g.box(Vector3(x,1.2,z),Vector3(.08,2.4,.08),BLUE)
	for y in [.5,1.2,1.9]:
		g.box(Vector3(0,y,0),Vector3(2.9,.06,.86),"8b9092")
		for k in 4:
			var h=Own.hash_(k+n,y*3.)
			if h<.2:continue
			g.box(Vector3(-1.05+k*.7,y+.2,.04),Vector3(.56,.32,.6),[ORANGE,"5b6f74","77654a","8f958f"][int(h*4.)],Vector3(0,.1*sin(k*2.),0))

# Three presses as tall as a house, sheet steel waiting in front.
static func press(b,p,yaw):
	var half=Vector2(17.,8.5)
	Own.steel_hall(b,p,yaw,half,["8b7f6c","7b715f","4d4a42","7b776d",AMBER],func(_b,_p,_y,_h):
		for i in 3:
			var q=Own.off(p,yaw,(i-1)*9.8,-3.)
			Own.lay(b,"press %d"%i,func(g):stamp(g,i),q,yaw)
			b.wall(q,yaw,Vector2(2.5,1.5))
		for i in 6:
			var q=Own.off(p,yaw,(i-2.5)*5.2,5.4)
			if absf((i-2.5)*5.2/17.)<.12 or not b.open(q,[1.4,.8],yaw,.1):continue
			Own.lay(b,"coil %d"%(i%2),func(g):coil(g,i%2),q,yaw+.05*sin(i*3.))
			b.low(q,yaw,Vector2(1.3,.8))
		,5.8,[.2,.5,.8])
	M.words(b,Own.off(p,yaw,-11.,10.2),yaw,"PRESS SHOP",AMBER,1.4)
	Own.light(b,"glow",Own.off(p,yaw,-9.,1.),yaw,["ffd493",2.8,5.2])
	Own.light(b,"glow",Own.off(p,yaw,6.,1.),yaw,["ff9a5a",2.2,5.])

static func stamp(g,n):
	g.box(Vector3(0,.4,0),Vector3(4.8,.8,2.8),"5a625f")
	for s in [-1,1]:
		g.box(Vector3(s*1.9,2.4,0),Vector3(.9,3.6,2.2),["5c7672","6b7a5c","8a6b3f"][n])
		g.rod(Vector3(s*1.2,1.,0),Vector3(s*1.2,4.,0),.13,P.CHROME,1.,8)
		P.hazard(g,Vector3(s*1.9,1.2,1.12),.8,.5,4)
	g.box(Vector3(0,4.5,0),Vector3(5.,1.1,2.6),["5c7672","6b7a5c","8a6b3f"][n])
	g.solid(Vector3(0,5.3,0),Vector3(1.5,.6,1.5),DARK,.9,Vector3.ZERO,12)
	var y=[2.6,1.5,3.1][n]
	g.box(Vector3(0,y,0),Vector3(2.9,.7,2.),DARK)
	g.rod(Vector3(0,y+.3,0),Vector3(0,4.,0),.3,P.CHROME,1.,10)
	g.box(Vector3(0,.95,0),Vector3(2.7,.3,1.9),STEEL)
	g.solid(Vector3(0,1.14,.1),Vector3(2.4,.08,1.2),"b4b7b0",.85,Vector3.ZERO,6)
	P.tube(g,[Vector3(1.9,4.9,-.9),Vector3(2.6,4.4,-.9),Vector3(2.6,1.,-.9)],.09,RED,6)
	g.box(Vector3(2.5,1.6,.9),Vector3(.5,.9,.3),AMBER)

static func coil(g,n):
	for k in 2:
		var x=(k-.5)*1.3
		g.rod(Vector3(x-.5,.72,0),Vector3(x+.5,.72,0),.7-.1*((k+n)%2),"9aa09c",1.,16)
		g.rod(Vector3(x-.52,.72,0),Vector3(x+.52,.72,0),.28,DARK,1.,10)
		g.box(Vector3(x,.7,0),Vector3(.12,1.44-.2*((k+n)%2),.9),AMBER)
	for z in [-.5,.5]:g.box(Vector3(0,.08,z),Vector3(2.8,.16,.2),"6d5940")

# ---- flight tests --------------------------------------------------------------
# Netted hall of the open air: posts, sagging net on the far sides, hoops to fly
# through, a wall of a house to fly into. Cars and drones broke gaps into it.
static func cage(b,p,yaw):
	var half=Vector2(20.,13.)
	var ring=[Vector2(-half.x,half.y),Vector2(-half.x,-half.y),Vector2(half.x,-half.y),half,Vector2(-half.x,half.y)].map(func(v):return Own.off(p,yaw,v.x,v.y))
	var tall=6.4
	for v in M.along(ring,4.4):
		if M.gap(v[2],1.,[[12,5],[38,5],[58,4],[80,5],[104,6],[118,5]]) or b.area.road_gap(v[0])<.5:continue
		var g=Own.at(b,v[0],v[1])
		var w=v[3]*.5
		var back=v[2]<92.
		var h=tall if back else tall*.55
		g.rod(Vector3(-w,0,0),Vector3(-w,tall,0),.09,STEEL,.8,6)
		g.box(Vector3(-w,.2,0),Vector3(.6,.4,.6),Own.CONC[0])
		if back:g.rod(Vector3(-w,tall,0),Vector3(w,tall,0),.03,"4b4f4c",1.,4)
		if Own.hash_(v[2],p.x)<.12:
			b.low(v[0],v[1],Vector2(w,.15))
			continue
		for k in 6:
			var x=-w+(k+.5)*w/3.
			g.rod(Vector3(x,.1,0),Vector3(x,h-.3*absf(sin(k*1.1)),0),.012,"56605e",1.,3)
		for k in 7:
			var y=.4+k*h/7.
			if y>h:break
			g.rod(Vector3(-w,y,0),Vector3(w,y-.1*sin(k*2.+v[2]),0),.012,"56605e",1.,3)
		b.low(v[0],v[1],Vector2(w,.15))
	for k in 5:
		var a=Own.off(p,yaw,-half.x+(k+.5)*half.x*.4,-half.y)
		var g=Own.at(b,a,yaw)
		g.rod(Vector3(0,tall,0),Vector3(0,tall-1.1,half.y*.8),.02,"4b4f4c",1.,3)
	# Hoops and gates of the course, in the colours of its order.
	for v in [[-12.,-6.,.3,AMBER],[-3.,-8.,-.4,RED],[8.,-7.,.5,BLUE],[13.,2.,1.4,AMBER],[-8.,5.,-.9,BLUE]]:
		var q=Own.off(p,yaw,v[0],v[1])
		if not b.open(q,[1.6,.4],yaw+v[2],.0):continue
		var g=Own.at(b,q,yaw+v[2])
		g.box(Vector3(0,.1,0),Vector3(1.4,.2,.9),DARK)
		g.rod(Vector3(0,.1,0),Vector3(0,1.4,0),.08,STEEL,1.,6)
		for k in 14:
			var a=k*TAU/14.
			var c=(k+1)*TAU/14.
			g.rod(Vector3(cos(a)*1.5,2.9+sin(a)*1.5,0),Vector3(cos(c)*1.5,2.9+sin(c)*1.5,0),.13,v[3] if k%2 else "d3cfc1",1.,6)
		b.low(q,yaw+v[2],Vector2(.7,.45))
	# Soft pylons for turns.
	for v in [[-15.,2.],[2.,-1.],[15.,-9.],[5.,8.]]:
		var q=Own.off(p,yaw,v[0],v[1])
		if not b.open(q,[.7,.7],0.,.1):continue
		var g=Own.at(b,q,yaw)
		for k in 5:g.solid(Vector3(0,.4+k*.75,0),Vector3(1.2-.18*k,.75,1.2-.18*k),RED if k%2 else "d3cfc1",.84,Vector3.ZERO,10)
		b.wall(q,yaw,Vector2(.5,.5))
	# A house front of boards: two rooms to search for a dummy.
	var c=Own.off(p,yaw,-1.,3.4)
	for v in [[-3.,0.,3.,.2,2.8],[3.4,-1.6,.2,1.7,2.4],[0.4,-1.7,.2,1.5,2.]]:
		var q=Own.off(c,yaw,v[0],v[1])
		var g=Own.shed(b,q,yaw)
		g.box(Vector3(0,v[4]*.5,0),Vector3(v[2]*2.,v[4],v[3]*2.),"9b8a68")
		for k in int(v[2]*2.):g.box(Vector3(k+.5-v[2],v[4]*.5,v[3]+.02),Vector3(.06,v[4],.04),"7a6447")
		b.wall(q,yaw,Vector2(v[2],v[3]))
	M.words(b,Own.off(p,yaw,0,half.y+1.6),yaw,"NET CLOSED WHEN LIT",AMBER,1.)
	Own.light(b,"flood",Own.off(p,yaw,-18.,-11.),yaw+.7)
	Own.light(b,"flood",Own.off(p,yaw,18.,-11.),yaw-.7)

# The wind tunnel is a ring of steel duct with the lid off: one runs round in it.
static func tunnel(b,p,yaw):
	var x=19.
	var z=9.4
	var r=5.
	var line_=[]
	for v in [[-1,1,PI*.5],[-1,-1,PI],[1,-1,PI*1.5],[1,1,0.]]:
		for k in 4:
			var a=v[2]+k*PI/6.
			line_.append(Own.off(p,yaw,v[0]*(x-r)+cos(a)*r,v[1]*(z-r)+sin(a)*r))
	line_.append(line_[0])
	var doors=[[14,4.2],[33,4.6],[52,4.2],[71,4.6],[88,4.4]]
	var list=M.along(line_,2.2)
	for i in list.size():
		var v=list[i]
		var q=v[0]
		var w=v[3]*.5+.12
		var wide=2.7
		var g=Own.cast(b,q,v[1])
		var m=Own.shed(b,q,v[1])
		g.box(Vector3(0,.012,0),Vector3(w*2.,.05,wide*2.),Color("77807d").darkened(.05*(i%3)))
		for s in [-1,1]:
			var out=Vector2(0,s).rotated(-v[1])
			var inner=out.dot(p-q)>0.
			var cut=M.gap(v[2]+(4. if inner else 0.),1.6,doors)
			if cut:continue
			var h=1. if out.y>.35 else 2.5
			var tint=Color(HULL[i%3]).darkened(.04*((i+s)%2))
			m.box(Vector3(0,h*.5,s*wide),Vector3(w*2.,h,.14),tint)
			m.box(Vector3(0,h+.02,s*wide),Vector3(w*2.,.12,.3),"5f6664")
			if h>2.:
				for k in 2:m.box(Vector3(0,h+.3+.45*k,s*(wide-.3-.62*k)),Vector3(w*2.,.07,.86),tint.lightened(.05),Vector3(s*(.9-.35*k),0,0))
				m.rod(Vector3(w,0,s*(wide+.1)),Vector3(w,h,s*(wide+.1)),.1,"4a5456",1.,5)
			b.wall(Own.off(q,v[1],0,s*wide),v[1],Vector2(w,.16)) if h>2. else b.low(Own.off(q,v[1],0,s*wide),v[1],Vector2(w,.16))
		if i%3==0:P.hazard(Own.at(b,q,v[1]),Vector3(0,.05,0),w*2.,.5,4,AMBER,"4a5456",Vector3(-PI*.5,0,0))
	# The fan that drove it: hub on a foot, half its blades, a ring around.
	var f=Own.off(p,yaw,0,-z)
	var g=Own.at(b,f,yaw+PI*.5)
	g.box(Vector3(0,.7,0),Vector3(.7,1.4,.9),DARK)
	g.rod(Vector3(0,2.2,-.7),Vector3(0,2.2,.7),.62,BLUE,.9,14)
	P.ring(g,Vector3(0,2.2,0),2.5,.2,AMBER,18,Vector3.BACK)
	for k in 9:
		if k in [3,4,7]:continue
		var a=k*TAU/9.
		g.box(Vector3(cos(a)*1.45,2.2+sin(a)*1.45,0),Vector3(1.7,.5,.07),"a3a79d",Vector3(.5,0,a))
	b.wall(f,yaw,Vector2(.6,.5))
	# Test bay: a scout on its sting, smoke wands before it, a room to watch from.
	var t=Own.off(p,yaw,4.,z)
	Own.at(b,t,yaw).rod(Vector3.ZERO,Vector3(0,.7,0),.1,DARK,1.,8)
	Own.lay(b,"scout 1",func(k):scout(k,1),t,yaw-PI*.5,"hard",.2)
	b.low(t,yaw,Vector2(1.5,.5))
	for k in 4:Own.at(b,Own.off(p,yaw,7.6,z-1.2+k*.8),yaw).rod(Vector3.ZERO,Vector3(0,1.6,0),.03,P.CHROME,1.,4)
	M.words(b,Own.off(p,yaw,-6.,z),yaw,"300 KM/H",AMBER,1.2)
	Own.light(b,"glow",Own.off(p,yaw,0,z),yaw,["cfe2ff",2.8,5.])
	Own.light(b,"glow",Own.off(p,yaw,-x+1.,0),yaw,["cfe2ff",2.,4.6])
	# In the ring: control hut with its window to the test bay.
	var c=Own.off(p,yaw,3.,-.4)
	var h=Own.shed(b,c,yaw)
	h.box(Vector3(0,1.4,0),Vector3(6.4,2.8,3.4),"9aa09a")
	h.box(Vector3(0,2.9,0),Vector3(6.8,.24,3.8),"5f6664")
	Own.at(b,c,yaw).box(Vector3(.3,1.6,1.72),Vector3(4.6,1.,.08),"33474a")
	Own.at(b,c,yaw).box(Vector3(-2.7,1.2,1.72),Vector3(.9,2.1,.08),BLUE)
	b.wall(c,yaw,Vector2(3.3,1.8))

# ---- field -----------------------------------------------------------------------
# Wall of charging cells, a machine in most of them.
static func rack(b,p,yaw):
	var g=Own.at(b,p,yaw)
	g.box(Vector3(0,.15,0),Vector3(8.4,.3,1.9),"6b675e")
	for i in 5:g.box(Vector3((i-2)*2.05,2.1,0),Vector3(.12,3.9,1.7),"5f6664")
	for j in 4:g.box(Vector3(0,.35+j*1.2,0),Vector3(8.3,.1,1.7),"4a5456")
	g.box(Vector3(0,2.1,-.86),Vector3(8.2,3.7,.06),"3f4748")
	for i in 4:
		for j in 3:
			var h=Own.hash_(i+p.x,j+p.y)
			var q=Vector3((i-1.5)*2.05,.42+j*1.2,0)
			g.box(q+Vector3(.86,.9,.84),Vector3(.12,.12,.06),"6fae7c" if h>.6 else ("c9573a" if h>.3 else "3a3f3e"))
			if h<.24:continue
			var old=P.turn(g,q,Vector3(0,h*2.,0))
			quad(g,int(h*9.))
			g.frame=old
	P.hazard(g,Vector3(0,.16,.97),8.2,.24,20)
	b.wall(p,yaw,Vector2(4.2,.95))
	Own.light(b,"glow",Own.off(p,yaw,0,1.8),yaw,["8fd8a8",1.2,3.4])

# Launch rail with a scout still on it.
static func catapult(b,p,yaw):
	var g=Own.at(b,p,yaw)
	var a=Vector3(-7.,.7,0)
	var c=Vector3(7.,3.1,0)
	for s in [-1,1]:g.rod(a+Vector3(0,0,s*.45),c+Vector3(0,0,s*.45),.09,AMBER,1.,5)
	for k in 11:
		var q=a.lerp(c,(k+.5)/11.)
		g.box(q,Vector3(.1,.1,1.),STEEL)
		g.rod(q+Vector3(-.5,-.05,-.4),q+Vector3(.5,-.35,.4),.03,STEEL,1.,4)
	for x in [-6.,-1.,5.6]:
		var y=lerpf(.7,3.1,(x+7.)/14.)
		for s in [-1,1]:g.rod(Vector3(x,y,0),Vector3(x+.2,0,s*1.2),.08,"5f6664",1.,5)
	g.box(Vector3(-7.4,.6,0),Vector3(1.6,1.2,1.8),DARK)
	for k in 3:g.rod(Vector3(-5.8+k*1.3,1.2+.2*k,.62),Vector3(-4.8+k*1.3,1.4+.2*k,.62),.2,RED,1.,8)
	var old=P.turn(g,Vector3(-3.4,.75,0),Vector3(0,-PI*.5,.17))
	scout(g,1)
	g.frame=old
	b.low(p,yaw,Vector2(7.4,1.))

# ---- the tip ---------------------------------------------------------------------
# What failed inspection. The pit is full of frames, rotors and wings.
static func tip(b,p,_yaw,r=13.):
	var plan=b.plan
	for k in 46:
		var a=k*2.4
		var d=.9+r*.92*sqrt(float(k)/46.)
		var q=p+Vector2.from_angle(a)*d
		var gate=[.4,2.2,3.9,5.4].any(func(v):return absf(angle_difference(a,v))<.24)
		if gate or b.area.road_gap(q)<1.:continue
		var h=Own.hash_(k,p.x)
		var big=k<9 or k%4==0
		var g=Own.at(b,q,a)
		if big:
			var s=1.5 if k<9 else 1.
			for j in 5:g.solid(Vector3(sin(j*2.+k)*.9,.25+.24*j*s,cos(j*1.7+k)*.8),Vector3(1.7-.14*j,.5,1.4),[HULL[j%3],"5f6664","4a5456","7a4a34"][(j+k)%4],.6,Vector3(.25*sin(j+k),j+k,.2*cos(k)),5)
			for j in 3:g.solid(Vector3(sin(j*2.4+k)*1.4,.5+.4*j*s,cos(j*2.4+k)*1.2),Vector3(2.6,.08,.7),[HULL[1],ORANGE,HULL[0]][j],.8,Vector3(.4*sin(k+j),j*1.3+k,.5*cos(k*2.+j)),4)
			P.ring(g,Vector3(.6,.5+.6*s,.6),.7,.05,AMBER,10,Vector3(.4,1,.3).normalized())
			b.low(q,a,Vector2(1.5,1.2)) if s<1.2 else b.wall(q,a,Vector2(1.6,1.3))
		elif h<.5:Own.lay(b,"quad %d"%(k%4),func(m):quad(m,k%4),q,a)
		else:
			for j in 3:g.box(Vector3(sin(j*2.)*.7,.07+.03*j,cos(j*2.)*.6),Vector3(1.3,.05,.3),[HULL[j],DARK,ORANGE][(j+k)%3],Vector3(.05,j+h*4.,.06))
	for k in 26:
		var a=k*TAU/26.
		if [.4,2.2,3.9,5.4].any(func(v):return absf(angle_difference(a,v))<.2):continue
		var q=p+Vector2.from_angle(a)*(r+.5)
		if b.area.road_gap(q)<.7:continue
		Fort.slab(b,q,PI*.5-a,(r+.5)*TAU/26.,1.1 if sin(a)>0. else 1.8,k)
		b.low(q,PI*.5-a,Vector2((r+.5)*PI/26.,.25))
	Own.light(b,"embers",p+Vector2(3.,2.))

# Slewing crane with its grab let down.
static func grab(b,p,yaw):
	Own.cast(b,p,yaw).solid(Vector3(0,.3,0),Vector3(4.4,.6,4.4),Own.CONC[1],1.,Vector3.ZERO,12)
	var g=Own.at(b,p,yaw)
	P.truss(g,Vector3(0,.5,0),Vector3(0,4.6,0),1.6,4,AMBER,.09)
	g.solid(Vector3(0,4.9,0),Vector3(2.4,.6,2.4),DARK,1.,Vector3.ZERO,12)
	g.box(Vector3(-.4,6.,.4),Vector3(1.9,1.7,1.9),AMBER)
	g.box(Vector3(.2,6.2,1.38),Vector3(1.2,1.,.08),"33474a")
	g.box(Vector3(-2.,5.7,0),Vector3(1.6,1.1,1.8),"5f6664")
	P.truss(g,Vector3(.6,6.,0),Vector3(10.,8.6,0),.9,9,AMBER,.07,.6)
	g.rod(Vector3(-.4,8.2,0),Vector3(9.4,8.5,0),.03,DARK,1.,4)
	g.rod(Vector3(-.4,6.8,0),Vector3(-.4,8.2,0),.1,AMBER,1.,6)
	var tip_=Vector3(9.8,2.6,0)
	for s in [-1,1]:g.rod(Vector3(9.8,8.4,s*.2),tip_+Vector3(0,.7,s*.2),.03,DARK,1.,4)
	g.solid(tip_+Vector3(0,.5,0),Vector3(1.,.5,1.),DARK,.8,Vector3.ZERO,8)
	for k in 5:
		var a=k*TAU/5.
		P.tube(g,[tip_+Vector3(cos(a)*.3,.3,sin(a)*.3),tip_+Vector3(cos(a)*1.1,-.2,sin(a)*1.1),tip_+Vector3(cos(a)*.8,-1.1,sin(a)*.8)],.12,"7a4a34",5)
	b.wall(p,yaw,Vector2(1.5,1.5))

# ---- signs and small works ---------------------------------------------------------
# The first model on a mast before the head office.
static func plinth(b,p,yaw):
	var c=Own.cast(b,p,yaw)
	for k in 3:c.solid(Vector3(0,.12+k*.24,0),Vector3(7.6-k*1.7,.24,7.6-k*1.7),Own.CONC[k],1.,Vector3.ZERO,6)
	var g=Own.at(b,p,yaw)
	g.solid(Vector3(0,1.9,0),Vector3(1.7,2.6,1.7),DARK,.5,Vector3.ZERO,6)
	g.rod(Vector3(0,3.,0),Vector3(.5,5.2,-.2),.2,P.CHROME,.7,8)
	var old=P.turn(g,Vector3(.5,4.2,-.2),Vector3(.55,-.6,-.28))
	g.frame=g.frame*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*1.55),Vector3(0,.0,0))
	scout(g,1,3)
	g.frame=old
	Own.Country.words(b,"SINCE 2031",Vector3(p.x,1.8,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.86),yaw,.008,"d8d2bd")
	b.wall(p,yaw,Vector2(1.4,1.4))
	for k in 6:
		var a=yaw+k*TAU/6.+.5
		var q=p+Vector2.from_angle(a)*5.4
		if b.open(q,[1.,.5],-a+PI*.5,.1):b.put(["bench"] if k%2 else ["planter"],q,PI*.5-a)
	Own.light(b,"glow",p+Vector2(0,2.),0.,["cfe2ff",1.4,4.6])

static func stack(b,p,yaw,h=11.):
	Own.cast(b,p,yaw).solid(Vector3(0,.4,0),Vector3(4.,.8,4.),Own.CONC[1],.9,Vector3.ZERO,10)
	var g=Own.at(b,p,yaw)
	g.rod(Vector3(0,.6,0),Vector3(0,h,0),1.05,"a3a79d",.72,14)
	for v in [[h-1.6,h-.6],[h-3.6,h-2.6]]:g.rod(Vector3(0,v[0],0),Vector3(0,v[1],0),.9,RED,.96,14)
	P.ladder(g,Vector3(0,.8,1.1),Vector3(0,h,.8),.5,18)
	P.grime(g,Vector3(-.6,h,.8),Vector3(.6,h,.8),2.6,7,"3a3532")
	b.wall(p,yaw,Vector2(1.2,1.2))

# Automatic gun on a post; its eye still glows.
static func sentry(b,p,yaw):
	if not b.open(p,[.7,.7],yaw,.05):return
	Own.lay(b,"sentry",func(g):
		g.solid(Vector3(0,.5,0),Vector3(1.3,1.,1.3),"8f8c80",.8,Vector3.ZERO,8)
		g.solid(Vector3(0,1.15,0),Vector3(.8,.3,.8),DARK,1.,Vector3.ZERO,10)
		g.box(Vector3(0,1.6,0),Vector3(.7,.6,.9),"5d6b56")
		g.box(Vector3(.45,1.55,.1),Vector3(.24,.4,.6),"4a5246")
		for x in [-.14,.14]:g.rod(Vector3(x,1.62,.4),Vector3(x,1.62,1.5),.05,DARK,1.,6)
		g.solid(Vector3(0,1.98,.2),Vector3(.24,.16,.24),"d8432e",.8,Vector3.ZERO,8)
		P.hazard(g,Vector3(0,.5,.62),.8,.24,4),p,yaw)
	b.wall(p,yaw,Vector2(.55,.55))
	Own.light(b,"glow",p+front(yaw)*.8,0.,["ff4a34",.8,2.6])
static func front(yaw):return Vector2(sin(yaw),cos(yaw))

static func shelter(b,p,yaw):
	var g=Own.at(b,p,yaw)
	for x in [-2.6,0.,2.6]:g.rod(Vector3(x,0,-.8),Vector3(x,2.5,-.8),.07,"5f6664",1.,6)
	g.box(Vector3(0,2.56,-.1),Vector3(5.8,.12,1.9),BLUE,Vector3(.05,0,0))
	for x in [-1.3,1.3]:g.box(Vector3(x,1.3,-.82),Vector3(2.4,1.7,.05),"54757a" if x<0. else "3f5a5e")
	g.box(Vector3(0,.5,-.4),Vector3(4.,.1,.5),"7a6447")
	b.low(p+Vector2(0,-.7).rotated(-yaw),yaw,Vector2(2.8,.3))

# A flat boat loaded for a customer that no longer exists.
static func barge(b,p,yaw):
	b.own(p)
	var g=b.hard
	g.at(Vector3(p.x,-1.,p.y),yaw)
	g.box(Vector3(0,.2,0),Vector3(5.6,1.5,17.),"5b4a42")
	g.box(Vector3(0,1.,0),Vector3(5.2,.12,16.4),"6d6a64")
	for s in [-1,1]:
		g.box(Vector3(s*2.7,1.2,0),Vector3(.2,.5,17.),"8a3a2c")
		for z in [-6.,-2.,2.,6.]:g.rod(Vector3(s*2.85,.4,z-.3),Vector3(s*2.85,.4,z+.3),.4,P.RUBBER,1.,9)
	g.box(Vector3(0,2.1,-6.6),Vector3(3.6,2.2,2.4),"a3a79d")
	g.box(Vector3(0,2.4,-5.38),Vector3(3.,.8,.06),"33474a")
	for v in [[-1.2,-2.4,0],[1.3,-2.2,1],[-1.2,2.,2],[1.2,5.4,0]]:g.box(Vector3(v[0],1.9,v[1]),Vector3(2.2,1.7,3.8),[ORANGE,BLUE,"5f6248"][v[2]],Vector3(0,.04*v[1],0))
	g.at()

static func barrack(b,p,yaw,sign="",floors=2,long=7.6):Kit.tall(b,p,yaw,Vector2(long,3.2),floors,sign,true)
static func tower(b,p,yaw,sign="",floors=3,long=7.6,deep=4.6):Kit.tall(b,p,yaw,Vector2(long,deep),floors,sign,true)
static func post(b,p,yaw):Fort.post(b,p,yaw)
static func gantry(b,p,yaw):Parts.gantry(b,p,yaw)
