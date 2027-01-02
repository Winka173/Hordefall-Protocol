extends RefCounted
# Trees that a blast tears out. They stand in the shared batches of the map, so
# nothing is rebuilt: art/surface.gdshader turns the vertices around one root
# over to the ground. This file decides which tree falls, which way, and whom it
# hits. A fallen tree stays where it lies and is kept in the save.
# Fire climbs a dry tree, passes to the next one, and most of them come down
# burning. What still stands afterwards is charcoal.
const Paint=preload("res://old/art/materials.gd")
const MOST=40        # as many as the shader has room for, see surface.gdshader
const FEW=16         # on the cheap setting
const FLAT=1.5       # radians, almost lying
var standing=[]      # [root, height, reach, wall or null, ground, kind]
var down=[]          # [index in standing, way, seconds, burnt, landed, still upright]
var lit=[]           # [index, seconds, seconds it lasts, next flame, way, next crack]
var torches=[]       # [foot, seconds left] of the burning ones, for the light in air.gd
var squares={}       # indices by squares of four metres
var look=0.
const BURN=[7.5,11.] # seconds from the first flame to the fall
const TORCHES=[5,2]  # burning at once, full and cheap setting
var busy=true        # the first tick clears what the last map left in the shader

# Called while the map is built. The list has the same order for the same seed.
func grow(root,height,wall=null,ground=0.,kind=-1):
	if kind<0:return
	var c=Vector2i((root/4.).floor())
	if not squares.has(c):squares[c]=[]
	squares[c].append(standing.size())
	standing.append([root,height,height*.36+.5,wall,ground,kind])

# Every tree carries a number in its colours. One that no neighbour has keeps
# the shader from taking the branches of the next tree along.
func pick(p,height,kind):
	if kind<0:return kind
	var taken={}
	for i in close(p,5.6):
		var tree=standing[i]
		if tree[0].distance_to(p)<maxf(height*.36+.5+tree[1]*.34,tree[2]+height*.34):taken[tree[5]]=true
	for k in 60:
		# 33 is what grass and shrubs carry.
		if (kind+k)%60!=33 and not taken.has((kind+k)%60):return (kind+k)%60
	return kind

func pressure(g,p,r,amount):
	if amount<50:return
	var reach=maxf(1.2,r*.72)
	for i in close(p,reach*1.5):
		if full(g):return
		var tree=standing[i]
		if tree[0].distance_to(p)>reach:
			# Too far to be torn out, near enough for the heat.
			if amount>=90 and randf()<.4:catch(g,i)
			continue
		var black=0.
		for d in down:
			if d[0]==i and d.size()>5:
				down.erase(d)
				black=.98
				break
		for l in lit:
			if l[0]==i:
				lit.erase(l)
				black=.98
				break
		if fallen(i):continue
		var way=p.direction_to(tree[0]) if tree[0].distance_to(p)>.15 else Vector2.from_angle(tree[0].x*7.)
		# The shock needs a moment to get there.
		down.append([i,way.angle(),-.04-tree[0].distance_to(p)/34.,maxf(black,clampf(1.25-tree[0].distance_to(p)/reach,.2,1.)),false])
		open(g,tree)
		busy=true
	if busy:show()

func open(g,tree):
	if not tree[3]:return
	g.arena.walls.erase(tree[3])
	g.arena.wreckage.dirty=true

func full(g):return down.size()+lit.size()>=(FEW if g.reduced else MOST)

func close(p,r):
	var out=[]
	var a=Vector2i(((p-Vector2.ONE*r)/4.).floor())
	var b=Vector2i(((p+Vector2.ONE*r)/4.).floor())
	for x in range(a.x,b.x+1):
		for y in range(a.y,b.y+1):
			for i in squares.get(Vector2i(x,y),[]):
				if standing[i][0].distance_to(p)<=r:out.append(i)
	return out

# ---- fire

