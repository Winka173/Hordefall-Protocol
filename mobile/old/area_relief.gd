extends RefCounted
# Real height for a planned map: tables of rock, terraces, dry beds, dunes and
# banks of earth, with the ways a person walks up. A plan lists them, asks
# height(p) for the ground and lets dress(b) model every steep face.
#
# A shape is {"poly":[...],"high":metres,"run":metres,...}. The ground climbs to
# `high` (below nought: a bed) over `run` metres inside the outline. `runs` gives
# single edges a run of their own, counted from corner 0; an edge with run 0 is
# open, the ground goes on level there. Shapes that overlap add up. "soft":true
# rounds foot and crown, for dunes and drifts.
#   up to .36 rise per metre   walked on
#   steeper, over 1.5 metres   scree, nobody stands on it
#   run up to 1.5              a face, drawn by its "look"
# A way is [from, to, half width, look]: a straight ramp between the heights of
# its two ends, cut into the shape or laid against it.
const P=preload("res://old/landmark_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const BANDS=["9c5233","a85c38","8a4429","b86c42","96492d","aa5a36","c07848","8c452a"]
const FACE=1.5
const GRADE=.42
const WIDE=2.5
var shapes=[]
var ways=[]

func _init(list,paths):
	for v in list:
		var line=PackedVector2Array(v.poly.map(func(q):return Vector2(q[0],q[1])))
		var box=Rect2(line[0],Vector2.ZERO)
		for q in line:box=box.expand(q)
		var runs=[]
		for i in line.size():runs.append(float(v.get("runs",{}).get(i,v.run)))
		shapes.append([line,box,float(v.high),runs,v.get("soft",false),v.get("look","mesa")])
	for v in paths:
		var a=Vector2(v[0][0],v[0][1])
		var c=Vector2(v[1][0],v[1][1])
		var box=Rect2(a,Vector2.ZERO).expand(c).grow(v[2]+.1)
		ways.append([a,a.direction_to(c),a.distance_to(c),float(v[2]),v[3],box,ground(a),ground(c)])

# The shapes alone.
func ground(p:Vector2):
	var out:=0.
	for s in shapes:
		if not s[1].has_point(p) or not Geometry2D.is_point_in_polygon(p,s[0]):continue
		var line:PackedVector2Array=s[0]
		var runs:Array=s[3]
		var f:=1.
		for i in line.size():
			var run:float=runs[i]
			if run<=0.:continue
			var d:=Geometry2D.get_closest_point_to_segment(p,line[i],line[(i+1)%line.size()]).distance_to(p)
			if d<run*f:f=d/run
		out+=s[2]*(smoothstep(0.,1.,f) if s[4] else f)
	return out

func height(p:Vector2):
	for w in ways:
		if not w[5].has_point(p):continue
		var q:Vector2=p-w[0]
		var t:float=q.dot(w[1])
		if t>=0. and t<=w[2] and absf(q.cross(w[1]))<=w[3]:return lerpf(w[6],w[7],t/w[2])
	return ground(p)

func on_way(p,more=0.):
	for w in ways:
		var q=p-w[0]
		var t=q.dot(w[1])
		if t>-more and t<w[2]+more and absf(q.cross(w[1]))<w[3]+more:return true
	return false

# Level ground at height nought all around, for houses and whatever else needs it.
func level(p,r):
	if height(p)!=0.:return false
	for k in 8:
		var q=Vector2.from_angle(k*TAU/8.)
		if height(p+q*r)!=0. or height(p+q*r*.5)!=0.:return false
	return true

# Ground that leans, and a stride beside it. Loose things stay off it.
func sloped(p,r=1.8):
	var h=height(p)
	for k in 6:
		if absf(height(p+Vector2.from_angle(k*TAU/6.)*r)-h)>.12:return true
	return false

# Bands of trodden ground under the ways, for the GROUND of a plan.
func paths(tint,pattern=5):
	return ways.map(func(w):
		var n=w[1].orthogonal()*(w[3]+.3)
		var a=w[0]-w[1]*2.2
		var c=w[0]+w[1]*(w[2]+2.2)
		return {"tint":tint,"pattern":pattern,"soft":.7,"poly":[a-n,c-n,c+n,a+n].map(func(q):return [q.x,q.y])})

# ---- faces ----------------------------------------------------------------------
func dress(b):
	for s in shapes:edges(b,s)
	for w in ways:walk(b,w)

func edges(b,s):
	var line=s[0]
	for i in line.size():
		var run=s[3][i]
		if run<=0.:continue
		var a=line[i]
		var c=line[(i+1)%line.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if Geometry2D.is_point_in_polygon((a+c)*.5+out*.3,line):out=-out
		var steep=run<=FACE
		if not steep and absf(s[2])/run<=GRADE:continue
		var n=maxi(1,roundi(a.distance_to(c)/WIDE))
		var w=a.distance_to(c)/n
		for k in n:
			var mid=a+way*(k+.5)*w
			if not b.area.inside(mid-out*run*.5) and b.area.edge_gap(mid)>16.:continue
			# Beside a way up the face goes on in short pieces, right to the cheek.
			var parts=4 if on_way(mid-out*run*.5,w*.5+.3) else 1
			for j in parts:face_at(b,s,mid+way*w*((j+.5)/parts-.5),out,run,w/parts,k+i*3+j)

func face_at(b,s,q,out,run,w,n):
	var p=q-out*run*.5
	if on_way(p,.1):return
	var steep=run<=FACE
	var rise=height(q-out*(run+.5))-height(q+out*.4)
	if absf(rise)<.45:return
	var low=q+out*.4 if rise>0. else q-out*(run+.5)
	var face=out if rise>0. else -out
	if steep:piece(b,p,face,w,height(low),absf(rise),s[5],n)
	else:scree(b,p,face,w,run,s[5],n)
	b.low(p,atan2(face.x,face.y),Vector2(w*.5+.06,maxf(.42,run*.5)) if steep else Vector2(w*.5+.2,run*.5-.15))

# Both cheeks of a ramp, wherever the ground beside it is higher or lower.
func walk(b,w):
	var n=maxi(1,roundi(w[2]/1.7))
	var span=w[2]/n
	for s in [-1,1]:
		var side=w[1].orthogonal()*s
		for k in n:
			var q=w[0]+w[1]*(k+.5)*span+side*(w[3]+.15)
			if not b.area.inside(q):continue
			var on=height(q-side*.4)
			var off=height(q+side*.85)
			if absf(off-on)<.4:continue
			var face=-side if off>on else side
			piece(b,q,face,span,minf(on,off),absf(off-on),w[4],k+int(s)+3,.45)
			b.low(q,atan2(face.x,face.y),Vector2(span*.5+.1,.3))
	treads(b,w)

# Two marks at the foot and two at the head, and a tread at every stride, so the
# way up is seen from far.
func treads(b,w):
	var yaw=atan2(w[1].x,w[1].y)
	var look=w[4]
	var n=int(w[2]/1.15)
	var lean=-atan2(w[7]-w[6],w[2])
	var tint={"mesa":"c39468","snow":"6f5a46","wall":"a9a08c","deck":"8a7356","earth":"7a6248","sand":"8a7254"}.get(look,"9a8a70")
	for k in n:
		var p=w[0]+w[1]*(k+.5)*w[2]/n
		if not b.area.inside(p) or b.area.laid(p,0):continue
		b.own(p)
		var g=b.arena.stock
		g.at(Vector3(p.x,height(p),p.y),yaw)
		var c=Color(tint).darkened(.09*absf(sin(k*2.3)))
		if look in ["mesa","snow","sand","earth"]:
			g.box(Vector3(.05*sin(k*3.),.05,0),Vector3(w[3]*1.75,.2,.34),c,Vector3(lean,.03*sin(k*1.7),0))
		else:g.box(Vector3(0,.03,0),Vector3(w[3]*1.96,.1,.22),c,Vector3(lean,0,0))
		g.at()
	for e in [0.,1.]:
		for s in [-1,1]:
			var p=w[0]+w[1]*(w[2]*e+(-.7 if e==0. else .7))+w[1].orthogonal()*s*(w[3]+.35)
			if not b.area.inside(p) or b.area.road_gap(p)<.3:continue
			b.own(p)
			var g=b.arena.stock
			g.at(Vector3(p.x,height(p),p.y),yaw)
			if look=="mesa":
				for j in 3:g.solid(Vector3(.05*sin(j*2.+s),.18+j*.3,0),Vector3(.62-.13*j,.32,.56-.12*j),["b98055","d3a274","e6c79a"][j],.86,Vector3(0,j*1.3,0),6)
			else:
				g.rod(Vector3.ZERO,Vector3(0,1.15,0),.08,"6b4c35" if look!="wall" else "b7ad97",.9,6)
				g.box(Vector3(0,1.05,0),Vector3(.2,.26,.2),{"snow":"c4512f","wall":"d8c99a","deck":"d9a83c"}.get(look,"d8c9a0"))
			g.at()

# One length of face: x along it, +z out over the low side, y from its foot.
func piece(b,p,face,w,foot,rise,look,n,deep=0.):
	var yaw=atan2(face.x,face.y)
	var away=face.y<-.35        # its back is turned to the camera
	var step=maxf(.4,snappedf(rise,.4))
	var v=posmod(n,3)
	var key="face %s %.1f %d %s"%[look,step,v,away]
	if not b.stamps.has(key):
		var draw=Callable(self,{"mesa":"rock","snow":"ice","wall":"cast","deck":"dock","earth":"sleepers","sand":"sleepers"}[look])
		b.stamps[key]=Pine.stamp(func(g):draw.call(g,step,v,away),[])
	b.own(p)
	var t=Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(Vector3(w/WIDE+.03,rise/step,1.)),Vector3(p.x,foot,p.y)-Vector3(face.x,0,face.y)*deep*.3)
	(b.arena.stock if look in ["mesa","snow","earth","sand"] else b.shells).copy(t,b.stamps[key][0],-1)

# Bedded red stone, each band stepped back a little, with a pale lip on top.
func rock(g,high,v,away):
	if away:
		g.box(Vector3(0,high*.5-.05,-.15),Vector3(WIDE,high-.1,.5),"7c4229")
		for i in 3:g.solid(Vector3((i-1)*.84,high-.02,-.05),Vector3(.92,.26,.8),["c98d5e","bd7a4c","d29a6a"][(i+v)%3],.84,Vector3(0,.3*sin(i*2.+v),0),6)
		return
	g.box(Vector3(0,high*.5-.05,-.35),Vector3(WIDE,high-.1,.5),"6d3822")
	var n=maxi(1,roundi(high/.62))
	var h=high/n
	for j in n:
		for i in 2:
			var c=Color(BANDS[(j*3+v+i)%8]).darkened(.10*(n-1-j)/n)
			g.solid(Vector3((i-.5)*1.24+.16*sin(j*2.+v),h*(j+.5),.28-.12*j+.12*sin(j*3.+i*2.+v)),Vector3(1.42+.1*sin(i+j),h+.07,1.05),c,.93,Vector3(.03*sin(j+v),.14*sin(j*2.+i*3.+v),0),6)
	for i in 3:g.solid(Vector3((i-1)*.82,high+.03,.30-.12*n+.06*sin(i*3.+v)),Vector3(.95,.2,.95),["d39a69","c98d5e","dca878"][(i+v)%3],.86,Vector3(0,.4*sin(i*2.+v),0),6)
	for i in 3-v%2:P.rock(g,Vector3((i-1)*.9+.2*sin(v*2.),0,.95+.22*sin(i*2.+v)),Vector3(.62+.2*sin(i+v),.42,.5),BANDS[(i+v)%8],i+v)

# Dark stone under a thick roll of snow, some icicles, a drift at the foot.
func ice(g,high,v,away):
	if away:
		for i in 2:g.solid(Vector3((i-.5)*1.25,high-.02,-.1),Vector3(1.5,.42,1.1),"e4edf1",.6,Vector3(0,.1*sin(i+v),0),8)
		return
	g.box(Vector3(0,high*.5-.05,-.35),Vector3(WIDE,high-.1,.5),"4c555d")
	var n=maxi(1,roundi(high/.7))
	var h=high/n
	for j in n:
		for i in 3:g.solid(Vector3((i-1)*.85+.12*sin(j*2.+v),h*(j+.5),.2-.1*j+.13*sin(j*3.+i*2.+v)),Vector3(.98,h+.08,1.),["6a747c","59636c","77828a","626c74"][(i+j*2+v)%4],.88,Vector3(.05*sin(j+v),.4*sin(j*2.+i*3.+v),.04*sin(i*2.)),5)
	for i in 2:g.solid(Vector3((i-.5)*1.24,high+.02,.12+.1*sin(i*2.+v)),Vector3(1.5,.46,1.35),"eaf2f5",.62,Vector3(.05,.1*sin(i+v),0),8)
	for i in 4:g.solid(Vector3(-1.05+i*.68+.1*sin(i*4.+v),high-.36-.09*(i%3),.62),Vector3(.12,.34+.18*(i%3),.12),"bfe0ea",.0,Vector3(PI,0,0),5)
	g.solid(Vector3(.2*sin(v*2.),.12,.85),Vector3(WIDE+.3,.5,1.4),"dbe6ea",.35,Vector3(.1,0,0),7)

# Poured wall with a coping, a wet line and rust below its drains.
func cast(g,high,v,away):
	if away:
		g.box(Vector3(0,high*.5-.05,-.15),Vector3(WIDE,high-.1,.5),"6f6b62")
		g.box(Vector3(0,high+.04,-.05),Vector3(WIDE-.03,.2,.75),"b9b19c")
		return
	g.box(Vector3(0,high*.5-.05,0),Vector3(WIDE,high-.1,1.),["8f8a7c","878273","969081"][v])
	g.box(Vector3(0,.22,.53),Vector3(WIDE,.44,.1),"5f6350")
	for x in [-1.18,1.18]:g.box(Vector3(x,high*.5,.52),Vector3(.12,high-.1,.12),"7a766a")
	g.box(Vector3(0,high+.04,.08),Vector3(WIDE-.03,.24,1.1),"c0b8a2")
	if v==1:
		g.solid(Vector3(.1,high*.55,.52),Vector3(.34,.1,.34),"33312e",1.,Vector3(PI*.5,0,0),9)
		g.box(Vector3(.1,high*.27,.515),Vector3(.26,high*.5,.04),"7a5234")
	if v==2:
		for i in 4:g.box(Vector3(-.7+i*.4,high*(.4+.13*(i%3)),.51),Vector3(.3,.09,.03),"69655a",Vector3(0,0,.5*sin(i*2.)))

# Edge of a loading platform: shadow gap, timber fenders, a painted line on top.
func dock(g,high,v,away):
	if away:
		g.box(Vector3(0,high*.5-.05,-.15),Vector3(WIDE,high-.1,.5),"5f5d59")
		g.box(Vector3(0,high+.02,-.05),Vector3(WIDE-.03,.1,.7),"c9a33c" if v else "a5a096")
		return
	g.box(Vector3(0,high*.5-.05,-.1),Vector3(WIDE,high-.1,.8),["7b7871","74716a","827f77"][v])
	g.box(Vector3(0,high-.1,.1),Vector3(WIDE-.03,.24,1.),"a5a096")
	g.box(Vector3(0,high+.03,.34),Vector3(WIDE-.1,.03,.32),"d0a63a" if v else "8f7a45")
	for x in [-.8,.75]:g.box(Vector3(x,high*.45,.42),Vector3(.26,high*.85,.22),"5b432f",Vector3(0,0,.03*sin(x*4.+v)))
	if v==1:g.solid(Vector3(0,high*.5,.42),Vector3(.62,.24,.62),"29282a",1.,Vector3(PI*.5,0,0),10)

# Old sleepers stacked behind posts, earth coming over the top.
func sleepers(g,high,v,away):
	if away:
		g.box(Vector3(0,high*.5-.05,-.15),Vector3(WIDE,high-.1,.5),"5b4632")
		for i in 3:g.solid(Vector3((i-1)*.85,high,-.1),Vector3(1.,.26,.8),["8f7a52","7d6a45","998258"][(i+v)%3],.6,Vector3(0,i+v,0),7)
		return
	g.box(Vector3(0,high*.5-.05,-.3),Vector3(WIDE,high-.1,.5),"4a3828")
	var n=maxi(1,roundi(high/.32))
	for j in n:g.box(Vector3(.05*sin(j*2.+v),high*(j+.5)/n,.12-.05*j+.03*sin(j*3.+v)),Vector3(WIDE-.04,high/n-.03,.34),["6f5238","5f4630","7d5e40"][(j+v)%3],Vector3(0,.015*sin(j*2.+v),0))
	for x in [-.85,.85]:g.box(Vector3(x,high*.52,.36),Vector3(.24,high*1.08,.24),"55402d",Vector3(-.04,0,.02*sin(x*3.+v)))
	for i in 3:g.solid(Vector3((i-1)*.85,high+.02,-.25),Vector3(1.,.26,.8),["8f7a52","7d6a45","998258"][(i+v)%3],.6,Vector3(0,i+v,0),7)

# Loose stone on a slope too steep to stand on, with a pale lip above it.
func scree(b,p,face,w,run,look,n):
	var tints=BANDS if look=="mesa" else (["7a848c","dbe6ea","69737b","c9d6dc"] if look=="snow" else ["7d7468","8d8474","6b6358","998f7c"])
	var lip="d39a69" if look=="mesa" else ("eaf2f5" if look=="snow" else "b7a98a")
	var side=face.orthogonal()
	b.own(p)
	var g=b.arena.stock
	for k in 5:
		var q=p+face*run*(-.42+.2*k+.05*sin(k*3.+n))+side*w*(.42*sin(k*2.4+n*1.7))
		g.at(Vector3(q.x,height(q)-.12,q.y),k*1.3+n)
		var r=.5+.45*absf(sin(k*1.9+n*2.3))+.08*k
		P.rock(g,Vector3.ZERO,Vector3(r*1.2,r*.8,r),tints[(k+n)%tints.size()],k+n)
	var q=p-face*(run*.5+.1)
	for i in 3:
		var e=q+side*w*(i-1)*.33
		g.at(Vector3(e.x,height(e),e.y),atan2(face.x,face.y))
		g.solid(Vector3(0,.02,0),Vector3(w*.38,.26,.8),lip,.8,Vector3(0,.3*sin(i*2.+n),0),6)
	g.at()
