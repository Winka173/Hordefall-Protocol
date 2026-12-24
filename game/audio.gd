extends Node
var effects=true
var samples={}
var pool=[]
var cursor=0
var music=AudioStreamPlayer.new()
var thumps=[]
var next_thump=0
var rng=RandomNumberGenerator.new()
# Voices are capped twice: by the pools below and by copies of one sample.
const VOICES=20
const PLACES=10
const COPIES=3
const GAP=28
# One report per weapon group. Weapons sharing a group differ in pitch.
const REPORT=["pistol","rifle","shotgun","flame","shotgun","revolver","smg","rifle","revolver","heavy","sniper","shotgun","air","energy","shotgun",
	"launcher","rocket","air","energy","cryo","bow","saw","launcher","sonic","bio","rail","cryo","revolver","energy","heavy","launcher","bio","shotgun"]
const TONE=[1.,1.,1.16,1.,.97,.92,1.06,1.12,1.08,1.,1.,.87,.94,1.21,.78,1.,1.,1.23,1.,1.,1.,1.,1.18,1.,1.,1.,.8,1.13,.84,.72,.8,1.27,1.31]
const LEVEL={"pistol":-9.,"revolver":-8.,"smg":-12.5,"rifle":-10.5,"heavy":-10.5,"sniper":-7.,"shotgun":-8.,"launcher":-9.,"rocket":-8.,"energy":-12.,"rail":-8.5,"cryo":-14.,"sonic":-10.,"air":-11.,"bow":-11.,"saw":-11.,"bio":-11.,"flame":-14.}
const QUIET=["air","bow","cryo","bio","flame"]
const STEPS=["road","dirt","grass","wood","metal","water"]
# The new samples differ in loudness by up to 20 dB. This brings them level:
# rms after trim is about -30 for a shot, -34 for a hit, -22 for a reaction.
const TRIM={"el_shot_fire":5.,"el_shot_shock":0.,"el_shot_ice":5.,"el_shot_acid":6.,"el_hit_fire":11.,"el_hit_shock":-4.,"el_hit_ice":0.,"el_hit_acid":-1.,
	"re_overload":-14.,"re_steam":-4.,"re_chem":-15.,"re_shatter":-4.,"re_live":-14.,"re_brittle":-1.}
const MATTER=["fire","shock","ice","acid"]
const ANSWER={1:"re_overload",2:"re_steam",3:"re_chem",6:"re_shatter",7:"re_live",11:"re_brittle"}
# Several takes of one key: key0, key1 ... Each call draws one and bends it a little.
const TAKES={"hound_growl":2,"hound_bark":3,"hound_bite":2,"hound_pain":2,"mastiff_bark":2,"rats":2,"boar_squeal":2,"boar_grunt":2,"bear_roar":2,"bear_huff":2,
	"centi_click":2,"spider_hiss":2,"maw_gulp":2,"stag_bellow":2,"bat_screech":2,"bat_wing":2,"gore_tear":2,"gore_bone":2,"gore_limb":2,"squish":2,"sign_creak":2,"shutter":2}
# Copies at once where three of the same would blur. All others follow COPIES.
const FEW={"bear_roar":1,"stag_bellow":2,"maw_inhale":1,"boar_squeal":2,"hound_pain":2,"rats":2,"gore_tear":2,"gore_bone":2,"squish":2,"fall_metal":2,"fall_wood":2,"fall_water":2,"sting_find":1,"sting_alpha":1}
# Level of these keys when the caller names none.
const SOFT={"gore_tear":-14.,"gore_bone":-13.,"gore_limb":-17.,"squish":-15.,"fall_metal":-14.,"fall_wood":-15.,"fall_water":-14.,"hound_bite":-12.}
# What a beast (breed 10-19) mutters, and what it leaves behind instead of a human cry.
const CRY=["hound_growl","hound_growl","rats","boar_grunt","bear_huff","centi_click","spider_hiss","maw_gulp","bear_huff","bat_wing"]
const LAST_CRY={12:"squish",13:"boar_grunt",14:"bear_huff",15:"squish",16:"spider_hiss",17:"maw_gulp",19:"bat_wing"}
# A body going down on wood, metal or water, by the ground kinds in STEPS.
const FALL={3:"fall_wood",4:"fall_metal",5:"fall_water"}
var played={}
var struck_at=0
var struck_by=[0,0,0,0]
var hums=[]
var near_pools=[0.,0.,0.,0.]
var tense=AudioStreamPlayer.new()
var charge=AudioStreamPlayer.new()
# 0 calm, 1 assault or Alpha. Set by the feel module, eased here.
var danger=0.
var mood=0.
var inside=false
var tail_wait=0
var beds=[]
var peak_voices=0

