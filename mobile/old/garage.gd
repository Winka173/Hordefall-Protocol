extends RefCounted
# Every road vehicle from layout 6 on. A model and a state share one mesh. The
# paint, the second colour and the amount of dust, rust, mud and soot are set
# on each vehicle's material, so two of the same car never look alike.
const Geo=preload("res://old/geometry.gd")
const P=preload("res://old/landmark_parts.gd")
const Road=preload("res://old/district.gd")
enum { PARKED, LEFT, DENTED, BURNT }
# Alpha marks a surface that takes its colour from the vehicle: the first
# value is the shade, .5 leaves the paint as it is.
const COAT=Color(.5,0,0,.5)
const DEEP=Color(.36,0,0,.5)
const PALE=Color(.6,0,0,.5)
const TRIM=Color(.5,0,0,.25)
const TRIM_DEEP=Color(.38,0,0,.25)
const BLACK="24262a"
const DARK="35373b"
const INNER="3d3732"
const SEAT="5b4a3b"
const CLOTH="7c6a53"
const GLASS="2b3f47"
const SHINE="58747b"
const SHARD="7f979a"
const LAMP="f4e2ad"
const TAIL="a8281f"
const AMBER="d98a2b"
const PLATE="c9bd96"
# dust, rust, mud, soot
const WEAR=[Vector4(.16,.22,.42,0),Vector4(.62,.58,.66,0),Vector4(.36,.44,.5,0),Vector4(.2,.62,.12,1.)]
# b/f rear and front, w half width, low sill, belt line of the body, cabin
# [rear foot, rear roof, front roof, front foot, height], posts between windows.
const CARS={
	"sedan":{"b":-2.45,"f":2.48,"w":1.05,"low":.31,"belt":[[-2.45,.84],[-1.5,.93],[1.05,.93],[2.48,.74]],"cab":[-1.55,-.92,.3,1.08,1.6],"posts":[-.28],"axles":[-1.52,1.55],"r":.39,"seats":[.12,-.82]},
	"coupe":{"b":-2.4,"f":2.6,"w":1.1,"low":.3,"belt":[[-2.4,.9],[-1.7,.95],[.7,.9],[2.6,.8]],"cab":[-1.75,-.85,.02,.72,1.46],"posts":[],"axles":[-1.5,1.7],"r":.42,"seats":[-.22]},
	"hatch":{"b":-1.98,"f":2.02,"w":1.,"low":.31,"belt":[[-1.98,.92],[.95,.95],[2.02,.76]],"cab":[-1.9,-1.5,.26,1.05,1.64],"posts":[-.42],"axles":[-1.3,1.3],"r":.37,"seats":[.08,-.85]},
	"wagon":{"b":-2.5,"f":2.48,"w":1.05,"low":.31,"belt":[[-2.5,.93],[1.05,.94],[2.48,.76]],"cab":[-2.42,-2.08,.3,1.08,1.63],"posts":[-.32,-1.28],"axles":[-1.55,1.55],"r":.39,"seats":[.1,-.86]},
	"suv":{"b":-2.36,"f":2.44,"w":1.12,"low":.48,"belt":[[-2.36,1.12],[1.12,1.14],[2.44,1.01]],"cab":[-2.28,-2.05,.42,1.12,1.98],"posts":[-.3,-1.28],"axles":[-1.45,1.5],"r":.48,"seats":[.16,-.82]},
	"pickup":{"b":-2.72,"f":2.62,"w":1.1,"low":.47,"belt":[[-2.72,1.06],[1.3,1.1],[2.62,.98]],"cab":[-.34,-.26,.72,1.36,1.92],"posts":[],"axles":[-1.72,1.7],"r":.47,"seats":[.42],"bed":true},
	"van":{"b":-2.6,"f":2.56,"w":1.1,"low":.38,"belt":[[-2.6,1.18],[1.5,1.18],[2.02,1.08],[2.56,.84]],"cab":[-2.55,-2.48,1.32,2.05,2.36],"posts":[.42],"axles":[-1.6,1.62],"r":.41,"seats":[.86],"blind":.4,"wide":.86},
	"minibus":{"b":-2.72,"f":2.68,"w":1.12,"low":.38,"belt":[[-2.72,1.2],[1.72,1.2],[2.16,1.1],[2.68,.86]],"cab":[-2.66,-2.58,1.42,2.16,2.42],"posts":[.7,-.32,-1.34],"axles":[-1.72,1.74],"r":.42,"seats":[1.02,.1,-.86,-1.8],"wide":.86},
	"jeep":{"b":-2.36,"f":2.42,"w":1.14,"low":.56,"belt":[[-2.36,1.12],[.72,1.16],[2.42,1.12]],"cab":[-1.12,-.98,.42,.78,1.94],"posts":[-.26],"axles":[-1.5,1.58],"r":.52,"seats":[.02,-.72],"bed":true,"wide":.86},
	"bus":{"b":-4.72,"f":4.7,"w":1.24,"low":.42,"belt":[[-4.72,1.32],[4.7,1.32]],"cab":[-4.66,-4.6,4.5,4.66,2.86],"posts":[3.5,2.5,1.5,.5,-.5,-1.5,-2.5,-3.6],"axles":[-2.9,2.96],"r":.52,"seats":[3.9,2.9,1.9,.9,-.1,-1.1,-2.1,-3.1,-4.1],"wide":.93},
	"rigid":{"b":1.05,"f":3.34,"w":1.18,"low":.55,"belt":[[1.05,1.42],[3.34,1.36]],"cab":[1.12,1.2,2.86,3.22,2.52],"posts":[],"axles":[2.3],"r":.52,"seats":[2.],"wide":.9},
	"tractor":{"b":3.05,"f":6.2,"w":1.2,"low":.62,"belt":[[3.05,1.5],[4.9,1.5],[6.2,1.34]],"cab":[3.1,3.18,4.5,4.98,2.86],"posts":[],"axles":[5.5],"r":.56,"seats":[4.],"wide":.88},
	"army":{"b":1.12,"f":3.42,"w":1.14,"low":.66,"belt":[[1.12,1.46],[2.3,1.46],[3.42,1.34]],"cab":[1.18,1.26,2.06,2.4,2.42],"posts":[],"axles":[2.72],"r":.58,"seats":[1.68],"wide":.9},
	"ram":{"b":-2.88,"f":2.78,"w":1.17,"low":.58,"belt":[[-2.88,1.2],[1.24,1.26],[2.78,1.18]],"cab":[-.42,-.34,.78,1.32,2.16],"posts":[],"axles":[-1.82,1.78],"r":.56,"seats":[.4],"bed":true},
	"mrap":{"b":-2.84,"f":2.86,"w":1.24,"low":.68,"belt":[[-2.84,1.36],[1.46,1.38],[2.86,1.22]],"cab":[-2.7,-2.5,.94,1.42,2.46],"posts":[.12,-.8,-1.7],"axles":[-1.7,1.74],"r":.6,"seats":[.5],"wide":.84}}
# Half width and half length on the ground. One strip per rigid part.
const FOOT={"sedan":Vector2(1.08,2.5),"coupe":Vector2(1.12,2.52),"taxi":Vector2(1.08,2.5),"police":Vector2(1.08,2.52),"hatch":Vector2(1.02,2.06),"wagon":Vector2(1.08,2.52),"suv":Vector2(1.14,2.5),
	"pickup":Vector2(1.13,2.72),"van":Vector2(1.12,2.62),"minibus":Vector2(1.14,2.72),"jeep":Vector2(1.16,2.44),"bus":Vector2(1.27,4.74),"box":Vector2(1.24,3.42),"garbage":Vector2(1.24,3.62),"mixer":Vector2(1.24,3.62),
	"semi":Vector2(1.27,6.24),"army":Vector2(1.24,3.5),"apc":Vector2(1.4,3.24),"tank":Vector2(1.56,3.2),"drone":Vector2(.62,2.6),"moto":Vector2(.42,1.08),"bicycle":Vector2(.3,.86),"quad":Vector2(.62,1.06),"ram":Vector2(1.2,3.02),"mrap":Vector2(1.28,2.94)}
const HEALTH={"bus":190,"box":160,"garbage":190,"mixer":180,"semi":220,"army":180,"apc":290,"tank":420,"drone":96,"moto":44,"bicycle":28,"quad":58,"ram":190,"mrap":280,"jeep":150}
const TITLE={"moto":"MOTORBIKE","quad":"QUAD BIKE","pickup":"PICKUP","jeep":"GUN JEEP","ram":"RAM TRUCK","mrap":"ARMOURED CAR"}
static var meshes={}

# ---- drawing helpers

static func face(g,pts,tint,out):
	var a=g.frame*pts[0]
	var facing=(pts[2]-pts[0]).cross(pts[1]-pts[0]).dot(out)>0.
	var c=tint if tint is Color else Color(tint)
	for i in range(1,pts.size()-1):
		var b=g.frame*pts[i]
		var d=g.frame*pts[i+1]
		if facing:g.tri(a,b,d,c)
		else:g.tri(a,d,b,c)

static func rise(line,z):
	if z<=line[0][0]:return line[0][1]
	for i in range(1,line.size()):
		if z<=line[i][0]:return remap(z,line[i-1][0],line[i][0],line[i-1][1],line[i][1])
	return line[-1][1]

static func half(s,z):
	var d=clampf(1.-minf(s.f-z,z-s.b)/.42,0.,1.)
	return s.w*(1.-.11*d*d)

static func bottom(s,z):
	for a in s.axles:
		var d=absf(z-a)
		var r=s.r+.13
		if d<r:return maxf(s.low,s.r+sqrt(r*r-d*d))
	return s.low

# Point on the side skin: k 0 sill, 1 waist, 2 belt, 3 inner edge of the belt.
static func skin(s,z,k,side,off=0.):
	var h=half(s,z)
	var belt=rise(s.belt,z)
	var lo=bottom(s,z)
	match k:
		0:return Vector3(side*(h*.95+off),lo,z)
		1:return Vector3(side*(h+off),maxf(lo+.03,lerpf(s.low,belt,.52)),z)
		2:return Vector3(side*(h*.965+off),maxf(belt,lo+.06),z)
	return Vector3(side*(h*.87),maxf(belt,lo+.06)+.04,z)

static func strip(g,s,z,side,tint,wide=.03):
	for k in 2:
		face(g,[skin(s,z-wide*.5,k,side,.007),skin(s,z+wide*.5,k,side,.007),skin(s,z+wide*.5,k+1,side,.007),skin(s,z-wide*.5,k+1,side,.007)],tint,Vector3(side,0,0))

# Paint band along the side between two heights of the skin (0 sill to 2 belt).
static func band(g,s,from,to,lo,hi,tint,off=.006):
	if lo<.99 and hi>1.01:
		band(g,s,from,to,lo,.999,tint,off)
		lo=1.
	for side in [-1,1]:
		var z=from
		while z<to-.01:
			var next=minf(to,z+.42)
			var q=[]
			for v in [[z,lo],[next,lo],[next,hi],[z,hi]]:
				var k=int(minf(v[1],1.))
				q.append(skin(s,v[0],k,side,off).lerp(skin(s,v[0],k+1,side,off),v[1]-k))
			face(g,q,tint,Vector3(side,0,0))
			z=next

const FONT={"A":[2,5,7,5,5],"B":[6,5,6,5,6],"C":[3,4,4,4,3],"D":[6,5,5,5,6],"E":[7,4,6,4,7],"F":[7,4,6,4,4],"G":[3,4,5,5,3],"H":[5,5,7,5,5],"I":[7,2,2,2,7],"K":[5,5,6,5,5],"L":[4,4,4,4,7],"M":[5,7,7,5,5],"N":[6,5,5,5,5],"O":[7,5,5,5,7],"P":[6,5,6,4,4],"R":[6,5,6,5,5],"S":[3,4,2,1,6],"T":[7,2,2,2,2],"U":[5,5,5,5,7],"V":[5,5,5,5,2],"W":[5,5,7,7,5],"X":[5,5,2,5,5],"Y":[5,5,2,2,2],"0":[7,5,5,5,7],"1":[2,6,2,2,7],"2":[6,1,2,4,7],"3":[6,1,2,1,6],"4":[5,5,7,1,1],"7":[7,1,2,2,2],"9":[7,5,7,1,6]}
# Stencil lettering, drawn as flat runs so a word costs a few dozen triangles.
static func letters(g,word,p,right,up,h,tint):
	var u=h/5.
	var out=right.cross(up)
	var x=-(word.length()*4-1)*u*.5
	for c in word:
		if FONT.has(c):
			for j in 5:
				var row=FONT[c][j]
				var i=0
				while i<3:
					if row&(4>>i):
						var n=1
						while i+n<3 and row&(4>>(i+n)):n+=1
						var q=p+right*(x+i*u)+up*(h*.5-(j+1)*u)
						face(g,[q,q+right*n*u,q+right*n*u+up*u,q+up*u],tint,out)
						i+=n
					else:i+=1
		x+=u*4

static func pane(g,q,out,look,n):
	# Corners run rear foot, front foot, front roof, rear roof.
	var push=out*.012
	if look==3:return
	if look==2:
		for i in 4:
			var a=q[i]
			var b=q[(i+1)%4]
			var mid=(q[0]+q[2])*.5
			for j in 3:
				var t=(j+.12)/3.
				var tip=a.lerp(b,t+.17).lerp(mid,.2+.34*absf(sin(n*3.+i*2.+j*1.7)))
				face(g,[a.lerp(b,t),a.lerp(b,t+.3),tip],SHARD if (i+j)%2 else GLASS,out)
		return
	face(g,q,GLASS,out)
	var at=[.16,.34] if look==0 else [.6,.7]
	face(g,[q[0].lerp(q[1],at[0])+push,q[0].lerp(q[1],at[1])+push,q[3].lerp(q[2],at[1]+.13)+push,q[3].lerp(q[2],at[0]+.13)+push],SHINE,out)
	if look==1:
		var hit=q[0].lerp(q[1],.4).lerp(q[3].lerp(q[2],.44),.55)+push
		for i in 7:
			var edge=q[i%4].lerp(q[(i+1)%4],.2+.6*absf(sin(n+i*1.9)))+push
			var side=(edge-hit).cross(out).normalized()*.022
			face(g,[hit-side,hit+side,hit.lerp(edge,.55+.3*absf(cos(i*2.3)))],"b9c6c2",out)

static func tyre(g,p,r,width,side,style="steel",flat=0.,burnt=false):
	var old=g.frame
	var q=p-Vector3(0,flat,0)
	var a=Vector3(width*.5,0,0)
	if burnt:
		q=Vector3(p.x,r*.62,p.z)
		g.rod(q-a*.8,q+a*.8,r*.62,"5d5650",1.,10)
		g.rod(q+a*side*.82,q+a*side*.86,r*.4,"3c3734",1.,8)
	else:
		g.rod(q-a,q+a,r,BLACK,1.,14)
		if flat>0.:g.solid(Vector3(q.x,.05,q.z),Vector3(width*1.2,.1,r*1.5),BLACK,.8)
		g.rod(q+a*side*1.,q+a*side*1.05,r*.66,"6f6a62" if style=="steel" else "8f8d86",1.,12)
		if style=="truck":
			g.rod(q+a*side*1.05,q+a*side*1.12,r*.46,"4c4844",1.,10)
			g.rod(q+a*side*1.05,q+a*side*1.32,r*.2,"85807a",.8,8)
		else:g.rod(q+a*side*1.05,q+a*side*1.16,r*.2,"4a4642",.8,7)
		for i in 5:
			var d=Vector2.from_angle(i*TAU/5.+p.z)*r*.42
			g.box(q+Vector3(a.x*side*1.08,d.x,d.y),Vector3(.02,r*.17,r*.17) if style!="alloy" else Vector3(.02,r*.12,r*.3),"3a3633")
		if style=="mud":
			for i in 12:
				var t=i*TAU/12.
				g.frame=old*Transform3D(Basis(Vector3.RIGHT,t),q)
				g.box(Vector3(0,r,0),Vector3(width*1.04,.05,r*.24),"1d1f22")
	g.frame=old

static func chair(g,x,y,z,burnt=false,w=.52,tint=SEAT):
	if burnt:
		for s in [-1,1]:P.tube(g,[Vector3(x+s*w*.4,y,z+.22),Vector3(x+s*w*.4,y+.08,z-.2),Vector3(x+s*w*.36,y+.66,z-.32)],.022,"5d5047",4)
		for k in 3:g.rod(Vector3(x-w*.38,y+.2+k*.19,z-.24-.03*k),Vector3(x+w*.38,y+.2+k*.19,z-.24-.03*k),.014,"5d5047",1.,4)
		return
	g.solid(Vector3(x,y+.1,z),Vector3(w,.2,.5),tint,.92)
	g.solid(Vector3(x,y+.42,z-.24),Vector3(w,.58,.18),tint,.86,Vector3(-.2,0,0))
	g.solid(Vector3(x,y+.78,z-.32),Vector3(w*.52,.18,.13),CLOTH if tint==SEAT else tint,.9)

