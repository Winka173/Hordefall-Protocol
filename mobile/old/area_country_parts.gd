extends RefCounted
# What Red Mesa, Salt Strand and Vesper Hill share: closed houses in the manner
# of each place, walls along a line, and the walk around an outline. `b` is the
# builder in area_build.gd. Local x runs right and z towards the camera at yaw 0.
const P=preload("res://old/landmark_parts.gd")
const Base=preload("res://old/area_parts.gd")
const Pine=preload("res://old/area_pine_parts.gd")
const Far=preload("res://old/far_props.gd")
const Garage=preload("res://old/garage.gd")
const MUD=["b07c57","a87552","ba8862","9f7050"]
const LIME=["b9a88c","ad9a7e","c2b294","a4927a"]
const ROCK=["8d8371","7d7463","9a8f7b","857a67"]
const TILES=["9a5a44","8c5140","a4654c","874c3c"]
const SALT=["7d8a88","8c8b80","74807f","8a8272"]

static func at(b,p,yaw=0.,y=0.):return Base.at(b,p,yaw,y)
static func earth(b,p,yaw=0.,y=0.):return Pine.earth(b,p,yaw,y)
static func wood(b,p,yaw=0.,y=0.):return Pine.wood(b,p,yaw,y)
static func off(p,yaw,x,z):return p+Vector2(x,z).rotated(-yaw)
static func vec(v):return Vector2(v[0],v[1])
static func light(b,kind,p,yaw,opt=null):b.arena.fixtures.append([kind,p,yaw,opt])
static func wall(b,p,yaw,x,z,hx,hz):b.wall(off(p,yaw,x,z),yaw,Vector2(hx,hz))
static func low(b,p,yaw,x,z,hx,hz):b.low(off(p,yaw,x,z),yaw,Vector2(hx,hz))

# Drawn once per key, copied from then on, and set on the ground's own height.
static func lay(b,key,draw,p,yaw,into="hard",y=0.):
	key="country "+key
	if not b.stamps.has(key):b.stamps[key]=Pine.stamp(draw,[])
	b.own(p)
	b.copy(b.stamps[key],b.arena.stock if into=="stock" else (b.hard if into=="hard" else b.shells),p,yaw,b.area.height(p)+y)

static func room(b,p,yaw,x,z,margin,what):
	if b.area.inside(p) and b.open(p,[x,z],yaw,margin):return true
	b.missed.append([what,p.round()])
	return false

static func words(b,text,p3,yaw,size=.011,tint="d8d2bd",tilt=0.):
	var label=Label3D.new()
	b.arena.add_child(label)
	label.font=preload("res://old/BarlowCondensed-ExtraBold.ttf")
	label.font_size=72
	label.pixel_size=size
	label.modulate=Color(tint)
	label.text=text
	label.rotation=Vector3(0,yaw,tilt)
	label.position=p3

# ---- closed houses ----------------------------------------------------------
# w wide, d deep, h to the eaves, the front along +z. Four variants each.
static func closed(b,style,p,yaw,w,d,h,n=0):
	if not room(b,p,yaw,w*.5,d*.5,.1,style):return false
	lay(b,"%s %.1f %.1f %.1f %d"%[style,w,d,h,n%4],func(g):draw(g,style,w,d,h,n%4),p,yaw,"shells")
	b.wall(p,yaw,Vector2(w,d)*.5)
	if n%5==1:light(b,"flood",off(p,yaw,w*.3,d*.5+.4),yaw)
	return true

static func draw(g,style,w,d,h,n):
	match style:
		"adobe":adobe(g,w,d,h,n)
		"casa":casa(g,w,d,h,n)
		"boards":shanty(g,w,d,h,n)

static func opening(g,x,y,w,h,z,frame,fill,shut=null):
	g.box(Vector3(x,y,z),Vector3(w+.22,h+.22,.07),frame)
	g.box(Vector3(x,y,z+.03),Vector3(w,h,.06),fill)
	if shut!=null:
		for s in [-1,1]:g.box(Vector3(x+s*(w*.5+w*.26),y,z+.07),Vector3(w*.46,h+.04,.06),shut,Vector3(0,s*.22,0))

