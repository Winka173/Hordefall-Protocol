extends RefCounted
# Round flesh for the parts that are still drawn from blocks. Geometry asks for
# it while `soft` is set: a prism becomes a smooth lump, a rod a limb with round
# ends, a spike keeps its point and a box gets worn edges. Every shape is made
# once at unit size and then only stretched into place.
static var stock={}
static var paint={}
static var latch=Mutex.new()

# Height over radius, in steps fine enough that no eye tells them apart.
static func step(a):return snappedf(log(clampf(a,.05,40.))/log(2.),.25)

static func add(g,frame:Transform3D,p:Vector3,size:Vector3,tint:Color,top:float,tilt:Vector3,sides:int,offset:Vector3):
	var t:=frame*Transform3D(Basis.from_euler(tilt),p)
	var hx:=size.x*.5
	var hz:=size.z*.5
	if sides==4:
		block(g,t,size,tint)
		return
	var wide:=maxf(hx,hz)
	var a:=pow(2.,step(size.y/maxf(.001,(hx+hz)*.5)))
	var n:=14 if wide>.24 else (10 if wide>.1 else (7 if wide>.045 else 5))
	var kind:=int(absf(p.x*17.+p.y*31.+p.z*13.))%3
	var key:=[n,a,snappedf(top,.05),kind if a<2.6 and top>.15 else 0]
	latch.lock()
	if not stock.has(key):stock[key]=lathe(key[0],a,key[2],key[3])
	var form:Array=stock[key]
	var hue:=[key,tint]
	if not paint.has(hue):paint[hue]=colours(form[2],tint)
	var shades:PackedColorArray=paint[hue]
	latch.unlock()
	# The far end is moved sideways, as in a leaning flame.
	var up:=t.basis*(Vector3(0,size.y,0)+offset)/a
	var b:=Basis(t.basis.x*hx,up,t.basis.z*hz)
	g._v.append_array(Transform3D(b,t.origin+t.basis*offset*.5)*form[0])
	var m:=b.inverse().transposed()
	# Not of length one, but the mesh only keeps where they point.
	g._n.append_array(Transform3D(m,Vector3.ZERO)*form[1])
	g._c.append_array(shades)

static func colours(shade,tint):
	var out:=PackedColorArray()
	out.resize(shade.size())
	for i in shade.size():
		var k:float=shade[i]
		out[i]=Color(tint.r*k,tint.g*k,tint.b*k,tint.a)
	return out

# Radius one, height a, from below to above.
static func lathe(n:int,a:float,top:float,kind:int):
	var long:=a>2.6
	var spike:=top<=.15
	var e:float=minf(a*.45,.5 if long else .85)
	var over:float=.3 if long else 0.
	var rows=[]             # height, radius, shade
	var arch=[0.,.38,.72,1.] if n>7 else [0.,.5,1.]
	for d in arch:
		var c:float=sin(d*PI*.5)
		rows.append([-a*.5-over+e*(1.-cos(d*PI*.5)),(1.-e)+e*c if d>0. else 0.,lerpf(.7,.95,c)])
	if spike:
		for u in ([.4,.7,.9] if n>5 else [.6]):rows.append([a*(u-.5),1.+.1*sin(PI*u),.96+.1*u])
		rows.append([a*.5,0.,1.1])
	else:
		if a>.9 and n>7:rows.append([0.,1.05,1.])
		arch.reverse()
		for d in arch:
			var c:float=sin(d*PI*.5)
			rows.append([a*.5+over-e*(1.-cos(d*PI*.5)),(1.-e)+e*c if d>0. else 0.,lerpf(1.12,1.,c)])
	var grid=[]
	for r in rows:
		var u:float=clampf(r[0]/a+.5,0.,1.)
		var line:=PackedVector3Array()
		for i in n:
			var w:=(i+.5)*TAU/n
			var cs:=cos(w)
			var sn:=sin(w)
			# A touch fuller than a circle, like the eight corners it replaces.
			var q:=pow(pow(absf(cs),2.5)+pow(absf(sn),2.5),-.4)
			var rad:float=r[1]*lerpf(1.,top,u)*q
			if kind or not long and not spike:rad*=1.+.055*sin(w*2.+kind*2.1+r[0]*2.6)+.04*sin(w*3.-kind*1.3-r[0]*4.1)
			line.push_back(Vector3(cs*rad,r[0],sn*rad))
		grid.append(line)
	var last:=grid.size()-1
	var slope=[]
	for k in grid.size():
		var line:=PackedVector3Array()
		for i in n:
			var along:Vector3=grid[mini(k+1,last)][i]-grid[maxi(k-1,0)][i]
			var round_:Vector3=grid[k][(i+1)%n]-grid[k][(i+n-1)%n]
			var out:=along.cross(round_)
			if k==0:out=Vector3.DOWN
			elif k==last and not spike:out=Vector3.UP
			elif out.length()<.00001:out=Vector3(cos((i+.5)*TAU/n),.3,sin((i+.5)*TAU/n))
			line.push_back(out.normalized())
		slope.append(line)
	var v:=PackedVector3Array()
	var s:=PackedVector3Array()
	var c:=PackedFloat32Array()
	for k in last:
		for i in n:
			var j:=(i+1)%n
			for q in [[k,i],[k,j],[k+1,j],[k,i],[k+1,j],[k+1,i]]:
				v.push_back(grid[q[0]][q[1]])
				s.push_back(slope[q[0]][q[1]])
				c.push_back(rows[q[0]][2])
	return [v,s,c]

