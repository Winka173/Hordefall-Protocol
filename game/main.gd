extends Node3D
const Actor=preload("res://actor.gd")
const Scenery=preload("res://scenery.gd")
const Geo=preload("res://geometry.gd")
var camera=Camera3D.new()
var player
var arena
var level
var lamp=SpotLight3D.new()

func setup():
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=13.9
	camera.near=.1
	camera.far=76
	camera.position=Vector3(0,23,27)
	camera.look_at(Vector3(0,.85,0))
	camera.current=true

func make_actor(type,p):
	var actor=Actor.new()
	level.add_child(actor)
	actor.create(type)
	actor.position=Vector3(p.x,0,p.y)
	return actor

const Sound=preload("res://audio.gd")
const Hud=preload("res://hud.gd")
const Story=preload("res://story.gd")
const Arms=preload("res://weapons.gd")
const Flight=preload("res://flight.gd")
const GUNS=Arms.NAMES
const CAPACITY=Arms.CAP
const RATE=Arms.DELAY
const DAMAGE=Arms.DAMAGE
const KIT=["CLEATS","CERAMIC PLATE","CATCH GLOVE","SLING","GAS MASK","HEADLAMP","SAFETY VEST","MED PACK","STOPWATCH","SHOCK SLEEVE"]
const KIT_INFO=["Resist pulls","Block one hit per sector","Recover thrown parts","Stowed guns reload","Ignore poison","Extra light after dark","Faster ally fire","More healing","More frequent dashes","Stun attackers"]
const CHARACTERS=["PILOT","MECHANIC","MEDIC","FIREFIGHTER","HUNTER","DRIVER","COURIER","SCIENTIST","BRAWLER","HANDLER","CARRIER"]
const PERKS=["Rifle and two spare charges","Nail gun and a free turret","Extra healing per pickup","Flame gun and fire resistance","Recall bow and extra criticals","Double scrap from blast kills","Faster movement","Every new graft starts at rank 2","Dash through enemies to hit","A loyal dog fights beside you","Lose health to fire faster"]
const TOOL_NAMES=["GRENADE","MOLOTOV","CLAYMORE","FLARE","DECOY","EXTINGUISHER","BARRICADE","TURRET","HAMMER","CHAINSAW"]
var story=Story.new()
var story_mode=false
var story_entry=false
var tools=3
var tool=0
var pilot=0
var gear=-1
var armor=0
var hud_arrival=0.
var dash_dust=0.
var dash_time=0.
var dash_wait=0.
var dash_dir=Vector2.ZERO
var selected=0
var shake_setting=1
var blood=2
var vibration=true
var left_handed=false
var fixed_sticks=false
var stick_scale=1.
var zone_dead=.14
var aim_assist=1
var stick_opacity=1.
var last_walk=Vector2.ZERO
var reduced=false
var tool_wait=0.
var combo=0
var last_kill=-5.
var locked_target
var burst_left=0
var heat=0.
var stowed=0.
var incidents=[]
var flares=[]
var traps=[]
var effect_batches={}
var smoke_timer=0.
var option_origin="menu"
var message_time=0.
var message=""
var reward_time=0.
var mode="classic"
var run_seed=0
var high_combo=0
var achievements=[]
var bestiary=[]
var recovered=[]
var unlocked=[]
var chosen_page=0
var shop_item=0
const Supply=preload("res://supply.gd")
var supply=Supply.new()
var records={}
var mastery={}
var insured=-1
var finds=[]
var album=[]
var profile=0
var defaults={}
var language=0
var text_scale=1.
var stick_offset=[Vector2.ZERO,Vector2.ZERO]
var captions=true
var pad_dead=.21
var binding=-1
const KEY_NAMES=["UP","DOWN","LEFT","RIGHT","RELOAD","SEARCH","DASH","TOOL","LOG","SLOT","ARMORY","SWITCH","THROW"]
const KEY_DEFAULT=[KEY_W,KEY_S,KEY_A,KEY_D,KEY_R,KEY_E,KEY_SHIFT,KEY_G,KEY_TAB,KEY_F,KEY_C,KEY_Q,KEY_SPACE]
var binds=KEY_DEFAULT.duplicate()
var throw_id=-1
var throw_origin=Vector2.ZERO
var throw_vec=Vector2.ZERO
var three_pause=true
var barrel_safe=true
var run_time_total=0.
var chosen_seed=0
const Field=preload("res://field.gd")
var fx_field=Field.new()
var death_reason=""
var hazard=Vector2.ZERO
var known={}
var perks=[]
var spare=0
var pending_part=-1
var pending_drop=[]
var previous_state="play"
var buddy
var hound
var bite_wait=0.
var last_hurt=0.
var player_target=Vector2.ZERO
var streak_time=0.
var last_frame=0.
const Pyro=preload("res://pyro.gd")
var pyro=Pyro.new()
const GunFX=preload("res://gun_fx.gd")
const Feral=preload("res://feral.gd")
var training_pack=false
var gun_fx
var inventory_open=false
var carry=0.
const Convoy=preload("res://convoy.gd")
var convoy=Convoy.new()
var practice=-2
var world_limit=16.9
var slide=Vector2.ZERO
var screen_mode=0
var slow_time=0.
var frame_limit=60
var endless_cycle=0
var previous_weapon=-1
var dark_time=0.
var current_boss
var preview_index=0
var active_sounds=[]
var grace=0.
const MISSION=["KILL THEM ALL","CLEAR THE PUMPS","KILL THEM ALL","KILL THEM ALL","LIGHTS OUT","HOLD YOUR GROUND","BREAK THE HORDE","KILL THE BUTCHER"]
const TOTAL=[24,36,60,92,48,26,76,1]
const Adapt=preload("res://adaptation.gd")
const PARTS=["SPARE ARM","SCREAMER","MARROW","BILE SAC","MEDKIT","HUNTER EYE","SECOND HEART","TENDON","FANG","LUNG","SPINE","NERVE","CHITIN PLATE","PARASITE CORE","FLAME GLAND","VOLATILE ORGAN","FROST ORGAN","REGEN TISSUE","ADRENAL GLAND","ALPHA BRAIN"]
const TRAITS=["Shoots and reloads faster","Shots pierce extra targets","Increases damage","Hits splash acid","Restore health","Higher critical chance","Regen after kills","Ricochet shots","Bleeding rounds","Knockback on reload","Bone fragments","Chain lightning","Resists incoming damage","Toxic rounds","Incendiary rounds","Critical blasts","Slows targets","Passive healing","Fire faster after a kill","Kills shorten cooldowns"]
const TINT=["ab69c5","c64a36","ecc152","9fd845","ed5543","7dbce9","da3529","ddb780","e7d7bd","d994b1","f7eabc","5ccace","bb9b72","c0ad43","ff763c","e15232","8bd5df","adcd8a","e19562","bf83b6"]
var sound=Sound.new()
var hud=Hud.new()
var state="menu"
var room=0
var kills=0
var scrap=0
var best=0
var score=0
var ammo=CAPACITY.duplicate()
var gun=1
var primary=1
var parts=[]
var ranks=[]
var firing=false
var aim=Vector2(.8,-.6)
var walking=Vector2.ZERO
var move_id=-1
var aim_id=-1
var move_base=Vector2.ZERO
var aim_base=Vector2.ZERO
var touch=preload("res://touch.gd").new()
var stick=Vector2.ZERO
var cross=Vector2.ZERO
var mobile=OS.has_feature("mobile")
var controller=false
var mouse_mode=true
var enemies=[]
var fallen=[]
var drops=[]
var pools=[]
var sparks=[]
var numbers=[]
var pending=0
var timer=0.0
var spawn_wait=0.0
var reload_time=0.0
var shot_time=0.0
var hurt=0.0
var shake=0.0
var banner=0.0
var toast=0.0
var note=""
var detail=""
var part_icon=-1
var lamp_fill=OmniLight3D.new()
var flash_light=OmniLight3D.new()
var run_time=0.0
var saved={}
var expedition_saved={}
const Operation=preload("res://operation.gd")
const Interface=preload("res://interface.gd")
var op=Operation.new()
const LastHits=preload("res://last_hits.gd")
var last_hits=LastHits.new()
var desk=Interface.new()
var account=Operation.account()
var job=0
var danger=0
var condition=0
var launching=false
const Expedition=preload("res://expedition.gd")
var expedition=Expedition.new()
var setting_fx=true
var setting_music=true
var selections=[]
var focus=0
var drill=preload("res://drill.gd").new()
var preview=false
var visual_cache={}

func _ready():
	setup()
	add_child(sound)
	add_child(hud)
	hud.game=self
	for light in [lamp,lamp_fill,flash_light]:add_child(light)
	lamp.spot_range=14
	lamp.spot_angle=23
	lamp.spot_attenuation=.65
	lamp.light_color=Color("ffe7ba")
	lamp.light_energy=2.15
	lamp_fill.omni_range=3.85
	lamp_fill.light_energy=.54
	lamp_fill.light_color=Color("ffeab6")
	flash_light.light_color=Color("ffb041")
	flash_light.omni_range=3.5
	flash_light.light_energy=0
	for key in OPTIONS:defaults[key]=get(key)
	defaults=defaults.duplicate(true)
	Input.joy_connection_changed.connect(pad_changed)
	if not preview:
		import_legacy_profiles()
		var selector=ConfigFile.new()
		if selector.load("user://active.cfg")==OK:profile=clampi(selector.get_value("slot","index",0),0,2)
	read_save()
	menu()
	if OS.is_debug_build() and "--frames" in OS.get_cmdline_user_args():
		frames()

const OPTIONS=["setting_fx","setting_music","shake_setting","blood","vibration","left_handed","fixed_sticks","stick_scale","stick_opacity","zone_dead","aim_assist","reduced","frame_limit","pilot","tool","achievements","bestiary","recovered","unlocked","high_combo","mastery","records","album","finds","insured","language","text_scale","stick_offset","captions","pad_dead","binds","three_pause","barrel_safe"]
func pad_changed(_id,connected):
	if not connected and controller:
		controller=false
		release_controls()
		if state=="play":pause()

func file_for(name):
	return name+".cfg" if profile==0 else name+str(profile+1)+".cfg"

func change_profile():
	profile=(profile+1)%3
	best=0
	saved={}
	expedition_saved={}
	account=Operation.account()
	desk=Interface.new()
	job=0
	danger=0
	condition=0
	var clean=defaults.duplicate(true)
	for key in clean:set(key,clean[key])
	chosen_seed=0
	if not preview:
		var selector=ConfigFile.new()
		selector.set_value("slot","index",profile)
		selector.save("user://active.cfg")
	read_save()
	apply_options()

func read_save():
	if preview:return
	var cfg=ConfigFile.new()
	if cfg.load("user://"+file_for("player"))!=OK and cfg.load("user://"+file_for("backup"))!=OK:return
	best=cfg.get_value("profile","best",0)
	setting_fx=cfg.get_value("profile","effects",true)
	setting_music=cfg.get_value("profile","music",true)
	account.merge(cfg.get_value("profile","account",{}),true)
	expedition_saved=cfg.get_value("profile","expedition",{})
	saved=cfg.get_value("profile","run",{})
	for key in OPTIONS:
		if cfg.has_section_key("options",key):set(key,cfg.get_value("options",key))
	# Older profiles stored assist as a boolean.
	aim_assist=clampi(int(aim_assist),0,2)
	stick_opacity=clampf(stick_opacity,.4,1.)
	apply_options()

func apply_options():
	sound.settings(setting_fx,setting_music)
	Engine.max_fps=frame_limit
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED if reduced else Viewport.MSAA_2X
	# Limit fill rate on high-density phones, keeping touch and HUD at native resolution.
	var height=maxi(DisplayServer.window_get_size().y,1)
	get_viewport().scaling_3d_scale=clampf(756./height,.625,1.) if reduced and mobile else 1.

func save_game():
	if preview or drill.profile:return
	var cfg=ConfigFile.new()
	cfg.set_value("profile","best",best)
	cfg.set_value("profile","run",saved)
	cfg.set_value("profile","expedition",expedition_saved)
	cfg.set_value("profile","account",account)
	for key in OPTIONS:cfg.set_value("options",key,get(key))
	if cfg.save("user://"+file_for("pending"))!=OK:return
	var folder=DirAccess.open("user://")
	if folder.file_exists(file_for("player")):
		if folder.file_exists(file_for("backup")):folder.remove(file_for("backup"))
		if folder.rename(file_for("player"),file_for("backup"))!=OK:return
	if folder.rename(file_for("pending"),file_for("player"))!=OK:push_error("Unable to commit checkpoint")

func checkpoint():
	if drill.profile:return
	if mode=="hardcore":
		save_game()
		return
	var snapshot={"room":room,"health":player.health,"primary":primary,"parts":parts.duplicate(),"ranks":ranks.duplicate(),"kills":kills,"scrap":scrap,"score":score,"mode":mode,"tools":tools,"pilot":pilot,"gear":gear,"armor":armor,"tool":tool,"seed":run_seed,"cycle":endless_cycle,"position":flat(player),"ammo":ammo.duplicate(),"supply":supply.record(),"elapsed":run_time_total}
	snapshot.recent_hits=last_hits.hits.duplicate(true)
	if story_mode:
		story.save_into(snapshot)
		convoy.save_into(snapshot)
		snapshot.merge(arena.wreckage.export_state())
		snapshot["hazards"]=fx_field.pack()
		snapshot["terrain"]=arena.terrain.pack()
	if mode=="expedition":
		expedition.save_into(self,snapshot)
		if op.enabled:op.save_into(self,snapshot)
		expedition_saved=snapshot
	else:saved=snapshot
	save_game()

var title_time=0.

