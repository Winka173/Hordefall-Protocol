extends RefCounted
# Growth of Hive Territory: flesh, bone and eggs. `b` is the builder in
# area_build.gd, `b.plan` keeps the layers of growth, see layer(). Local x runs
# right and z towards the camera at a yaw of 0, metres everywhere.
const Geo=preload("res://old/geometry.gd")
const K=preload("res://old/landmark_parts.gd")
const Kit=preload("res://old/area_fort_kit.gd")
const M=preload("res://old/area_modern.gd")
const FLESH=["7a4046","6b373d","8a4c4c"]
const HIDE=["4f2a31","5b2f36","47262e"]
const BONE=["c9b88f","b7a382","d3c49e"]
const PALE="a5665a"
const LIME="c3cf5c"
const AMBER="e0a052"
const EMBER="e2683c"

static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func hash_(a,c):return fposmod(sin(a*12.9898+c*78.233)*43758.5453,1.)
static func side(a):return atan2(cos(a),sin(a))
static func pts(list):return list.map(func(q):return q if q is Vector2 else Vector2(q[0],q[1]))

# Growth has a skin of its own and what glows needs no lamp to be seen, so each
# square of the map gets two more meshes: [growth, glow].
static func layer(b,p):
	var key=Vector2i((p/32.).floor())
	if not b.plan.layers.has(key):b.plan.layers[key]=[Geo.new(),Geo.new()]
	return b.plan.layers[key]
static func flesh(b,p,yaw=0.,y=0.):
	var g=layer(b,p)[0]
	g.at(Vector3(p.x,b.area.height(p)+y,p.y),yaw)
	return g
static func glow(b,p,yaw=0.,y=0.):
	var g=layer(b,p)[1]
	g.at(Vector3(p.x,b.area.height(p)+y,p.y),yaw)
	return g
static func seal(b):
	for key in b.plan.layers:
		var v=b.plan.layers[key]
		if v[0].filled():v[0].build(b.arena,Geo.Paint.GROWTH)
		if v[1].filled():
			var node=v[1].build(b.arena)
			node.material_override=M.lit()
			node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	b.plan.layers.clear()
	b.plan.stamps.clear()
# After dark a pool of light, see "glow" in air.gd: colour, height, reach.
static func light(b,p,tint=LIME,high=1.2,reach=4.4):b.arena.fixtures.append(["glow",p,0.,[tint,high,reach]])

# What repeats is drawn once and copied at any size.
static func lay(b,key,draw,p,yaw=0.,k=1.,y=0.):
	if not b.plan.stamps.has(key):
		var s=[Geo.new(),Geo.new()]
		draw.call(s[0],s[1])
		if Geo.lazy:   # two workers must not draw it at once, see geometry.gd
			for g in s:
				if g.filled():g.dispatch()
		b.plan.stamps[key]=s
	var s=b.plan.stamps[key]
	var t=Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*k),Vector3(p.x,b.area.height(p)+y,p.y))
	var l=layer(b,p)
	l[0].copy(t,s[0])
	if s[1].filled():l[1].copy(t,s[1])

# A limb through points, thick to thin, two tones by turns.
static func limb(g,points,from,to,tint,other,sides=8):
	var n=points.size()-1
	for i in n:
		var r=lerpf(from,to,float(i)/n)
		g.rod(points[i],points[i+1],r,other if i%3==2 else tint,lerpf(from,to,float(i+1)/n)/r,sides)

static func fits(b,p,half,yaw=0.,margin=.2,road=.4):return b.area.inside(p) and b.area.road_gap(p)>road+maxf(half.x,half.y)*.6 and b.open(p,[half.x,half.y],yaw,margin)

# ---- small growth ----------------------------------------------------------
static func egg(g,l,n):
	var h=1.05+.3*sin(n*2.)
	g.loft([[0,.5,.5,0],[h*.22,.86,.84,0],[h*.6,.8,.78,.03],[h*.86,.5,.48,.05],[h,.2,.2,.06]],["b79a78","a98468","bfa884"][n%3],9)
	for i in 4:
		var a=i*TAU/4.+n
		limb(g,[Vector3(cos(a)*.7,.02,sin(a)*.7),Vector3(cos(a)*.44,.3*h,sin(a)*.44),Vector3(cos(a+.3)*.36,.72*h,sin(a+.3)*.36+.03)],.075,.03,FLESH[1],FLESH[0],5)
	l.solid(Vector3(0,h*.97,.06),Vector3(.22,.12,.22),LIME,.6,Vector3.ZERO,7)
	if n%3==1:l.solid(Vector3(.1,h*.52,.37),Vector3(.26,.4,.14),"a9b44e",.6,Vector3(.1,0,0),7)
static func husk(g,_l,n):
	# Hatched: the shell stands open in petals.
	for i in 5:
		var a=i*TAU/5.+n
		g.solid(Vector3(cos(a)*.42,.34,sin(a)*.42),Vector3(.5,.7+.16*sin(i*3.),.09),["a98468","8f6f58"][i%2],.35,Vector3(-.5,side(a),0),5)
	g.solid(Vector3(0,.06,0),Vector3(1.,.1,1.),"3d2127",.8,Vector3.ZERO,9)

# A nest of eggs on a wet bed. Whoever wants through walks around it.
static func clutch(b,p,n,step=.95,hatched=.2):
	var r=step*sqrt(n)
	bed(b,p,Vector2(r+1.,r+.8),n)
	var any=false
	for k in n:
		var q=p+Vector2.from_angle(k*2.4)*step*sqrt(k+.3)
		if not b.open(q,[.3,.3],0.,.05) or b.area.road_gap(q)<.5:continue
		var h=hash_(q.x,q.y)
		var open_=h<hatched
		lay(b,"%s %d"%["husk" if open_ else "egg",int(h*97.)%3],(func(g,l):husk(g,l,int(h*97.)%3)) if open_ else (func(g,l):egg(g,l,int(h*97.)%3)),q,h*TAU,.78+.5*hash_(q.y,q.x))
		if not open_:b.low(q,0.,Vector2(.3,.3))
		any=true
	if any and n>5:light(b,p,LIME,1.,3.2+r*.5)