static func wheel_rim(g,p,r=.19,tilt=.55):
	P.ring(g,p,r,.022,BLACK,9,Vector3(0,cos(tilt),-sin(tilt)),0.,TAU,4)
	g.rod(p,p+Vector3(0,-.13,.2),.03,DARK)
	g.box(p,Vector3(r*1.7,.03,.05),DARK,Vector3(tilt,0,0))

static func lamps(g,p,size,tint,burnt=false,broken=false):
	g.box(p-Vector3(0,0,.03*signf(p.z)),size+Vector3(.06,.06,0),DARK)
	if burnt or broken:g.box(p,size*Vector3(.9,.9,.5),"1d1c1e")
	else:
		g.box(p,size,tint)
		g.box(p+Vector3(size.x*.2,size.y*.18,size.z*.4*signf(p.z)),Vector3(size.x*.3,size.y*.3,.03),"fff6da" if tint==LAMP else "e0604a")

# ---- the common body: skin with real wheel arches, decks, cabin and glass

static func body(g,s,state,look={}):
	var burnt=state==BURNT
	var base=g.frame
	var lean=[Vector3.ZERO,Vector3(.012,0,.022),Vector3(-.01,0,-.014),Vector3(.008,0,.01)][state]
	var drop=[0.,-.03,-.02,-s.r*.36][state]
	g.frame=base*Transform3D(Basis.from_euler(lean),Vector3(0,drop,0))
	var c=s.cab
	var door=[]
	if look.get("door",0):
		var top=c[3]-.12
		door=[maxf(c[0]+.05,s.posts[0] if s.posts else c[0]+.12),top,look.door]
	# Stations: ends rounded, arches followed, cabin feet kept sharp.
	var zs=[s.b,s.b+.14,s.b+.42,s.f-.42,s.f-.14,s.f,c[0],c[3]]
	for v in s.belt:zs.append(v[0])
	for a in s.axles:
		for i in 7:zs.append(a+(s.r+.13)*cos(i*PI/6.))
	if door:zs.append_array([door[0],door[1]])
	zs=zs.filter(func(z):return z>=s.b-.001 and z<=s.f+.001)
	zs.sort()
	var cuts=[]
	for z in zs:
		if cuts.is_empty() or z-cuts[-1]>.03:cuts.append(z)
	var tub=s.low+.12
	var bedded=s.get("bed",false)
	for i in cuts.size()-1:
		var a=cuts[i]
		var b=cuts[i+1]
		var mid=(a+b)*.5
		var cabin=mid>c[0] and mid<c[3]
		var bed=bedded and mid<c[0] and mid>s.b+.12
		var hood=mid>c[3]
		for side in [-1,1]:
			var out=Vector3(side,0,0)
			var gap=door and side==door[2] and mid>door[0] and mid<door[1]
			if not gap:
				face(g,[skin(s,a,0,side),skin(s,b,0,side),skin(s,b,1,side),skin(s,a,1,side)],DEEP if not look.has("two") else look.two,out)
				face(g,[skin(s,a,1,side),skin(s,b,1,side),skin(s,b,2,side),skin(s,a,2,side)],COAT,out)
				face(g,[skin(s,a,2,side),skin(s,b,2,side),skin(s,b,3,side),skin(s,a,3,side)],PALE,Vector3(side,2,0))
			if cabin or bed:
				var f0=Vector3(side*half(s,a)*.87,tub,a)
				var f1=Vector3(side*half(s,b)*.87,tub,b)
				if not gap:face(g,[f0,f1,skin(s,b,3,side),skin(s,a,3,side)],INNER if cabin else DEEP,-out)
			if absf(bottom(s,mid)-s.low)>.001:
				var p0=skin(s,a,0,side)
				var p1=skin(s,b,0,side)
				g.rod(p0+out*.03,p1+out*.03,.045,DEEP,1.,4)
				face(g,[p0,p1,Vector3(side*s.w*.5,p1.y,b),Vector3(side*s.w*.5,p0.y,a)],"1c1b1d",Vector3.DOWN)
		if cabin or bed:continue
		if hood and look.get("bonnet",0)==1:continue
		if not hood and look.get("boot",false) and a>=s.b+.1:continue
		var ha=half(s,a)*.87
		var hb=half(s,b)*.87
		var ya=rise(s.belt,a)+.04
		var yb=rise(s.belt,b)+.04
		var up=.055 if hood else .035
		var tail=.0 if b>s.f-.02 or a<s.b+.02 else 1.
		for k in 3:
			var x0=[-1.,-.46,.46,1.][k]
			var x1=[-1.,-.46,.46,1.][k+1]
			var h0=up if absf(x0)<.9 else 0.
			var h1=up if absf(x1)<.9 else 0.
			var ta=0. if a<s.b+.02 else 1.
			var tb=0. if b>s.f-.02 else 1.
			face(g,[Vector3(x0*ha,ya+h0*ta,a),Vector3(x1*ha,ya+h1*ta,a),Vector3(x1*hb,yb+h1*tb,b),Vector3(x0*hb,yb+h0*tb,b)],PALE if k==1 else COAT,Vector3.UP)
	# Floor, firewall and nose.
	g.box(Vector3(0,s.low+.02,(s.b+s.f)*.5),Vector3(s.w*1.5,.16,s.f-s.b-.3),"232225")
	face(g,[Vector3(-s.w*.87,tub,maxf(c[0],s.b)),Vector3(s.w*.87,tub,maxf(c[0],s.b)),Vector3(s.w*.87,tub,c[3]),Vector3(-s.w*.87,tub,c[3])],"2a2624",Vector3.UP)
	if bedded:
		face(g,[Vector3(-s.w*.86,tub+.03,s.b+.12),Vector3(s.w*.86,tub+.03,s.b+.12),Vector3(s.w*.86,tub+.03,c[0]),Vector3(-s.w*.86,tub+.03,c[0])],DEEP,Vector3.UP)
		for i in 5:g.box(Vector3((i-2)*s.w*.34,tub+.05,(s.b+c[0])*.5),Vector3(.09,.04,c[0]-s.b-.3),DEEP)
		for z in [c[0]-.02,s.b+.12]:
			var h=rise(s.belt,z)+.04
			g.box(Vector3(0,(h+tub)*.5,z),Vector3(s.w*1.72,h-tub,.05),COAT)
	for end in [s.b,s.f]:
		var out=Vector3(0,0,signf(end-(s.b+s.f)*.5))
		for k in 3:face(g,[skin(s,end,k,-1),skin(s,end,k,1),skin(s,end,k+1,1),skin(s,end,k+1,-1)],DEEP if k==0 else COAT,out)
	for i in s.axles.size():
		var a=s.axles[i]
		g.box(Vector3(0,s.r+.1,a),Vector3(s.w*1.24,s.r*1.5,s.r*2.),"1d1c1f")
		g.rod(Vector3(-s.w*.8,s.r-drop,a),Vector3(s.w*.8,s.r-drop,a),.07,"4c443d")
	seams(g,s,state,look,door)
	ends(g,s,state,look)
	cabin(g,s,state,look,door,tub)
	if look.get("bonnet",0):bonnet(g,s,state,look.bonnet)
	if look.get("boot",false):boot(g,s,tub)
	var over=g.frame
	g.frame=base
	if not look.get("bare",false) and not look.get("rolling",false):
		for i in s.axles.size():
			for side in [-1,1]:
				var limp=.07 if state==LEFT and (i+int(side>0))%3!=1 or state==DENTED and i==1 and side>0 else 0.
				tyre(g,Vector3(side*(s.w-.13),s.r,s.axles[i]),s.r,look.get("tyre",.26),side,look.get("rims","steel"),limp,burnt)
	return over

static func seams(g,s,state,look,door):
	var c=s.cab
	var lines=[c[3]-.12]+s.posts
	if not s.get("bed",false) and c[0]>s.b+.3 or s.posts.is_empty():lines.append(c[0]+.12)
	for z in lines:
		for side in [-1,1]:strip(g,s,z,side,"1f1e20")
	for side in [-1,1]:
		for z in lines.slice(1) if lines.size()>1 else []:
			var p=skin(s,z+.2,1,side,.02)
			if door and side==door[2] and absf(z-door[0])<.1:continue
			g.box(p.lerp(skin(s,z+.2,2,side,.02),.45),Vector3(.045,.05,.2),P.CHROME if state<DENTED else DARK)
		# Rubbing strip and sill, broken where the paint has gone.
		var from=s.b+.5
		for i in 6:
			var z0=lerpf(s.b+.35,s.f-.35,i/6.)
			var z1=lerpf(s.b+.35,s.f-.35,(i+.93)/6.)
			var mid=(z0+z1)*.5
			if absf(bottom(s,mid)-s.low)>.001 or absf(bottom(s,z0)-s.low)>.001 or absf(bottom(s,z1)-s.low)>.001:continue
			if door and side==door[2] and z1>door[0] and z0<door[1]:continue
			g.box((skin(s,mid,1,side)+skin(s,mid,0,side))*.5+Vector3(side*.02,.04,0),Vector3(.05,.07,z1-z0),DARK)
			g.box(skin(s,mid,0,side),Vector3(.09,.09,z1-z0),"2c2a2b")
		g.box(skin(s,c[3]-.02,3,side)+Vector3(side*.2,.12,-.05),Vector3(.24,.17,.12),COAT if state<BURNT else DARK)
		g.box(skin(s,c[3]-.02,3,side)+Vector3(side*.2,.12,-.115),Vector3(.18,.12,.02),"8fa3a5")
		if from<s.f and not s.get("blind",0.) and s.belt.size()>2:
			g.box(skin(s,s.b+.62,1,side)+Vector3(side*.01,.12,0),Vector3(.03,.15,.17),DEEP)

static func ends(g,s,state,look):
	var burnt=state==BURNT
	var bent=state==DENTED
	var hf=half(s,s.f)
	var hb=half(s,s.b)
	var yf=rise(s.belt,s.f)
	var yb=rise(s.belt,s.b)
	var tall=s.low+(yf-s.low)*.6
	g.box(Vector3(0,tall,s.f+.01),Vector3(hf*1.06,(yf-s.low)*.36,.05),"1c1c1f")
	for i in 4:g.box(Vector3(0,tall+(i-1.5)*(yf-s.low)*.085,s.f+.035),Vector3(hf*1.04,.022,.03),P.CHROME if not burnt else DARK)
	for side in [-1,1]:
		lamps(g,Vector3(side*hf*.76,tall+.03,s.f+.03),Vector3(hf*.34,(yf-s.low)*.32,.07),LAMP,burnt,bent and side>0)
		g.box(Vector3(side*hf*.92,tall-.13,s.f+.01),Vector3(hf*.12,.07,.06),AMBER if not burnt else DARK)
		var back=s.low+(yb-s.low)*.66
		lamps(g,Vector3(side*hb*.8,back,s.b-.03),Vector3(hb*.24,(yb-s.low)*.34,.07),TAIL,burnt)
		g.box(Vector3(side*hb*.8,back-(yb-s.low)*.24,s.b-.03),Vector3(hb*.24,.05,.06),"d8cfb8" if not burnt else DARK)
	var bar=look.get("bumper",P.CAST)
	if bar!=null:
		var skew=Vector3.ZERO if not bent else Vector3(.1,.12,-.1)
		g.solid(Vector3(0,s.low+.09,s.f+.05),Vector3(hf*2.1,.2,.2),bar,.96,skew)
		if not bent:g.solid(Vector3(0,s.low+.09,s.b-.05),Vector3(hb*2.1,.2,.2),bar,.96)
		else:g.solid(Vector3(.2,s.low-.06,s.b-.08),Vector3(hb*2.05,.18,.18),bar,.96,Vector3(.1,-.07,.13))
	for end in [[s.f+.16,1.],[s.b-.16,-1.]]:
		if burnt:break
		g.box(Vector3(0,s.low+.13,end[0]),Vector3(.5,.17,.025),PLATE,Vector3(0,0,.1 if bent else 0.))
		for i in 5:g.box(Vector3(i*.075-.15,s.low+.13,end[0]+.014*end[1]),Vector3(.036,.085,.01),"3a3a3c")
	g.rod(Vector3(-hb*.55,s.low-.02,s.b+.2),Vector3(-hb*.55,s.low-.04,s.b-.14),.045,"4d4742")

static func cabin(g,s,state,look,door,tub):
	var c=s.cab
	var wide=s.get("wide",.76)
	var foot=s.w*.87
	var roof=s.w*wide
	var y1=c[4]
	var burnt=state==BURNT
	var blind=s.get("blind",-99.)
	var glass=look.get("glass",[0,2,1,3][state])
	var y0=func(z):return rise(s.belt,z)+.04
	var posts=[[c[0],c[1]]]
	for z in s.posts:posts.push_back([z,clampf(z,c[1],c[2])])
	posts.sort_custom(func(a,b):return a[0]<b[0])
	posts.append([c[3],c[2]])
	var ink=DEEP if look.get("roof","")!="trim" else TRIM_DEEP
	for side in [-1,1]:
		for i in posts.size():
			var a=posts[i]
			var thin=i>0 and i<posts.size()-1
			g.rod(Vector3(side*foot,y0.call(a[0])-.02,a[0]),Vector3(side*roof,y1,a[1]),.055 if thin else .068,"2b2b2d" if thin else ink,1.,4)
			if i==0:continue
			var b=posts[i-1]
			var q=[Vector3(side*foot,y0.call(b[0]),b[0]),Vector3(side*foot,y0.call(a[0]),a[0]),Vector3(side*roof,y1,a[1]),Vector3(side*roof,y1,b[1])]
			var out=Vector3(side,.2,0)
			var mid=(a[0]+b[0])*.5
			if door and side==door[2] and mid>door[0] and mid<door[1]:continue
			if mid<blind:
				face(g,q,COAT,out)
				for k in 5:
					var t=(k+.5)/5.
					g.rod(q[0].lerp(q[1],t)+Vector3(side*.012,0,0),q[3].lerp(q[2],t)+Vector3(side*.012,0,0),.026,DEEP,1.,4)
			elif state==PARKED and i==posts.size()-1 and side<0 and look.get("air",true):pane(g,q,out,3,i)
			else:pane(g,q,out,glass if (i*3+side+state)%4!=0 or glass!=2 else 1,i*2.+side)
	var front=[Vector3(-foot,y0.call(c[3]),c[3]),Vector3(foot,y0.call(c[3]),c[3]),Vector3(roof,y1,c[2]),Vector3(-roof,y1,c[2])]
	var rear=[Vector3(-foot,y0.call(c[0]),c[0]),Vector3(foot,y0.call(c[0]),c[0]),Vector3(roof,y1,c[1]),Vector3(-roof,y1,c[1])]
	pane(g,front,Vector3(0,.4,1),[0,1,1,3][state] if glass!=3 else 3,3.1)
	if c[0]<blind:
		face(g,rear,COAT,Vector3(0,.2,-1))
		g.box(Vector3(0,(y1+rear[0].y)*.5,c[0]-.02),Vector3(.03,y1-rear[0].y,.03),"1f1e20")
		for x in [-.42,.42]:g.box(Vector3(x,lerpf(rear[0].y,y1,.62),c[0]-.02),Vector3(.5,.42,.03),GLASS)
	else:pane(g,rear,Vector3(0,.4,-1),[0,2,2,3][state] if glass!=3 else 3,4.7)
	for x in [-.4,.36]:
		if burnt:break
		g.rod(Vector3(x*s.w,y0.call(c[3])+.03,c[3]+.03),Vector3((x+.42)*s.w,lerpf(front[0].y,y1,.3),lerpf(c[3],c[2],.3)+.04),.016,BLACK,1.,4)
	# Pressed roof with a drip rail. It sags once the fire has been through.
	var span=c[2]-c[1]
	var skin_tint=COAT if look.get("roof","")!="trim" else TRIM
	if look.get("roof","")!="open":
		g.solid(Vector3(0,y1+.025,(c[1]+c[2])*.5),Vector3(roof*2.+.14,.11,span+.16),skin_tint,.9,Vector3(0,0,0) if not burnt else Vector3(.05,0,.05),8)
		var ribs=int(span/.62)
		for i in ribs:
			if span>1.9:g.box(Vector3(0,y1+.09,c[1]+span*(i+.7)/(ribs+.4)),Vector3(roof*1.56,.03,.05),DEEP)
		for side in [-1,1]:g.rod(Vector3(side*(roof+.05),y1+.01,c[1]),Vector3(side*(roof+.05),y1+.01,c[2]),.03,DEEP,1.,4)
	# Fittings.
	var dash=c[3]-.24
	var h=rise(s.belt,dash)
	g.solid(Vector3(0,h-.06,dash),Vector3(foot*1.92,.26,.42),"2f2c2a",.9)
	g.box(Vector3(.36*s.w,h+.06,dash-.16),Vector3(.44,.1,.06),"4a5657" if not burnt else DARK)
	g.box(Vector3(-.36*s.w,h-.02,dash-.21),Vector3(.4,.14,.03),"57504a")
	wheel_rim(g,Vector3(.44*s.w,h+.06,dash-.36),.18)
	for i in s.seats.size():
		var z=s.seats[i]
		if s.b<-3. and i>0:
			for x in [-.74,-.32,.32,.74]:chair(g,x*s.w,tub,z,burnt,.36,"4f6672" if not burnt else SEAT)
		elif i==0 or s.seats.size()>2:
			for x in [-.44,.44]:chair(g,x*s.w,tub,z,burnt,.5)
		else:
			chair(g,0,tub,z,burnt,s.w*1.5)
	if door:hang(g,s,door,tub,state)

