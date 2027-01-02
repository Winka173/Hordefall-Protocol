extends RefCounted
const Road=preload("res://old/district.gd")
const Geo=preload("res://old/geometry.gd")
const HALF_WIDTH=1.79
const BEND=5.
var side=0
var area
var edge=0.
var lane=0.
var nodes=[]
var route=[]
var s={}
var ring
var light
var pickup
var active=false

func road_distance(p):
	var q=Vector2(absf(p.x)-edge+BEND,side*p.y-lane+BEND)
	return absf(q.max(Vector2.ZERO).length()+minf(maxf(q.x,q.y),0.)-BEND)

func plan(arena,mat):
	var rng=RandomNumberGenerator.new()
	rng.seed=arena.layout_seed*419+2317
	if arena.area:
		area=arena.area
		side=1
		nodes=area.posts.duplicate()
		if rng.randi_range(0,1):nodes.reverse()
		radios(arena.stock,rng)
		return
	side=-1 if rng.randi_range(0,1) else 1
	edge=arena.half_length+4.4
	lane=rng.randf_range(23.7,24.56)
	mat.set_shader_parameter("bypass",Vector3(edge,lane,side))
	var direction=1 if rng.randi_range(0,1) else -1
	var x=rng.randf_range(21.,edge-10.)*direction
	nodes=[Road.street(x,side*(lane-3.12)),Road.street(-x*.81,side*(lane-3.12))]
	for sign_x in [-1,1]:
		for i in 13:
			var j=i if sign_x<0 else 12-i
			var theta=PI*.5*maxf(0.,(j-4.)/8.)
			var p=Vector2((edge-BEND+BEND*cos(theta))*sign_x,side*((lane-BEND)*minf(j/4.,1.)+BEND*sin(theta)))
			route.append(Road.street(p.x,p.y))
	# The path joins the same asphalt as the original highway. Street
	# furniture uses the same radius and cannot sit in the driving lane.
	var g=arena.stock
	for sx in [-1,1]:
		for i in 4:
			var t=.16+i*.39
			var a=Vector2(sx*cos(t),side*sin(t))
			var point=Road.street((edge-BEND)*sx+a.x*7.43,(lane-BEND)*side+a.y*7.43)
			g.at(Vector3(point.x,0,point.y),-Road.FORWARD.angle()+atan2(-a.x,-a.y))
			for x1 in [-.31,.31]:g.rod(Vector3(x1,0,0),Vector3(x1,1.09,0),.049,"6a6353")
			g.box(Vector3(0,.86,0),Vector3(1.14,.59,.082),"433832")
			for face in [-1,1]:
				for j in [-1,1]:g.box(Vector3(0,.86+.121*j,.054*face),Vector3(.54,.12,.05),"e8af46",Vector3(0,0,j*.54))
	for i in 100:
		var px=rng.randf_range(15.,edge-4.)*(1 if i%2 else -1)
		var p=Road.street(px,side*(lane+2.17+rng.randf_range(.1,1.52)))
		g.at(Vector3(p.x,0,p.y),rng.randf_range(0.,TAU))
		arena.grass(g,rng.randf_range(.55,1.37))
		if i%5==0:g.solid(Vector3(.36,.11,.21),Vector3(.79,.32,.68),"887756",.38,Vector3(0,.62,.28),6)
	radios(g,rng)

# Distance out from a radio, to the side it is used from.
func out(d):return Vector2(0,d) if area else Road.street(0,d*side)
func yaw():return 0. if area else -Road.FORWARD.angle()