func _ready():
	rng.seed=873
	for key in ["pistol","rifle","shotgun","boom","flame","click","reload","hit","hurt","pickup","spit","start","death","wreck","alarm","metal","radio","crush","howl","shock","ice","heartbeat","rasp0","rasp1",
		"tail_out","tail_in","casing","voice_hunter","voice_heavy","voice_spit","voice_caller","voice_mutant","voice_hound","die0","die1","die_heavy","die_hound","feed",
		"thud","splat","crack_ice","sizzle","planks","knock","rattle","scrape","pw_power","pw_tech","pw_heal","pw_dark","pw_slam","pw_ghost","pw_coin","loot",
		"far_horn","far_siren","far_boom","far_metal","crow","owl","amb_wind","amb_night","amb_hum","amb_water","gurgle","splash","servo","jet",
		"el_shot_fire","el_shot_shock","el_shot_ice","el_shot_acid","el_hit_fire","el_hit_shock","el_hit_ice","el_hit_acid","hum_fire","hum_shock","hum_ice","hum_acid","dash","last","kill","alpha_hit",
		"re_overload","re_steam","re_chem","re_shatter","re_live","re_brittle","find0","find1","find2","find3",
			"spider_web","maw_inhale","fall_metal","fall_wood","fall_water","amb_generator","amb_wires","amb_tin","far_pack","far_moan","far_box","far_press","far_monitor","far_tannoy",
			"far_hull","far_branch","far_door","far_stones","far_buoy","far_knocks","sting_find","sting_alpha"]:
		samples[key]=load("res://sounds/"+key+".wav")
	for key in LEVEL:
		if key!="flame":samples["gun_"+key]=load("res://sounds/gun_"+key+".wav")
	for key in STEPS:
		for i in 2:samples["step_"+key+str(i)]=load("res://sounds/step_%s%d.wav"%[key,i])
	for key in TAKES:
		for i in TAKES[key]:samples[key+str(i)]=load("res://sounds/%s%d.wav"%[key,i])
		samples[key]=samples[key+"0"]
	mixer()
	for i in VOICES:
		var voice=AudioStreamPlayer.new()
		voice.bus="World"
		pool.append(voice)
		add_child(voice)
	for i in PLACES:
		var src=AudioStreamPlayer2D.new()
		src.max_distance=1550
		src.panning_strength=1.36
		src.bus="World"
		spatial.append(src)
		add_child(src)
	for i in 3:
		var thump=AudioStreamPlayer.new()
		thump.stream=preload("res://sounds/pressure.wav")
		add_child(thump)
		thumps.append(thump)
	for i in 2:
		var bed=AudioStreamPlayer.new()
		bed.volume_db=-60.
		add_child(bed)
		beds.append(bed)
	for row in [[music,preload("res://sounds/drift.wav"),-12.],[tense,preload("res://sounds/score_tense.wav"),-60.],[charge,preload("res://sounds/score_drive.wav"),-60.]]:
		add_child(row[0])
		row[0].stream=row[1]
		loop(row[1])
		row[0].volume_db=row[2]
	for i in 4:
		var hum=AudioStreamPlayer.new()
		hum.bus="World"
		hum.volume_db=-60.
		hum.stream=samples["hum_"+MATTER[i]]
		loop(hum.stream)
		add_child(hum)
		hums.append(hum)
	song(true)

func loop(stream):
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=stream.get_length()*stream.mix_rate

# Room colour sits on the World bus. A limiter keeps a stacked blast from clipping.
func mixer():
	if AudioServer.get_bus_index("World")>=0:return
	AudioServer.add_bus()
	var bus=AudioServer.bus_count-1
	AudioServer.set_bus_name(bus,"World")
	var damp=AudioEffectLowPassFilter.new()
	damp.cutoff_hz=4700.
	AudioServer.add_bus_effect(bus,damp)
	var walls=AudioEffectReverb.new()
	walls.room_size=.22
	walls.damping=.62
	walls.wet=.2
	walls.dry=.94
	AudioServer.add_bus_effect(bus,walls)
	var limit=AudioEffectHardLimiter.new()
	limit.ceiling_db=-.6
	limit.release=.12
	AudioServer.add_bus_effect(0,limit)
	for i in 2:AudioServer.set_bus_effect_enabled(bus,i,false)