# The open door swings on its front edge. The skin leaves the gap free.
static func hang(g,s,door,tub,state):
	var side=door[2]
	var hinge=skin(s,door[1],1,side)
	var len=door[1]-door[0]
	var h=rise(s.belt,door[1])+.04
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.UP,-side*.74),Vector3(hinge.x,0,hinge.z))
	g.box(Vector3(0,(h+s.low)*.5,-len*.5),Vector3(.07,h-s.low,len*.97),COAT)
	g.box(Vector3(-side*.05,(h+s.low)*.5,-len*.5),Vector3(.04,(h-s.low)*.82,len*.84),"4f4338" if state<BURNT else DARK)
	g.box(Vector3(-side*.085,h*.72,-len*.55),Vector3(.06,.06,len*.5),DARK)
	g.box(Vector3(side*.05,h-.16,-len*.86),Vector3(.04,.05,.16),P.CHROME)
	var top=s.cab[4]-h
	for v in [[0.,.0,.02,-.42],[-len,-.0,-len,-.0]]:g.rod(Vector3(0,h,v[0]),Vector3(-side*.1,h+top*.92,minf(v[2]+v[3],0.) if v[0]==0. else v[2]),.035,DEEP,1.,4)
	g.rod(Vector3(-side*.1,h+top*.92,-.4),Vector3(-side*.1,h+top*.92,-len),.035,DEEP,1.,4)
	for i in 3:face(g,[Vector3(0,h,-len*(.2+.26*i)),Vector3(0,h,-len*(.44+.26*i)),Vector3(-side*.03,h+.13+.08*sin(i*2.),-len*(.3+.26*i))],SHARD,Vector3(side,0,0))
	g.frame=old

static func bonnet(g,s,state,mode):
	var c=s.cab
	var h=rise(s.belt,c[3])+.05
	var len=s.f-c[3]-.12
	if mode==1:
		# Engine bay: block, cover, battery, hoses, radiator.
		var y=s.low+.2
		g.box(Vector3(0,y-.08,c[3]+len*.55),Vector3(s.w*1.5,.1,len),"1b1b1d")
		for side in [-1,1]:g.box(Vector3(side*s.w*.8,y+.16,c[3]+len*.52),Vector3(.1,.44,len*.95),"2c2a2b")
		g.box(Vector3(0,y+.2,s.f-.2),Vector3(s.w*1.4,.4,.09),"55524d")
		g.solid(Vector3(.04,y+.22,c[3]+len*.5),Vector3(.62,.44,.72),"77706a",.9)
		g.solid(Vector3(.04,y+.47,c[3]+len*.5),Vector3(.4,.1,.62),"8c3a2a" if state<BURNT else "5b4a3f",.92)
		g.solid(Vector3(-s.w*.55,y+.26,c[3]+len*.75),Vector3(.3,.26,.24),"2b2f35",1.)
		for x in [-.07,.07]:g.rod(Vector3(-s.w*.55+x,y+.39,c[3]+len*.75),Vector3(-s.w*.55+x,y+.43,c[3]+len*.75),.03,"c0a04a" if x>0 else "b0402c")
		g.rod(Vector3(s.w*.55,y+.25,c[3]+len*.3),Vector3(s.w*.55,y+.44,c[3]+len*.3),.12,"6d7a70",1.,9)
		P.tube(g,[Vector3(.2,y+.4,c[3]+len*.7),Vector3(.35,y+.46,c[3]+len*.85),Vector3(.3,y+.36,s.f-.24)],.045,BLACK,5)
		P.tube(g,[Vector3(-.2,y+.44,c[3]+len*.35),Vector3(-.4,y+.5,c[3]+len*.2),Vector3(-s.w*.6,y+.38,c[3]+len*.3)],.03,"8a5a3a",4)
	var old=g.frame
	# mode 1 stands open on its stay, mode 2 has buckled and popped its catch.
	g.frame=old*Transform3D(Basis(Vector3.RIGHT,-1.02 if mode==1 else -.16),Vector3(0,h,c[3]+.1))
	g.solid(Vector3(0,.02,len*.5),Vector3(s.w*1.66,.05,len),COAT,.96,Vector3(0,0,0),4)
	g.box(Vector3(0,.05,len*.5),Vector3(s.w*.8,.035,len*.9),PALE)
	if mode==1:
		for x in [-.45,.45]:g.box(Vector3(x*s.w,-.025,len*.5),Vector3(.09,.05,len*.85),"4d4844",Vector3(0,x*.4,0))
		g.box(Vector3(0,-.025,len*.86),Vector3(s.w*1.4,.05,.09),"4d4844")
	g.frame=old
	if mode==1:g.rod(Vector3(-s.w*.7,h-.15,s.f-.4),Vector3(-s.w*.55,h+len*.62,c[3]+len*.52),.018,P.CHROME,1.,4)

static func boot(g,s,tub):
	var c=s.cab
	var h=rise(s.belt,s.b+.4)+.04
	var len=c[0]-s.b-.1
	face(g,[Vector3(-s.w*.84,tub+.1,s.b+.1),Vector3(s.w*.84,tub+.1,s.b+.1),Vector3(s.w*.84,tub+.1,c[0]),Vector3(-s.w*.84,tub+.1,c[0])],"2f2b29",Vector3.UP)
	for side in [-1,1]:face(g,[Vector3(side*s.w*.84,tub+.1,s.b+.1),Vector3(side*s.w*.84,tub+.1,c[0]),Vector3(side*s.w*.84,h,c[0]),Vector3(side*s.w*.84,h,s.b+.1)],INNER,Vector3(-side,0,0))
	P.suitcase(g,Vector3(-.38,tub+.12,s.b+len*.55),"7a3f30",Vector3(0,.3,0))
	P.suitcase(g,Vector3(-.3,tub+.36,s.b+len*.5),"9a7a45",Vector3(0,1.3,.05))
	g.solid(Vector3(.42,tub+.3,s.b+len*.6),Vector3(.3,.42,.2),"a33c2a",.94)
	g.rod(Vector3(.36,tub+.53,s.b+len*.6),Vector3(.48,tub+.53,s.b+len*.6),.03,"a33c2a")
	var old=g.frame
	g.frame=old*Transform3D(Basis(Vector3.RIGHT,1.12),Vector3(0,h,c[0]-.02))
	g.box(Vector3(0,.02,-len*.5),Vector3(s.w*1.62,.05,len),COAT)
	g.box(Vector3(0,-.02,-len*.5),Vector3(s.w*1.4,.04,len*.8),"4a443e")
	g.frame=old

# ---- finishing passes

# Push the skin in around a point. Only faces near the hit are touched.
static func crush(g,at,r,push,rough=.35):g.later(func(h):pressed(h,at,r,push,rough))
static func pressed(g,at,r,push,rough):
	var v=g.vertices
	var n=g.normals
	var c=g.colors
	for i in range(0,v.size(),3):
		if absf(v[i].x-at.x)>r+.8 or absf(v[i].z-at.z)>r+.8:continue
		var moved=false
		for k in 3:
			var p=v[i+k]
			var d=(p-at).length()
			if d>=r or p.y<.12:continue
			var t=1.-d/r
			t=t*t*(3.-2.*t)
			var wave=sin(p.x*9.1+p.z*7.3)*cos(p.y*8.7+p.x*4.1)
			v[i+k]=p+push*t*(1.+rough*wave)+Vector3(wave*.05,rough*.16*sin(p.z*11.+p.x*6.),wave*.04)*t
			moved=true
		if moved:
			var normal=(v[i+2]-v[i]).cross(v[i+1]-v[i]).normalized()
			for k in 3:n[i+k]=normal
	g.vertices=v
	g.normals=n
	g.colors=c

static func overgrow(g,foot,n,top=0.):
	var tall=clampf(foot.x/1.05,.42,1.)
	for i in 9:
		var side=1 if i%2 else -1
		var p=Vector3(side*(foot.x+.1*sin(i*3.+n)),0,lerpf(-foot.y,foot.y,(i+.5)/9.))
		if i==8:p=Vector3(.3,0,foot.y+.05)
		P.grass(g,p,tall*(1.25+.5*absf(sin(i*2.1+n))),i%3>0)
	if top>0.:
		for v in [Vector3(foot.x*.5,top,foot.y*.62),Vector3(-foot.x*.36,top-.03,foot.y*.74),Vector3(foot.x*.6,top,-foot.y*.72)]:P.grass(g,v,1.05)
	# Drifted leaves and litter against the wheels.
	for i in 7:P.scab(g,Vector3(sin(i*2.4+n)*foot.x*1.15,.012,cos(i*3.1+n)*foot.y),.34*tall,.16*tall,["7d6a3a","5f5230","8d7a45"][i%3],i*1.7,i)

static func scorch(g,foot):
	P.stain(g,Vector3(0,0,0),Vector2(foot.x*2.9,foot.y*2.35),"231f1f",.4)
	for i in 6:g.solid(Vector3(sin(i*2.4)*foot.x*1.2,.05,cos(i*2.9)*foot.y),Vector3(.22,.1,.16),["3a3230","5d3c2b","2a2625"][i%3],.5,Vector3(0,i,0),5)

static func crumbs(g,foot,n):
	for i in 12:
		var p=Vector3(sin(i*2.4+n)*(foot.x+.25),.015,cos(i*1.7+n)*foot.y*.9)
		face(g,[p,p+Vector3(.09,0,.03),p+Vector3(.03,.01,.1)],"a8bcbb",Vector3.UP)

# ---- models

# "rolling" leaves the wheels to transport_gear.gd, which turns them.
static func draw(g,kind,state,bare=false,medic=false,rolling=false):
	var burnt=state==BURNT
	var foot=FOOT[kind]
	var look={"bare":bare,"medic":medic,"rolling":rolling}
	if state==LEFT:look.merge({"door":-1})
	match kind:
		"sedan","taxi","police","coupe","hatch","wagon","suv","van","minibus":
			var s=CARS["sedan" if kind in ["taxi","police"] else kind]
			if kind in ["sedan","taxi","police","coupe"] and state==LEFT:look.boot=true
			if kind in ["hatch","wagon","suv"] and state==LEFT:look.bonnet=1
			if state==DENTED:look.bonnet=2
			if burnt:look.bonnet=1
			if kind=="coupe":look.rims="alloy"
			if kind=="suv":
				look.rims="mud"
				look.tyre=.3
			if kind=="taxi":look.roof="paint"
			if kind=="police":look.roof="trim"
			if kind=="minibus":look.two=TRIM
			body(g,s,state,look)
			var c=s.cab
			match kind:
				"sedan":
					if state==PARKED:P.suitcase(g,Vector3(-.2,c[4]+.1,-.3),"6d5a45",Vector3(0,.4,0))
				"coupe":
					for x in [-.28,.28]:face(g,[Vector3(x-.13,.965,.86),Vector3(x+.13,.965,.86),Vector3(x+.13,.885,2.5),Vector3(x-.13,.885,2.5)].map(func(p):return p+Vector3(0,.045,0)),TRIM,Vector3.UP)
					for x in [-.28,.28]:g.box(Vector3(x,c[4]+.086,-.42),Vector3(.26,.012,1.),TRIM)
					g.box(Vector3(0,1.13,-2.3),Vector3(1.9,.05,.34),DEEP,Vector3(.14,0,0))
					for x in [-.7,.7]:g.box(Vector3(x,1.04,-2.28),Vector3(.07,.16,.2),DEEP)
					g.solid(Vector3(0,1.02,1.5),Vector3(.52,.13,.66),"2b2b2e",.8)
				"wagon":
					rack(g,c,s.w*.7,state!=BURNT)
				"suv":
					rack(g,c,s.w*.72,false)
					if not burnt:
						var old=P.turn(g,Vector3(0,1.02,s.b-.2),Vector3(0,PI*.5,0))
						P.wheel(g,Vector3.ZERO,.43,.2)
						g.frame=old
					g.box(Vector3(0,.62,s.f+.17),Vector3(1.5,.1,.1),DARK)
					for x in [-.5,.5]:g.rod(Vector3(x,.55,s.f+.14),Vector3(x*.9,1.02,s.f+.18),.045,DARK)
				"taxi":
					g.solid(Vector3(0,c[4]+.19,-.3),Vector3(.86,.24,.3),"e7d9ae" if not burnt else DARK,.82)
					letters(g,"TAXI",Vector3(0,c[4]+.19,-.13),Vector3.RIGHT,Vector3.UP,.15,BLACK)
					letters(g,"TAXI",Vector3(0,c[4]+.19,-.47),Vector3.LEFT,Vector3.UP,.15,BLACK)
					for side in [-1,1]:
						for i in 14:
							for k in 2:
								var z=lerpf(-1.05,1.,i/14.)
								if (i+k)%2:continue
								var a=skin(s,z,1,side,.01).lerp(skin(s,z,2,side,.01),.18+.26*k)
								var b=skin(s,z+.146,1,side,.01).lerp(skin(s,z+.146,2,side,.01),.18+.26*k)
								face(g,[a,b,b+Vector3(0,.066,0),a+Vector3(0,.066,0)],BLACK,Vector3(side,0,0))
				"police":
					band(g,s,-1.02,1.,.0,1.96,TRIM,.008)
					for side in [-1,1]:letters(g,"POLICE",skin(s,0.,1,side,.03)+Vector3(0,.12,0),Vector3(0,0,-side),Vector3.UP,.24,BLACK)
					g.box(Vector3(0,c[4]+.13,-.3),Vector3(1.4,.09,.3),DARK)
					for x in [-.46,.46]:
						g.solid(Vector3(x,c[4]+.2,-.3),Vector3(.44,.15,.27),("b8291f" if x>0 else "2f5fa6") if not burnt else DARK,.84)
						g.box(Vector3(x,c[4]+.21,-.155),Vector3(.3,.07,.02),"e6d9c8" if not burnt else DARK)
					g.solid(Vector3(0,.52,s.f+.18),Vector3(1.3,.34,.1),BLACK,.9)
					for x in [-.42,.42]:g.box(Vector3(x,.6,s.f+.2),Vector3(.09,.56,.09),BLACK)
					g.rod(Vector3(-.6,.98,-1.9),Vector3(-.62,1.8,-2.),.012,BLACK,1.,4)
				"van":
					band(g,s,-2.4,1.3,1.35,1.75,TRIM)
					for side in [-1,1]:
						if kind=="van" and not look.get("medic",false):letters(g,"MOVERS",Vector3(side*1.08,1.72,-1.1),Vector3(0,0,-side),Vector3.UP,.34,TRIM)
						g.box(Vector3(side*1.02,1.2,-1.),Vector3(.05,.05,2.),DARK)
					for x in [-.7,.7]:g.rod(Vector3(x,c[4]+.18,-2.2),Vector3(x,c[4]+.18,.9),.03,P.CAST,1.,5)
					for z in [-2.,-.6,.8]:g.rod(Vector3(-.78,c[4]+.18,z),Vector3(.78,c[4]+.18,z),.03,P.CAST,1.,5)
					if not burnt:P.ladder(g,Vector3(-.3,c[4]+.24,-2.),Vector3(-.36,c[4]+.24,.9),.4,8,"b98f4a")
				"minibus":
					g.solid(Vector3(0,c[4]+.2,-1.),Vector3(1.1,.24,1.1),"a9a48f" if not burnt else DARK,.86)
					for i in 5:g.box(Vector3(i*.18-.36,c[4]+.33,-1.),Vector3(.08,.03,.9),DARK)
					for side in [-1,1]:letters(g,"LINE 7",Vector3(side*1.13,1.,-.5),Vector3(0,0,-side),Vector3.UP,.22,"e3d8bd")
					rack(g,[c[0],.1,c[2],c[3],c[4]],s.w*.7,false)
		"pickup","jeep","ram","mrap":utility(g,kind,state,look)
		"bus":bus(g,state,look)
		"box","garbage","mixer":lorry(g,kind,state,look)
		"semi":semi(g,state,look)
		"army":army(g,state,look)
		"apc":apc(g,state,bare,rolling)
		"tank":tank(g,state)
		"drone":drone(g,state)
		"moto":moto(g,state,bare)
		"bicycle":bicycle(g,state)
		"quad":quad(g,state,bare)
	var tall={"suv":1.2,"van":0.,"minibus":0.}.get(kind,.95 if CARS.has(kind) and not CARS[kind].get("bed",false) and not kind in ["bus","rigid"] else 0.)
	match state:
		LEFT:
			overgrow(g,foot,foot.y,tall)
			crumbs(g,foot,1.)
		DENTED:
			crumbs(g,foot,3.)
			dent(g,kind,foot)
		BURNT:scorch(g,foot)