func menu():
	title_time=0.
	if drill.profile:drill.leave(self)
	op=Operation.new()
	launching=false
	state="menu"
	story_mode=false
	mode="classic"
	story.craft=null
	story.district=null
	room=0
	load_level()
	player.rotation.y=-.899
	player.equip(1,[0,3])
	for pos in [Vector2(-4,-2),Vector2(-2.4,-3.1),Vector2(1.58,-1.22),Vector2(3.16,-2.46),Vector2(-1.42,-2),Vector2(-.18,-3.5)]:
		spawn(1+enemies.size(),pos)
	focus=0
	release_controls()
	camera.position=Vector3(-1.53,12,31)
	camera.look_at(Vector3(-1.53,1.37,0))
	camera.size=4.3
	if not preview:prepare_materials()
	banner=0

func start(resume=false,kind="classic"):
	practice=-2
	op=Operation.new()
	var data=(expedition_saved if kind=="expedition" else saved) if resume else {}
	expedition=Expedition.new()
	expedition.restoring=resume and kind=="expedition"
	supply=Supply.new()
	supply.restore(data.get("supply",{}))
	run_time_total=data.get("elapsed",0.)
	mode=data.get("mode",kind)
	story_mode=mode in ["story","expedition"]
	story_entry=story_mode and not resume
	run_seed=data.get("seed",int(Time.get_unix_time_from_system()/86400) if mode=="daily" else randi_range(10000,99999))
	if chosen_seed and not resume and mode in ["classic","expedition"]:run_seed=chosen_seed
	seed(run_seed)
	story.reset(data)
	pilot=data.get("pilot",pilot)
	if mode=="expedition":op.setup(self,data)
	launching=false
	tools=data.get("tools",6 if pilot==1 else 3)
	tool=data.get("tool",7 if pilot==1 else tool)
	gear=data.get("gear",-1)
	armor=data.get("armor",0)
	endless_cycle=data.get("cycle",0)
	room=data.get("room",0)
	primary=data.get("primary",[1,17,1,3,20,4,6,18,23,7,24][pilot])
	if not resume and insured>0 and mode in ["classic","story","endless"]:
		primary=insured
		insured=-1
	parts=data.get("parts",[]).duplicate()
	ranks=data.get("ranks",[]).duplicate()
	scrap=data.get("scrap",0)
	score=data.get("score",0)
	kills=data.get("kills",0)
	if op.enabled and not resume:
		primary=op.build.START[job]
		if desk.weapon>0 and desk.weapon in desk.Research.options(account,job,false):primary=desk.weapon
		tool=desk.utility if desk.utility in desk.Research.options(account,job,true) else 0
		op.s.utility=tool
		armor=int(job==4)
		tools=1 if condition==4 else 3
	if op.enabled and not resume:op.Rules.setup(self)
	begin(data.get("health",120))
	if resume:
		last_hits.reset(data.get("recent_hits",[]))
		var old_ammo=data.get("ammo",[])
		for i in mini(old_ammo.size(),CAPACITY.size()):ammo[i]=clampi(old_ammo[i],0,CAPACITY[i])
		if story_mode:
			arena.terrain.restore(data.get("terrain",null))
			convoy.restore(self,data)
			if op.enabled:op.front.make(self,data.protocol.get("field_sites",{}))
			arena.wreckage.restore(self,data)
			player.position=surface(resolve(data.get("position",Vector2.ZERO),.34))
			story.restore(self,data)
			fx_field.unpack(self,data.get("hazards",{}))
			if mode=="expedition":expedition.restore(self,data)
			if op.enabled:op.restore(self,data)
			track(0)
	if mode not in ["range","expedition"] and not preview:checkpoint()

func begin(hp):
	last_hits.reset()
	training_pack=false
	selected=0
	dash_wait=0
	dash_time=0
	tool_wait=0
	heat=0
	combo=0
	message_time=0
	pending_part=-1
	pending_drop=[]
	burst_left=0
	current_boss=null
	dark_time=0.
	locked_target=null
	previous_weapon=-1
	slow_time=0.
	buddy=null
	last_kill=-5.
	death_reason=""
	if gear==1:armor=1
	load_level()
	state="play"
	timer=0
	spawn_wait=0
	pending=TOTAL[room]
	ammo=CAPACITY.duplicate()
	gun=primary
	player.health=hp
	player.equip(gun,parts)
	shot_time=0
	reload_time=0
	hurt=0
	shake=0
	toast=0
	banner=1.67
	run_time=0
	focus=0
	release_controls()
	if pilot==9:
		buddy=make_actor(8,Vector2(-1,1))
		hound=preload("res://companion.gd").new(3)
		bite_wait=0.
	if story_mode:
		banner=0
		story.setup(self,story_entry)
		story_entry=false
		return
	if mode=="range":
		primary=16
		gun=16
		player.equip(gun,parts)
		pending=0
		banner=0
		for i in 5:spawn(i+1,Vector2(-4.65+i*1.06,-4.49+(i%2)*.65))
		tools=99
		return
	if room==7 or mode=="boss":spawn(7,Vector2(0,-7))
	spawn_pack(10+room)
	if room<4 or room==6:pending-=enemies.size()
	if room==5: disc(Vector2.ZERO,4.65,"b6ff45",.24)
	sound.play("start")

func refresh_outfit():
	preload("res://mastery.gd").equip(self)
	player.equip(gun,parts)

func load_level():
	hud_arrival=0.
	shake=0.
	walkable.clear()
	origin=Vector2i(99,99)
	if level:level.queue_free()
	for list in [enemies,fallen,drops,pools,sparks,numbers,incidents,flares,traps,effect_batches]:list.clear()
	level=Node3D.new()
	add_child(level)
	pyro=Pyro.new()
	pyro.setup(self)
	gun_fx=GunFX.new()
	gun_fx.setup(self)
	fx_field=Field.new()
	fx_field.region=story.zone if story_mode else -1
	arena=Scenery.new()
	level.add_child(arena)
	var map_id=story.zone if story_mode else (practice if mode=="range" else -1)
	world_limit=23.6 if map_id in [4,11] else 16.9
	if op.enabled:
		arena.layout_seed=run_seed+room*1301+op.s.map*13
		if op.s.version>=2:
			arena.region=op.s.map
			arena.layout_version=op.s.version
			arena.blackout=op.Rules.active(op.s,op.Rules.DARK)
			arena.half_length=54. if op.s.map==29 else 42.
			world_limit=arena.half_length+(7. if arena.layout_version>=4 else 1.)
	arena.generate(room,map_id)
	convoy=Convoy.new()
	convoy.setup(self,map_id)
	player=make_actor(0,Vector2.ZERO)
	preload("res://mastery.gd").equip(self)
	aim=Vector2(.787,-.617)
	player.rotation.y=atan2(aim.x,aim.y)
	lamp.visible=state!="menu"
	lamp_fill.visible=lamp.visible
	flash_light.light_energy=0
	camera.position=Vector3(0,23,27)
	camera.size=14.3
	camera.look_at(Vector3(0,.85,0))
	track(0)

func spawn(kind,p,variant=-1,directed=false,boss_id=-1):
	# Expedition owns every reinforcement, including summons and scripted events.
	if mode=="expedition" and not directed:return
	if variant<0 and state=="play" and mode!="range" and kind in [1,2,3,4,5,6] and room>=1 and randf()<(.21 if story_mode else .13):
		variant=randi_range(21,mini(28,22+room*2))
	if variant>=21:kind=Feral.BASE[variant-21]
	var enemy=make_actor(kind,resolve(p,.46))
	enemy.rotation.y=atan2(-p.x,-p.y)
	enemy.health=[0,44,65,35,54,62,164,1980,29][kind]+room*2
	enemy.cooldown=randf_range(.5,2.5)
	enemy.variant_timer=randf_range(1.15,3.07)
	if variant>=21:
		enemy.costume(variant)
		enemy.health=Feral.HP[variant-21]+room*2
		if not variant in bestiary:bestiary.append(variant)
	elif kind==7:
		current_boss=enemy
		var archetype=mini(9,story.zone-1) if story_mode else (room if mode=="boss" else 0)
		enemy.alpha(op.threat.SKINS[boss_id if boss_id>=0 else op.s.boss] if op.enabled else maxi(0,archetype))
		if op.enabled:
			var alpha_id=boss_id if boss_id>=0 else op.s.boss
			preload("res://alpha_rig.gd").attach(enemy,alpha_id)
			preload("res://art/headgear.gd").infected(enemy,alpha_id,true)
		if story_mode:enemy.health=1980 if room==7 else 298+room*122
		elif mode=="boss":enemy.health=600+room*180
	elif kind!=8 and state=="play" and mode!="range":
		if variant>0 or (variant<0 and randf()<(.48 if story_mode else .16)):
			enemy.costume(variant if variant>0 else randi_range(1,mini(20,room*4+5)))
			if enemy.mutation==4:enemy.crippled=true
			if enemy.mutation==9:enemy.torso.rotation.x=1.42
		if not enemy.mutation in bestiary:bestiary.append(enemy.mutation)
	if endless_cycle>0 or mode=="hardcore":
		enemy.health=roundi(enemy.health*(1.25 if mode=="hardcore" else 1.+.24*endless_cycle))
		enemy.stride*=1.+minf(.41,.061*endless_cycle)
	enemy.vitality=enemy.health
	enemies.append(enemy)

func spawn_pack(count):
	for i in count:
		var a=TAU*(i+randf_range(-.29,.29))/count
		var pos=Vector2.from_angle(a)*randf_range(6.1,11.8)
		spawn(8 if room>=2 and i%7==0 else randi_range(1,5 if room<2 else 6),pos)

func release_controls():
	touch.reset(self)
	locked_target=null
	last_walk=Vector2.ZERO
	walking=Vector2.ZERO
	throw_id=-1
	throw_vec=Vector2.ZERO
	binding=-1
	burst_left=0
	move_id=-1
	aim_id=-1
	stick=Vector2.ZERO
	cross=Vector2.ZERO
	firing=false

func pause():
	if loading_action:return
	if state=="departure":
		op.departure.finish(self)
		return
	if desk.back(self):return
	if state=="relic":
		story.relics.select(self,-1)
		return
	if state=="touch_layout":
		choice("close_layout")
		return
	if state in ["advanced","keys","credits"]:
		choice("settings")
		return
	if state in ["options","modes","journal","armory","parts"]:
		choice("back")
		return
	if state=="play":
		if convoy.motor:
			convoy.motor.stop()
			convoy.bombing.stop()
		if story_mode and not preview:checkpoint()
		state="pause"
		focus=0
		release_controls()
	elif state=="pause":
		state="play"
		release_controls()

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		if state=="play" and not preview:pause()
		elif state=="touch_layout":touch.reset(self)
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		pause()

var loading_action=""

func choice(action):
	if loading_action:return
	sound.play("click")
	if mobile and not preview and (action in ["deploy","practice_build","mode_range","continue"] or (action=="hq" and not expedition_saved.is_empty())):
		loading_action=action
		hud.actions.clear()
		hud.queue_redraw()
		await RenderingServer.frame_post_draw
		if not is_inside_tree():return
		await get_tree().process_frame
		loading_action=""
		hud.queue_redraw()
	if desk.choose(self,action):return
	if state=="relic":
		if action.begins_with("digit_"):story.relics.change_digit(int(action.right(1)))
		elif action.begins_with("take_"):story.relics.select(self,int(action.right(1)))
		elif action=="leave":story.relics.select(self,-1)
		return
	if state=="shop" and supply.choice(self,action):return
	match action:
		"start":start(false,"story")
		"expedition":start(not expedition_saved.is_empty(),"expedition")
		"retry":start(false,mode)
		"loop":
			if state=="victory" and mode!="expedition":
				mode="endless"
				story_mode=false
				next_sector(0)
		"continue":start(true)
		"pause":pause()
		"menu":menu()
		"quit":get_tree().quit()
		"music","effects":
			if action=="music":setting_music=!setting_music
			else:setting_fx=!setting_fx
			sound.settings(setting_fx,setting_music)
			save_game()
		"switch":switch_gun()
		"reload":reload()
		"throw":throw_part()
		"next":
			if story_mode and Story.PATHS[room+1].size()>1:
				state="route"
				focus=0
			else:next_sector(0)
		"heal":
			if scrap>=12 and player.health<120:
				scrap-=12
				player.health=minf(120,player.health+45)
				sound.play("pickup")
		"weapon":
			primary=primary%(GUNS.size()-1)+1
			gun=primary
			player.equip(gun,parts)
		_:extra_choice(action)