# Creep on the ground: lobes over lobes, knots and threads that run out of it.
# Lies flat, stops nobody.
static func bed(b,p,half,n=0,tint=HIDE[0],high=.05):
	var g=flesh(b,p,n*1.3)
	var big=half.x+half.y>5.
	for j in 7 if big else 3:
		var a=j*2.4+n
		var q=Vector3(cos(a)*half.x*.17*sqrt(j*2.),0,sin(a)*half.y*.17*sqrt(j*2.))
		var k=.62-.05*j
		g.solid(q+Vector3(0,high*(.5-.04*j),0),Vector3(half.x*2.*k,high*(1.+.12*j),half.y*2.*k),(HIDE+FLESH)[(j*2+n)%6] if j else tint,.8,Vector3(0,a,0),9)
	if not big:return
	for i in 9:
		var a=i*TAU/9.+.4*sin(i*3.+n)
		var v=Vector3(cos(a)*half.x,0,sin(a)*half.y)
		var s=Vector3(-v.z,0,v.x)*.16*sin(i*2.+n)
		g.rod(v*.35+Vector3(0,high,0),v*.72+s+Vector3(0,high,0),.13,FLESH[i%3],.75,5)
		g.rod(v*.72+s+Vector3(0,high,0),v*(1.05+.2*sin(i*4.+n))-s*.6,.1,FLESH[i%3],.25,5)
	for i in 6:
		var a=i*2.4+n
		g.solid(Vector3(cos(a)*half.x*.13*sqrt(i*3.),high+.06,sin(a)*half.y*.13*sqrt(i*3.)),Vector3(.6+.35*sin(i*2.),.3,.5),FLESH[i%3],.5,Vector3(0,a,0),7)

# Hollow stalks like a coral. One walks right through them.
static func polyps(b,p,r,n=0):
	for k in int(r*r*2.4):
		var q=p+Vector2.from_angle(k*2.4)*sqrt(k+.4)*.62
		if b.area.road_gap(q)<.3 or not b.open(q,[.15,.15],0.,.05) or not b.area.inside(q):continue
		var h=hash_(q.x,q.y)
		lay(b,"polyp %d"%(int(h*31.)%4),func(g,l):
			var m=int(h*31.)%4
			for i in 3:
				var a=i*2.1+m
				var at_=Vector3(cos(a)*.17,0,sin(a)*.17)
				var tall=.34+.16*((i+m)%3)
				g.rod(at_,at_+Vector3(.05*cos(a),tall,.05*sin(a)),.085,["8a4c4c","9a6054",PALE][(i+m)%3],1.35,6)
				l.solid(at_+Vector3(.05*cos(a),tall+.005,.05*sin(a)),Vector3(.13,.02,.13),["d58a72","c98f5a"][(i+m)%2],1.,Vector3.ZERO,6),q,h*TAU,.8+.7*hash_(q.y,k+n))

# Creeper crossing the ground, low enough to step over.
static func root(b,a,c,r=.16,n=0):
	var way=a.direction_to(c)
	var count=maxi(2,int(a.distance_to(c)/1.1))
	var last=null
	for i in count+1:
		var u=float(i)/count
		var q=a.lerp(c,u)+way.orthogonal()*(.45*sin(u*7.+n)+.2*sin(u*17.+n))
		var g=flesh(b,q)
		var e=Vector3(0,.05+.07*absf(sin(i*1.3+n)),0)
		if last!=null:g.rod(Vector3(last.x-q.x,.06+.07*absf(sin((i-1)*1.3+n)),last.y-q.y),e,r*(1.-.75*u),FLESH[(i+n)%2],.92,6)
		last=q

# ---- veins -------------------------------------------------------------------
# A vein as thick as a man, half sunk in the ground. It dives under roads and
# under the gaps [metres, width] named by the plan.
static func vein(b,points,r=.6,gaps=[],n=0):
	# Bent like something that grew: smoothed, then swayed a little.
	var line=load("res://old/area.gd").smooth(pts(points))
	var run=0.
	var next=.75
	var solid=[]
	var i=0
	for q in line.size()-1:
		var a=line[q]
		var c=line[q+1]
		var long=a.distance_to(c)
		while next<run+long:
			var x=next
			next+=1.5
			i+=1
			var way=a.direction_to(c)
			var sway=1.1*sin(x*.23+n*1.7)
			var p=a.lerp(c,(x-run)/long)+way.orthogonal()*sway
			var yaw=-way.angle()-atan(1.1*.23*cos(x*.23+n*1.7))
			var w=1.56
			if gaps.any(func(v):return absf(x-v[0])<v[1]*.5) or b.area.road_gap(p)<r+.5 or not b.open(p,[w*.4,r*.7],yaw,.05):continue
			var h=hash_(p.x,p.y)
			var fat=r*(1.+.16*sin(x*.9+n))
			var g=flesh(b,p,yaw)
			g.rod(Vector3(-w*.58,r*(1.+.16*sin((x-.75)*.9+n))*.34,0),Vector3(w*.58,fat*.34,0),fat,FLESH[i%2],1.,10)
			if i%2==0:g.rod(Vector3(-.1,fat*.36,0),Vector3(.12,fat*.36,0),fat*1.1,PALE if h>.5 else HIDE[1],1.,10)
			for s in [-1,1]:g.solid(Vector3(sin(h*9.)*.4,.08,s*fat*1.05),Vector3(w*1.1,.3,.6),HIDE[i%3],.4,Vector3(0,h,0),7)
			if h>.72:g.rod(Vector3(0,fat*1.1,0),Vector3(.2,fat*1.1+.5,.1),.06,PALE,.3,5)
			# Thin feeders run off into the ground on either side.
			if h>.3 and h<.62:
				var s=1. if i%2 else -1.
				limb(g,[Vector3(0,fat*.5,s*fat*.7),Vector3(.5,.22,s*(fat+.9)),Vector3(1.3+h,.12,s*(fat+1.7+h)),Vector3(1.5+h*2.,-.05,s*(fat+2.9+h*2.))],.2,.05,FLESH[i%2],PALE,5)
			if h<.13:
				glow(b,p,yaw).solid(Vector3(.1,fat*1.15,.2),Vector3(.5,.26,.42),AMBER,.6,Vector3(.3,0,0),8)
				if h<.06:light(b,p,AMBER,1.,3.4)
			solid.append([p,yaw,Vector2(w*.5+.05,fat*.9)])
		run+=long
	for v in solid:b.low(v[0],v[1],v[2])