static func dent(g,kind,foot):
	if kind in ["moto","bicycle","quad","drone","tank","apc"]:return
	var y=.95 if foot.y<2.9 else 1.3
	crush(g,Vector3(foot.x*.55,y*.8,foot.y),1.45,Vector3(-.16,-.12,-.62),.5)
	crush(g,Vector3(-foot.x,y*.8,-foot.y*.34),.95,Vector3(.34,-.03,.05),.35)
	if foot.y<4.:crush(g,Vector3(.35,2.3 if y>1. else 1.65,0),1.,Vector3(0,-.2,0),.5)

static func rack(g,c,w,loaded):
	var y=c[4]+.2
	for side in [-1,1]:
		g.rod(Vector3(side*w,y,c[1]+.1),Vector3(side*w,y,c[2]-.05),.028,P.CAST,1.,5)
		for z in [c[1]+.2,c[2]-.15]:g.rod(Vector3(side*w,y,z),Vector3(side*w,y-.12,z),.025,P.CAST,1.,4)
	for i in 4:g.rod(Vector3(-w,y,lerpf(c[1]+.2,c[2]-.15,i/3.)),Vector3(w,y,lerpf(c[1]+.2,c[2]-.15,i/3.)),.02,P.CAST,1.,4)
	if loaded:
		P.suitcase(g,Vector3(-.3,y+.02,c[1]+.6),"7a3f30",Vector3(0,.1,0))
		P.suitcase(g,Vector3(.36,y+.02,c[1]+.7),"4d6470",Vector3(0,1.5,0))
		g.rod(Vector3(-.6,y+.16,c[1]+1.45),Vector3(.6,y+.16,c[1]+1.5),.17,"77693f",1.,8)
		g.solid(Vector3(.1,y+.36,c[1]+.62),Vector3(.7,.2,.5),"8a7448",.8,Vector3(0,.4,0))

static func utility(g,kind,state,look):
	var s=CARS[kind]
	var burnt=state==BURNT
	look.rims="mud"
	look.tyre=.32 if kind!="mrap" else .38
	if state==DENTED:look.bonnet=2
	if burnt or state==LEFT and kind!="mrap":look.bonnet=1
	if kind in ["ram","mrap"]:look.bumper=DARK
	if kind=="mrap":look.glass=0 if state<BURNT else 3
	body(g,s,state,look)
	var c=s.cab
	var tub=s.low+.15
	match kind:
		"pickup":
			band(g,s,-2.4,2.3,1.2,1.52,TRIM)
			for side in [-1,1]:g.rod(Vector3(side*.78,1.1,-.42),Vector3(side*.7,2.02,-.5),.045,DARK)
			g.rod(Vector3(-.7,2.02,-.5),Vector3(.7,2.02,-.5),.045,DARK)
			for x in [-.45,-.15,.15,.45]:lamps(g,Vector3(x,2.14,-.44),Vector3(.2,.16,.1),LAMP,burnt)
			if not burnt and not look.bare:
				P.crate(g,Vector3(-.45,tub,-1.),Vector3(.8,.42,.6),"6d6a4a",.1)
				g.solid(Vector3(.52,tub+.24,-.86),Vector3(.3,.46,.24),"a33c2a",.94)
				P.wheel(g,Vector3(.3,tub+.34,-1.85),.36,.24)
				g.solid(Vector3(-.5,tub+.2,-1.9),Vector3(.7,.36,.8),"77693f",.7,Vector3(0,.2,0))
		"jeep":
			# Slatted nose, spare wheel, jerry cans, roll cage and canvas.
			for i in 7:g.box(Vector3((i-3)*.17,.9,s.f+.05),Vector3(.07,.34,.05),BLACK)
			var old=P.turn(g,Vector3(.35,1.02,s.b-.17),Vector3(0,PI*.5,0))
			if not burnt:P.wheel(g,Vector3.ZERO,.46,.24)
			g.frame=old
			for x in [-.5,-.86]:g.solid(Vector3(x,1.,s.b-.12),Vector3(.3,.5,.16),"5c6040",.92)
			for side in [-1,1]:
				P.tube(g,[Vector3(side*.92,1.16,-2.),Vector3(side*.86,2.,-1.7),Vector3(side*.86,2.02,-1.)],.05,DARK,5)
				letters(g,"07",Vector3(side*1.15,.95,-1.7),Vector3(0,0,-side),Vector3.UP,.26,"d8cfae")
				g.box(Vector3(side*.9,1.24,1.5),Vector3(.1,.14,.5),"5c6040")
			g.rod(Vector3(-.86,2.,-1.7),Vector3(.86,2.,-1.7),.05,DARK,1.,5)
			face(g,[Vector3(-.36,1.23,1.),Vector3(.36,1.23,1.),Vector3(.36,1.215,1.7),Vector3(-.36,1.215,1.7)],"d8cfae",Vector3.UP)
			star(g,Vector3(0,1.25,1.35),.28,"4c5338")
			g.rod(Vector3(-.95,1.2,-2.2),Vector3(-1.02,3.1,-2.35),.014,BLACK,1.,4)
			if not look.bare:
				P.crate(g,Vector3(0,tub,-1.7),Vector3(1.1,.4,.6),"5c6040",.05)
				gun_mount(g,Vector3(0,1.98,-.3))
		"ram":
			# A plough of welded beams, window bars and a wrecking frame.
			var z=s.f+.22
			for i in 5:g.box(Vector3(0,.34+.2*i,z+.05*absf(i-2)*-1.),Vector3(2.5-.12*absf(i-1.5),.17,.12),"7b5a38" if i%2 else "6b6660",Vector3(.16-.08*i,0,.02*sin(i*2.)))
			for x in [-1.,-.5,0.,.5,1.]:
				g.box(Vector3(x,.76,z+.09),Vector3(.13,1.16,.08),"4c4a48",Vector3(-.04,0,.03*sin(x*5.)))
				g.solid(Vector3(x,.95,z+.24),Vector3(.13,.13,.34),"8d877d",.1,Vector3(PI*.5,0,0),5)
			P.hazard(g,Vector3(0,1.36,z+.1),2.1,.16,9)
			for side in [-1,1]:
				g.rod(Vector3(side*.95,1.3,1.35),Vector3(side*.95,2.26,.8),.045,DARK)
				for i in 3:g.rod(Vector3(side*(.25+.22*i),1.32,1.36),Vector3(side*(.24+.2*i),2.2,.84),.026,"6b6660",1.,4)
				for i in 4:g.box(Vector3(side*(1.0),1.44+.2*i,.42),Vector3(.05,.05,1.),"6b6660")
				P.tube(g,[Vector3(side*1.02,.9,-.36),Vector3(side*1.06,1.4,-.46),Vector3(side*1.05,2.5,-.52)],.075,"5d5650",6)
				g.box(Vector3(side*1.19,.86,-1.1),Vector3(.07,.5,1.3),"7b4a30")
			g.box(Vector3(0,2.3,.2),Vector3(1.5,.06,.12),"6b6660")
			for x in [-.5,0.,.5]:lamps(g,Vector3(x,2.4,.3),Vector3(.26,.2,.12),LAMP,burnt)
			if not burnt and not look.bare:
				P.crate(g,Vector3(-.4,tub,-1.2),Vector3(.9,.5,.8),"6d5a42",.1)
				for i in 3:g.rod(Vector3(.3+.2*i,tub+.1,-2.5),Vector3(.25+.2*i,tub+.16,-.7),.06,"7b4a30")
		"mrap":
			for side in [-1,1]:
				for z in [-1.3,-.35,.52]:g.box(Vector3(side*1.07,1.72,z),Vector3(.07,.62,.62),"4f5544")
				for i in 9:g.rod(Vector3(side*1.2,.95,-2.3+i*.44),Vector3(side*1.2,1.34,-2.3+i*.44),.022,P.CAST,1.,4)
				g.box(Vector3(side*1.22,.93,-.6),Vector3(.08,.06,3.7),DARK)
				g.solid(Vector3(side*.9,1.5,-2.2),Vector3(.36,.3,.6),"5c6040",.92)
				for x in [.3,.8]:g.rod(Vector3(side*x,2.55,-2.1),Vector3(side*x,2.75,-2.1),.07,DARK,1.,8)
			g.solid(Vector3(0,2.6,-1.),Vector3(1.24,.16,1.24),"565c48",.95,Vector3.ZERO,12)
			for i in 6:g.box(Vector3((i-2.5)*.3,1.28,s.f+.02),Vector3(.12,.24,.08),BLACK)
			g.solid(Vector3(0,.7,s.f+.2),Vector3(2.3,.44,.26),"4c4f45",.8)
			letters(g,"UNIT 4",Vector3(0,1.33,s.f-.5),Vector3.RIGHT,Vector3(0,.13,-1.).normalized(),.3,"d0c6a0")
			if not look.bare:turret(g,Vector3(0,2.62,-1.))

static func star(g,p,r,tint):
	var pts=[]
	for i in 10:pts.append(p+Vector3(sin(i*PI/5.),0,cos(i*PI/5.))*r*(1. if i%2==0 else .42))
	for i in 10:face(g,[p,pts[i],pts[(i+1)%10]],tint,Vector3.UP)

static func gun_mount(g,p):
	g.rod(p,p+Vector3(0,.34,0),.05,DARK)
	g.box(p+Vector3(0,.42,.05),Vector3(.17,.2,.62),"3a3c3a")
	g.rod(p+Vector3(0,.44,.34),p+Vector3(0,.44,1.22),.042,"2a2b2c",.8,8)
	g.rod(p+Vector3(0,.44,.4),p+Vector3(0,.44,.8),.07,"3f4140",1.,8)
	g.box(p+Vector3(.22,.36,.05),Vector3(.24,.24,.3),"5c6040")
	for s in [-1,1]:
		g.box(p+Vector3(s*.26,.46,.3),Vector3(.32,.5,.04),"59604a",Vector3(0,s*-.3,0))
		g.rod(p+Vector3(s*.06,.36,-.28),p+Vector3(s*.1,.3,-.46),.025,BLACK)

static func turret(g,p):
	g.solid(p+Vector3(0,.12,0),Vector3(1.05,.26,1.05),"4c5241",.92,Vector3.ZERO,10)
	for s in [-1,1]:g.solid(p+Vector3(s*.42,.48,.02),Vector3(.14,.62,.92),"59604a",.86)
	g.solid(p+Vector3(0,.52,.46),Vector3(.86,.6,.12),"59604a",.88)
	g.box(p+Vector3(0,.64,.53),Vector3(.3,.16,.03),GLASS)
	g.box(p+Vector3(0,.55,.4),Vector3(.24,.26,.7),"34363a")
	g.rod(p+Vector3(0,.56,.7),p+Vector3(0,.56,1.72),.062,"26282a",.86,8)
	g.rod(p+Vector3(0,.56,1.6),p+Vector3(0,.56,1.76),.09,"1f2123",1.,8)
	g.box(p+Vector3(.3,.42,.2),Vector3(.26,.3,.42),"6b6a48")

static func bus(g,state,look):
	var s=CARS.bus
	var burnt=state==BURNT
	look.two=TRIM
	look.rims="truck"
	look.tyre=.34
	look.air=false
	look.erase("door")
	body(g,s,state,look)
	band(g,s,-4.5,4.4,1.5,1.72,TRIM)
	var y=s.cab[4]
	g.solid(Vector3(0,y+.24,-1.6),Vector3(1.6,.32,2.4),"a39d88" if not burnt else DARK,.86)
	for i in 8:g.box(Vector3(0,y+.41,-2.6+i*.28),Vector3(1.2,.03,.1),DARK)
	for z in [1.1,3.]:
		g.box(Vector3(.1,y+.13,z),Vector3(.8,.08,.8),DEEP)
		g.box(Vector3(.1,y+.18,z),Vector3(.6,.04,.6),PALE)
	g.box(Vector3(0,y-.16,s.f+.04),Vector3(1.7,.32,.08),BLACK)
	if not burnt:letters(g,"LINE 40",Vector3(0,y-.16,s.f+.09),Vector3.RIGHT,Vector3.UP,.2,"f0b63c")
	# Folding doors on the kerb side, one jammed half open.
	for z in [3.86,-.98]:
		g.box(Vector3(1.255,1.5,z),Vector3(.05,2.,.98),"2b2d30")
		for k in 2:g.box(Vector3(1.29+.1*k*int(state>0),1.52,z+(k-.5)*.45),Vector3(.04,1.8,.4),GLASS if not burnt else DARK,Vector3(0,.5*int(state>0)*(k*2-1),0))
		g.box(Vector3(1.3,.52,z),Vector3(.12,.08,1.),"b98f3a")
	for side in [-1,1]:
		letters(g,"CITY LINE",Vector3(side*1.262,1.06,1.45),Vector3(0,0,-side),Vector3.UP,.3,"e3d8bd")
		for i in 5:g.box(Vector3(side*1.2,.72,-4.3+i*.13),Vector3(.09,.36,.05),BLACK)
		g.box(Vector3(side*1.46,2.42,4.6),Vector3(.12,.44,.24),BLACK)
		g.rod(Vector3(side*1.15,2.7,4.5),Vector3(side*1.46,2.6,4.6),.03,BLACK,1.,4)
	g.rod(Vector3(-.8,y+.1,-4.3),Vector3(-.8,y+.44,-4.42),.07,DARK,1.,8)
	if state==LEFT:
		# Survivors boarded up two windows and left a message on the roof.
		for z in [.0,-2.]:
			for k in 3:g.box(Vector3(1.24,1.7+.34*k,z),Vector3(.06,.22,1.05),"8d6a46",Vector3(.1*sin(k*2.),0,0))
		letters(g,"HELP",Vector3(0,y+.11,.7),Vector3.RIGHT,Vector3.FORWARD,.7,"e0d6bb")

static func chassis(g,from,to,axles,r,state,wide=1.,bare=false):
	for side in [-1,1]:
		g.box(Vector3(side*.42,r+.18,(from+to)*.5),Vector3(.14,.26,to-from),"3b3836")
		for z in axles:
			for k in (0 if bare else 2):tyre(g,Vector3(side*(1.02*wide-.3*k),r,z),r,.27,side,"truck",.06 if state==LEFT and side>0 else 0.,state==BURNT)
			var last=null
			for i in 5:
				var a=PI*(.12+.19*i)
				var q=Vector3(side*(.98*wide),r+sin(a)*(r+.1),z+cos(a)*(r+.1))
				if last!=null:face(g,[last-Vector3(side*.42,0,0),last+Vector3(side*.18,0,0),q+Vector3(side*.18,0,0),q-Vector3(side*.42,0,0)],DARK,Vector3.UP)
				last=q
	for z in axles:g.rod(Vector3(-.9,r,z),Vector3(.9,r,z),.1,"4c443d")

static func under(g,z,state):
	for side in [-1,1]:
		g.rod(Vector3(side*.95,.7,z-.55),Vector3(side*.95,.7,z+.5),.27,"7d7a72",1.,10)
		for k in [-.3,.25]:g.rod(Vector3(side*.95,.7,z+k),Vector3(side*.95,.7,z+k+.06),.285,DARK,1.,10)
	if state<BURNT:g.box(Vector3(-1.1,.92,z+.1),Vector3(.2,.1,.4),"b98f3a")