func _input(e):
	if not hud.game or loading_action:return
	if binding>=0 and e is InputEventKey and e.pressed and not e.is_echo():
		if e.keycode!=KEY_ESCAPE:
			var duplicate=binds.find(e.keycode)
			if duplicate>=0:binds[duplicate]=binds[binding]
			binds[binding]=e.keycode
			save_game()
		binding=-1
		return
	if state in ["flight","evac","departure"] and ((e is InputEventKey and e.keycode in [KEY_ENTER,KEY_ESCAPE,KEY_SPACE]) or (e is InputEventJoypadButton and e.button_index in [JOY_BUTTON_A,JOY_BUTTON_START])):
		if e.pressed:choice("skip")
		return
	if e is InputEventKey or e is InputEventJoypadButton:
		if not e.pressed or e.is_echo():return
		var pad=e is InputEventJoypadButton
		controller=pad
		var key=e.button_index if pad else e.keycode
		if (pad and (key==JOY_BUTTON_START or (key==JOY_BUTTON_B and state!="play"))) or (not pad and key==KEY_ESCAPE):
			pause()
			return
		if state!="play":
			var actions=hud.actions
			if actions.is_empty():return
			if key in ([JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_RIGHT] if pad else [KEY_DOWN,KEY_RIGHT,KEY_S]):
				focus=wrapi(focus+1,0,actions.size())
			elif key in ([JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_LEFT] if pad else [KEY_UP,KEY_LEFT,KEY_W]):
				focus=wrapi(focus-1,0,actions.size())
			elif key in ([JOY_BUTTON_A] if pad else [KEY_ENTER,KEY_SPACE]):
				choice(actions[focus%actions.size()][1])
			return
		if op.enabled:
			if key==(JOY_BUTTON_LEFT_STICK if pad else KEY_C):op.build.activate(self)
			if key==(JOY_BUTTON_DPAD_DOWN if pad else KEY_T):op.team.order(self)
			if key==(JOY_BUTTON_RIGHT_STICK if pad else KEY_B):desk.open(self,"skills")
		if key==(JOY_BUTTON_X if pad else binds[4]):reload()
		if key==(JOY_BUTTON_A if pad else binds[5]):interact()
		if key==(JOY_BUTTON_DPAD_UP if pad else KEY_V):
			if op.enabled:op.request_support(self)
			else:convoy.request(self)
		if key==(JOY_BUTTON_LEFT_SHOULDER if pad else binds[6]):dash()
		if key==(JOY_BUTTON_B if pad else binds[7]):use_tool()
		if key==(JOY_BUTTON_BACK if pad else binds[8]):journal()
		if key==(JOY_BUTTON_DPAD_RIGHT if pad else binds[9]):select_part()
		if mode=="range" and key==(JOY_BUTTON_DPAD_DOWN if pad else binds[10]):armory()
		if key==(JOY_BUTTON_Y if pad else binds[11]):switch_gun()
		if key==(JOY_BUTTON_RIGHT_SHOULDER if pad else binds[12]):throw_part()
		if not pad and key in [KEY_1,KEY_2]:switch_gun(0 if key==KEY_1 else primary)
	elif e is InputEventMouseMotion:
		if not OS.has_feature("mobile"):mobile=false
		mouse_mode=true
		controller=false
	elif e is InputEventMouseButton:
		if e.pressed and hud.hit(e.position):return
		if state!="play":return
		if e.button_index==MOUSE_BUTTON_LEFT:firing=e.pressed
		if e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:throw_part()
		if e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:switch_gun()
	elif e is InputEventScreenTouch or e is InputEventScreenDrag:
		touch.handle(self,e)

func switch_gun(which=-1):
	if state!="play":return
	if which<0:which=primary if gun==0 else 0
	if gun==which:return
	previous_weapon=gun
	stowed=0
	gun=which
	burst_left=0
	reload_time=0
	shot_time=.16
	player.equip(gun,parts)
	player.draw_motion=.62
	sound.play("click")
	if ammo[gun]==0:reload()

func power(part):
	var i=parts.find(part)
	return ranks[i] if i>=0 else 0

func reload_duration():
	return Arms.RELOAD[gun]/(1+.23*power(0))/(op.build.reload_rate() if op.enabled else 1.)

func reload():
	if state=="play" and reload_time<=0 and ammo[gun]<CAPACITY[gun]:
		reload_time=reload_duration()
		sound.play("reload")

func flat(node):
	return Vector2(node.position.x,node.position.z)

func world(p,height=0.0):
	return Vector3(p.x,height,p.y)

func surface(p,h=0.):
	return world(p,h+arena.terrain.height(p))

func screen(p,height=0.0):
	return camera.unproject_position(world(p,height))

func within_map(p):
	if arena.region<0:return p.limit_length(world_limit)
	var axis=Vector2.from_angle(ROAD_ANGLE)
	if arena.layout_version>=4:
		var cross_axis=Vector2(-axis.y,axis.x)
		var signed=p.dot(cross_axis)*arena.detour.side
		if absf(p.dot(axis))<=world_limit and signed>=-20. and signed<=26.8:return p
		return axis*clampf(p.dot(axis),-world_limit,world_limit)+cross_axis*arena.detour.side*clampf(signed,-20.,26.8)
	var center=axis*clampf(p.dot(axis),20.-world_limit,world_limit-20.)
	return center+(p-center).limit_length(20.)

func resolve(p,r):
	p=within_map(p)
	for wall in arena.walls:
		if p.distance_squared_to(wall[0])>85:continue
		var local=(p-wall[0]).rotated(wall[1])
		var span=wall[2]+Vector2.ONE*r
		if absf(local.x)>=span.x or absf(local.y)>=span.y:continue
		if span.x-absf(local.x)<span.y-absf(local.y):
			local.x=span.x if local.x>=0 else -span.x
		else:local.y=span.y if local.y>=0 else -span.y
		p=wall[0]+local.rotated(-wall[1])
	return p

func _process(dt):
	if op.enabled and is_instance_valid(op.military.audio):op.military.audio.stream_paused=state!="play" or not setting_fx
	if op.enabled and is_instance_valid(op.gunship.chopper):op.gunship.chopper.engine.stream_paused=state!="play" or not setting_fx
	hud.queue_redraw()
	if preview:return
	last_frame=dt
	dt=minf(dt,.05)
	if state=="menu":
		title_time+=dt
		camera.position.x=-1.53+sin(Time.get_ticks_msec()*.00042)*.163
		for z in enemies:z.animate(dt*.38,1.6,0)
		player.animate(dt,0,0)
	if state=="play":
		if op.enabled:op.review.sample(self,last_frame)
		if firing or aim_id>=0 or burst_left>0:fx_field.stats.max_ms=maxf(last_frame*1000.,fx_field.stats.max_ms)
		slow_time=maxf(0,slow_time-dt)
		var measuring=not drill.profile.is_empty() and drill.lab.inspect
		var started=Time.get_ticks_usec() if measuring else 0
		tick(dt*.46 if slow_time>0 else dt)
		if measuring:drill.lab.sample(self,last_frame,Time.get_ticks_usec()-started)
	elif state=="flight":
		story.craft.fly(self,dt)
		update_effects(dt)
	elif state=="evac":story.craft.lift(self,dt)
	elif state=="departure":op.departure.step(self,dt)

func tick(dt):
	hud_arrival=maxf(0.,hud_arrival-dt)
	run_time+=dt
	run_time_total+=dt
	banner=maxf(0,banner-dt)
	toast=maxf(0,toast-dt)
	shot_time-=dt
	hurt=maxf(0,hurt-dt)
	shake=maxf(0,shake-dt)
	flash_light.light_energy=maxf(0,flash_light.light_energy-dt*36)
	if reload_time>0:
		reload_time-=dt
		if reload_time<=0:
			ammo[gun]=CAPACITY[gun]
			if op.enabled and op.build.perk("reload_power"):op.build.s.burst=2.4
			if power(9):
				blast(flat(player),4.5,26+(44 if power(1) else 0))
				if power(3):detonate(flat(player)+aim*2.4,3,57)
				for z in enemies:
					if flat(z).distance_to(flat(player))<4:z.knock=flat(player).direction_to(flat(z))*11
			sound.play("click")
	advance(dt)
	convoy.update(self,dt)
	handle_player(dt)
	if mode!="range" or training_pack:update_enemies(dt)
	else:
		for z in enemies:
			z.position.y=arena.terrain.height(flat(z))
			z.animate(dt,0.,0.)
			if z.knock.length_squared()>.001:
				z.position=surface(resolve(flat(z)+z.knock*dt,.31*z.scale.x))
				z.knock=z.knock.move_toward(Vector2.ZERO,dt*17)
	update_fallen(dt)
	update_effects(dt)
	track(dt)
	if not story_mode and arena.has_meta("district"):arena.get_meta("district").reveal(flat(player),dt)
	if player.health<=0:
		finish(false)
		return
	if state!="play":return
	if story_mode:
		story.update(self,dt)
		return
	if mode=="range":
		if not training_pack and enemies.size()<5:spawn(randi_range(1,6),Vector2(randf_range(-5.8,.3),randf_range(-5.5,-3.8)))
		return
	if banner>.4:return
	spawn_wait-=dt
	var endless=room in [4,5,7]
	if spawn_wait<=0 and enemies.size()<16+room*2 and (pending>0 or endless):
		var p=flat(player)+Vector2.from_angle(randf()*TAU)*14
		if p.limit_length(16.4).distance_to(flat(player))<9:p=-flat(player).normalized()*15
		spawn(8 if room>=2 and randf()<.138 else randi_range(1,5 if randf()<.84 else 6),p.limit_length(16.4))
		spawn_wait=maxf(.25,.81-.075*room)
		if not endless:pending-=1
	if room==4 or (room==5 and flat(player).length()<4.65):timer+=dt
	var cleared=enemies.is_empty() and pending==0
	if room in [4,5]:cleared=timer>=TOTAL[room]
	if room==7 or mode=="boss":cleared=enemies.all(func(z):return z.kind!=7)
	if cleared:
		if room==7 and mode!="endless":finish(true)
		else:shop()

func shop():
	scrap+=5
	score+=500
	state="shop"
	supply.shop(self)
	focus=0
	shop_item=0
	release_controls()
	sound.play("start")

func finish(won):
	if won or drill.profile:last_hits.reset()
	if drill.profile:
		player.health=120.
		hurt=2.
		drill.message="OVERRUN"
		op.panel(self,"drill")
		return
	state="victory" if won else "death"
	if mode=="range":
		menu()
		return
	if op.enabled:
		op.finish(self,won)
		if op.s.won:state="victory"
	if mode=="expedition":expedition_saved={}
	elif mode!="hardcore":saved={}
	if not won and supply.policy>0:insured=supply.policy
	if not records.has(mode) or records[mode].score<score:
		records[mode]={"score":score,"kills":kills,"time":int(run_time_total),"seed":run_seed,"result":"CLEAR" if won else death_reason}
	if mode=="daily" and (records.get("today",{}).get("seed",-1)!=run_seed or records.today.score<score):
		records["today"]={"score":score,"kills":kills,"time":int(run_time_total),"seed":run_seed}
	if won and mode!="expedition":unlock("EVACUATED" if story_mode else "LAST ONE STANDING")
	best=maxi(best,score)
	if not preview:save_game()
	release_controls()
	focus=0
	sound.play("start" if won else "death")

func interact():
	if convoy.driving:convoy.toggle(self)
	elif story_mode and story.near:story.interact(self)
	else:convoy.toggle(self)

func handle_player(dt):
	var left=Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y))
	var right=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
	var input_dir=Vector2(int(Input.is_key_pressed(binds[3]))-int(Input.is_key_pressed(binds[2])),int(Input.is_key_pressed(binds[1]))-int(Input.is_key_pressed(binds[0])))
	if left.length()>pad_dead:
		input_dir=left
		controller=true
	if move_id>=0:input_dir=stick
	walking=Vector2(input_dir.x,input_dir.y*1.48).normalized()*minf(1,input_dir.length())
	if move_id>=0 and walking.length()>.15:last_walk=walking.normalized()
	if convoy.driving:
		convoy.drive(self,dt)
		return
	if op.enabled:walking*=op.build.movement()*(.62 if op.s.slow>0 else 1.)
	var before=flat(player)
	var p=resolve(before+(dash_dir*14 if dash_time>0 else walking*(6.12 if pilot==6 else 5.16)*(1.29 if story_mode and story.relics.energy>0 else 1.))*dt,.34)
	if op.enabled:
		for foe in enemies:
			if foe.has_meta("nest") and p.distance_squared_to(flat(foe))<.81:
				var away=flat(foe).direction_to(before)
				p=resolve(flat(foe)+away*.91,.34)
	player.position=surface(p)
	if right.length()>pad_dead:
		controller=true
		mouse_mode=false
		aim=Vector2(right.x,right.y*1.48).normalized()
	elif aim_id>=0 and cross.length()>zone_dead:
		aim=touch.assisted(self,p,Vector2(cross.x,cross.y*1.48).normalized())
	elif mouse_mode and not mobile:
		# Unproject against this frame's follow position without last frame's shake.
		var origin=camera.position+Vector3(0.,player.position.y+1.23-23.,-27.)
		var delta=get_viewport().get_mouse_position()-camera.unproject_position(origin)
		if delta.length()>6:aim=Vector2(delta.x,delta.y/maxf(.1,absf(camera.basis.y.z))).normalized()
	var phase=1.-clampf(reload_time/reload_duration(),0,1)
	player.load_motion=smoothstep(0.,.34,phase)*(1.-smoothstep(.58,.98,phase))
	player.draw_motion=move_toward(player.draw_motion,0.,dt*4.)
	player.dash_pose=lerpf(player.dash_pose,float(dash_time>0),1.-exp(-dt*23.))
	player.rotation.y=atan2(aim.x,aim.y)
	var velocity=(p-before)/maxf(.0001,dt)
	var angle=atan2(velocity.x,velocity.y)-player.rotation.y if velocity.length_squared()>.03 else 0.
	player.firing_pose=shot_time>.0 or firing or (aim_id>=0 and cross.length()>zone_dead) or right.length()>pad_dead or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>.4
	player.animate(dt,minf(5.85,velocity.length()*.936),angle)
	if player.step_contact and dash_time<=0.:
		sound.warning("crush",Vector2.ZERO,-26. if firing else -21.,.86+.07*signf(sin(player.clock)))
	if (firing or burst_left>0 or right.length()>pad_dead or (aim_id>=0 and cross.length()>zone_dead) or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>.4) and shot_time<=0 and reload_time<=0 and banner<1.3:shoot()

func track(_dt):
	if convoy.driving:camera.size=lerpf(camera.size,16.7,1.-exp(-_dt*4.6))
	elif camera.size>14.31:camera.size=lerpf(camera.size,13.9 if story_mode else 14.3,1.-exp(-_dt*4.6))
	camera.position=world(flat(player))+Vector3(0,23,27)
	if shake_setting>0:camera.position+=world(pyro.shock.camera_offset()*minf(1.65,shake_setting))
	if shake>0 and shake_setting>0:camera.position+=world(Vector2(sin(run_time*61),cos(run_time*46))*shake*.18*shake_setting)
	var night=arena.night or (story_mode and story.zone==2 and story.stage==2)
	lamp.visible=true
	lamp_fill.visible=true
	lamp_fill.light_energy=.52 if night else .29
	lamp.light_energy=.23 if dark_time>0 else (3.93 if gear==5 else (2.43 if night else 1.12))
	var reach=18. if gear==5 else (14. if night else 10.5)
	var stop=shot_limit(flat(player),aim,reach)
	# Keep the floor beyond solid cover dark. A breached wall immediately opens the beam.
	lamp.spot_range=minf(reach,stop+.76)
	lamp.position=player.position+world(aim*.41,1.55)
	lamp.look_at(player.position+world(aim*6,.13))
	lamp_fill.position=player.position+Vector3(0,1.7,0)

