extends RefCounted
# The two weak points of every Alpha. Eleven kinds, picked by the body, and one
# language for all: a lid opens and an amber heart beats while a shot from the
# player's side can hurt it. The lid shuts and the light dies when it cannot. A
# burst one leaves an open wound. One mesh and one draw call each: lids and
# heart are moved by alpha_point.gdshader.
const Geo=preload("res://old/geometry.gd")
const G=preload("res://old/growths.gd")
const Paint=Geo.Paint
const BONE=G.BONE
const IRON=G.IRON
const DARK=G.DARK
const HOT="ffb02e"
const WHITE="ffe27a"
const PIT="180c0e"
const MEAT="8a2a2c"
# kind, main colour, second colour
const KIND=[
	["heart","9c4a40",BONE],["heart","4d5a64",IRON],["heart","a83c38","8f7a50"],["geode","8b9496","6d7678"],["heart","a08a68",BONE],
	["tank","b98a34",IRON],["tank","66704c",IRON],["heart","5a4a58",IRON],["tank","b8402c","f0c23c"],["reactor","4b5e80","c98a4c"],
	["sac","8fae2c","5d6e30"],["ice","a8eaff","d5edf6"],["sac","b9d02c","6d7a24"],["magma","4a3a38","2c2322"],["reactor","5c6e8e","d8d2c0"],
	["tank","3a383c","c2382a"],["nest","b8788a","7a4e5e"],["sac","d08a98","96505e"],["maw","b03a46",BONE],["eyes","c9a494","9c6a64"],
	["heart","b8222e","e0c8a8"],["sac","d98a48","8d5a34"],["brain","4a4266","3b3550"],["nest","c4a48c","8a6a50"],["heart","9a6a40",BONE],
	["nest","8a6450","5a4236"],["heart","b0443c",BONE],["eyes","4a4260","352f4a"],["brain","8fd4d0","c4e6e0"],["heart","7a4a34",IRON],
	["sac","c4606a","8a3e48"],["nest","b88a4a","7f5e30"],["heart","6d3a32","d0a850"],["tank","7f5e3e","c9a24a"],["reactor","c0a04c","39588c"],
	["reactor","51585a","b4b9b0"],["maw","8a664e",BONE],["brain","d8708a","c9ccc4"],["eyes","7a5a70","5a4258"],["magma","3a2628","f0c04a"],
	["lantern","3b4144","84452a"],["nest","5f8781","35605f"],["tank","6e3f2a","626b4c"],["reactor","a5a08f","c8632b"],["nest","9a4c40","6e3a34"],["sac","b98a5a","6d3b33"]]
# Where the shoulder is taken: place (x outwards), lean to the side, lean back, size
const SPOT={
	3:[.5,.86,-.12,.75,.2,.88],5:[.5,.7,-.2,.85,.35,1.],8:[.5,.84,.02,.8,-.1,1.],9:[.5,.86,.06,.8,0.,1.],11:[.52,.78,.16,.85,-.2,1.05],14:[.5,.84,.04,.8,-.1,1.05],
	16:[.46,.86,.0,.7,.1,1.05],17:[.46,.84,.08,.75,-.1,1.],18:[.46,.88,-.04,.7,.2,1.05],19:[.44,.92,.08,.6,-.1,1.],20:[.46,.86,.04,.7,-.1,1.],
	21:[.62,.5,.1,1.05,-.1,1.15],22:[.48,.84,.1,.7,-.2,1.],27:[.46,.88,.1,.6,-.2,1.],30:[.46,.82,.06,.8,-.1,1.05],32:[.5,.84,-.12,.6,.3,1.05],33:[.5,.88,-.1,.8,.2,1.],
	35:[.5,.74,.06,.85,0.,1.],36:[.5,.62,-.22,.9,.5,1.05],38:[.46,.86,.0,.65,.1,1.05],39:[.52,.9,-.02,.7,.1,1.1],
	40:[.64,.93,-.18,0.,0.,.9],41:[.4,.66,-.08,.8,.1,.9],42:[.27,.72,-.5,.25,.85,.9],43:[.64,.9,-.44,0.,0.,.95],44:[.3,.14,-.26,.8,.1,1.],45:[.5,.78,-.2,.7,.3,1.05]}

static var mats={}