func room(value):
	if value==inside:return
	inside=value
	var bus=AudioServer.get_bus_index("World")
	for i in 2:AudioServer.set_bus_effect_enabled(bus,i,value)

func song(on):
	for part in [music,tense,charge]:
		if on and not part.playing:part.play()
		elif not on:part.stop()

func settings(fx,score):
	effects=fx
	if not fx:
		for voice in pool+spatial+thumps+beds+hums:voice.stop()
	song(score)

# Refuse copies in the same instant and more than a few at once.
func allow(key):
	var now=Time.get_ticks_msec()
	var row=played.get(key,[])
	while row and now-row[0]>int(samples[key].get_length()*1000.):row.pop_front()
	if row and now-row[-1]<GAP or row.size()>=FEW.get(key,COPIES+3*int(key.begins_with("gun_") or key in ["alarm","howl","heartbeat"])):return false
	row.append(now)
	played[key]=row
	return true

func take(key):return samples[key+str(rng.randi()%TAKES[key])] if TAKES.has(key) else samples[key]

func voice(list,at):
	for i in list.size():
		var pick=(at+i)%list.size()
		if not list[pick].playing:return pick
	return at

func busy():
	var total=0
	for v in pool+spatial+thumps+beds+hums+[music,tense,charge]:total+=int(v.playing)
	peak_voices=maxi(peak_voices,total)
	return total

func play(key,db=null,pitch=1.,exact=false):
	if not effects or not allow(key):return
	cursor=voice(pool,cursor)
	var out=pool[cursor]
	cursor=(cursor+1)%pool.size()
	out.stream=take(key)
	out.pitch_scale=pitch if exact else rng.randf_range(.91,1.08)*pitch
	out.volume_db=-14 if key in ["flame","hit","spit","crush","metal","ice","radio"] else -7
	if key=="boom":out.volume_db=-12.
	if SOFT.has(key):out.volume_db=SOFT[key]
	if db!=null:out.volume_db=db
	out.volume_db+=TRIM.get(key,0.)
	out.play()

# An element landing on a body. A whole pack touched at once is one sound.
func touch(e,offset):
	var now=Time.get_ticks_msec()
	if now<struck_at or now<struck_by[e]:return
	struck_at=now+60
	struck_by[e]=now+140
	var key="el_hit_"+MATTER[e]
	warning(key,offset,-17.+TRIM[key]-.3*offset.length(),rng.randf_range(.88,1.14))

# A round in an Alpha is deep and dull, so the ear knows it from the pack.
# A hound that takes a heavy round yelps, at most one in the pack at a time.
var alpha_at=0
var yelp_at=0
func landed(z,amount,critical,offset):
	var now=Time.get_ticks_msec()
	if z.breed in [10,11] and z.health>0 and now>=yelp_at and (critical or amount>z.vitality*.2):
		yelp_at=now+900
		warning("hound_pain",offset,-15.-.3*offset.length(),1. if z.breed==10 else .68)
	if z.kind!=7 or now<alpha_at:return
	alpha_at=now+90
	warning("alpha_hit",offset,-15.+minf(5.,amount*.035)+(3. if critical else 0.),1.22-minf(.42,amount*.003))

# Kills in quick succession climb a scale. The first one is quiet.
const SCALE=[1.,1.122,1.26,1.335,1.498,1.682,1.888,2.]
var felled_at=0
func felled(n,big):
	var now=Time.get_ticks_msec()
	if now<felled_at and not big:return
	felled_at=now+65
	play("kill",(-13. if big else -21.+minf(5.,n*.6)),.62 if big else SCALE[mini(n-1,7)],true)

# Two elements answering each other. Hits step back for a moment.
func answer(key):
	play(ANSWER[key],-1.)
	struck_at=Time.get_ticks_msec()+220

# Pick up: 0 plain, 1 good, 2 rare, 3 gold. More notes, longer, a little louder.
func found(rank):
	play("find%d"%clampi(rank,0,3),-15.+1.5*clampi(rank,0,3),1.)
	if rank>=3:sting("sting_find",-13.)

# A few bars that belong to one moment. The score steps back for them.
func sting(key,db):
	play(key,db,1.,true)
	duck=maxf(duck,1.1)

# How much of each element lies near the hero, 0 to 1. Called while it does.
func ground(levels):near_pools=levels

