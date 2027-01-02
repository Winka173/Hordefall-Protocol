extends Node
# Where am I, with closed eyes: a bed for every region, a few things near the
# hero that sound by themselves, and now and then a call from far away.
# qa/soundscape.cjs makes the files. Everything runs on the bus "Scape", which
# feeds "World", so walls, blasts and the player's volume apply by themselves.
const PATH="res://old/soundscape/"
const LEVEL=-15.     # a bed in the open, about -38 LUFS
const NEAR=3         # things heard at once
const FIGHT=9.       # dB a fight takes from all of it
# Bed, what lies over it by day and by night, and which calls belong here.
const LAND=[
	["suburb","","night","home"],["city","","","town"],["clinic","city","city","ward"],["city","lab","lab","town"],
	["suburb","forest","night","home"],["base","wires","wires","army"],["works","rail","rail","steel"],["road","","night","open"],
	["harbour","works","works","coast"],["rail","road","road","steel"],["road","city","night","town"],["canyon","harbour","night","dam"],
	["forest","","night","woods"],["country","road","night","farm"],["marsh","","","swamp"],["canyon","works","works","rock"],
	["snow","","wires","ice"],["burnt","","","ash"],["wires","","night","army"],["base","","night","army"],
	["lab","wires","wires","secret"],["lab","clinic","clinic","secret"],["reactor","wires","wires","secret"],["works","lab","lab","steel"],
	["base","burnt","night","army"],["bunker","","","deep"],["clinic","wires","wires","ward"],["base","canyon","night","army"],
	["hive","marsh","marsh","nest"],["base","country","night","army"],["canyon","road","night","rock"],["harbour","wires","wires","coast"],["country","","night","farm"]]
# The twelve story sectors borrow from the region they look like.
const STORY=[0,2,6,1,19,17,6,31,12,14,22,29]
# Heard from: metres until it is gone, level beside it, whether it needs power.
const KIND={"falls":[78.,-4.,0],"bell":[85.,-5.,0],"maw":[44.,-7.,0],"tunnel":[36.,-6.,0],"tune":[32.,-10.,1],"clock":[28.,-10.,0],"fan":[26.,-9.,1],"creak":[24.,-11.,0],
	"water":[22.,-8.,0],"genset":[20.,-10.,0],"transformer":[18.,-10.,1],"flag":[18.,-10.,0],"drip":[18.,-10.,0],"static":[18.,-12.,0],"fire":[16.,-9.,0],"steam":[15.,-12.,0],"neon":[14.,-14.,1],"flies":[5.,-17.,0]}