func chain(p,amount,jumps,exclude=null):
	var visited=[exclude]
	for i in jumps:
		var closest=null
		var distance=4.74
		for z in enemies:
			if z in visited:continue
			var d=flat(z).distance_to(p)
			if d<distance:
				closest=z
				distance=d
		if not closest:break
		var dest=flat(closest)
		var mid=world((dest+p)*.5,1.5)+world(Vector2.from_angle(randf()*TAU)*.34)
		beam(world(p,1.15),mid,.085,"73daff",.133)
		beam(mid,world(dest,1.17),.056,"bcf9ff",.133)
		visited.append(closest)
		damage(closest,amount,p.direction_to(dest),false,false,"ARC")
		p=dest

func shot_limit(pos,dir,reach):
	for wall in arena.walls:
		if wall[2].length()>2.1 and wall[0].length()>world_limit+.1:continue
		var offset=wall[0]-pos
		if arena.region>=0:
			var bound=wall[2].x+wall[2].y
			if offset.length_squared()>(reach+bound)*(reach+bound) or absf(offset.cross(dir))>bound:continue
		var delta=offset.rotated(wall[1])
		var ray=dir.rotated(wall[1])
		if absf(ray.x)<.00001:ray.x=.00001
		if absf(ray.y)<.00001:ray.y=.00001
		var lo=(delta-wall[2])/ray
		var hi=(delta+wall[2])/ray
		var entry=maxf(minf(lo.x,hi.x),minf(lo.y,hi.y))
		if entry>0 and entry<reach and entry<minf(maxf(lo.x,hi.x),maxf(lo.y,hi.y)):reach=entry
	return reach

func shot_spread():
	return .36 if gun==32 else (.314 if gun==14 else .197)

func shoot():
	if ammo[gun]<=0:
		reload()
		return
	ammo[gun]-=1
	if gun==7:
		if burst_left<=0:burst_left=3
		burst_left-=1
	var delay=.055 if burst_left>0 else (.211 if gun==7 else RATE[gun])
	if op.enabled:delay/=op.build.fire_rate()
	if gun==9:heat=minf(1.,heat+.31)
	shot_time=maxf(-.034,shot_time)+delay/(1+.145*power(0)+heat*.59+(.24 if pilot==10 else 0.))
	if pilot==10:player.health=maxf(1.,player.health-.105)
	var shotgun=gun in [2,4,11,14,26,32]
	player.stagger=.156 if shotgun else (.019 if gun==3 else .069)
	if shotgun:shake=maxf(shake,.022)
	var start=flat(player)
	var muzzle=player.barrel_position(aim)
	if gun==6:muzzle+=world(aim.orthogonal()*(.089 if ammo[gun]%2 else -.089))
	gun_fx.muzzle(self,muzzle,aim,gun,shotgun)
	var sfx="shotgun" if shotgun else "rifle"
	if gun in [0,5,20,27]:sfx="pistol"
	if gun==3:sfx="flame"
	if gun in [18,23,25,28]:sfx="shock"
	if gun in [19,26]:sfx="ice"
	if gun==12:sfx="click"
	if gun in [29,30]:sfx="shotgun"
	sound.play(sfx)
	if op.enabled:op.threat.noise(start,"gun",5. if gun in [12,20] else 13.,1.,.8)
	var range_max=6.38 if gun in [3,23,26,32] else 20.
	fx_field.fired(self,start,aim,shot_limit(start,aim,range_max),sfx)
	if ammo[gun]<=3 and gun!=12:sound.play("metal")
	if gun in [15,30]:
		var dest=start+aim*6.8
		var near=nearest(dest,3.8)
		if near:dest=flat(near)
		if gun==30:
			for j in 3:lob(start,dest+aim.orthogonal()*(j-1)*1.67,DAMAGE[gun],.57+.154*j,GUNS[gun])
		else:lob(start,dest,DAMAGE[gun],.69,GUNS[gun])
		if ammo[gun]<=0:reload()
		return
	var grouped={}
	var pellets=7 if shotgun else 1
	var penetration=power(1)+(op.build.perk("pierce") if op.enabled else 0)+(5 if gun in [10,21] else (2 if gun==5 or (gun==7 and burst_left==0) else 0))
	if gun==25:penetration+=7
	var fan=shot_spread() if shotgun else (.013 if gun in [10,12,20,25] else .035)
	if gun==6:fan=.078+walking.length()*.064
	for i in pellets:
		var dir=aim.rotated(randf_range(-fan,fan))
		var reach=shot_limit(start,dir,range_max)
		var solid_reach=reach
		var hits=[]
		var surface_hit=""
		for z in enemies:
			if not z.visible:continue
			var diff=flat(z)-start
			var along=dir.dot(diff)
			var width=.41+.192*along if gun in [3,23] else .47*z.scale.x+.012*along
			if along>0 and along<reach and absf(dir.cross(diff))<width:hits.append([along,z])
		for barrel in arena.barrels:
			var diff=barrel[0]-start
			var distance=diff.dot(dir)
			if barrel_safe and aim_id>=0 and diff.length_squared()<12.96:
				var raw=Vector2(cross.x,cross.y*1.48).normalized()
				if cross.length()<=zone_dead or not touch.barrel_in_line(diff,raw):continue
			if absf(diff.cross(dir))<.46 and distance>0 and distance<reach:hits.append([distance,barrel])
		hits.sort_custom(func(a,b):return a[0]<b[0])
		var count=0
		for contact in hits:
			if contact[1] is Array:
				surface_hit="barrel"
				explode(contact[1])
				reach=contact[0]
				break
			var z=contact[1]
			if z.health<=0:continue
			if z.shield>0:gun_fx.contact(self,z.position+Vector3.UP*1.29,dir,"plate",shotgun)
			grouped[z]=grouped.get(z,0)+1
			count+=1
			if count>penetration and gun not in [3,23]:
				reach=contact[0]
				break
		var end=start+dir*reach
		if gun!=16 and reach<range_max and is_equal_approx(reach,solid_reach):
			surface_hit=arena.wreckage.shot(self,end,dir,DAMAGE[gun]*(1.3 if gun in [10,11,14,23,25,29] else 1.))
		if gun==16:
			gun_fx.trail(self,muzzle,surface(end,1.2),gun,false)
			detonate(end,4.2,DAMAGE[gun],true,GUNS[gun])
		elif gun==3:
			for j in (5 if reduced else 8):
				var ratio=float(j)/(5. if reduced else 8.)
				var pos=muzzle+world(dir.rotated(pyro.rng.randf_range(-.086,.086))*ratio*minf(4.8,reach))
				pyro.emit(Pyro.TONGUE,pos,world(dir*1.21,.48),.49+ratio*.89,.43+.14*ratio,.95-ratio*.25,.94)
				if j==4:pyro.smoke(pos,1.04,world(dir*.94,.84))
		else:
			var color=Arms.TONES[gun] if gun>=18 else "ffdc83"
			var dest=surface(end,1.21)
			if reach>player.muzzle_length:gun_fx.trail(self,muzzle,dest,gun,shotgun)
			if surface_hit!="":gun_fx.contact(self,dest-world(dir*.08),dir,surface_hit,shotgun)
			if power(7)>0 or gun==21:
				var bounce=nearest(end,5.1)
				if bounce and not grouped.has(bounce):
					beam(world(end,1.2),bounce.position+Vector3.UP,.042,color,.09)
					grouped[bounce]=1
	for z in grouped:
		if z.health<=0:continue
		var crit=randf()<.108+(op.build.crit_bonus() if op.enabled else 0.)+.084*power(5)+(.126 if pilot==4 else 0.)
		var amount=roundi(DAMAGE[gun]*grouped[z]*(1+.26*power(2)+.15*int(supply.infection)+.06*supply.bonus)*(1.78 if crit else 1.))
		if op.enabled:amount=roundi(amount*op.build.damage(self,z,crit)*(1.4 if op.s.condition==2 else 1.))
		if z.frozen>0 and shotgun:amount*=2
		damage(z,amount,aim,crit,gun in [10,11,14,21,23,25,29] or (shotgun and grouped[z]>=4),GUNS[gun])
		if z.health<=0 and mode!="range" and (not op.enabled or op.Threat.eligible(z)):
			mastery[gun]=mastery.get(gun,0)+1
			if mastery[gun]==50:unlock(GUNS[gun]+" MASTER")
		if op.enabled:op.build.hit(self,z,crit)
		var element=ammo[gun]%3 if gun==13 else -1
		if gun==3 or gun==27 or element==0:z.burning=2.4
		if gun==26:z.frozen=.89
		if gun==28:chain(flat(z),16,4,z)
		if gun==29:z.knock=aim*15.8
		if gun==31 and z.health<=0 and player.health>0:player.health=minf(120.,player.health+2.)
		if gun==32:z.bleed=3.1
		if gun==19 or element==2:z.frozen=1.31
		if gun==17:z.frozen=.38
		if gun==22:z.knock=-aim*14
		if gun==23:z.knock=aim*19
		if gun==8:blast(start,1.78,21,z)
		if gun==24 and z.health<=0:chain(flat(z),32,3,z)
		if power(3)>0:
			blast(flat(z),1.65,power(3)*5,z)
			if power(2):z.poison=2.2
		if power(10)>0:blast(flat(z)+aim*1.25,2.04,9*power(10),z)
		if power(8)>0:z.bleed=2.45
		if gun==18 or element==1 or power(11)>0:chain(flat(z),24 if gun==18 else 9,3 if gun==18 else 1+power(11)+int(crit and power(5)>0)*2,z)
		if gun==20 or (power(5) and power(0) and crit):
			incidents.append([.22,"echo",z,roundi(amount*.69)])
		if z.health>0 and gun!=3:sound.play("crush")
	if ammo[gun]<=0:reload()

func blast(p,r,amount,skip=null,source="BLAST"):
	for z in enemies.duplicate():
		if z!=skip and p.distance_to(flat(z))<r:damage(z,amount,p.direction_to(flat(z)),false,amount>=76,source)

func explode(barrel,attacker=""):
	if not arena.barrels.has(barrel):return
	arena.barrels.erase(barrel)
	arena.wreckage.broken_drums.append(barrel[0])
	arena.wreckage.scatter(self,world(barrel[0],.53),Vector2.ZERO,"drum","a93c2a",12)
	barrel[1].queue_free()
	detonate(barrel[0],4.8,165,true,"BLAST",attacker)