# A limb that leaps over a road or an alley, footed on both sides.
static func arch(b,a,c,high,r=.7,bone=false,n=0):
	var way=a.direction_to(c)
	for q in [a,c]:
		if not b.open(q,[r,r],0.,.1):
			b.missed.append(["arch",q])
			return
	var mid=(a+c)*.5
	var yaw=-way.angle()
	var half=a.distance_to(c)*.5
	var points=[]
	for i in 13:
		var t=i/12.*2.-1.
		points.append(Vector3(t*half,high*pow(maxf(0.,1.-t*t),.62)-.2,.5*sin(t*4.+n)))
	for i in 12:
		var u=absf((i+.5)/12.*2.-1.)
		var q=off(mid,yaw,(points[i].x+points[i+1].x)*.5,0)
		var g=flesh(b,q,yaw)
		var o=Vector3((points[i].x+points[i+1].x)*.5,0,0)
		var thick=r*(.55+.5*u*u)
		var tint=(BONE[i%3] if bone else FLESH[i%2])
		g.rod(points[i]-o,points[i+1]-o,thick,tint,1.,10)
		g.rod((points[i]-o).lerp(points[i+1]-o,.42),(points[i]-o).lerp(points[i+1]-o,.55),thick*1.13,FLESH[1] if bone else PALE,1.,10)
		if u<.72 and i%2==n%2:
			# Strings of slime and a sac hang from it.
			var low=points[i]-o
			g.rod(low,low+Vector3(.1*sin(i*2.),-1.-.7*absf(sin(i*3.)),0),.05,PALE,.3,5)
			if i%4==0:
				g.solid(low+Vector3(0,-thick-.25,0),Vector3(.6,.8,.6),"9a5a50",.6,Vector3(PI,0,0),8)
				glow(b,q,yaw).solid(low+Vector3(0,-thick-.62,0),Vector3(.3,.16,.3),AMBER,.6,Vector3(PI,0,0),7)
		if bone and i%3==1:g.solid((points[i]+points[i+1])*.5-o+Vector3(0,thick,0),Vector3(.24,.9,.24),BONE[2],.05,Vector3(0,0,-signf(points[i].x)*.4),5)
	for q in [a,c]:
		var g=flesh(b,q,n)
		for i in 5:g.solid(Vector3(cos(i*1.3)*r*1.1,.2,sin(i*1.3)*r*1.1),Vector3(r*1.5,.6,r*1.3),HIDE[i%3],.45,Vector3(0,i,0),7)
		b.wall(q,yaw,Vector2(r*1.1,r*1.1))
	light(b,mid,AMBER,high*.7,4.2)

# Skin grown between two posts of bone, torn in places.
static func skin(b,a,c,high=2.7,n=0):
	var span=a.distance_to(c)
	var yaw=-a.direction_to(c).angle()
	var mid=(a+c)*.5
	if b.area.road_gap(mid)<.7 or not b.open(mid,[span*.5-.2,.25],yaw,.05):
		b.missed.append(["skin",mid])
		return
	var g=flesh(b,mid,yaw)
	for s in [-1,1]:
		limb(g,[Vector3(s*span*.5,0,0),Vector3(s*(span*.5+.18),high*.5,.1),Vector3(s*(span*.5-.05),high+.3,-.1)],.17,.05,BONE[0],BONE[1],6)
	var count=maxi(3,int(span/.8))
	for i in count:
		var row=[]
		for e in 2:
			var u=float(i+e)/count
			var sag=.5*high*(1.-pow(absf(u*2.-1.),1.6))*.75
			row.append([Vector3((u-.5)*span,high-sag,.12*sin(u*9.+n)),Vector3((u-.5)*span,.06+.12*absf(sin((i+e)*2.+n)),.2*sin(u*5.+n))])
		if (i*3+n)%7==4:continue
		var tint=Color(["9c5f57","8f5450","a86d60"][i%3])
		for s in [0,1]:
			var q=[row[0][0],row[1][0],row[1][1],row[0][1]] if s==0 else [row[1][0],row[0][0],row[0][1],row[1][1]]
			g.tri(g.frame*q[0],g.frame*q[1],g.frame*q[2],tint.darkened(.1*s))
			g.tri(g.frame*q[0],g.frame*q[2],g.frame*q[3],tint.darkened(.1*s))
		if i%2:g.rod(row[0][0],row[0][1],.035,FLESH[1],.7,4)
	b.low(mid,yaw,Vector2(span*.5,.16))

# ---- towers of the colony ----------------------------------------------------
# Built by many small mouths, like a termite hill: holes, spouts, a glow inside.
static func mound(b,p,r,h,n=0,burnt=false):
	if not b.open(p,[r*.8,r*.8],0.,.1) or b.area.road_gap(p)<r*.7:
		b.missed.append(["mound",p])
		return
	var g=flesh(b,p,n)
	var skin_=["3b3230","332b2a","463b36"] if burnt else ["7d5a4c","70493f","8a6856"]
	for k in 3:
		var a=k*2.1+n
		var s=[1.,.62,.46][k]
		var o=Vector3(cos(a),0,sin(a))*r*[0.,.55,.62][k]
		var tall=h*[1.,.6,.42][k]
		var rings=[]
		for j in 7:
			var u=j/6.
			var w=r*2.*s*(lerpf(1.,.16,pow(u,.72))+.09*sin(j*2.3+n+k))
			rings.append([u*tall,w,w*.94,o.z+.12*r*sin(j*1.4+n),o.x+.12*r*cos(j*1.7+n)])
		g.loft(rings,skin_[k],10)
		for j in 5:
			var u=.16+.15*j
			var w=r*s*lerpf(1.,.16,pow(u,.72))
			var t=j*2.2+n+k
			var q=o+Vector3(cos(t)*w*.96,u*tall,sin(t)*w*.92)
			g.solid(q,Vector3(.5*s+.16,.5*s+.16,.24),HIDE[0] if not burnt else "1d1918",.7,Vector3(0,side(t),0),8)
			if not burnt and (j+k)%2==0:layer(b,p)[1].at(Vector3(p.x,b.area.height(p),p.y),n)
			if not burnt and (j+k)%2==0:layer(b,p)[1].solid(q+Vector3(cos(t),0,sin(t))*.1,Vector3(.24*s+.1,.24*s+.1,.12),AMBER,.7,Vector3(0,side(t),0),7)
	for i in 7:
		var a=i*.9+n
		g.solid(Vector3(cos(a)*r*1.02,.16,sin(a)*r*.98),Vector3(r*.8,.5,r*.6),(HIDE if not burnt else skin_)[i%3],.4,Vector3(0,-a,0),7)
	if not burnt:light(b,p+Vector2(0,r),AMBER,h*.4,4.)
	b.wall(p,0.,Vector2(r*.86,r*.6))
	b.wall(p,0.,Vector2(r*.6,r*.86))