# What the maps register by themselves, see air.gd collect().
const FIXTURE={"genset":"genset","flag":"flag","flagpole":"flag","embers":"fire","hulk":"fire","vents":"steam","pipes":"steam","cooler":"fan","windpump":"creak","bodies":"flies","cocoon":"flies"}
# Machines and things on a wall. Shot to pieces they fall silent.
const FRAIL=["genset","transformer","flag","fan","creak","neon","tune","clock","static","bell"]
# The landmarks, in metres of each plan's own drawing (area.to() turns them).
const POINTS=[
	[["creak",-30,34],["drip",5,-14],["flag",62,-30],["fire",106,-14],["neon",57,66]],
	[["tunnel",-78,-20],["clock",-5.6,13.4],["neon",-30,60],["creak",90,84],["static",3,-10]],
	[["drip",9,-86],["fan",62,-30],["static",-126,-80],["flag",114,-30],["bell",80,50]],
	[["tune",0,0],["drip",124,-45],["neon",-106,-30],["tune",68,-4],["creak",-26,62]],
	[["clock",21,37],["drip",71,-35],["flag",0,14],["creak",105,-106]],
	[["static",10,30],["flag",-24,50],["creak",118,14],["neon",54,-18],["drip",-16,-60]],
	[["steam",-22,-38],["fire",0,8],["fan",-70,-8],["creak",122,96],["water",70,-30]],
	[["flag",2,-8],["fire",108,-83],["static",-80,-66],["neon",8,66],["creak",74,66]],
	[["water",3,-78],["creak",57,29],["creak",-107,-48],["fan",54,116],["flag",-104,42],["static",3,3],["water",104,-66]],
	[["creak",-94,-56],["clock",-10,46],["static",4,-14],["transformer",162,-8],["steam",40,4],["fire",48,62]],
	[["static",-18,15],["drip",62,-4],["neon",-84,66],["flag",-58,-28],["creak",104,-88]],
	[["falls",0,-40],["transformer",134,-46],["fan",68,-5],["creak",-124,-92],["water",-10,49],["water",-131,78],["bell",-61,-84]],
	[["creak",-76,-112],["static",2,-4],["water",-53,84],["fire",122,-68],["water",31,-4]],
	[["creak",33,-16],["water",86,-20],["fan",23,-63],["static",42,66],["flies",80,112]],
	[["bell",8,-20],["water",0,52],["creak",-107,-66],["fire",97,52],["drip",44,3]],
	[["tunnel",-114,-98],["water",64,-62],["creak",-42,-2],["static",78,-118]],
	[["creak",-118,-34],["water",66,78],["bell",10,-88],["static",120,-44]],
	[["fire",112,90],["bell",4,-57],["static",47,-29],["creak",-90,-62],["water",-66,112]],
	[["creak",12,-30],["static",-36,24],["transformer",80,20],["fan",95,29],["static",76,80]],
	[["flag",8,-14],["static",32,116],["fire",34,-93],["creak",86,56],["water",-78,-62]],
	[["maw",20,-60],["fan",96,-104],["static",-92,-90],["creak",-96,-32],["drip",98,56],["flag",20,104]],
	[["drip",0,-16],["fire",-6,-100],["water",102,-62],["fan",92,16],["steam",14,84]],
	[["steam",-6,-21],["transformer",92,34],["water",-59,-79],["water",-16,-84],["water",52,70],["static",-128,12],["drip",-58,107]],
	[["fan",84,-60],["creak",-10,-14],["static",-104,-40],["water",132,-30],["neon",50,72],["transformer",-45,-59]],
	[["fire",134,-46],["creak",92,-40],["drip",5,-38],["flag",-33,74],["water",24,82],["static",-22,36]],
	[["fan",2,-17],["water",8,113],["tunnel",-20,-108],["neon",-40,58],["neon",-122,-12],["genset",86,-12],["static",94,-90],["creak",-138,66],["drip",146,68]],
	[["fan",4,-13],["fire",118,-40],["static",-94,26],["flag",-30,82],["creak",62,48]],
	[["steam",-30,-4],["static",-104,-44],["creak",62,-36],["fire",-112,4],["fan",112,-6],["flag",-60,60]],
	[["maw",0,-28],["maw",-78,-72],["drip",14,-92],["creak",82,-72],["water",8,112],["fire",-118,72],["flies",70,0]],
	[["static",4,-62],["flag",88,-44],["fire",-72,53],["creak",-80,-6],["tune",0,-108]],
	[["creak",118,-31],["creak",156,-16],["neon",-73,-62],["tune",-140,-88],["bell",46,-101],["creak",110,104]],
	[["creak",-4,-12],["water",30,50],["water",62,50],["water",104,0],["static",132,104],["flag",20,116],["steam",62,-90],["water",126,96]],
	[["bell",13,-90],["creak",-96,78],["drip",112,-30],["flag",72,66],["clock",0,-14]]]