# A box whose edges are worn off. Its sides stay flat to the light.
static func block(g,t:Transform3D,size:Vector3,tint:Color):
	var h:=size*.5
	var r:float=minf(.03,minf(h.x,minf(h.y,h.z))*.42)
	var key:=[snappedf(r/h.x,.06),snappedf(r/h.y,.06),snappedf(r/h.z,.06)]
	latch.lock()
	if not stock.has(key):stock[key]=brick(key[0],key[1],key[2])
	var form:Array=stock[key]
	var hue:=[key,tint]
	if not paint.has(hue):paint[hue]=colours(form[2],tint)
	var shades:PackedColorArray=paint[hue]
	latch.unlock()
	g._v.append_array(Transform3D(t.basis.x*h.x,t.basis.y*h.y,t.basis.z*h.z,t.origin)*form[0])
	g._n.append_array(Transform3D(t.basis,Vector3.ZERO)*form[1])
	g._c.append_array(shades)

# From -1 to 1 on every side, with the wear along each of the three.
static func brick(a:float,b:float,c:float):
	var rings=[]
	for q in [[-1.,1.,-1],[-1.+b,0.,0],[1.-b,0.,0],[1.,1.,1]]:
		var x:float=1.-a*q[1]
		var z:float=1.-c*q[1]
		var line=[]
		for w in [[x,-z+c,1,0],[x,z-c,1,0],[x-a,z,0,1],[-x+a,z,0,1],[-x,z-c,-1,0],[-x,-z+c,-1,0],[-x+a,-z,0,-1],[x-a,-z,0,-1]]:
			line.append([Vector3(w[0],q[0],w[1]),Vector3(w[2],0,w[3]) if q[2]==0 else Vector3(0,q[2],0)])
		rings.append(line)
	var list=[]
	for k in 3:
		for i in 8:
			var j:=(i+1)%8
			list.append_array([rings[k][i],rings[k][j],rings[k+1][j],rings[k][i],rings[k+1][j],rings[k+1][i]])
	for i in range(1,7):list.append_array([rings[0][0],rings[0][i+1],rings[0][i],rings[3][0],rings[3][i],rings[3][i+1]])
	var v:=PackedVector3Array()
	var n:=PackedVector3Array()
	var s:=PackedFloat32Array()
	for q in list:
		v.push_back(q[0])
		n.push_back(q[1])
		s.push_back(.93+.08*q[1].y-.04*sin(q[0].x*3.+q[0].z*5.))
	return [v,n,s]