func damage(z,amount,dir,critical=false,shatter=false,source="FIELD"):
	if z.health<=0:return
	var paid=not op.enabled or op.Threat.eligible(z)
	if op.enabled and z.has_meta("elite"):amount=op.threat.resist(self,z,amount,critical,shatter)
	if op.enabled and z.has_meta("core_hp"):op.threat.Specimens.break_core(self,z,amount,dir,critical,shatter)
	var warden=false
	if op.enabled and z.has_meta("alpha_state"):
		warden=z.get_meta("boss")==1
		amount=op.threat.alpha.resist(self,z,amount,dir,critical,shatter)
	if z.shield>0 and not warden and not (critical or gun in [5,10,16,25]):
		z.shield-=amount
		amount=maxi(1,roundi(amount*.24))
		sound.play("metal")
		if z.shield<=0 and z.plate:z.plate.visible=false
	if op.enabled and source!="DEVOUR":
		var entry=op.s.sources.get(source,[0,0,0])
		entry[0]+=mini(ceili(z.health),amount)
		entry[1]+=int(amount>=z.health)
		entry[2]+=int(critical)
		op.s.sources[source]=entry
		if z.kind==7:op.review.add("sources",source,mini(ceili(z.health),amount))
	z.health-=amount
	fx_field.hit_time=.108
	fx_field.stats.hits+=1
	fx_field.stats.crits+=int(critical)
	fx_field.stats.damage+=amount
	z.knock+=dir*minf(amount*.126,5)/z.scale.x
	z.stagger=.61
	if z.has_meta("sleep"):z.remove_meta("sleep")
	if op.enabled and z.has_meta("elite") and 12 in op.threat.Strains.list(z):
		z.knock*=.34
		z.stagger=.22
	z.hit_side=dir.dot(Vector2(cos(z.rotation.y),-sin(z.rotation.y)))
	add_float(flat(z),str(amount),"ffca51" if critical else "fff2d3",44 if critical else 37)
	var p_hit=flat(z)
	var tint="89a626" if z.kind==5 else ("491d14" if z.mutation==8 else "a81714")
	var strong=critical or amount>42
	var splatter=(10 if strong else 6) if blood==2 else 3
	for j in splatter:
		var spread=dir.rotated(randf_range(-.82,.82))*randf_range(1.3,5.45)
		var loc=z.position+Vector3.UP*(.68 if z.kind==8 else (1.63 if critical else 1.13))
		particle(loc,world(spread,randf_range(-.51,2.82)),randf_range(.059,.202),tint if blood else "d1b895",.64,true)
	if blood and dir.length_squared()>.01:
		var v=world(dir,.14).normalized()
		var hole=z.position+Vector3.UP*(.68 if z.kind==8 else (1.63 if critical else 1.13))
		for i in (2 if blood==1 else (6 if strong else 4)):
			var jet=v.rotated(Vector3.UP,sin(i*7.7)*.4)
			jet.y+=cos(i*4.1)*.21
			var wide=.067 if not strong else .114
			sparks.append([tint,jet*(3.+i*.57),.214,false,.214,Vector3(wide,.32+wide*i,wide),hole+jet*.091,Basis(Quaternion(Vector3.UP,jet.normalized()))])
		for j in blood:
			stain(p_hit+dir.rotated(randf_range(-.49,.49))*randf_range(.23,1.21),randf_range(.12,.31),tint,5.5)
	if z.health>0 and z.kind!=8:
		if z.health<z.vitality*.41 and not z.injured_arm and not z.crippled and z.kind!=7 and z.mutation<21:
			if absf(dir.cross(p_hit-flat(player)))<.19 or blood!=2:
				z.crippled=true
				if shatter and blood==2:
					z.lost_leg=int(dir.x<0.)
					var limb=z.calves[z.lost_leg].duplicate()
					level.add_child(limb)
					limb.global_transform=z.calves[z.lost_leg].global_transform
					arena.wreckage.launch(self,limb,dir*3.48,2.64,.51,.16)
					z.calves[z.lost_leg].visible=false
			else:
				z.injured_arm=true
				var side=int(dir.cross(p_hit-flat(player))<0)
				var broken=z.arms[side].duplicate()
				level.add_child(broken)
				broken.global_transform=z.arms[side].global_transform
				arena.wreckage.launch(self,broken,dir*3.92,3.35,0.,.16)
				z.arms[side].visible=false
				if paid and randf()<.27:drop(p_hit,0)
	if z.health>0:return
	var p=flat(z)
	enemies.erase(z)
	if mode=="expedition":
		z.set_meta("last_hit",source)
		expedition.defeated(self,z)
	kills+=1
	if paid:
		supply.kill(self)
		score+=10*z.kind
		scrap+=1
	if story_mode and is_instance_valid(story.relics.elite) and z==story.relics.elite:
		scrap+=19
		notify_player("ELITE    +19")
	if story_mode and z.kind==7 and story.relics.photo:
		var frame=BOSSES[z.boss_type]+"    /    "+GUNS[gun]
		if not frame in album:album.append(frame)
		story.relics.photo=false
		notify_player(frame)
	sound.play("hit")
	fallen.append(z)
	if fallen.size()>15:fallen.pop_front().queue_free()
	z.rotation.y=atan2(-dir.x,-dir.y)
	if z.airborne>0.:z.pivot.position.y=-.52 if z.mutation==27 else 0.
	z.knock=dir*clampf(amount*.135,3.6,12.1)
	if z.has_meta("nest"):
		z.visible=false
		arena.wreckage.scatter(self,z.position+Vector3.UP*.61,dir,"drum","744036",7)
	elif shatter and blood==2:
		shatter_enemy(z,p,dir)
	elif blood==2 and (critical or absf(dir.cross(p_hit-flat(player)))>.21):
		var limb=z.head if critical or z.injured_arm else z.arms[int(dir.cross(p_hit-flat(player))<0)]
		limb.reparent(level)
		arena.wreckage.launch(self,limb,dir.rotated(.56)*3,4.31,0.,.16)
	if paid:
		var credited=kills-op.s.unpaid if op.enabled else kills
		if op.enabled and (z.has_meta("elite") or z.kind==7 or z.get_meta("core_hp",-1)==0):
			drop(p,Adapt.organ(self,z))
		elif credited%5==1 or randf()<.056:drop(p,Adapt.organ(self,z) if op.enabled else random_part())
		elif credited%(17 if op.enabled else 11)==0:drop(p,4)
	for j in (blood*3):stain(p+dir*randf()+Vector2.from_angle(j)*randf()*.56,randf_range(.16,.56),"6b221e",10.)
	combo=combo+1 if run_time-last_kill<2.7 else 1
	last_kill=run_time
	high_combo=maxi(combo,high_combo)
	if combo==15:unlock("UNBROKEN")
	if power(6) and (combo%3==0 or power(8)) and (not op.enabled or (hurt<=0 and player.health>0)):
		if player.health>=120 and power(2):armor=1
		player.health=minf(120,player.health+power(6)*2)
	if z.mutation in [1,8,14]:incidents.append([.41,"blast",p,z.mutation,attack_id(z)])
	if z.mutation==7 and run_time<90 and enemies.size()<23:incidents.append([.12,"nest",p])
	if paid and z.mutation==15:drop(p,random_part())
	if z.kind==7:
		slow_time=.57
		burst(p,1.23)
		unlock("ALPHA DOWN")
	if mode=="range":score=0

func shatter_enemy(z,p,dir):
	var pieces=[z.head]+z.arms+z.thighs+[z.torso]
	for i in pieces.size():
		var part=pieces[i]
		if not part.visible:continue
		part.reparent(level)
		var spread=Vector2.from_angle(i*2.4+dir.angle())
		arena.wreckage.launch(self,part,spread*randf_range(2.15,6.4)+dir*3.6,randf_range(3.5,7.8),6.8,.16)
	z.visible=false
	stain(p,1.19,"6f1613",14.)
	for j in (8 if reduced else 22):
		var v=Vector2.from_angle(j*2.4)*randf_range(.74,6.91)+dir*2.4
		particle(world(p,1.1),world(v,randf_range(1.55,5.77)),randf_range(.089,.24),"9e1711" if j%3 else "681813",1.22,true)
		if j%2==1:stain(p+v*.5,randf_range(.11,.431),"7c2017",9.)

func add_float(p,txt,col,size):
	if txt.is_valid_int():
		for n in numbers:
			if n[4]>.523 and n[2]==col and n[0].distance_to(p)<.47 and n[1].is_valid_int():
				n[1]=str(int(n[1])+int(txt))
				n[3]=min(52,n[3]+2)
				return
	# Choose a lane once. Older damage numbers keep their position when a new hit arrives.
	var point=p+Vector2(randf_range(-.28,.28),0)
	var unit=get_viewport().get_visible_rect().size.y/camera.size
	var shift=0.
	var best_clearance=-1.
	for candidate in [0.,-55.,55.,-110.,110.]:
		var clearance=200.
		for n in numbers:
			if n[4]<.33 or n[0].distance_squared_to(p)>6.25:continue
			var dy=((p.y-n[0].y)*absf(camera.basis.y.z)+(.61-n[4])*1.7)*unit
			if absf(dy)>41.:continue
			clearance=minf(clearance,absf((point.x-n[0].x)*unit+candidate-n[5]))
		if clearance>best_clearance:
			best_clearance=clearance
			shift=candidate
		if clearance>49.:break
	numbers.append([point,txt,col,size,.61,shift])

# Capture the codex key at launch. Delayed effects can outlive the attacker.
func attack_id(z):
	if z.has_meta("boss"):return "boss."+str(z.get_meta("boss"))
	if z.has_meta("type_id"):return "enemy."+str(z.get_meta("type_id"))
	if not op.enabled:
		if z.kind==8:return "mutant.HOUND"
		if z.kind==7:return "mutant."+BOSSES[z.boss_type]
		if z.mutation>=0 and z.mutation<MUTANTS.size():return "mutant."+MUTANTS[z.mutation]
	return ""

func injure(n,reason="IMPACT",source=null,attacker="",move=""):
	if hurt>0 or dash_time>0 or mode=="range":return
	if convoy.driving:
		convoy.wear+=int(n)
		hurt=.56
		sound.play("metal")
		return
	if op.enabled:
		if op.s.condition==2:n=roundi(n*1.37)
		n=op.build.defense(self,n,reason)
		if n<=0:return
	if armor>0:
		armor-=1
		hurt=.55
		sound.play("metal")
		return
	if gear==9:
		blast(flat(player),2.42,27)
		for z in enemies:
			if flat(z).distance_to(flat(player))<2.42:z.frozen=1.25
	if gear==8:slow_time=.43
	hurt=.68
	death_reason=reason
	fx_field.injury=flat(player).direction_to(source) if source!=null else Vector2.ZERO
	if controller and vibration:Input.start_joy_vibration(0,.45,.31,.153)
	player.flinch=.26
	player.hit_side=fx_field.injury.dot(aim.orthogonal())
	var previous=player.health
	player.health=maxf(0,previous-n)
	var lost=previous-player.health
	if lost>0 and not drill.profile:last_hits.record(self,lost,reason,attacker,move)
	if op.enabled and lost>0:
		op.s.damage_taken+=lost
		op.review.add("incoming",attacker if attacker else "other."+reason,lost)
		op.review.add("injuries",reason,lost)
	shake=.137
	sound.play("hurt")
	add_float(flat(player),str(n),"f26c4c",38)
	if mobile and vibration:Input.vibrate_handheld(38)

func update_enemies(dt):
	var dest=flat(player)
	refresh_flow(dest)
	dark_time=maxf(0,dark_time-dt)
	for z in enemies.duplicate():
		if z.health<=0 or not z.visible:continue
		var p=flat(z)
		if z.burning>0 or z.bleed>0 or z.poison>0:
			z.pulse-=dt
			if z.pulse<=0:
				z.pulse=.48
				particle(z.position+Vector3.UP,Vector3.UP*1.8,.29,"ff9b36" if z.burning>0 else ("a8d351" if z.poison>0 else "923022"),.37,false)
				damage(z,7*int(z.burning>0)+6*int(z.bleed>0)+8*int(z.poison>0),Vector2.ZERO,false,false,"STATUS")
				if z.health<=0:continue
			z.burning-=dt
			z.bleed-=dt
			z.poison-=dt
		z.frozen=maxf(0,z.frozen-dt)
		if op.enabled and z.has_meta("nest"):continue
		z.cooldown-=dt
		if op.enabled and op.team.intercept(self,z,p,p.distance_to(dest)):continue
		var alpha=op.enabled and z.has_meta("alpha_state")
		var dir=p.direction_to(dest)
		var dist=p.distance_to(dest)
		var walk=dir
		var cell=nav_cell(p)
		if dist>2 and flow.has(cell):
			var next=flow[cell]
			if next!=cell:walk=p.direction_to(nav_point(next))
		var speed=[0,2.29,1.74,3.41,2.09,1.93,1.68,2.16,4.13][z.kind]*z.stride*(1+room*.033)
		var distracted=false
		if op.enabled:
			var sound_pos=op.threat.hear(z,p,dist)
			if z.has_meta("sleep"):speed=0.
			elif sound_pos!=null:
				var delta=sound_pos-p
				if delta.length()<1.:speed=0.
				elif shot_limit(p,delta.normalized(),delta.length())>=delta.length()-.4:walk=delta.normalized()
			if z.has_meta("elite") and 22 in op.threat.Strains.list(z) and dist>4.:speed*=1.17
		for a in fx_field.alarms:
			var offset=a[0]-p
			if offset.length()<8.6 and z.kind!=7 and dist>1.38:
				distracted=true
				walk=offset.normalized()
				if offset.length()<2:speed=0
		for field in traps:
			var offset=field.pos-p
			if field.kind in [3,4] and offset.length()<field.radius*2 and z.kind!=7:
				walk=offset.normalized()
				distracted=true
				if offset.length()<.6:speed=0
			if field.kind==6 and offset.length()<field.radius:
				walk=-offset.normalized()
				speed=.41
		if op.enabled and op.s.smoke>0:speed*=.53
		if z.crippled:speed*=.63
		if z.injured_arm:speed*=.91
		if z.get_meta("haste",0.)>0:speed*=1.43
		if alpha:
			speed*=op.threat.alpha.speed(z)
		elif z.mutation or z.kind==7:
			speed*=special_attack(z,p,dir,dist,dt)
			if z.health<=0:continue
			if not z.visible:continue
			if z.rush>0:
				walk=p.direction_to(z.focus_point)
				speed=p.distance_to(z.focus_point)/maxf(dt,z.rush) if z.launch_time>0. else 8.4
				z.rush-=dt
				if p.distance_to(z.focus_point)<.34:z.rush=0
		if z.frozen>0:
			speed*=.17
			z.cooldown+=dt
		var close=dist<.64+.28*z.scale.x and shot_limit(p,dir,dist)>=dist-.06
		if close and not alpha and not distracted and z.airborne<=0. and z.windup<=0.:
			speed=0
			if z.cooldown<=0:
				z.swipe=.35
				var before_bite=player.health
				injure(19 if z.kind in [6,7] else (6 if z.injured_arm else 10),"BITE" if z.kind==8 else "INFECTED",p,attack_id(z),"" if z.kind==8 else "melee")
				if op.enabled and z.has_meta("type_id") and before_bite>player.health:op.review.add("contact",z.get_meta("type_id"),before_bite-player.health)
				if op.enabled and z.has_meta("elite"):op.threat.Strains.strike(self,z,p,before_bite)
				if z.mutation==15 and not parts.is_empty():
					var stolen=parts.pop_back()
					ranks.pop_back()
					drop(p-dir*1.28,stolen)
					selected=0
					player.equip(gun,parts)
				z.cooldown=.92
		elif not alpha and z.mutation<21 and z.kind in [5,7] and pools.size()<2 and z.cooldown<=0 and dist<10:
			z.cooldown=randf_range(3.4,5.37)
			var goal=dest+walking*1.41+Vector2.from_angle(randf()*TAU)*.64
			pools.append([p,goal,disc(goal,1.96,"bcf945",.31),object("abef38"),1.34,attack_id(z)])
			sound.play("spit")
		var push=Vector2.ZERO
		for other in enemies:
			if other==z:continue
			var between=p-flat(other)
			var spacing=.338*(z.scale.x+other.scale.x)
			if between.length_squared()<spacing*spacing:
				push+=between.normalized()*(spacing-between.length())*7.7
		var velocity=walk*speed+push+z.knock
		if alpha and speed==0:velocity=Vector2.ZERO
		z.knock=z.knock.move_toward(Vector2.ZERO,dt*17)
		z.position=surface(resolve(p+velocity*dt,.31*z.scale.x))
		if not alpha or speed>0:z.rotation.y=lerp_angle(z.rotation.y,atan2(dir.x,dir.y),1.-exp(-dt*9.))
		z.reach_weight=lerpf(z.reach_weight,float(dist<1.31),1.-exp(-dt*14.))
		z.animate(dt,minf(speed,p.distance_to(flat(z))/maxf(.0001,dt)),0)
		if alpha:op.threat.alpha.pose(z)
		if z.mutation==9 and not z.primed:z.torso.rotation.x=1.42
	