# By day, by night. Names without a file here are older samples of audio.gd.
const CALLS={
	"home":[["far_dog0","crow","far_bird0","far_roof1","shutter","far_box","sign_creak"],["owl","far_dog1","far_scream1","far_roof1","shutter","far_groan1"]],
	"town":[["far_guns1","far_siren","far_roof0","crow","far_groan0","far_dog0"],["far_scream0","far_guns0","far_siren","far_roof1","far_dog1","far_groan1"]],
	"ward":[["far_monitor","far_siren","crow","far_roof1","shutter"],["far_monitor","far_scream1","far_moan","far_siren","far_groan1"]],
	"steel":[["far_groan0","far_press","far_groan1","crow","far_horn","far_metal"],["far_groan0","far_horn","far_roof1","far_dog1","far_groan1"]],
	"open":[["crow","far_horn","far_dog0","sign_creak","far_guns1"],["far_dog1","owl","far_horn","far_scream1","sign_creak"]],
	"coast":[["far_gull0","far_gull1","far_horn","far_hull","far_buoy","far_gull0"],["far_horn","far_buoy","far_hull","far_groan0"]],
	"dam":[["far_gull1","far_groan0","crow","far_groan1","far_bird0"],["far_groan0","owl","far_boomer","far_groan1"]],
	"woods":[["crow","far_bird0","far_branch","far_bird1","far_dog0"],["owl","far_pack","far_branch","owl","far_dog1"]],
	"farm":[["crow","far_bird1","far_dog0","sign_creak","far_bell","far_bird0"],["owl","far_dog1","far_bell","far_pack","far_scream1"]],
	"swamp":[["far_boomer","far_branch","crow","far_boomer","far_bird1"],["far_boomer","owl","far_moan","far_branch"]],
	"rock":[["far_stones","crow","far_groan1","far_stones","far_guns1"],["far_pack","far_stones","far_dog1","far_groan0"]],
	"ice":[["far_ice0","far_ice1","crow","far_ice1"],["far_ice0","far_ice1","far_pack","far_ice0"]],
	"ash":[["far_roof0","crow","far_branch","far_roof1"],["far_roof0","far_branch","far_roof1","far_dog1"]],
	"army":[["far_guns0","far_tannoy","far_boom","crow","far_guns2","far_tone"],["far_guns2","far_boom","far_tone","far_guns1","far_dog1"]],
	"secret":[["far_door","far_groan1","far_monitor","far_tone","crow"],["far_tone","far_door","far_call1","far_groan0","far_scream1"]],
	"deep":[["far_door","far_groan0","far_knocks","far_groan1","far_tone"],["far_door","far_groan0","far_knocks","far_groan1","far_scream1"]],
	"nest":[["far_call0","far_call1","far_stones","far_moan"],["far_call0","far_call1","far_moan","far_call0"]]}
# These could be taken for company. Only when nothing at all is near.
const ALARMING=["far_dog0","far_dog1","far_pack","far_scream0","far_scream1","far_moan","far_call0","far_call1"]
const FILES=["far_dog0","far_dog1","far_scream0","far_scream1","far_groan0","far_groan1","far_guns0","far_guns1","far_guns2","far_roof0","far_roof1","far_gull0","far_gull1","far_ice0","far_ice1","far_bird0","far_bird1","far_boomer","far_call0","far_call1","far_bell","far_tone"]
var region=0
var row=LAND[0]
var streams={}
var asked=[]
var spots=[]         # [kind, point, what carries it] that never move
var homes={}         # house of a repaired generator
var voices=[]        # {out, kind, at, want}
var call=AudioStreamPlayer2D.new()
var said=[]
var clock=9.
var scan=0.
var hush=0.          # 0 silent, 1 awake
var live=false       # a run has been heard since the last menu
var fight=0.
var bus=-1
var arena
var rng=RandomNumberGenerator.new()

func _ready():
	rng.seed=5581
	bus=AudioServer.get_bus_index("Scape")
	if bus<0:
		AudioServer.add_bus()
		bus=AudioServer.bus_count-1
		AudioServer.set_bus_name(bus,"Scape")
		AudioServer.set_bus_send(bus,"World")
	AudioServer.set_bus_volume_db(bus,-80.)
	for i in NEAR:
		var out=AudioStreamPlayer2D.new()
		voices.append({"out":out,"kind":"","at":Vector2.ZERO,"want":-60.})
		dress(out)
	dress(call)

func dress(out):
	out.max_distance=1550
	out.panning_strength=1.2
	out.bus="Scape"
	out.volume_db=-60.
	add_child(out)

func players():return [call]+voices.map(func(v):return v.out)

# A new place. The files come in on another thread when play begins.
func enter(g):
	stop()
	arena=null
	region=clampi(g.op.s.map,0,32) if g.op.enabled else STORY[clampi(g.story.zone,0,11)]
	row=LAND[region]
	clock=rng.randf_range(7.,16.)
	said.clear()