# The rings of Geometry.loft with light that runs round them. Both ends stay flat.
static func loft(g,t:Transform3D,rings,tint:Color,sides:int):
	var grid=[]
	for ring in rings:
		var mid:=Vector3(ring[4] if ring.size()>4 else 0.,ring[0],ring[3])
		var line:=PackedVector3Array()
		for i in sides:
			var way:=Vector2.from_angle((i+.5)*TAU/sides)
			line.push_back(t*(mid+Vector3(way.x*ring[1]*.5,0,way.y*ring[2]*.5)))
		grid.append(line)
	var last:=grid.size()-1
	var slope=[]
	for k in grid.size():
		var line:=PackedVector3Array()
		for i in sides:
			var along:Vector3=grid[mini(k+1,last)][i]-grid[maxi(k-1,0)][i]
			var about:Vector3=grid[k][(i+1)%sides]-grid[k][(i+sides-1)%sides]
			line.push_back(along.cross(about).normalized())
		slope.append(line)
	for k in last:
		for i in sides:
			var j:=(i+1)%sides
			for q in [[k,i],[k,j],[k+1,j],[k,i],[k+1,j],[k+1,i]]:put(g,grid[q[0]][q[1]],slope[q[0]][q[1]],tint)
	for end in [0,last]:
		var ring:PackedVector3Array=grid[end]
		var n:=(t.basis.y*(1. if end else -1.)).normalized()
		var shade:=tint if end else tint.darkened(.19)
		for i in range(1,sides-1):
			put(g,ring[0],n,shade)
			put(g,ring[i if end else i+1],n,shade)
			put(g,ring[i+1 if end else i],n,shade)

static func put(g,p:Vector3,n:Vector3,tint:Color):
	g._v.push_back(p)
	g._n.push_back(n)
	g._c.push_back(g._mul(tint,g._vary(p)))

# A mass of leaves: a dark heart and sprays that stand off it on all sides. The
# light runs round the whole mass, so a crown reads as one body from afar.
static func leaves(g,p:Vector3,size:Vector3,tint,turned:float=0.,cards:int=46):
	var t:Transform3D=g.frame*Transform3D(Basis(Vector3.UP,turned),p)
	t.basis=t.basis*Basis.from_scale(size*.5)
	var c:=Color(tint)
	var kind:=int(absf(p.x*7.+p.z*11.+turned*3.))%3
	g.later(func(m):spray(m,t,c,kind,cards))

static func spray(g,t:Transform3D,tint:Color,kind:int,cards:int):
	var key:=["leaves",kind,cards]
	latch.lock()
	if not stock.has(key):stock[key]=foliage(kind,cards)
	var form:Array=stock[key]
	var hue:=[key,tint]
	if not paint.has(hue):paint[hue]=colours(form[2],tint)
	var shades:PackedColorArray=paint[hue]
	latch.unlock()
	g._v.append_array(t*form[0])
	var normals:PackedVector3Array=Transform3D(t.basis.inverse().transposed(),Vector3.ZERO)*form[1]
	for i in normals.size():normals[i]=normals[i].normalized()
	g._n.append_array(normals)
	g._c.append_array(shades)

static func foliage(kind:int,cards:int):
	var dice:=RandomNumberGenerator.new()
	dice.seed=kind*977+cards
	var heart:Array=lathe(5,1.5,.7,kind)
	var v:=PackedVector3Array()
	var n:=PackedVector3Array()
	var s:=PackedFloat32Array()
	for q in heart[0]:v.push_back(q*Vector3(.76,.92,.76))
	n.append_array(heart[1])
	for k in heart[2]:s.push_back(k*.6)
	var long:=2.5/sqrt(float(cards))
	for i in cards:
		# Even all round, none underneath where nobody looks.
		var y:=1.-1.72*(i+.5)/cards
		var ring:=sqrt(maxf(0.,1.-y*y))
		var a:=i*2.39996+dice.randf()*.5
		var out:=Vector3(cos(a)*ring,y,sin(a)*ring)
		var side:=out.cross(Vector3.UP if absf(y)<.94 else Vector3.RIGHT).normalized()
		var rise:=side.cross(out).normalized()
		var turn:=dice.randf_range(-1.1,1.1)
		var way:=(rise*-cos(turn)+side*sin(turn)+out*dice.randf_range(.25,.7)).normalized()
		var wide:=way.cross(out).normalized()*long*dice.randf_range(.34,.5)
		var root:=out*dice.randf_range(.62,.8)
		var tip:=root+way*long*dice.randf_range(.85,1.3)
		var mid:=root.lerp(tip,.45)-out*long*.1
		var shade:=lerpf(.66,1.16,smoothstep(-.7,.9,y))*dice.randf_range(.84,1.14)
		# Folded along the middle, and only the side that looks outward is drawn.
		for w in [[root,mid+wide,tip],[root,tip,mid-wide]]:
			if (w[2]-w[0]).cross(w[1]-w[0]).dot(out)<0.:w.reverse()
			for q in w:
				v.push_back(q)
				n.push_back((out+Vector3.UP*.25).normalized())
				s.push_back(shade*(1.1 if q==tip else (.8 if q==root else 1.)))
	return [v,n,s]