func _process(dt):
	for i in hums.size():
		var want=[-24.,-26.,-21.,-18.][i]+linear_to_db(near_pools[i]) if near_pools[i]>.02 and effects else -60.
		var hum=hums[i]
		if want<=-55. and not hum.playing:continue
		if not hum.playing:hum.play()
		hum.volume_db=move_toward(hum.volume_db,want-(4. if duck>0. else 0.),dt*45.)
		if want<=-55. and hum.volume_db<-55.:hum.stop()
	near_pools=[0.,0.,0.,0.]

# The report, its bass weight and the space it returns from.
func gun(id):
	if not effects:return
	var group=REPORT[id]
	if group=="flame":
		play("flame")
		return
	play("gun_"+group,LEVEL[group],TONE[id])
	var now=Time.get_ticks_msec()
	if group in QUIET or now<tail_wait:return
	var big=group in ["sniper","shotgun","revolver","rocket","rail","launcher"]
	tail_wait=now+(160 if inside else (260 if big else 420))
	play("tail_in" if inside else "tail_out",-15. if inside else (-17. if big else -23.),1. if big else 1.18)

func step(ground,heavy=false):
	play("step_%s%d"%[STEPS[ground],rng.randi_range(0,1)],(-25. if heavy else -20.)+[0.,1.,1.,2.,3.,3.][ground])

func impact(offset,weight):
	if not effects:return
	var out=thumps[next_thump]
	next_thump=(next_thump+1)%thumps.size()
	out.pitch_scale=1.18-weight*.29+rng.randf_range(-.04,.04)
	out.volume_db=-13.+weight*9.
	out.play()
	duck=maxf(duck,.83)
	warning("metal",offset,-25.+weight*4.,.65)

func _exit_tree():
	song(false)
	for out in pool+spatial+thumps+beds+hums:out.stop()

var spatial=[]
var index=0
var duck=0.
var pulse=0.
var beat=.88
func warning(key,offset,db=null,pitch=1.):
	if not effects or not allow(key):return
	index=voice(spatial,index)
	var src=spatial[index]
	index=(index+1)%spatial.size()
	src.position=get_viewport().get_visible_rect().size*.5+(offset*Vector2(72,60)).limit_length(660)
	src.stream=take(key)
	src.volume_db=SOFT.get(key,-8.) if db==null else db
	src.pitch_scale=pitch*(rng.randf_range(.94,1.07) if TAKES.has(key) else 1.)
	src.play()

# Two crossfading loops. A bed fades out before it takes another sample.
func ambient(slot,key,db,dt):
	var bed=beds[slot]
	var stream=samples.get(key)
	if bed.stream!=stream:
		bed.volume_db=move_toward(bed.volume_db,-60.,dt*30.)
		if bed.volume_db>-55. and bed.playing:return
		bed.stop()
		bed.stream=stream
		bed.volume_db=-54.
	if not stream or not effects:return
	if not bed.playing:
		if stream.loop_mode==AudioStreamWAV.LOOP_DISABLED:loop(stream)
		bed.play()
	bed.volume_db=move_toward(bed.volume_db,db-(4. if duck>0. else 0.),dt*18.)

var boss_here=false
func mix_threat(dt,count,boss,health=120.,night=false):
	if boss and not boss_here:sting("sting_alpha",-10.)
	boss_here=boss
	duck=maxf(0,duck-dt)
	var pressure=1. if boss else clampf((count-4)*.052,0,1)
	music.volume_db=move_toward(music.volume_db,-14+4*pressure-(7 if duck>0 else 0),dt*23)
	music.pitch_scale=move_toward(music.pitch_scale,(.84 if night else .93)+.072*pressure,.048*dt)
	# Layers rise fast and settle slowly. They follow the pitch of the main track.
	mood=move_toward(mood,danger,dt*(.42 if danger>mood else .085))
	tense.volume_db=linear_to_db(maxf(.001,smoothstep(.12,.55,mood)*.36))-(5. if duck>0. else 0.)
	charge.volume_db=linear_to_db(maxf(.001,smoothstep(.5,.95,mood)*.17))-(6. if duck>0. else 0.)
	tense.pitch_scale=music.pitch_scale
	charge.pitch_scale=music.pitch_scale
	pulse-=dt
	if health<=40. and pulse<=0.:
		var urgency=clampf((40.-health)/40.,0.,1.)
		pulse=.88-.37*urgency
		beat=pulse
		warning("heartbeat",Vector2.ZERO,-18.+urgency*6.,1.+urgency*.1)
	elif music.playing and pressure>.47 and pulse<=0:
		pulse=.78-.31*pressure
		warning("boom",Vector2.ZERO,-32+pressure*5,.55)

