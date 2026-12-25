extends RefCounted
# Regions cut into rock. No sky reaches them: one steady light instead of the
# hour, nothing that flies, and all help comes up a freight hoist in the floor.
const MAPS=[25]
# In the order of weather.gd DAY, without the hour. Ground in shadow and in the
# open is the same, so no cloud passes over a hall.
const LIGHT=["d8c6a6",.3,"8d8878",.4,Vector3(.170,.158,.140),Vector3(.170,.158,.140),.8]
const LIFT="FREIGHT LIFT"
const HOIST="FREIGHT HOIST"
# Calls about aircraft, landing grounds, wrecks and crates on parachutes.
const AIR=[17,18,19,20,21,22,23,24,25,16,44,74,79]
const SUPPORT={0:"Rocket Lift",2:"Gun Lift"}
# What the hoist carries instead of the machine of reinforcement.gd.
const LOAD={6:"crew",8:"medic",9:"scan",10:"guns",11:"rockets",12:"crate",14:"guns"}

static func at(arena):return is_instance_valid(arena) and arena.region in MAPS and arena.area!=null

static func light(outage):
	var row=LIGHT.map(func(v):return Color(v) if v is String else v)
	if outage:
		row[1]=.12
		row[3]=.27
		for i in [4,5]:row[i]*=.55
	return row

static func calls(ids):
	var out=ids.filter(func(id):return not id in AIR)
	return out if out else ids

static func support(g,id):
	return SUPPORT[id] if at(g.arena) and SUPPORT.has(id) else g.op.C.SUPPORT[id][0]

# Free floor beside the player where the hoist can come up, behind the aim first.
static func spot(g,from):
	var back=(-g.aim).angle()
	for r in [3.4,4.6,5.8]:
		for i in 10:
			var way=Vector2.from_angle(back+i*2.4)
			var p=from+way*r
			if g.resolve(p,1.6).distance_squared_to(p)<.01 and g.shot_limit(from,way,r)>=r-.1:return p
	return g.resolve(from-g.aim*2.6,1.)