func catch(g,i):
	if g.air.soaked>.4 or lit.size()>=TORCHES[int(g.reduced)] or full(g) or fallen(i) or lit.any(func(l):return l[0]==i):return false
	var tree=standing[i]
	# With the wind, a little to either side.
	var way=Vector2(g.air.wind.x,g.air.wind.z).angle()+randf_range(-1.1,1.1)
	lit.append([i,0.,randf_range(BURN[0],BURN[1]),0.,way,.5])
	g.sound.warning("el_hit_fire",tree[0]-g.flat(g.player),-8.,.8)
	busy=true
	return true

# A burning shot that ends in a trunk or a crown.
func scorch(g,p):
	for i in close(p,1.1):
		if randf()<.3:catch(g,i)

func spread(g):
	if g.air.soaked>.4:return
	for list in [g.fx_field.fires,g.fx_field.burning_debris]:
		for f in list:
			if f[1]<.5:continue
			for i in close(f[0],1.3):
				if randf()<.3:catch(g,i)
	for l in lit.duplicate():
		if l[1]<2.5 or randf()>.12:continue
		for i in close(standing[l[0]][0],2.6):
			if i!=l[0] and randf()<.5 and catch(g,i):break

func blaze(g,dt):
	torches.clear()
	for l in lit.duplicate():
		var tree=standing[l[0]]
		l[1]+=dt*(1.+3.*g.air.soaked)
		var tall=minf(tree[1],7.)
		var seen=tree[0].distance_squared_to(g.flat(g.player))<520.
		l[3]-=dt
		if seen and l[3]<=0.:
			l[3]=.2 if g.reduced else .1
			# From the foot to the top in two seconds, thinner towards the end.
			var climb=smoothstep(0.,2.,l[1])
			var u=randf()*climb
			var out=Vector2.from_angle(randf()*TAU)*tree[2]*.42*sqrt(randf())*(1.-.55*u)
			g.pyro.flame(g.surface(tree[0]+out,tree[4]+.25+tall*.85*u),(.62+.09*tall)*lerpf(.65,1.,climb)*lerpf(1.,.6,smoothstep(l[2]*.7,l[2],l[1])))
			if randf()<.2:g.pyro.smoke(g.surface(tree[0],tree[4]+tall),.9+.08*tall)
			if randf()<.35:g.particle(g.surface(tree[0]+out,tree[4]+tall*.6),g.world(Vector2(-.9,.2)+Vector2.from_angle(randf()*TAU)*.8,randf_range(1.6,3.4)),randf_range(.03,.06),"ffb347",1.6,false)
		l[5]-=dt
		if seen and l[5]<=0.:
			l[5]=randf_range(.5,1.3)
			g.sound.warning("far_branch",tree[0]-g.flat(g.player),-17.,randf_range(1.5,2.1))
		if l[1]<l[2]:
			torches.append([tree[0],minf(l[2]-l[1],l[1])*2.])
			continue
		lit.erase(l)
		if tree[1]>2.2 and randf()<.65:
			down.append([l[0],l[4],0.,.98,false])
			open(g,tree)
		else:down.append([l[0],l[4],9.,.98,true,true])

func fallen(i):return down.any(func(d):return d[0]==i)

# Slow to start, fast at the end, then it bounces once in its own branches.
static func turn(t,height):
	var whole=.62+.07*height
	if t<=0.:return 0.
	if t<whole:return FLAT*pow(t/whole,2.6)
	var u=(t-whole)/.42
	return FLAT if u>=1. else FLAT-.17*sin(u*PI)*(1.-u*.4)

func tick(g,dt):
	look-=dt
	if look<=0. and dt>0.:
		look=.3
		spread(g)
	if not busy:return
	busy=not lit.is_empty()
	blaze(g,dt)
	for d in down:
		if d[2]>3.:continue
		busy=true
		var tree=standing[d[0]]
		var before=d[2]
		d[2]+=dt
		if before<=0. and d[2]>0.:
			g.sound.warning("far_branch",tree[0]-g.flat(g.player),-7.,randf_range(.8,1.1))
			for k in 5:g.particle(g.surface(tree[0],.15),g.world(Vector2.from_angle(d[1]+PI+randf_range(-.9,.9))*randf_range(.6,2.6),randf_range(1.4,3.6)),randf_range(.05,.11),"5a4531",.9,true)
		if not d[4] and d[2]>=.62+.07*tree[1]:
			d[4]=true
			crash(g,tree,Vector2.from_angle(d[1]),d[3])
	show()

