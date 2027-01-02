extends RefCounted
# The last seconds of an Alpha. First its own matter breaks out while it still
# stands, then the body hits the ground: a crater, dust, scraps that stay, and a
# while of what it was made of. Only the picture; the reward comes from main.gd.
const Mark=preload("res://old/telegraph.gd")
const Breeds=preload("res://old/breeds.gd")
# What pours out, indexed like Catalog.BOSSES.
const OF=["earth","metal","blood","earth","bone","earth","earth","metal","fire","shock","acid","ice","acid","fire","shock","boom",
	"flesh","flesh","blood","flesh","blood","acid","flesh","flesh","blood","earth","blood","dark","dark","blood","air","flesh",
	"earth","metal","metal","shock","flesh","blood","flesh","shock","metal","water","metal","shock","blood","flesh"]
const TONES={"earth":["796e67","433d42","755035"],"metal":["677068","9a8f7e","454a4c"],"bone":["d7be91","e9dfc6","a58a63"],"boom":["b3472c","433d42","2b211d"],"fire":["2b211d","4a2a20","8a3a20"],
	"shock":["4b5a66","7fd4ea","2d3440"],"ice":["cfeaf5","7fb0cd","ffffff"],"acid":["73851c","95504a","b6dc48"],"blood":["d7be91","6b1813","8a2a2c"],"flesh":["95504a","b8ce5a","6d3b33"],"dark":["211d2c","3b3352","2b2838"],"air":["6d5a4a","b8ab98","d9ccb0"],"water":["4c716f","7fd4ea","b9c4ba"]}
var rows=[]

func clear():rows=[]

func start(g,z):
	var id=z.get_meta("boss")
	var dir=g.world(z.knock.normalized()) if z.knock.length()>.1 else Vector3.ZERO
	rows.append({"z":z,"of":OF[id] if id<OF.size() else "earth","t":0.,"beat":0.,"n":0,"hit":false,"dir":Vector2(dir.x,dir.z),"big":z.scale.x,"id":id})

func tick(g,dt):
	for r in rows.duplicate():
		if not is_instance_valid(r.z):
			rows.erase(r)
			continue
		r.t+=dt
		r.beat-=dt
		var end=r.z.feel.get("end",{}).get("len",1.)*.86
		if r.beat<=0.:
			r.n+=1
			r.beat=(.11 if g.reduced else .07) if not r.hit else .16
			leak(g,r,r.z.global_position+Vector3.UP*(1.3 if not r.hit else .35)*r.big,1. if not r.hit else .55)
		if not r.hit and r.t>=end:
			r.hit=true
			fall(g,r)
		if r.t>end+2.6:rows.erase(r)

func tones(g,r):return ["6b5a4c","4d392f","8d7a62"] if r.of in ["blood","flesh"] and not g.blood else TONES[r.of]

# What comes out of the body, a little with each beat.
func leak(g,r,at,force):
	var way=Vector2.from_angle(r.n*2.4)
	var tone=tones(g,r)
	var p=Vector2(at.x,at.z)
	match r.of:
		"fire","boom":
			for j in 2:g.pyro.emit(g.Pyro.TONGUE,at+Vector3(way.x*.3,0,way.y*.3),g.world(way*2.2*force*(1-2*j),2.4*force),1.2*force+.3,.6,.95,.9)
			g.pyro.emit(g.Pyro.SMOKE,at+Vector3.UP*.5,Vector3(-.6,2.,.1),1.4,1.5,.5,.5)
		"shock":
			Breeds.zap(g,at,g.surface(p+way*(1.2+1.5*fposmod(r.n*.618,1.))*r.big,.1))
			if r.n%3==0:g.sound.warning("shock",p-g.flat(g.player),-14.,.8)
		"ice":
			for j in 3:g.particle(at,g.world(way.rotated(j*2.1)*3.*force,2.6),.1,tone[j],.7,true)
			g.pyro.emit(g.Pyro.DUST,at,g.world(way*1.2,.2),1.1,.9,.0,.4)
		"acid":
			for j in 3:g.particle(at,g.world(way.rotated(j*2.1)*2.4*force,3.*force),.11,tone[j],.8,true)
			g.air.puff(at,g.world(way*.8,.7),g.air.SMOKE,.6,1.6,1.4,Color("a9c42e"),.6,1.6,.2,.4)
			if r.n%3==0:g.stain(p+way*.9*r.big,.5,"6d7f2c",12.)
		"dark","air":
			g.pyro.emit(g.Pyro.SMOKE if r.of=="dark" else g.Pyro.DUST,at,g.world(way*1.6*force,1.5),1.4,1.2,.0,.65)
		"water":
			for j in 4:g.particle(at,g.world(way.rotated(j*1.6)*2.6*force,3.4*force),.12,["7fd4ea","b9e4ea","4c716f","dff4f4"][j],.8,true)
		_:
			for j in 3:g.particle(at,g.world(way.rotated(j*2.1)*2.6*force,2.8*force),.09+.03*j,tone[j],.8,true)
			if r.of in ["blood","flesh"]:
				if g.blood and r.n%2==0:g.stain(p+way*(.4+.9*fposmod(r.n*.618,1.))*r.big,.34+.1*g.blood,"4d1512",16.)
			else:g.pyro.emit(g.Pyro.DUST,at,g.world(way*1.1,.6),1.,.8,.05,.6)