# Mud brick: battered walls with round corners, beam ends and a parapet.
static func adobe(g,w,d,h,n):
	var c=Color(MUD[n])
	g.solid(Vector3(0,h*.5,0),Vector3(w,h,d),c,.97,Vector3.ZERO,4)
	for s in [-1,1]:
		for t in [-1,1]:g.solid(Vector3(s*w*.47,h*.52,t*d*.47),Vector3(.8,h*1.05,.8),c.darkened(.05),.74)
	for s in [-1,1]:
		g.solid(Vector3(0,h+.16,s*(d*.5-.16)),Vector3(w-.3,.5,.34),c.lightened(.05),.8,Vector3.ZERO,4)
		g.solid(Vector3(s*(w*.5-.16),h+.16,0),Vector3(.34,.5,d-.3),c.lightened(.03),.8,Vector3.ZERO,4)
	g.box(Vector3(0,h+.03,0),Vector3(w-.6,.08,d-.6),"8d6a4c")
	for k in int(w/.8):g.rod(Vector3((k+.5)*.8-int(w/.8)*.4,h-.42,d*.5-.1),Vector3((k+.5)*.8-int(w/.8)*.4,h-.45,d*.5+.45),.08,"5f412c",1.,6)
	opening(g,-w*.18 if n%2 else w*.18,1.05,1.05,2.1,d*.485,"5f412c","4f7a78" if n<2 else "6b4a34")
	opening(g,w*.24 if n%2 else -w*.24,1.55,.95,.9,d*.485,"6b4a34","26302f","4f7a78" if n<2 else null)
	# Plaster gone from the lower courses: bricks show through.
	for k in 9:g.box(Vector3(sin(k*2.4+n)*w*.42,.3+.16*(k%4),d*.497),Vector3(.55,.13,.05),Color("8a5a3e").darkened(.06*(k%3)))
	for k in 6:g.solid(Vector3((k-2.5)*w*.17,.12,d*.5+.15),Vector3(w*.2,.3,.7),"a86a45",.4,Vector3(0,k,0),7)
	P.ladder(g,Vector3(w*.42,0,d*.5+.5),Vector3(w*.42,h+.7,d*.5+.02),.4,8,"6b4c35") if n==2 else null
	for k in 5:
		if n in [1,3]:g.solid(Vector3(-w*.36+.16*k,h-.85-.04*(k%2),d*.5+.12),Vector3(.12,.6,.12),"8d2a1e",.3,Vector3(PI,0,0),5)
	g.box(Vector3(w*.2,h+.35,-d*.2),Vector3(.8,.6,.8),"7f827b") if n!=1 else null

# Two slopes with the ridge along x, gables, and rows of tiles or sheets.
static func pitched(g,w,d,h,rise,coat,tint,step,lost,over=.32):
	for s in [-1,1]:Garage.face(g,[Vector3(s*w*.5,h,-d*.5),Vector3(s*w*.5,h,d*.5),Vector3(s*w*.5,h+rise,0)],coat,Vector3(s,0,0))
	var a=atan2(rise,d*.5)
	var long=Vector2(d*.5,rise).length()+over
	var c=Color(tint)
	var m=maxi(2,int((w+.5)/step))
	for s in [-1,1]:
		var mid=Vector3(0,h+rise-sin(a)*long*.5+.06,s*cos(a)*long*.5)
		g.box(mid,Vector3(w+.4,.09,long),c.darkened(.28),Vector3(a*s,0,0))
		for k in m:
			if (k*7+int(w*3.)+s)%lost==1:continue
			g.box(mid+Vector3((k+.5)*(w+.5)/m-(w+.5)*.5,.07,0),Vector3((w+.5)/m*.62,.1,long+.05),c.darkened(.045*((k*3+s)%4)),Vector3(a*s,0,0))
	g.box(Vector3(0,h+rise+.1,0),Vector3(w+.5,.16,.34),c.darkened(.12))