# Bone thorns in a sheaf.
static func spires(b,p,h,n=0,count=5):
	if not b.open(p,[.7,.7],0.,.15) or b.area.road_gap(p)<1.1:
		b.missed.append(["spires",p])
		return
	var g=flesh(b,p,n)
	for i in count:
		var a=i*TAU/count+n
		var tall=h*(1. if i==0 else .35+.4*absf(sin(i*2.+n)))
		var o=Vector3(cos(a),0,sin(a))*(0. if i==0 else .55+.05*h)
		var lean=Vector3(cos(a),0,sin(a))*tall*(.06 if i==0 else .22)
		limb(g,[o,o+lean*.4+Vector3(0,tall*.4,0),o+lean*.9+Vector3(0,tall*.76,0),o+lean*1.5+Vector3(0,tall,0)],.13+.055*tall,.03,BONE[i%3],BONE[(i+1)%3],7)
		g.solid(o+Vector3(0,.12,0),Vector3(.9,.4,.8),FLESH[i%3],.5,Vector3(0,a,0),7)
	b.wall(p,0.,Vector2(.62,.62))

# The ribs of something that lay here before the colony did. One runs through.
static func cage(b,p,yaw,n,wide,high):
	for i in n:
		var u=float(i)/maxi(1,n-1)
		var big=.62+.38*sin(PI*clampf(u*.9+.12,0.,1.))
		for s in [-1,1]:
			var q=off(p,yaw,(i-(n-1)*.5)*3.1,s*wide*.5*big)
			if not b.open(q,[.35,.35],yaw,.05) or b.area.road_gap(q)<.6 or not b.area.inside(q):continue
			var g=flesh(b,q,yaw)
			var broken=hash_(q.x,q.y)<.24
			var points=[]
			for j in 8:
				var t=j/7.
				if broken and t>.5:break
				points.append(Vector3(.25*sin(t*3.+i),high*big*sin(t*1.5),s*wide*big*(.13*sin(t*PI)-.46*t*t)))
			limb(g,points,.34*big,.10,BONE[i%3],BONE[(i+1)%3],8)
			g.solid(Vector3(0,.12,s*.1),Vector3(1.1,.5,.9),"8f7a5c",.45,Vector3(0,i,0),7)
			b.wall(q,yaw,Vector2(.36,.36))
	for i in n*2:
		# The spine has sunk into the ground beside the lane.
		var q=off(p,yaw,(i-(n*2-1)*.5)*1.55,wide*.5+1.3)
		if not b.open(q,[.5,.5],yaw,.05) or b.area.road_gap(q)<.8 or not b.area.inside(q):continue
		var g=flesh(b,q,yaw)
		g.solid(Vector3(0,.22,0),Vector3(1.05,.62,.8),BONE[i%3],.7,Vector3(.1*sin(i),0,0),8)
		g.solid(Vector3(0,.7,.1),Vector3(.2,.7,.5),BONE[(i+1)%3],.2,Vector3(.4,0,0),5)
		b.low(q,yaw,Vector2(.6,.4))

static func skull(b,p,yaw,k=1.):
	if not b.open(p,[1.8*k,1.5*k],yaw,.1):
		b.missed.append(["skull",p])
		return
	var g=flesh(b,p,yaw)
	g.loft([[0,2.2*k,2.4*k,-.4*k],[.7*k,2.9*k,3.*k,-.5*k],[1.5*k,2.7*k,2.8*k,-.6*k],[2.1*k,1.8*k,1.9*k,-.7*k],[2.35*k,.7*k,.8*k,-.7*k]],BONE[0],11)
	g.solid(Vector3(0,.62*k,1.35*k),Vector3(1.5*k,1.1*k,1.9*k),BONE[1],.72,Vector3(.12,0,0),8)
	for s in [-1,1]:
		g.solid(Vector3(s*.78*k,1.15*k,.72*k),Vector3(.8*k,.7*k,.5*k),"2c1b1e",.8,Vector3(.2,s*.5,0),8)
		g.solid(Vector3(s*.2*k,.85*k,2.2*k),Vector3(.2*k,.34*k,.2*k),"2c1b1e",.6,Vector3.ZERO,6)
		limb(g,[Vector3(s*1.2*k,1.7*k,-.6*k),Vector3(s*2.1*k,2.2*k,-.2*k),Vector3(s*2.5*k,2.*k,.9*k),Vector3(s*2.2*k,1.8*k,1.7*k)],.3*k,.05,BONE[2],BONE[1],7)
	for i in 7:g.solid(Vector3((i-3)*.2*k,.16*k,2.2*k),Vector3(.16*k,.4*k,.18*k),BONE[2],.2,Vector3(PI,0,0),5)
	b.wall(p,yaw,Vector2(1.5*k,1.6*k))

# ---- the orchard ---------------------------------------------------------------
# A dead fruit tree with people wound up in it.
static func gallows(b,p,n):
	if not fits(b,p,Vector2(.4,.4),0.,.6,.8):return
	lay(b,"gallows %d"%(n%4),func(g,l):
		limb(g,[Vector3.ZERO,Vector3(.1,1.1,0),Vector3(-.08,2.1,.05)],.24,.16,"54433a","4a3b34",7)
		for i in 6:
			var a=i*TAU/6.+n
			var d=Vector3(cos(a),0,sin(a)*.8)
			var tip=d*1.9+Vector3(0,3.2+.4*sin(i*2.+n),0)
			limb(g,[Vector3(-.08,1.9+.05*i,.05),d*1.+Vector3(0,2.8,0),tip,tip+d*.6+Vector3(0,.4,0)],.12,.03,"54433a","5f4d42",5)
			g.rod(d+Vector3(0,2.8,0),d.rotated(Vector3.UP,.7)*1.5+Vector3(0,3.7,0),.05,"4a3b34",.3,4)
			if (i+n)%2:continue
			g.rod(tip,tip-Vector3(0,.5,0),.035,PALE,1.,4)
			var c=tip-Vector3(0,.5,0)
			var old=g.frame
			g.frame=old*Transform3D(Basis(),c-Vector3(0,1.75,0))
			g.loft([[0,.2,.2,0],[.3,.46,.44,0],[.9,.66,.6,.02],[1.4,.56,.5,.02],[1.75,.14,.14,0]],["bfae88","ad9a78"][i%2],8)
			for j in 4:K.ring(g,Vector3(0,.35+j*.34,0),.31-.03*absf(j-1.4),.025,"d8cba6",8,Vector3(.2*sin(j*2.),1,.1).normalized(),0.,TAU,4)
			g.frame=old
			if (i+n)%4==0:l.solid(c-Vector3(0,1.,-.3),Vector3(.2,.3,.08),LIME,.6,Vector3.ZERO,6),p,n*1.7,.92+.2*hash_(p.x,p.y))
	b.wall(p,0.,Vector2(.24,.24))
	if n%3==0:light(b,p,LIME,1.8,3.4)