static func lorry(g,kind,state,look):
	var s=CARS.rigid
	var burnt=state==BURNT
	look.rims="truck"
	look.tyre=.3
	if state!=LEFT:look.erase("door")
	body(g,s,state,look)
	var r=.52
	chassis(g,-3.4,1.2,[-1.8] if kind=="box" else [-1.45,-2.55],r,state)
	under(g,.35,state)
	for side in [-1,1]:g.rod(Vector3(side*1.02,1.3,1.02),Vector3(side*1.02,2.95,.98),.065,"85807a" if not burnt else DARK,1.,8)
	g.box(Vector3(0,.62,-3.45),Vector3(2.3,.2,.14),DARK)
	P.hazard(g,Vector3(0,.62,-3.535),2.1,.13,9,P.WARN,DARK,Vector3(0,PI,0))
	for side in [-1,1]:lamps(g,Vector3(side*.95,.86,-3.47),Vector3(.26,.16,.08),TAIL,burnt)
	match kind:
		"box":
			var y=2.02
			g.box(Vector3(0,y,-1.24),Vector3(2.42,2.2,4.3),TRIM)
			for side in [-1,1]:
				for i in 9:g.box(Vector3(side*1.22,y,-3.3+i*.515),Vector3(.05,2.1,.06),TRIM_DEEP)
				for h in [-1.08,1.08]:g.box(Vector3(side*1.22,y+h,-1.24),Vector3(.08,.1,4.34),P.CAST)
				band_flat(g,side*1.262,y-.55,-3.2,.8,.3)
				letters(g,"NORTH ICE",Vector3(side*1.27,y+.3,-1.24),Vector3(0,0,-side),Vector3.UP,.62,"4a6470")
			for i in 5:g.box(Vector3(0,y+1.11,-3.+i*.88),Vector3(2.36,.03,.08),TRIM_DEEP)
			g.solid(Vector3(0,2.72,1.3),Vector3(1.8,.7,.7),"8f8b80",.6)
			for i in 4:g.box(Vector3(0,2.5+i*.13,1.66),Vector3(1.4,.05,.05),DARK)
			if state==LEFT:
				# One rear door hangs open on the load.
				g.box(Vector3(.62,y,-3.36),Vector3(1.12,2.,.05),"211f1f")
				var old=P.turn(g,Vector3(1.2,y,-3.4),Vector3(0,-1.05,0))
				g.box(Vector3(-.55,0,0),Vector3(1.1,2.,.06),TRIM)
				g.frame=old
				P.crate(g,Vector3(.7,1.02,-3.),Vector3(.8,.6,.6),"8d6a46",.2)
				P.crate(g,Vector3(.4,0,-4.05),Vector3(.7,.5,.6),"8d6a46",.5)
			for side in [-1,1]:g.box(Vector3(side*.58,y,-3.4),Vector3(1.06,1.96,.04),TRIM_DEEP if side<0 or state!=LEFT else "2a2726")
			for x in [-.28,.28]:g.rod(Vector3(x,1.1,-3.44),Vector3(x,2.95,-3.44),.03,P.CHROME,1.,5)
			for i in 6:P.scab(g,Vector3(sin(i*2.4)*.9,y+1.112,cos(i*3.1)*1.7-1.2),.7,.2,P.RUST,i,i)
		"garbage":
			var y=1.96
			g.solid(Vector3(0,y,-.9),Vector3(2.4,2.05,3.4),COAT,.93)
			for side in [-1,1]:
				for i in 7:g.box(Vector3(side*1.2,y-.05,-2.35+i*.48),Vector3(.09,1.9,.1),DEEP)
				letters(g,"WASTE",Vector3(side*1.262,y+.3,-.9),Vector3(0,0,-side),Vector3.UP,.5,"dcd2b4")
			# Compactor: raised tailgate, hydraulic rams, blade and rubbish.
			g.box(Vector3(0,1.3,-2.95),Vector3(2.3,.5,1.),DEEP)
			g.box(Vector3(0,1.46,-3.),Vector3(2.,.3,.8),"1f1d1c")
			for side in [-1,1]:
				g.solid(Vector3(side*1.14,1.95,-2.95),Vector3(.12,1.9,1.1),COAT,.6)
				g.rod(Vector3(side*1.24,1.2,-3.1),Vector3(side*1.22,2.7,-2.5),.07,P.CHROME,.7,8)
				g.rod(Vector3(side*1.24,1.2,-3.1),Vector3(side*1.23,1.95,-2.8),.11,"b98f3a",1.,8)
			g.box(Vector3(0,2.72,-2.72),Vector3(2.2,.12,.9),COAT,Vector3(-.36,0,0))
			g.box(Vector3(0,2.05,-2.75),Vector3(1.96,.12,.9),"5b5650",Vector3(.7,0,0))
			for i in 8:g.solid(Vector3(sin(i*2.4)*.75,1.62+.08*(i%3),-3.05+.2*cos(i*3.)),Vector3(.5,.34,.42),["2b2b2f","3a3a3e","a7814f","2b2b2f","c2bba6","53606a"][i%6],.62,Vector3(0,i,.1))
			for i in 3:g.solid(Vector3(sin(i*2.)*.8,.14,-3.9-.1*i),Vector3(.46,.28,.4),["2b2b2f","3a3a3e","a7814f"][i],.6)
			for i in 4:g.box(Vector3(0,y+1.04,-2.1+i*.72),Vector3(2.2,.05,.1),DEEP)
			g.solid(Vector3(0,2.72,1.7),Vector3(.3,.16,.3),AMBER,.8)
		"mixer":
			var a=Vector3(0,1.75,.72)
			var b=Vector3(0,2.35,-2.75)
			var steps=[[0.,.5],[.12,.86],[.34,1.16],[.62,1.14],[.86,.74],[1.,.52]]
			var old=g.frame
			g.frame=old*Transform3D(Basis(Quaternion(Vector3.UP,(b-a).normalized())),a)
			var len=a.distance_to(b)
			for i in 5:
				var lo=steps[i]
				var hi=steps[i+1]
				var mid=(lo[0]+hi[0])*.5*len
				g.solid(Vector3(0,mid,0),Vector3(lo[1]*2.,(hi[0]-lo[0])*len+.02,lo[1]*2.),TRIM if i%2 else COAT,hi[1]/lo[1],Vector3.ZERO,14)
			# Two painted spirals make the drum read from above.
			for k in 2:
				var last=null
				for i in 22:
					var t=i/21.
					var rad=0.
					for j in 5:
						if t>=steps[j][0]:rad=remap(minf(t,steps[j+1][0]),steps[j][0],steps[j+1][0],steps[j][1],steps[j+1][1])
					var ang=t*8.+k*PI
					var q=Vector3(cos(ang)*rad,t*len,sin(ang)*rad)
					if last!=null:g.rod(last,q,.055,"b0402c" if not burnt else DARK,1.,4)
					last=q
			g.frame=old
			for side in [-1,1]:
				g.rod(Vector3(side*.9,.9,.7),Vector3(side*.4,1.7,.75),.09,DARK)
				g.rod(Vector3(side*.95,.9,-2.3),Vector3(side*.75,2.1,-2.5),.1,DARK)
			g.solid(Vector3(0,3.02,-3.02),Vector3(1.1,.62,.9),DEEP,1.4)
			g.box(Vector3(0,1.6,-3.5),Vector3(.5,.07,1.5),"8f8b80",Vector3(-.72,0,0))
			for side in [-1,1]:g.box(Vector3(side*.26,1.66,-3.5),Vector3(.05,.18,1.5),"77736a",Vector3(-.72,0,0))
			P.ladder(g,Vector3(1.,.9,-3.1),Vector3(.8,3.,-3.05),.36,8)
			g.solid(Vector3(-.98,1.5,.98),Vector3(.5,.8,.5),"8fa3a5",1.,Vector3.ZERO,10)

static func band_flat(g,x,y,from,to,h):
	face(g,[Vector3(x,y,from),Vector3(x,y,to),Vector3(x,y+h,to),Vector3(x,y+h,from)],"9a4a35",Vector3(signf(x),0,0))

static func semi(g,state,look):
	var s=CARS.tractor
	var burnt=state==BURNT
	look.rims="truck"
	look.tyre=.32
	body(g,s,state,look)
	chassis(g,1.4,3.2,[1.75,2.75],.56,state)
	under(g,3.75,state)
	# Sleeper, deflector, stacks, visor and horns.
	g.solid(Vector3(0,3.12,3.7),Vector3(1.9,.62,1.1),COAT,.62,Vector3(0,0,0),8,Vector3(0,0,-.16))
	for side in [-1,1]:
		g.rod(Vector3(side*1.14,1.,2.96),Vector3(side*1.14,3.7,2.96),.09,"9a968c" if not burnt else DARK,1.,8)
		g.rod(Vector3(side*1.14,1.5,2.96),Vector3(side*1.14,2.5,2.96),.13,"77736a",1.,8)
		g.rod(Vector3(side*.4,3.05,4.2),Vector3(side*.4,3.05,4.66),.05,P.CHROME,1.5,6)
	g.box(Vector3(0,2.86,4.62),Vector3(2.,.1,.42),DEEP,Vector3(.35,0,0))
	for i in 5:g.solid(Vector3((i-2)*.36,3.,4.44),Vector3(.12,.08,.1),AMBER if not burnt else DARK)
	g.solid(Vector3(0,.9,6.34),Vector3(2.3,.5,.16),P.CHROME if not burnt else DARK,.94)
	g.solid(Vector3(0,1.12,2.1),Vector3(1.1,.14,1.1),"4c4844",1.,Vector3.ZERO,10)
	# Trailer: corrugated box, landing gear, bogie, doors.
	var y=2.32
	var mid=-1.76
	g.box(Vector3(0,y,mid),Vector3(2.46,2.44,8.8),TRIM)
	for side in [-1,1]:
		for i in 18:g.box(Vector3(side*1.235,y,mid-4.15+i*.488),Vector3(.05,2.3,.13),TRIM_DEEP)
		for h in [-1.2,1.2]:g.box(Vector3(side*1.24,y+h,mid),Vector3(.09,.13,8.84),P.CAST)
		for z in [-4.4,4.4]:g.box(Vector3(side*1.22,y,mid+z),Vector3(.12,2.46,.12),P.CAST)
		letters(g,"HARLAN",Vector3(side*1.29,y+.2,mid+.4),Vector3(0,0,-side),Vector3.UP,1.,"dcd2b4")
		g.box(Vector3(side*.86,.72,.9),Vector3(.14,.86,.14),"57524c")
		g.box(Vector3(side*.86,.1,.9),Vector3(.4,.08,.4),"57524c")
		for i in 6:g.box(Vector3(side*1.2,.92,mid-1.7+i*.5),Vector3(.04,.3,.45),"6d6a64")
	for i in 11:g.box(Vector3(0,y+1.235,mid-4.1+i*.82),Vector3(2.4,.03,.07),TRIM_DEEP)
	for i in 10:P.scab(g,Vector3(sin(i*2.4)*.95,y+1.24,mid+cos(i*1.9)*3.9),.9,.24,P.RUST,i,i*1.3)
	chassis(g,-6.1,1.1,[-4.1,-5.2],.52,state)
	for x in [-.3,.3]:g.rod(Vector3(x,1.2,-6.2),Vector3(x,3.4,-6.2),.035,P.CHROME,1.,5)
	g.box(Vector3(0,y,-6.18),Vector3(.04,2.3,.03),"1f1e20")
	for side in [-1,1]:
		g.box(Vector3(side*.6,y,-6.17),Vector3(1.1,2.2,.03),TRIM_DEEP)
		lamps(g,Vector3(side*.98,.94,-6.14),Vector3(.3,.16,.08),TAIL,burnt)
	P.hazard(g,Vector3(0,.72,-6.16),2.1,.13,9,P.WARN,DARK,Vector3(0,PI,0))
	if state==LEFT:
		face(g,[Vector3(1.292,1.7,-3.2),Vector3(1.292,2.1,-1.7),Vector3(1.292,2.9,-2.),Vector3(1.292,2.6,-3.1)],"201e1e",Vector3.RIGHT)
		letters(g,"NO FOOD",Vector3(-1.3,1.6,-4.2),Vector3(0,0,1),Vector3.UP,.42,"b0402c")

static func army(g,state,look):
	var s=CARS.army
	var burnt=state==BURNT
	look.rims="mud"
	look.tyre=.34
	look.bumper="4c4f45"
	if state==DENTED:look.bonnet=2
	if state==LEFT or burnt:look.bonnet=1
	body(g,s,state,look)
	chassis(g,-3.4,1.3,[-1.1,-2.3],.58,state,1.,look.get("rolling",false))
	under(g,.4,state)
	g.box(Vector3(0,1.32,-1.2),Vector3(2.4,.12,4.5),DEEP)
	for side in [-1,1]:
		g.box(Vector3(side*1.18,1.6,-1.2),Vector3(.07,.5,4.5),COAT)
		for i in 7:g.box(Vector3(side*1.22,1.6,-3.3+i*.7),Vector3(.05,.52,.09),DEEP)
		letters(g,"ARMY 12",Vector3(side*1.16,1.06,1.86),Vector3(0,0,-side),Vector3.UP,.2,"d0c6a0")
		g.box(Vector3(side*.92,1.52,-1.2),Vector3(.34,.06,4.1),"8d6a46")
	g.box(Vector3(0,1.6,-3.42),Vector3(2.4,.5,.07),COAT)
	# Canvas over five hoops, torn open at the back when abandoned.
	var cloth="77704a" if not burnt else "2f2b29"
	var arc=[[1.17,1.84],[1.12,2.62],[.82,3.],[0,3.12],[-.82,3.],[-1.12,2.62],[-1.17,1.84]]
	for i in 6:
		var a=-3.35+i*.86
		for k in 6:
			var u=Vector3(arc[k][0],arc[k][1],a)
			var v=Vector3(arc[k+1][0],arc[k+1][1],a)
			g.rod(u,v,.035,"57524c",1.,4)
			if i==5 or burnt:continue
			if state in [LEFT,DENTED] and (i==0 and k in [2,3,4] or i==2 and k in [1,2]):continue
			var sag=Vector3(0,-.05,0)
			var n=(u+v)*.5-Vector3(0,2.,a)
			var mu=(u+Vector3(0,0,.43))+sag
			var mv=(v+Vector3(0,0,.43))+sag
			var tint=Color(cloth).darkened(.05*((i+k)%3))
			face(g,[u,v,mv,mu],tint,n)
			face(g,[mu,mv,v+Vector3(0,0,.86),u+Vector3(0,0,.86)],tint.darkened(.06),n)
	if not burnt:
		face(g,[Vector3(-1.12,1.9,.95),Vector3(1.12,1.9,.95),Vector3(.8,2.98,.95),Vector3(-.8,2.98,.95)],Color(cloth).darkened(.15),Vector3(0,0,1))
		face(g,[Vector3(-1.13,1.86,-3.38),Vector3(-.2,1.9,-3.38),Vector3(-.5,3.02,-3.38),Vector3(-1.,2.8,-3.38)],Color(cloth).darkened(.12),Vector3(0,0,-1))
		for i in 3:P.crate(g,Vector3(.45*(i%2)-.1,1.38,-2.9+i*.85),Vector3(.8,.44,.6),"5c6040",.2*i)
	if state==PARKED:star(g,Vector3(0,1.54,2.86),.26,"d0c6a0")

static func apc(g,state,bare=false,rolling=false):
	var burnt=state==BURNT
	var drop=-.12 if burnt else 0.
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(Vector3(.0,0,.02*int(state>0))),Vector3(0,drop,0))
	# Faceted hull: lower wedge, upper sloped sides, glacis and rear ramp.
	var lo=[[-3.05,.66,.92],[2.35,.62,.92],[3.2,1.02,.8]]
	var wide=[[-3.12,1.26,1.32],[2.2,1.22,1.32],[3.24,1.16,1.02]]
	var top=[[-2.95,2.02,.94],[1.3,2.02,.96],[2.32,1.6,.92]]
	for side in [-1,1]:
		var out=Vector3(side,0,0)
		for i in 2:
			face(g,[Vector3(side*lo[i][2],lo[i][1],lo[i][0]),Vector3(side*lo[i+1][2],lo[i+1][1],lo[i+1][0]),Vector3(side*wide[i+1][2],wide[i+1][1],wide[i+1][0]),Vector3(side*wide[i][2],wide[i][1],wide[i][0])],DEEP,out+Vector3(0,-.6,0))
			face(g,[Vector3(side*wide[i][2],wide[i][1],wide[i][0]),Vector3(side*wide[i+1][2],wide[i+1][1],wide[i+1][0]),Vector3(side*top[i+1][2],top[i+1][1],top[i+1][0]),Vector3(side*top[i][2],top[i][1],top[i][0])],COAT,out+Vector3(0,.4,0))
	for i in 2:face(g,[Vector3(-top[i][2],top[i][1],top[i][0]),Vector3(top[i][2],top[i][1],top[i][0]),Vector3(top[i+1][2],top[i+1][1],top[i+1][0]),Vector3(-top[i+1][2],top[i+1][1],top[i+1][0])],PALE,Vector3.UP)
	face(g,[Vector3(-.92,1.6,2.32),Vector3(.92,1.6,2.32),Vector3(1.02,1.16,3.24),Vector3(-1.02,1.16,3.24)],COAT,Vector3(0,1,.6))
	face(g,[Vector3(-1.02,1.16,3.24),Vector3(1.02,1.16,3.24),Vector3(.8,1.02,3.2),Vector3(-.8,1.02,3.2)],DEEP,Vector3(0,-.4,1))
	face(g,[Vector3(-.8,1.02,3.2),Vector3(.8,1.02,3.2),Vector3(.92,.62,2.35),Vector3(-.92,.62,2.35)],DEEP,Vector3(0,-1,.6))
	face(g,[Vector3(-1.32,1.26,-3.12),Vector3(1.32,1.26,-3.12),Vector3(.94,2.02,-2.95),Vector3(-.94,2.02,-2.95)],COAT,Vector3(0,0,-1))
	face(g,[Vector3(-1.32,1.26,-3.12),Vector3(1.32,1.26,-3.12),Vector3(.92,.66,-3.05),Vector3(-.92,.66,-3.05)],DEEP,Vector3(0,0,-1))
	g.box(Vector3(0,1.36,-3.14),Vector3(1.5,1.1,.06),DEEP)
	for side in [-1,1]:
		for i in 6:g.box(Vector3(side*1.16,1.66,-2.4+i*.72),Vector3(.06,.5,.05),"1f1e20",Vector3(0,0,side*.46))
		for i in 3:g.box(Vector3(side*1.14,1.72,-1.9+i*1.1),Vector3(.05,.16,.34),GLASS if not burnt else DARK,Vector3(0,0,side*.46))
		g.box(Vector3(side*1.36,1.2,-.4),Vector3(.16,.06,4.9),DEEP)
		g.solid(Vector3(side*1.22,1.5,-2.5),Vector3(.26,.34,.8),"5c6040",.9)
		g.solid(Vector3(side*1.2,1.52,1.7),Vector3(.24,.3,.6),"77693f",.8)
		lamps(g,Vector3(side*.78,1.34,3.02),Vector3(.26,.2,.14),LAMP,burnt)
		g.rod(Vector3(side*.6,.86,3.1),Vector3(side*.6,.86,3.34),.07,P.CAST)
		letters(g,"A 71",Vector3(side*1.21,1.6,.4),Vector3(0,0,-side),Vector3(-side*.44,.9,0),.32,"d0c6a0")
	g.box(Vector3(0,1.42,2.75),Vector3(1.5,.06,.1),DARK,Vector3(.44,0,0))
	for i in 4:g.rod(Vector3(-.3+i*.2,1.96,-2.2),Vector3(-.3+i*.2,2.06,-2.2),.05,DARK)
	for v in [[-.45,1.05],[.45,1.05],[-.45,-2.3],[.45,-2.3]]:
		g.solid(Vector3(v[0],2.05,v[1]),Vector3(.56,.09,.56),DEEP,.92,Vector3.ZERO,10)
		g.box(Vector3(v[0],2.12,v[1]),Vector3(.2,.05,.06),DARK)
	g.box(Vector3(-.44,2.1,1.36),Vector3(.4,.12,.05),GLASS if not burnt else DARK)
	P.sandbags(g,Vector3(-.9,2.02,-1.9),Vector3(-.9,2.02,-.9),1,"8f8059")
	g.rod(Vector3(.85,2.,-2.7),Vector3(.9,3.7,-2.9),.018,BLACK,1.,4)
	if not bare:apc_turret(g,Vector3(0,2.02,-.55),0. if state==PARKED else .5,burnt)
	g.frame=old
	if not bare and not rolling:
		for side in [-1,1]:
			for i in 4:tyre(g,Vector3(side*1.17,.54,2.05-i*1.36),.54,.36,side,"mud",.08 if state in [LEFT,DENTED] and i==1 else 0.,burnt)
	for side in [-1,1]:
		for i in 4:g.solid(Vector3(side*1.2,1.13,2.05-i*1.36),Vector3(.44,.12,1.2),DEEP,.9)

