extends RefCounted
# Set pieces of the outer districts of Last Fill: Main Street on the last day of
# the fair, the concrete dinosaurs, the fallen bridge and the fort of straw bales.
const P=preload("res://old/landmark_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Fill=preload("res://old/area_fill_parts.gd")
const Silos=preload("res://old/area_silos_parts.gd")
const Dawn=preload("res://old/area_dawn_parts.gd")
const Yards=preload("res://old/area_fill_yards.gd")
const Garage=preload("res://old/garage.gd")
const Kit=preload("res://old/area_modern.gd")
const FLAGS=["9a4a3a","c9b98a","4f6f7a","b08a3c"]
const SKIN="8d8f6a"

static func at(b,p,yaw=0.,y=0.):return Pine.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func room(b,p,yaw,x,z,margin,what):return Fill.room(b,p,yaw,x,z,margin,what)
# A wheel for things that lie along x.
static func tyre(g,p,r,w,hub="6d6a64"):
	var a=Vector3(0,0,w*.5)
	g.rod(p-a,p+a,r,P.RUBBER,1.,14)
	g.rod(p-a*1.1,p+a*1.1,r*.6,hub,1.,10)
	g.rod(p-a*1.24,p+a*1.24,r*.24,P.IRON,1.,7)
static func text(b,words,p3,yaw,size=.011,tint="d8d2bd",tilt=0.):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
	label.font_size=72
	label.pixel_size=size
	label.modulate=Color(tint)
	label.text=words
	label.rotation=Vector3(0,yaw,tilt)
	label.position=p3

# ---- Main Street ------------------------------------------------------------
const FRONTS=["8a5a48","9b8a6c","6f7f7a","7d6a5a","a08a62","75524a"]
# A closed shop: brick box, false front, glass or boards, striped awning, tar roof
# with its machines. Its front looks along +z.
static func shop(b,p,yaw,w,name,n):
	var d=3.6
	if not room(b,p,yaw,w*.5,d,.02,"shop"):return
	b.own(p)
	var tint=Color(FRONTS[n%6])
	var h=3.5+.5*(n%3)
	var g=wood(b,p,yaw)
	g.box(Vector3(0,h*.5,0),Vector3(w,h,d*2.),tint.darkened(.12))
	for s in [-1,1]:g.box(Vector3(s*(w*.5-.12),h+.22,0),Vector3(.26,.5,d*2.),tint.lightened(.05))
	g.box(Vector3(0,h+.22,-d+.13),Vector3(w,.5,.26),tint.lightened(.05))
	g.box(Vector3(0,h+.02,0),Vector3(w-.5,.06,d*2.-.5),"4b4744")
	for k in 4:g.box(Vector3(sin(k*2.3+n)*w*.3,h+.06,cos(k*1.7+n)*d*.6),Vector3(1.3,.03,.9),["57524d","3f3c3a"][k%2],Vector3(0,k,0))
	# False front in one of three outlines.
	g.box(Vector3(0,h+.5,d-.1),Vector3(w,1.1,.3),tint)
	match n%3:
		0:g.box(Vector3(0,h+1.35,d-.1),Vector3(w*.5,.7,.3),tint)
		1:for s in [-1,1]:g.box(Vector3(s*(w*.5-.35),h+1.25,d-.1),Vector3(.7,.5,.4),tint.lightened(.08))
		2:g.solid(Vector3(0,h+1.,d-.1),Vector3(w*.62,.3,1.6),tint,1.,Vector3(PI*.5,0,0),12)
	g.box(Vector3(0,h+1.08,d-.05),Vector3(w+.1,.12,.42),"a39a86")
	g.box(Vector3(0,.25,d+.05),Vector3(w-.2,.5,.1),"57524d")
	# Shop window, half of it boarded, and a door set back.
	for s in [-1,1]:
		var x=s*w*.27
		g.box(Vector3(x,1.5,d+.03),Vector3(w*.36,1.9,.08),"cfc6ac")
		if (n+int(s>0))%3:
			g.box(Vector3(x,1.5,d+.08),Vector3(w*.33,1.7,.04),"26343a")
			g.box(Vector3(x+.3,1.7,d+.105),Vector3(.12,1.5,.01),"5f7a82",Vector3(0,0,.5))
			g.box(Vector3(x-.4,1.2,d+.105),Vector3(.7,.4,.01),"c9b98a",Vector3(0,0,.06))
		else:
			for k in 5:g.box(Vector3(x,.8+k*.36,d+.1),Vector3(w*.37,.3,.05),["80694f","6d5a45","8f7a5c"][k%3],Vector3(0,0,.05*sin(k*3.+n)))
	g.box(Vector3(0,1.15,d+.02),Vector3(1.1,2.3,.06),"3d3631")
	g.box(Vector3(0,1.4,d+.06),Vector3(.7,1.3,.03),"2b3a3f")
	if n%4!=2:
		var c=[FLAGS[n%4],"cfc6ac"]
		var count=int(w/.6)
		for k in count:
			if (k*3+n)%11==4:continue
			var sag=.12*sin(k+n)
			g.box(Vector3((k+.5)*w/count-w*.5,2.75-sag,d+.75),Vector3(w/count-.02,.05,1.5),c[k%2],Vector3(.34,0,0))
			g.box(Vector3((k+.5)*w/count-w*.5,2.38-sag,d+1.45),Vector3(w/count-.02,.26,.04),c[k%2])
	g=at(b,p,yaw)
	g.box(Vector3(w*.2,h+.5,-1.2),Vector3(1.5,.9,1.2),"868a82")
	g.solid(Vector3(w*.2,h+.98,-1.2),Vector3(.9,.06,.9),"3b3e3c",1.,Vector3.ZERO,10)
	for k in 4:g.box(Vector3(w*.2-.76,h+.25+k*.18,-1.2),Vector3(.02,.08,1.),"5f635d")
	g.rod(Vector3(-w*.3,h,-2.),Vector3(-w*.3,h+1.,-2.),.12,"77736a",1.,7)
	g.rod(Vector3(-w*.1,h+.1,.4),Vector3(w*.2,h+.1,-.6),.06,"77736a",1.,5)
	b.wall(p,yaw,Vector2(w*.5,d))
	text(b,name,Vector3(p.x,h+.52,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,d+.1),yaw,.0092 if name.length()<9 else .0072,"e2d6b0")

# Paper flags on a cord over the street, one end down.
static func bunting(b,a,c,high=5.2,torn=false):
	for q in [a,c]:
		if b.open(q,[.12,.12],0.,.05):
			var g=at(b,q)
			g.rod(Vector3.ZERO,Vector3(0,high+.2,0),.07,"5d6a63",1.,6)
			g.solid(Vector3(0,.15,0),Vector3(.4,.3,.4),"5d6a63",.6,Vector3.ZERO,8)
			b.wall(q,0.,Vector2(.12,.12))
	var g=wood(b,(a+c)*.5)
	var n=int(a.distance_to(c)/.7)
	var last=null
	for k in n+1:
		var t=float(k)/n
		if torn and t>.66:break
		var q=(a.lerp(c,t)-(a+c)*.5)
		var y=high-1.1*sin(t*PI)-(4.*maxf(0.,t-.45) if torn else 0.)
		var v=Vector3(q.x,y,q.y)
		if last!=null:
			g.rod(last,v,.014,"cfc6ac",1.,3)
			var m=(last+v)*.5
			if k%7!=4:
				g.tri(g.frame*last,g.frame*(m-Vector3(0,.55,0)),g.frame*v,Color(FLAGS[k%4]))
				g.tri(g.frame*v,g.frame*(m-Vector3(0,.55,0)),g.frame*last,Color(FLAGS[k%4]))
		last=v

# Wagons of the parade: 0 corn queen, 1 the steer, 2 the band.
static func parade(b,p,yaw,n):
	if not room(b,p,yaw,3.6,1.4,.1,"float"):return
	var g=wood(b,p,yaw)
	g.box(Vector3(0,.95,0),Vector3(6.6,.2,2.6),"80694f")
	for k in 13:
		for s in [-1,1]:g.box(Vector3(k*.52-3.12,.52,s*1.31),Vector3(.5,.8-.1*(k%2),.04),FLAGS[(k+n)%2*3] if k%5!=3 else "6d6353",Vector3(.06*s,0,0))
	for s in [-1,1]:
		for k in 3:g.box(Vector3(s*3.32,.52,k*.8-.8),Vector3(.04,.8,.76),FLAGS[k%4])
	if n<2:g=at(b,p,yaw)
	match n:
		0:
			# A cob of corn as tall as a house, husk peeled back.
			for k in 9:
				var r=.95-.012*k*k
				g.solid(Vector3(.6,1.4+k*.42,0),Vector3(r*2.,.44,r*2.),"c9a43f" if k%2 else "b8923a",.93,Vector3(0,k*.4,0),12)
			for k in 6:
				var a=k*TAU/6.
				g.solid(Vector3(.6+cos(a)*1.05,2.,sin(a)*1.05),Vector3(.9,2.4,.16),"6f7d45",.25,Vector3(sin(a)*.45,-a+PI*.5,-cos(a)*.45),5)
			g.box(Vector3(-2.,1.5,0),Vector3(.9,.9,1.),"9a4a3a")
			g.box(Vector3(-2.35,2.2,0),Vector3(.2,1.3,1.),"9a4a3a")
		1:
			for v in [Vector3(-1.,0,.5),Vector3(-1.,0,-.5),Vector3(1.1,0,.5),Vector3(1.1,0,-.5)]:g.rod(v+Vector3(0,1.,0),v+Vector3(0,2.4,0),.2,"6a4638",1.3,8)
			g.solid(Vector3(0,2.9,0),Vector3(3.2,1.5,1.5),"7d5242",.86,Vector3(0,0,.03),10)
			g.solid(Vector3(1.9,3.5,0),Vector3(1.2,.9,.9),"7d5242",.7,Vector3(0,0,-.5),8)
			g.solid(Vector3(2.45,3.35,0),Vector3(.6,.5,.6),"b7a08a",.8,Vector3(0,0,-.5),8)
			for s in [-1,1]:P.tube(g,[Vector3(1.9,3.9,s*.35),Vector3(1.9,4.1,s*1.),Vector3(2.1,4.6,s*1.35)],.08,"d6c8a0",6)
			for k in 4:g.solid(Vector3(k*.6-1.,3.1+.2*sin(k*3.),.72),Vector3(.7,.5,.06),"cbbfa6",.9,Vector3(0,0,k),7)
			P.stain(g,Vector3(.4,1.07,.8),Vector2(1.4,.6),"4a2320",2)
		2:
			for s in [-1,1]:
				for x in [-2.8,2.8]:g.rod(Vector3(x,1.,s*1.15),Vector3(x,3.6,s*1.15),.06,"cfc6ac",1.,6)
			for k in 8:
				if k!=5:g.box(Vector3(k*.8-2.8,3.65,0),Vector3(.78,.06,2.7),FLAGS[0] if k%2 else "cfc6ac",Vector3(0,0,.03*sin(k)))
			g.rod(Vector3(-.5,1.75,-.3),Vector3(-.5,1.75,.4),.7,"b8ad94",1.,14)
			g.rod(Vector3(-.5,1.75,.38),Vector3(-.5,1.75,.44),.72,"9a4a3a",1.,14)
			for k in 4:
				g.box(Vector3(.6+k*.55,1.3,.5*(k%2)-.3),Vector3(.42,.05,.42),"5d5b56",Vector3(0,k,0))
				g.box(Vector3(.6+k*.55,1.55,.5*(k%2)-.5),Vector3(.42,.5,.05),"5d5b56",Vector3(.1,k,0))
			P.tube(g,[Vector3(1.8,1.1,.7),Vector3(2.1,1.15,.9),Vector3(2.5,1.12,.7)],.1,"b08a3c",7)
	g=at(b,p,yaw)
	for x in [-2.,2.]:
		for s in [-1,1]:tyre(g,Vector3(x,.42,s*1.2),.42,.24)
	g.rod(Vector3(3.3,.8,0),Vector3(4.6,.6,0),.07,"5d5b56",1.,5)
	b.wall(p,yaw,Vector2(3.4,1.4))

static func bleacher(b,p,yaw):
	if not room(b,p,yaw,3.6,1.5,.1,"bleacher"):return
	var g=wood(b,p,yaw)
	for k in 4:
		for j in 3:
			if (k*3+j)%8==5:continue
			g.box(Vector3((j-1)*2.35,.45+k*.42,1.1-k*.72),Vector3(2.3,.07,.34),"8f8469" if (j+k)%2 else "7d7259",Vector3(0,0,.02*sin(k+j)))
	g=at(b,p,yaw)
	for x in [-3.3,-1.1,1.1,3.3]:
		g.rod(Vector3(x,.1,1.3),Vector3(x,1.75,-1.3),.05,"77736a",1.,5)
		g.rod(Vector3(x,0,-1.3),Vector3(x,2.6,-1.3),.05,"77736a",1.,5)
	g.rod(Vector3(-3.3,2.6,-1.3),Vector3(3.3,2.6,-1.3),.04,"77736a",1.,5)
	b.low(p,yaw,Vector2(3.5,1.35))

# The clock of the town stopped at ten past six. Square brick tower, open lantern.
static func clock(b,p):
	if not room(b,p,0.,2.,2.,.1,"clock"):return
	var g=wood(b,p)
	g.box(Vector3(0,.2,0),Vector3(4.4,.4,4.4),"8f8878")
	g.box(Vector3(0,.55,0),Vector3(3.7,.4,3.7),"9a9284")
	g.box(Vector3(0,4.2,0),Vector3(2.7,7.2,2.7),"80594a")
	for y in [2.6,5.2,7.7]:g.box(Vector3(0,y,0),Vector3(3.,.24,3.),"b0a68e")
	for s in [-1,1]:
		for t in [-1,1]:
			g.box(Vector3(s*1.3,4.2,t*1.3),Vector3(.36,7.2,.36),"74503f")
			g.box(Vector3(s*1.1,10.1,t*1.1),Vector3(.3,1.7,.3),"b0a68e")
	g.box(Vector3(0,8.5,0),Vector3(3.1,1.5,3.1),"8f8060")
	for r in [0.,PI*.5,PI,-PI*.5]:
		var t=Basis(Vector3.UP,r)
		g.solid(t*Vector3(0,8.5,1.58),Vector3(1.3,.06,1.3),"d8d2bd",1.,Vector3(PI*.5,r,0),16)
		g.box(t*Vector3(0,8.24,1.63),Vector3(.09,.56,.03),"2b2a28",Vector3(0,r,0))
		g.box(t*Vector3(.18,8.62,1.63),Vector3(.07,.44,.03),"2b2a28",Vector3(0,r,-1.05))
		g.box(t*Vector3(0,1.7,1.37),Vector3(1.,1.9,.06),"3d3631",Vector3(0,r,0))
	g.box(Vector3(0,9.3,0),Vector3(3.3,.2,3.3),"b0a68e")
	g.box(Vector3(0,11.,0),Vector3(3.1,.2,3.1),"b0a68e")
	g.solid(Vector3(0,12.,0),Vector3(3.2,1.9,3.2),"5f7268",.12,Vector3(0,PI*.25,0),4)
	g.rod(Vector3(0,12.6,0),Vector3(.1,14.2,0),.05,"b1833c",1.,5)
	g.solid(Vector3(0,9.9,0),Vector3(1.,.9,1.),"8a6a35",.5,Vector3.ZERO,10)
	for k in 9:g.box(Vector3(1.9+.4*sin(k*2.),.12,1.9-k*.2),Vector3(.34,.2,.22),"80594a",Vector3(.2*k,k,0))
	b.wall(p,0.,Vector2(2.1,2.1))
	b.arena.fixtures.append(["flood",p+Vector2(0,2.4),0.,null])

# ---- Dino Gulch ------------------------------------------------------------------
static func skin(g,p,s,tilt=Vector3.ZERO,top=.8,c=SKIN,n=10):g.solid(p,s,c,top,tilt,n)

# Long neck, nine metres to the snout. Plaster has come off the wire on one flank.
static func longneck(b,p,yaw):
	if not room(b,p,yaw,4.,2.,.1,"longneck"):return
	var g=at(b,p,yaw)
	for v in [Vector3(-1.7,0,1.),Vector3(-1.7,0,-1.),Vector3(1.8,0,1.),Vector3(1.8,0,-1.)]:
		g.rod(v,v+Vector3(0,2.9,-.1*signf(v.z)),.5,"7d8060",1.35,10)
		for k in 3:g.solid(v+Vector3(.4,.1,(k-1)*.28),Vector3(.3,.2,.22),"b8ad94",.5,Vector3.ZERO,6)
	skin(g,Vector3(0,3.5,0),Vector3(6.4,2.2,3.),Vector3(0,0,.05),.72,SKIN,12)
	skin(g,Vector3(0,2.7,0),Vector3(5.,1.4,2.6),Vector3(PI,0,0),.72,"a39f7c",12)
	var pts=[Vector3(2.4,3.9,0),Vector3(3.8,5.2,0),Vector3(4.7,6.9,.1),Vector3(5.3,8.3,.2)]
	for k in 3:g.rod(pts[k],pts[k+1],[.95,.68,.5][k],[SKIN,"85885f",SKIN][k],.74,11)
	skin(g,Vector3(5.8,8.6,.2),Vector3(1.6,.7,.8),Vector3(0,0,-.15),.7)
	g.box(Vector3(6.3,8.4,.2),Vector3(.7,.06,.6),"b7a08a",Vector3(0,0,-.2))
	for s in [-1,1]:g.solid(Vector3(5.9,8.85,.2+s*.36),Vector3(.2,.2,.1),"d8d2bd",.8,Vector3.ZERO,7)
	var tail=[Vector3(-2.6,3.5,0),Vector3(-4.6,2.6,.3),Vector3(-6.4,1.5,.9),Vector3(-8.,.9,1.8)]
	for k in 3:g.rod(tail[k],tail[k+1],[.95,.6,.34][k],[SKIN,"85885f",SKIN][k],.6,10)
	for k in 9:g.solid(Vector3(2.2-k*.62,4.65-.03*k*k*.3,0),Vector3(.36,.5,.12),"9a6a48",.1,Vector3(0,0,.1),4)
	for k in 7:g.solid(Vector3(sin(k*2.)*2.,3.4+.6*cos(k*3.),1.46),Vector3(.8,.6,.12),"71754f",.8,Vector3(PI*.5,0,k),7)
	g=at(b,p,yaw)
	for k in 6:g.rod(Vector3(-1.2+k*.3,2.8,1.5),Vector3(-1.1+k*.3,3.9,1.44),.025,P.RUST,1.,4)
	for k in 3:g.rod(Vector3(-1.4,3.+k*.34,1.52),Vector3(.5,3.+k*.34,1.52),.025,P.RUST,1.,4)
	b.wall(p,yaw,Vector2(2.7,1.5))

# The hunter lost its head. It lies in front, jaws open wide enough to walk past.
static func hunter(b,p,yaw):
	if not room(b,p,yaw,2.2,1.6,.1,"hunter"):return
	var g=at(b,p,yaw)
	var c="8a6248"
	for s in [-1,1]:
		g.rod(Vector3(.2,2.6,s*.8),Vector3(-.5,1.3,s*.95),.62,c,.7,10)
		g.rod(Vector3(-.5,1.3,s*.95),Vector3(0,.1,s*.95),.36,c,1.,9)
		g.solid(Vector3(.45,.15,s*.95),Vector3(1.5,.3,.8),c,.7,Vector3.ZERO,7)
		for k in 3:g.solid(Vector3(1.2,.12,s*.95+(k-1)*.26),Vector3(.4,.14,.14),"d6c8a0",.3,Vector3.ZERO,5)
		g.rod(Vector3(1.5,3.5,s*.75),Vector3(2.2,3.,s*.8),.13,c,.7,6)
	g.solid(Vector3(.5,3.2,0),Vector3(3.4,2.,1.9),c,.75,Vector3(0,0,.45),11)
	g.rod(Vector3(-.8,2.8,0),Vector3(-4.2,2.5,.4),.75,c,.3,10)
	g.rod(Vector3(1.6,4.1,0),Vector3(2.3,4.9,0),.72,c,.9,10)
	for k in 6:g.solid(Vector3(-2.6+k*.8,3.5+k*.2,0),Vector3(.5,.4,.14),"5f4436",.1,Vector3.ZERO,4)
	var i=at(b,p,yaw)
	for k in 6:i.rod(Vector3(2.3+cos(k)*.4,4.9,sin(k)*.4),Vector3(2.6+cos(k)*.5,5.4+.2*sin(k*3.),sin(k)*.5),.03,P.RUST,1.,4)
	b.wall(p,yaw,Vector2(1.7,1.3))
	var q=off(p,yaw,5.4,1.2)
	if not b.open(q,[1.7,1.],yaw,.1):return
	g=at(b,q,yaw+.5)
	g.solid(Vector3(-.6,1.,0),Vector3(1.7,1.7,1.6),c,.8,Vector3(0,0,.1),9)
	g.solid(Vector3(.9,1.35,0),Vector3(2.2,.8,1.3),c,.7,Vector3(0,0,.22),8)
	g.solid(Vector3(.8,.25,0),Vector3(2.2,.4,1.2),c,.8,Vector3(0,0,-.04),8)
	g.box(Vector3(.7,.5,0),Vector3(1.8,.08,.9),"9a4a42")
	for k in 6:
		for s in [-1,1]:
			g.solid(Vector3(.1+k*.33,1.+k*.06,s*.5),Vector3(.16,.36,.14),"d6c8a0",.1,Vector3(PI,0,0),5)
			if k%2:g.solid(Vector3(.1+k*.33,.6,s*.48),Vector3(.15,.3,.13),"d6c8a0",.1,Vector3.ZERO,5)
	for s in [-1,1]:g.solid(Vector3(-.1,1.75,s*.62),Vector3(.3,.3,.16),"c9a43f",.7,Vector3.ZERO,8)
	b.wall(q,yaw+.5,Vector2(1.7,.8))

static func plated(b,p,yaw):
	if not room(b,p,yaw,2.4,1.1,.1,"plated"):return
	var g=at(b,p,yaw)
	var c="6f7f7a"
	for v in [Vector3(-1.,0,.6),Vector3(-1.,0,-.6),Vector3(1.1,0,.55),Vector3(1.1,0,-.55)]:g.rod(v,v+Vector3(0,1.3,0),.28,c,1.2,8)
	skin(g,Vector3(-.2,1.9,0),Vector3(3.6,1.8,1.8),Vector3(0,0,-.1),.6,c,11)
	g.rod(Vector3(1.4,1.5,0),Vector3(2.7,.8,.1),.4,c,.6,8)
	g.rod(Vector3(-1.8,1.7,0),Vector3(-3.6,1.2,-.2),.45,c,.3,8)
	for k in 7:
		var h=.9-.09*absf(k-3)
		g.solid(Vector3(k*.55-1.9,2.7-.05*(k-3)*(k-3)+h*.3,.16*(1 if k%2 else -1)),Vector3(.7,h,.12),"a5603f",.15,Vector3(0,0,.05),5)
	for s in [-1,1]:g.rod(Vector3(-3.3,1.3,-.2),Vector3(-3.7,1.9,-.2+s*.5),.06,"d6c8a0",.2,5)
	b.wall(p,yaw,Vector2(2.,.9))

# Hollow hill of chicken wire and cement with a red lamp that still burns.
static func volcano(b,p):
	if not room(b,p,0.,3.6,3.6,.1,"volcano"):return
	var g=at(b,p)
	for k in 5:
		var r=3.9-k*.62
		g.solid(Vector3(.1*sin(k*2.),.45+k*.9,.1*cos(k)),Vector3(r*2.,.95,r*2.),["6d5a4c","634f43","5b483e"][k%3],.82,Vector3(0,k*.5,0),11)
	g.solid(Vector3(0,4.72,0),Vector3(1.9,.1,1.9),"2b2320",1.,Vector3.ZERO,10)
	g.solid(Vector3(0,4.8,0),Vector3(1.4,.1,1.4),"c8512c",1.,Vector3.ZERO,9)
	for k in 5:
		var a=k*1.3+.6
		var pts=[]
		for j in 5:pts.append(Vector3(cos(a+.1*sin(j*2.+k))*(1.+j*.66),4.7-j*.92,sin(a+.1*sin(j*2.+k))*(1.+j*.66)))
		P.tube(g,pts,.2,"b5482a" if k%2 else "8a3a26",6)
	for k in 9:P.rock(g,Vector3(cos(k*2.2)*4.1,.2,sin(k*2.2)*4.1),Vector3(.9,.6,.8),"57483d",k)
	b.wall(p,0.,Vector2(3.3,3.3))
	b.arena.fixtures.append(["embers",p+Vector2(0,4.6),0.,null])

# Putting green: felt in a timber frame, a dog-leg, a cup with its flag.
static func green(b,p,yaw,long,n):
	if not b.open(p,[long*.5,1.2],yaw,.1):
		b.missed.append(["green",p.round()])
		return
	var g=earth(b,p,yaw)
	var c=["5f7f52","6a8757","557349"][n%3]
	g.box(Vector3(0,.03,0),Vector3(long,.06,2.),c)
	g.solid(Vector3(long*.5,.03,0),Vector3(3.,.06,3.),c,1.,Vector3.ZERO,12)
	for s in [-1,1]:
		for k in int(long/1.6):
			if (k*3+n+int(s))%7:g.box(Vector3((k+.5)*1.6-long*.5,.1,s*1.06),Vector3(1.56,.2,.12),"a98a5a")
	P.ring(g,Vector3(long*.5,.1,0),1.55,.07,"a98a5a",12,Vector3.UP,-2.4,2.4)
	g.solid(Vector3(long*.5+.4,.065,0),Vector3(.24,.02,.24),"22201e",1.,Vector3.ZERO,8)
	g=at(b,p,yaw)
	g.rod(Vector3(long*.5+.4,0,0),Vector3(long*.5+.5,1.5,0),.03,"cfc6ac",1.,5)
	g.box(Vector3(long*.5+.74,1.3,0),Vector3(.5,.34,.03),FLAGS[n%4])
	g=wood(b,off(p,yaw,-long*.1,0),yaw)
	match n%3:
		0:
			for s in [-1,1]:g.solid(Vector3(0,.55,s*.7),Vector3(.8,1.1,.5),"cfc6ac",.8,Vector3.ZERO,8)
			g.solid(Vector3(0,1.5,0),Vector3(1.1,1.,1.9),"cfc6ac",.8,Vector3.ZERO,8)
			g.solid(Vector3(0,2.3,0),Vector3(1.4,.7,2.1),"9a4a3a",.1,Vector3.ZERO,8)
			for k in 4:g.box(Vector3(-.66,1.7,0)+Vector3(0,cos(k*PI*.5+.4),sin(k*PI*.5+.4))*.8,Vector3(.05,1.5,.3),"a98a5a",Vector3(k*PI*.5+.4,0,0))
			b.low(off(p,yaw,-long*.1,.0),yaw,Vector2(.4,.9))
		1:
			g.solid(Vector3(0,.7,0),Vector3(1.5,1.6,1.3),"b8ad94",.5,Vector3.ZERO,9)
			g.solid(Vector3(0,1.3,0),Vector3(.9,.5,.8),"b8ad94",.4,Vector3.ZERO,9)
			g.box(Vector3(-.6,.3,0),Vector3(.4,.6,.5),"22201e")
			b.low(off(p,yaw,-long*.1,0),yaw,Vector2(.7,.6))
		2:for k in 5:P.rock(g,Vector3(sin(k*2.)*.5,.2,k*.32-.6),Vector3(.5,.4,.4),"8a7f70",k)

# Dig for children: plaster ribs and a skull in a roped sand pit.
static func dig(b,p,yaw):
	if not room(b,p,yaw,3.2,2.2,.1,"dig"):return
	var e=earth(b,p,yaw)
	e.solid(Vector3(0,.03,0),Vector3(6.2,.06,4.),"b9a273",.96,Vector3.ZERO,12)
	var g=at(b,p,yaw)
	for k in 6:
		var x=k*.62-1.9
		var r=1.05-.09*absf(k-2)
		for s in [-1,1]:
			if k==4 and s>0:continue
			P.tube(g,[Vector3(x,.1,s*.12),Vector3(x+.05,r*.75,s*r*.55),Vector3(x+.1,r*.7,s*r),Vector3(x+.1,.05,s*(r+.15))],.07,"d6c8a0",5)
	g.rod(Vector3(-2.3,.16,0),Vector3(1.6,.16,.05),.12,"c9bb94",1.,7)
	g.solid(Vector3(2.3,.4,.2),Vector3(1.2,.7,.7),"d6c8a0",.7,Vector3(0,.3,.2),8)
	g.box(Vector3(2.8,.2,.3),Vector3(.8,.14,.4),"c9bb94",Vector3(0,.3,-.1))
	for s in [-1,1]:g.solid(Vector3(2.4,.6,.2+s*.3),Vector3(.24,.24,.12),"3b332c",.8,Vector3.ZERO,7)
	for v in [Vector3(-2.6,0,1.2),Vector3(.8,0,1.6),Vector3(1.9,0,-1.4)]:
		g.solid(v+Vector3(0,.17,0),Vector3(.32,.34,.32),["9a4a3a","4f6f7a","b08a3c"][absi(int(v.x))%3],.8,Vector3(0,0,.4 if v.z>1.5 else 0.),9)
		g.rod(v+Vector3(.3,.05,.1),v+Vector3(.75,.08,.3),.03,"6d5440",1.,4)
	b.low(p,yaw,Vector2(2.1,.9))

# Bee boxes in two rows. One row was kicked over for the honey.
static func hives(b,p,yaw):
	for j in 2:
		for k in 5:
			var q=off(p,yaw,(k-2)*1.9,j*2.6-1.3)
			if not b.open(q,[.4,.4],yaw,.1):continue
			var g=wood(b,q,yaw+.1*sin(k*3.+j))
			var c=["cfc6ac","8fa2a4","b9a26a"][(k+j)%3]
			if j==1 and k in [1,3]:
				g.box(Vector3(0,.3,0),Vector3(.9,.56,.6),c,Vector3(1.4,.3,0))
				g.box(Vector3(.6,.05,.6),Vector3(.6,.06,.7),"8d8d80",Vector3(0,.8,0))
				for i in 3:g.box(Vector3(-.5+i*.2,.04,.8+.1*i),Vector3(.05,.05,.5),"c9a43f",Vector3(0,i,0))
			else:
				for s in [-1,1]:g.box(Vector3(s*.25,.12,0),Vector3(.08,.24,.56),"5d4c3d")
				g.box(Vector3(0,.5,0),Vector3(.62,.52,.62),c)
				g.box(Vector3(0,.92,0),Vector3(.62,.3,.62),Color(c).darkened(.1))
				g.box(Vector3(0,1.1,0),Vector3(.72,.06,.72),"8d8d80")
				g.box(Vector3(0,.3,.33),Vector3(.4,.05,.04),"2b2a28")
			b.low(q,yaw,Vector2(.38,.38))

static func arch(b,p,yaw):
	for s in [-1,1]:
		var q=off(p,yaw,s*3.4,0)
		if not b.open(q,[.6,.6],yaw,.0):continue
		var g=wood(b,q,yaw)
		P.rock(g,Vector3(0,.4,0),Vector3(1.5,.9,1.3),"8a7f70",s)
		P.tube(g,[Vector3(0,.4,0),Vector3(s*.5,2.2,0),Vector3(s*.1,3.9,0),Vector3(-s*1.2,5.,0),Vector3(-s*2.2,5.3,0)],.3,"d6c8a0",8)
		b.wall(q,yaw,Vector2(.6,.6))
	var g=wood(b,p,yaw)
	g.box(Vector3(0,4.4,0),Vector3(4.4,1.1,.2),"6d5440",Vector3(0,0,.05))
	text(b,"DINO GULCH",Vector3(p.x,4.4,p.y)+Basis(Vector3.UP,yaw)*Vector3(0,0,.14),yaw,.0098,"e2c878",.05)

# ---- the bridge that came down ------------------------------------------------------
# Bank of the county road with its walls. The free end looks along +z and hangs in
# bars; a school bus never got back from it.
static func bank(b,p,yaw,long,bus):
	var g=Kit.cast(b,p,yaw)
	var n=int(long/3.)
	for k in n:
		var z=(k+.5)*3.-long*.5
		for s in [-1,1]:
			g.box(Vector3(s*5.5,2.7,z),Vector3(.5,5.4,2.94),["8f8b80","868278","98938a"][(k+int(s>0))%3])
			g.box(Vector3(s*5.5,5.9,z),Vector3(.34,1.,2.94),"9d988c")
			if k%2:g.box(Vector3(s*5.8,2.6,z),Vector3(.3,5.2,.4),"7d796f")
			P.grime(g,Vector3(s*5.78,5.3,z-1.),Vector3(s*5.78,5.3,z+1.),2.6,3,"57524a")
		g.box(Vector3(0,5.35,z),Vector3(10.6,.16,2.98),"57545a" if k%2 else "5d5a60")
		if k%2:g.box(Vector3(0,5.45,z),Vector3(.16,.02,1.8),"b9ab84")
	var end=long*.5
	g.box(Vector3(0,2.6,end-.1),Vector3(11.,5.2,.7),"868278")
	for k in 7:
		var w=11./7.
		var out=1.2+1.1*absf(sin(k*2.3))
		g.box(Vector3((k+.5)*w-5.5,5.05,end+out*.5),Vector3(w-.04,.6,out),"8f8b80",Vector3(.05+.05*sin(k*3.),0,0))
		var i=at(b,p,yaw)
		for j in 3:P.tube(i,[Vector3((k+.2+j*.3)*w-5.5,5.05,end+out-.2),Vector3((k+.2+j*.3)*w-5.5,4.9,end+out+.6),Vector3((k+.25+j*.3)*w-5.5,4.2-.3*j,end+out+.9+.2*sin(j+k))],.028,P.RUST,4)
		g=Kit.cast(b,p,yaw)
	for k in 14:P.rock(g,Vector3(sin(k*2.4)*5.,.3,end+1.+1.6*absf(cos(k*1.7))),Vector3(1.4,.8,1.1),"8f8b80" if k%2 else "7d796f",k)
	b.wall(p,yaw,Vector2(5.9,long*.5+.3))
	b.wall(off(p,yaw,0,end+1.3),yaw,Vector2(5.4,1.1))
	if bus:
		var node=Garage.instance(b.arena,"bus",Garage.DENTED,Garage.look("b8892f","2b2a28",Garage.DENTED,b.rng))
		var q=off(p,yaw,1.6,end+.6)
		node.position=Vector3(q.x,5.1,q.y)
		node.basis=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,.42)
	for s in [-1,1]:b.arena.fixtures.append(["flood",off(p,yaw,s*4.6,end+2.8),yaw,null])