# Side 1 comes first: the rules in alpha.gd count the player's right-hand shots
# on the first organ, so the picture has to agree about which side was hit.
static func attach(z,id):
	for old in z.sockets:
		if is_instance_valid(old):
			old.get_parent().remove_child(old)
			old.free()
	z.sockets.clear()
	var row=SPOT.get(id,[.49,.86,-.02,.72,.05,1.])
	for s in [1,-1]:
		# The titans fill the plain key with the lamp or fan of their own rig.
		var node=put(z,"socket%d/%d"%[id,s]+("point" if id>39 else ""),func():return bake(id))
		node.transform=Transform3D(Basis.from_euler(Vector3(-row[4],0,-row[3]*s))*Basis.from_scale(Vector3.ONE*row[5]),Vector3(row[0]*s,row[1],row[2]))
		var hole=put(z,"socket%d/wound"%id,func():return hollow(id))
		hole.transform=node.transform
		hole.visible=false
		node.set_meta("wound",hole)
		z.sockets.append(node)
	show(z,0.,0.,[true,true])

static func put(z,key,make):
	var name=str(z.kind)+key
	if not z.models.has(name):z.models[name]=make.call()
	var n=MeshInstance3D.new()
	n.mesh=z.models[name]
	n.set_meta("salvage",["body",name])
	z.torso.add_child(n)
	return n

static func paint(id):
	var role=Paint.MACHINE if KIND[id][0] in ["tank","reactor","lantern"] else Paint.MUTATION
	if not mats.has(role):
		mats[role]=ShaderMaterial.new()
		mats[role].shader=preload("res://old/alpha_point.gdshader")
		Paint.bind(mats[role],role)
	return mats[role]

# ---- state -------------------------------------------------------------------

static func show(z,open,beat,alive):
	for i in 2:
		var n=z.sockets[i]
		n.visible=alive[i]
		n.get_meta("wound").visible=not alive[i]
		n.set_instance_shader_parameter("point",Vector4(open[i] if open is Array else open,beat,0.,0.))

# Same questions as resist() in alpha.gd, asked for a plain shot of the player.
static func exposed(g,z,a):
	var dir=g.flat(g.player).direction_to(g.flat(z))
	var front=Vector2(sin(z.rotation.y),cos(z.rotation.y))
	var side=int(dir.cross(front)>0.)
	var flank=dir.dot(front)>-.46
	if z.get_meta("boss")==1 and z.shield>0. and not flank:return [0.,0.]
	if a.rest<=0. and not flank:return [0.,0.]
	var out=[0.,0.]
	out[side]=1.
	return out

static func tick(g,z,a,dt):
	if z.sockets.size()<2 or not z.sockets[0].has_meta("wound"):return
	var s=z.get_meta("points",{"open":[0.,0.],"t":0.,"drip":0.})
	z.set_meta("points",s)
	var want=exposed(g,z,a)
	s.t+=dt*(1.75 if a.rest>0. else 1.25)
	# Two knocks and a pause, like a heart.
	var t=fmod(s.t,1.)
	var beat=exp(-pow((t-.12)*11.,2.))+.65*exp(-pow((t-.36)*11.,2.))
	for i in 2:
		var alive=a.organs[i]>0.
		var n=z.sockets[i]
		n.visible=alive
		n.get_meta("wound").visible=not alive
		s.open[i]=move_toward(s.open[i],want[i],dt*(7. if want[i]>s.open[i] else 4.5))
		if alive:n.set_instance_shader_parameter("point",Vector4(smoothstep(0.,1.,s.open[i]),beat*s.open[i],0.,0.))
	s.drip-=dt
	if s.drip>0. or g.reduced:return
	s.drip=.3
	for i in 2:
		if a.organs[i]>0.:continue
		var from=z.sockets[i].global_position
		if hard(z.get_meta("boss")) or not g.blood:g.particle(from,Vector3(randf_range(-.2,.2),1.1,randf_range(-.2,.2)),.09,"3a3836",.8,false)
		else:g.particle(from,Vector3(randf_range(-.5,.5),.7,randf_range(-.5,.5)),.06,"6d1417",.7,true)

# Nobody plays here (collection): open and shut by turns.
static func idle(z):
	if z.has_meta("points") or z.sockets.size()<2 or not z.sockets[0].has_meta("wound"):return
	var t=Time.get_ticks_msec()*.001
	var open=smoothstep(-.2,.2,sin(t*1.3))
	var beat=exp(-pow((fmod(t*1.25,1.)-.12)*11.,2.))
	for n in z.sockets:n.set_instance_shader_parameter("point",Vector4(open,beat*open,0.,0.))