func update_fallen(dt):
	for z in fallen:
		z.fall=minf(1,z.fall+dt*4.7)
		z.position+=world(z.knock*dt)
		z.knock=z.knock.move_toward(Vector2.ZERO,dt*16)
		if not z.visible:continue
		if z.kind==8:z.rotation.z=1.57*z.fall
		elif z.crippled or z.mutation==27:z.rotation.z=.24*z.fall
		else:z.rotation.x=-1.53*ease(z.fall,.48)
		z.position.y=arena.terrain.height(flat(z))+.173*z.fall

var flow={}
var walkable={}
var origin=Vector2i(99,99)
const ROAD_ANGLE=.70753
func nav_cell(p):
	return Vector2i((p.rotated(-ROAD_ANGLE)/.8).round()) if story_mode else Vector2i(p.round())
func nav_point(cell):
	return Vector2(cell).rotated(ROAD_ANGLE)*.8 if story_mode else Vector2(cell)
const NEIGHBORS=[Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i(1,1),Vector2i(-1,-1),Vector2i(-1,1),Vector2i(1,-1)]
func adjacent_cells(pos):
	var result=[]
	for delta in NEIGHBORS:
		var adj=pos+delta
		if not walkable.has(adj):continue
		if delta.x and delta.y and (not walkable.has(pos+Vector2i(delta.x,0)) or not walkable.has(pos+Vector2i(0,delta.y))):continue
		result.append(adj)
	return result

# A wall can only displace points inside its expanded footprint. Rasterize that
# footprint on the rotated navigation grid instead of testing every wall per cell.
func rebuild_navigation():
	var extent=floori(world_limit/(.8 if story_mode else 1.))
	for x in range(-extent,extent+1):
		var across=(34 if arena.layout_version>=4 else 25) if arena.region>=0 else extent
		for y in range(-across,across+1):
			var key=Vector2i(x,y)
			var p=nav_point(key)
			if within_map(p).is_equal_approx(p):walkable[key]=null
	for wall in arena.walls:
		var span=wall[2]+Vector2.ONE*.415
		var center=nav_cell(wall[0])
		var reach=ceili(span.length()/(.8 if story_mode else 1.))
		for x in range(maxi(-extent,center.x-reach),mini(extent,center.x+reach)+1):
			for y in range(maxi(-extent,center.y-reach),mini(extent,center.y+reach)+1):
				var key=Vector2i(x,y)
				if not walkable.has(key):continue
				var diff=nav_point(key)-wall[0]
				if diff.length_squared()>85:continue
				var local=diff.rotated(wall[1]).abs()
				if local.x<span.x and local.y<span.y:
					if minf(span.x-local.x,span.y-local.y)<.00025:
						var p=nav_point(key)
						if resolve(p,.415).is_equal_approx(p):continue
					walkable.erase(key)
	for key in walkable:walkable[key]=adjacent_cells(key)

func refresh_flow(dest):
	if walkable.is_empty():rebuild_navigation()
	var cell=nav_cell(dest)
	if origin==cell:return
	origin=cell
	flow={cell:cell}
	var queue=[cell]
	var i=0
	while i<queue.size():
		var pos=queue[i]
		i+=1
		var next=walkable[pos] if walkable.has(pos) else adjacent_cells(pos)
		for adj in next:
			if not flow.has(adj):
				flow[adj]=pos
				queue.append(adj)

func attach(part):
	var index=parts.find(part)
	var fused=index>=0
	if fused:
		ranks[index]=mini(3,ranks[index]+1)
		if ranks[index]==3:scrap+=2
	else:
		if parts.size()==3:
			if not preview:
				if state=="parts":return
				previous_state=state
				pending_part=part
				state="parts"
				focus=0
				release_controls()
				return
			parts.pop_front()
			ranks.pop_front()
		parts.append(part)
		ranks.append(2 if pilot==7 else 1)
	if op.enabled:
		op.discover(self,"mutation",part)
		if fused:
			op.s.mutations+=1
			if op.s.condition==op.Rules.UNSTABLE:op.s.risk=mini(6,op.s.risk+1)
	if not recovered.has(part):recovered.append(part)
	player.equip(gun,parts)
	note=PARTS[part]+("   /   FUSED  x"+str(power(part)) if fused else "")
	detail=TRAITS[part]
	part_icon=part
	toast=2.16
	sound.play("pickup")

func throw_target(direction):
	var from=flat(player)
	var goal=from+direction*5.3
	var best=1.87
	for z in enemies:
		if not z.visible or z.health<=0:continue
		var delta=flat(z)-from
		var offset=absf(direction.cross(delta))
		if delta.dot(direction)>0 and offset<best and delta.length()<7:
			best=offset
			goal=flat(z)
	return goal

func throw_radius(part):
	return 4.66 if part==1 else 3.63

func throw_part(direction=aim):
	if convoy.driving:return
	if parts.is_empty() or state!="play":return
	selected=mini(selected,parts.size()-1)
	player.toss=.37
	var part=parts.pop_at(selected)
	var rank=ranks.pop_at(selected)
	selected=0
	player.equip(gun,parts)
	var goal=throw_target(direction)
	beam(player.position+Vector3.UP,world(goal,.68),.135,TINT[part],.16)
	blast(goal,throw_radius(part),(134 if part==2 else 99)*rank,null,"MUTATION")
	if part==0:
		for z in enemies:
			if flat(z).distance_to(goal)<4.4:z.knock=goal.direction_to(flat(z))*16
	if part==3:
		traps.append({"kind":1,"pos":goal,"radius":2.7,"model":disc(goal,2.7,"aee63c",.21),"life":4.,"wait":0.})
	if part==6:player.health=minf(120,player.health+15.)
	if part==11:chain(goal,42,4)
	if part in [14,15]:fx_field.fire(self,goal,4.5)
	if part==12:armor+=1
	if part==17:player.health=minf(120.,player.health+24.)
	if part==19 and op.enabled:op.build.s.cool=0.
	if part in [13,16,18]:
		for z in enemies:
			if flat(z).distance_to(goal)>4.:continue
			if part==13:z.poison=4.
			elif part==16:z.frozen=2.4
			else:z.knock=goal.direction_to(flat(z))*17.
	if part==7 and power(0) or gear==2:attach(part)
	burst(goal,.62)
	sound.play("boom")
	for i in 20:particle(world(goal,.65),world(Vector2.from_angle(i*2.4)*6,3),.21,TINT[part],.59,true)

# Only consider cells connected to the player's component. If a wall,
# vehicle or a collapsed room hides the drop, search outward in grid order.
func loot_position(p):
	if not op.enabled or not is_instance_valid(player):return p
	refresh_flow(flat(player))
	var c=nav_cell(p)
	if flow.has(c) and p.distance_squared_to(resolve(p,.38))<.00001:return p
	for r in 9:
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				if maxi(absi(x),absi(y))!=r:continue
				var cell=c+Vector2i(x,y)
				if flow.has(cell) and walkable.has(cell):return nav_point(cell)
	return flat(player)

func offer_graft():
	if story.near or convoy.driving or parts.size()<3 or state!="play":return
	var limit=1.65*1.65
	for d in drops:
		if d[1]==4 or d[1] in parts:continue
		var dist=flat(player).distance_squared_to(d[0])
		if dist>=limit:continue
		limit=dist
		story.near={"kind":"graft","label":"TAKE "+PARTS[d[1]],"drop":d}

func choose_graft(d):
	if state!="play" or d not in drops or flat(player).distance_to(d[0])>1.65:return
	if parts.size()<3 or d[1] in parts:return
	pending_drop=d
	pending_part=d[1]
	previous_state=state
	state="parts"
	focus=0
	release_controls()

func remove_drop(d):
	d[2].queue_free()
	d[3].queue_free()
	drops.erase(d)

func drop(pos,part):
	pos=loot_position(pos)
	var tint=TINT[part]
	var g=Geo.new()
	match part:
		0:
			g.rod(Vector3(-.16,0,0),Vector3(.03,.265,0),.085,tint)
			g.rod(Vector3(.03,.265,0),Vector3(.106,.508,0),.082,tint)
			g.solid(Vector3(.106,.577,0),Vector3(.214,.209,.118),tint)
		1:
			g.solid(Vector3(0,.27,0),Vector3(.396,.463,.37),tint,1.2)
			for s in [-1,1]:g.box(Vector3(.114*s,.344,.208),Vector3(.127,.093,.05),"ffe877")
		12,13,14,15,16,17,18,19:
			g.solid(Vector3(0,.25,0),Vector3(.43,.47,.39),tint,.72,Vector3(.11,0,-.27),7)
			for i in 4:
				var offset=Vector3(sin(i*2.4),0,cos(i*2.4))*.163
				g.rod(Vector3.UP*.18+offset,Vector3.UP*(.48+.07*(i%2))+offset*1.37,.056,tint,.28)
			g.solid(Vector3.UP*.43,Vector3(.21,.18,.23),"eee5ab",.7)
		2,3,5,6,7,8,9,10,11:g.solid(Vector3(0,.29,0),Vector3(.33,.523,.317),tint,.71,Vector3(0,0,-.37),6)
		4:
			g.box(Vector3(0,.261,0),Vector3(.49,.52,.273),tint)
			g.box(Vector3(0,.26,.15),Vector3(.321,.098,.024),"fff6e5")
			g.box(Vector3(0,.26,.15),Vector3(.093,.319,.024),"fff6e5")
	var model=g.build(level,Geo.Paint.UNIFORM if part==4 else Geo.Paint.MUTATION)
	model.position=world(pos,.16)
	drops.append([pos,part,model,disc(pos,.615,"ceff64",.14),15.])

func effect_mesh(tint):
	if not visual_cache.has(tint):
		var mesh=SphereMesh.new()
		mesh.radial_segments=7
		mesh.rings=3
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=Color(tint)
		var dust=tint in ["51473e","473e39","837059","65584c","383235","4e453e"]
		if dust or tint in ["ff7527","ffae38","ffefaa","c6401b","ff8a23","e54b23","fff7c7"]:
			var plume=ShaderMaterial.new()
			plume.shader=preload("res://fireball.gdshader")
			plume.set_shader_parameter("tint",Color(tint))
			plume.set_shader_parameter("dust",dust)
			mesh.material=plume
		else:mesh.material=mat
		visual_cache[tint]=mesh
	return visual_cache[tint]

func object(tint):
	var node=MeshInstance3D.new()
	node.mesh=effect_mesh(tint)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(node)
	return node

# Only simulation data changes per spark. Share one draw per material.
func batch_for(tint):
	if effect_batches.has(tint):return effect_batches[tint]
	var batch=MultiMeshInstance3D.new()
	level.add_child(batch)
	batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=effect_mesh(tint)
	mm.instance_count=64
	mm.visible_instance_count=0
	batch.multimesh=mm
	var group=[mm,0]
	effect_batches[tint]=group
	return group

func prepare_materials():
	gun_fx.flare(GunFX.FLASH,Vector3(-1.5,-1.5,0),.18,"ffc843",.04)
	gun_fx.tick(self,0.)
	for group in pyro.groups:
		group.mm.set_instance_transform(0,Transform3D(Basis.IDENTITY,Vector3(-1.5,-.9,0)))
		group.mm.set_instance_custom_data(0,Color(0,0,0,0))
		group.mm.visible_instance_count=1
	for tint in ["ff7527","ffae38","ffefaa","c6401b","51473e","473e39","837059","ffd978","ffda75","443731","fff7c7","362d28","ffdc83","a81714","6b221e"]:
		effect_mesh(tint)
	for style in 6:
		for color in arena.wreckage.MATERIALS:arena.wreckage.model(style,color)
	# Compile the instanced smoke, flame and fracture shaders behind the ground.
	for tint in ["ff7527","473e39","ffdc83"]:
		var group=batch_for(tint)
		group[0].set_instance_transform(0,Transform3D(Basis.IDENTITY,Vector3(-1.5,-.8,0)))
		group[0].visible_instance_count=1
	var sample=MeshInstance3D.new()
	sample.mesh=arena.wreckage.model(1,"463b34")
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://breach.gdshader")
	sample.material_override=mat
	sample.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sample.position=Vector3(-1.5,-.9,0)
	level.add_child(sample)

func disc(pos,radius,tint,alpha):
	var node=MeshInstance3D.new()
	level.add_child(node)
	node.position=world(pos,.028)
	var ring=MeshInstance3D.new()
	node.add_child(ring)
	ring.mesh=TorusMesh.new()
	ring.mesh.outer_radius=radius
	ring.mesh.inner_radius=maxf(.01,radius-.104)
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(tint,.81)
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override=mat
	node.mesh=CylinderMesh.new()
	node.mesh.top_radius=radius
	node.mesh.bottom_radius=radius
	node.mesh.height=.012
	node.material_override=mat.duplicate()
	node.material_override.albedo_color=Color(tint,alpha)
	for item in [node,ring]:item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func particle(pos,vel,r,tint,life,gravity):
	if sparks.size()>(139 if reduced else 355):return
	sparks.append([tint,vel,life,gravity,life,Vector3.ONE*r,pos,Basis.IDENTITY])

func beam(a,b,r,tint,life):
	if a.distance_squared_to(b)<.00001:return
	var orientation=Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	sparks.append([tint,Vector3.ZERO,life,false,life,Vector3(r,a.distance_to(b),r),(a+b)*.5,orientation])

func update_sparks(dt):
	for group in effect_batches.values():group[1]=0
	for idx in range(sparks.size()-1,-1,-1):
		var fx=sparks[idx]
		fx[2]-=dt
		if fx[2]<=0:
			sparks.remove_at(idx)
			continue
		fx[6]+=fx[1]*dt
		var floor_y=.076
		if fx[3] and fx[6].y<.37:floor_y+=arena.terrain.height(Vector2(fx[6].x,fx[6].z))
		if fx[3] and fx[6].y>floor_y:
			fx[1].y-=dt*12
			fx[7]=fx[7].rotated(Vector3.RIGHT,dt*9)
		elif fx[3] and fx.size()==9:
			gun_fx.bounce(self,fx,floor_y)
		elif fx[3]:
			fx[6].y=floor_y-.001
			fx[1]=Vector3.ZERO
		var size=fx[5]*minf(1,fx[2]/fx[4]*3)
		var group=batch_for(fx[0])
		var mm=group[0]
		if group[1]==mm.instance_count:
			var previous=mm.buffer
			mm.instance_count*=2
			previous.resize(mm.instance_count*12)
			mm.buffer=previous
		mm.set_instance_transform(group[1],Transform3D(fx[7]*Basis.from_scale(size),fx[6]))
		group[1]+=1
	for group in effect_batches.values():group[0].visible_instance_count=group[1]

