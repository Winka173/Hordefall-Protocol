extends RefCounted
# Attacks with a direction or a life of their own: the screech that staggers a
# whole wedge, the bone that goes through everyone in a line, and gas that
# keeps growing. Killing the attacker before the blow stops the first two.
const Geo=preload("res://old/geometry.gd")
const Mark=preload("res://old/telegraph.gd")
enum { SCREECH, BONE, GAS }
const REACH=6.4
const HALF=.46
const SHOT=9.6
const WIND=[1.12,1.18]
const TINT=["ff4e2b","f0dcb0"]
const CLOUDS=3
const LIFE=6.6
const SPREAD=3.4
const WIDE=2.75
static var puff
static var bone_mesh
var list=[]
var clouds=[]

func clear():
	for a in list:
		for n in [a.mark,a.model]:
			if is_instance_valid(n):n.queue_free()
	for c in clouds:
		for n in [c.mark,c.model]:
			if is_instance_valid(n):n.queue_free()
	list=[]
	clouds=[]

# The ragged end of the wedge the scream fills. Walls throw a safe shadow, low
# ones do not: a scream passes over them like a round, see main.gd stopped().
static func wedge(g,p,dir,r):
	var reach=Mark.outline(p,r)
	var walls=g.arena.walls.filter(func(w):return w.size()!=4 and w[0].distance_to(p)<r+w[2].length() and not (w[2].length()>2.1 and w[0].length()>g.world_limit+.1))
	for i in Mark.RAYS:
		var way=Vector2.from_angle(TAU*i/Mark.RAYS)
		if absf(angle_difference(way.angle(),dir.angle()))>HALF:reach[i]=.24
		else:reach[i]=minf(maxf(reach[i],r*.86),Mark.ray(walls,p,way,r)+.1)
	return reach

func launch(g,z,kind,p,target,power=0,scale=1.,saved={}):
	if list.size()>=4:return false
	var dir=p.direction_to(target) if p.distance_to(target)>.05 else Vector2.RIGHT
	var reach=(REACH if kind==SCREECH else SHOT)*scale
	var to=p+dir*reach
	if kind==BONE:to=p+dir*maxf(1.2,g.shot_limit(p,dir,reach)-.1)
	var a={"kind":kind,"time":WIND[kind],"duration":WIND[kind],"from":p,"to":to,"power":power,"by":g.attack_id(z),"owner":z,"hit":[],"mark":null,"model":null,"table":null}
	for key in saved:a[key]=saved[key]
	reach=p.distance_to(a.to)
	if not saved and g.op.threat.alpha.rivals(g) and not g.op.threat.alpha.escape(g,g.op.threat.alpha.zones(g)+[zone(a)]):return false
	if kind==SCREECH:
		a.table=wedge(g,p,dir,reach)
		a.mark=Mark.lay(g,g.level,Mark.LEAVE,p,reach,TINT[0],a,0)
		a.mark.shade(a.table)
		a.mark.split(p,reach)
	else:a.mark=Mark.lay(g,g.level,Mark.LANE,to,.55,TINT[1],a,0,0,p)
	list.append(a)
	# It stands still for the blow, so stepping aside is enough.
	z.set_meta("brace",g.run_time+a.time)
	z.rotation.y=atan2(dir.x,dir.y)
	if not saved:g.sound.warning("howl" if kind==SCREECH else "alarm",p-g.flat(g.player),-12.,1.5 if kind==SCREECH else 1.)
	return true

static func zone(a):
	if a.kind==BONE:return [maxf(0.,a.time-.35*a.duration),a.time,a.to,Mark.BODY,a.from]
	return [a.time,a.time+.06,a.to,a.from.distance_to(a.to)*sin(HALF),a.from]

func zones():
	var out=list.map(func(a):return zone(a))
	for c in clouds:out.append([0.,LIFE-c.age,c.p,size(c)+.35,null])
	return out

static func size(c):return lerpf(.8,WIDE*c.scale,smoothstep(0.,SPREAD,c.age))

func gas(g,p,by,scale=1.,age=0.):
	if clouds.size()>=CLOUDS or clouds.any(func(o):return o.p.distance_to(p)<1.2):return
	var c={"p":p,"by":by,"age":age,"scale":scale,"tick":.5,"time":2.,"mark":null,"model":MeshInstance3D.new(),"step":-1}
	if puff==null:
		var m=Geo.new()
		for i in 9:
			var at=Vector2.from_angle(i*2.4)*(.2+.075*i)
			m.solid(Vector3(at.x,.21+.1*(i%4),at.y),Vector3(.74,.5,.68)*(1.-.028*i),["a6bd45","8ba23a","bccb63"][i%3],.52,Vector3(.2*sin(i*1.9),i*.7,0),7)
		puff=m.mesh()
		var paint=StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo=true
		paint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		paint.albedo_color=Color(1,1,1,.42)
		paint.roughness=1.
		paint.render_priority=40 # over its own mark
		puff.surface_set_material(0,paint)
	c.model.mesh=puff
	c.model.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.level.add_child(c.model)
	c.mark=Mark.lay(g,g.level,Mark.STAY,p,WIDE*scale,"c2e954",c,3)
	c.mark.put("live",1.)
	clouds.append(c)
	grow(g,c)

func grow(g,c):
	var r=size(c)
	var fade=smoothstep(LIFE,LIFE-1.1,c.age)
	c.model.position=g.surface(c.p,.05)
	c.model.scale=Vector3(r,(.75+.4*r)*maxf(.05,fade),r)
	c.model.rotation.y=c.age*.23
	# The drawn spill follows in steps. Its edge is the edge of the harm.
	var step=int(r*7.)
	if step==c.step:return
	c.step=step
	var full=Mark.outline(c.p,WIDE*c.scale,3,true)
	for i in full.size():full[i]*=r/(WIDE*c.scale)
	c.mark.shade(full)