# The whole weight at once.
func fall(g,r):
	var z=r.z
	var p=g.flat(z)
	var at=p-g.flat(g.player)
	var tone=tones(g,r)
	var low=g.reduced
	g.arena.terrain.impact(p,clampf(.62*r.big,.6,1.2))
	g.shake=maxf(g.shake,.42)
	g.sound.warning("thud",at,-2.,.55)
	g.sound.warning("boom_small",at,-8.,.6)
	for j in (8 if low else 15):
		var way=Vector2.from_angle(j*TAU/(8. if low else 15.)+p.x)
		g.pyro.emit(g.Pyro.DUST,g.surface(p+way*.5*r.big,.2),g.world(way*(3.2+.8*(j%3)),.6+.2*(j%2)),1.5*r.big,1.1,.04,.75)
	for j in (5 if low else 11):
		var way=Vector2.from_angle(j*2.4+p.y)
		g.arena.wreckage.fragment(g,g.surface(p+way*.4,.5),way*(1.8+.9*(j%4))+r.dir*1.2,3.2+.7*(j%3),4 if r.of=="ice" else (1 if r.of=="metal" and j%3==0 else 0),tone[j%3],(.34+.13*(j%4))*minf(1.4,r.big),0.)
	match r.of:
		"fire","boom","metal":
			# Only what carried fuel or powder goes up in flames.
			g.burst(p,1.05 if r.of!="metal" else .7)
			g.sound.play("boom")
			for j in 3:g.fx_field.kindle(g,p+Vector2.from_angle(j*2.1)*1.1*r.big,.9,7.+2.*j)
		"shock":
			for j in (4 if low else 7):Breeds.zap(g,z.position+Vector3.UP*.6,g.surface(p+Vector2.from_angle(j*.9)*2.6*r.big,.1))
			g.pyro.glint(g.surface(p,1.),"8fe6ff",6.,5.,.4)
			g.sound.warning("re_overload",at,-7.,.8)
		"ice":
			for j in 5:g.stain(p+Vector2.from_angle(j*1.26)*.8*r.big,.7,"cfe6ee",14.)
			g.sound.warning("re_shatter",at,-6.,.7)
		"acid":
			for j in 5:g.stain(p+Vector2.from_angle(j*1.26)*.9*r.big,.75,"6d7f2c",16.)
			g.sound.warning("splat",at,-5.,.6)
		"dark":
			for j in 8:g.pyro.emit(g.Pyro.SMOKE,g.surface(p+Vector2.from_angle(j*.8)*.6,.6),g.world(Vector2.from_angle(j*.8)*2.2,1.8),1.8,1.7,.0,.8)
			g.sound.warning("pw_ghost",at,-6.,.6)
		"air":g.sound.warning("howl",at,-7.,.5)
		"water":
			for j in (8 if low else 16):g.particle(g.surface(p,.4),g.world(Vector2.from_angle(j*.8)*(3.+j%3),4.+j%4),.16,["7fd4ea","b9e4ea","4c716f"][j%3],.9,true)
			g.sound.warning("splash",at,-3.,.6)
		"blood","flesh":
			g.sound.warning("splat",at,-5.,.55)
			if g.blood:
				for j in 3+3*g.blood:g.stain(p+Vector2.from_angle(j*1.1)*(.4+.17*j)*r.big,.5+.08*(j%3),"4d1512",20.)
		"bone":g.sound.warning("gore_bone",at,-4.,.6)
		_:g.sound.warning("crush",at,-3.,.6)
	g.arena.wreckage.pressure(g,p,2.*r.big,60.)