static func hard(id):return KIND[id][0] in ["tank","reactor","lantern","geode","ice","magma"]

static func burst(g,z,i):
	var n=z.sockets[i]
	var id=z.get_meta("boss")
	var at=n.global_position
	var out=n.global_basis.y.normalized()
	n.get_meta("wound").visible=true
	for j in (9 if g.reduced else 20):
		var way=(out*1.4+Vector3(randf_range(-1,1),randf_range(-.2,1.),randf_range(-1,1))).normalized()
		g.particle(at,way*randf_range(2.6,7.),randf_range(.07,.17),[HOT,WHITE,KIND[id][1]][j%3],randf_range(.4,.9),true)
	if g.blood and not hard(id):g.stain(g.flat(z)+Vector2(out.x,out.z)*.9,.8,"4d1512",14.)
	for j in 3:g.beam(at,at+(out+Vector3(randf_range(-.6,.6),randf_range(0,.7),randf_range(-.6,.6)))*1.3,.05,WHITE,.12)

# ---- drawing -----------------------------------------------------------------
# +Y points out of the body. About .35 in radius.

class Part:
	var fixed=Geo.new()
	var core=Geo.new()
	var lids=[]
	var heart=Vector3(0,.12,0)
	var small=.5
	# A lid turns by angle around an axis through hinge and may slide as well.
	func lid(hinge,axis,angle,slide=Vector3.ZERO):
		var g=Geo.new()
		lids.append([g,hinge,Basis(axis.normalized(),angle),slide])
		return g

static func bake(id):
	var b=Part.new()
	var lazy=Geo.lazy
	Geo.lazy=false
	var row=KIND[id]
	match row[0]:
		"heart":cage(b,row)
		"sac":bag(b,row)
		"reactor":reactor(b,row,id)
		"brain":brain(b,row)
		"tank":tank(b,row)
		"eyes":eyes(b,row)
		"nest":nest(b,row)
		"ice":ice(b,row)
		"magma","geode":rock(b,row)
		"maw":maw(b,row)
		"lantern":lantern(b,row)
	var v=PackedVector3Array()
	var n=PackedVector3Array()
	var c=PackedColorArray()
	var move=PackedFloat32Array()
	v.append_array(b.fixed.vertices)
	n.append_array(b.fixed.normals)
	c.append_array(b.fixed.colors)
	move.resize(v.size()*4)
	for p in b.core.vertices:
		var shut=b.heart+(p-b.heart)*b.small
		v.append(shut)
		move.append_array([p.x-shut.x,p.y-shut.y,p.z-shut.z,1.])
	n.append_array(b.core.normals)
	c.append_array(b.core.colors)
	for l in b.lids:
		for p in l[0].vertices:
			var to=l[1]+l[2]*(p-l[1])+l[3]-p
			v.append(p)
			move.append_array([to.x,to.y,to.z,0.])
		n.append_array(l[0].normals)
		c.append_array(l[0].colors)
	Geo.lazy=lazy
	return mesh(v,n,c,move,id)

static func mesh(v,n,c,move,id):
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=v
	data[Mesh.ARRAY_NORMAL]=n
	data[Mesh.ARRAY_COLOR]=c
	data[Mesh.ARRAY_CUSTOM0]=move
	var out=ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data,[],{},Mesh.ARRAY_CUSTOM_RGBA_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	out.surface_set_material(0,paint(id))
	# Room for the open lids, or they would vanish at the edge of the screen.
	out.custom_aabb=AABB(Vector3(-.8,-.5,-.8),Vector3(1.6,1.5,1.6))
	return out

static func spot(a,r,y=0.):return Vector3(sin(a)*r,y,cos(a)*r)

# Lumpy torn edge around a dark pit.
static func rim(g,col,r=.3,n=8,y=.0,inner=PIT):
	for j in n:
		var a=j*TAU/n+.2*sin(j*3.)
		g.solid(spot(a,r,y+.02*sin(j*2.3)),Vector3(.2,.17+.03*(j%3),.17),G.tone(col,j,.06),.6,Vector3(.35*cos(a),a,-.35*sin(a)),6)
	g.solid(Vector3(0,y-.02,0),Vector3(r*1.7,.1,r*1.7),inner,.8,Vector3.ZERO,9)