func survey(g):
	arena=g.arena
	spots.clear()
	homes.clear()
	for f in arena.fixtures:
		if FIXTURE.has(f[0]):spots.append([FIXTURE[f[0]],f[1]])
	if g.op.enabled and arena.area:
		for v in POINTS[region]:spots.append([v[0],arena.area.to(Vector2(v[1],v[2]))])
	for s in spots:s.append(g.air.bearer(g,s[1],1.8) if g.air and s[0] in FRAIL else null)
	var keys=[row[0],row[1],row[2]].filter(func(k):return k!="").map(func(k):return "bed_"+k)
	for s in spots:
		if not "pt_"+s[0] in keys:keys.append("pt_"+s[0])
	for k in ["pt_fire","pt_genset"]:
		if not k in keys:keys.append(k)
	for list in CALLS[row[3]]:
		for k in list:
			if k in FILES and not k in keys:keys.append(k)
	for k in keys:
		if streams.has(k) or k in asked:continue
		asked.append(k)
		ResourceLoader.load_threaded_request(PATH+k+".ogg")

func fetch():
	if not asked:return
	var path=PATH+asked[0]+".ogg"
	if ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
	var key=asked.pop_front()
	var stream=ResourceLoader.load_threaded_get(path)
	if stream:stream.loop=not key.begins_with("far_")
	streams[key]=stream

# Called by ambience.gd while the run is played.
func tick(g,dt,indoors):
	live=true
	# A paused player says it is not playing, so it must wake before anything asks.
	if hush<=0.:rest(g.sound,false)
	if arena!=g.arena:survey(g)
	var sound=g.sound
	var here=g.flat(g.player)
	fight=move_toward(fight,smoothstep(.04,.6,sound.mood),dt*(.8 if sound.mood>fight else .25))
	var sky=g.op.weather.now if g.op.enabled and g.op.weather.active and g.op.weather.now else {}
	var rain=sky.get("splash",0.)
	# Wind lifts the bed, rain covers it, a roof keeps most of it out.
	var base=LEVEL-(7. if indoors and region!=25 else 0.)-4.*rain+clampf((sky.get("wind",.35)-.35)*4.,-1.,2.5)
	var over=row[2] if g.arena.night else row[1]
	sound.ambient(0,streams.get("bed_"+row[0]),base,dt)
	sound.ambient(1,streams.get("bed_"+over) if over else null,base-(4. if over=="night" else 7.),dt)
	sound.ambient(2,sound.samples["amb_tin"] if indoors and rain>.3 else null,-25.,dt)
	scan-=dt
	if scan<=0.:
		scan=.3
		listen(g,here)
	for v in voices:follow(sound,v,here,indoors,dt)
	distant(g,dt,indoors,here)

# The thing itself or the section of it that stood here is gone.
static func mute(row):return row!=null and (not row[0].intact or row[0].hp[row[1]]<=0.)

# The nearest of each kind, and of those the three that would be loudest.
func listen(g,here):
	var best={}
	var weigh=func(kind,p):
		var far=here.distance_to(p)
		if far<KIND[kind][0]*.97 and (not best.has(kind) or far<best[kind][0]):best[kind]=[far,p]
	for s in spots:
		if not mute(s[2]):weigh.call(s[0],s[1])
	for f in g.fx_field.fires:weigh.call("fire",f[0])
	if g.op.enabled and g.op.front:
		for lot in g.op.front.lots.list:
			if lot.state!=6:continue
			if not homes.has(lot.p):homes[lot.p]=g.air.bearer(g,lot.p,5.) if g.air else null
			if homes[lot.p]==null or homes[lot.p][0].intact:weigh.call("genset",lot.p)
		for r in g.op.front.grid.groups.values():
			if r.mode>=0:weigh.call("genset",r.p)
	var order=[]
	for kind in best:
		var k=KIND[kind]
		if kind=="flies" and g.arena.night:continue
		if k[2] and g.air and g.air.power_at(g,best[kind][1])<=0.:continue
		var db=k[1]+30.*log(1.-best[kind][0]/k[0])/log(10.)
		order.append([db+(3. if voices.any(func(v):return v.kind==kind) else 0.),kind,best[kind][1],db])
	order.sort_custom(func(a,b):return a[0]>b[0])
	order.resize(mini(order.size(),NEAR))
	for v in voices:
		v.want=-60.
		for o in order:
			if o[1]==v.kind:
				v.at=o[2]
				v.want=o[3]
	for o in order:
		if voices.any(func(v):return v.kind==o[1]) or not streams.get("pt_"+o[1]):continue
		for v in voices:
			# A voice still fading out keeps its place until it is gone.
			if v.kind!="":continue
			v.kind=o[1]
			v.at=o[2]
			v.want=o[3]
			v.out.stream=streams["pt_"+o[1]]
			v.out.volume_db=-50.
			v.out.position=spot(v.at-here)
			if g.sound.effects:v.out.play(rng.randf()*v.out.stream.get_length()*.98)
			break

