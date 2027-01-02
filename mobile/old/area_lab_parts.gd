extends RefCounted
# Set pieces of the Biohazard Lab. `b` is the builder in area_build.gd. Local x
# runs right and z towards the camera when the yaw is 0, metres everywhere.
const P=preload("res://old/landmark_parts.gd")
const Fort=preload("res://old/area_fort_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const Clinic=preload("res://old/area_clinic_parts.gd")
const Works=preload("res://old/area_drone_parts.gd")
const M=preload("res://old/area_modern.gd")
const Own=preload("res://old/area_depot_kit.gd")
# One can stand in these, so furniture may.
const ROOMY=["hub","glasshouse","den","burst"]
# Half the ground each piece needs, for the checks of the plan.
const FOOT={"hub":Vector2(11.,11.),"glasshouse":Vector2(8.6,5.6),"kennels":Vector2(6.8,1.7),"den":Vector2(5.,5.),"dewars":Vector2(4.2,1.8),"furnace":Vector2(5.4,3.8),"stack":Vector2(2.,2.),"basin":Vector2(6.8,6.8),"dome":Vector2(5.4,5.4),"burst":Vector2(5.4,5.4),"reefer":Vector2(1.6,3.6),"post":Vector2(1.7,1.7),"barrack":Vector2(8.,3.4),"plume":Vector2(2.,2.)}
const PANEL=["c3c8c3","b4bab5","d2d5ce"]
const FRAME="6f7a78"
const DARK="2f3637"
const GLASS="6f9296"
const ACID="a9b83a"
const SLIME=["7f8f35","6b7a30","96a344"]
const FLESH=["7a4a48","8c5a50","66403f"]
const AMBER="c39a3a"
const RED="a33a2d"

# ---- the hub ---------------------------------------------------------------
# Round hall in the middle of the star, cut open towards the camera. In it the
# vessel in which they kept what they found, its glass burst from inside.
# `mouths` are the directions of the corridors.
static func hub(b,p,yaw,mouths=[]):
	var r=10.6
	for j in 5:
		var n=8+j*6
		for i in n:
			var a=(i+.5)*TAU/n
			var d=1.+j*2.1
			var q=p+Vector2.from_angle(a)*(d+1.)
			var h=Own.hash_(q.x,q.y)
			if h<.03:continue
			var tint=Color(PANEL[(i+j)%2]).darkened(.12+.12*h)
			if j==3:tint=Color("4f8580").darkened(.1*h)
			Own.cast(b,q,-a).box(Vector3(0,.015,0),Vector3(2.04,.05,(d+1.)*TAU/n-.05),tint)
	var n=34
	for k in n:
		var a=(k+.5)*TAU/n
		if mouths.any(func(v):return absf(angle_difference(a,deg_to_rad(v)))<.2):continue
		var d=Vector2.from_angle(a)
		var q=p+d*r
		var spin=PI*.5-a
		var w=r*TAU/n
		var h=1. if d.y>.3 else lerpf(4.6,2.4,smoothstep(-.6,.3,d.y))
		var g=Own.cast(b,q,spin)
		g.box(Vector3(0,.35,0),Vector3(w+.04,.7,.5),PANEL[1])
		if h<1.5:g.box(Vector3(0,.85,0),Vector3(w+.04,.3,.36),PANEL[2])
		else:
			g.box(Vector3(0,h-.3,0),Vector3(w+.04,.6,.44),PANEL[k%2])
			for s in [-1,1]:g.box(Vector3(s*w*.48,h*.5,0),Vector3(.16,h,.4),PANEL[2])
			var m=Own.at(b,q,spin)
			if Own.hash_(k,2.)>.24:m.box(Vector3(0,h*.5,0),Vector3(w*.88,h-1.3,.06),["4d6f74","5d8287","3f5a5f"][k%3])
			for y in [.33,.66]:m.box(Vector3(0,.7+(h-1.3)*y,.05),Vector3(w*.9,.06,.06),FRAME)
			# Stump of the roof with its ribs.
			if h>3.:
				g.box(Vector3(0,h+.1,-1.1),Vector3(w+.06,.18,2.6),PANEL[(k+1)%3])
				m.rod(Vector3(0,h-.1,-.2),Vector3(0,h+.5,-3.4),.07,FRAME,1.,5)
		b.wall(q,spin,Vector2(w*.5,.26))
	vessel(b,p)
	# A round desk around it, torn on one side.
	for k in 12:
		if k in [2,3,8]:continue
		var a=(k+.5)*TAU/12.
		var q=p+Vector2.from_angle(a)*5.2
		var g=Own.at(b,q,PI*.5-a)
		g.box(Vector3(0,.5,0),Vector3(2.4,1.,.7),"5f7f7b")
		g.box(Vector3(0,1.03,0),Vector3(2.6,.07,.9),PANEL[2])
		if k%2:
			g.box(Vector3(.2,1.35,0),Vector3(.8,.5,.06),DARK,Vector3(-.1,.2,0))
			g.box(Vector3(.2,1.35,-.05),Vector3(.7,.4,.03),"54857d",Vector3(-.1,.2,0))
		b.low(q,PI*.5-a,Vector2(1.25,.4))
	for k in 5:
		var a=k*TAU/5.+.4
		creep(b,p+Vector2.from_angle(a)*2.4,p+Vector2.from_angle(a+.3)*(6.4+k%3*1.6),.16,k)
	Own.light(b,"glow",p,0.,["b6e05a",2.6,6.])
	Own.light(b,"glow",p+Vector2(0,6.),0.,["cfe2ff",2.8,5.])

static func vessel(b,p,h=5.6,r=1.9):
	var c=Own.cast(b,p)
	c.solid(Vector3(0,.35,0),Vector3(5.4,.7,5.4),PANEL[1],.92,Vector3.ZERO,12)
	var g=Own.at(b,p)
	g.solid(Vector3(0,.95,0),Vector3(4.4,.6,4.4),FRAME,.94,Vector3.ZERO,14)
	P.hazard(g,Vector3(0,.5,2.62),1.8,.3,7)
	g.solid(Vector3(0,1.3,0),Vector3(3.6,.16,3.6),ACID,1.,Vector3.ZERO,14)
	for k in 8:
		var a=k*TAU/8.
		var d=Vector3(cos(a),0,sin(a))
		if k==2:continue
		g.rod(d*r+Vector3(0,1.2,0),d*r+Vector3(0,h,0),.08,FRAME,1.,5)
		# Glass stands in splinters, lowest where it came out.
		var tall=[2.6,1.5,.7,1.2,3.4,4.,4.,3.2][k]
		var e=Vector3(cos(a+.4),0,sin(a+.4))*r
		g.solid(e+Vector3(0,1.2+tall*.5,0),Vector3(1.2,tall,.05),GLASS,.35+.6*float(k>3),Vector3(0,-a-.4+PI*.5,0),4)
	P.ring(g,Vector3(0,h,0),r,.16,FRAME,16)
	g.solid(Vector3(0,h+.3,0),Vector3(4.2,.5,4.2),PANEL[1],.7,Vector3.ZERO,14)
	for k in 3:P.tube(g,[Vector3(cos(k*2.)*1.2,h+.4,sin(k*2.)*1.2),Vector3(cos(k*2.)*1.8,h+1.2,sin(k*2.)*1.8),Vector3(cos(k*2.)*3.2,h+.9,sin(k*2.)*3.2)],.11,[AMBER,FRAME,RED][k],6)
	# What is left of it: a spine curled round the foot.
	var last=null
	for k in 14:
		var a=k*.42
		var q=Vector3(cos(a)*(.5+.05*k),1.4+.2*k,sin(a)*(.5+.05*k))
		if last:
			g.rod(last,q,.24-.01*k,FLESH[k%3],.95,7)
			if k%2:
				for s in [-1,1]:g.rod(q,q+Vector3(cos(a+s)*.7,.1,sin(a+s)*.7),.05,"c9b98f",.3,5)
		last=q
	b.wall(p,0.,Vector2(2.1,2.1))
	b.wall(p,PI*.25,Vector2(2.1,2.1))

# Tough strands that grew out of the drains.
static func creep(b,a,c,r=.14,n=0):
	var count=maxi(2,int(a.distance_to(c)/1.1))
	var way=a.direction_to(c)
	var last=null
	for i in count+1:
		var u=float(i)/count
		var q=a.lerp(c,u)+way.orthogonal()*(.5*sin(u*6.+n)+.2*sin(u*15.+n))
		if last!=null:
			var g=Own.earth(b,q,0.)
			g.rod(Vector3(last.x-q.x,.08,last.y-q.y),Vector3(0,.07+.06*absf(sin(i*2.)),0),r*(1.2-.8*u),FLESH[(i+n)%3],.92,6)
			if (i+n)%3==0:g.solid(Vector3(0,.12,0),Vector3(.5,.34,.44),SLIME[n%3],.6,Vector3(0,i,0),7)
		last=q

# Glazed corridor from a to c: low glass on the near side, arches at the back.
static func corridor(b,a,c,wide=2.1):
	var list=M.along([a,c],2.2)
	for i in list.size():
		var v=list[i]
		var w=v[3]*.5
		var g=Own.cast(b,v[0],v[1])
		g.box(Vector3(0,.015,0),Vector3(w*2.-.04,.05,wide*2.),Color(PANEL[i%2]).darkened(.18))
		g.box(Vector3(0,.045,0),Vector3(w*2.,.02,.16),["4f8580",AMBER][i%2])
		var gone=Own.hash_(v[0].x,v[0].y)<.2
		for s in [-1,1]:
			var out=Vector2(0,s).rotated(-v[1])
			var h=.95 if out.y>.2 else 2.7
			if gone:
				if s>0:Own.at(b,Own.off(v[0],v[1],0,s*wide),v[1]).box(Vector3(.2,.06,.4),Vector3(1.3,.04,.8),GLASS,Vector3(.05,.4,.03))
				continue
			var m=Own.at(b,v[0],v[1])
			g.box(Vector3(0,.18,s*wide),Vector3(w*2.,.36,.3),PANEL[1])
			m.box(Vector3(0,h*.5+.1,s*wide),Vector3(w*1.86,h-.4,.06),["5d8287","6f9296"][i%2])
			m.box(Vector3(0,h,s*wide),Vector3(w*2.+.04,.1,.16),PANEL[2])
			m.rod(Vector3(-w,0,s*wide),Vector3(-w,h,s*wide),.08,PANEL[2],1.,5)
			if h>2.:
				P.tube(m,[Vector3(-w,h,s*wide),Vector3(-w,h+.7,s*wide*.6),Vector3(-w,h+.95,0)],.07,PANEL[2],5)
				if i%3:m.box(Vector3(0,h+.42,s*wide*.78),Vector3(w*1.8,.05,1.),GLASS,Vector3(s*.8,0,0))
			b.wall(Own.off(v[0],v[1],0,s*wide),v[1],Vector2(w,.17)) if h>2. else b.low(Own.off(v[0],v[1],0,s*wide),v[1],Vector2(w,.17))

# ---- halls -------------------------------------------------------------------
# Rows of specimen jars as tall as a man; some still glow.
static func fit(kinds):
	return func(b,r,p,yaw,half):
		var kind=kinds[r%kinds.size()]
		if kind=="ward":return Clinic.ward(b,r,p,yaw,half)
		if kind=="morgue":return Clinic.morgue(b,r,p,yaw,half)
		if kind!="jars":return Kit.fitter([kind]).call(b,0,p,yaw,half)
		var n=maxi(2,int(half.x/1.1))
		for i in n:
			var q=Own.off(p,yaw,((i+.5)/n*2.-1.)*half.x,-half.y+1.)
			var v=(i+r)%3
			if not b.open(q,[.6,.6],yaw,.0):continue
			Own.lay(b,"jar %d"%v,func(g):jar(g,v),q,yaw)
			b.wall(q,yaw,Vector2(.55,.55))
			if v==0:Own.light(b,"glow",q+Vector2(0,1.),0.,["b6e05a",1.2,2.8])
		var c=Own.off(p,yaw,0,.7)
		if b.open(c,[1.1,.5],yaw,.5):
			Kit.bench(b,c,yaw,.4)

static func jar(g,n):
	g.solid(Vector3(0,.25,0),Vector3(1.3,.5,1.3),FRAME,.95,Vector3.ZERO,10)
	g.solid(Vector3(0,2.5,0),Vector3(1.25,.4,1.25),PANEL[1],.8,Vector3.ZERO,10)
	for k in 5:
		var a=k*TAU/5.
		g.rod(Vector3(cos(a)*.52,.5,sin(a)*.52),Vector3(cos(a)*.52,2.4,sin(a)*.52),.035,FRAME,1.,4)
	if n==1:
		for k in 6:g.solid(Vector3(cos(k*1.05)*.5,.7+.1*(k%3),sin(k*1.05)*.5),Vector3(.4,.5+.3*(k%2),.04),GLASS,.3,Vector3(0,-k*1.05+PI*.5,0),4)
		for k in 4:g.solid(Vector3(.3*sin(k*3.),.03,.8+.2*k),Vector3(.8,.03,.6),SLIME[k%3],.8,Vector3(0,k,0),8)
		return
	g.solid(Vector3(0,1.4,0),Vector3(.98,1.8,.98),"9cb94e" if n==0 else "5f7f62",1.,Vector3.ZERO,10)
	g.solid(Vector3(.05,1.3,.42),Vector3(.34,.9,.2),"4a5a30" if n==0 else "39463a",.6,Vector3(0,0,.2),7)
	g.solid(Vector3(-.02,1.86,.42),Vector3(.3,.3,.2),"4a5a30" if n==0 else "39463a",.8,Vector3.ZERO,7)

# ---- glass houses --------------------------------------------------------------
# Three aisles of beds under glass. Only the back slope of the roof has panes
# left, and what grew here has pushed out through the rest.
static func glasshouse(b,p,yaw,n=0):
	var half=Vector2(8.4,5.4)
	var high=2.6
	Own.floor_(b,p,yaw,half,"8a877c","9a9788")
	var bays=7
	for k in bays+1:
		var x=-half.x+k*half.x*2./bays
		var g=Own.at(b,Own.off(p,yaw,x,0),yaw)
		g.rod(Vector3(0,0,-half.y),Vector3(0,high,-half.y),.07,PANEL[2],1.,5)
		g.rod(Vector3(0,high,-half.y),Vector3(0,high+1.7,0),.07,PANEL[2],1.,5)
		if k in [0,bays] or k%3==1:
			g.rod(Vector3(0,high+1.7,0),Vector3(0,high,half.y),.07,PANEL[2],1.,5)
			g.rod(Vector3(0,0,half.y),Vector3(0,high,half.y),.07,PANEL[2],1.,5)
		else:g.rod(Vector3(0,high+1.7,0),Vector3(0,high+1.2,1.6),.07,PANEL[2],1.,5)
		if k==bays:continue
		var w=half.x*2./bays
		var m=Own.at(b,Own.off(p,yaw,x+w*.5,0),yaw)
		m.rod(Vector3(-w*.5,high+1.7,0),Vector3(w*.5,high+1.7,0),.07,PANEL[2],1.,5)
		m.rod(Vector3(-w*.5,high,-half.y),Vector3(w*.5,high,-half.y),.06,PANEL[2],1.,5)
		var door=k==3
		for j in 3:
			var h=Own.hash_(k*2.+n,j*3.+p.x)
			if h>.22:m.box(Vector3(0,high+(j+.5)*.567,-half.y*(1.-(j+.5)/3.)),Vector3(w*.94,.04,half.y/3.+.02),["7fa0a2","8fb0ae","6f9296"][int(h*9.)%3],Vector3(-atan2(1.7,half.y),0,0))
		if not door:
			m.box(Vector3(0,.35,-half.y),Vector3(w,.7,.24),"8b7f6c")
			if Own.hash_(k,n+4.)>.2:m.box(Vector3(0,1.6,-half.y),Vector3(w*.92,1.7,.05),"6f9296")
			b.wall(Own.off(p,yaw,x+w*.5,-half.y),yaw,Vector2(w*.5,.16))
		if not k in [1,5]:
			m.box(Vector3(0,.35,half.y),Vector3(w,.7,.24),"8b7f6c")
			b.low(Own.off(p,yaw,x+w*.5,half.y),yaw,Vector2(w*.5,.16))
	for s in [-1,1]:
		for v in [[-3.4,2.],[3.4,2.]]:
			var g=Own.at(b,Own.off(p,yaw,s*half.x,v[0]),yaw)
			g.box(Vector3(0,.35,0),Vector3(.24,.7,v[1]*2.),"8b7f6c")
			if v[0]<0.:g.box(Vector3(0,1.6,0),Vector3(.05,1.7,v[1]*1.9),"7fa0a2")
			b.low(Own.off(p,yaw,s*half.x,v[0]),yaw,Vector2(.16,v[1]))
	# Beds in pairs, a tank of feed at the end.
	for i in 4:
		for z in [-2.9,2.6]:
			var q=Own.off(p,yaw,(i-1.5)*3.7,z)
			var k=(i*2+int(z>0.)+n)%4
			Own.lay(b,"bed %d"%k,func(g):bed(g,k),q,yaw,"stock")
			b.low(q,yaw,Vector2(1.45,.62))
	for k in 3:creep(b,Own.off(p,yaw,-4.+k*4.,1.),Own.off(p,yaw,-6.+k*6.,half.y+2.6+k%2),.18,k+n)
	Own.light(b,"glow",Own.off(p,yaw,0,0),yaw,["d58ad0" if n%2 else "b6e05a",2.2,5.4])

static func bed(g,n):
	g.box(Vector3(0,.35,0),Vector3(3.,.6,1.3),"7a6b54")
	g.box(Vector3(0,.66,0),Vector3(2.8,.06,1.1),"4d3d2c")
	match n:
		0:
			for k in 9:P.grass(g,Vector3((k-4)*.32,.66,.3*sin(k*2.)),1.7,false)
		1:
			# Pitchers with open mouths.
			for k in 4:
				var x=(k-1.5)*.7
				g.rod(Vector3(x,.66,0),Vector3(x+.1,1.3+.3*(k%2),.1),.07,"5f7340",1.,5)
				g.solid(Vector3(x+.1,1.5+.3*(k%2),.1),Vector3(.5,.7,.5),SLIME[k%3],1.3,Vector3(.2,k,0),8)
				g.solid(Vector3(x+.1,1.86+.3*(k%2),.12),Vector3(.62,.06,.62),"8c3f4a",.8,Vector3(.2,k,0),8)
		2:
			for k in 6:
				var a=k*1.05
				P.horn(g,Vector3(sin(k*3.)*1.1,.66,cos(k*2.)*.3),.5+.12*k,0.,2.2,.12,"5f7340")
				g.solid(Vector3(sin(k*3.)*1.1+cos(a)*.3,1.1+.1*k,cos(k*2.)*.3),Vector3(.6,.04,.36),"7f8f45",.5,Vector3(.4,a,.2),5)
		3:
			# Dead stalks and mushrooms as big as a head.
			for k in 7:
				var x=(k-3)*.4
				g.rod(Vector3(x,.66,.2*sin(k*2.)),Vector3(x+.05,.95+.14*(k%3),.2*sin(k*2.)),.05,"c9b98f",.8,6)
				g.solid(Vector3(x+.05,1.02+.14*(k%3),.2*sin(k*2.)),Vector3(.44,.22,.44),["b58a4a","a3543c","c9b98f"][k%3],.3,Vector3.ZERO,8)

# ---- the animal house ------------------------------------------------------------
# Row of runs behind bars, most of them opened from inside.
static func kennels(b,p,yaw,n=0):
	for i in 5:
		var x=(i-2)*2.6
		var q=Own.off(p,yaw,x,0)
		var g=Own.cast(b,q,yaw)
		g.box(Vector3(0,.05,0),Vector3(2.56,.1,3.),"85877f")
		g.box(Vector3(0,.7,-1.4),Vector3(2.6,1.4,.2),PANEL[1])
		g.box(Vector3(-1.3,.7,-.2),Vector3(.14,1.4,2.5),PANEL[0])
		if i==4:g.box(Vector3(1.3,.7,-.2),Vector3(.14,1.4,2.5),PANEL[0])
		var m=Own.at(b,q,yaw)
		var open=(i*2+n)%5<3
		for k in 9:
			var u=(k-4)*.29
			if open and k in [3,4,5,6]:
				if k%2:m.rod(Vector3(u,.1,1.1),Vector3(u+.5*sin(k*2.),1.1,1.7),.03,FRAME,1.,4)
				continue
			m.rod(Vector3(u,.1,1.1),Vector3(u,1.9,1.1),.03,FRAME,1.,4)
		m.rod(Vector3(-1.3,1.9,1.1),Vector3(1.3,1.9,1.1),.045,FRAME,1.,5)
		for k in 6:m.rod(Vector3((k-2.5)*.44,1.9,1.1),Vector3((k-2.5)*.44,1.45,-1.4),.025,FRAME,1.,4)
		m.box(Vector3(.8,1.5,1.14),Vector3(.5,.3,.03),AMBER if i%2 else PANEL[2])
		Own.earth(b,q,yaw).solid(Vector3(.2,.12,-.5),Vector3(1.5,.08,1.1),["8a7440","6b3a30","8a7440"][i%3],.8,Vector3(0,i,0),8)
		if open:Own.earth(b,q,yaw).solid(Vector3(.2,.02,1.9),Vector3(1.2,.02,1.7),"6b3a30",.7,Vector3(0,i*2.,0),8)
	b.wall(Own.off(p,yaw,0,-.5),yaw,Vector2(6.6,1.05))
	b.low(Own.off(p,yaw,0,.9),yaw,Vector2(6.6,.3))

# The round den of the largest one. Bars as thick as an arm, bent aside.
static func den(b,p,yaw):
	var r=4.6
	Own.cast(b,p,yaw).solid(Vector3(0,.04,0),Vector3(r*2.3,.1,r*2.3),"85877f",1.,Vector3.ZERO,16)
	for k in 26:
		var a=k*TAU/26.+yaw
		var d=Vector2.from_angle(a)
		var q=p+d*r
		var hole=absf(angle_difference(a,1.2))
		var far=absf(angle_difference(a,-2.))
		var g=Own.at(b,q,-a)
		var tall=1.6 if d.y>.5 else 4.
		if hole<.42 or far<.3:
			if hole>.2 or far>.15:g.rod(Vector3.ZERO,Vector3(1.6,1.,.5*signf(sin(k*3.))),.1,"4a4f4e",1.,6)
			continue
		g.rod(Vector3.ZERO,Vector3(0,tall,0),.1,"4a4f4e",1.,6)
		g.rod(Vector3(0,tall-.1,0),Vector3(0,tall-.1,r*TAU/26.),.08,"4a4f4e",1.,5)
		if tall>3.:
			g.rod(Vector3(0,2.,0),Vector3(0,2.,r*TAU/26.),.07,"4a4f4e",1.,5)
			if k%2:g.rod(Vector3(0,tall,0),Vector3(-r*.8,tall+.9,0),.07,"4a4f4e",1.,5)
		b.low(q,-a,Vector2(.16,r*PI/26.))
	var e=Own.earth(b,p,yaw)
	for k in 7:e.solid(Vector3(sin(k*2.)*1.8,.1,cos(k*2.4)*1.8),Vector3(1.6,.1,1.2),["8a7440","6b3a30","7a6a45"][k%3],.8,Vector3(0,k,0),8)
	for k in 5:e.rod(Vector3(-1.+k*.3,.2,-1.6),Vector3(-1.2+k*.5,.24,-.7),.07,"c9b98f",.8,6)
	var g=Own.at(b,p,yaw)
	P.tube(g,[Vector3(-1.4,.1,1.),Vector3(-.4,.12,1.6),Vector3(.7,.1,1.4),Vector3(1.6,.14,2.)],.09,FRAME,6)
	Own.light(b,"glow",p,0.,["ff8a5a",1.4,4.2])

# ---- cold and fire -----------------------------------------------------------------
# Upright vessels of liquid nitrogen on a slab, frost around the leaking one.
static func dewars(b,p,yaw):
	Own.cast(b,p,yaw).box(Vector3(0,.12,0),Vector3(8.4,.24,3.4),Own.CONC[0])
	var g=Own.at(b,p,yaw)
	for i in 3:
		var x=(i-1)*2.7
		for s in 3:g.rod(Vector3(x+cos(s*2.1)*.8,.2,sin(s*2.1)*.8),Vector3(x+cos(s*2.1)*.7,1.,sin(s*2.1)*.7),.1,FRAME,1.,5)
		g.solid(Vector3(x,1.1,0),Vector3(1.4,.5,1.4),PANEL[1],1.55,Vector3.ZERO,14)
		g.rod(Vector3(x,1.3,0),Vector3(x,4.4,0),1.08,PANEL[i%3],1.,16)
		g.solid(Vector3(x,4.7,0),Vector3(2.16,.6,2.16),PANEL[2],.45,Vector3.ZERO,16)
		for y in [1.9,3.8]:P.ring(g,Vector3(x,y,0),1.1,.05,"4f8580",16)
		g.box(Vector3(x,2.8,1.1),Vector3(.9,.6,.04),"4f8580")
		g.box(Vector3(x,1.2,1.05),Vector3(.7,.7,.3),DARK)
		if i<2:P.tube(g,[Vector3(x,4.9,0),Vector3(x+.4,5.3,0),Vector3(x+2.3,5.3,0),Vector3(x+2.7,4.9,0)],.08,FRAME,5)
	for k in 9:Own.earth(b,Own.off(p,yaw,2.7+sin(k*2.)*1.8,1.6+cos(k*3.)*1.2),k).solid(Vector3(0,.03,0),Vector3(1.8,.05,1.3),["d3dde0","bccbd0"][k%2],.8,Vector3.ZERO,9)
	b.wall(p,yaw,Vector2(3.9,1.2))
	Own.light(b,"glow",Own.off(p,yaw,2.,2.),0.,["bfe6ff",1.6,3.8])

# The furnace with its feed belt; what could not be kept went up the chimney.
static func furnace(b,p,yaw):
	var g=Own.cast(b,p,yaw)
	g.box(Vector3(-1.,2.2,-.6),Vector3(7.4,4.4,5.6),PANEL[1])
	g.box(Vector3(-1.,4.55,-.6),Vector3(7.8,.3,6.),"6f746f")
	P.grime(g,Vector3(-4.4,4.3,2.23),Vector3(2.4,4.3,2.23),2.4,12,"5b5048")
	var m=Own.at(b,p,yaw)
	m.box(Vector3(-1.,1.5,2.24),Vector3(2.9,2.6,.16),DARK)
	m.box(Vector3(-1.,1.2,2.34),Vector3(2.1,1.6,.06),"d8722e")
	m.box(Vector3(-1.,1.2,2.37),Vector3(1.4,.9,.04),"f0b050")
	m.box(Vector3(-1.,2.9,2.4),Vector3(3.2,.3,.3),AMBER)
	for k in 4:m.box(Vector3(-3.6+k*.5,3.,2.24),Vector3(.3,1.4,.06),"4a5250")
	m.box(Vector3(3.4,1.4,-1.),Vector3(1.6,2.8,3.),FRAME)
	P.tube(m,[Vector3(3.4,2.8,-1.),Vector3(3.4,4.2,-1.),Vector3(2.4,4.8,-1.)],.35,"7a4a34",9)
	# The belt, bags still on it.
	var old=P.turn(m,Vector3(-1.,.7,4.6),Vector3(.0,PI*.5,0))
	m.box(Vector3(0,0,0),Vector3(4.4,.14,1.5),DARK)
	for k in 9:m.rod(Vector3(-2.+k*.5,.1,-.6),Vector3(-2.+k*.5,.1,.6),.08,FRAME,1.,6)
	for x in [-1.8,1.8]:m.box(Vector3(x,-.35,0),Vector3(.16,.7,1.3),FRAME)
	for k in 3:m.solid(Vector3(-1.4+k*1.3,.42,.1*sin(k*3.)),Vector3(1.1,.5,.8),["c9a13a","b0453a","c9a13a"][k],.6,Vector3(0,k,0),7)
	m.frame=old
	b.wall(Own.off(p,yaw,-1.,-.6),yaw,Vector2(3.8,2.9))
	b.wall(Own.off(p,yaw,3.4,-1.),yaw,Vector2(.9,1.6))
	b.low(Own.off(p,yaw,-1.,4.6),yaw,Vector2(.8,2.2))
	Own.light(b,"glow",Own.off(p,yaw,-1.,3.4),yaw,["ff8a3a",1.4,5.4])

static func stack(b,p,yaw,h=13.):Works.stack(b,p,yaw,h)

# ---- water works ---------------------------------------------------------------------
# Round clarifier with a bridge to its middle. Burst, one wall is gone and the
# sludge lies in front of it.
static func basin(b,p,yaw,burst=false):
	var r=6.
	var n=20
	for k in n:
		var a=(k+.5)*TAU/n
		if burst and absf(angle_difference(a,1.1+yaw))<.62:continue
		var q=p+Vector2.from_angle(a)*r
		var g=Own.cast(b,q,PI*.5-a)
		var w=r*TAU/n+.05
		g.box(Vector3(0,.6,0),Vector3(w,1.2,.4),Color(Own.CONC[k%3]))
		g.box(Vector3(0,1.24,0),Vector3(w,.12,.6),Own.CONC[2])
		if k%2==0:
			var m=Own.at(b,q,PI*.5-a)
			m.rod(Vector3(0,1.2,.2),Vector3(0,2.1,.2),.035,AMBER,1.,4)
			m.rod(Vector3(0,2.05,.2),Vector3(w*1.9,2.05,-.3),.03,AMBER,1.,4)
	var y=.25 if burst else .95
	var tint=["5b7a5c","7f8a3a"][int(burst)]
	var g=Own.earth(b,p,yaw)
	g.solid(Vector3(0,y,0),Vector3(11.7,.06,11.7),tint,1.,Vector3.ZERO,n)
	for k in 9:g.solid(Vector3(sin(k*2.4)*3.8,y+.04,cos(k*2.4)*3.8),Vector3(2.2,.03,1.2),Color(tint).lightened(.12 if k%2 else -.1),.8,Vector3(0,k,0),9)
	var m=Own.at(b,p,yaw)
	m.solid(Vector3(0,1.2,0),Vector3(1.6,2.4,1.6),FRAME,.9,Vector3.ZERO,12)
	m.box(Vector3(0,2.2,-3.),Vector3(1.1,.14,6.4),"8b9092")
	for s in [-1,1]:
		m.rod(Vector3(s*.5,3.,-6.),Vector3(s*.5,3.,0),.035,AMBER,1.,4)
		for k in 4:m.rod(Vector3(s*.5,2.2,-6.+k*2.),Vector3(s*.5,3.,-6.+k*2.),.03,AMBER,1.,4)
	for s in [-1,1]:P.truss(m,Vector3(0,1.4,0),Vector3(s*5.,1.2,0),.5,6,"7a4a34",.04)
	if burst:
		for k in 12:
			var q=p+Vector2.from_angle(1.1+yaw+.5*sin(k*2.))*(5.4+k*.42)
			if b.area.road_gap(q)>.4:Own.earth(b,q,k).solid(Vector3(0,.03+.002*k,0),Vector3(2.6,.05,1.9),SLIME[k%3],.85,Vector3.ZERO,10)
		for k in 4:Own.cast(b,p+Vector2.from_angle(.7+yaw+k*.28)*(7.+k%2),k*1.4).box(Vector3(0,.24,0),Vector3(1.3,.4,1.1),Own.CONC[k%3],Vector3(.2,0,.3))
		Own.light(b,"glow",p+Vector2.from_angle(1.1+yaw)*7.,0.,["b6e05a",1.,4.])
		b.wall(p+Vector2.from_angle(1.1+yaw+PI)*1.3,-(1.1+yaw),Vector2(4.3,5.2))
	else:
		b.low(p,yaw,Vector2(4.6,4.6))
		b.low(p,yaw+PI*.25,Vector2(4.6,4.6))
		b.low(p,yaw+PI*.125,Vector2(4.4,4.4))
		b.low(p,yaw-PI*.125,Vector2(4.4,4.4))

# ---- quarantine ------------------------------------------------------------------------
# Air-held dome with ribs. A burst one lies half open with its cots in it.
static func shell(b,p,yaw,r,torn):
	var m=Own.shed(b,p,yaw)
	var cols=14
	var rows=4
	var at_=func(i,j):
		var a=i*TAU/cols
		var u=j/float(rows)*PI*.5
		var d=Vector3(cos(a)*cos(u)*r,sin(u)*r*.72,sin(a)*cos(u)*r)
		if torn:d.y*=.86+.14*sin(i*2.+j)
		return d
	for i in cols:
		for j in rows:
			var mid=at_.call(i+.5,j+.5)
			if torn and (mid.z>-.3+.8*sin(i*2.)):continue
			var tint=Color("cfd2c9" if i%2 else "b9bdb4").darkened(.06*Own.hash_(i,j))
			if j==0 and i%2:tint=Color("b4632f")
			Own.quad(m,at_.call(i,j+1),at_.call(i+1,j+1),at_.call(i+1,j),at_.call(i,j),tint)
			if torn:Own.quad(m,at_.call(i,j),at_.call(i+1,j),at_.call(i+1,j+1),at_.call(i,j+1),tint.darkened(.25))
	var g=Own.at(b,p,yaw)
	for i in cols:
		if i%2:continue
		for j in rows:
			if torn and at_.call(i,j+.5).z>.6:continue
			g.rod(at_.call(i,j)*1.01,at_.call(i,j+1)*1.01,.12,"dfe0d6",1.,5)
	P.ring(g,Vector3(0,.1,0),r*1.01,.16,"8f948c",20)

static func dome(b,p,yaw,r=5.):
	shell(b,p,yaw,r,false)
	var g=Own.at(b,p,yaw)
	g.box(Vector3(0,1.1,r*.96),Vector3(2.4,2.2,1.6),"b9bdb4")
	g.box(Vector3(0,1.05,r*.96+.82),Vector3(1.4,1.9,.06),"4a5250")
	P.trefoil(g,Vector3(0,2.6,r*.8),.4)
	g.box(Vector3(r*.8,.5,-r*.8),Vector3(1.4,1.,.9),AMBER)
	P.tube(g,[Vector3(r*.7,.5,-r*.6),Vector3(r*.55,.3,-r*.5)],.3,"8f948c",8)
	for k in 3:b.wall(p,yaw+k*PI/6.,Vector2(r,r)*.72)
	b.wall(Own.off(p,yaw,0,r*.96),yaw,Vector2(1.3,.9))

static func burst(b,p,yaw,r=5.):
	Own.cast(b,p,yaw).solid(Vector3(0,.02,0),Vector3(r*2.,.06,r*2.),"8f948c",1.,Vector3.ZERO,18)
	shell(b,p,yaw,r,true)
	for k in 8:
		var a=PI+.2+k*(PI-.4)/7.
		b.wall(Own.off(p,yaw,cos(a)*r,sin(a)*r),yaw-a,Vector2(.25,1.05))
	for v in [[-2.6,-1.6,.2,0],[-.2,-2.6,1.5,1],[2.4,-1.4,-.3,2],[-2.8,1.2,.5,1]]:
		var q=Own.off(p,yaw,v[0],v[1])
		if b.open(q,[.9,.4],yaw+v[2],.1):Clinic.bed_at(b,q,yaw+v[2],v[3])
	var g=Own.shed(b,p,yaw)
	for k in 6:g.box(Vector3(-3.6+k*1.5,.1+.05*sin(k*2.),r*.62+.7*sin(k*1.7)),Vector3(1.9,.06,1.8),"b9bdb4" if k%2 else "a3a79e",Vector3(.1*sin(k*3.),k*.6,.08))
	Own.light(b,"glow",Own.off(p,yaw,0,-.6),yaw,["cfe2ff",2.2,4.6])

# Arches over a lane with nozzles and torn curtains, lorries were washed here.
static func wash(b,p,yaw,half=5.4):
	for k in 3:
		var q=Own.off(p,yaw,0,(k-1)*3.6)
		var g=Own.at(b,q,yaw)
		for s in [-1,1]:
			g.box(Vector3(s*half,1.9,0),Vector3(.5,3.8,.7),[AMBER,PANEL[1]][k%2])
			for y in 4:g.rod(Vector3(s*(half-.2),.8+y*.8,0),Vector3(s*(half-.7),.8+y*.8,0),.06,DARK,.6,5)
			b.wall(Own.off(q,yaw,s*half,0),yaw,Vector2(.3,.4))
		g.box(Vector3(0,3.9,0),Vector3(half*2.+.5,.4,.7),[AMBER,PANEL[1]][k%2])
		for j in int(half*2./.9):
			if Own.hash_(j,k+p.x)<.45:continue
			g.box(Vector3(-half+.7+j*.9,3.2,.0),Vector3(.7,1.1,.04),"86a9ab",Vector3(.08*sin(j*2.),0,.03))
	M.drain(b,Own.off(p,yaw,-half+.8,3.6),Own.off(p,yaw,half-.8,3.6))

static func reefer(b,p,yaw,open_=false):Clinic.reefer(b,p,yaw,open_)
static func plume(b,p,yaw):vessel(b,p,4.2,1.9)
static func barrack(b,p,yaw,sign="",floors=2,long=7.6):Kit.tall(b,p,yaw,Vector2(long,3.2),floors,sign,true)
static func post(b,p,yaw):Fort.post(b,p,yaw)