static func apc_turret(g,p,turn=0.,burnt=false):
	var old=P.turn(g,p,Vector3(0,turn,0))
	g.solid(Vector3(0,.1,0),Vector3(1.6,.2,1.6),DEEP,.95,Vector3.ZERO,12)
	g.solid(Vector3(0,.42,.05),Vector3(1.5,.5,1.6),COAT,.68)
	g.box(Vector3(.0,.46,.8),Vector3(.36,.3,.4),"3a3c3a")
	g.rod(Vector3(0,.46,.9),Vector3(0,.46,2.35),.07,"2a2b2c",.86,8)
	g.rod(Vector3(0,.46,2.2),Vector3(0,.46,2.42),.1,"1f2123",1.,8)
	g.rod(Vector3(.26,.44,.8),Vector3(.26,.44,1.5),.035,"2a2b2c")
	g.solid(Vector3(-.3,.72,-.2),Vector3(.6,.12,.6),DEEP,.9,Vector3.ZERO,10)
	g.box(Vector3(.36,.74,.2),Vector3(.24,.18,.28),GLASS if not burnt else DARK)
	for s in [-1,1]:
		for i in 3:g.rod(Vector3(s*(.66+.03*i),.4,.3-.2*i),Vector3(s*(.92+.03*i),.58,.42-.2*i),.055,DARK,1.,6)
	g.solid(Vector3(0,.4,-.86),Vector3(1.1,.4,.34),"77693f",.8)
	g.frame=old

static func tank(g,state,sound=false,gun=true):
	var burnt=state==BURNT
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(Vector3(.02,0,-.03)),Vector3(0,0,0))
	g.solid(Vector3(0,.78,-.1),Vector3(1.9,.6,5.7),DEEP,1.06,Vector3.ZERO,4)
	face(g,[Vector3(-1.05,1.28,1.7),Vector3(1.05,1.28,1.7),Vector3(1.,.82,3.05),Vector3(-1.,.82,3.05)],COAT,Vector3(0,1,.6))
	face(g,[Vector3(-1.,.82,3.05),Vector3(1.,.82,3.05),Vector3(.95,.42,2.5),Vector3(-.95,.42,2.5)],DEEP,Vector3(0,-.4,1))
	g.box(Vector3(0,1.2,-.7),Vector3(2.1,.2,4.8),COAT)
	for i in 9:g.box(Vector3(0,1.32,-3.+i*.15),Vector3(1.7,.06,.08),"26272a")
	for side in [-1,1]:
		var x=side*1.27
		var loop=[]
		for v in [[-2.75,.72],[-2.62,1.02],[2.55,1.],[2.86,.72],[2.5,.3],[2.,.09],[-2.05,.09],[-2.55,.34]]:loop.append(Vector2(v[0],v[1]))
		for i in 8:
			var a=loop[i]
			var b=loop[(i+1)%8]
			# The right track has run off its wheels and lies behind the hull.
			if side>0 and i in [7,0] and not sound:continue
			var n=0 if sound else maxi(1,int(a.distance_to(b)/.24))
			for k in n:
				var q=a.lerp(b,(k+.5)/n)
				g.box(Vector3(x,q.y,q.x),Vector3(.5,.09,.2),"3b3836" if k%2 else "4a4642",Vector3(-(b-a).angle(),0,0))
		for i in (0 if sound else 6):
			g.rod(Vector3(x-.2,.42,-1.95+i*.8),Vector3(x+.2,.42,-1.95+i*.8),.33,"4c4a44",1.,12)
			g.rod(Vector3(x+side*.2,.42,-1.95+i*.8),Vector3(x+side*.24,.42,-1.95+i*.8),.16,"77736a",1.,8)
		g.rod(Vector3(x-.2,.7,-2.55),Vector3(x+.2,.7,-2.55),.28,"5b5650",1.,10)
		g.box(Vector3(x,1.16,-.1),Vector3(.62,.07,5.3),COAT)
		for i in 5:
			if side>0 and i==1 and not sound:continue
			g.box(Vector3(x+side*.3,.92,-2.1+i*1.04),Vector3(.05,.44,.98),DEEP,Vector3(0,0,side*.05))
		for i in 3:g.solid(Vector3(x,1.36,-1.9+i*1.2),Vector3(.46,.3,.8),"5c6040" if i%2 else "77693f",.9)
	for i in (0 if sound else 9):g.box(Vector3(1.28+.05*sin(i*2.),.06,-2.9-i*.24),Vector3(.5,.09,.2),"4a4642",Vector3(0,.1*sin(i),0))
	# Turret knocked askew, gun drooping, one hatch blown open.
	var t=P.turn(g,Vector3(.05,1.32,.05),Vector3(.0,.42,.05) if not sound else Vector3.ZERO)
	g.solid(Vector3(0,.1,0),Vector3(1.9,.2,1.9),DARK,1.,Vector3.ZERO,14)
	g.solid(Vector3(0,.5,-.05),Vector3(2.,.66,2.5),COAT,.72)
	g.solid(Vector3(0,.48,1.2),Vector3(.8,.5,.5),DEEP,.8)
	if gun:g.rod(Vector3(0,.5,1.3),Vector3(0,.28 if not sound else .56,4.05),.115,"4b4d42",.9,10)
	if not gun:pass
	elif sound:g.rod(Vector3(0,.535,2.6),Vector3(0,.545,3.05),.17,"4b4d42",1.,10)
	else:g.rod(Vector3(0,.4,2.6),Vector3(0,.36,3.05),.17,"4b4d42",1.,10)
	if not gun:pass
	elif sound:g.rod(Vector3(0,.555,3.9),Vector3(0,.565,4.16),.16,"35373b",1.,10)
	else:g.rod(Vector3(0,.3,3.9),Vector3(0,.27,4.16),.16,"35373b",1.,10)
	g.solid(Vector3(-.42,.88,-.3),Vector3(.7,.14,.7),DEEP,.94,Vector3.ZERO,12)
	g.solid(Vector3(.45,.86,-.2),Vector3(.66,.05,.66),"181718",1.,Vector3.ZERO,12)
	if sound:g.solid(Vector3(.45,.9,-.2),Vector3(.62,.07,.62),DEEP,1.,Vector3.ZERO,12)
	else:g.solid(Vector3(.84,1.08,-.2),Vector3(.62,.07,.62),DEEP,1.,Vector3(0,0,-1.2),12)
	for side in [-1,1]:
		for i in 4:g.rod(Vector3(side*.92,.42,.6-.2*i),Vector3(side*1.18,.62,.7-.2*i),.055,DARK,1.,6)
		g.solid(Vector3(side*.95,.4,-.9),Vector3(.3,.4,.8),"77693f",.8)
	g.box(Vector3(0,.5,-1.42),Vector3(1.7,.4,.4),"57524c")
	letters(g,"33",Vector3(1.0,.55,.0),Vector3(0,0,-1),Vector3(-.4,.9,0).normalized(),.4,"d0c6a0")
	g.frame=t
	g.frame=old
	for i in (0 if sound else 5):P.scab(g,Vector3(sin(i*2.4)*.8,1.315,-.6+cos(i*1.9)*1.4),.7,.24,"1f1c1c",i,i)
	if state!=PARKED:crush(g,Vector3(1.1,1.2,.9),.9,Vector3(-.25,-.2,0),.6)

# ---- machines that arrive as reinforcements

# Self-propelled gun: the tank's running gear under a tall open-backed casemate.
static func howitzer(g):
	tank(g,PARKED,true,false)
	g.solid(Vector3(0,2.,-.75),Vector3(2.5,1.25,2.7),COAT,.86)
	g.solid(Vector3(0,2.05,.72),Vector3(1.1,.8,.5),DEEP,.8)
	g.box(Vector3(0,2.66,-.75),Vector3(2.1,.08,2.2),DEEP)
	g.rod(Vector3(0,2.05,.8),Vector3(0,3.1,4.4),.15,"4b4d42",.86,10)
	g.rod(Vector3(0,2.3,1.7),Vector3(0,2.52,2.4),.24,"3e4038",1.,10)
	g.rod(Vector3(0,3.06,4.25),Vector3(0,3.22,4.78),.22,"35373b",1.,8)
	g.solid(Vector3(.6,2.76,-.5),Vector3(.62,.12,.62),DARK,1.,Vector3.ZERO,12)
	for side in [-1,1]:
		g.box(Vector3(side*1.2,1.95,-1.9),Vector3(.1,1.,.7),DEEP,Vector3(0,side*.5,0))
		for i in 3:g.box(Vector3(side*1.24,1.8,-1.4+i*.55),Vector3(.08,.5,.42),"5c6040")
	for i in 4:g.rod(Vector3(-.6+i*.4,1.5,-2.2),Vector3(-.6+i*.4,2.2,-2.2),.11,"8d7a45",.6,8)
	letters(g,"14",Vector3(1.27,2.2,.1),Vector3(0,0,-1),Vector3.UP,.42,"d0c6a0")

# Knee-high tracked robot with a sensor mast and a gun arm.
static func crawler(g):
	g.solid(Vector3(0,.5,0),Vector3(.8,.36,1.5),COAT,.84)
	g.box(Vector3(0,.7,-.35),Vector3(.62,.12,.6),DEEP)
	for side in [-1,1]:
		var x=side*.52
		g.solid(Vector3(x,.3,0),Vector3(.2,.44,1.36),"3b3a38",.8)
		lamps(g,Vector3(side*.26,.55,.76),Vector3(.14,.1,.07),LAMP)
		g.solid(Vector3(side*.24,.98,.1),Vector3(.16,.3,.5),"5c6040",.9)
	g.rod(Vector3(0,.7,.05),Vector3(0,1.02,.05),.13,DARK,1.,8)
	g.box(Vector3(0,1.08,.12),Vector3(.24,.24,.62),"3a3c3a")
	g.rod(Vector3(0,1.1,.4),Vector3(0,1.1,1.15),.05,"26282a",.9,8)
	g.rod(Vector3(-.26,.72,-.5),Vector3(-.26,1.6,-.5),.03,DARK,1.,5)
	g.solid(Vector3(-.26,1.68,-.46),Vector3(.24,.2,.24),"4c4a44",.9)
	g.box(Vector3(-.26,1.68,-.32),Vector3(.16,.09,.03),"6fc0c8")
	g.rod(Vector3(.3,.72,-.6),Vector3(.36,1.9,-.72),.012,BLACK,1.,4)

# Four ducted rotors, battery, gimbal eye. The armed one hangs a gun and rockets.
static func quadcopter(g,armed):
	g.solid(Vector3(0,.02,0),Vector3(.62,.28,1.02),COAT,.74)
	g.solid(Vector3(0,.2,-.12),Vector3(.4,.14,.56),DARK,.8)
	g.box(Vector3(0,.285,-.12),Vector3(.12,.02,.4),"b0402c")
	g.solid(Vector3(0,-.2,.38),Vector3(.24,.24,.24),"2b2d30",.9,Vector3.ZERO,10)
	g.rod(Vector3(0,-.2,.46),Vector3(0,-.2,.53),.075,"6fc0c8",1.,10)
	for x in [-1,1]:
		for z in [-1,1]:
			var c=Vector3(x*.78,.14,z*.66)
			g.rod(Vector3(x*.2,.06,z*.25),c,.05,DARK,.8,6)
			P.ring(g,c+Vector3(0,.04,0),.47,.035,COAT,16,Vector3.UP,0.,TAU,4)
			g.solid(c,Vector3(.18,.2,.18),"4c4a44",.8,Vector3.ZERO,8)
			for k in 2:g.box(c+Vector3(0,.1,0),Vector3(.86,.015,.08),"26272a",Vector3(0,k*PI*.5+x*.4+z*.3,.06))
			g.solid(c+Vector3(x*.3,-.04,z*.3),Vector3(.07,.07,.07),"ff5a34" if z<0 else "9fe06a",.8)
		g.rod(Vector3(x*.3,-.06,-.3),Vector3(x*.42,-.42,-.36),.025,DARK,1.,4)
		g.rod(Vector3(x*.42,-.42,-.55),Vector3(x*.42,-.42,.35),.025,DARK,1.,4)
		if armed:
			g.solid(Vector3(x*.36,-.14,.06),Vector3(.18,.18,.56),"5c6040",.92)
			for k in 2:g.rod(Vector3(x*.36+(k-.5)*.08,-.14,.32),Vector3(x*.36+(k-.5)*.08,-.14,.4),.034,"b0402c",.3,6)
	if armed:
		g.box(Vector3(0,-.24,.02),Vector3(.14,.16,.4),"34363a")
		g.rod(Vector3(0,-.24,.1),Vector3(0,-.3,.86),.03,"232528",1.,6)
	else:g.rod(Vector3(0,.26,-.4),Vector3(0,.72,-.5),.014,BLACK,1.,4)

# Panel lines, exhausts, aerials and stores for an aircraft drawn by airbase.gd.
static func detail_plane(g,armed=true):
	for z in [-1.7,-.9,.95,1.7]:P.ring(g,Vector3(0,1.53,z),.85,.018,"383a35",16,Vector3.BACK,0.,TAU,3)
	for side in [-1,1]:
		for i in 7:g.box(Vector3(side*(1.3+i*.55),1.8+i*.017,.02),Vector3(.025,.02,1.5),"3c3e38")
		g.box(Vector3(side*3.2,1.86,-.62),Vector3(3.2,.02,.035),"3c3e38")
		g.rod(Vector3(side*1.98,1.98,.3),Vector3(side*1.98,2.08,-.7),.13,"5b4a3e",.8,8)
		for i in 3:g.box(Vector3(side*1.98,2.09,-.2-.3*i),Vector3(.34,.02,.2),"2c2a28")
		# Faded roundel, wing-tip light, walkway.
		g.solid(Vector3(side*3.95,1.86,.05),Vector3(.8,.02,.8),"d0c6a0",1.,Vector3(0,0,side*.032),12)
		star(g,Vector3(side*3.95,1.885,.05),.34,"8f3f30")
		g.solid(Vector3(side*4.95,1.84,.3),Vector3(.12,.1,.2),"ff5a34" if side<0 else "8fe06a",.8)
		g.box(Vector3(side*1.05,1.83,-.1),Vector3(.3,.02,1.1),"2f302d")
		if armed:
			for x in [2.7,3.3]:
				g.box(Vector3(side*x,1.52,.1),Vector3(.08,.22,.5),DARK)
				g.rod(Vector3(side*x,1.36,-.5),Vector3(side*x,1.36,.62),.12,"6b6a48",1.,8)
				g.rod(Vector3(side*x,1.36,.62),Vector3(side*x,1.36,.86),.12,"b0402c",.2,8)
	g.rod(Vector3(0,2.4,-.6),Vector3(0,2.95,-.75),.02,BLACK,1.,4)
	g.rod(Vector3(0,2.9,-.75),Vector3(0,3.6,-4.4),.012,BLACK,1.,3)
	g.rod(Vector3(0,1.4,3.8),Vector3(0,1.4,4.5),.028,"8f8d86",.6,5)
	g.solid(Vector3(0,2.42,-.1),Vector3(.4,.2,.7),"4c4f45",.7)
	for i in 6:g.box(Vector3(.5*sin(i*2.1),2.37-.05*absf(sin(i*2.1)),-1.6+i*.55),Vector3(.3,.012,.24),["6a6d5e","42463a"][i%2],Vector3(0,i*.4,-.5*sin(i*2.1)))
	return g

