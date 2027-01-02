extends RefCounted
# Whom an infected goes for, and how often a distant one has to think.
# Ordinary bodies want the player unless an ally is clearly nearer, hurts them
# more or shields the others. A choice is held, so nobody flips between two.
const Tactics=preload("res://old/tactics.gd")
const LEAPERS=[12,14,19,78]
const RANGED=[30,31,32,33,34,35,36,37,38,39,46,60,66,70,71,72,73,76,79]
const HUNTERS=[10,11,13,17,18,19,78]
const SOFT=["medic","repair","rail","radio","officer","pilot"]
const SEEK=9.
const CROWD=3
const BEYOND=21. # outside the widest phone view
const HOLD=1.8
var rows={}
var hate={}
var lag={}
var clock=0

# Drones fly. Only something that shoots or leaps can bring one down.
static func reaches(z,u,contact=false):
	if u.family!=1:return true
	var id=z.get_meta("type_id",-1)
	return z.kind==7 or id in LEAPERS or not contact and id in RANGED

func clear():
	rows.clear()
	hate.clear()
	lag.clear()

func forget(u):
	for key in rows.keys():
		if is_same(rows[key][0],u):rows.erase(key)
	for key in hate.keys():
		if is_same(hate[key][0],u):hate.erase(key)

func tick(dt):
	clock+=1
	if rows.size()+hate.size()+lag.size()>180:clear()
	for key in hate.keys():
		hate[key][1]-=dt*5.
		if hate[key][1]<=0.:hate.erase(key)

func provoke(z,u,amount):
	var key=z.get_instance_id()
	var row=hate.get(key)
	if row and not is_same(row[0],u):
		row[1]-=amount
		if row[1]>0.:return
		row=null
	hate[key]=[u,minf(70.,amount+(row[1] if row else 0.))]

func prey(z):
	var row=rows.get(z.get_instance_id())
	return row[0] if row and row[0]!=null and row[0].hp>0 else null

func pick(g,z,p,dist,dt):
	var key=z.get_instance_id()
	var row=rows.get(key)
	if row:
		row[1]-=dt
		if row[1]>0. and (row[0]==null or row[0].hp>0):return row[0]
	var id=z.get_meta("type_id",-1)
	var held=row[0] if row else null
	var best=dist-(1.1 if held==null else 0.)-(.9 if z.stagger>.12 else 0.)
	var found=null
	var grudge=hate.get(key)
	for u in g.op.team.units:
		if u.hp<=0 or not reaches(z,u):continue
		var q=g.flat(u.node)
		var d=p.distance_to(q)
		if d>SEEK or d>dist+4.:continue
		var score=d+1.5
		if u.role=="guard":score-=2.6
		if held!=null and is_same(u,held):score-=1.5
		if grudge and is_same(grudge[0],u):score-=minf(3.,grudge[1]*.05)
		if u.family<2 and (id in Tactics.BREAKERS or id==76):score-=4.5
		if id in HUNTERS and u.role in SOFT:score-=1.9
		if score>=best:continue
		var crowd=0
		for other in rows:
			if other!=key and is_same(rows[other][0],u):crowd+=1
		if crowd>=CROWD:score+=1.4*(crowd-CROWD+1)
		if score>=best or g.shot_limit(p,p.direction_to(q),d)<d-.1:continue
		best=score
		found=u
	rows[key]=[found,HOLD if found else .5+(key%5)*.09]
	return found

# A step towards the chosen ally. Null leaves the body to its usual route.
func hunt(g,z,p,dist,dt):
	if z.kind==7 or not g.op.team.units:return null
	var u=pick(g,z,p,dist,dt)
	if u==null:return null
	var q=g.flat(u.node)
	var gap=p.distance_to(q)
	if gap<.95:return Vector2.ZERO
	if g.shot_limit(p,p.direction_to(q),gap)<gap-.4:return null
	return p.direction_to(q)

# Where this one aims an ability: at its prey, or at the player.
func focus(g,z):
	var u=prey(z)
	return g.flat(u.node) if u else g.flat(g.player)

# The same for a leap or a shot, which leads a running player.
func aimed(g,z,lead):
	var u=prey(z)
	return g.flat(u.node) if u else g.flat(g.player)+g.walking*lead

# An Alpha answers the ally that hurts it most, on every third attack.
func revenge(g,z,cycle,p):
	var row=hate.get(z.get_instance_id())
	if row and cycle%3==2 and row[0].hp>0 and row[1]>12.:
		var q=g.flat(row[0].node)
		var d=p.distance_to(q)
		if d<9. and g.shot_limit(p,p.direction_to(q),d)>=d-.15:return q
	return g.flat(g.player)

# Seconds to simulate now, or a negative value to wait. Bodies nobody can see,
# fight or hear move in longer steps. Sleeping ones only keep an ear open.
func pace(g,z,p,dt):
	var far=p.distance_squared_to(g.flat(g.player))
	if far<BEYOND*BEYOND or z.kind==7 or z.burning>0. or z.poison>0. or z.bleed>0. or z.frozen>0. or z.stagger>.12 or z.knock.length_squared()>.01 or g.convoy.driving:
		if lag.has(z.get_instance_id()):
			dt=minf(.15,dt+lag[z.get_instance_id()])
			lag.erase(z.get_instance_id())
		return dt
	var key=z.get_instance_id()
	var every=8 if z.has_meta("sleep") else 3
	lag[key]=lag.get(key,0.)+dt
	if (clock+key%every)%every:return -1.
	for u in g.op.team.units:
		if p.distance_squared_to(g.flat(u.node))<81.:
			every=1
			break
	dt=minf(.15,lag[key])
	lag.erase(key)
	return dt