func radios(g,_rng):
	for i in 2:
		var p=nodes[i]
		g.at(Vector3(p.x,0,p.y),yaw()+(PI if side<0 else 0.))
		g.box(Vector3(0,.019,0),Vector3(2.95,.043,1.92),"8a7258")
		for a in [-1,1]:
			g.box(Vector3(1.28*a,.052,0),Vector3(.084,.026,1.72),"d0b272")
			g.box(Vector3(.83*a,.17,-.26),Vector3(.62,.32,.58),"62583c")
			g.box(Vector3(.83*a,.345,-.26),Vector3(.68,.051,.61),"87795b")
			for k in [-1,1]:g.box(Vector3(.83*a+.19*k,.2,-.26),Vector3(.059,.36,.61),"443e37")
		if i==0:
			for x1 in [-.38,.38]:g.rod(Vector3(x1,.1,-.46),Vector3(0,2.53,-.39),.052,"65584a")
			for k in 4:g.rod(Vector3(-.56,1.73+.24*k,-.43),Vector3(.56,1.73+.24*k,-.43),.037,"b7ab87")
			g.box(Vector3(0,.57,-.17),Vector3(1.02,.99,.62),"515844")
			for k in 5:g.box(Vector3(-.29,.35+.093*k,.16),Vector3(.28,.049,.038),"302e31")
			g.box(Vector3(.16,.76,.155),Vector3(.39,.24,.035),"94c7b1")
			for k in 3:g.rod(Vector3(.05+.12*k,.44,.16),Vector3(.05+.12*k,.44,.24),.041,"c38837")
		else:
			g.box(Vector3(0,.16,0),Vector3(1.2,.24,.94),"352f2b")
			for k in 4:g.box(Vector3(-.44+.28*k,.27,.44),Vector3(.12,.19,.061),"b68439",Vector3(0,0,.34))

func enter(g,data={}):
	active=true
	s=data.duplicate(true) if data else {"phase":0,"progress":0.,"contact":false,"ping":0.,"found":false}
	for i in 2:
		# Keep the approach, ring and pickup on the same side of the radio.
		var pos=nodes[i]+out(-.21)
		g.arena.walls.append([pos,yaw(),Vector2(1.1,.43)])
	pickup=preload("res://old/fixtures.gd").model(g.level,3)
	pickup.position=g.surface(nodes[1],.3)
	pickup.rotation.y=yaw()
	g.reroute()
	g.origin=Vector2i(99,99)
	indicate(g)

func indicate(g):
	for node in [ring,light]:
		if is_instance_valid(node):node.queue_free()
	pickup.visible=s.phase<3
	if s.phase>=3:return
	var p=nodes[0 if s.phase<2 else 1]
	ring=g.disc(p,1.33,"ebac43" if s.phase==1 else "89e5d1",.17)
	light=g.fx_field.marker(g,p,"ffe38a" if s.phase==1 else "8cddc2",1.95)

func interact(g):
	if not active or s.phase>=3 or g.convoy.driving:return
	var p=nodes[0 if s.phase<2 else 1]
	if g.flat(g.player).distance_to(p)>2.1:return
	if s.phase==0:
		s.phase=1
		s.found=true
		g.story.say(g,"STAY NEAR THE TRANSMITTER")
	elif s.phase==2:
		s.phase=3
		g.op.discover(g,"secret",g.op.s.map)
		g.op.s.caches+=1
		g.op.build.smart_loot(g)
		g.tools+=1
		g.scrap+=14
		g.drop(p+out(1.22),[19,15,17,13][g.room])
		g.story.say(g,preload("res://old/logs.gd").line(g.op.s.map,g.language))
	else:return
	g.expedition.dirty=true
	indicate(g)

func tick(g,dt):
	if not active or s.phase==3:return
	var pos=g.flat(g.player)
	var dist=pos.distance_to(nodes[0])
	if not s.found and dist<10.:
		s.found=true
		g.notify_player("UNKNOWN SIGNAL")
	if s.phase==1:
		if dist<5.5 and not g.convoy.driving:
			s.progress+=dt
			s.ping-=dt
			if s.ping<=0.:
				s.ping=3.5
				g.op.threat.noise(nodes[0],"radio",24.,5.,2.9)
				g.sound.play("radio")
				if g.expedition.phase<3 or g.op.s.endless:
					var lane=Road.street(11.*(-1 if s.contact else 1),0.)
					var start=nodes[0]+lane+out(3.12)
					if area:start=g.resolve(start,.6)
					if g.within_map(start).is_equal_approx(start) and start.distance_to(pos)>8.:
						g.op.threat.spawn(g,start,1,false,34 if s.contact else 17)
				s.contact=not s.contact
			if s.progress>=10.:
				s.phase=2
				g.story.say(g,"BLACK BOX LOCATED")
				g.expedition.dirty=true
				indicate(g)
		return
	if not g.story.near and not g.convoy.driving and pos.distance_to(nodes[0 if s.phase==0 else 1])<2.:
		g.story.near={"kind":"detour","label":"TRACE SIGNAL" if s.phase==0 else "RECOVER BLACK BOX"}