# Wheels of the arriving machines: radius, width, tread, and x, z of each wheel.
const GEAR={"army":[.58,.32,"mud",[[1.01,2.72],[1.02,-1.1],[1.02,-2.3],[.7,-1.1],[.7,-2.3]]],"apc":[.54,.36,"mud",[[1.17,2.05],[1.17,.69],[1.17,-.67],[1.17,-2.03]]],
	"medic":[.41,.26,"steel",[[.97,1.62],[.97,-1.6]]],"jeep":[.52,.32,"mud",[[1.01,1.58],[1.01,-1.5]]]}
const Gear=preload("res://old/transport_gear.gd")
# Closed track around the hull: z, y.
const TRACK=[Vector2(-2.75,.72),Vector2(-2.62,1.02),Vector2(2.55,1.),Vector2(2.86,.72),Vector2(2.5,.3),Vector2(2.,.09),Vector2(-2.05,.09),Vector2(-2.55,.34)]
const BELT=[Vector2(-.78,.2),Vector2(-.78,.42),Vector2(-.6,.56),Vector2(.6,.56),Vector2(.78,.42),Vector2(.78,.2),Vector2(.6,.05),Vector2(-.6,.05)]

static func wheel_mesh(r,width,style):
	var key=["wheel",r,width,style]
	if not meshes.has(key):
		var g=Geo.new()
		if style=="road":
			g.rod(Vector3(-width*.5,0,0),Vector3(width*.5,0,0),r,"4c4a44",1.,12)
			g.rod(Vector3(width*.5,0,0),Vector3(width*.6,0,0),r*.5,"77736a",1.,8)
			for i in 5:g.box(Vector3(width*.54,sin(i*TAU/5.)*r*.72,cos(i*TAU/5.)*r*.72),Vector3(.02,r*.2,r*.2),"2f2d2b")
		else:
			tyre(g,Vector3.ZERO,r,width,1,style)
			# A chipped mark on the rim, so the turning shows.
			g.box(Vector3(width*.55,r*.56,0),Vector3(.02,r*.1,r*.22),"b9b09a")
		meshes[key]=g.mesh(Geo.Paint.VEHICLE)
	return meshes[key]

static func link_mesh(size):
	var key=["link",size]
	if not meshes.has(key):
		var g=Geo.new()
		g.box(Vector3.ZERO,size,"45413d")
		g.box(Vector3(0,-size.y*.6,0),Vector3(size.x*.9,size.y*.5,size.z*.3),"5a554e")
		meshes[key]=g.mesh(Geo.Paint.VEHICLE)
	return meshes[key]

static func gear(node,kind):
	var mat=node.material_override
	if GEAR.has(kind):
		var spec=GEAR[kind]
		var places=[]
		for v in spec[3]:
			for side in [-1,1]:places.append(Vector3(side*v[0],spec[0],v[1]))
		return Gear.wheels(node,wheel_mesh(spec[0],spec[1],spec[2]),mat,places,spec[0])
	if kind in ["tank","howitzer"]:
		var places=[]
		for i in 6:
			for side in [-1,1]:places.append(Vector3(side*1.27,.42,-1.95+i*.8))
		Gear.wheels(node,wheel_mesh(.33,.4,"road"),mat,places,.33)
		return Gear.track(node,link_mesh(Vector3(.5,.09,.2)),mat,TRACK,[-1.27,1.27])
	if kind=="crawler":
		var places=[]
		for z in [-.5,-.17,.17,.5]:
			for side in [-1,1]:places.append(Vector3(side*.55,.24,z))
		Gear.wheels(node,wheel_mesh(.16,.2,"road"),mat,places,.16)
		return Gear.track(node,link_mesh(Vector3(.26,.07,.13)),mat,BELT,[-.52,.52],.16)

# One mesh per arriving machine, painted like any other vehicle.
static func arrival(parent,kind,coat="6b6a4c",trim="d8cfb6"):
	var key=["arrival",kind]
	if not meshes.has(key):
		var g=Geo.new()
		match kind:
			"tank":tank(g,PARKED,true)
			"howitzer":howitzer(g)
			"crawler":crawler(g)
			"recon":quadcopter(g,false)
			"combat":quadcopter(g,true)
			"medic":
				draw(g,"van",PARKED,false,true,true)
				for side in [-1,1]:
					g.box(Vector3(side*1.13,1.62,-1.2),Vector3(.03,.2,.72),"b0402c")
					g.box(Vector3(side*1.13,1.62,-1.2),Vector3(.032,.72,.2),"b0402c")
				g.box(Vector3(0,2.42,-1.),Vector3(1.1,.02,.32),"b0402c")
				g.box(Vector3(0,2.42,-1.),Vector3(.32,.022,1.1),"b0402c")
				g.box(Vector3(0,2.44,.9),Vector3(1.3,.08,.3),DARK)
				for side in [-1,1]:g.solid(Vector3(side*.42,2.53,.9),Vector3(.4,.16,.26),"ff4a30" if side<0 else "5a92ff",.8)
			_:draw(g,kind,PARKED,false,false,true)
		meshes[key]=g.mesh(Geo.Paint.VEHICLE)
	var node=MeshInstance3D.new()
	node.mesh=meshes[key]
	node.material_override=material([colour(coat),colour(trim),Vector4(.24,.18,.4,0),7.])
	parent.add_child(node)
	gear(node,kind)
	return node

static func drone(g,state):
	# A reconnaissance aircraft that ploughed in nose first.
	var old=g.frame
	P.stain(g,Vector3(0,0,.4),Vector2(3.4,6.4),"4a3f33",.7)
	for i in 6:P.rock(g,Vector3(sin(i*2.4)*1.,0,2.1+.3*cos(i*2.)),Vector3.ONE*(.3+.12*sin(i*2.)),"6b563f",i)
	g.frame=old*Transform3D(Basis.from_euler(Vector3(.17,.05,.14)),Vector3(0,.18,0))
	var rings=[[-2.5,.16,.9],[-1.6,.3,.8],[0.,.42,.72],[1.2,.46,.7],[2.,.4,.62],[2.5,.16,.5]]
	for i in 5:
		var a=rings[i]
		var b=rings[i+1]
		for k in 8:
			var u=Vector2.from_angle((k+.5)*TAU/8.)
			var v=Vector2.from_angle((k+1.5)*TAU/8.)
			face(g,[Vector3(u.x*a[1],a[2]+u.y*a[1],a[0]),Vector3(v.x*a[1],a[2]+v.y*a[1],a[0]),Vector3(v.x*b[1],b[2]+v.y*b[1],b[0]),Vector3(u.x*b[1],b[2]+u.y*b[1],b[0])],COAT if (i+k)%3 else PALE,Vector3(u.x+v.x,u.y+v.y,0))
	g.solid(Vector3(0,1.08,1.5),Vector3(.62,.36,1.1),PALE,.6)
	for side in [-1,1]:
		var lost=side>0
		var span=1.7 if lost else 3.7
		var wing=P.turn(g,Vector3(side*.3,.82,-.1),Vector3(0,side*.05,-side*.05 if not lost else -.1))
		g.box(Vector3(side*span*.5,0,0),Vector3(span,.08,.72),COAT)
		g.box(Vector3(side*span*.5,.045,-.24),Vector3(span*.94,.02,.05),"1f1e20")
		for i in int(span/.8):g.box(Vector3(side*(.5+i*.8),.046,.06),Vector3(.03,.02,.66),"1f1e20")
		if lost:
			for i in 4:g.rod(Vector3(span,0,-.3+i*.18),Vector3(span+.2+.14*sin(i*3.),.06*sin(i*2.),-.3+i*.2),.03,"8d877d",.3,4)
		else:g.box(Vector3(side*(span-.2),.05,0),Vector3(.34,.03,.72),"b0402c")
		g.frame=wing
		var fin=P.turn(g,Vector3(side*.12,1.,-2.2),Vector3(0,0,-side*.7))
		g.box(Vector3(0,.5,0),Vector3(.06,1.1,.5),COAT)
		g.box(Vector3(0,.95,0),Vector3(.07,.18,.52),"b0402c")
		g.frame=fin
	g.solid(Vector3(0,.42,1.7),Vector3(.38,.34,.38),BLACK,.8,Vector3.ZERO,10)
	g.solid(Vector3(0,.3,1.72),Vector3(.2,.16,.2),"4f8a92",.7,Vector3.ZERO,8)
	for i in 3:
		var a=i*TAU/3.+.4
		g.box(Vector3(cos(a)*.42,.9+sin(a)*.42,-2.66),Vector3(.8,.09,.03),DARK,Vector3(.2,0,a))
	letters(g,"UAV 9",Vector3(0,1.16,.45),Vector3(0,0,1),Vector3(1,0,0),.28,BLACK)
	g.frame=old
	var torn=P.turn(g,Vector3(2.1,.07,1.2),Vector3(.04,.9,.05))
	g.box(Vector3.ZERO,Vector3(1.7,.07,.68),COAT)
	g.box(Vector3(.7,.04,0),Vector3(.26,.03,.68),"b0402c")
	g.frame=torn

static func moto(g,state,bare=false):
	var burnt=state==BURNT
	var old=g.frame
	if state in [LEFT,DENTED]:g.frame=old*Transform3D(Basis.from_euler(Vector3(0,.0,-1.26)),Vector3(-.5,.3,0))
	elif not bare:g.frame=old*Transform3D(Basis.from_euler(Vector3(0,.0,.13)),Vector3(0,0,0))
	if not bare:
		for z in [-.72,.76]:bike_wheel(g,Vector3(0,.36,z),.36,.14,burnt)
	for s in [-1,1]:
		g.rod(Vector3(s*.1,.36,.76),Vector3(s*.1,.98,.46),.035,P.CHROME if not burnt else DARK)
		g.rod(Vector3(s*.11,.36,-.72),Vector3(s*.1,.5,-.12),.035,DARK)
		g.rod(Vector3(s*.13,.42,-.66),Vector3(s*.12,.78,-.42),.04,"b0402c" if not burnt else DARK)
		g.rod(Vector3(s*.05,1.06,.42),Vector3(s*.4,1.1,.28),.022,DARK)
		g.rod(Vector3(s*.3,1.09,.32),Vector3(s*.42,1.1,.27),.034,BLACK)
		g.rod(Vector3(s*.3,1.1,.32),Vector3(s*.4,1.3,.36),.012,DARK,1.,4)
		g.solid(Vector3(s*.42,1.33,.36),Vector3(.15,.1,.04),"8fa3a5",.9)
		g.box(Vector3(s*.2,.36,.02),Vector3(.18,.04,.08),DARK)
		g.solid(Vector3(s*.24,.58,-.62),Vector3(.2,.34,.44),"5a4634" if not burnt else DARK,.9)
	g.solid(Vector3(0,.44,.05),Vector3(.32,.36,.46),"57534e",.86)
	for i in 4:g.box(Vector3(0,.5+i*.06,.18),Vector3(.36,.025,.24),"77736a",Vector3(-.3,0,0))
	g.solid(Vector3(0,.82,.12),Vector3(.32,.28,.62),COAT,.7,Vector3(-.12,0,0))
	face(g,[Vector3(-.04,.975,-.14),Vector3(.04,.975,-.14),Vector3(.04,.98,.36),Vector3(-.04,.98,.36)].map(func(p):return p+Vector3(0,.02,0)),TRIM,Vector3.UP)
	g.solid(Vector3(0,.8,-.44),Vector3(.32,.14,.66),"2f2623" if not burnt else "57504a",.86,Vector3(.06,0,0))
	g.solid(Vector3(0,.9,-.74),Vector3(.26,.2,.12),"2f2623",.8)
	g.solid(Vector3(0,.7,-.92),Vector3(.2,.06,.5),COAT,.8,Vector3(.25,0,0))
	g.solid(Vector3(0,.78,.78),Vector3(.18,.05,.5),COAT,.8)
	lamps(g,Vector3(0,.98,.62),Vector3(.24,.22,.14),LAMP,burnt)
	g.box(Vector3(0,.76,-1.06),Vector3(.18,.1,.04),TAIL if not burnt else DARK)
	P.tube(g,[Vector3(.16,.34,.24),Vector3(.2,.22,.1),Vector3(.2,.24,-.5),Vector3(.2,.32,-.98)],.05,P.CHROME if not burnt else DARK,6)
	if state==PARKED and not bare:g.rod(Vector3(-.1,.3,-.05),Vector3(-.3,.02,-.1),.022,DARK)
	g.frame=old

static func bike_wheel(g,p,r,width,burnt=false):
	var a=Vector3(width*.5,0,0)
	if burnt:P.ring(g,p,r*.82,.03,"5d5650",12,Vector3.RIGHT,0.,TAU,4)
	else:
		g.rod(p-a,p+a,r,BLACK,1.,16)
		for s in [-1,1]:g.rod(p+a*s,p+a*s*1.06,r*.72,"8d8a83",1.,14)
		for s in [-1,1]:g.rod(p+a*s*1.06,p+a*s*1.1,r*.56,"37373a",1.,12)
	g.rod(p-a*1.5,p+a*1.5,r*.16,P.CHROME if not burnt else DARK,1.,7)
	for i in 6:
		var d=Vector2.from_angle(i*PI/6.)*r*.7
		g.rod(p+Vector3(width*.56,d.x,d.y),p+Vector3(width*.56,-d.x,-d.y),.012,"a9a69d",1.,3)

static func bicycle(g,state):
	var burnt=state==BURNT
	var old=g.frame
	g.frame=old*Transform3D(Basis.from_euler(Vector3(0,0,.16 if state==PARKED else -1.36)),Vector3(0,0,0) if state==PARKED else Vector3(-.46,.16,0))
	for z in [-.54,.56]:
		P.ring(g,Vector3(0,.34,z),.32,.03,BLACK if not burnt else "5d5650",14,Vector3.RIGHT,0.,TAU,4)
		for i in 5:
			var d=Vector2.from_angle(i*PI/5.)*.31
			g.rod(Vector3(0,.34+d.x,z+d.y),Vector3(0,.34-d.x,z-d.y),.007,"a9a69d",1.,3)
	P.tube(g,[Vector3(0,.34,-.54),Vector3(0,.32,-.04),Vector3(0,.74,.36),Vector3(0,.74,-.22),Vector3(0,.32,-.04)],.03,COAT,5)
	P.tube(g,[Vector3(0,.34,-.54),Vector3(0,.74,-.22),Vector3(0,.86,-.26)],.026,COAT,5)
	P.tube(g,[Vector3(0,.34,.56),Vector3(0,.78,.36),Vector3(0,.98,.32)],.028,COAT,5)
	g.rod(Vector3(-.3,1.,.26),Vector3(.3,1.,.26),.022,P.CHROME)
	for s in [-1,1]:
		g.rod(Vector3(s*.2,1.,.26),Vector3(s*.31,1.,.22),.03,BLACK)
		g.box(Vector3(s*.13,.3+.1*s,-.04+.1*s),Vector3(.12,.03,.08),BLACK)
	g.solid(Vector3(0,.9,-.28),Vector3(.17,.07,.3),"4a3a2e",.7)
	for i in 4:
		g.rod(Vector3(-.17+.11*i,.8,.5),Vector3(-.19+.13*i,1.,.52),.012,"8d6a46",1.,3)
	g.box(Vector3(0,.8,.56),Vector3(.38,.03,.28),"8d6a46")
	g.box(Vector3(0,.93,.7),Vector3(.4,.18,.03),"8d6a46")
	g.box(Vector3(0,.68,-.64),Vector3(.22,.03,.4),DARK)
	g.frame=old