static func frame(g,col,trim,r=.31):
	g.solid(Vector3(0,-.03,0),Vector3(r*2.1,.16,r*2.1),col,.94,Vector3.ZERO,8)
	g.solid(Vector3(0,.06,0),Vector3(r*1.72,.05,r*1.72),"101214",.96,Vector3.ZERO,8)
	for j in 6:g.solid(spot(j*TAU/6.+.5,r*.92,.055),Vector3.ONE*.06,trim,.8,Vector3.ZERO,6)

static func cage(b,row):
	rim(b.fixed,MEAT if row[2]!=IRON else row[1])
	var c=b.core
	b.heart=Vector3(0,.1,0)
	c.solid(Vector3(-.02,.16,.02),Vector3(.36,.32,.4),HOT,.62,Vector3(.2,0,-.2),8)
	c.solid(Vector3(.1,.22,-.08),Vector3(.24,.24,.24),"ff7f2a",.6,Vector3(-.3,0,.3),7)
	c.solid(Vector3(-.09,.25,-.05),Vector3(.2,.2,.22),WHITE,.6,Vector3(-.2,0,.1),7)
	for j in 3:c.rod(Vector3(-.09+.09*j,.26,-.06),Vector3(-.16+.15*j,.42,-.14),.05,"7a1f22",.8,6)
	for j in 4:c.rod(Vector3(.15-.09*j,.3-.02*j,.0),Vector3(.12-.1*j,.1,.2),.018,"7a1f22",.7,4)
	# Ribs meet over it. The hard bodies wear prison bars instead.
	for s in [-1,1]:
		var g=b.lid(Vector3(.3*s,.02,0),Vector3.FORWARD,1.5*s)
		for j in 4:
			var z=-.23+.155*j
			var col=G.tone(row[2],j,.06)
			var w=1.-.25*absf(j-1.5)*.6
			g.rod(Vector3(.32*s,.0,z*.9),Vector3(.27*s*w,.27,z),.05,col,.9,6)
			g.rod(Vector3(.27*s*w,.27,z),Vector3(.03*s,.4*w,z),.045,col,.5 if row[2]==BONE else 1.,6)
		if row[2]!=BONE:g.rod(Vector3(.17*s,.35,-.27),Vector3(.17*s,.35,.27),.04,row[2],1.,6)

static func bag(b,row):
	rim(b.fixed,row[2],.29,9)
	var c=b.core
	b.small=.42
	b.heart=Vector3(0,.02,0)
	c.loft([[.0,.36,.36,0],[.12,.58,.56,0],[.28,.62,.6,0],[.43,.46,.44,0],[.52,.2,.2,0]],HOT,9)
	c.solid(Vector3(.05,.42,.06),Vector3(.3,.2,.28),WHITE,.5,Vector3(.2,0,-.1),7)
	for j in 5:
		var a=j*TAU/5.
		c.rod(spot(a,.2,.02),spot(a+.25,.32,.24),.026,Color(row[1]).darkened(.35),.9,4)
		c.rod(spot(a+.25,.32,.24),spot(a+.1,.2,.46),.024,Color(row[1]).darkened(.35),.5,4)
	for j in 5:
		var a=j*TAU/5.+.3
		var way=spot(a,1.)
		var g=b.lid(way*.28,way.cross(Vector3.UP),-1.75)
		petal(g,a,.3,.34,row[1],j)

static func petal(g,a,r,h,col,j):
	var way=spot(a,1.)
	g.solid(way*r*.82+Vector3(0,h*.34,0),Vector3(.32,h*.8,.07),G.tone(col,j,.07),.78,Vector3(-.5,a,0),5)
	g.solid(way*r*.36+Vector3(0,h*.84,0),Vector3(.24,h*.62,.06),G.tone(col,j+1,.07),.12,Vector3(-1.15,a,0),5)
	g.rod(way*r*.98+Vector3(0,.04,0),way*r*.3+Vector3(0,h*.92,0),.026,Color(col).darkened(.4),.6,4)