# ---- the maw ---------------------------------------------------------------------
# The square of the town has sunk. Ribs of bone close over the pit, tall behind
# it and broken off in front, so the ground inside stays in sight.
static func maw(b,c,r):
	var n=15
	var last=null
	for i in n+1:
		var a=i*TAU/n+.21
		var d=Vector2.from_angle(a)
		var back_=smoothstep(.55,-.5,d.y)
		var high=lerpf(2.3,14.5,back_)*(.86+.14*sin(i*2.7))
		var cut=lerpf(.34,1.,back_)
		var q=c+d*r
		var line=[]
		if i<n:
			var g=flesh(b,q)
			for j in 11:
				var t=j/10.*cut
				var out=r+2.4*sin(t*PI)-r*.86*pow(t,2.3)
				line.append(Vector3(d.x*(out-r),lerpf(high/cut*.2,high/cut,1.)*sin(t*1.5)-.3,d.y*(out-r)))
			limb(g,line,1.05*(.7+.3*back_),.16 if cut>.9 else .5,BONE[i%3],BONE[(i+1)%3],9)
			for j in [1,2,3]:
				if j<line.size():g.solid(line[j],Vector3.ONE*(2.3-.4*j)*(.7+.3*back_),FLESH[j%3],.7,Vector3(j,a,0),8)
			for j in range(3,9,2):
				if cut>.6:g.solid(line[j]+Vector3(d.x,.2,d.y)*.7,Vector3(.35,1.3-.08*j,.35),BONE[2],.04,Vector3(d.y,0,-d.x)*.9,5)
			for k in 4:g.solid(Vector3(cos(k*1.6)*1.2,.2,sin(k*1.6)*1.1),Vector3(1.9,.8,1.5),HIDE[k%3],.4,Vector3(0,k+i,0),7)
			b.wall(q,side(a),Vector2(1.05,1.05))
			if last!=null and back_>.5 and last[1]>.5 and i%4!=2:
				# Torn skin between neighbours, above head height.
				for j in range(3,8):
					if (j*2+i)%5==0:continue
					var e=[last[0][j]+Vector3(last[2].x-q.x,0,last[2].y-q.y),last[0][j+1]+Vector3(last[2].x-q.x,0,last[2].y-q.y),line[j+1],line[j]]
					for s in 2:
						var v=e if s==0 else [e[1],e[0],e[3],e[2]]
						g.tri(g.frame*v[0],g.frame*v[1],g.frame*v[2],Color("8f5450").darkened(.05*(j%3)))
						g.tri(g.frame*v[0],g.frame*v[2],g.frame*v[3],Color("8f5450").darkened(.05*(j%3)))
			last=[line,back_,q]
	# The throat.
	var g=flesh(b,c)
	for k in 18:
		var a=k*TAU/18.
		var e=(k+1)*TAU/18.
		var fat=1.05+.18*sin(k*2.3)
		g.rod(Vector3(cos(a)*4.7,.45,sin(a)*4.3),Vector3(cos(e)*4.7,.45,sin(e)*4.3),fat,FLESH[k%2],1.,9)
		g.rod(Vector3(cos(a)*3.5,.62,sin(a)*3.2),Vector3(cos(e)*3.5,.62,sin(e)*3.2),fat*.62,PALE,1.,8)
		limb(g,[Vector3(cos(a)*3.6,.9,sin(a)*3.3),Vector3(cos(a)*3.2,1.9,sin(a)*2.9),Vector3(cos(a)*2.2,2.2+.4*sin(k*3.),sin(a)*2.)],.26,.03,BONE[k%3],BONE[2],6)
	g.solid(Vector3(0,.5,0),Vector3(6.4,.1,5.8),"2a1418",1.,Vector3.ZERO,18)
	var l=glow(b,c)
	l.solid(Vector3(0,.62,0),Vector3(4.6,.06,4.1),EMBER,.8,Vector3.ZERO,16)
	l.solid(Vector3(.2,.7,.1),Vector3(2.6,.06,2.2),"f0a45a",.7,Vector3.ZERO,12)
	light(b,c,EMBER,1.6,6.5)
	b.wall(c,0.,Vector2(5.,3.6))
	b.wall(c,0.,Vector2(3.6,4.8))
	for k in 12:
		# Tongues lie up the slope.
		var a=k*TAU/12.+.3
		if k%3==1:continue
		var from=c+Vector2.from_angle(a)*5.6
		root(b,from,c+Vector2.from_angle(a+.14*sin(k*2.))*(9.5+2.5*sin(k*3.)),.42,k)