static func quad(g,state,bare=false):
	var burnt=state==BURNT
	var old=g.frame
	if state in [LEFT,DENTED]:g.frame=old*Transform3D(Basis.from_euler(Vector3(.02,0,.05)),Vector3(0,-.04,0))
	g.solid(Vector3(0,.5,.05),Vector3(.5,.34,1.3),"3d3b3a",.9)
	g.solid(Vector3(0,.8,.22),Vector3(.46,.3,.62),COAT,.72)
	g.solid(Vector3(0,.82,-.34),Vector3(.4,.16,.7),"2f2623",.86)
	for s in [-1,1]:
		for z in [-.62,.66]:
			g.solid(Vector3(s*.42,.78,z),Vector3(.44,.1,.76),COAT,.8,Vector3(0,0,-s*.14))
			g.rod(Vector3(s*.16,.46,z),Vector3(s*.42,.3,z),.04,DARK)
			g.rod(Vector3(s*.2,.76,z),Vector3(s*.36,.36,z),.05,"b0402c" if not burnt else DARK,.8)
			if not bare:tyre(g,Vector3(s*.46,.31,z),.31,.28,s,"mud",.05 if state==LEFT and s>0 else 0.,burnt)
		g.rod(Vector3(s*.04,1.08,.34),Vector3(s*.4,1.12,.22),.024,DARK)
		g.rod(Vector3(s*.28,1.11,.27),Vector3(s*.42,1.12,.2),.034,BLACK)
		lamps(g,Vector3(s*.2,.76,1.02),Vector3(.18,.13,.08),LAMP,burnt)
	g.solid(Vector3(0,.66,.92),Vector3(.52,.28,.26),COAT,.8)
	P.tube(g,[Vector3(-.36,.42,1.08),Vector3(-.36,.78,1.14),Vector3(.36,.78,1.14),Vector3(.36,.42,1.08)],.035,DARK,5)
	for z in [-.95,-.75,-.55]:g.rod(Vector3(-.4,.93,z),Vector3(.4,.93,z),.02,DARK,1.,4)
	for s in [-1,1]:g.rod(Vector3(s*.38,.93,-1.),Vector3(s*.38,.93,-.48),.024,DARK,1.,4)
	if not burnt:g.solid(Vector3(0,1.04,-.76),Vector3(.66,.24,.38),"77693f",.8)
	g.box(Vector3(0,.7,-1.03),Vector3(.3,.08,.05),TAIL if not burnt else DARK)
	g.frame=old

# ---- instances

static func mesh(kind,state,bare=false):
	var key=[kind,state,bare]
	if not meshes.has(key):
		var g=Geo.new()
		draw(g,kind,state,bare)
		meshes[key]=g.mesh(Geo.Paint.VEHICLE)
	return meshes[key]

# coat, second colour, [dust, rust, mud, soot], phase of the stains.
static func dress(mat,look):
	mat.set_shader_parameter("coat",look[0])
	mat.set_shader_parameter("trim",look[1])
	mat.set_shader_parameter("wear",look[2])
	mat.set_shader_parameter("blotch",look[3])

static func material(look):
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://old/vehicle.gdshader")
	Geo.Paint.bind(mat,Geo.Paint.VEHICLE)
	dress(mat,look)
	return mat

static func colour(tint):
	var c=Color(tint)
	return Vector3(c.r,c.g,c.b)

static func look(coat,trim,state,rng):
	var wear=WEAR[state]
	for i in 3:wear[i]=clampf(wear[i]*rng.randf_range(.7,1.3),0.,1.)
	return [colour(coat),colour(trim),wear,rng.randf_range(0.,40.)]

static func instance(parent,kind,state,style,bare=false):
	var node=MeshInstance3D.new()
	node.mesh=mesh(kind,state,bare)
	node.material_override=material(style)
	node.set_meta("coat",style)
	parent.add_child(node)
	return node

static func put(arena,p,yaw,kind,state,style):
	var foot=FOOT[kind]
	var first=arena.walls.size()
	arena.walls.append([p,yaw,foot])
	var node=instance(arena,kind,state,style)
	node.position=Vector3(p.x,0,p.y)
	node.rotation.y=yaw
	var c=style[0]
	var tint=Color(c.x,c.y,c.z) if state!=BURNT else Color("4a3a32")
	var t=arena.wreckage.register(arena,first,[node],"car",HEALTH.get(kind,119),tint,p)
	t["model"]=kind
	t["state"]=state
	if foot.y<1.2:t["tiny"]=true
	if state==BURNT:t.ignited=true
	return t

# Loose pieces: 6 a door with its frame, 7 a bonnet, 8 a bumper.
static func panel(g,style,paint):
	var tint=Color(paint)
	match style:
		6:
			g.solid(Vector3.ZERO,Vector3(.09,.62,1.08),tint,.92)
			g.box(Vector3(.05,.05,.02),Vector3(.03,.4,.84),tint.darkened(.45))
			g.box(Vector3(-.055,.16,-.34),Vector3(.03,.05,.18),DARK)
			g.rod(Vector3(0,.3,.5),Vector3(0,.78,.2),.03,tint.darkened(.2),1.,4)
			g.rod(Vector3(0,.78,.2),Vector3(0,.78,-.42),.03,tint.darkened(.2),1.,4)
			g.rod(Vector3(0,.3,-.52),Vector3(0,.78,-.42),.03,tint.darkened(.2),1.,4)
			g.tri(Vector3(0,.32,-.48),Vector3(0,.6,-.44),Vector3(0,.32,-.1),Color(SHARD))
			g.tri(Vector3(0,.32,-.1),Vector3(0,.6,-.44),Vector3(0,.32,-.48),Color(SHARD))
		7:
			g.solid(Vector3.ZERO,Vector3(1.5,.06,1.),tint,.86,Vector3(.08,0,.04))
			for s in [-1,1]:g.rod(Vector3(s*.62,-.04,-.42),Vector3(s*.1,-.05,.42),.035,tint.darkened(.45),1.,4)
		8:
			g.box(Vector3.ZERO,Vector3(1.7,.2,.12),"6e6a62",Vector3(0,.1,.06))
			g.box(Vector3(.3,.02,.07),Vector3(.4,.13,.02),PLATE)
			for s in [-1,1]:g.box(Vector3(s*.6,0,-.14),Vector3(.09,.08,.26),DARK)

# What a hit on one section throws clear: wheels and a bumper from the ends,
# doors and glass from the middle.
static func spill(w,game,t,box,index,dir):
	if t.has("tiny"):
		w.fragment(game,game.world(t.pos,.5),dir*3.+Vector2.from_angle(index*2.4)*2.,4.4,2,"252328",.62,7.)
		return
	var at=t.pos+Vector2(box.x,box.y).rotated(-t.yaw)
	var out=(t.pos.direction_to(at)+dir*.5).normalized()
	var last=t.bounds.size()-2
	var burnt=t.state==BURNT
	var list=[]
	if index<2 or index>=last:
		if not burnt:list=[[2,"252328",.92]]
		if index%2==0:list.append([7 if index>=last else 8,t.paint,1.])
	elif t.model not in ["tank","apc","drone"]:list=[[6,t.paint,1.]]
	if not burnt:for i in (2 if game.reduced else 4):list.append([4,"94b8be",.24+.07*i])
	for i in list.size():
		var way=out.rotated((i-list.size()*.5)*.5+.2*sin(t.pos.x+index))
		w.fragment(game,game.world(at+way*.4,.9+.1*i),way*(4.6-.3*i),6.2-.5*i,list[i][0],list[i][1],list[i][2],8.)

# ---- choice of model by place

# Regions of military, industrial, rural and dead character favour their own.
const POOLS={
	"town":["sedan","hatch","wagon","suv","coupe","van","minibus","taxi","police","pickup"],
	"rural":["pickup","wagon","suv","pickup","van","sedan","hatch"],
	"works":["van","pickup","van","sedan","wagon","minibus","suv"],
	"army":["jeep","suv","pickup","jeep","van","police"],
	"ruin":["sedan","wagon","coupe","suv","pickup","hatch","van"]}
const LONG={
	"town":["bus","box","garbage","semi","bus"],
	"rural":["semi","box","army","bus"],
	"works":["mixer","garbage","semi","box"],
	"army":["army","apc","tank","semi"],
	"ruin":["bus","tank","box","army","garbage"]}
const MOOD=["town","town","town","town","town","army","works","works","works","works","town","works","rural","rural","rural","works","rural","ruin","army","army","army","town","works","works","army","army","town","army","ruin","army"]
const PAINTS=["8f3f30","a9643a","b8a27a","6f7f86","4f6b72","5d6b4e","8a8a80","c0b8a4","3f4d5c","7a4a52","9a7c3a","566b63"]
const DRAB=["5f6646","6b6a4c","74704f","565c48"]

static func mood(arena):return MOOD[arena.region] if arena.region>=0 and arena.region<MOOD.size() else "town"

static func dice(arena,p,salt):
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([arena.layout_seed,arena.region,roundi(p.x*4.),roundi(p.y*4.),salt])
	return rng

static func livery(kind,paint,rng):
	var spare=PAINTS[rng.randi_range(0,PAINTS.size()-1)]
	var coat=paint if rng.randf()<.55 else spare
	var trim="d8cfb6"
	match kind:
		"taxi":coat=["d0a03a","c8902f","d6ad4a"][rng.randi_range(0,2)]
		"police":
			coat=["2f3a48","26292e"][rng.randi_range(0,1)]
			trim="d5d0c0"
		"van":trim=["b0402c","4f6b72","c9a24a"][rng.randi_range(0,2)] if rng.randf()<.7 else "3a3f44"
		"minibus":trim=["8f3f30","41606a","5d6b4e"][rng.randi_range(0,2)]
		"bus":
			coat=["b9a678","c98f2e","8fa09a"][rng.randi_range(0,2)]
			trim=["8f3f2c","3a3a3c","41606a"][rng.randi_range(0,2)]
		"box","semi":trim=["b8b2a0","8c9a9c","a08d6b","7a4a3a"][rng.randi_range(0,3)]
		"garbage":coat=["4f6b4a","8a6a34","5b6f74"][rng.randi_range(0,2)]
		"mixer":
			coat=["b8803a","8f3f30","6f7f86"][rng.randi_range(0,2)]
			trim="b8b2a0"
		"jeep","army","apc","tank","mrap":coat=DRAB[rng.randi_range(0,3)]
		"drone":coat=["9aa09a","77807c"][rng.randi_range(0,1)]
		"ram":coat=["7a4a34","59605c"][rng.randi_range(0,1)]
		"coupe":trim=["d8cfb6","24262a"][rng.randi_range(0,1)]
	return [coat,trim]

static func condition(arena,rng):
	var share={"ruin":[.0,.3,.25,.45],"army":[.35,.25,.25,.15],"rural":[.2,.5,.2,.1]}.get(mood(arena),[.28,.34,.26,.12])
	var roll=rng.randf()
	for i in 4:
		roll-=share[i]
		if roll<=0.:return i
	return LEFT

# How far another box is from the vehicle, both turned to any angle.
static func apart(p,yaw,foot,w):
	var axes=[Vector2.RIGHT.rotated(-yaw),Vector2.DOWN.rotated(-yaw),Vector2.RIGHT.rotated(-w[1]),Vector2.DOWN.rotated(-w[1])]
	var best=-99.
	for a in axes:
		var r=foot.x*absf(a.dot(axes[0]))+foot.y*absf(a.dot(axes[1]))+w[2].x*absf(a.dot(axes[2]))+w[2].y*absf(a.dot(axes[3]))
		best=maxf(best,absf((p-w[0]).dot(a))-r)
	return best

static func vacant(arena,p,yaw,foot,room=.2):
	for w in arena.walls:
		if w[0].distance_squared_to(p)<400. and apart(p,yaw,foot,w)<room:return false
	for b in arena.barrels:
		if apart(p,yaw,foot,[b[0],0.,Vector2(.4,.4)])<room:return false
	# The field sites are set down after the cars, so their ground is held.
	if arena.area:
		for w in arena.area.works:
			if apart(p,yaw,foot,[w[0],w[1],Vector2(4.55,1.6)])<room:return false
	var d=arena.get_meta("district")
	# Story.gd puts two crates on the kerb here.
	for x in ([-14.5,14.5] if not arena.area else []):
		if apart(p,yaw,foot,[d.street(x,5.1),0.,Vector2(.02,.02)])<.75:return false
	for house in d.buildings:
		var front=Vector2.DOWN.rotated(-house[3])
		for i in 13:
			if apart(p,yaw,foot,[house[0]+front*i*.5,0.,Vector2(.02,.02)])<.75:return false
	return true

# Keep the crown of the road open for supply vehicles and hordes.
static func settle(arena,p,yaw,foot):
	var axis=Road.FORWARD.normalized()
	var y=p.dot(axis.orthogonal()*-1.)
	if arena.area:
		var near=arena.area.near_road(p,2.5)
		axis=near.dir
		y=(p-near.p).dot(axis.orthogonal()*-1.)
	var across=axis.orthogonal()*-1.
	if absf(y)>4.9:return p
	var lie=Vector2.DOWN.rotated(-yaw)
	var reach=foot.x*absf(Vector2.RIGHT.rotated(-yaw).dot(across))+foot.y*absf(lie.dot(across))
	var need=1.56+reach
	return p+across*signf(y)*maxf(0.,need-absf(y))

# A parked car somewhere on the plan. Old layouts never come here.
static func car(arena,p,yaw,paint,_wagon):
	var rng=dice(arena,p,"car")
	var far=absf(p.dot(Road.FORWARD.normalized()))
	var kinds=[]
	if far>26. and far<32. and rng.randf()<.62:
		var list=LONG[mood(arena)]
		kinds.append(list[rng.randi_range(0,list.size()-1)])
	if str(paint)=="d0a03a":kinds.append("taxi")
	var pool=POOLS[mood(arena)]
	for i in 3:kinds.append(pool[rng.randi_range(0,pool.size()-1)])
	kinds.append("hatch")
	var state=condition(arena,rng)
	for kind in kinds:
		var at=settle(arena,p,yaw,FOOT[kind])
		if kind!="hatch" and not vacant(arena,at,yaw,FOOT[kind],.12):continue
		var ink=livery(kind,paint,rng)
		return put(arena,at,yaw,kind,state if kind!="tank" else maxi(1,state),look(ink[0],ink[1],state,rng))

static func service(arena,p,yaw,id):
	var rng=dice(arena,p,"fleet")
	var kinds=[[],[],[],["garbage","mixer","box"],["jeep","police","apc","jeep","mrap"]][id]
	var far=absf(p.dot(Road.FORWARD.normalized()))
	if id==1 and far>26. and rng.randf()<.5:kinds=["semi"]
	if id==4 and far>26. and rng.randf()<.6:kinds=["tank","army","apc"]
	if kinds.is_empty() or rng.randf()<.34:return null
	var kind=kinds[rng.randi_range(0,kinds.size()-1)]
	var at=settle(arena,p,yaw,FOOT[kind])
	if not vacant(arena,at,yaw,FOOT[kind],.12):return null
	var state=condition(arena,rng)
	if kind=="tank":state=maxi(1,state)
	var ink=livery(kind,"cc8d32",rng)
	return put(arena,at,yaw,kind,state,look(ink[0],ink[1],state,rng))

# The older service trucks keep their models and take on dust, rust or soot.
static func weather(arena,node,p,id):
	var rng=dice(arena,p,"wear")
	var state=[PARKED,LEFT,LEFT,BURNT if id!=1 else LEFT][rng.randi_range(0,3)]
	var style=look("8a8a80","8a8a80",state,rng)
	node.set_meta("coat",style)
	node.material_override=material(style)
	return state

static func haul(arena,p,yaw):
	var rng=dice(arena,p,"truck")
	var list=["army","army","bus","box","garbage"]
	var kind=list[rng.randi_range(0,4)]
	var at=settle(arena,p,yaw,FOOT[kind])
	var state=condition(arena,rng)
	var ink=livery(kind,"5f6646",rng)
	return put(arena,at,yaw,kind,state,look(ink[0],ink[1],state,rng))

# Bikes, quads and a downed drone fill spare corners after everything else.
static func scatter(arena):
	var d=arena.get_meta("district")
	var rng=RandomNumberGenerator.new()
	rng.seed=hash([arena.layout_seed,arena.region,"yard"])
	var list=["moto","bicycle","quad"] if mood(arena)!="army" else ["moto","quad","drone"]
	if mood(arena) in ["ruin","rural"] and rng.randf()<.35:list.append("drone")
	var spots=[]
	if arena.sector:spots=arena.detour.nodes
	for kind in list:
		if rng.randf()<.28:continue
		for attempt in 26:
			var side=1 if rng.randf()<.5 else -1
			var x=rng.randf_range(-34.,34.)
			var y=side*rng.randf_range(5.95,7.2)
			if kind=="drone":y=side*rng.randf_range(17.,20.)
			elif absf(absf(x)-29.1)<5.2:continue # Field sites are built here later.
			var yaw=-Road.FORWARD.angle()+(PI*.5 if kind!="drone" else 0.)+rng.randf_range(-.5,.5)+(PI if rng.randf()<.5 else 0.)
			var p=d.street(x,y)
			var foot=FOOT[kind]
			if arena.area:
				var spot=arena.area.verge(rng,1.4)
				if spot==null:continue
				p=spot[0]
				yaw=spot[1]+rng.randf_range(-.5,.5)+(PI*.5 if rng.randf()<.5 else 0.)
			if spots.any(func(n):return n.distance_to(p)<4.) or not vacant(arena,p,yaw,foot+Vector2(.5,.5),.35):continue
			var state=condition(arena,rng)
			var ink=livery(kind,PAINTS[rng.randi_range(0,PAINTS.size()-1)],rng)
			put(arena,p,yaw,kind,state,look(ink[0],ink[1],state,rng))
			break