static func reactor(b,row,id):
	var f=b.fixed
	frame(f,row[1],row[2])
	if id==43:
		# The lift fan it hangs in.
		for j in 14:
			var a=j*TAU/14.
			f.solid(spot(a,.44),Vector3(.21,.19,.06),row[2] if j%7==0 else row[1],.95,Vector3(0,a,0),4)
		for j in 6:f.box(spot(j*TAU/6.,.34,-.02),Vector3(.09,.02,.2),"4a5054",Vector3(0,j*TAU/6.,.45))
	else:
		for s in [-1,1]:
			for j in 3:f.box(Vector3(.36*s,.02+.0*j,-.18+.18*j),Vector3(.1,.24,.06),row[2])
			f.rod(Vector3(.1*s,.0,-.34),Vector3(.2*s,-.24,-.4),.05,DARK,1.,6)
	var c=b.core
	b.small=.66
	b.heart=Vector3(0,.06,0)
	c.rod(Vector3(0,.04,0),Vector3(0,.46,0),.17,HOT,.92,8)
	c.rod(Vector3(0,.42,0),Vector3(0,.52,0),.13,WHITE,.5,8)
	for j in 6:
		var a=j*1.9
		c.box(spot(a,.165,.1+.055*j),Vector3(.15,.028,.03),"2a1a10",Vector3(0,a,.7*sin(j*2.)))
	for j in 4:c.solid(spot(j*TAU/4.+.4,.2,.12),Vector3(.09,.2,.06),WHITE,.2,Vector3(.3,j*TAU/4.+.4,0),4)
	# Two steel shells with a painted edge.
	for s in [-1,1]:
		var g=b.lid(Vector3(.29*s,.03,0),Vector3.FORWARD,1.65*s,Vector3(.03*s,0,0))
		g.box(Vector3(.265*s,.24,0),Vector3(.06,.4,.46),row[1],Vector3(0,0,.1*s))
		g.box(Vector3(.13*s,.46,0),Vector3(.27,.06,.46),G.tone(row[1],3),Vector3(0,0,-.22*s))
		for e in [-1,1]:g.box(Vector3(.17*s,.24,.23*e),Vector3(.2,.38,.05),G.tone(row[1],2))
		g.box(Vector3(.03*s,.485,0),Vector3(.05,.05,.48),"d9a93a")
		for j in 3:g.box(Vector3(.3*s,.14+.11*j,0),Vector3(.03,.04,.3),DARK)

static func brain(b,row):
	rim(b.fixed,row[1],.3,9)
	for j in 6:b.fixed.solid(spot(j*TAU/6.,.33,.05),Vector3(.05,.13,.05),"b9bcb4",.6,Vector3(.3*cos(j),0,.3*sin(j)),4)
	var c=b.core
	b.small=.7
	for j in 13:
		var a=j*2.4
		var d=sqrt(j/13.)
		c.solid(Vector3(.23*d*cos(a),.36-.24*d*d,.25*d*sin(a)),Vector3(.2,.17,.19),[HOT,"ff8a3a",WHITE][j%3],.6,Vector3(.4*sin(a),a,0),6)
	c.box(Vector3(0,.4,0),Vector3(.035,.12,.5),"6d1f26")
	for s in [-1,1]:
		var g=b.lid(Vector3(.33*s,.04,0),Vector3.FORWARD,1.6*s)
		for j in 3:
			var z=-.2+.2*j
			g.solid(Vector3(.26*s,.21,z),Vector3(.12,.36,.23),G.tone(row[2],j,.05),.8,Vector3(0,0,.3*s),5)
			g.solid(Vector3(.12*s,.42,z*.9),Vector3(.27,.09,.22),G.tone(row[2],j+1,.05),.85,Vector3(0,0,-.35*s),5)
		for j in 5:g.box(Vector3(.01*s,.48,-.24+.12*j),Vector3(.09,.05,.04),"5a4a44",Vector3(0,.4*(j%2),0))