# A slab of the deck with its lane line, one edge on the rubble.
static func slab(b,p,yaw,half,lean):
	if not b.open(p,[half.x,half.y],yaw,.0):
		b.missed.append(["slab",p.round()])
		return
	var g=Kit.cast(b,p,yaw)
	var t=Vector3(lean,0,lean*.4)
	g.box(Vector3(0,.7,0),Vector3(half.x*2.,.55,half.y*2.),"8f8b80",t)
	g.box(Vector3(0,1.02,0),Vector3(half.x*2.-.1,.1,half.y*2.-.1),"5a575c",t)
	g.box(Vector3(0,1.09,0),Vector3(.16,.03,half.y*1.4),"b9ab84",t)
	for k in 10:P.rock(g,Vector3(sin(k*2.1)*half.x*1.05,.2,cos(k*1.7)*half.y*1.05),Vector3(1.,.6,.8),["8f8b80","7d796f","98938a"][k%3],k)
	g=at(b,p,yaw)
	for k in 6:P.tube(g,[Vector3(half.x-.1,.8,k*half.y*.33-half.y*.8),Vector3(half.x+.5,.9,k*half.y*.33-half.y*.8),Vector3(half.x+.8,1.3+.3*sin(k*2.),k*half.y*.33-half.y*.8)],.028,P.RUST,4)
	b.wall(p,yaw,half)