# ---- what the town was ---------------------------------------------------------------
# The church lost its nave to the pit. The tower leans, held up by the growth.
static func steeple(b,p,yaw):
	var g=Kit.shed(b,p,yaw)
	var lean=Vector3(.07,0,.13)
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(lean),Vector3.ZERO)
	for j in 5:g.box(Vector3(0,1.+j*2.,0),Vector3(4.6-.12*j,2.02,4.4-.12*j),["8f8478","857a6e","978b7e"][j%3])
	for j in 3:g.box(Vector3(0,2.+j*3.2,0),Vector3(4.9-.1*j,.24,4.7-.1*j),"a59a88")
	for s in [-1,1]:
		for e in [-1,1]:g.box(Vector3(s*2.2,3.4,e*2.1),Vector3(.7,6.8,.7),"7b7066")
	g.box(Vector3(0,1.5,2.26),Vector3(1.7,2.9,.16),"3a2c26")
	g.box(Vector3(0,3.2,2.3),Vector3(2.2,.3,.3),"a59a88")
	for s in [-1,1]:
		g.box(Vector3(s*.7,8.2,2.05),Vector3(.8,1.9,.2),"1f1a1c")
		g.box(Vector3(s*2.12,8.2,0),Vector3(.2,1.9,1.6),"1f1a1c")
	g.solid(Vector3(0,5.6,2.22),Vector3(1.7,.14,1.7),"d0c6ae",1.,Vector3(PI*.5,0,0),14)
	g.box(Vector3(.1,5.8,2.33),Vector3(.09,.7,.05),"2a2625",Vector3(0,0,.5))
	g.solid(Vector3(0,13.,0),Vector3(4.6,6.,4.4),"51565a",.03,Vector3.ZERO,8)
	for s in 4:g.solid(Vector3(cos(s*PI*.5+.8)*1.9,10.9,sin(s*PI*.5+.8)*1.8),Vector3(.7,1.7,.7),"7b7066",.05,Vector3.ZERO,4)
	g.rod(Vector3(0,15.8,0),Vector3(0,17.4,0),.07,"8a7d5c",1.,5)
	g.box(Vector3(0,16.9,0),Vector3(.9,.1,.1),"8a7d5c")
	g.frame=old
	var f=flesh(b,p,yaw)
	# One root winds around it to the top.
	var line=[]
	for j in 22:
		var u=j/21.
		var a=u*8.5+.6
		var k=lerpf(3.3,1.6,u)
		line.append(Vector3(cos(a)*k+u*1.6,u*13.,sin(a)*k*.96-u*.7+1.4*u))
	limb(f,line,.62,.16,FLESH[0],FLESH[1],8)
	for j in range(2,20,3):
		f.solid(line[j]*1.02,Vector3(.8,.7,.8),HIDE[j%3],.6,Vector3(j,0,j),7)
		if j%2:glow(b,p,yaw).solid(line[j]*1.05+Vector3(0,.35,0),Vector3(.4,.36,.4),AMBER,.6,Vector3.ZERO,7)
	for i in 6:
		var a=i*TAU/6.+.3
		limb(f,[Vector3(cos(a)*5.6,-.1,sin(a)*4.9),Vector3(cos(a)*4.1,.9,sin(a)*3.7),Vector3(cos(a)*2.7,3.1+.6*sin(i*2.),sin(a)*2.6)],.5,.2,FLESH[i%2],PALE,8)
	b.wall(p,yaw,Vector2(2.7,2.6))
	light(b,p+Vector2(0,3.),AMBER,3.,5.)

# Pews, an altar and the wall that is left of the nave.
static func nave(b,p,yaw,half):
	for i in int(half.x*1.1):
		for j in int(half.y*1.1):
			var q=off(p,yaw,((i+.5)/int(half.x*1.1)*2.-1.)*half.x,((j+.5)/int(half.y*1.1)*2.-1.)*half.y)
			var h=hash_(q.x,q.y)
			if h<.12:continue
			Kit.flat(b,q,yaw).box(Vector3(0,.012,0),Vector3(half.x*2./int(half.x*1.1)-.05,.05,half.y*2./int(half.y*1.1)-.05),Color("8b8174" if (i+j)%2 else "6f655c").darkened(h*.2))
	b.ruin(p,yaw,Vector2(half.x,-half.y),-half,[.5],Color("8f8478"),4.4,1.6)
	b.ruin(p,yaw,-half,Vector2(-half.x,half.y),[.5],Color("8f8478"),3.6,1.5)
	b.ruin(p,yaw,half,Vector2(half.x,-half.y),[.4],Color("8f8478"),3.6,1.5)
	b.ruin(p,yaw,Vector2(-half.x,half.y),half,[.2,.5,.8],Color("8f8478"),3.,1.9)
	for i in 5:
		for s in [-1,1]:
			var q=off(p,yaw,(i-2.4)*1.9+1.,s*half.y*.45)
			var h=hash_(q.x,q.y)
			if h<.18 or not b.open(q,[.4,1.2],yaw,.1):continue
			var g=Kit.shed(b,q,yaw+(h-.5)*.4)
			g.box(Vector3(0,.42,0),Vector3(.5,.08,2.5),"6b4d38")
			g.box(Vector3(.26,.75,0),Vector3(.08,.7,2.5),"5f4331")
			for e in [-1,1]:g.box(Vector3(0,.4,e*1.2),Vector3(.55,.8,.09),"5a4030")
			b.low(q,yaw,Vector2(.35,1.25))
	var g=Kit.flat(b,off(p,yaw,-half.x+1.6,0),yaw)
	g.box(Vector3(0,.5,0),Vector3(.9,1.,2.2),"a59a88")
	g.box(Vector3(0,1.03,0),Vector3(1.2,.1,2.6),"bdb39f")
	b.low(off(p,yaw,-half.x+1.6,0),yaw,Vector2(.6,1.3))
	clutch(b,off(p,yaw,half.x-2.,half.y-1.8),7,.8,.4)

# Growth that has hold of a house: limbs against its flanks, never in the door.
static func clasp(b,h):
	var size=h[4].footprint*Vector2(3.75,2.8)
	var n=int(absf(h[0].x*3.+h[0].y))
	for v in [[-1,-.7],[1,-.7],[-1,.45],[1,.45],[-.5,-1.],[.5,-1.]]:
		n+=1
		if n%4==0:continue
		var flank=absf(v[0])>.9
		var out=Vector2(signf(v[0]),0) if flank else Vector2(0,-1)
		var foot=off(h[0],h[3],v[0]*size.x+out.x*1.7,v[1]*size.y+out.y*1.7)
		if not b.area.inside(foot) or b.area.road_gap(foot)<.7 or not b.open(foot,[.4,.4],0.,0.,true):continue
		var g=flesh(b,off(h[0],h[3],v[0]*size.x,v[1]*size.y),h[3])
		var d=Vector3(out.x,0,out.y)
		limb(g,[d*2.+Vector3(0,-.1,0),d*1.1+Vector3(.2*sin(n),.35,.2),d*.5+Vector3(0,1.4,.3*sin(n*2.)),d*.28+Vector3(.3*sin(n),2.7,0)],.36,.12,FLESH[n%2],FLESH[2],7)
		g.solid(d*.6+Vector3(0,.2,0),Vector3(1.5,.6,1.2),HIDE[n%3],.5,Vector3(0,n,0),7)
		if n%5==1:
			g.solid(d*.7+Vector3(.1,1.5,.2),Vector3(.7,.7,.7),"9a5a50",.7,Vector3.ZERO,8)
			glow(b,off(h[0],h[3],v[0]*size.x,v[1]*size.y),h[3]).solid(d*.85+Vector3(.1,1.55,.5),Vector3(.36,.36,.2),LIME,.7,Vector3.ZERO,7)