static func tank(b,row):
	var f=b.fixed
	f.rod(Vector3(0,.0,-.42),Vector3(0,.0,.42),.27,row[1],1.,10)
	for z in [-.42,.42]:f.rod(Vector3(0,.0,z*.94),Vector3(0,.0,z*1.14),.22,Color(row[1]).darkened(.2),.6 if z>0. else 1.6,9)
	for z in [-.34,.34]:f.rod(Vector3(0,0,z-.035),Vector3(0,0,z+.035),.295,row[2],1.,10)
	f.rod(Vector3(0,.2,-.42),Vector3(0,.42,-.42),.035,"a9a08a",1.,6)
	for j in 6:f.rod(spot(j*TAU/6.,.12,.42)-Vector3(0,0,.42),spot((j+1)*TAU/6.,.12,.42)-Vector3(0,0,.42),.022,"c23a2a",1.,4)
	f.box(Vector3(0,.23,.0),Vector3(.32,.12,.5),"120e0c")
	var c=b.core
	b.small=.55
	b.heart=Vector3(0,.12,0)
	c.solid(Vector3(0,.25,0),Vector3(.36,.3,.52),HOT,.62,Vector3.ZERO,9)
	c.solid(Vector3(.02,.4,.03),Vector3(.22,.12,.3),WHITE,.5,Vector3.ZERO,7)
	for j in 5:c.box(Vector3(.12*sin(j*2.4),.38-.03*(j%2),-.18+.09*j),Vector3(.2,.03,.03),"5a1c0e",Vector3(0,.6*sin(j*1.7),.2))
	# Louvres of plate steel.
	for s in [-1,1]:
		var g=b.lid(Vector3(.27*s,.12,0),Vector3.FORWARD,1.55*s)
		g.box(Vector3(.15*s,.34,0),Vector3(.32,.06,.56),Color(row[1]).lightened(.08),Vector3(0,0,-.42*s))
		for j in 3:g.box(Vector3(.15*s,.375,-.18+.18*j),Vector3(.3,.03,.07),row[2] if j%2 else DARK,Vector3(0,.5,-.42*s))
		g.rod(Vector3(.27*s,.22,-.28),Vector3(.27*s,.22,.28),.04,DARK,1.,6)

static func eyes(b,row):
	rim(b.fixed,row[2],.31,9)
	var c=b.core
	b.small=.72
	for v in [[0.,.22,.02,.17],[-.2,.15,.1,.11],[.19,.16,.11,.12],[-.14,.17,-.17,.12],[.15,.15,-.17,.1]]:
		var p=Vector3(v[0],v[1],v[2])
		var out=(p-Vector3(0,-.12,0)).normalized()
		c.solid(p,Vector3.ONE*v[3]*2.,HOT if v[3]<.15 else WHITE,.72,Vector3.ZERO,8)
		c.rod(p+out*v[3]*.75,p+out*v[3]*1.12,v[3]*.62,"ff6a1e",.9,8)
		c.rod(p+out*v[3]*1.1,p+out*v[3]*1.2,v[3]*.3,"140a0a",1.,6)
	for s in [-1,1]:
		var g=b.lid(Vector3(0,.05,.3*s),Vector3.RIGHT,1.35*s)
		for j in 3:
			var x=-.21+.21*j
			var k=1.-.35*absf(j-1.)
			g.solid(Vector3(x,.2*k,.25*s),Vector3(.25,.3*k,.12),G.tone(row[1],j,.06),.85,Vector3(-.35*s,0,-.2*x),6)
			g.solid(Vector3(x,.36*k,.11*s),Vector3(.24,.1,.27),G.tone(row[1],j+1,.06),.8,Vector3(.45*s,0,-.3*x),6)
		for j in 6:g.rod(Vector3(-.25+.1*j,.35-.12*absf(-.25+.1*j),.03*s),Vector3(-.3+.12*j,.47-.2*absf(-.25+.1*j),.08*s),.018,DARK,.1,4)

static func nest(b,row):
	var f=b.fixed
	for j in 10:
		var a=j*TAU/10.
		f.solid(spot(a,.32,.05+.03*(j%2)),Vector3(.2,.26,.15),G.tone(row[1],j,.08),.62,Vector3(.4*cos(a),a,-.4*sin(a)),6)
		if j%2:f.rod(spot(a,.34,.0),spot(a,.6,-.18),.06,row[2],.2,5)
	f.solid(Vector3(0,.02,0),Vector3(.54,.1,.54),PIT,.8,Vector3.ZERO,9)
	var c=b.core
	b.small=.55
	b.heart=Vector3(0,.04,0)
	for j in 7:
		var a=j*TAU/6.
		var p=spot(a,.19 if j<6 else 0.,.16 if j<6 else .28)
		c.solid(p,Vector3(.17,.3,.17),[HOT,WHITE][int(j%3==0)],.45,Vector3(.35*cos(a),0,-.35*sin(a))*float(j<6),7)
		c.solid(p+Vector3(0,.02,0)+spot(a,.05),Vector3(.07,.16,.07),"7a2f12",.5,Vector3.ZERO,5)
	for j in 3:
		var a=j*TAU/3.+.5
		var way=spot(a,1.)
		var g=b.lid(way*.33+Vector3(0,.08,0),way.cross(Vector3.UP),-1.7)
		for e in [-1,0,1]:g.solid(spot(a+.55*e,.24,.25),Vector3(.22,.3,.06),G.tone(row[2],e+1,.09),.7,Vector3(-.55,a+.55*e,0),5)
		g.solid(way*.1+Vector3(0,.41,0),Vector3(.3,.24,.06),G.tone(row[2],j+2,.09),.15,Vector3(-1.2,a,0),5)
		g.rod(way*.33+Vector3(0,.2,0),way*.46+Vector3(0,.34,0),.04,BONE,.05,5)