# Village masonry: patchy lime over stone, shutters, a stair or a vine.
static func casa(g,w,d,h,n):
	var c=Color(LIME[n])
	g.box(Vector3(0,h*.5,0),Vector3(w,h,d),c)
	pitched(g,w,d,h,d*.24,c.darkened(.06),TILES[n],.5,11)
	for s in [-1,1]:
		for k in int(h/.5):
			g.box(Vector3(s*(w*.5-.12-.05*(k%2)),.25+k*.5,d*.5-.05),Vector3(.42-.12*(k%2),.42,.18),ROCK[(k+n)%4])
	for k in 14:
		var q=Vector3(sin(k*2.4+n)*w*.43,.25+absf(sin(k*1.7+n))*h*.8,d*.505)
		g.box(q,Vector3(.44+.1*(k%3),.24,.05),ROCK[(k*3+n)%4],Vector3(0,0,.04*sin(k)))
	var paint=["566b5a","5f7078","7a4438","6b5a44"][n]
	opening(g,w*.2 if n%2 else -w*.2,1.1,1.1,2.2,d*.5,"8f8573",paint)
	g.box(Vector3(w*.2 if n%2 else -w*.2,.1,d*.5+.35),Vector3(1.7,.2,.7),"8f8573")
	opening(g,-w*.22 if n%2 else w*.22,1.6,.8,1.,d*.5,"8f8573","26302f",paint)
	if h>3.8:
		for s in [-1,1]:opening(g,s*w*.22,h-.85,.75,.95,d*.5,"8f8573","26302f",paint)
		g.box(Vector3(0,h-1.55,d*.5+.35),Vector3(w*.7,.1,.7),"6b5a48") if n==1 else null
	# Weeds in the gutter, a bench or a stack of pots by the door.
	for k in 4:g.solid(Vector3((k-1.5)*w*.22,.2,d*.5+.3),Vector3(.45,.36,.4),"7d5344" if k%2 else "566b3f",.7 if k%2 else .3,Vector3(0,k,0),7)
	if n==3:
		for k in 9:g.solid(Vector3(w*.42-.3*absf(sin(k)),.5+k*h*.09,d*.5+.1),Vector3(.7,.5,.2),["4f6138","5f7040","6d7a45"][k%3],.6,Vector3(0,0,k),6)
	g.box(Vector3(w*.3,h+d*.24+.1,-d*.12),Vector3(.55,1.1,.55),ROCK[n])

# A shed of tarred boards with net floats, for the shore.
static func shanty(g,w,d,h,n):
	var c=Color(SALT[n])
	g.box(Vector3(0,h*.5,0),Vector3(w-.1,h,d-.1),c.darkened(.25))
	var m=int(w/.42)
	for k in m:
		if (k*5+n)%13==3:continue
		for s in [-1,1]:g.box(Vector3((k+.5)*w/m-w*.5,h*.5-.04*((k+n)%3),s*d*.5),Vector3(w/m-.04,h-.06*((k*3)%4),.08),c.darkened(.05*((k*3+n)%4)))
	m=int(d/.42)
	for k in m:
		for s in [-1,1]:g.box(Vector3(s*w*.5,h*.5,(k+.5)*d/m-d*.5),Vector3(.08,h,d/m-.04),c.darkened(.05*((k*3+n)%4)))
	pitched(g,w,d,h,d*.3,c.darkened(.18),["6b6458","7a4a38","5f6a6a","6f5a48"][n],.55,7)
	opening(g,w*.18 if n%2 else -w*.18,1.05,1.1,2.1,d*.52,"5b4c3d",["7a4438","4f6b72","8a6a3a","566052"][n])
	opening(g,-w*.22 if n%2 else w*.22,1.5,.8,.7,d*.52,"c2bba6","26302f")
	for k in 5:g.solid(Vector3(-w*.42+.05*k,h-.4-k*.34,d*.54),Vector3(.3,.3,.24),["b5563c","c9b98a","4f6b72"][(k+n)%3],.8,Vector3.ZERO,7)
	for k in 6:g.solid(Vector3((k-2.5)*w*.18,.1,d*.5+.1),Vector3(w*.17,.3,.5),"c9c5b6",.5,Vector3(0,k,0),6)
	P.ring(g,Vector3(w*.36,1.5,d*.56),.32,.07,"b5563c" if n%2 else "c9c5b6",12,Vector3.BACK)