# Tent tunnel for washing people down: hoops, plastic, a wet floor.
static func decon(b,p,yaw,n):
	if not room(b,p,yaw,2.4,4.6,.0,"decon"):return
	var g=earth(b,p,yaw)
	g.box(Vector3(0,.02,0),Vector3(4.2,.05,9.),"8a958f")
	for k in 4:g.solid(Vector3(.5*sin(k*2.),.055,k*2.2-3.2),Vector3(1.8,.012,1.3),"5f7276",.8,Vector3(0,k,0),9)
	g=wood(b,p,yaw)
	for k in 6:
		var z=(k+.5)*1.5-4.5
		for j in 7:
			var a=j*PI/6.
			var c=(j+.5)*PI/6.
			if j<6 and not (j in [2,3] and k!=n%6 or (k*5+j+n)%7==3):
				g.box(Vector3(-cos(c)*2.2,.6*float(true)+sin(c)*1.9,z),Vector3(.05,1.14,1.46),["c9c6b8","b9b7aa","d3d0c2"][(k+j)%3],Vector3(0,0,PI*.5-c if false else -(PI*.5-c)))
	g=at(b,p,yaw)
	for k in 7:
		var last=null
		for j in 9:
			var a=j*PI/8.
			var v=Vector3(-cos(a)*2.24,.6+sin(a)*1.94,k*1.5-4.5)
			if last!=null:g.rod(last,v,.045,"77807a",1.,5)
			last=v
		for s in [-1,1]:g.rod(Vector3(s*2.24,0,k*1.5-4.5),Vector3(s*2.24,.6,k*1.5-4.5),.045,"77807a",1.,5)
	g.rod(Vector3(0,2.5,-4.5),Vector3(0,2.5,4.5),.05,"b1833c",1.,6)
	for k in 5:g.solid(Vector3(0,2.36,k*1.8-3.6),Vector3(.2,.16,.2),"b1833c",.5,Vector3.ZERO,7)
	for s in [-1,1]:b.low(off(p,yaw,s*2.3,0),yaw,Vector2(.14,4.5))
	b.keep(p,Vector2(1.8,6.),yaw)
	b.arena.fixtures.append(["flood",off(p,yaw,2.8,4.9),yaw,null])