static func ice(b,row):
	rim(b.fixed,row[2],.32,8,0.,"16303c")
	for j in 5:G.horn(b.fixed,spot(j*TAU/5.,.32),spot(j*TAU/5.,1.,.5),Vector3.UP,.24,.07,row[1],2)
	var c=b.core
	b.small=.5
	c.solid(Vector3(0,.2,0),Vector3(.44,.4,.44),HOT,.6,Vector3(.2,0,-.2),7)
	c.solid(Vector3(.05,.38,.02),Vector3(.26,.26,.26),WHITE,.4,Vector3.ZERO,6)
	for j in 6:
		var a=j*TAU/6.
		var way=spot(a,1.)
		var g=b.lid(way*.26,way.cross(Vector3.UP),-.95,way*.1)
		g.rod(way*.24-Vector3(0,.04,0),way*.12+Vector3(0,.42+.09*(j%2),0),.12,G.tone(row[1],j,.08),.75,5)
		g.rod(way*.12+Vector3(0,.42+.09*(j%2),0),way*.04+Vector3(0,.66+.12*(j%2),0),.09,Color(row[1]).lightened(.35),.04,5)

static func rock(b,row):
	var f=b.fixed
	var own=row[0]=="geode"
	for j in 8:
		var a=j*TAU/8.
		f.solid(spot(a,.31,.0),Vector3(.24,.22+.04*(j%3),.2),G.tone(row[1],j,.08),.66,Vector3(.3*sin(j*2.),a,.25*cos(j)),6)
	f.solid(Vector3(0,.02,0),Vector3(.5,.1,.5),PIT,.8,Vector3.ZERO,8)
	var c=b.core
	b.small=.55
	if own:
		b.heart=Vector3.ZERO
		G.crystals(c,Vector3(0,.0,0),Vector3.UP,7,.56,.12,"ffbe3e",0.)
	else:
		for j in 6:c.solid(spot(j*2.4,.17*sqrt(j/6.)*1.2,.2-.05*(j%3)),Vector3(.26,.28,.26),[HOT,"ff6a1a",WHITE][j%3],.6,Vector3(j,0,.4),6)
	for j in 4:
		var a=j*TAU/4.+.4
		var way=spot(a,1.)
		var g=b.lid(way*.32,way.cross(Vector3.UP),-1.15,way*.08)
		g.solid(way*.2+Vector3(0,.24,0),Vector3(.42,.36,.17),G.tone(row[1],j,.08),.55,Vector3(-.75,a+.1*j,.1),5)
		g.solid(way*.08+Vector3(0,.4,0),Vector3(.26,.16,.24),G.tone(row[1],j+1,.08),.6,Vector3(-.4,a,.2),5)
		if not own:g.box(way*.29+Vector3(0,.24,0),Vector3(.2,.03,.03),"b8431c",Vector3(-.7,a,.5))

static func maw(b,row):
	rim(b.fixed,row[1],.3,9,0.,"3a0c12")
	var c=b.core
	b.small=.5
	b.heart=Vector3.ZERO
	c.solid(Vector3(0,.14,0),Vector3(.34,.26,.42),"ff7f2a",.7,Vector3.ZERO,8)
	c.solid(Vector3(0,.29,.02),Vector3(.24,.16,.32),WHITE,.55,Vector3.ZERO,7)
	c.rod(Vector3(0,.3,.05),Vector3(.06,.52,.12),.07,HOT,.4,6)
	for s in [-1,1]:
		var g=b.lid(Vector3(0,.0,.3*s),Vector3.RIGHT,1.25*s)
		for j in 5:
			var a=(j-2)*.5
			var p=Vector3(sin(a)*.3,.12,cos(a)*.27*s)
			g.solid(p,Vector3(.19,.26,.14),G.tone(row[1],j,.07),.75,Vector3(-.3*s,a*s,0),6)
			g.solid(p*Vector3(.8,1,.72)+Vector3(0,.14,0),Vector3(.17,.13,.15),"c0505a",.75,Vector3(-.5*s,a*s,0),6)
			g.rod(p*Vector3(.75,1,.62)+Vector3(0,.18,0),Vector3(p.x*.7,.42,-.05*s),.04,row[2],.05,5)