# The middle of every road stays free. A car set down there rolls to its edge.
static func park(b,v):
	var foot=Kit.Garage.FOOT[v[3]]
	var p=Vector2(v[0],v[1])
	if b.open(p,[foot.x,foot.y],deg_to_rad(v[2]),.1):return v
	for k in [0.,3.5,-3.5,7.,-7.]:
		var near=b.area.near_road(p)
		var side=near.dir.orthogonal()
		if (p-near.p).dot(side)<0.:side=-side
		var tilt=.16*sin(p.x)
		var yaw=atan2(near.dir.x,near.dir.y)+tilt
		for s in [1.,-1.]:
			var q=near.p+near.dir*k+side*s*(minf(near.half,2.4)+foot.x+.75)
			if b.area.inside(q) and b.open(q,[foot.x,foot.y],yaw,.1):return [q.x,q.y,rad_to_deg(yaw)]+v.slice(3)
	b.missed.append([v[3],p])
	return null

# A wreck the ground is closing over.
static func swallow(b,v,coat="6d6458"):
	v=park(b,v)
	if not v:return
	Kit.vehicle(b,v,coat)
	var p=Vector2(v[0],v[1])
	var yaw=deg_to_rad(v[2])
	var foot=Kit.Garage.FOOT[v[3]]
	var g=flesh(b,p,yaw)
	for i in 10:
		var a=i*TAU/10.+p.x
		var q=Vector3(cos(a)*foot.x*1.15,0,sin(a)*foot.y*1.05)
		g.solid(q+Vector3(0,.15,0),Vector3(1.3,.55+.3*sin(i*2.),1.),HIDE[i%3],.4,Vector3(0,-a,0),7)
		if i%3==0:limb(g,[q*1.5,q*1.05+Vector3(0,.7,0),q*.7+Vector3(0,1.5,0),q*.2+Vector3(0,1.75,.2)],.24,.07,FLESH[i%2],PALE,6)
	if int(p.x)%2:glow(b,p,yaw).solid(Vector3(foot.x*.6,1.5,foot.y*.4),Vector3(.5,.5,.5),LIME,.6,Vector3.ZERO,7)

# ---- the ferry -------------------------------------------------------------------------
# Still at its ramp, loaded with cars. The colony came ashore from its hold.
# r is the deck as a rectangle, the bow points at the quay.
static func ferry(b,r):
	var mid=r.get_center()
	for i in int(r.size.x/1.9):
		for j in int(r.size.y/2.4):
			var q=r.position+Vector2((i+.5)*r.size.x/int(r.size.x/1.9),(j+.5)*r.size.y/int(r.size.y/2.4))
			var h=hash_(q.x,q.y)
			Kit.metal(b,q).box(Vector3(0,-.02,0),Vector3(r.size.x/int(r.size.x/1.9)-.04,.08,r.size.y/int(r.size.y/2.4)-.04),Color("5d6664" if h>.24 else "6d5244").darkened(h*.14))
	for k in 3:Kit.paint(b,Vector2(r.position.x+r.size.x*(k+1)*.25,r.position.y+3.),Vector2(r.position.x+r.size.x*(k+1)*.25,r.end.y-2.),.16,Kit.YELLOW,.9,true)
	# Hull and bulwarks. The ones towards the camera are low.
	for s in [-1,1]:
		var x=mid.x+s*(r.size.x*.5+.35)
		for j in int(r.size.y/3.):
			var q=Vector2(x,r.position.y+(j+.5)*3.)
			var g=Kit.metal(b,q)
			g.box(Vector3(0,-1.2,0),Vector3(.8,2.5,3.),"33464e" if j%4 else "4e3a34")
			g.box(Vector3(0,.55,0),Vector3(.5,1.1,2.98),"c4beac" if j%5 else "8a6a55")
			g.box(Vector3(0,1.14,0),Vector3(.7,.1,3.),"8f3d2c")
			if j%2:g.box(Vector3(-s*.3,.5,0),Vector3(.12,.6,1.2),"b1833c")
		b.low(Vector2(x,mid.y),0.,Vector2(.4,r.size.y*.5))
	var g=Kit.metal(b,Vector2(mid.x,r.end.y+.4))
	g.box(Vector3(0,-1.2,0),Vector3(r.size.x+1.4,2.5,.8),"33464e")
	g.box(Vector3(0,.45,0),Vector3(r.size.x+1.4,.9,.5),"c4beac")
	g.box(Vector3(0,.95,0),Vector3(r.size.x+1.4,.1,.7),"8f3d2c")
	b.low(Vector2(mid.x,r.end.y+.4),0.,Vector2(r.size.x*.5,.4))
	# Bridge house outboard on the right, over the car deck only by a wing.
	var h=Vector2(r.end.x+2.9,mid.y-2.)
	g=Kit.metal(b,h)
	g.box(Vector3(0,-.9,0),Vector3(4.6,2.6,17.),"33464e")
	g.box(Vector3(0,1.9,0),Vector3(4.4,3.,16.),"cbc5b2")
	g.box(Vector3(0,3.5,0),Vector3(4.8,.2,16.4),"8f3d2c")
	g.box(Vector3(0,4.7,-3.),Vector3(4.,2.3,7.),"cbc5b2")
	g.box(Vector3(0,5.95,-3.),Vector3(4.6,.2,7.6),"7d8280")
	for k in 6:
		g.box(Vector3(-2.23,2.2,k*2.5-6.2),Vector3(.06,1.,1.3),"31464d")
		g.box(Vector3(2.23,2.2,k*2.5-6.2),Vector3(.06,1.,1.3),"31464d")
	for k in 3:
		g.box(Vector3((k-1)*1.2,2.2,8.03),Vector3(.8,.9,.06),"31464d")
		g.box(Vector3((k-1)*1.2,5.,.53),Vector3(1.05,1.,.06),"31464d")
	g.box(Vector3(0,4.9,-6.53),Vector3(3.6,1.1,.06),"31464d")
	g.solid(Vector3(0,5.,4.2),Vector3(2.2,3.2,2.6),"8f3d2c",.86,Vector3.ZERO,12)
	g.solid(Vector3(0,6.4,4.2),Vector3(2.,.5,2.4),"2a2625",.9,Vector3.ZERO,12)
	g.rod(Vector3(0,6.,-3.),Vector3(0,9.4,-3.),.1,"8f948c",.6,6)
	for y in [7.4,8.4]:g.box(Vector3(0,y,-3.),Vector3(2.2,.08,.08),"8f948c")
	for k in 3:g.rod(Vector3(2.5,3.,k*2.6-3.),Vector3(2.5,3.,k*2.6-1.6),.38,"b8562f",1.,9)
	# Ramp down onto the quay.
	g=Kit.metal(b,Vector2(mid.x,r.position.y-1.))
	g.box(Vector3(0,.04,0),Vector3(r.size.x-1.6,.12,3.6),"6f746f",Vector3(.02,0,0))
	for k in 7:g.box(Vector3(0,.12,k*.5-1.5),Vector3(r.size.x-1.8,.04,.09),"8f948c")
	for s in [-1,1]:
		g.box(Vector3(s*(r.size.x*.5-.1),1.8,.6),Vector3(.7,3.8,.9),"33464e")
		g.rod(Vector3(s*(r.size.x*.5-.4),3.5,.6),Vector3(s*(r.size.x*.5-1.1),.1,-1.6),.05,"2f2f2e",1.,4)
		b.wall(Vector2(mid.x+s*(r.size.x*.5-.1),r.position.y-.4),0.,Vector2(.4,.5))