func update_effects(dt):
	arena.terrain.flush()
	arena.wreckage.update(self,dt)
	pyro.update(self,dt)
	gun_fx.tick(self,dt)
	update_sparks(dt)
	for label in numbers.duplicate():
		label[4]-=dt
		if label[4]<=0:numbers.erase(label)
	for d in drops.duplicate():
		d[4]-=dt
		d[2].position.y=arena.terrain.height(flat(d[2]))+.32+.104*sin(run_time*5.2)
		d[2].rotation.y=sin(run_time*3)*.6
		if not convoy.driving and flat(player).distance_to(d[0])<1.36:
			if d[1]==4:
				if player.health>=120 and d[4]>0:continue
				player.health=minf(120,player.health+(44 if pilot==2 or gear==7 else 26))
				sound.play("pickup")
			elif op.enabled and parts.size()>=3 and d[1] not in parts:
				if d[4]>0:continue
			elif state!="parts":attach(d[1])
			else:continue
		elif d[4]>0:continue
		remove_drop(d)
	for pool in pools.duplicate():
		pool[4]-=dt
		var t=clampf(1-pool[4]/1.34,0,1)
		pool[3].position=world(pool[0].lerp(pool[1],t),1.44*(1-t)+sin(t*PI)*2.94)
		pool[3].scale=Vector3.ONE*.391
		if t<1:particle(pool[3].position,Vector3.ZERO,.111,"bcf45d",.329,false)
		else:
			pool[3].visible=false
			if pool[4]>-1.29 and gear!=4 and flat(player).distance_to(pool[1])<1.96:injure(9,"ACID",pool[1],pool[5] if pool.size()>5 else "")
		if pool[4]<-1.29:
			pool[2].queue_free()
			pool[3].queue_free()
			pools.erase(pool)


func frames():
	preview=true
	seed(142)
	await get_tree().create_timer(.3).timeout
	await snapshot("menu")
	for index in [0,2,3,4,5]:
		room=index
		parts=[0,1]
		ranks=[1,1]
		primary=3 if index==5 else 1
		scrap=64
		begin(97)
		banner=0.
		run_time=8
		aim=Vector2(.83,-.56)
		mouse_mode=false
		if index==4:
			gun=4
			player.equip(4,parts)
		for frame in 123:
			if frame>74:
				firing=true
				if index!=5 and enemies.size():aim=flat(player).direction_to(flat(enemies[0]))
			tick(.016)
		firing=false
		if index==0:attach(0)
		if index==2:banner=0.0
		if index==5:timer=4.2
		await snapshot("room"+str(index+1))
	sound.settings(false,false)
	await get_tree().create_timer(.34).timeout
	get_tree().quit()

func snapshot(file):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../qa/"+file+".png"))


func land():
	shake=0.
	if story.zone==0:
		story.craft.recovery.finish(player)
		arena.terrain.impact(Vector2(-7.2,-3.68),1.74)
	state="play"
	player.visible=true
	player.weapon.visible=true
	player.position=Vector3.ZERO
	player.draw_motion=0.
	player.rotation=Vector3(0,atan2(aim.x,aim.y),0)
	player.animate(0.,0.,0.)
	camera.position=Vector3(0,23,27)
	camera.look_at(Vector3(0,.85,0))
	camera.size=13.9
	track(0)
	if mode=="expedition":expedition.enter(self)
	else:story.contact(self)
	hud.actions.clear()

func next_sector(path):
	room+=1
	if room>=8:
		room=0
		endless_cycle+=1
	if story_mode:story.zone=Story.PATHS[room][path]
	tools+=2
	begin(minf(120,player.health+21))
	if not preview:checkpoint()

func open_panel(target):
	option_origin=state
	state=target
	chosen_page=0
	release_controls()
	focus=0

func journal():
	if op.enabled:
		desk.open(self,"atlas")
		return
	open_panel("journal")

func armory():
	open_panel("armory")
	chosen_page=maxi(0,(primary-1)/8)

func extra_choice(action):
	if action.begins_with("key_"):
		binding=int(action.trim_prefix("key_"))
		return
	if action.begins_with("shift_"):
		var n=int(action.trim_prefix("shift_"))
		var axis=n%2
		var pos=stick_offset[n/2]
		pos[axis]=wrapi(int(pos[axis])+24,-48,72)
		stick_offset[n/2]=pos
		save_game()
		return
	if action.begins_with("mode_"):
		start(false,action.trim_prefix("mode_"))
		return
	if action.begins_with("gun_"):
		var index=int(action.trim_prefix("gun_"))
		primary=index
		gun=index
		ammo[index]=CAPACITY[index]
		reload_time=0
		player.equip(gun,parts)
		state=option_origin
		focus=0
		return
	if action.begins_with("slot_"):
		selected=int(action.trim_prefix("slot_"))
		if state=="parts":
			state=previous_state
			parts.remove_at(selected)
			ranks.remove_at(selected)
			var swap=pending_part
			if pending_drop:
				remove_drop(pending_drop)
				pending_drop=[]
			pending_part=-1
			attach(swap)
			if previous_state=="shop":supply.refresh(self)
			selected=parts.size()-1
		else:notify_player(PARTS[parts[selected]]+"    /    "+TRAITS[parts[selected]])
		return
	match action:
		"skip":
			if state=="departure":op.departure.finish(self)
			elif state=="flight":
				story.craft.park()
				pyro.reset()
				sparks.clear()
				update_sparks(0.)
				land()
			elif state=="evac":
				story.craft.engine.stop()
				finish(true)
		"interact":interact()
		"airstrike":convoy.request(self)
		"airfield","fort","range_map":
			if mode=="range":
				practice={"airfield":11,"fort":4,"range_map":-2}[action]
				begin(120)
		"dash":dash()
		"tool":use_tool()
		"journal":journal()
		"armory":armory()
		"options","modes":open_panel(action)
		"back":
			if state=="parts":
				if previous_state=="shop":scrap+=supply.cost
				pending_drop=[]
				pending_part=-1
				state=previous_state
			else:state=option_origin
			focus=0
		"more":
			chosen_page=(chosen_page+1)%(ceili((GUNS.size()-1)/8.) if state=="armory" else 6)
			focus=0
		"path0","path1":next_sector(1 if action=="path1" else 0)
		"advanced","keys","credits","settings":
			state="options" if action=="settings" else action
			binding=-1
			focus=0
		"touch_layout":
			release_controls()
			state="touch_layout"
			focus=0
		"close_layout":
			touch.reset(self)
			state="advanced"
			focus=0
		"stick_opacity":stick_opacity=.4 if stick_opacity>.95 else stick_opacity+.2
		"reset_layout":
			for key in ["stick_offset","stick_scale","stick_opacity","fixed_sticks","left_handed"]:
				set(key,defaults[key].duplicate() if defaults[key] is Array else defaults[key])
		"defaults":
			binds=KEY_DEFAULT.duplicate()
			for key in ["stick_offset","left_handed","fixed_sticks","stick_scale","stick_opacity","zone_dead","aim_assist","barrel_safe","three_pause","pad_dead"]:
				set(key,defaults[key].duplicate() if defaults[key] is Array else defaults[key])
			binding=-1
		"profile":
			if option_origin=="menu":change_profile()
		"captions":captions=not captions
		"lang":language=1-language
		"text_scale":text_scale=1. if text_scale>1.14 else text_scale+.08
		"pad_dead":pad_dead=.12 if pad_dead>=.29 else pad_dead+.06
		"safe_aim":barrel_safe=not barrel_safe
		"three_pause":three_pause=not three_pause
		"seed":chosen_seed=0 if chosen_seed else records.get("classic",{}).get("seed",87331)
		"hero":pilot=(pilot+1)%CHARACTERS.size()
		"cycle_tool":tool=(tool+1)%TOOL_NAMES.size()
		"restock":
			if scrap>=5:
				scrap-=5
				tools+=3
		"shake":shake_setting=(shake_setting+1)%4
		"blood":blood=(blood+1)%3
		"vibrate":vibration=not vibration
		"hand":left_handed=not left_handed
		"fixed":fixed_sticks=not fixed_sticks
		"stick_size":stick_scale=.8 if stick_scale>1.15 else stick_scale+.2
		"dead":zone_dead=.07 if zone_dead>.24 else zone_dead+.07
		"assist":aim_assist=(aim_assist+1)%3
		"quality":reduced=not reduced
		"limit":frame_limit=[30,60,90,120,0][([30,60,90,120,0].find(frame_limit)+1)%5]
		"fullscreen":
			var fullscreen=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"reset_range":
			if mode=="range":begin(120)
		"feral":
			if mode!="range":return
			training_pack=true
			for z in enemies:
				z.health=0
				z.queue_free()
			enemies.clear()
			for i in 8:
				spawn(1,flat(player)+Vector2.from_angle(i*TAU/8.+.4)*6.6,21+i)
			notify_player("MUTANTS")
		"wave":
			for i in mini(14,40-enemies.size()):spawn(i%6+1,Vector2.from_angle(i*2.4)*9)
		"graft":attach(random_part())
	if state in ["options","modes","advanced","keys"]:
		apply_options()
		save_game()

func notify_player(text):
	message=text
	message_time=2.14

func unlock(title):
	if drill.profile:return
	if not achievements.has(title):
		achievements.append(title)
		notify_player(title)

func random_part():
	return [0,1,2,3,5,6,7,8,9,10,11].pick_random()

func select_part():
	if parts.is_empty():return
	selected=(selected+1)%parts.size()
	notify_player(PARTS[parts[selected]]+"    /    "+TRAITS[parts[selected]])

func dash():
	if convoy.driving:return
	if dash_wait>0:return
	dash_time=.186
	dash_dust=0.
	dash_dir=walking.normalized() if walking.length()>.15 else aim
	if mobile and not controller:
		if stick.length()>.15:dash_dir=Vector2(stick.x,stick.y*1.48).normalized()
		elif last_walk!=Vector2.ZERO:dash_dir=last_walk
	player.start_roll(dash_dir)
	dash_wait=1.39 if gear==8 else 2.18
	if op.enabled:
		op.s.rolls+=1
		dash_wait*=maxf(.43,1.-.09*(op.build.s.gear[2]-1)-.22*op.build.perk("dash"))
		if op.build.s.gear[2]==4:hurt=maxf(hurt,.88)
	if pilot==8:blast(flat(player)+dash_dir*1.4,2.38,49)
	sound.play("click")

func nearest(p,r,skip=null):
	var found
	for z in enemies:
		if z==skip or z.health<=0 or not z.visible:continue
		var dist=p.distance_to(flat(z))
		if dist<r and (not story_mode or shot_limit(p,p.direction_to(flat(z)),dist)>=dist-.26):
			r=dist
			found=z
	return found

func burst(p,size,secondary=false):
	var center=world(p,.51)
	pyro.burst(self,p,size,secondary)
	var count=6 if secondary else (14 if reduced else 26)
	if not secondary:
		for j in (6 if reduced else 16):
			var direction=Vector2.from_angle(j*2.4)
			var origin=center+world(direction*size*.46,.26)
			var drift=world(direction*pyro.rng.randf_range(.83,2.4),pyro.rng.randf_range(.48,1.74))
			particle(origin,drift,pyro.rng.randf_range(.046,.096),"ffab39" if j%2 else "ff682a",pyro.rng.randf_range(1.59,2.86),false)
	for j in count:
		var dir=Vector2.from_angle(j*2.396+size)
		var trail=world(dir*pyro.rng.randf_range(3.9,7.23),pyro.rng.randf_range(1.56,6.36))
		var life=pyro.rng.randf_range(.39,.76)
		if j%2==0:
			sparks.append(["ffd978",trail,life,false,life,Vector3(.051,pyro.rng.randf_range(.48,1.47),.051),center+trail*.08,Basis(Quaternion(Vector3.UP,trail.normalized()))])
		particle(center,trail,pyro.rng.randf_range(.064,.15),"ffda75" if j%3 else "f58028",1.56,true)
	if not secondary:
		arena.wreckage.excavate(self,p,size)
		for enemy in enemies:
			if flat(enemy).distance_squared_to(p)<25.:enemy.position.y=arena.terrain.height(flat(enemy))
		if state=="play":player.position.y=arena.terrain.height(flat(player))
		if state!="flight":fx_field.kindle(self,p,size,5.6*size)
	shake=maxf(shake,.067*size)

func stain(p,r,tint,life):
	var size=Vector3(r,.028,r*randf_range(.56,1.06))
	sparks.append([tint,Vector3.ZERO,life,false,life,size,surface(p,.03),Basis(Vector3.UP,randf()*TAU)])

func detonate(p,r,amount,risky=false,source="BLAST",attacker=""):
	if op.enabled and not risky:
		r*=1.+op.build.perk("radius")*.14
		amount=roundi(amount*(1.+op.build.perk("breach")*.25+(.22 if op.build.job==7 else 0.)))
	if op.enabled:op.threat.noise(p,"blast",18.,3.5,1.5)
	fx_field.stats.explosions+=1
	fx_field.ignite(self,p,r,attacker)
	fx_field.smoke.append([p,1.78,.93])
	fx_field.warnings.append([.21,"glass",p])
	var intensity=clampf(r*.204,.48,1.29)
	burst(p,intensity)
	sound.play("boom")
	var before=kills
	arena.wreckage.pressure(self,p,r,amount)
	if op.enabled:op.front.pressure(self,p,r,amount)
	blast(p,r,amount,null,source)
	if kills-before>=10:unlock("CHAIN REACTION")
	if pilot==5:scrap+=kills-before
	if risky and flat(player).distance_to(p)<r*.55:injure(19,"BLAST",p,attacker)
	for barrel in arena.barrels:
		if barrel.size()==2 and p.distance_to(barrel[0])<=r:
			barrel.append(true)
			var arrival=Pyro.Shock.arrival(p.distance_to(barrel[0])/(intensity*Pyro.Shock.SIZE))
			incidents.append([arrival+.092,"barrel",barrel,attacker])