# ---- lines --------------------------------------------------------------------
# Calls draw(p,yaw,k,step) along a polyline and leaves the given gaps
# [metres along, half width] and everything a road or a wall occupies.
static func along(b,line,step,gaps,draw,half=.2,margin=.5):
	var pts=line.map(func(q):return q if q is Vector2 else Vector2(q[0],q[1]))
	var run=0.
	var no=0
	for i in pts.size()-1:
		var a=pts[i]
		var c=pts[i+1]
		var span=a.distance_to(c)
		var n=maxi(1,roundi(span/step))
		var yaw=-(c-a).angle()
		for k in n:
			no+=1
			var p=a.lerp(c,(k+.5)/n)
			var x=run+(k+.5)*span/n
			if gaps.any(func(v):return absf(x-v[0])<v[1]+step*.45):continue
			if b.area.road_gap(p)<margin or not b.area.inside(p) or not b.open(p,[step*.44,half],yaw,.0,true):continue
			draw.call(p,yaw,no,span/n)
		for v in gaps:
			if v[0]>=run and v[0]<run+span:b.keep(a+(c-a)/span*(v[0]-run),Vector2(v[1],2.),yaw)
		run+=span

# Around the outline. draw(middle, out, yaw, length, k, i) gets every piece.
static func round_(b,step,draw):
	var land=b.area.shapes[0]
	for i in land.size():
		var a=land[i]
		var c=land[(i+1)%land.size()]
		var way=a.direction_to(c)
		var out=way.orthogonal()
		if Geometry2D.is_point_in_polygon((a+c)*.5+out*1.,land):out=-out
		var n=maxi(1,roundi(a.distance_to(c)/step))
		for k in n:draw.call(a+way*(k+.5)*a.distance_to(c)/n,out,-way.angle(),a.distance_to(c)/n,k,i)

static func gated(b,p,wide=3.8):return b.area.road_gap(p)<1.2 or b.area.entries.any(func(e):return e.distance_to(p)<wide)

# Cars left in both lanes: every so many metres along a road.
static func stranded(b,name,rows):
	for r in b.area.roads:
		if r.name!=name:continue
		var l=b.area.Lane.new(r.points)
		for v in rows:
			var p=l.at(v[0],v[1])
			var yaw=l.yaw(v[0])+deg_to_rad(v[2])
			if b.area.inside(p) and b.open(p,[2.4,1.1],yaw,.2,true):b.put(v[3],p,yaw)
			else:b.missed.append(["stranded",p.round()])

# Broken paint and patches on a poured or tiled floor.
static func patches(b,poly,n,tints,size=1.6):
	var pts=PackedVector2Array(poly.map(func(q):return vec(q)))
	var box=Rect2(pts[0],Vector2.ZERO)
	for q in pts:box=box.expand(q)
	for k in n:
		var p=box.position+Vector2(fposmod(k*.618+.13,1.),fposmod(k*.414+.37,1.))*box.size
		if not Geometry2D.is_point_in_polygon(p,pts) or b.area.road_gap(p)<1.4:continue
		earth(b,p,k*2.4,b.area.height(p)).solid(Vector3(0,.012,0),Vector3(size*(1.+.5*sin(k*3.)),.02,size*(.8+.3*cos(k*5.))),tints[k%tints.size()],.8,Vector3.ZERO,7)
