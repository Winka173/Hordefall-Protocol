extends RefCounted
# Which loops and distant calls belong to a place, and how dangerous it sounds.
# Two beds play at most. Distant calls use the shared positional voices.
const BEDS=[
	["amb_wind","amb_hum"],["amb_hum","amb_wind"],["amb_wind","amb_hum"],["amb_wind","amb_night"],
	["amb_water","amb_wind"],["amb_wind","amb_night"],["amb_hum","amb_wind"],["amb_wind","amb_wires"],["amb_water","amb_wind"],["amb_wind","amb_wires"]]
# One or two sounds in each list belong to that place alone and explain nothing.
const FAR=[["far_siren","far_horn","far_metal","crow","far_box","shutter","sign_creak"],["far_metal","far_boom","far_horn","far_press","sign_creak"],["far_siren","far_metal","crow","far_monitor","shutter"],["far_boom","far_boom","crow","far_tannoy"],
	["far_horn","far_metal","crow","far_hull","shutter"],["crow","crow","far_boom","far_branch","far_pack"],["far_metal","far_boom","far_siren","far_door"],["crow","far_boom","far_metal","far_stones","sign_creak"],["far_horn","far_horn","crow","far_buoy","far_hull"],["crow","far_metal","far_siren","far_knocks","far_branch"]]
const FAR_NIGHT=["owl","far_boom","far_pack","owl","far_moan","far_metal"]
# Ground kinds, in the order of audio.gd STEPS.
enum {ROAD,DIRT,GRASS,WOOD,METAL,WATER}
var clock=2.5
var scan=0.
var turn=0
var indoors=false
var power=false
var ground=ROAD
var place=0

func setup(g):
	place=g.op.tactics.HABITAT[clampi(g.op.s.map,0,32)] if g.op.enabled else [0,2,1,0,3,0,1,4,1,4,5,3][clampi(g.story.zone,0,11)]
	turn=g.run_seed%7

static func house(g,p) -> Variant:
	if not g.arena.has_meta("district"):return null
	for b in g.arena.get_meta("district").buildings:
		if not b[4].intact:continue
		var delta=(p-b[0]).rotated(b[3]).abs()
		var size=b[4].footprint
		if delta.x<3.5*size.x and delta.y<2.7*size.y:return b
	return null

# The floor of a planned map by name and colour, read from the sheets the
# ground is painted from. Loose floors split by tint like in ground.gdshader.
static func floor_of(g,p):
	var a=g.arena.area
	if not a or not a.made.has(a.id):return null
	if a.laid(p,0):return ["tar",Color("6c6870")]
	if a.laid(p,2):return ["slab",Color("8a857c")]
	if a.laid(p,1):return ["earth",Color("a08058")]
	var sheet=a.made[a.id][2]
	var at=Vector2i((a.back(p)/a.FINE+Vector2(sheet.get_size())*.5).floor()).clamp(Vector2i.ZERO,sheet.get_size()-Vector2i.ONE)
	var c=sheet.get_pixelv(at)
	var kind=int(c.a*8.)
	if kind==0:return ["grass",Color(c.r,c.g,c.b) if c.a>.03 else Color("7d7d4d")]
	var tint=Color(c.r,c.g,c.b)
	if kind!=5:return [["","slab","cobble","slab","plank","","steel","tar"][kind],tint]
	if tint.g>=tint.r:return ["grass",tint]
	if tint.s<.24:return ["gravel",tint]
	return ["mud" if tint.v<.34 else ("needles" if tint.v<.442 else "earth"),tint]

# What a foot or a bullet meets at this point. Mirrors ground.gdshader.
static func surface(g,p):
	var b: Variant=house(g,p)
	if b:return METAL if b[4].get("address",0) in [2,17,18,19,20,23,31] else WOOD
	for w in g.fx_field.wet:
		if w.distance_squared_to(p)<8.:return WATER
	if g.arena.terrain.height(p)<-.12:return DIRT
	var laid=floor_of(g,p)
	if laid:return {"tar":ROAD,"slab":ROAD,"cobble":ROAD,"plank":WOOD,"steel":METAL,"grass":GRASS,"needles":GRASS,"mud":WATER}.get(laid[0],DIRT)
	var across=absf(p.dot(Vector2(-.65,.76)))
	if across<4.7:return ROAD
	return DIRT if across<7. else GRASS

func danger(g):
	var here=g.flat(g.player)
	var near=0.
	for z in g.enemies:
		if z.health<=0 or not z.visible or z.has_meta("sleep"):continue
		near+=(.4 if z.has_meta("elite") else .1)*clampf(1.3-g.flat(z).distance_to(here)*.075,0.,1.)
	var level=clampf(near,0.,.78)
	if is_instance_valid(g.current_boss) and g.current_boss.health>0:return 1.
	if g.mode=="expedition":
		var ex=g.expedition
		if ex.phase==ex.Phase.HORDE_ASSAULT:level=maxf(level+.12,.66)
		elif ex.phase==ex.Phase.EXTRACTION_PREPARATION:level=maxf(level,.42)
		elif ex.phase==ex.Phase.THREAT_ESCALATION:level+=.1
	if g.player.health<g.max_health()*.3 and level>.1:level+=.12
	return minf(1.,level)

func tick(g,dt):
	var sound=g.sound
	scan-=dt
	if scan<=0.:
		scan=.2
		var p=g.flat(g.player)
		indoors=house(g,p)!=null
		ground=surface(g,p)
		sound.room(indoors)
		power=g.op.enabled and g.op.weather.active and g.op.weather.powered(g,p)
		sound.danger=danger(g)
	var dark=g.arena.night
	var list=BEDS[place]
	var first=list[0]
	var second="amb_night" if dark and place in [0,2,3,4,5,9] else list[1]
	# Keep the hum for places that still have power.
	if second=="amb_hum" and (dark or g.fx_field.power_cut>0.):second="amb_wind" if first!="amb_wind" else "amb_night"
	var base=-29. if indoors else -23.
	sound.ambient(0,first,base,dt)
	# Rain drums on the roof overhead. A running generator is heard in its yard.
	var tin=indoors and g.op.enabled and g.op.weather.active and g.op.weather.now.get("splash",0.)>.3
	if tin:second="amb_tin"
	elif power:second="amb_generator"
	sound.ambient(1,second,base+(4. if tin else (-1. if power else -5.)),dt)
	clock-=dt
	if clock>0. or g.mode=="range":return
	turn+=1
	clock=9.+(turn*37%11)
	if sound.mood>.5:return
	var pool=FAR_NIGHT if dark and turn%2 else FAR[place]
	sound.warning(pool[(turn>>1 if dark else turn)%pool.size()],Vector2.from_angle(turn*2.4)*13.,-31. if indoors else -26.,.94+.03*(turn%5))