# ---- bale fort ----------------------------------------------------------------------
static func fort(b,p,r,gaps):
	var n=int(TAU*r/1.75)
	for k in n:
		var a=k*TAU/n
		if gaps.any(func(v):return absf(wrapf(a-v,-PI,PI))*r<1.75):continue
		for j in 2:
			var q=p+Vector2.from_angle(a)*(r+j*1.65)
			if j==1 and k%5==3 or not b.open(q,[.8,.78],-a,-.25):continue
			var yaw=-a+PI*.5
			Fill.lay(b,"bale %d"%(k%2),func(g):Silos.bale(g,k%2),q,yaw,"shells")
			b.wall(q,yaw,Vector2(.76,.8))
			if j==0 and k%4!=1:
				var g=wood(b,q,yaw,1.5)
				Silos.bale(g,(k+1)%2)
	for v in gaps:
		b.keep(p+Vector2.from_angle(v)*(r+1.),Vector2(1.5,2.4),-v+PI*.5)
	var g=at(b,p+Vector2(1.,-1.))
	g.rod(Vector3.ZERO,Vector3(0,7.5,0),.09,"8d8d80",1.,7)
	g.box(Vector3(.85,6.8,0),Vector3(1.6,1.,.04),"9a4a3a",Vector3(0,.2,.06))
	g.box(Vector3(.85,6.8,.04),Vector3(1.2,.16,.02),"d8d2bd",Vector3(0,.2,.66))
	g.box(Vector3(.85,6.8,.04),Vector3(1.2,.16,.02),"d8d2bd",Vector3(0,.2,-.5))
	b.wall(p+Vector2(1.,-1.),0.,Vector2(.14,.14))