func tick(g,dt):
	for a in list.duplicate():
		var z=a.owner
		if not is_instance_valid(z) or z.health<=0 or z.frozen>.4:
			drop(a)
			continue
		a.time=maxf(0.,a.time-dt)
		if a.kind==BONE:fly(g,a)
		elif a.time<=0.:scream(g,a)
		if a.time<=0.:drop(a)
	for c in clouds.duplicate():
		c.age+=dt
		c.tick-=dt
		c.time=1.6+LIFE-c.age
		grow(g,c)
		if c.age>=LIFE:
			drop(c)
			continue
		if c.tick>0.:continue
		c.tick=.35
		var r=size(c)
		if ignited(g,c,r):continue
		if g.gear!=4 and Mark.inside(c.p,c.mark.table,g.flat(g.player)):g.injure(6,"ACID",c.p,c.by,"gas")
		g.op.team.strike(g,c.p,r,6,"gas",c.by,c.mark.table)

func drop(a):
	for n in [a.mark,a.model]:
		if is_instance_valid(n):n.queue_free()
	list.erase(a)
	clouds.erase(a)

# Gas burns off in one flash, which is the way to clear it from a distance.
func ignited(g,c,r):
	var lit=g.fx_field.fires.any(func(f):return f[0].distance_to(c.p)<r)
	if not lit:lit=g.enemies.any(func(z):return z.burning>0. and g.flat(z).distance_to(c.p)<r)
	if not lit:return false
	drop(c)
	g.burst(c.p,.5,true)
	g.sound.play("boom")
	g.blast(c.p,r,58,null,"REACTION")
	if g.flat(g.player).distance_to(c.p)<r*.8:g.injure(11,"BLAST",c.p,c.by,"gas")
	g.op.team.strike(g,c.p,r*.8,11,"BLAST",c.by)
	return true

func scream(g,a):
	var at=g.flat(g.player)
	var dir=a.from.direction_to(a.to)
	for i in 5:
		var way=dir.rotated((i-2)*.19)
		var end=a.from+way*g.shot_limit(a.from,way,a.from.distance_to(a.to)*.9)
		g.beam(g.surface(a.from,1.5),g.surface(end,.9),.035,"ffd9b0",.16)
		g.pyro.emit(g.Pyro.DUST,g.surface(a.from+way*1.2,.2),g.world(way*4.6,.3),1.1,.6,.04,.5)
	g.sound.warning("howl",a.from-at,-4.,1.7)
	g.op.team.strike(g,a.from,a.from.distance_to(a.to),a.power,"screech",a.by,a.table)
	if not Mark.inside(a.from,a.table,at) or g.dash_time>0.:return
	g.injure(a.power,"INFECTED",a.from,a.by,"screech")
	# Staggered: half a step back, a broken aim and a clumsy reload.
	g.player.position=g.surface(g.resolve(at+a.from.direction_to(at)*.8,.34))
	g.op.s.slow=maxf(g.op.s.slow,.9)
	g.shot_time=maxf(g.shot_time,.55)
	if g.reload_time>0.:g.reload_time+=.4
	g.shake=maxf(g.shake,.16)

func fly(g,a):
	var t=1.-a.time/a.duration
	if t<.65:return
	var span=a.from.distance_to(a.to)
	var last=a.get("ratio",0.)
	var now=smoothstep(.65,1.,t)
	a.ratio=now
	if a.model==null:
		if bone_mesh==null:
			var m=Geo.new()
			m.rod(Vector3(0,0,-.55),Vector3(0,0,.35),.075,"e6d9b4",.8,7)
			m.rod(Vector3(0,0,.35),Vector3(0,0,.86),.06,"fff4d2",.05,7)
			for s in [-1,1]:m.solid(Vector3(.08*s,0,-.58),Vector3(.17,.16,.2),"c9b88c",.8)
			bone_mesh=m.mesh()
		a.model=MeshInstance3D.new()
		a.model.mesh=bone_mesh
		a.model.scale=Vector3.ONE*1.35
		g.level.add_child(a.model)
		g.sound.warning("spit",a.from-g.flat(g.player),-7.,.7)
	var dir=a.from.direction_to(a.to)
	a.model.position=g.surface(a.from+dir*span*now,1.05)
	a.model.rotation.y=atan2(dir.x,dir.y)
	g.particle(a.model.position,Vector3.ZERO,.08,"e6d9b4",.25,false)
	var from=span*(last-1.)
	var to=span*(now-1.)
	if not -1 in a.hit and Mark.in_strip(a.from,a.to,g.flat(g.player),from,to):
		a.hit.append(-1)
		g.injure(a.power,"INFECTED",a.from,a.by,"bone")
	g.op.team.lane(g,a.from,a.to,from,to,a.power,"bone",a.by,a.hit)

func pack(g):
	var out=[]
	for a in list:
		var i=g.enemies.find(a.owner)
		if i>=0:out.append([i,a.kind,a.from,a.to,a.time,a.duration,a.power,a.by,a.get("ratio",0.),-1 in a.hit])
	return {"list":out,"clouds":clouds.map(func(c):return [c.p,c.by,c.scale,c.age])}

func restore(g,data):
	clear()
	for r in data.get("list",[]):
		if r[0]>=g.enemies.size():continue
		launch(g,g.enemies[r[0]],r[1],r[2],r[3],r[6],1.,{"to":r[3],"time":r[4],"duration":r[5],"by":r[7],"ratio":r[8],"hit":[-1] if r[9] else []})
	for r in data.get("clouds",[]):gas(g,r[0],r[1],r[2],r[3])
