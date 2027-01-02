extends RefCounted
# Only direct player fire can charge a puddle. Its ticks never dispatch
# another shot or structural hit. The same point can hold one state.
const ICE=0
const ARC=1
const LIMIT=6
const LIFE=[5.2,2.1]
const RADIUS=[3.32,3.32]
const PERIOD=[.27,.43]
const DAMAGE=[0,11]
const HUE=["a6e7ec","68bdf7"]
const CHEM_RADIUS=3.14
const CHEM_DAMAGE=82
const CHEM_LIFE=6.8
var patches=[]
var marks=[]

func pack():return patches.duplicate(true)

func create(g,r):
	var p=r.pos
	var i=r.kind
	var n=g.disc(p,RADIUS[i],HUE[i],.28 if i==ICE else .16,"pool")
	n.position=g.surface(p,.103)
	if i==ICE:
		var m=preload("res://old/geometry.gd").new()
		for j in 9:
			var offset=Vector2.from_angle(j*2.4)*(1.+.18*j)
			var a=Vector3(offset.x,.025,offset.y)
			var b=a+Vector3(.46*cos(j*3.),.021,.54*sin(j*3.))
			m.rod(a,b,.026,"c8eaf0",.25,4)
			m.rod(a,a+Vector3(.26*sin(j*3.),.01,.24*cos(j*3.)),.019,"98c6dc",.3,4)
			if j%2==0:m.solid(a,Vector3(.184,.46,.26),"9edbe9",.17,Vector3(.13,j,.46),5)
		m.build(n)
	patches.append(r)
	marks.append(n)

func discard(i):
	marks[i].queue_free()
	marks.remove_at(i)
	patches.remove_at(i)

func fire(g,start,dir,reach,wet):
	var mod=g.op.build.s.mod
	var kind=-1
	if g.gun in [19,26] or mod==2 or g.power(16):kind=ICE
	if g.gun in [18,28]:kind=ARC
	var heat=g.gun in [3,27] or mod==3 or g.power(14)
	# What is fitted to the gun works on the ground too.
	for r in (g.mix.elements(g.gun) if g.mix.live(g) else []):
		if r[0]==0:heat=true
		elif r[0]==1:kind=ARC
		elif r[0]==2 and kind<0:kind=ICE
	if kind<0 and not heat:return
	for p in wet:
		var along=(p-start).dot(dir)
		if along<0. or along>reach:continue
		if p.distance_squared_to(start+dir*along)>RADIUS[0]*RADIUS[0]:continue
		var index=patches.find_custom(func(r):return r.pos==p)
		if index>=0:
			var r=patches[index]
			if r.kind==kind:
				r.left=LIFE[kind]
				continue
			if kind<0 and r.kind!=ICE:continue
			discard(index)
			if kind<0:
				for i in 6:g.particle(g.surface(p+Vector2.from_angle(i)*1.27,.3),Vector3(.27,.81,0),.24,"d1edf0",.74,false)
		if kind<0:continue
		if patches.size()>=LIMIT:discard(0)
		create(g,{"pos":p,"kind":kind,"left":LIFE[kind],"cool":0.})
		if kind==ARC:g.chain(p,39,6)

func tick(g,dt):
	for i in range(patches.size()-1,-1,-1):
		var r=patches[i]
		var k=r.kind
		r.left-=dt
		if r.left<=0:
			discard(i)
			continue
		r.cool-=dt
		if r.cool>0.:continue
		r.cool=PERIOD[k]
		var p=r.pos
		if k==ARC and p.distance_squared_to(g.flat(g.player))<289.:
			for j in (2 if g.reduced else 4):
				var dir=Vector2.from_angle(r.left*9.+j*1.57)
				var a=g.surface(p+dir*2.,.19)
				var b=g.surface(p+dir*1.25+dir.orthogonal()*.54,.37)
				g.beam(a,b,.046,"c5edff",.19)
				g.beam(b,g.surface(p,.14),.032,"89cfff",.16)
		for z in g.enemies.duplicate():
			if g.flat(z).distance_squared_to(p)>RADIUS[k]*RADIUS[k]:continue
			if k==ICE:
				if z.kind!=7 and 15 not in g.op.threat.Strains.list(z):z.frozen=maxf(z.frozen,.36)
			else:g.damage(z,DAMAGE[k],p.direction_to(g.flat(z)),false,false,"WET ARC")

func combust(g,site,p):
	# Consume the source before applying pressure. Secondary damage may
	# break other tanks, each of which schedules its own reaction later.
	site.s.spill=false
	site.toxic.queue_free()
	g.fx_field.fire(g,p,CHEM_LIFE)
	g.detonate(p,CHEM_RADIUS,CHEM_DAMAGE,true,"CHEMICAL FLASH")
	g.expedition.dirty=true