func crash(g,tree,way,burnt):
	var tip=tree[0]+way*tree[1]*.86
	g.sound.warning("fall_wood",tree[0].lerp(tip,.6)-g.flat(g.player),-2.,.62)
	g.sound.warning("debris",tip-g.flat(g.player),-9.,.8)
	for k in 5:
		var q=tree[0].lerp(tip,.25+.19*k)
		g.pyro.emit(g.Pyro.DUST,g.surface(q,.25),Vector3(way.y*(k%2*2-1)*.8,.5,-way.x*(k%2*2-1)*.8),.8+.1*tree[1],.9,.04,.5)
		for j in 3:g.particle(g.surface(q,.4),g.world(Vector2.from_angle(randf()*TAU)*randf_range(.5,2.4),randf_range(.8,3.)),randf_range(.04,.09),["4a5530","6b6a35","3a2f22"][j],1.1,true)
	if burnt>.7:
		for k in 2:
			var q=tree[0].lerp(tip,.4+.3*k)
			g.pyro.smoke(g.surface(q,.6),.6)
			if burnt>.97 and g.air.soaked<.4:g.fx_field.kindle(g,q,.6,3.2)
	if g.shake_setting>0 and g.flat(g.player).distance_to(tip)<12.:g.camera.size=minf(g.camera.size+.25,g.framing()+1.)
	# Whoever stands under it. Never the hero or the squad: they cannot see it coming.
	for z in g.enemies.duplicate():
		if z.health<=0:continue
		var p=g.flat(z)
		var on=Geometry2D.get_closest_point_to_segment(p,tree[0],tip)
		if on.distance_to(p)<.75+.05*tree[1]:g.damage(z,45+14*tree[1],way,false,false,"TREE")

# Tell the shader. Only trees near the middle of the action matter to a vertex,
# so one circle around all of them lets most of the map skip the list.
func show():
	var mat=Paint.surface(Paint.OUTDOOR)
	if not mat is ShaderMaterial:return
	var a=PackedVector4Array()
	var b=PackedVector4Array()
	a.resize(MOST)
	b.resize(MOST)
	var box=Rect2()
	var rows=[]
	for d in down:
		# Embers go out while it lies there.
		var hot=1.-smoothstep(1.,3.,d[2]) if d[3]>=.98 else 0.
		rows.append([standing[d[0]],d[1],0. if d.size()>5 else turn(d[2],standing[d[0]][1]),.98 if d[3]>=.98 else .98*d[3]*smoothstep(0.,.8,d[2]),hot])
	for l in lit:rows.append([standing[l[0]],l[4],0.,.98*smoothstep(.5,l[2],l[1]),smoothstep(.5,3.,l[1])])
	for i in rows.size():
		var r=rows[i]
		var tree=r[0]
		a[i]=Vector4(tree[0].x,tree[0].y,r[1],r[2]+4.*floorf(r[4]*10.))
		b[i]=Vector4(tree[2],tree[1],tree[5]+r[3],tree[4])
		var own=Rect2(tree[0]-Vector2.ONE*tree[2],Vector2.ONE*tree[2]*2.)
		box=own if i==0 else box.merge(own)
	mat.set_shader_parameter("felled",a)
	mat.set_shader_parameter("felled_more",b)
	mat.set_shader_parameter("felled_count",rows.size())
	mat.set_shader_parameter("felled_box",Vector4(box.position.x,box.position.y,box.end.x,box.end.y))

# A tree on fire is charcoal when the game comes back.
func export_state():
	return down.map(func(d):return [standing[d[0]][0],d[1],d[3],d.size()>5])+lit.map(func(l):return [standing[l[0]][0],l[4],.98,true])

func restore(g,rows):
	for row in rows:
		for i in standing.size():
			if standing[i][0].distance_squared_to(row[0])<.01 and not fallen(i) and down.size()<MOST:
				down.append([i,row[1],9.,row[2],true])
				if row.size()>3 and row[3]:down[-1].append(true)
				else:open(g,standing[i])
				break
	show()