func spot(offset):return get_viewport().get_visible_rect().size*.5+(offset*Vector2(72,60)).limit_length(660)

func follow(sound,v,here,indoors,dt):
	if v.kind=="":return
	var out=v.out
	if v.want<=-55. and out.volume_db<=-52. or not sound.effects:
		out.stop()
		v.kind=""
		return
	if not out.playing:out.play()
	# Glides when the nearest one of its kind changes.
	out.position=out.position.lerp(spot(v.at-here),1.-exp(-dt*7.))
	var want=v.want
	if want>-55.:want-=(5. if indoors else 0.)+(4. if sound.duck>0. else 0.)
	out.volume_db=move_toward(out.volume_db,want,dt*(24. if want<out.volume_db or out.volume_db<-34. else 10.))

func distant(g,dt,indoors,here):
	clock-=dt
	if clock>0. or g.mode=="range":return
	clock=rng.randf_range(13.,31.)
	if g.sound.mood>.4 or not g.sound.effects or call.playing:return
	var pool=CALLS[row[3]][int(g.arena.night)].filter(func(k):return not k in said)
	if g.sound.mood>.12 or g.enemies.any(func(z):return z.health>0 and z.visible and g.flat(z).distance_to(here)<17.):
		pool=pool.filter(func(k):return not k in ALARMING)
	if not pool:return
	var key=pool[rng.randi()%pool.size()]
	said.append(key)
	if said.size()>3:said.pop_front()
	var own=key in FILES
	var stream=streams.get(key) if own else g.sound.take(key)
	if not stream:return
	call.stream=stream
	# Always from beyond the edge of the picture.
	call.position=spot(Vector2.from_angle(rng.randf()*TAU)*13.)
	call.pitch_scale=rng.randf_range(.94,1.05)
	call.volume_db=(-9. if own else -20.)-(4. if indoors else 0.)+rng.randf_range(-3.,1.)
	call.play()

func _process(dt):
	fetch()
	var sound=get_parent()
	var game=sound.get_parent()
	if game and "state" in game:settle(sound,game.state,dt)

# Fades in and out around the picture: no sound in the menu, none in a pause.
func settle(sound,state,dt):
	var awake=state=="play" and live and sound.effects
	hush=move_toward(hush,float(awake),dt*(1.1 if awake else (.7 if state=="death" else 6.)))
	AudioServer.set_bus_volume_db(bus,linear_to_db(maxf(.0001,hush*hush))-FIGHT*fight)
	var still=hush<=0.
	rest(sound,still)
	if still and live and state in ["menu","death","victory"]:stop()

func rest(sound,still):
	for out in players()+sound.beds:
		if out.stream_paused!=still:out.stream_paused=still

func stop():
	live=false
	for v in voices:
		v.kind=""
		v.out.stop()
	call.stop()
	for bed in get_parent().beds:bed.stop()

func _exit_tree():
	for out in players():out.stop()
	# A load still under way would outlive the game.
	for key in asked:ResourceLoader.load_threaded_get(PATH+key+".ogg")
	asked=[]