func use_tool():
	if convoy.driving:return
	if tools<=0 or tool_wait>0:return
	if mode=="expedition" and tool==7 and traps.filter(func(f):return f.kind==7).size()>=3:return
	if tool in [0,1,3,4]:player.toss=.37
	tools-=1
	tool_wait=.54
	var p=flat(player)
	var dest=resolve(p+aim*5.2,.22)
	var contact=nearest(dest,2.63)
	if contact:dest=flat(contact)
	if tool>=8 or tool==5:
		blast(p+aim*1.26,2.34,[0,0,0,0,0,34,0,0,137,76][tool])
		sound.play("crush")
		if tool==8:
			arena.wreckage.shot(self,p+aim*shot_limit(p,aim,2.),aim,124.)
		if tool==5:
			fx_field.caption_time=0.
			fx_field.extinguish(p,5.)
			for pool in pools:pool[4]=-2.
			for field in traps:
				if field.kind==1:field.life=0
		if tool==9:slow_time=.2
		for j in 21:
			particle(player.position+Vector3.UP,world(aim.rotated(randf_range(-.94,.94))*4,randf()),.26,"c9d6df" if tool==5 else "f6bc50",.46,false)
		return
	if tool==1:fx_field.ignite(self,dest,2.64)
	if tool in [2,6,7]:dest=resolve(p+aim*1.56,.31)
	if tool==0:
		lob(p,dest,167,.86,"GRENADE")
		return
	var radius=[0.,2.64,1.57,3.2,2.,0.,1.37,1.12][tool]
	var tint=["","f65829","ffb246","ffd986","96dade","","bb9d77","ffde6b"][tool]
	place_tool(tool,dest,radius,tint,aim,18. if tool==2 else 8.,0.)
	sound.play("click")

func place_tool(kind,dest,radius,tint,heading,life,wait):
	var root=disc(dest,radius,tint,.18)
	var g=Geo.new()
	if kind==6:
		for i in 3:g.box(Vector3(0,.22+i*.35,0),Vector3(2.53,.26,.24),"b17647")
		root.rotation.y=atan2(heading.x,heading.y)
	elif kind==7:
		g.rod(Vector3.ZERO,Vector3(0,.88,0),.168,"4f5048")
		g.box(Vector3(0,.94,0),Vector3(.58,.44,.71),"715738")
		g.rod(Vector3(0,.95,.33),Vector3(0,.95,1.34),.086,"26252a")
	else:
		g.solid(Vector3(0,.218,0),Vector3(.5,.37,.5),tint)
		if kind==3:
			var light=OmniLight3D.new()
			root.add_child(light)
			light.position=Vector3.UP
			light.omni_range=9
			light.light_energy=2.7
	g.build(root)
	traps.append({"kind":kind,"pos":dest,"radius":radius,"model":root,"life":life,"wait":wait,"tint":tint,"heading":heading})

func lob(start,dest,dmg,life,source="BLAST"):
	if op.enabled and incidents.size()>42:return
	var shell=object("e5a742")
	shell.scale=Vector3.ONE*.245
	shell.position=world(start,1.12)
	incidents.append([life,"shell",shell,start,dest,dmg,life,disc(dest,2.96,"ffb748",.123),source])

func advance(dt):
	fx_field.track(self,dt)
	dash_wait=maxf(0,dash_wait-dt)
	dash_time=maxf(0,dash_time-dt)
	message_time=maxf(0,message_time-dt)
	tool_wait=maxf(0,tool_wait-dt)
	stowed+=dt
	heat=maxf(0,heat-dt*2.4)
	if gear==3 and previous_weapon>=0 and stowed>=2.3:ammo[previous_weapon]=CAPACITY[previous_weapon]
	if dash_time>0:
		dash_dust-=dt
		while dash_dust<=0.:
			dash_dust+=.031
			var side=dash_dir.orthogonal()*sin(dash_time*72.)
			pyro.emit(Pyro.DUST,player.position+world(side*.17,.09),world(-dash_dir*.61+side*.52,.33),.58,.37,.04,.39)
	if buddy:
		var victim=hound.step(self,buddy,dt,"hound",true,0,Vector2.ZERO,null)
		bite_wait-=dt
		if victim and flat(victim).distance_to(flat(buddy))<.95 and bite_wait<=0 and hound.clear(self,flat(buddy),flat(victim)):
			damage(victim,32,flat(buddy).direction_to(flat(victim)))
			bite_wait=.62
	for event in incidents.duplicate():
		event[0]-=dt
		if event[1]=="volley":Feral.volley(self,event)
		if event[1]=="landing":Feral.landing(event)
		if event[1]=="shell":
			var t=1.-event[0]/event[6]
			event[2].position=world(event[3].lerp(event[4],t),1.12*(1-t)+sin(t*PI)*3)
		if event[0]>0:continue
		incidents.erase(event)
		match event[1]:
			"fuel":
				burst(event[2],.95)
				blast(event[2],3.44,117)
				sound.play("boom")
			"barrel":
				if arena.barrels.has(event[2]):explode(event[2],event[3] if event.size()>3 else "")
			"shell":
				event[2].queue_free()
				event[7].queue_free()
				detonate(event[4],3.32,event[5],false,event[8])
			"echo":
				if is_instance_valid(event[2]) and event[2].health>0:
					beam(event[2].position+Vector3.UP,player.position+Vector3.UP,.045,"d4ecff",.124)
					damage(event[2],event[3],-aim)
			"blast":
				var attacker=event[4] if event.size()>4 else ""
				if event[3]==14:pools.append([event[2],event[2],disc(event[2],1.96,"bcf945",.31),object("abef38"),.21,attacker])
				else:detonate(event[2],3.4,119,pilot!=3 or event[3]==1,"BLAST",attacker)
			"smash":Feral.smash(self,event)
			"strike":
				event[3].queue_free()
				if is_instance_valid(event[4]) and event[4].health>0:
					burst(event[2],.58)
					sound.play("shock")
					if flat(player).distance_to(event[2])<event[5]:injure(event[6],"SPECIAL ATTACK",event[2],attack_id(event[4]))
			"tunnel":
				if is_instance_valid(event[2]) and event[2].health>0:
					event[2].position=world(event[3])
					event[2].visible=true
				event[4].queue_free()
			"nest":
				for i in 3:
					var point=event[2]+Vector2.from_angle(i*2.1)
					if op.enabled:op.threat.spawn(self,point,0,false,10,-1,"nest")
					else:spawn(3,point)
	for field in traps.duplicate():
		field.wait-=dt
		field.life-=dt
		var victim=nearest(field.pos,9 if field.kind==7 else field.radius)
		if field.kind==1 and field.wait<=0:
			field.wait=.21
			blast(field.pos,field.radius,23)
			for j in (4 if reduced else 7):
				var pos=world(field.pos+Vector2.from_angle(pyro.rng.randf()*TAU)*pyro.rng.randf()*2,.33)
				pyro.flame(pos,1.07)
				if j==0:pyro.smoke(pos,1.59)
		if field.kind==2 and victim:
			detonate(field.pos,3.49,154)
			field.life=0
		if field.kind==7 and victim and field.wait<=0:
			field.wait=.22
			var dir=field.pos.direction_to(flat(victim))
			field.model.rotation.y=atan2(dir.x,dir.y)
			beam(world(field.pos,1),victim.position+Vector3.UP,.023,"f3c478",.071)
			damage(victim,26,dir,false,false,"TURRET")
		if field.life<=0:
			field.model.queue_free()
			traps.erase(field)


const MUTANTS=["WALKER","BOMBER","SIREN","RIOT","CRAWLER","LEAPER","TONGUE","BROOD","WELDER","DORMANT","BONE GUARD","MEDIC","BLACKOUT","PACK LEADER","BLOATER","THIEF","BURROWER","ROAD CREW","SHEDDER","TETHER","ELECTRICIAN"]+Feral.NAMES
const MUTANT_HINTS=["Keep your distance","Explosive tank","Calls reinforcements","Break the shield","Low profile","Leaps at your feet","Pulls you closer","Spawns a clutch","Burns on death","Ambushes at close range","Armor regrows","Heals nearby enemies","Drains the flashlight","Summons hounds","Volatile gas","Steals grafts","Surfaces behind you","Wide swinging strike","Sheds its shell","Moves with its pack","Shock field"]+Feral.HINTS
const BOSSES=["THE BUTCHER","FUEL KING","THE WARDEN","HIVE MOTHER","BELL RINGER","THE GATOR","THE TWINS","PATIENT ZERO","THE CRANE","THE MASS"]
const RECIPES=[
	[0,5,"Echo shot on critical hit"],[1,9,"Sonic reload"],[2,3,"Corrosive splinters"],
	[7,10,"Forked ricochet"],[6,8,"Feed on each kill"],[11,5,"Arc through weak spots"],
	[9,3,"Volatile reload"],[0,7,"Returning tendon"],[2,6,"Overheal into armor"],[1,1,"Rank 3 sonic throw"]]


func warning_circle(z,point,r,delay,amount):
	var marker=disc(point,r,"ff5824",.26)
	incidents.append([delay,"strike",point,marker,z,r,amount])

func special_attack(z,p,dir,dist,dt):
	if z.mutation>=21:return Feral.attack(self,z,p,dir,dist,dt)
	var boss=z.kind==7
	var type=z.boss_type+21 if boss else z.mutation
	var multiplier=1.
	if not z.visible:return 0.
	if type==9:
		if dist<5 or z.health<z.vitality:z.primed=true
		return 1.68 if z.primed else 0.
	if type==18 and z.shield<=0:multiplier=1.74
	if type==19 and enemies.size()>5:multiplier=1.41
	if type in [1,5,15]:multiplier=1.24
	if type==1 and dist<1.32:
		damage(z,128,dir)
		return 0.
	if z.frozen>0 or dist>12:return multiplier
	z.variant_timer-=dt
	if z.variant_timer>0:return multiplier
	var phase=2 if z.health<z.vitality*.333 else (1 if z.health<z.vitality*.667 else 0)
	z.variant_timer=(3.85-.76*phase) if boss else 5.2
	var target=flat(player)
	match type:
		2,13,24:
			sound.play("howl")
			if enemies.size()<21:
				for j in (3 if boss else 2):
					spawn(8 if type==13 else 3,p+Vector2.from_angle(j*2.7))
			if boss:warning_circle(z,target,2.28,1.19,19)
		5,21,26:
			if z.primed:
				z.rush=.99
				z.primed=false
			else:
				z.focus_point=target+dir*.82
				z.primed=true
				beam(z.position+Vector3.UP*.24,world(z.focus_point,.24),.039,"ff812d",.69)
				z.variant_timer=.71
				if type==26:warning_circle(z,target,2.18,1.24,21)
		6,29:
			if gear!=0 and shot_limit(p,dir,dist)>=dist-.12:
				beam(z.position+Vector3.UP,player.position+Vector3.UP,.063,"ac4039",.29)
				player.position=surface(resolve(target-dir*minf(1.65,dist*.5),.34))
			if boss:warning_circle(z,p,3.12,.95,23)
		10,23:
			z.shield=70 if boss else 31
			if z.plate:z.plate.visible=true
			if boss:
				for i in 3:warning_circle(z,target+dir.orthogonal()*(i-1)*2.9,1.65,.91,14)
		11,28:
			for other in enemies:
				if other!=z and flat(other).distance_to(p)<5 and other.health<other.vitality:
					other.health=minf(other.vitality,other.health+21)
					beam(z.position+Vector3.UP,other.position+Vector3.UP,.046,"abf26a",.23)
			if boss:
				for j in 2:
					var goal=target+dir.orthogonal()*(j-.5)*2.73
					pools.append([p,goal,disc(goal,1.96,"bcf945",.31),object("abef38"),1.34,attack_id(z)])
		12,25:
			dark_time=1.74
			sound.play("alarm")
			if boss:
				warning_circle(z,target,2.74,1.22,22)
				warning_circle(z,p,3.26,1.08,18)
		16:
			var goal=resolve(target+aim*1.71,.4)
			z.visible=false
			z.cooldown=1.48
			incidents.append([.86,"tunnel",z,goal,disc(goal,.863,"906146",.33)])
		17,20:
			if dist<3.76:warning_circle(z,p,2.61 if type==17 else 3.42,.81,15)
			else:z.variant_timer=.47
		22,27,30:
			var count=2+phase
			for i in count:warning_circle(z,target+Vector2.from_angle(TAU*i/count+run_time)*1.37,1.92,.9+i*.17,17)
			if type==27 and enemies.size()<22:spawn(6,p+dir.orthogonal())
			if type==30 and enemies.size()<22:spawn(8,p-dir.orthogonal())
			if type==22:detonate(p,2.81,8)
	return multiplier


# A renamed desktop project has a new user:// directory. Never modify the old saves.
func import_legacy_profiles():
	if not OS.has_feature("pc"):return
	var folder=OS.get_user_data_dir().get_base_dir().path_join("RotGun")
	if not DirAccess.dir_exists_absolute(folder):return
	for name in ["active","player","backup","player2","backup2","player3","backup3"]:
		var src=folder.path_join(name+".cfg")
		var dst="user://"+name+".cfg"
		if FileAccess.file_exists(dst) or not FileAccess.file_exists(src):continue
		if ConfigFile.new().load(src)==OK:
			if DirAccess.copy_absolute(src,ProjectSettings.globalize_path(dst))!=OK:push_warning("Profile import failed: "+name)