static func lantern(b,row):
	var f=b.fixed
	f.rod(Vector3(0,-.34,0),Vector3(0,-.2,0),.05,"4c3a2c",1.,6)
	f.solid(Vector3(0,-.17,0),Vector3(.44,.08,.44),row[1],1.,Vector3.ZERO,8)
	f.solid(Vector3(0,.3,0),Vector3(.5,.2,.5),row[2],.25,Vector3.ZERO,8)
	f.rod(Vector3(0,.38,0),Vector3(0,.5,0),.03,row[1])
	for j in 4:f.rod(spot(j*PI*.5+PI*.25,.2,-.15),spot(j*PI*.5+PI*.25,.2,.22),.026,row[1],1.,5)
	var c=b.core
	b.small=.35
	b.heart=Vector3(0,-.1,0)
	c.solid(Vector3(0,.03,0),Vector3(.3,.34,.3),HOT,.7,Vector3.ZERO,8)
	c.solid(Vector3(0,.0,0),Vector3(.32,.14,.32),WHITE,.9,Vector3.ZERO,8)
	for j in 4:
		var way=spot(j*PI*.5,1.)
		var g=b.lid(way*.19-Vector3(0,.14,0),way.cross(Vector3.UP),-1.9)
		g.box(way*.2+Vector3(0,.04,0),Vector3(.29,.36,.03),G.tone(row[1],j+1,.05),Vector3(0,j*PI*.5,0))
		g.box(way*.22+Vector3(0,.04,0),Vector3(.05,.3,.02),row[2],Vector3(0,j*PI*.5,0))

# What is left: torn, hollow and without any light of its own.
static func hollow(id):
	var g=Geo.new()
	var lazy=Geo.lazy
	Geo.lazy=false
	var row=KIND[id]
	if hard(id):
		var col=row[1]
		g.solid(Vector3(0,.0,0),Vector3(.6,.1,.6),"0c0b0b",.8,Vector3.ZERO,9)
		for j in 9:
			var a=j*TAU/9.+.2*sin(j*5.)
			var h=.2+.16*absf(sin(j*2.7))
			g.solid(spot(a,.31,.05),Vector3(.2,h,.06),Color(col).darkened(.45),.2+.3*(j%2),Vector3(.75,a,.3*sin(j*3.)),4)
			g.solid(spot(a,.24,.02),Vector3(.17,.12,.05),"16110f",.5,Vector3(.4,a,0),4)
		for j in 4:G.rope(g,[spot(j*1.7,.1),spot(j*1.7,.26,.24),spot(j*1.7+.4,.42,-.02),spot(j*1.7+.5,.46,-.26)],.03,["8f2f22",DARK,"9a7a2c"][j%3],.7,4)
	else:
		g.solid(Vector3(0,.0,0),Vector3(.58,.1,.58),"12060a",.8,Vector3.ZERO,9)
		for j in 9:
			var a=j*TAU/9.
			var way=spot(a,1.)
			g.solid(way*.29+Vector3(0,.03,0),Vector3(.21,.2,.13),G.tone("8a1a1e",j,.08),.5,Vector3(.6,a,.2*sin(j*3.)),5)
			if j%2:g.solid(way*.42+Vector3(0,.0,0),Vector3(.15,.3,.05),Color(row[1]).darkened(.2),.12,Vector3(1.7,a,.3*sin(j)),5)
			if j%3==0:g.rod(way*.25,way*.16+Vector3(0,.25,0),.036,BONE,.2,5)
		for j in 5:G.rope(g,[spot(j*1.3,.18,.02),spot(j*1.3+.2,.38,.04),spot(j*1.3+.2,.44,-.3-.06*(j%3))],.035,"a02226",.3,5)
	Geo.lazy=lazy
	var move=PackedFloat32Array()
	move.resize(g.vertices.size()*4)
	return mesh(g.vertices,g.normals,g.colors,move,id)