# ---- edges --------------------------------------------------------------------------------
static func lump(g,l,n,tall):
	for i in 5:
		var h=tall*(.6+.4*absf(sin(i*2.1+n)))
		g.solid(Vector3((i-2)*.78,h*.42,.3*sin(i*3.+n)),Vector3(1.7,h,1.6+.4*sin(i+n)),(FLESH+HIDE)[(i*2+n)%6],.5,Vector3(.1*sin(i*2.),i+n,.12*sin(i*3.)),8)
	limb(g,[Vector3(-1.7,.2,.7),Vector3(-.6,tall*.5,.8),Vector3(.5,tall*.62,.7),Vector3(1.7,.3,.8)],.22,.16,PALE,FLESH[1],6)
	for i in 2:g.solid(Vector3(i*1.7-.9,tall*.95,-.2),Vector3(.34,tall*.9,.34),BONE[i],.04,Vector3(.2*sin(n+i),0,.3-.6*i),6)
	if n%3==0:l.solid(Vector3(.5,tall*.55,.95),Vector3(.44,.44,.24),AMBER,.7,Vector3.ZERO,7)

static func edge(b):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if b.area.inside((a+c)*.5+out*2.):out=-out
		if b.wet((a+c)*.5+out*2.5):continue
		var span=a.distance_to(c)
		var yaw=-way.angle() if out.y<0. else -way.angle()+PI
		var n=maxi(1,roundi(span/3.1))
		for k in n:
			var p=a+way*(k+.5)*span/n+out*.8
			if b.area.road_gap(p)<1.6 or b.area.inside(p) or b.wet(p):continue
			var v=int(hash_(p.x,p.y)*99.)%4
			# Low on the near side, or it would hide the ground behind it.
			var tall=1.1 if out.y>.3 else 2.3
			lay(b,"lump %d %.1f"%[v,tall],func(g,l):lump(g,l,v,tall),p,yaw,span/n/3.)
		for row in 5:
			var step=[4.6,5.4,6.4,7.4,8.4][row]
			var m=maxi(1,int(span/step))
			for k in m:
				var d=[3.6,7.4,11.6,16.6,22.][row]+b.rng.randf_range(0.,2.6)
				var p=a+way*((k+b.rng.randf_range(.1,.9))*span/m)+out*d
				if b.area.inside(p) or b.area.road_gap(p)<2.6 or b.wet(p) or b.area.edge_gap(p)<3.2:continue
				var roll=b.rng.randf()
				var near=out.y>.3
				if roll<.32:b.put(["snag",1],p,b.rng.randf()*TAU)
				elif roll<.62:
					var v=b.rng.randi_range(0,2)
					lay(b,"thorns %d"%v,func(g,_l):
						for j in 5:
							var t=j*TAU/5.+v
							var h=(3.4 if j==0 else 1.4+.5*j)
							limb(g,[Vector3(cos(t)*.5,0,sin(t)*.5),Vector3(cos(t)*.8,h*.5,sin(t)*.8),Vector3(cos(t)*1.5,h,sin(t)*1.4)],.3,.04,BONE[j%3],BONE[1],6)
						for j in 4:g.solid(Vector3(cos(j*1.6),.2,sin(j*1.6)),Vector3(2.,.8,1.7),HIDE[j%3],.4,Vector3(0,j,0),7),p,b.rng.randf()*TAU,b.rng.randf_range(.6,.8) if near else b.rng.randf_range(.8,1.5))
				elif roll<.88:
					var v=b.rng.randi_range(0,2)
					lay(b,"far mound %d"%v,func(g,l):
						for j in 3:
							var t=j*2.1+v
							var rings=[]
							for e in 5:rings.append([e*[1.3,.8,.55][j],[2.6,2.2,1.7,1.1,.4][e]*[1.,.7,.6][j],[2.5,2.1,1.7,1.,.4][e]*[1.,.7,.6][j],sin(t)*j*.8,cos(t)*j*.8])
							g.loft(rings,["7d5a4c","70493f","6b373d"][j],9)
							l.solid(Vector3(cos(t+1.)*.9*(1.-.2*j)+cos(t)*j*.8,1.6,sin(absf(t)+1.)*.9+sin(t)*j*.8+.25),Vector3(.34,.34,.3),AMBER,.7,Vector3.ZERO,6),p,0.,b.rng.randf_range(.5,.75) if near else b.rng.randf_range(.8,1.7))
				elif row>1:b.vista("homes",false,p,yaw)