# Farm windpump, eleven metres, wheel towards the camera.
static func windpump(b,p):
	if not room(b,p,0.,1.4,1.4,.1,"windpump"):return
	var g=at(b,p)
	for s in [-1,1]:
		for t in [-1,1]:g.rod(Vector3(s*1.3,0,t*1.3),Vector3(s*.2,9.4,t*.2),.08,"77807a",.8,5)
	for k in 5:
		var y=1.6+k*1.6
		var w=1.3-1.1*y/9.4
		for s in [-1,1]:
			g.rod(Vector3(-w,y,s*w),Vector3(w,y,s*w),.04,"77807a",1.,4)
			g.rod(Vector3(s*w,y,-w),Vector3(s*w,y,w),.04,"77807a",1.,4)
			g.rod(Vector3(-w,y,s*w),Vector3(w*.8,y+1.6,s*w*.8),.025,"6b736d",1.,3)
	g.rod(Vector3(0,9.6,-1.),Vector3(0,9.6,.8),.14,P.RUST,1.,7)
	for k in 14:
		if k in [4,9]:continue
		var a=k*TAU/14.
		g.box(Vector3(cos(a)*1.25,9.6+sin(a)*1.25,.8),Vector3(1.3,.42,.04),"a5a294" if k%3 else P.RUST,Vector3(.3,0,a))
	P.ring(g,Vector3(0,9.6,.8),1.5,.035,"77807a",16,Vector3.BACK)
	g.box(Vector3(0,9.7,-2.),Vector3(.05,1.1,1.7),"9a4a3a")
	g.rod(Vector3(0,.2,0),Vector3(0,9.4,0),.04,"6b736d",1.,4)
	var e=earth(b,p+Vector2(2.6,.6))
	P.ring(e,Vector3(0,.45,0),1.1,.12,"8d8d80",14,Vector3.UP)
	e.solid(Vector3(0,.25,0),Vector3(2.3,.5,2.3),"7d7d72",1.,Vector3.ZERO,14)
	e.solid(Vector3(0,.52,0),Vector3(2.,.02,2.),"3f5350",1.,Vector3.ZERO,14)
	b.wall(p,0.,Vector2(1.2,1.2))
	b.low(p+Vector2(2.6,.6),0.,Vector2(1.1,1.1))

# ---- all of it ------------------------------------------------------------------------
static func furnish(b,plan):
	for i in plan.SHOPS.size():
		var v=plan.SHOPS[i]
		var q=plan.kerb("Main Street",v[0],v[1],8.8)
		shop(b,Vector2(q[0],q[1]),deg_to_rad(q[2]),v[2],v[3],i)
	var lane=plan.lane("Main Street")
	for k in 34:
		for s in [-1,1]:
			var x=18.+k*2.7
			var q=lane[0].at(x,s*(lane[1]+1.7))
			if b.area.road_gap(q)>1.2 and b.area.inside(q):earth(b,q,lane[0].yaw(x)).box(Vector3(0,.02,0),Vector3(.12,.02,3.4),"c2b79a",Vector3(0,.5*s,0))
	clock(b,Vector2(-126,93))
	for v in plan.FLOATS:parade(b,lane[0].at(v[0],v[1]*(lane[1]+.5)),lane[0].yaw(v[0])+(0. if v[1]>0 else PI),v[2])
	for v in plan.CORDS:bunting(b,Vector2(v[0],v[1]),Vector2(v[2],v[3]),5.4,v.size()>4)
	bleacher(b,Vector2(-116.6,91),deg_to_rad(-100))
	bleacher(b,Vector2(-132.4,99),deg_to_rad(50))
	Pine.chapel(b,Vector2(-101,78),deg_to_rad(-90))
	Fill.neon(b,Vector2(-96,53.6),0.,"FILLMORE","ffc45a")
	arch(b,Vector2(36,111.6),PI*.5)
	longneck(b,Vector2(8,134),deg_to_rad(14))
	hunter(b,Vector2(-16,116),deg_to_rad(-20))
	plated(b,Vector2(-28,137),deg_to_rad(30))
	volcano(b,Vector2(27,129))
	for v in plan.GREENS:green(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3],v[4])
	bank(b,Vector2(148,-41),0.,30.,true)
	bank(b,Vector2(148,37),PI,30.,false)
	slab(b,Vector2(146,-2.6),.3,Vector2(3.4,1.5),.16)
	slab(b,Vector2(150,-19.4),-.2,Vector2(2.6,1.3),-.2)
	slab(b,Vector2(151,13.6),.5,Vector2(3.,1.4),.18)
	decon(b,Vector2(133,-28),.2,0)
	decon(b,Vector2(162,-30),-.15,2)
	fort(b,Vector2(22,-118),8.,[PI*.5,-2.4,-.5])
	Silos.harvester(b,Vector2(-18,-124),deg_to_rad(20))
	dig(b,Vector2(-5,111.6),.15)
	hives(b,Vector2(-24,-84),-.3)
	windpump(b,Vector2(48,-120))
	# The strip nobody came back to mow.
	Pine.corn(b,Rect2(-40,-143,24,12))
	Pine.corn(b,Rect2(6,-146,22,6))
	for v in plan.BALES:
		var p=Vector2(v[0],v[1])
		if b.open(p,[.8,.8],v[2],.1):
			Fill.lay(b,"bale %d"%(int(absf(p.x))%2),func(g):Silos.bale(g,int(absf(p.x))%2),p,v[2],"shells")
			b.wall(p,v[2],Vector2(.76,.8))
	# What the places stand on.
	for v in [[Vector2(132,-9),.24,true],[Vector2(161,-15.4),.3,false]]:
		Kit.hatch(b,v[0],v[1],Vector2(3.,1.2))
	Kit.zebra(b,lane[0].at(26.5),lane[0].yaw(26.5)+PI*.5,6.4,2.6)
	Kit.zebra(b,lane[0].at(71.),lane[0].yaw(71.)+PI*.5,6.4,2.6)
	Yards.slabs(b,[[122,-46],[140,-46],[140,-20],[122,-16]],.1)
	Yards.slabs(b,[[156,-40],[172,-36],[172,-24],[157,-20]],-.1)
	Yards.slabs(b,[[124,30],[140,26],[140,34],[128,44]],.1)
	Yards.slabs(b,[[-32,48],[36,44],[36,60],[14,72],[-32,72]],0.,3.6,"5b5662")
	Yards.bays(b,Vector2(-28,53.4),0.,14,2.9,5.2)
	for v in plan.BAYS:Yards.bays(b,Vector2(v[0],v[1]),deg_to_rad(v[2]),v[3],2.8,4.6)

# Fences come last: they give way to whatever stands there.
static func finish(b,plan):
	for h in b.arena.get_meta("district").buildings:
		var kind=plan.YARDS.get(b.area.district(h[0]).name)
		if kind:Yards.house(b,h,kind)
	for v in plan.WALLS:Yards.boundary(b,v[0],v[1],v[2])
