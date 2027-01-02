class_name Battle
extends Node3D
## One stage: drag to walk, guns fire by themselves, one button swaps the gun.
## Gun one marks the infected with its element, the first volley of gun two sets the reaction off.

signal done(result: Dictionary)

## how each gun's round looks in flight: [width of the streak, length factor, white core]
const SHOT_LOOK := {"smg": [0.08, 1.0, false], "rifle": [0.1, 1.7, true], "minigun": [0.06, 2.1, true], "shotgun": [0.12, 0.55, false],
	"sniper": [0.16, 2.6, true], "nailgun": [0.05, 0.5, false], "bow": [0.07, 1.9, false], "sawgun": [0.3, 1.0, false],
	"pistols": [0.09, 0.9, true], "ricochet": [0.12, 1.4, true]}
## damage numbers by element: fire, shock, ice, acid. Shock is a deeper blue than its sign so it cannot be taken for ice.
const NUM_COL := [Color("ff8a2a"), Color("4f9bff"), Color("c4f5ff"), Color("b4f03a")]
const AIM_COS := 0.78     # the stick aims at what stands within about 39 degrees of where it points
const SC := 1.15          # bodies a little larger than life, so they read on a phone
const VIEW_W := 11.5      # metres of ground across the screen at the hero
const PITCH := 52.0
# The pack (the owner, 2027-01-03: many more at once, and more health). About twice as many stand on the road, every body
# takes more to bring down, a bite of the common ones hurts less because there are more mouths, the counts of a stage grow
# and what they drop is rarer, so a stage pays as much as before.
const CROWD := 2.2
const CROWD_MAX := 56
const MORE_HP := 1.6         # every body but the big ones
const BOSS_HP := 1.15
const THIN_DMG := 0.62
const MORE := 1.6            # bodies to put down in a stage, against the old count
static var trial := {}     # qa/moments.gd tries other values here: view, pitch, shadow, sun, ambient, ring
const REACH_UP := 2.0      # a body higher than this is out of reach of blades and of fire on the ground
const TEMP_GUNS := ["minigun", "flamethrower"]

class GunRt:
	var def: Dictionary
	var el := -1
	var form := -1
	var ammo := 0
	var reload := 0.0
	var power := 1.0
	var ramp := 0.0
	var nodes: Array = []
	var temp := 0.0
	var branch := -1    # a living gun: 0 ravenous, 1 symbiote
	var mut := -1       # a mutation picked up in this stage
	var fresh := 0      # shots left of the boost after a swap
	var charge := 0.0   # a railgun fills while it is not firing
	var lock = null     # the body a laser is on
	var heat := 0.0     # how long it has stayed there, 0 to 1

class Zed:
	var kind: String
	var def: Dictionary
	var rig: Rig
	var pos: Vector2
	var hp: float
	var max_hp: float
	var spd: float
	var dmg: float
	var r: float
	var state := 0          # 0 rising, 1 chasing, 2 winding up, 3 dead, 5 special move
	var t := 0.0
	var mark := -1
	var mark_t := 0.0
	var react_cd := 0.0
	var slow := 0.0
	var freeze := 0.0
	var stun := 0.0
	var anchor := Vector2.INF      # a thing that stands where it was put (the Hive Spire)
	var sacs := 5                  # acid sacs the Spire still has
	var alt := 0.0                 # height over the ground (only what flies)
	var fall := 0.0                # speed of its fall
	var cuts := 0                  # blade strikes taken in this low pass
	var turn_n := 0                # how many moves it has made
	var lane := Vector2.ZERO       # the way it dives
	var brood_t := 3.0
	var size0 := 1.0
	var brittle := 0.0
	var burn := 0.0
	var burn_dps := 0.0
	var chill := 0
	var flash := 0.0
	var drip := 0.0
	var elite := false
	var weak := -1
	var boss := false
	var knock := Vector2.ZERO
	var atk_cd := 0.0
	var move := ""
	var move_t := 0.0
	var move_p := Vector2.ZERO
	var num_t := 0.0
	var num_acc := 0.0
	var num_el := -1
	var end := 0         # what the dead body does: 0 lies, 1 breaks as ice, 2 melts, 3 lies charred, 4 has burst
	var hold := 4.2      # seconds it lies before it goes
	var flinch_at := -9.0
	var ally := false
	var life := 0.0
	var face := 0.0
	var charging := false
	var hit_once := false
	var phase := 0
	var revived := false      # the Deathless has already got back up
	var nails := 0            # nails waiting for the swap
	var pool_t := -9.0        # when a pool last hurt it (big ones take one pool at a time)
	var lay := 0.0            # time to the next thing it does by itself (heal, lay, aim)
	var learned: Array = []   # big moves the Deathless has picked up
	var perk := ""
	var shield := false
	var haste := 0.0
	var push := Vector2.ZERO       # from the bodies beside it
	var way := Vector2.ZERO        # round the walls, looked up every third frame
	var was_at := Vector2.ZERO     # a body that gets nowhere is brought round another way
	var was_t := 0.0
	var late := 0.0                # animation time it still has to catch up with
	var ward := 0.0
	var courier := false
	var run_dir := -1.0   # a carrier runs up the road (-1) or, when it starts near the far end, back down it (1)
	var perk_t := 0.0
	var carrier := false
	var drops := true

class Shot:
	var kind: String
	var pos: Vector3
	var prev: Vector3
	var vel: Vector3
	var dmg: float
	var el: int
	var form: int
	var life: float
	var pierce: int
	var hit: Array = []
	var bounce := 0
	var col: Color
	var radius := 0.0
	var knock := 0.0
	var tail := 1.0      # how long its streak is drawn
	var core := false    # a white line inside the coloured one
	var wall := 1.0      # what a wall takes from it: the gun's plain damage, before upgrades
	var rico := 0        # skips left: on a hit it turns to the nearest other body
	var cluster := 0     # bomblets it throws out when it goes off
	var arc_h := 3.2     # how high a lobbed shell climbs
	var arc_from: Vector3
	var arc_to: Vector3
	var arc_t := 0.0
	var arc_d := 1.0
	var back := false
	var node: Node3D
	var enemy := false
	var w := 0.09
	var pin := false    # a nail: stays in the body until the next swap
	var saw := false    # a blade: bounces off the kerbs

## One who fights beside the hero: a drone, a rifleman, a dog or a robot. Nothing can hurt it.
class Pal:
	var kind := ""
	var pos := Vector2.ZERO
	var node: Node3D
	var rig: Rig
	var life := -1.0     # seconds left; below zero it stays for the whole stage
	var fire := 0.0
	var slot := 0
	var boost := 0.0     # a swap or the ultimate has it work faster
	var el := -1         # the element it was handed by a swap
	var prey: Zed
	var lunge := false   # a dog sent at one body
	var gait := 0.0      # the dog: phase of its stride, how much it runs, a bite under way
	var run := 0.0
	var bite := 0.0
	var face := 0.0

var pals: Array[Pal] = []
var pals_made := false
var taunt_p := Vector2.INF     # where the robot stands: the infected near it go for it
var taunt_t := 0.0
var storm_t := 0.0
# what the skill tree gives (see D.TREE)
var t_pierce := 0
var t_med := 1.0
var t_hurt := 1.0
var t_inv := 0.0
var t_will := false
var will_used := false
var t_window := false
var t_skill := 1.0
var t_pal := 1.0
var t_steady := 0.0
var t_boom := 1.0
var t_flow := false
var _sac_at := -9.0
var shield_node: Node3D
var stage: Dictionary
var arena: Arena
var fx: Fx
var cam: Camera3D
var hud: Node
var rng := RandomNumberGenerator.new()
var time := 0.0
var over := false
var paused := false
signal _revive_answer(ok: bool)
signal _card_answer(id: String)
const OPEN_MODES := ["", "elite", "night", "daily", "weekly", "endless"]    # the range keeps the straight road
var opt := {}                     # {"mode": "", "rules": [...], "wild": bool (the pilot's choice)}
var rules: Array = []
var wild := false
var r_hp := 1.0
var r_spd := 1.0
var r_rate := 1.0
var r_elite := 1.0
var r_hurt := 1.0
var r_dmg := 1.0
var r_bloat := false
var e_hp := 1.0                   # endless: grows with the wave
var e_dmg := 1.0
var wave_lv := 0
var boss_at := 75.0
var n_boss := 0
var foam_p := Vector2.ZERO        # the firefighter's foam
var foam_t := 0.0
var strafes: Array = []           # the pilot's helicopter passes
var cannon_t := 0.0
var fuel: Array = []              # puddles of fuel that wait for a flame
var pull_t := 0.0                 # the Storm Core drags the hero in
var tether_cd := 0.0
var core_t := 0.0                 # reactor: time since the first core
var tank_hp := 100.0              # the tanker being filled
var tank_node: Node3D
var twin_wait := 0.0              # one twin is down: time left to drop the other
var twin_down: Dictionary = {}
var rule_n := 0
var squeeze := 0.0                # hive: how far the flesh walls have closed in
var _reacts_seen := -1
var wall_nodes: Array = []
var carrier_at := 22.0
var mark_time := D.MARK_TIME
var c_med := 1.0
var c_rate := 1.0
var c_dmg := 1.0
var c_reload := 1.0
var c_scrap := 1.0
var c_wave := false
var c_leech := false
var cards: Array = []
var picks := 0
var ub := 0                       # branch of the ultimate: 0 none, 1 or 2
var ult_dmg := 1.25
var ult_guard := 1.0
var fork: Array = []
var _rules_told := false
var chill_t := 0.0                # the hero is slowed
var rule_t := 0.0                 # clock of the region's own rule
var still_t := 0.0
var _last_pos := Vector2.ZERO
var gates: Array = []             # lockdown: {"z": float, "node": Node3D, "shut": bool}
var hero_lamp: OmniLight3D
var dark := 0.0
var hunt_got := 0
var hunt_lost := 0
var hunt_wait := 0.0
var fork_nodes: Array = []
var drag := Vector2.ZERO
var lunge_t := 0.0                # a blade's step onto its target
var lunge_cd := 0.0
var lunge_dir := Vector2.ZERO
var cuts_due: Array = []          # cuts whose edge has not landed yet
var cut_i := 0
var cut_name := "s1"
var storm_a := 0.0                # the turn of the body in the Blade Storm
var auto := false                 # test pilot plays by itself
var hand_cards := false          # the pilot plays, but the cards wait for a finger (qa/fight.gd)
var auto_cards := false           # a scripted walk for the camera takes the first card, so the film never waits

# hero
var hdef: Dictionary
var hero: Rig
var hpos := Vector2(0, 2)
var hface := PI
var hp := 100.0
var max_hp := 100.0
var guns: Array[GunRt] = []
var cur := 0
var temp_gun: GunRt
var swap_cd := 0.0
var foot_t := 0.0
var _dead_n := 0
var _wall_num := 0.0
var walls_broken := 0          # pieces of wall that shots have brought down in this stage
var _wall_at := -9.0
var _stop := 0.0          # a few hundredths of a second of near stillness on a heavy kill
var _stop_at := -9.0
var groan_t := 2.0
var swap_bonus := 0.0
var ult := 0
var ult_t := 0.0
var target: Zed
var retarget := 0.0
var fire_t := 0.0
var invuln := 0.0
var dash_t := 0.0
var dash_dir := Vector2.ZERO
var hpower := 1.0
var alt := 0
var first_pierce := false
var dead := false
var decoy := Vector2.INF
var decoy_t := 0.0
var turret: Dictionary = {}
var mines: Array = []
var revive_used := false
# choices of the hero's four skill nodes
var n_elite := 1.0
var n_low := 1.0
var swap_cd_max := D.SWAP_CD
var react_mult := 1.0
var ult_need := D.ULT_NEED
var ult_len := 6.0

# world
var zeds: Array[Zed] = []
var shots: Array[Shot] = []
var pools: Array = []      # lasting ground effects: {p, r, t, dps, el}
var pickups: Array = []
var barrels: Array = []    # things that blow up: {p, r, hp, el, node}
var stats := {"kills": 0, "reacts": 0, "swaps": 0, "hurt": 0.0, "good_swaps": 0, "scrap": 0, "blueprint": 0, "core": 0}
var steps: Array = []
var step_i := 0
var step_t := 0.0
var step_kills := 0
var spawn_t := 1.0
var objective := ""
var progress := 0.0
var goal_pos := Vector2.INF
var goal_r := 0.0
var boss: Zed
var truck: Node3D
var truck_z := 0.0
var wall_z := 0.0
var survivor: Rig
var heli: Node3D
var falling := false                # a flying boss is on its way down
var _slow := 0.0
var _goal_ring: MeshInstance3D
var _me_mark: MeshInstance3D       # the ring under the hero, in the colour of the element in hand
var _mark_beat := 0.0
var _coming: Array = []           # bodies on their way: [kind, place, elite, thin]; one a frame, so a wave never stops the picture
var _raw := 0.0
var _ease := 1.0                  # a slow phone gets a smaller pack
var _ease_t := 0.0
var _ease_at := 0
var _zoom := 1.0
var _won := false                  # the last moment: the camera goes in on the hero
static var _buzz_at := 0


func setup(a) -> void:
	if a is Array:
		opt = a[1]
		a = a[0]
	stage = D.stage(int(a))
	var mode: String = opt.get("mode", "")
	match mode:
		"elite":
			stage.power *= 1.45
			r_dmg = 1.2
			r_elite = 3.0
		"night":
			stage.power *= 2.0
			r_dmg = 1.45
			r_elite = 4.0
		"weekly":
			stage.power *= 1.3
			r_dmg = 1.15
		"endless":
			stage.mission = "endless"
			stage.vi = "Vô tận"
			stage.en = "Endless"
	for id: String in opt.get("rules", []):
		_add_rule(id)


func _add_rule(id: String) -> void:
	if id in rules:
		return
	rules.append(id)
	match id:
		"horde":
			r_rate *= 1.4
		"tough":
			r_hp *= 1.5
		"fast":
			r_spd *= 1.25
		"elites":
			r_elite *= 4.0
		"fragile":
			r_hurt *= 1.4
		"slowswap":
			swap_cd_max += 2.0
		"nomed":
			c_med = 0.0
		"shortmark":
			mark_time = 2.0
		"bloat":
			r_bloat = true


func _ready() -> void:
	rng.seed = stage.n * 7919 + 13
	var length: float = {"kill": 80.0, "swarm": 66.0, "hold": 56.0, "generator": 128.0, "escort": 168.0, "elite": 64.0,
		"rescue": 136.0, "flee": 196.0, "bomb": 100.0, "alpha": 58.0, "endless": 66.0, "hunt": 170.0,
		"pump": 56.0, "cores": 124.0, "nests": 136.0, "survive": 60.0, "sweep": 90.0, "siege": 60.0}[stage.mission]
	# the modes in OPEN_MODES are played on the earlier game's map; {"open": false} forces the straight road
	if opt.get("open", OPEN_MODES.has(opt.get("mode", ""))) and ArenaOpen.known(stage.region):
		# the stage lies on a road of the earlier game's map; this node is turned onto that road
		var ao := ArenaOpen.new()
		arena = ao
		add_child(arena)
		ao.setup_open(stage.region, length, stage.n * 31 + 5, stage.index)
		transform = ao.frame3
	else:
		arena = Arena.new()
		add_child(arena)
		arena.setup(stage.region, length, stage.n * 31 + 5)
	if opt.get("boss", "") == "gunship":
		Heli.warm()
	fx = Fx.new()
	add_child(fx)
	if arena.open:
		fx.ground = arena.ground
	Sfx.ambience("wind_loop")
	cam = Camera3D.new()
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.fov = 34.0
	cam.far = 120.0
	add_child(cam)
	cam.make_current()       # the earlier world brings cameras of its own
	fx.cam = cam
	_make_hero()
	_mission()
	_barrels()
	hud = load("res://src/hud.gd").new()
	hud.battle = self
	add_child(hud)
	fx.text.connect(hud.world_text)
	fx.number.connect(hud.world_number)
	_camera(1.0)
	Sfx.tune("battle")


# ------------------------------------------------------------------ hero
func _make_hero() -> void:
	hdef = D.hero(G.s.hero)
	var st: Dictionary = G.hero_state()
	# The level gives health only. What the hero's own moves hit for follows the guns carried (set once they are made).
	hpower = 1.0
	max_hp = hdef.hp * D.hero_hp(st.lv)
	var saved: Dictionary = st.get("tree", {})
	var left: int = D.tree_points(int(st.lv))      # never more ranks than the level has points for
	var rk := {}
	for nd: Dictionary in D.TREE:
		var r: int = mini(mini(int(saved.get(nd.id, 0)), int(nd.max)), left)
		left -= r
		rk[nd.id] = r
	c_dmg *= 1.0 + 0.04 * rk.a1
	c_rate *= 1.0 + 0.04 * rk.a2
	n_elite = 1.0 + 0.08 * rk.a3
	n_low = 1.0 + 0.08 * rk.a4
	c_reload *= 1.0 - 0.06 * rk.a5
	t_pierce = rk.a6
	max_hp *= 1.0 + 0.06 * rk.b1
	var spd_k: float = 1.0 + 0.03 * rk.b2
	t_med = 1.0 + 0.1 * rk.b3
	t_hurt = 1.0 - 0.04 * rk.b4
	t_inv = 0.15 * rk.b5
	t_will = rk.b6 > 0
	swap_cd_max -= 0.2 * rk.c1
	react_mult *= 1.0 + 0.07 * rk.c2
	mark_time += 0.6 * rk.c3
	ult_need = maxi(4, ult_need - int(rk.c4))
	ult_len += 1.0 * rk.c5
	t_window = rk.c6 > 0
	t_skill = 1.0 + 0.12 * rk.d1
	if D.PAL_HEROES.has(hdef.id):
		t_pal = 1.0 + 0.12 * rk.d2
	else:
		t_steady = 0.15 * rk.d2
	t_boom = 1.0 + 0.25 * rk.d3
	t_flow = rk.d4 > 0
	hdef = hdef.duplicate()
	hdef.spd = hdef.spd * spd_k
	ub = int(st.get("ult", 0)) if int(st.rank) >= 2 else 0
	# the shelter's rooms
	max_hp *= 1.0 + G.room_v("infirmary") * 0.01
	t_med += G.room_v("kitchen") * 0.01
	react_mult *= 1.0 + G.room_v("lab") * 0.01
	c_reload *= 1.0 - G.room_v("depot") * 0.01
	t_pal *= 1.0 + G.room_v("kennel") * 0.01
	n_elite *= 1.0 + G.room_v("radio") * 0.01
	if hdef.id == "medic":
		ult_guard = 0.6 if ub == 1 else 1.0
		ult_dmg = 1.25 * (1.3 if ub == 2 else 1.0)
	elif hdef.id == "ghost" and ub == 2:
		ult_dmg = 1.25 * 1.45
	elif hdef.id == "sniper" and ub == 2:
		ult_len += 3.0
	elif hdef.id == "courier" and ub == 1:
		ult_len += 3.0
	hp = max_hp
	hero = Rig.make(G.hero_model(hdef.id), "hero", true, "chars", true)
	hero.scale = Vector3.ONE * SC
	add_child(hero)
	if int(st.rank) > 0:
		hero.inst("edge", Color(Kit.TIER[mini(int(st.rank), 3)], 0.65))    # a breakthrough shows in the outline
	for id: String in G.s.guns:
		guns.append(_gun(id))
	if hdef.has("guard"):
		shield_node = shield_model()
		hero.add_child(shield_node)
	var glv := 0.0
	for id: String in G.s.guns:
		glv += float(G.gun_state(id).lv) / maxf(1.0, float(G.s.guns.size()))
	hpower = D.skill_power(glv)
	_show_gun()


func _gun(id: String, temp := 0.0) -> GunRt:
	var g := GunRt.new()
	g.def = D.gun(id)
	var st: Dictionary = G.gun_state(id)
	g.el = g.def.innate if g.def.innate >= 0 else int(st.el)
	g.form = int(st.form)
	g.power = D.gun_power(st.lv, st.tier)
	g.branch = int(st.get("branch", -1)) if int(st.tier) >= 3 else -1
	g.ammo = g.def.mag
	g.temp = temp
	if temp > 0.0:
		g.power = D.gun_power(maxi(1, G.gun_state(G.s.guns[0]).lv), 1) * 1.3
	return g


static func gun_model(id: String) -> Node3D:
	return Rig.gun_model(id)


func gun() -> GunRt:
	return temp_gun if temp_gun else guns[cur]


func other() -> GunRt:
	return guns[1 - cur]


func _show_gun() -> void:
	hero.equip(gun().def.id, hdef.h)
	# a mutated or living gun carries a lump of flesh that glows
	var g := gun()
	if g.mut >= 0 or g.branch >= 0:
		var col: Color = D.MUTS[g.mut].col if g.mut >= 0 else Color("ffcc3e")
		for n: Node3D in hero.gun_nodes:
			for k in 3:
				var blob := MeshInstance3D.new()
				var sm := SphereMesh.new()
				sm.radius = 0.05 + 0.02 * k
				sm.height = sm.radius * 2.0
				sm.radial_segments = 10
				sm.rings = 5
				blob.mesh = sm
				var m := StandardMaterial3D.new()
				m.albedo_color = col.darkened(0.25)
				m.emission_enabled = true
				m.emission = col
				m.emission_energy_multiplier = 1.6
				blob.material_override = m
				blob.position = Vector3(0.03 * (k - 1), 0.05 + 0.02 * k, g.def.len * (0.12 + 0.16 * k))
				n.add_child(blob)


func el_col(el: int) -> Color:
	return D.EL_COL[el] if el >= 0 else Color(1.0, 0.9, 0.55)


func swap() -> void:
	if swap_cd > 0.0 or dead or over or time < 0.3:
		return
	if temp_gun:
		_drop_temp()
	var marked := marked_count()
	var from := guns[cur]
	cur = 1 - cur
	swap_cd = maxf(0.6, swap_cd_max - (1.0 if from.mut == 8 or guns[cur].mut == 8 else 0.0))
	swap_bonus = 2.2 if t_window else 1.4
	if t_flow and ult_t > 0.0:
		swap_cd = minf(swap_cd, 0.8)
	invuln = maxf(invuln, t_steady)
	fire_t = 0.0
	stats.swaps += 1
	if marked >= 3:
		stats.good_swaps += 1
	_show_gun()
	guns[cur].fresh = 6
	_mark_beat = 1.0
	var p3 := v3(hpos)
	# the new element sweeps out; every marked body lights up in the colour of what is about to happen to it
	var sweep := clampf(2.2 + marked * 0.45, 2.2, 5.0)
	fx.wave(p3, sweep, el_col(guns[cur].el), 0.55 if marked < 3 else 0.9)
	if marked > 0 and guns[cur].el >= 0:
		for z in zeds:
			if z.state != 3 and not z.ally and z.mark >= 0 and z.mark != guns[cur].el:
				fx.ring(v3(z.pos), z.r + 0.9, el_col(guns[cur].el), 0.45)
	if marked >= 3:
		buzz(45, 0.7)
	else:
		buzz(18, 0.35)
	if c_wave:
		fx.ring(p3, 3.6, Color(1.0, 0.85, 0.4), 0.3)
		for z in zeds:
			if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 3.6:
				z.knock += (z.pos - hpos).normalized() * (2.0 if z.boss else 8.0)
				hurt(z, 22.0 * hpower, guns[cur].el, (z.pos - hpos).normalized(), true)
	Sfx.play("swap", -2.0)
	var golden := ult >= ult_need
	if from.def.has("pin"):
		for z in zeds:
			if z.state != 3 and z.nails > 0:
				var nn := z.nails
				z.nails = 0
				_blast(z.pos, 1.6, from.def.dmg * from.power * 0.9 * nn, from.el, false)
	var keep := hpower      # the tree can make the swap skill hit harder
	hpower *= t_skill
	_swap_skill(from)
	hpower = keep
	if golden:
		_ultimate()
	hud.swapped(golden)


## The stage is won: whoever still stands round the hero is thrown down, wave by wave. Counts for nothing.
func _clear_field() -> void:
	var kills: int = stats.kills
	var all: int = G.s.stats.kills
	for z: Zed in zeds.duplicate():
		if z.state != 3 and not z.ally and not z.boss and z.pos.distance_to(hpos) < 16.0:
			z.def = z.def.duplicate()
			z.def.erase("undying")
			z.hp = 0.0
			z.knock = (z.pos - hpos).normalized() * 11.0
			_kill(z, (z.pos - hpos).normalized(), -1)
	stats.kills = kills
	G.s.stats.kills = all


func _ring_mark() -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(2.3, 2.3)
	m.mesh = q
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/mark.gdshader")
	mat.render_priority = 2
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


## Where the hero is, drawn on the road. No ring under the target: AGENTS.md asks for none.
func _marks(dt: float) -> void:
	_mark_beat = maxf(0.0, _mark_beat - dt * 3.0)
	if _won and Engine.get_process_frames() % 20 == 0:
		_clear_field()      # latecomers
	_me_mark.visible = not dead and not _won
	_me_mark.position = v3(hpos) + Vector3(0, 0.07, 0)
	_me_mark.rotation.y = hface
	var mm: ShaderMaterial = _me_mark.material_override
	mm.set_shader_parameter("col", Color(el_col(gun().el), 1.0))
	mm.set_shader_parameter("beat", _mark_beat)
	# what stands between the camera and the hero opens up round him (old/vehicle.gdshader)
	var g := global_transform * (v3(hpos) + Vector3(0, 1.0, 0))
	RenderingServer.global_shader_parameter_set("hero_eye", Vector4(g.x, g.y, g.z, 0.0 if dead else 1.9))


## The phone answers in the hand. Off in the settings, and never a steady hum: one pulse at a time.
static func buzz(ms: int, strength: float) -> void:
	var now := Time.get_ticks_msec()
	if not bool(G.s.get("buzz", true)) or now < _buzz_at:
		return
	_buzz_at = now + ms + 90
	Input.vibrate_handheld(ms, strength)


## every hero swaps in his own way
func _swap_skill(from: GunRt) -> void:
	var p3 := v3(hpos)
	match hdef.swap:
		"dash":
			dash_dir = drag.normalized() if drag.length() > 0.2 else Vector2(sin(hface), cos(hface))
			dash_t = 0.26
			Sfx.play("dash", -6.0)
			invuln = maxf(invuln, 0.4)
			hero.play("roll", 0.05, 2.4, true)
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(hpos + dash_dir * 2.0) < 2.6:
					hurt(z, 18.0 * hpower, from.el, dash_dir, true)
		"turret":
			if not turret.is_empty():
				turret.node.queue_free()
			var blade: bool = from.def.kind == "melee"      # a blade cannot shoot on its own: the turret takes the double SMG
			var n := gun_model("smg" if blade else from.def.id)
			n.scale = Vector3.ONE * 1.15
			var stand := Turret.build(n)
			# beside the engineer, on the side away from the fight's line, never inside the hero
			var at := arena.resolve(hpos + Vector2(cos(hface), -sin(hface)) * 1.35, 0.4)
			stand.scale = Vector3.ONE * SC
			stand.position = v3(at)
			add_child(stand)
			stand.get_node("head").rotation.y = hface
			n = stand
			turret = {"p": at, "t": 9.0, "fire": 0.0, "el": from.el, "dmg": (16.0 if blade else float(from.def.dmg)) * from.power * 0.55 * t_pal * t_skill, "node": n}
			fx.ring(p3, 1.2, Kit.AMBER, 0.4)
		"heal":
			var amount := max_hp * (0.04 + 0.012 * mini(stats.reacts, 12)) * t_skill
			heal(amount)
		"push":
			fx.ring(p3, 4.2, Color(0.6, 0.8, 1.0), 0.35)
			fx.shake = maxf(fx.shake, 0.4)
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 4.2:
					z.knock += (z.pos - hpos).normalized() * (3.0 if z.boss else 11.0)
					hurt(z, 14.0 * hpower, -1, (z.pos - hpos).normalized(), true)
					z.stun = maxf(z.stun, 0.5)
		"pierce":
			first_pierce = true
		"decoy":
			decoy = hpos
			decoy_t = 4.5 * t_skill
			fx.ring(p3, 1.4, Color(0.3, 0.9, 1.0), 0.4)
			fx.zone(p3, 1.2, Color(0.3, 0.9, 1.0, 0.8), 4.5)
		"mines":
			for i in 4:
				var a := rng.randf() * TAU
				var mp := hpos + Vector2(cos(a), sin(a)) * rng.randf_range(1.2, 2.6)
				mines.append({"p": mp, "t": 12.0, "el": from.el, "k": t_skill})
				fx.zone(v3(mp), 0.5, Color(1.0, 0.45, 0.1, 0.9), 12.0)
		"flask":
			# a flask of the stowed element: a blast, then a pool that keeps marking
			var fel: int = from.el if from.el >= 0 else D.FIRE
			var tz := _nearest_enemy(hpos, 11.0)
			for k in (2 if ub == 2 else 1):
				var tp: Vector2 = (tz.pos if tz else hpos + Vector2(sin(hface), cos(hface)) * 5.0) + Vector2(k * 2.2, k * 0.8)
				mines.append({"p": tp, "t": 0.35 + k * 0.2, "el": fel, "bomb": true, "k": t_skill})
				fx.telegraph(v3(tp), 2.4, Color(el_col(fel), 0.7), 0.35 + k * 0.2)
				pools.append({"p": tp, "r": 2.2, "t": -(0.4 + k * 0.2), "dps": 16.0 * hpower, "el": fel, "tick": 0.0, "life": 3.0})
		"flare":
			# a flare marks a spot with the stowed element, then three bombs fall on it
			var fel: int = from.el if from.el >= 0 else D.FIRE
			var tz := _nearest_enemy(hpos, 12.0)
			var tp: Vector2 = tz.pos if tz else hpos + Vector2(sin(hface), cos(hface)) * 6.0
			fx.zone(v3(tp), 3.2, Color(1.0, 0.3, 0.2, 0.8), 1.1)
			fx.telegraph(v3(tp), 3.2, Color(1.0, 0.3, 0.2), 1.1)
			fx.tracer(p3 + Vector3(0, 1.4, 0), v3(tp) + Vector3(0, 6.0, 0), Color(1.0, 0.4, 0.3), 0.12)
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(tp) < 3.2 + z.r:
					_mark(z, fel, 20.0 * hpower)
			for k in 3:
				mines.append({"p": tp + Vector2((k - 1) * 1.8, 0), "t": 1.1 + k * 0.12, "el": -1, "bomb": true, "k": t_skill})
		"slide":
			# a long slide; the way it came is left burning, frozen, live or eaten by acid
			var fel: int = from.el if from.el >= 0 else D.FIRE
			dash_dir = drag.normalized() if drag.length() > 0.2 else Vector2(sin(hface), cos(hface))
			dash_t = 0.42
			Sfx.play("dash", -6.0)
			invuln = maxf(invuln, 0.55)
			hero.play("roll", 0.05, 2.0, true)
			for k in 5:
				pools.append({"p": hpos + dash_dir * (1.0 + k * 1.45), "r": 1.3, "t": -(0.05 + k * 0.07), "dps": 20.0 * hpower, "el": fel, "tick": 0.0, "life": 3.2})
		"foam":
			# foam: what the infected left on the ground goes out, and they wade through it slowly
			foam_p = hpos
			foam_t = 4.0 * t_skill
			fx.ring(p3, 4.4, Color(0.92, 0.96, 1.0), 0.4)
			fx.zone(p3, 4.4, Color(0.9, 0.95, 1.0, 0.55), 4.0)
		"drones":
			for p in pals:
				if p.kind == "drone":
					p.boost = 4.0 * t_skill
			fx.ring(p3, 2.2, hdef.col, 0.4)
		"volley":
			for p in pals:
				if p.kind == "soldier":
					p.boost = 3.0 * t_skill
					p.fire = 0.0
					p.el = from.el
			fx.ring(p3, 2.6, hdef.col, 0.4)
		"sic":
			# the dog is sent at the strongest body near: it bites deep and does not let go
			var best: Zed = null
			var bs := -1.0
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 13.0:
					var s: float = z.hp + (1e6 if z.boss else (1e5 if z.elite else 0.0))
					if s > bs:
						bs = s
						best = z
			for p in pals:
				if p.kind == "dog" and best:
					p.prey = best
					p.lunge = true
					p.el = from.el
		"slam":
			for p in pals:
				if p.kind == "robot":
					_blast(p.pos, 3.8, 40.0 * hpower, from.el, false, 2.0)
					fx.ring(v3(p.pos), 3.8, el_col(from.el), 0.4)
					fx.sparks(v3(p.pos) + Vector3(0, 0.3, 0), Vector3(1, 0, 0), 8, PI, Color(1.0, 0.85, 0.5), 14.0)
					fx.shake = maxf(fx.shake, 0.45)
					Sfx.play("boom", -4.0, 0.8)
					for z in zeds:
						if z.state != 3 and not z.ally and not z.boss and z.pos.distance_to(p.pos) < 3.8:
							z.stun = maxf(z.stun, 0.8)
					taunt_t = 4.0
		"bash":
			var fw := Vector2(sin(hface), cos(hface))
			hero.swing("shove", 0.1, 0.5)
			if shield_node:
				var tw := create_tween()
				tw.tween_property(shield_node, "position:z", 1.05, 0.09)
				tw.tween_property(shield_node, "position:z", 0.5, 0.3)
			fx.ring(p3 + d3(fw) * 1.4, 2.4, Color(0.8, 0.9, 1.0), 0.3)
			fx.sparks(p3 + Vector3(0, 1.1, 0) + d3(fw) * 0.8, d3(fw), 8, 1.2, Color(1.0, 0.9, 0.6), 14.0)
			fx.shake = maxf(fx.shake, 0.4)
			Sfx.play("bullet_wall", 0.0, 0.6)
			for z in zeds:
				if z.state == 3 or z.ally:
					continue
				var to := z.pos - hpos
				if to.length() - z.r < 3.6 and (to.length() < 1.2 or to.normalized().dot(fw) > 0.45):
					z.knock += to.normalized() * (3.0 if z.boss else 11.0)
					z.stun = maxf(z.stun, 0.3 if z.boss else 0.8)
					hurt(z, 30.0 * hpower, from.el, to.normalized(), true)
		"slash":
			# a dash with the blade out: everything along the way is cut with the stowed element
			dash_dir = drag.normalized() if drag.length() > 0.2 else Vector2(sin(hface), cos(hface))
			dash_t = 0.3
			invuln = maxf(invuln, 0.45)
			Sfx.play("dash", -4.0, 1.2)
			hero.play("run", 0.05, 2.4, true)
			hero.swing("back", 0.1, 0.4)
			var sa := atan2(dash_dir.x, dash_dir.y)
			fx.slash(p3 + Vector3(0, 1.1, 0) + d3(dash_dir) * 2.5, sa - 1.4, sa + 1.4, 4.4, 2.6, el_col(gun().el).lerp(Color(1, 1, 1), 0.3), 0.36, 0.15)
			var far := hpos + dash_dir * 6.5
			fx.bolt(p3 + Vector3(0, 1.1, 0), v3(far) + Vector3(0, 1.1, 0), Color(1, 1, 1), 0.22, 0.25, 0.0)
			fx.bolt(p3 + Vector3(0, 1.1, 0), v3(far) + Vector3(0, 1.1, 0), el_col(from.el), 0.4, 0.3, 0.0)
			for z in zeds:
				if z.state != 3 and not z.ally and _seg_dist(hpos, far, z.pos) < 2.0 + z.r:
					fx.hit(v3(z.pos) + Vector3(0, 1.1 * SC, 0), d3(dash_dir), el_col(from.el), 3)
					hurt(z, 45.0 * hpower, from.el, dash_dir, true)
		"raise":
			var n := 0
			for z in zeds:
				if z.state == 3 and not z.ally and not z.boss and z.t < 4.0 and n < 2 and z.rig:
					n += 1
					_spawn(z.kind, z.pos, false, true)


func _ultimate() -> void:
	ult = 0
	ult_t = ult_len
	var p3 := v3(hpos)
	fx.explosion(p3, 3.0, hdef.col, false)      # no smoke: the hero must stay in sight
	fx.ring(p3, 7.0, hdef.col, 0.6)
	fx.text.emit(p3 + Vector3(0, 2.6, 0), T.d(hdef, "ult").to_upper() if T.lang == "en" else hdef.ult.to_upper(), Kit.GOLD, 64)
	Sfx.play("ult", 0.0)
	_slow = 0.25
	hero.play("cast", 0.1, 1.6, true)
	match hdef.id:
		"medic":
			heal(max_hp * 0.5)
		"juggernaut":
			invuln = 6.0
		"demolitionist":
			for i in 9:
				var mp := hpos + Vector2(rng.randf_range(-5, 5), rng.randf_range(-9, 2))
				mines.append({"p": mp, "t": 0.4 + i * 0.22, "el": D.FIRE, "bomb": true})
				fx.telegraph(v3(mp), 2.2, Color(1.0, 0.4, 0.1), 0.4 + i * 0.22)
		"necromancer":
			for i in 5:
				_spawn("walker", hpos + Vector2(rng.randf_range(-2.5, 2.5), rng.randf_range(-2.5, 2.5)), false, true)
		"ghost":
			invuln = 3.0
		"chemist":
			# every marked body in sight reacts at once; the rest take the element in hand
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 18.0:
					if z.mark >= 0:
						hurt(z, 30.0 * hpower, (z.mark + 1 + rng.randi() % 3) % 4, Vector2.ZERO, true)
					elif gun().el >= 0:
						_mark(z, gun().el, 20.0 * hpower)
		"pilot":
			for k in (2 if ub == 1 else 1):
				strafes.append({"x": clampf(hpos.x, -2.0, 2.0), "z": hpos.y + 5.0, "from": hpos.y + 5.0, "t": -0.5 - k * 2.2, "next": hpos.y + 3.0, "node": null})
			Sfx.play("heli", 0.0)
		"courier":
			if ub == 2:
				invuln = 3.0
		"droner":
			# the swarm dives: one drone for each of the nearest bodies
			var marks: Array = []
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 16.0:
					marks.append(z)
			marks.sort_custom(func(a: Zed, b: Zed) -> bool: return a.pos.distance_squared_to(hpos) < b.pos.distance_squared_to(hpos))
			for i in (12 if ub == 1 else 8):
				var mp: Vector2 = marks[i % marks.size()].pos if not marks.is_empty() else hpos + Vector2(rng.randf_range(-5, 5), rng.randf_range(-9, 2))
				mp += Vector2(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.8, 0.8)) * float(i >= marks.size())
				mines.append({"p": mp, "t": 0.45 + i * 0.13, "el": gun().el, "bomb": true})
				fx.telegraph(v3(mp), 2.2, Color(hdef.col, 0.7), 0.45 + i * 0.13)
				fx.tracer(v3(mp) + Vector3(rng.randf_range(-3, 3), 9.0, 4.0), v3(mp) + Vector3(0, 0.5, 0), hdef.col, 0.1)
			if ub == 2:
				for k in 2:
					_pal("drone", ult_len + 2.0)
		"captain":
			for k in 4:
				_pal("soldier", 20.0 if ub == 1 else 12.0)
		"handler":
			for k in (8 if ub == 1 else 5):
				_pal("dog", 10.0)
		"mechanic":
			for p in pals:
				if p.kind == "robot":
					p.boost = 8.0
					fx.ring(v3(p.pos), 3.0, hdef.col, 0.5)
			ult_guard = 0.6 if ub == 2 else 1.0
			if ub == 1:
				get_tree().create_timer(8.0).timeout.connect(_robot_bang)
		"blade":
			storm_t = 0.0
		"firefighter":
			cannon_t = 0.0
			if ub == 1:
				heal(max_hp * 0.25)
			if ub == 2:
				for z in zeds:
					if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 9.0:
						z.freeze = maxf(z.freeze, 0.8 if z.boss else 2.0)
	var blast := 45.0 * t_boom
	match [hdef.id, ub]:
		["engineer", 1]:
			invuln = maxf(invuln, 3.0)
		["engineer", 2]:
			for i in 6:
				var mp := hpos + Vector2(rng.randf_range(-4, 4), rng.randf_range(-8, 1))
				mines.append({"p": mp, "t": 0.4 + i * 0.25, "el": gun().el, "bomb": true})
				fx.telegraph(v3(mp), 2.2, Color(1.0, 0.4, 0.1), 0.4 + i * 0.25)
		["juggernaut", 1]:
			heal(max_hp * 0.25)
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 7.0:
					z.knock += (z.pos - hpos).normalized() * (4.0 if z.boss else 16.0)
		["juggernaut", 2]:
			blast *= 2.5
		["ghost", 1]:
			decoy = hpos
			decoy_t = 7.0
			fx.zone(p3, 1.2, Color(0.3, 0.9, 1.0, 0.8), 7.0)
		["demolitionist", 1]:
			for i in 8:
				var mp := hpos + Vector2(rng.randf_range(-7, 7), rng.randf_range(-13, 4))
				mines.append({"p": mp, "t": 0.6 + i * 0.2, "el": D.FIRE, "bomb": true})
				fx.telegraph(v3(mp), 2.2, Color(1.0, 0.4, 0.1), 0.6 + i * 0.2)
		["demolitionist", 2]:
			var again: Array = []
			for m: Dictionary in mines:
				if m.get("bomb", false):
					again.append({"p": m.p, "t": float(m.t) + 0.8, "el": D.FIRE, "bomb": true})
			mines.append_array(again)
		["necromancer", 1]:
			for i in 4:
				_spawn("walker", hpos + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)), false, true)
		["necromancer", 2]:
			for z in zeds:
				if z.boss and z.state != 3:
					z.stun = maxf(z.stun, 3.0)
					_interrupt(z)
	for z in zeds:
		if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 7.0:
			hurt(z, blast * hpower, gun().el, (z.pos - hpos).normalized(), true)
			z.stun = maxf(z.stun, 1.0)


## The trooper's shield, drawn by src/shield.gd.
static func shield_model() -> Node3D:
	var root := Shield.build()
	# carried ahead of the left shoulder, facing the way the hero faces: it does not ride the arm, which is busy with the gun
	root.position = Vector3(0.5, 0.92, 0.5)
	root.rotation = Vector3(deg_to_rad(-8.0), deg_to_rad(18.0), 0.0)
	return root


## One more at the hero's side. life below zero: for the whole stage.
func _pal(kind: String, life := -1.0) -> Pal:
	var p := Pal.new()
	p.kind = kind
	p.life = life
	for o in pals:
		if o.kind == kind:
			p.slot += 1
	p.pos = hpos + Vector2(rng.randf_range(-1.5, 1.5), rng.randf_range(0.8, 2.0))
	match kind:
		"drone":
			p.node = Rig.make("ally_drone", "") if Arena.has_model("ally_drone") else Rig.gun_model("tesla")
			p.node.scale = Vector3.ONE * SC
			add_child(p.node)
		"soldier":
			p.rig = Rig.make("npc_survivor", "hero")
			p.rig.equip("rifle", 1.75)
		"dog":
			p.rig = Rig.make("ally_dog", "") if Arena.has_model("ally_dog") else Rig.make("zed_hatchling", "zed")
		"robot":
			p.rig = Rig.make("ally_robot", "hero") if Arena.has_model("ally_robot") else Rig.make("hero_juggernaut", "hero")
	if p.rig:
		p.rig.scale = Vector3.ONE * SC * (1.15 if kind == "robot" else 1.0)
		add_child(p.rig)
		p.rig.position = v3(p.pos)
	fx.ring(v3(p.pos), 1.0, hdef.col, 0.3)
	pals.append(p)
	return p


## The mechanic's first branch: the robot goes up when the overdrive runs out, and a new one walks in.
func _robot_bang() -> void:
	for p in pals:
		if p.kind == "robot":
			_blast(p.pos, 5.5, 260.0 * hpower, gun().el, true, 3.0)
			fx.shake = maxf(fx.shake, 0.8)
			p.boost = 0.0


func _pals(dt: float) -> void:
	if dead or over:
		return
	if not pals_made:
		pals_made = true
		for k in {"droner": 2, "captain": 3, "handler": 1, "mechanic": 1}.get(hdef.id, 0):
			_pal({"droner": "drone", "captain": "soldier", "handler": "dog", "mechanic": "robot"}[hdef.id])
	taunt_t = maxf(0.0, taunt_t - dt)
	taunt_p = Vector2.INF
	var squad := (1.5 if ult_t > 0.0 and ub == 2 and hdef.id == "captain" else 1.0) * t_pal
	var i := 0
	while i < pals.size():
		var p := pals[i]
		if p.life > 0.0:
			p.life -= dt
			if p.life <= 0.0:
				fx.ring(v3(p.pos), 1.0, hdef.col, 0.3)
				(p.rig if p.rig else p.node).queue_free()
				pals.remove_at(i)
				continue
		i += 1
		p.fire -= dt
		p.boost -= dt
		match p.kind:
			"drone":
				var a := time * 1.4 + p.slot * TAU / 3.0
				p.pos = p.pos.lerp(hpos + Vector2(cos(a), sin(a)) * 1.9, 1.0 - exp(-6.0 * dt))
				p.node.position = v3(p.pos) + Vector3(0, 2.5 + sin(time * 3.0 + p.slot) * 0.15, 0)
				var e := _nearest_enemy(p.pos, 9.5)
				if e:
					p.face = lerp_angle(p.face, atan2(e.pos.x - p.pos.x, e.pos.y - p.pos.y), 1.0 - exp(-12.0 * dt))
					if p.fire <= 0.0:
						p.fire = 0.16 if p.boost > 0.0 else 0.42
						var el := other().el
						var from := p.node.position
						var to := v3(e.pos) + Vector3(0, 1.0, 0)
						fx.tracer(from, to, el_col(el), 0.07)
						fx.muzzle(from + (to - from).normalized() * 0.4, (to - from).normalized(), el_col(el), 0.5)
						hurt(e, 4.5 * hpower * t_pal, el, (e.pos - p.pos).normalized(), false, 0.35)
						Sfx.play("shot_smg", -15.0, 1.5, 0.09)
				p.node.rotation.y = p.face
			"soldier":
				var offs := [Vector2(-1.5, 1.5), Vector2(1.5, 1.5), Vector2(0, 2.6), Vector2(-2.8, 2.6), Vector2(2.8, 2.6), Vector2(-1.4, 3.8), Vector2(1.4, 3.8)]
				var want := arena.resolve(hpos + offs[p.slot % offs.size()], 0.3)
				var gap := want - p.pos
				var moving := gap.length() > 0.35
				if moving:
					p.pos += gap.normalized() * minf(gap.length(), 5.8 * dt)
				var e := _nearest_enemy(p.pos, 10.0)
				if e and not arena.blocked(p.pos, e.pos):
					p.face = lerp_angle(p.face, atan2(e.pos.x - p.pos.x, e.pos.y - p.pos.y), 1.0 - exp(-12.0 * dt))
					if p.fire <= 0.0:
						p.fire = 0.16 if p.boost > 0.0 else 0.55
						var el: int = p.el if p.boost > 0.0 else gun().el
						var from := v3(p.pos) + Vector3(0, 1.3, 0)
						var to := v3(e.pos) + Vector3(0, 1.0, 0)
						fx.tracer(from, to, el_col(el), 0.08)
						fx.muzzle(from + (to - from).normalized() * 0.6, (to - from).normalized(), el_col(el), 0.6)
						hurt(e, 7.0 * hpower * squad, el, (e.pos - p.pos).normalized(), false, 0.4)
						Sfx.play("shot_rifle", -13.0, 1.1, 0.07)
				elif moving:
					p.face = lerp_angle(p.face, atan2(gap.x, gap.y), 1.0 - exp(-10.0 * dt))
				p.rig.play("runshoot" if moving else "idle", 0.15)
				p.rig.position = v3(p.pos)
				p.rig.rotation.y = p.face
			"dog":
				if p.prey == null or p.prey.state == 3 or p.prey.hp <= 0.0:
					p.lunge = false
					p.prey = null
					var bd := 1e9
					for z in zeds:
						if z.state != 3 and not z.ally and z.pos.distance_to(hpos) < 10.0:
							var d: float = z.pos.distance_to(p.pos) - (6.0 if z.elite or z.boss else 0.0)
							if d < bd:
								bd = d
								p.prey = z
				var want: Vector2 = p.prey.pos if p.prey else hpos + Vector2(1.3 * (1.0 if p.slot % 2 == 0 else -1.0), 0.9 + 0.5 * p.slot)
				var gap := want - p.pos
				var reach: float = (p.prey.r + 0.8) if p.prey else 0.4
				var moving := gap.length() > reach
				if moving:
					p.pos = arena.resolve(p.pos + gap.normalized() * minf(gap.length() - reach * 0.8, (13.0 if p.lunge else 9.0) * dt), 0.25)
					p.face = lerp_angle(p.face, atan2(gap.x, gap.y), 1.0 - exp(-14.0 * dt))
				elif p.prey and p.fire <= 0.0:
					p.fire = 0.55
					p.bite = 1.0
					var z := p.prey
					if p.lunge:
						p.lunge = false
						z.stun = maxf(z.stun, 0.6 if z.boss else 2.0)
						fx.hit(v3(z.pos) + Vector3(0, 0.9, 0), d3(gap).normalized(), el_col(p.el), 4)
						hurt(z, 60.0 * hpower * t_pal * t_skill, p.el, gap.normalized(), false)
					else:
						z.slow = maxf(z.slow, 0.6)
						fx.hit(v3(z.pos) + Vector3(0, 0.8, 0), d3(gap).normalized(), Color(1.0, 0.9, 0.8), 2)
						hurt(z, 13.0 * hpower * t_pal, -1, gap.normalized(), true)
					if ult_t > 0.0 and ub == 2 and hdef.id == "handler":
						hp = minf(max_hp, hp + max_hp * 0.01)
					Sfx.play("zed_attack", -8.0, 1.5, 0.1)
				p.run = move_toward(p.run, 1.0 if moving else 0.0, dt * 7.0)
				p.gait += dt * (19.0 if p.lunge else 15.0) * p.run
				p.bite = maxf(0.0, p.bite - dt * 4.0)
				p.rig.inst("gait", Vector4(fmod(p.gait, TAU), p.run, sin(p.bite * PI), fmod(time + p.slot * 1.7, 300.0)))
				p.rig.position = v3(p.pos) + Vector3(0, 0.35 * sin(p.bite * PI) if p.prey and p.prey.r > 0.7 else 0.0, 0)
				p.rig.rotation.y = p.face
				if p.rig.ap:
					p.rig.play(("run" if moving else ("attack" if p.prey else "idle")), 0.12, 1.6 if moving else 1.0)
				else:
					# the dog has no bones: it gallops by rocking and leaving the ground, and lunges when it bites
					var gait := sin(time * (21.0 if moving else 2.5) + p.slot * 1.7)
					var snap := maxf(0.0, p.fire - 0.4) * 2.0 if p.prey and not moving else 0.0
					p.rig.position.y += absf(gait) * 0.16 if moving else 0.0
					p.rig.rotation.x = gait * (0.17 if moving else 0.02) - snap
			"robot":
				var e := _nearest_enemy(hpos, 8.0)
				var want: Vector2 = hpos + (e.pos - hpos).normalized() * minf(3.2, hpos.distance_to(e.pos) * 0.6) if e else hpos + Vector2(1.6, -0.6)
				var gap := want - p.pos
				var moving := gap.length() > 0.4
				if moving:
					p.pos = arena.resolve(p.pos + gap.normalized() * minf(gap.length(), 4.6 * dt), 0.5)
				var near := _nearest_enemy(p.pos, 2.8 if p.boost <= 0.0 else 3.6)
				if near:
					p.face = lerp_angle(p.face, atan2(near.pos.x - p.pos.x, near.pos.y - p.pos.y), 1.0 - exp(-10.0 * dt))
					if p.fire <= 0.0:
						p.fire = 1.5 if p.boost <= 0.0 else 0.65
						var r := 2.6 if p.boost <= 0.0 else 3.4
						_blast(p.pos, r, 24.0 * hpower * t_pal, gun().el if p.boost > 0.0 else -1, false, 1.5)
						fx.ring(v3(p.pos), r, hdef.col, 0.25)
						fx.shake = maxf(fx.shake, 0.14)
						p.rig.play("cast", 0.05, 2.2, true)
						Sfx.play("flesh_hit", -4.0, 0.7, 0.1)
				elif moving:
					p.face = lerp_angle(p.face, atan2(gap.x, gap.y), 1.0 - exp(-8.0 * dt))
				if p.fire < (1.1 if p.boost <= 0.0 else 0.4):
					p.rig.play("run" if moving else "idle", 0.15)
				p.rig.position = v3(p.pos)
				p.rig.rotation.y = p.face
				taunt_p = p.pos


## What a magazine holds: the marrow mutation makes it half as large again.
func _mag(g: GunRt) -> int:
	return int(g.def.mag * (1.5 if g.mut == 6 else 1.0))


func _drop_temp() -> void:
	temp_gun = null
	_show_gun()


func heal(amount: float) -> void:
	hp = minf(max_hp, hp + amount)
	fx.heal(v3(hpos))
	fx.text.emit(v3(hpos) + Vector3(0, 2.2, 0), "+%d" % int(amount), Kit.GREEN, 40)


func hurt_hero(amount: float, from: Vector2) -> void:
	if invuln > 0.0 or dead or over or amount <= 0.0 or opt.get("mode", "") == "range":
		return
	if gun().def.kind == "melee":
		amount *= float(hdef.get("tough", 0.6))      # whoever fights at arm's length takes less, the swordsman least of all
	if hdef.has("guard"):
		# the shield: what comes from the front loses half; with the wall up it is stopped outright
		var fw := Vector2(sin(hface), cos(hface))
		var front := from.distance_to(hpos) > 0.01 and (from - hpos).normalized().dot(fw) > 0.25
		if ult_t > 0.0 and (front or ub == 1):
			fx.sparks(v3(hpos) + Vector3(0, 1.2, 0) + d3(fw) * 0.6, d3(fw), 5, 1.2, Color(0.8, 0.9, 1.0), 10.0)
			Sfx.play("bullet_wall", -6.0, 0.8, 0.12)
			if ub == 2:
				var back := _nearest_enemy(from, 1.6)
				if back:
					hurt(back, 40.0 * hpower, gun().el, (back.pos - hpos).normalized(), true)
			return
		if front:
			amount *= float(hdef.guard)
			fx.sparks(v3(hpos) + Vector3(0, 1.2, 0) + d3(fw) * 0.6, d3(fw), 3, 1.0, Color(1.0, 0.9, 0.6), 9.0)
			Sfx.play("bullet_wall", -10.0, 1.0, 0.15)
	amount *= r_hurt * t_hurt * (ult_guard if ult_t > 0.0 else 1.0)
	hp -= amount
	if hp <= 0.0 and t_will and not will_used:
		# the tree's last gift on the survival side: once a stage the killing blow does not kill
		will_used = true
		hp = max_hp * 0.15
		fx.ring(v3(hpos), 3.0, Kit.GOLD, 0.5)
		fx.text.emit(v3(hpos) + Vector3(0, 2.4, 0), T.t("Ý CHÍ!", "WILL!"), Kit.GOLD, 52)
	stats.hurt += amount
	buzz(70, 0.9)
	if OS.has_environment("HF_HURT"):
		print("HURT %.1f t=%.1f hp=%.0f boss=%s alive=%d bosshp=%.2f" % [amount, time, hp, (boss.move if boss else "-"), zeds.size(), (boss.hp / boss.max_hp if boss else 0.0)])
	invuln = (2.0 if will_used and hp == max_hp * 0.15 else 0.35 + t_inv)
	hero.inst("flash", Color(1, 0.2, 0.15, 0.8))
	fx.shake = maxf(fx.shake, 0.45)
	if G.s.blood:
		fx.blood(v3(hpos) + Vector3(0, 1.2, 0), d3(hpos - from).normalized(), 6)
	hud.hit()
	Sfx.play("hurt", -2.0)
	if hp <= 0.0:
		hp = 0.0
		dead = true
		hero.play("die", 0.1, 1.0, true)
		_slow = 0.6
		get_tree().create_timer(1.8, true, false, true).timeout.connect(_fall)


## The hero is down. One rescue a stage for an advert, when the store has one ready.
func _fall() -> void:
	if over:
		return
	if not auto and Market.can_revive():
		paused = true
		var ok: bool = await _ask_revive()
		paused = false
		if ok:
			dead = false
			hp = max_hp * 0.6
			invuln = 3.0
			hero.play("idle", 0.2, 1.0, false)
			fx.explosion(v3(hpos), 4.0, Color(0.5, 0.9, 1.0))
			Sfx.play("pickup", 0.0)
			for z in zeds:
				if z.state != 3 and not z.boss and z.pos.distance_to(hpos) < 5.5:
					z.knock = (z.pos - hpos).normalized() * 10.0
			return
	finish(false)


func _ask_revive() -> bool:
	var layer := CanvasLayer.new()
	layer.layer = 30
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.78)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(c)
	var v := Kit.vbox(24)
	v.custom_minimum_size = Vector2(840, 0)
	c.add_child(v)
	v.add_child(Kit.outline(Kit.label(T.t("GỤC NGÃ", "DOWN"), 140, Kit.RED, "title", HORIZONTAL_ALIGNMENT_CENTER), 10))
	var why := Kit.label(T.t("Đứng dậy với 60% máu và đẩy lùi bầy xác. Mỗi ải một lần.", "Get up with 60% health and push the pack back. Once a stage."), 32, Kit.TEXT, "body", HORIZONTAL_ALIGNMENT_CENTER)
	why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(why)
	var yes := Kit.button(T.t("HỒI SINH", "REVIVE") if Market.no_ads() else T.t("HỒI SINH · XEM QUẢNG CÁO", "REVIVE · WATCH AN AD"), "go", 46, Vector2(0, 132))
	var no := Kit.button(T.t("BỎ QUA", "GIVE UP"), "dark", 38, Vector2(0, 108))
	v.add_child(yes)
	v.add_child(no)
	yes.pressed.connect(func():
		yes.disabled = true
		no.disabled = true
		var got: bool = await Market.offer_revive()
		_revive_answer.emit(got))
	no.pressed.connect(func(): _revive_answer.emit(false))
	var ok: bool = await _revive_answer
	layer.queue_free()
	return ok


func marked_count() -> int:
	var n := 0
	for z in zeds:
		if z.state != 3 and z.mark >= 0 and not z.ally and z.mark != gun_other_el():
			n += 1
	return n


func gun_other_el() -> int:
	return other().el


func _hero(dt: float) -> void:
	if dead:
		return
	invuln = maxf(0.0, invuln - dt)
	swap_cd = maxf(0.0, swap_cd - dt)
	swap_bonus = maxf(0.0, swap_bonus - dt)
	ult_t = maxf(0.0, ult_t - dt)
	if invuln <= 0.0:
		hero.inst("flash", Color(1, 1, 1, 0))
	var g := gun()
	if temp_gun:
		temp_gun.temp -= dt
		if temp_gun.temp <= 0.0 or temp_gun.ammo <= 0:
			_drop_temp()
			g = gun()
	_skills(dt)
	var quick: bool = ult_t > 0.0 and hdef.id == "courier"
	var rl := dt * (2.0 if quick else 1.0)
	# the stowed gun reloads on its own and faster than the one in hand
	for i in guns.size():
		var q := guns[i]
		if q.def.has("charge"):
			q.charge = minf(q.def.charge, q.charge + dt)
		if q.ammo < _mag(q) and (i != cur or temp_gun != null):
			q.reload += rl
			if q.reload >= q.def.reload * 0.6 * c_reload * (0.5 if q.mut == 2 else 1.0):
				q.ammo = _mag(q)
				q.reload = 0.0
	if g.ammo <= 0 and g.temp <= 0.0:
		g.reload += rl
		if g.reload >= g.def.reload * 1.25 * c_reload * (0.5 if g.mut == 2 else 1.0):
			g.ammo = _mag(g)
			g.reload = 0.0
			Sfx.play("reload", -6.0)
	var mv := drag
	if auto:
		mv = _pilot()
	var speed: float = hdef.spd * float(g.def.get("light", 1.0)) * (1.25 if ult_t > 0.0 and hdef.id == "ghost" else 1.0) * (1.15 if quick else 1.0) * (0.6 if chill_t > 0.0 else 1.0)
	chill_t = maxf(0.0, chill_t - dt)
	if dash_t > 0.0:
		dash_t -= dt
		hpos += dash_dir * 17.0 * dt
		fx.puff(Fx.K.SMOKE, v3(hpos) + Vector3(0, 0.3, 0), Vector3.ZERO, 0.5, 1.1, 0.3, Color(0.8, 0.75, 0.65, 0.35), 0.0)
	else:
		hpos += mv * speed * dt
		if mv.length() > 0.12:
			foot_t -= dt * speed
			if foot_t <= 0.0:
				foot_t = 1.9
				Sfx.play("step", -17.0, 1.0, 0.1)
	if lunge_t > 0.0:
		lunge_t -= dt
		hpos += lunge_dir * 15.0 * dt
	if pull_t > 0.0 and boss and boss.state != 3:
		pull_t -= dt
		hpos += (boss.pos - hpos).normalized() * 3.4 * dt     # dragged in: walk against it
		if rng.randf() < dt * 20.0:
			fx.bolt(v3(boss.pos) + Vector3(0, 3.0, 0), v3(hpos) + Vector3(0, 1.2, 0), D.EL_COL[D.ELEC], 0.08, 0.1, 0.5)
	if squeeze > 0.0:
		hpos.x = clampf(hpos.x, -arena.half_w + squeeze + 0.5, arena.half_w - squeeze - 0.5)
	hpos = arena.resolve(hpos, 0.42)
	hpos = _gate_push(hpos, 0.5)
	# aim
	retarget -= dt
	if retarget <= 0.0 or target == null or target.state == 3:
		retarget = 0.12
		target = _pick_target(g)
	var moving := mv.length() > 0.12
	var want := hface
	if target:
		var to := target.pos - hpos
		want = atan2(to.x, to.y)
	elif moving:
		want = atan2(mv.x, mv.y)
	if target == null and ult_t > 0.0 and hdef.id == "firefighter":
		# the water cannon reaches further than a short gun: turn it on the nearest body, not on the way one runs
		var best := 11.0
		for z in zeds:
			if z.state == 3 or z.ally:
				continue
			var dz: float = z.pos.distance_to(hpos) - z.r
			if dz < best:
				best = dz
				var tz: Vector2 = z.pos - hpos
				want = atan2(tz.x, tz.y)
	# a blade closes the last steps by itself: a short lunge onto the target, unless the stick pulls away from it
	lunge_cd -= dt
	if target and g.def.kind == "melee" and dash_t <= 0.0 and lunge_t <= 0.0 and lunge_cd <= 0.0:
		var tod := target.pos - hpos
		var gap: float = tod.length() - target.r - float(g.def.range) * 0.75
		if gap > 0.4 and (auto or mv.length() < 0.12 or mv.normalized().dot(tod.normalized()) > -0.2):
			lunge_dir = tod.normalized()
			lunge_t = minf(0.3, gap / 15.0)
			lunge_cd = 0.8
			invuln = maxf(invuln, lunge_t)
			fx.puff(Fx.K.SMOKE, v3(hpos) + Vector3(0, 0.3, 0), Vector3.ZERO, 0.5, 1.2, 0.3, Color(0.8, 0.75, 0.65, 0.35), 0.0)
	hface = lerp_angle(hface, want, 1.0 - exp(-16.0 * dt))
	hero.position = v3(hpos)
	storm_a = storm_a + dt * 16.0 if ult_t > 0.0 and hdef.id == "blade" else 0.0
	hero.rotation.y = hface + storm_a
	if dash_t <= 0.0:
		hero.hold.planted = not moving and lunge_t <= 0.0
		if hero.bladed():
			var rel := wrapf(atan2(mv.x, mv.y) - hface, -PI, PI)
			if moving and target and absf(rel) > 1.75:
				hero.play("walk_sword", 0.15, 2.0)
			elif moving or lunge_t > 0.0:
				hero.play("jog", 0.15, 1.2)
			else:
				hero.play("idle" if g.def.dual else "sword_idle", 0.2, 1.0)
		elif moving:
			var rel := wrapf(atan2(mv.x, mv.y) - hface, -PI, PI)
			if target and absf(rel) > 1.75:
				hero.play("backshoot", 0.15, 2.3)
			elif target:
				hero.play("runshoot", 0.15, 1.15)
			else:
				hero.play("run", 0.15, 1.15)
		else:
			hero.play("idle", 0.2, 1.0)
	_aim_guns(g)
	var ci := 0
	while ci < cuts_due.size():
		cuts_due[ci].t -= dt
		if float(cuts_due[ci].t) <= 0.0:
			_cut_lands(cuts_due.pop_at(ci))
		else:
			ci += 1
	# fire
	fire_t -= dt
	if target and g.ammo > 0 and dash_t <= 0.0 and absf(wrapf(want - hface, -PI, PI)) < 0.5 \
			and (g.def.kind != "melee" or target.pos.distance_to(hpos) - target.r < float(g.def.range) + 0.4):
		var rate: float = g.def.rate * (1.0 + g.ramp) * (1.35 if ult_t > 0.0 and hdef.id == "striker" else 1.0) * (2.0 if quick else 1.0) * c_rate * (1.3 if g.mut == 0 else 1.0) * (0.7 if still_t > 2.5 else 1.0)
		if g.def.has("ramp"):
			g.ramp = minf(g.def.ramp, g.ramp + dt * 0.9)
		var n := 0
		while fire_t <= 0.0 and g.ammo > 0 and n < 4:
			_fire(g)
			fire_t += 1.0 / rate
			n += 1
	else:
		g.ramp = maxf(0.0, g.ramp - dt * 2.0)
		fire_t = maxf(fire_t, 0.0)


## Skills that last: foam, the helicopter, dead time, the water cannon.
func _skills(dt: float) -> void:
	_pals(dt)
	if ult_t > 0.0 and hdef.id == "blade":
		# the storm: the blade goes round and round, and nothing near is spared
		storm_t -= dt
		if storm_t <= 0.0:
			storm_t = 0.25
			hero.swing("s1" if int(time * 4.0) % 2 == 0 else "s3", 0.08, 0.25)
			var sr := 4.6 if ub == 2 else 3.4
			fx.ring(v3(hpos), sr, el_col(gun().el), 0.22)
			var a0 := time * 9.0
			fx.slash(v3(hpos) + Vector3(0, 1.1, 0), a0, a0 + TAU * 0.8, sr, sr * 0.5, el_col(gun().el).lerp(Color(1, 1, 1), 0.3), 0.3, 0.1)
			fx.slash(v3(hpos) + Vector3(0, 1.1, 0), a0, a0 + TAU * 0.8, sr + 0.1, sr * 0.16, Color(1, 1, 1), 0.24, 0.1)
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(hpos) - z.r < sr:
					hurt(z, 22.0 * hpower, gun().el, (z.pos - hpos).normalized(), true)
					if ub == 1:
						hp = minf(max_hp, hp + max_hp * 0.004)
			Sfx.play("shot_sword", -7.0, 1.3, 0.1)
	if foam_t > 0.0:
		foam_t -= dt
		for q: Dictionary in pools:
			if q.get("foe", false) and foam_p.distance_to(q.p) < 4.4 + float(q.r) * 0.5:
				if q.t > 0.0:
					q.t = 0.001
				else:
					q.dps = 0.0      # one still on its way lands as nothing
					q.r = 0.05
		for z in zeds:
			if z.state != 3 and not z.ally and z.pos.distance_to(foam_p) < 4.4:
				z.slow = maxf(z.slow, 0.4)
	var i := 0
	while i < strafes.size():
		var h: Dictionary = strafes[i]
		h.t += dt
		if h.t >= 0.0:
			if h.node == null and Arena.has_prop("env_helicopter"):
				h.node = arena.prop("env_helicopter", Vector3(h.x, 6.0, h.z + 1.0), 0.0, 0.5)
			h.z -= 24.0 * dt
			if h.node:
				h.node.position = Vector3(h.x, 6.0, h.z + 1.0)
			while float(h.next) > float(h.z):
				for side: float in [-1.7, 1.7]:
					var bp := Vector2(h.x + side + rng.randf_range(-0.5, 0.5), h.next)
					fx.tracer(Vector3(h.x + side * 0.4, 5.6, h.z + 1.0), v3(bp), Color(1.0, 0.85, 0.5), 0.1)
					_blast(bp, 2.3, 62.0 * hpower, gun().el if gun().el >= 0 else D.FIRE, true, 1.5)
					if ub == 2:
						pools.append({"p": bp, "r": 1.6, "t": 4.0, "dps": 18.0 * hpower, "el": D.FIRE, "tick": 0.0})
						fx.zone(v3(bp), 1.6, Color(1.0, 0.45, 0.1, 0.9), 4.0)
				h.next = float(h.next) - 2.6
			if float(h.z) < float(h.from) - 34.0:
				if h.node:
					h.node.queue_free()
				strafes.remove_at(i)
				continue
		i += 1
	if ult_t > 0.0 and hdef.id == "courier":
		for z in zeds:
			if z.state != 3 and not z.ally:
				z.slow = maxf(z.slow, 0.3)     # the whole pack wades while the chosen one sprints
	if ult_t > 0.0 and hdef.id == "firefighter":
		# the water cannon: everything in front is driven back, again and again
		cannon_t -= dt
		var fwd := Vector2(sin(hface), cos(hface))
		var from3 := v3(hpos) + Vector3(0, 1.2, 0)
		for k in 2:
			fx.frost(from3 + d3(fwd) * 0.6, (d3(fwd) * 15.0).rotated(Vector3.UP, rng.randf_range(-0.28, 0.28)), 1.1, 0.55)
		if cannon_t <= 0.0:
			cannon_t = 0.22
			for z in zeds:
				if z.state == 3 or z.ally:
					continue
				var to := z.pos - hpos
				if to.length() - z.r < 9.0 and absf(wrapf(atan2(to.x, to.y) - hface, -PI, PI)) < 0.6:
					z.knock += to.normalized() * (1.2 if z.boss else 7.0)
					hurt(z, 11.0 * hpower, -1, to.normalized(), true)
					z.stun = maxf(z.stun, 0.25)


func _aim_guns(_g: GunRt) -> void:
	# the hold owns the arms while aiming; a roll or a fall gives them back to the clip
	hero.hold.want = 0.0 if dash_t > 0.0 or dead else 1.0


func muzzle(g: GunRt, i := 0) -> Vector3:
	if hero.gun_nodes.is_empty():
		return hero.position + Vector3(0, 1.3, 0)
	var n: Node3D = hero.gun_nodes[i % hero.gun_nodes.size()]
	return to_local(n.global_position + n.global_basis.z.normalized() * g.def.len * 0.5 * SC)


func _pick_target(g: GunRt) -> Zed:
	var best: Zed = null
	var bs := 1e9
	var rng2: float = g.def.range + 0.5 + (4.5 if g.def.kind == "melee" else 0.0)      # a blade sees as far as it can lunge
	# the stick also aims: infected that stand the way it points are shot first; with none there, or with
	# the stick at rest, the old rule picks as before
	var aim := drag.normalized() if not auto and drag.length() > 0.35 else Vector2.ZERO
	var best_a: Zed = null
	var bs_a := 1e9
	var closest := 1e9
	for z in zeds:
		if z.state == 3 or z.ally:
			continue
		var up: bool = z.alt > REACH_UP
		if up and g.def.kind == "melee":
			continue
		var d := z.pos.distance_to(hpos) - z.r
		closest = minf(closest, d)
		if d > rng2:
			continue
		var s := d
		if z.charging:
			s -= 6.0
		if z.boss:
			s -= 2.5   # the big one is the point of the fight
		if z.weak >= 0 and z.weak == g.el:
			s -= 3.0
		if z.mark >= 0 and g.el >= 0 and z.mark != g.el:
			s -= 1.5   # a marked body waits for the other element
		if z == target:
			s -= 0.8
		if g.def.kind == "melee":
			# a blade takes who is within reach first, the nearest of them; only then does it look for someone to lunge at
			s = d - (0.8 if z == target else 0.0) + (0.0 if d < float(g.def.range) else 10.0)
		var pointed := aim != Vector2.ZERO and (z.pos - hpos).normalized().dot(aim) > AIM_COS
		if pointed:
			if s < bs_a and (d < 1.0 or up or not arena.blocked(hpos, z.pos)):
				bs_a = s
				best_a = z
		elif s < bs and (d < 1.0 or up or not arena.blocked(hpos, z.pos)):      # nothing hides a body that has its hands on the hero
			bs = s
			best = z
	if best_a:
		best = best_a
		bs = bs_a
	if best_a == null and aim != Vector2.ZERO and arena.open and closest > 2.6:
		# Nobody the way the stick points and nobody at the hero's throat, but a wall close ahead that shots
		# can break: the hero opens it up. With the infected near, they come first.
		var wd := arena.breakable(hpos, aim, minf(rng2, 6.5))
		if wd > 0.0:
			var zw := Zed.new()
			zw.pos = hpos + aim * wd
			zw.r = 0.3
			zw.state = 1
			zw.move = "wall"
			return zw
	# A pod or a nest is worth the shots when nothing much is nearer. With nobody at the hero's throat it comes
	# before the infected further off, and the stick pointed at it picks it whenever no infected stand that way.
	var pd := rng2 if closest > 3.0 else bs + 1.5
	var prey: Dictionary = {}
	for b: Dictionary in barrels:
		if b.hp > 0.0 and b.has("prey"):
			var d: float = b.p.distance_to(hpos)
			# the near side of it is what a shot meets; its middle may sit against a wall
			if d >= rng2 or arena.blocked(hpos, b.p + (hpos - b.p).normalized() * minf(float(b.r) * 0.8, d)):
				continue
			if best_a == null and aim != Vector2.ZERO and (b.p - hpos).normalized().dot(aim) > AIM_COS:
				prey = b
				break
			if d < pd:
				pd = d
				prey = b
	if not prey.is_empty():
		var zp := Zed.new()
		zp.pos = prey.p
		zp.r = 0.6
		zp.state = 1
		zp.move = "barrel"
		return zp
	if best == null:
		for b: Dictionary in barrels:
			# a barrel is worth a shot when a pack stands around it
			if b.hp > 0.0 and not b.has("prey") and b.p.distance_to(hpos) < rng2 and b.p.distance_to(hpos) > b.r * 0.8 and _count_near(b.p, b.r) >= 3:
				var zb := Zed.new()
				zb.pos = b.p
				zb.r = 0.6
				zb.state = 1
				zb.move = "barrel"
				return zb
	return best


func _count_near(p: Vector2, r: float) -> int:
	var n := 0
	for z in zeds:
		if z.state != 3 and not z.ally and z.pos.distance_to(p) < r:
			n += 1
	return n


func _fire(g: GunRt) -> void:
	g.ammo -= 1
	var d: Dictionary = g.def
	hero.hold.kick = minf(1.0, hero.hold.kick + {"bullet": 0.25, "shell": 1.0, "arrow": 1.0, "arc": 0.9, "stream": 0.05, "beam": 0.3, "rail": 1.0, "rocket": 1.0, "laser": 0.03, "pulse": 0.8, "orb": 0.9, "melee": 0.0}[d.kind] * (2.0 if d.id == "sniper" else 1.0))
	var col := el_col(g.el)
	var m := muzzle(g, alt)
	alt += 1
	var aim := v3(target.pos) + Vector3(0, 1.0 + target.alt, 0)
	if d.has("two") and alt % 2 == 0:
		# the other hand takes the next body along
		var other := _second_target(g)
		if other:
			aim = v3(other.pos) + Vector3(0, 1.0 + other.alt, 0)
	var dir := (aim - m)
	dir.y = 0.0
	dir = dir.normalized()
	var dmg: float = d.dmg * g.power * c_dmg * (ult_dmg if ult_t > 0.0 else 1.0) * (1.3 if g.mut == 1 else 1.0)
	if g.branch == 1 and g.fresh > 0:
		g.fresh -= 1
		dmg *= 1.6
	if ult_t > 0.0 and ub == 2 and hdef.id == "striker" and rng.randf() < 0.25:
		dmg *= 2.0
	var at_wall: bool = target.move == "wall"
	if at_wall:
		# The hero fires at a wall: it takes the gun's plain damage here and now, whatever the gun throws.
		# (Pressed against it, the muzzle is already past the boards.)
		# No gun needs more than about 0.7 s of fire for one piece of wall (70): a slow gun takes a piece a shot.
		var plain: float = float(d.dmg) * float(d.get("pellets", 1)) * (1.8 if d.kind == "stream" else 1.0)
		_wall_hit(hpos, target.pos + Vector2(dir.x, dir.z) * 0.6, maxf(plain, 70.0 / (float(d.rate) * 0.7)))
	match d.kind:
		"bullet", "shell", "arrow":
			for i in d.pellets:
				var a: float = deg_to_rad(rng.randf_range(-d.spread, d.spread) * 0.5)
				var v := dir.rotated(Vector3.UP, a)
				var s := Shot.new()
				s.kind = d.kind
				s.pos = m
				s.prev = m
				s.vel = v * d.speed * rng.randf_range(0.92, 1.08)
				s.dmg = dmg
				s.el = g.el
				s.form = g.form
				s.life = d.range / d.speed * 1.12
				s.pierce = int(d.get("pierce", 0)) + (2 if g.form == 2 else 0) + t_pierce
				s.col = col
				s.knock = d.knock
				s.w = 0.07 if d.kind == "shell" else (0.16 if d.id == "sniper" else 0.1)
				var lk: Array = SHOT_LOOK.get(d.id, [s.w, 1.0, false])
				s.w = lk[0]
				s.tail = lk[1]
				s.core = lk[2]
				s.wall = 0.0 if at_wall else float(d.dmg)
				if d.id == "nailgun":
					s.col = col.lerp(Color(0.9, 0.92, 0.95), 0.6)
				s.pin = d.has("pin")
				s.rico = int(d.get("rico", 0))
				if d.has("saw"):
					s.saw = true
					s.w = 0.3
					s.life = 3.2
				if ult_t > 0.0 and ub == 1 and hdef.id == "sniper":
					s.pierce += 8
				if first_pierce:
					s.pierce += 8
					s.dmg *= 2.5 * t_skill
					s.w = 0.2
				shots.append(s)
			first_pierce = false
			fx.muzzle(m, dir, col, 1.5 if d.kind == "shell" or d.id == "sniper" else 1.0)
			_gun_flash(d, m, dir, col)
			if d.kind in ["bullet", "shell"] and not fx.low:
				# the spent case jumps out to the side
				fx.puff(Fx.K.SHARD, m - dir * 0.45, Vector3(dir.z, 0, -dir.x) * randf_range(1.4, 2.6) + Vector3(0, randf_range(2.0, 3.2), 0),
						0.12, 0.1, 0.6, Color(0.95, 0.78, 0.3, 1.0), 0.0, false, 13.0, 0.0, NAN, 16.0)
			Sfx.play("shot_" + d.id, -5.0, 1.0, 0.03)
			if d.kind == "shell" or d.id == "sniper":
				fx.shake = maxf(fx.shake, 0.22)
		"rocket":
			# one rocket straight down the lane: it goes off on the first body, the first wall or the end of its reach
			var s := Shot.new()
			s.kind = "rocket"
			s.pos = m
			s.prev = m
			s.vel = dir.rotated(Vector3.UP, deg_to_rad(rng.randf_range(-d.spread, d.spread) * 0.5)) * float(d.speed) * rng.randf_range(0.94, 1.06)
			s.dmg = dmg
			s.el = g.el
			s.form = g.form
			s.col = col
			s.radius = float(d.radius) * (1.3 if g.form == 3 else 1.0)
			s.knock = d.knock
			s.cluster = int(d.get("cluster", 0))
			s.life = float(d.range) / float(d.speed)
			shots.append(s)
			var size: float = clampf(float(d.radius) / 4.4, 0.45, 1.5)      # a pod rocket is a small thing, a missile is not
			fx.muzzle(m, dir, col, 2.0 * size)
			for k in (3 if fx.low or size < 0.8 else 6):      # the blast out of the back of the tube
				fx.puff(Fx.K.SMOKE, m - dir * 1.2, -dir.rotated(Vector3.UP, randf_range(-0.4, 0.4)) * randf_range(3.0, 8.0) + Vector3(0, 0.6, 0), 0.5, 1.8, 0.6, Color(0.8, 0.78, 0.72, 0.4), 0.0, false, 0.0, 3.0)
			fx.sparks(m - dir * 1.0, -dir, 6, 0.5, Color(1.0, 0.75, 0.35), 14.0)
			fx.light(m, Color(1.0, 0.8, 0.5), 4.0 * size, 0.14, 10.0)
			fx.shake = maxf(fx.shake, 0.3 * size)
			Sfx.play("shot_" + d.id, -1.0 if size >= 0.8 else -4.0)
		"arc":
			var s := Shot.new()
			s.kind = "arc"
			s.arc_from = m
			s.arc_to = v3(target.pos + Vector2(rng.randf_range(-0.4, 0.4), rng.randf_range(-0.4, 0.4)))
			s.arc_d = maxf(0.25, m.distance_to(s.arc_to) / d.speed)
			s.pos = m
			s.prev = m
			s.dmg = dmg
			s.el = g.el
			s.form = g.form
			s.col = col
			s.radius = float(d.radius) * (1.3 if g.form == 3 else 1.0)
			s.knock = d.knock
			s.life = 9.0
			s.arc_h = float(d.get("high", 3.2))
			shots.append(s)
			fx.muzzle(m, dir, col, 1.4)
			fx.telegraph(s.arc_to, d.radius, Color(col, 0.55), s.arc_d)
			if d.has("high"):
				# a mortar: the tube coughs straight up
				for k in (2 if fx.low else 5):
					fx.puff(Fx.K.SMOKE, m, Vector3(randf_range(-1.0, 1.0), randf_range(2.0, 5.0), randf_range(-1.0, 1.0)), 0.4, 1.6, 0.7, Color(0.78, 0.76, 0.7, 0.4), 0.0, false, 0.0, 2.5)
				fx.light(m, Color(1.0, 0.8, 0.5), 3.5, 0.12, 8.0)
				fx.shake = maxf(fx.shake, 0.3)
			Sfx.play("shot_" + d.id, -3.0 if not d.has("high") else -1.0)
		"stream":
			var reach: float = d.range * (1.25 if g.form == 2 else 1.0)
			var cone: float = deg_to_rad(d.spread * (1.5 if g.form == 1 else 1.0))
			var fly: float = reach / d.speed * 1.1
			for k in (3 if fx.low else 5):
				var a := randf_range(-cone, cone) * 0.5
				var v: Vector3 = dir.rotated(Vector3.UP, a) * d.speed * randf_range(0.7, 1.1)
				if d.id == "acid":
					# thick drops that arc, fall and leave their mark
					var p := fx.puff(Fx.K.BLOB, m + dir * 0.3, v * 0.6 + Vector3(0, randf_range(1.2, 3.2), 0), randf_range(0.18, 0.32), 0.14, fly * 1.6, col, 0.0, false, 7.0)
					if p and k == 0:
						p.mark = randf_range(0.25, 0.45)
				elif g.el == D.ICE:
					fx.frost(m + dir * 0.2, v, randf_range(0.7, 1.25), fly)
				else:
					fx.flame(m + dir * 0.2, v, randf_range(0.8, 1.55), col, fly * randf_range(0.8, 1.15))
			if d.id == "acid":
				fx.puff(Fx.K.SMOKE, m + dir * 0.5, dir * d.speed * 0.5, 0.3, 1.1, fly, Color(col.r, col.g, col.b, 0.28), 0.0)
			elif g.el == D.ICE:
				fx.puff(Fx.K.GLOW, m + dir * randf_range(1.0, reach * 0.8) + Vector3(0, -0.9, 0), Vector3.ZERO, 0.8, 1.6, 0.3, Color(0.8, 0.96, 1.0, 0.35), 0.6, true)
			else:
				# embers that rise out of the stream, and dark smoke where it ends
				for k in 2:
					fx.puff(Fx.K.GLOW, m + dir * randf_range(1.0, reach * 0.85), dir * 1.5 + Vector3(randf_range(-1, 1), randf_range(1.5, 3.5), randf_range(-1, 1)), 0.16, 0.04, 0.55, Color(1.0, 0.72, 0.25), 1.0)
				if alt % 3 == 0:
					fx.puff(Fx.K.SMOKE, m + dir * reach * 0.85 + Vector3(0, 0.6, 0), Vector3(0, 1.4, 0), 0.5, 1.7, 0.7, Color(0.1, 0.09, 0.09, 0.35), 0.0)
				fx.shake = maxf(fx.shake, 0.05)
			var wet: Array = []
			var first: Zed = null
			var first_d := 1e9
			for z in zeds:
				if z.state == 3 or z.ally:
					continue
				var to := z.pos - hpos
				var dist := to.length() - z.r
				if dist < reach and absf(wrapf(atan2(to.x, to.y) - hface, -PI, PI)) < cone * 0.5 + 0.12:
					wet.append(z)
					if dist < first_d:
						first_d = dist
						first = z
					if rng.randf() < 0.55:
						hurt(z, dmg * 1.8, g.el, to.normalized(), false, 0.1)
			_stream_form(g, first, wet, m, dir, reach, dmg, col)
			_hit_barrels(hpos + Vector2(dir.x, dir.z) * reach * 0.6, reach * 0.5, dmg, g.el)
			if alt % 3 == 0:
				fx.light(m + dir * 2.0, col, 1.6, 0.12, 7.0)
			if d.has("puddle") and alt % 14 == 0:
				# what the stream leaves on the ground keeps eating at whatever walks in
				var pp := hpos + Vector2(dir.x, dir.z).rotated(rng.randf_range(-cone, cone) * 0.5) * reach * rng.randf_range(0.45, 0.95)
				pools.append({"p": pp, "r": 1.4, "t": 2.8, "dps": dmg * 6.0, "el": g.el, "tick": 0.0})
				fx.acid_splash(v3(pp), 1.4, 2.8)
			Sfx.play("shot_" + d.id, -6.0, 1.0, 0.17)
		"rail":
			# one line through everything in the lane; the longer it waited, the harder it hits
			var k: float = 1.0 + minf(g.charge, d.charge) * 0.75
			g.charge = 0.0
			var d2 := Vector2(dir.x, dir.z)
			var a2 := Vector2(m.x, m.z)
			var b2: Vector2 = a2 + d2 * d.range
			var lane: Array = []
			for z in zeds:
				if z.state != 3 and not z.ally and _seg_dist(a2, b2, z.pos) < z.r + (1.0 if g.form == 2 else 0.45):      # pierce: a lane twice as wide
					lane.append(z)
					fx.hit(v3(z.pos) + Vector3(0, 1.1 + z.alt, 0), dir, col, 3)
					z.knock += d2 * d.knock * (0.15 if z.boss or z.elite else 1.0)
					hurt(z, dmg * k, g.el, d2, false)
					if g.form == 3:
						_blast(z.pos, 1.3, dmg * k * 0.35, g.el, false)
			_rail_form(g, lane, m, d2, dmg * k, col)
			for b: Dictionary in barrels:
				if b.hp > 0.0 and _seg_dist(a2, b2, b.p) < 0.9:
					_hit_barrels(b.p, 0.5, dmg * k, g.el)
			if not at_wall:
				_wall_hit(a2, b2, d.dmg * k)
			var end: Vector3 = m + dir * d.range
			fx.bolt(m, end, col, 0.1 + 0.06 * k, 0.24, 0.04)
			fx.bolt(m, end, Color(1, 1, 1), 0.05, 0.16, 0.0)
			fx.muzzle(m, dir, col, 1.2 + 0.3 * k)
			fx.light(m, col, 2.0 + k, 0.14, 8.0)
			fx.shake = maxf(fx.shake, 0.12 + 0.06 * k)
			if k > 3.4:
				fx.text.emit(m + Vector3(0, 1.2, 0), T.t("ĐẦY ĐIỆN!", "FULL CHARGE!"), col, 40)
			Sfx.play("shot_railgun", -3.0)
		"melee":
			# the body winds up now; the edge lands a moment later (_cut_due)
			var wind: float = d.get("wind", 0.09)
			if d.has("thrust"):
				hero.hold.jab(wind)
			else:
				# the fastest blades show every second cut, or the arms would only blur
				var swings: Array = d.swings
				var skip := 2 if float(d.rate) > 5.0 else 1
				if alt % skip == 0:
					cut_i += 1
					cut_name = swings[cut_i % swings.size()]
					hero.swing(cut_name, wind, skip * 0.97 / float(d.rate))
			Sfx.play("shot_" + d.id, -5.0, randf_range(0.94, 1.08), 0.08)
			cuts_due.append({"g": g, "t": wind, "dmg": dmg, "col": col, "aim": target, "dir": dir, "cut": cut_name})
		"laser":
			# one steady ray: it bites harder the longer it stays on the same body
			if g.lock != target:
				g.lock = target
				g.heat = 0.0
			g.heat = minf(1.0, g.heat + 1.0 / (float(d.rate) * float(d.heat)))
			var hk: float = 1.0 + g.heat * 1.5
			if g.el < 0:
				col = Color(1.0, 0.25, 0.2)
			var to3 := v3(target.pos) + Vector3(0, 1.1 + target.alt, 0)
			fx.bolt(m, to3, col, 0.06 + 0.08 * g.heat, 0.09, 0.0)
			fx.bolt(m, to3, Color(1, 1, 1), 0.025 + 0.035 * g.heat, 0.07, 0.0)
			fx.puff(Fx.K.GLOW, to3, Vector3.ZERO, 0.5 + 0.6 * g.heat, 0.2, 0.1, col)
			if alt % 2 == 0:
				fx.sparks(to3, -dir, 2, 1.2, col.lerp(Color(1, 1, 1), 0.5), 7.0)
			if alt % 4 == 0:
				fx.light(to3, col, 1.5 + g.heat * 2.0, 0.1, 5.0)
				fx.puff(Fx.K.SMOKE, to3, Vector3(0, 1.5, 0), 0.2, 0.7, 0.4, Color(0.2, 0.2, 0.2, 0.3), 0.0)
			if target.move == "barrel":
				_hit_barrels(target.pos, 0.8, dmg * hk, g.el)
			elif target.move != "wall":
				hurt(target, dmg * hk, g.el, Vector2(dir.x, dir.z), false, 0.25)
				_ray_form(g, m, to3, dmg * hk, col)
			Sfx.play("shot_laser", -4.0, 0.9 + g.heat * 0.5, 0.2)
		"pulse":
			# a wall of pressure: everything in the cone is hit at once and thrown back, boards or no boards
			var preach: float = d.range * (1.25 if g.form == 2 else 1.0)
			var pcos: float = cos(deg_to_rad(minf(d.spread * (1.5 if g.form == 1 else 1.0), 200.0)) * 0.5)
			var pd := Vector2(dir.x, dir.z)
			var pnear := _pressure(pd, preach, pcos, dmg, d.knock, g.el)
			_hit_barrels(hpos + pd * preach * 0.5, preach * 0.5, dmg, g.el)
			match g.form:
				0:   # bounce: the echo comes after
					get_tree().create_timer(0.3).timeout.connect(func():
						if not over and not dead:
							_pressure(pd, preach, pcos, dmg * 0.5, float(d.knock) * 0.5, g.el)
							fx.ring(v3(hpos + pd * preach * 0.5), preach * 0.5, col, 0.3))
				3:   # burst on the nearest
					if pnear:
						_blast(pnear.pos, 2.0, dmg * 0.5, g.el, false)
				4:   # split: as much behind the back, half as hard
					_pressure(-pd, preach, pcos, dmg * 0.5, d.knock, g.el)
					fx.ring(v3(hpos - pd * preach * 0.5), preach * 0.5, col, 0.3)
			for k in (2 if fx.low else 4):
				fx.puff(Fx.K.RING, m + dir * (0.4 + k * 0.5) + Vector3(0, -0.9, 0), dir * (9.0 + k * 2.0), 0.5 + k * 0.3, 2.6 + k * 1.1, 0.32 + k * 0.03, Color(col.r, col.g, col.b, 0.7), 1.0, true)
				fx.puff(Fx.K.SMOKE, m + dir * (1.0 + k * 1.2), dir * 6.0 + Vector3(0, 0.8, 0), 0.5, 1.8, 0.5, Color(0.8, 0.78, 0.72, 0.25), 0.0)
			fx.muzzle(m, dir, col, 1.6)
			fx.light(m, col, 3.0, 0.12, 8.0)
			fx.shake = maxf(fx.shake, 0.3)
			Sfx.play("shot_sonic", -3.0)
		"orb":
			# a dark ball that flies to where the target stood, hangs there and drags the pack in
			var s := Shot.new()
			s.kind = "orb"
			s.pos = m
			s.prev = m
			s.vel = dir * float(d.speed)
			s.dmg = dmg
			s.el = g.el
			s.form = g.form
			s.col = col if g.el >= 0 else Color(0.7, 0.45, 1.0)
			s.radius = d.radius
			s.life = maxf(0.25, Vector2(m.x, m.z).distance_to(target.pos) / float(d.speed))
			s.arc_d = float(d.hold) * (1.4 if g.form == 2 else 1.0)      # pierce: it holds on longer
			if g.form == 4:
				# split: two lesser ones, to either side
				s.dmg *= 0.6
				s.radius *= 0.85
				s.vel = (dir * float(d.speed)).rotated(Vector3.UP, 0.32)
				var s2 := Shot.new()
				for k in ["kind", "pos", "prev", "dmg", "el", "form", "col", "radius", "life", "arc_d"]:
					s2.set(k, s.get(k))
				s2.vel = (dir * float(d.speed)).rotated(Vector3.UP, -0.32)
				shots.append(s2)
			shots.append(s)
			fx.muzzle(m, dir, s.col, 1.8)
			fx.light(m, s.col, 3.0, 0.14, 8.0)
			fx.shake = maxf(fx.shake, 0.25)
			Sfx.play("shot_blackhole", -2.0)
		"beam":
			var chain: int = d.chain + (2 if g.form == 0 else 0)
			var from := m
			var zc := target
			var seen: Array = []
			var dm := dmg
			for k in chain + 1:
				if zc == null:
					break
				seen.append(zc)
				var to3 := v3(zc.pos) + Vector3(0, 1.1 + zc.alt, 0)
				fx.bolt(from, to3, col, 0.14 if k == 0 else 0.1, 0.12, 0.35)
				fx.bolt(from, to3, Color(1, 1, 1), 0.05, 0.08, 0.2)
				fx.puff(Fx.K.CRACKLE, to3, Vector3.ZERO, 0.9, 1.5, 0.12, col)
				if zc.move == "wall":
					break
				if zc.move == "barrel":
					_hit_barrels(zc.pos, 0.8, dm, g.el)
					break
				hurt(zc, dm, g.el, (zc.pos - hpos).normalized(), false)
				if g.form == 3:
					_blast(zc.pos, 1.3, dm * 0.5, g.el, false)
				if g.form == 1 and g.el >= 0:      # spread: whoever stands by a link is marked too
					for o in zeds:
						if o.state != 3 and not o.ally and o != zc and o.pos.distance_to(zc.pos) < 2.0:
							_mark(o, g.el, dm)
					fx.ring(v3(zc.pos), 2.0, col, 0.18)
				from = to3
				dm *= 0.95 if g.form == 2 else 0.8      # pierce: longer leaps that hardly lose anything
				var nb: Zed = null
				var nd := 7.0 if g.form == 2 else 4.6
				for z in zeds:
					if z.state != 3 and not z.ally and not seen.has(z) and z.pos.distance_to(zc.pos) < nd:
						nd = z.pos.distance_to(zc.pos)
						nb = z
				zc = nb
			if g.form == 4:      # split: a second arc leaves the gun for two others
				var start := m
				var near_to := hpos
				for k in 2:
					var o := _next_body(near_to, float(d.range) if k == 0 else 4.6, seen)
					if o == null or (k == 0 and arena.blocked(hpos, o.pos)):
						break
					seen.append(o)
					var to3 := v3(o.pos) + Vector3(0, 1.1 + o.alt, 0)
					fx.bolt(start, to3, col, 0.1, 0.12, 0.35)
					fx.bolt(start, to3, Color(1, 1, 1), 0.04, 0.08, 0.2)
					hurt(o, dmg * 0.5, g.el, (o.pos - near_to).normalized(), false)
					start = to3
					near_to = o.pos
			fx.light(m, col, 2.2, 0.1, 6.0)
			Sfx.play("shot_tesla", -5.0, 1.0, 0.05)


# ------------------------------------------------------------------ shots
func _shots(dt: float) -> void:
	var i := 0
	while i < shots.size():
		var s := shots[i]
		var gone := false
		s.prev = s.pos
		if s.kind == "arc":
			s.arc_t += dt / s.arc_d
			var k := minf(1.0, s.arc_t)
			s.pos = s.arc_from.lerp(s.arc_to, k) + Vector3(0, sin(k * PI) * s.arc_h, 0)
			fx.puff(Fx.K.GLOW, s.pos, Vector3.ZERO, 0.5, 0.2, 0.18, s.col)
			fx.puff(Fx.K.SMOKE, s.pos, Vector3.ZERO, 0.25, 0.6, 0.35, Color(0.7, 0.7, 0.7, 0.3), 0.0)
			if k >= 1.0:
				_blast(Vector2(s.pos.x, s.pos.z), s.radius, s.dmg, s.el, true, s.knock)
				if s.radius > 3.3:
					# a mortar shell: the ground jumps
					fx.puff(Fx.K.RING, s.pos + Vector3(0, 0.1, 0), Vector3.ZERO, 1.0, s.radius * 2.6, 0.35, Color(1.0, 0.9, 0.7, 0.8), 1.0, true)
					fx.sparks(s.pos + Vector3(0, 0.6, 0), Vector3(1, 0, 0), 8, PI, Color(1.0, 0.8, 0.4), 18.0)
					fx.shake = maxf(fx.shake, 0.65)
					_hitstop(0.05)
				_boom_form(s, Vector2(s.pos.x, s.pos.z))
				gone = true
		elif s.kind == "rocket":
			s.pos += s.vel * dt
			s.life -= dt
			var fd := s.vel.normalized()
			fx.puff(Fx.K.FLAME, s.pos - fd * 0.5, -fd * 2.0, 0.45, 0.2, 0.14, Color(1.0, 0.7, 0.3), 1.0)
			fx.puff(Fx.K.SMOKE, s.pos - fd * 0.8, Vector3(randf_range(-0.3, 0.3), 0.5, randf_range(-0.3, 0.3)), 0.3, 1.1, 0.7, Color(0.75, 0.73, 0.7, 0.38), 0.0)
			fx.tracer(s.pos - fd * 0.9, s.pos, Color(1.0, 0.85, 0.6), 0.2)
			var r2 := Vector2(s.pos.x, s.pos.z)
			var met := s.life <= 0.0 or (s.pos.y - v3(r2).y < 3.0 and arena.blocked(Vector2(s.prev.x, s.prev.z), r2))
			if not met:
				for z in zeds:
					if z.state != 3 and not z.ally and not s.hit.has(z) and _seg_dist(Vector2(s.prev.x, s.prev.z), r2, z.pos) < z.r + 0.45:
						met = true
						break
				if met and s.form == 2 and s.bounce == 0:
					# pierce: a first, smaller blast on the way through, and on to the next
					s.bounce = 1
					met = false
					s.life = maxf(s.life, 0.3)
					for z in zeds:
						if z.pos.distance_to(r2) < z.r + 1.6:
							s.hit.append(z)
					_blast(r2, s.radius * 0.65, s.dmg * 0.5, s.el, true, s.knock * 0.5)
					fx.explosion(v3(r2) + Vector3(0, 0.8, 0), s.radius * 0.6)
			if met:
				if s.form != 2:
					_boom_form(s, r2)
				_blast(r2, s.radius, s.dmg, s.el, true, s.knock)
				var c3 := v3(r2) + Vector3(0, 0.8, 0)
				fx.explosion(c3, s.radius * 1.15)
				fx.puff(Fx.K.RING, c3 + Vector3(0, -0.7, 0), Vector3.ZERO, 1.0, s.radius * 2.6, 0.35, Color(1.0, 0.9, 0.7, 0.8), 1.0, true)
				fx.sparks(c3, Vector3(1, 0, 0), 8, PI, Color(1.0, 0.8, 0.4), 18.0)
				fx.light(c3, Color(1.0, 0.75, 0.4), 6.0, 0.3, 16.0)
				fx.shake = maxf(fx.shake, clampf(0.17 * s.radius, 0.3, 1.0))
				if s.radius >= 3.5:
					Sfx.play("boom_big", 2.0, 0.9 if s.radius < 6.0 else 0.7)
					_hitstop(0.06 if s.radius < 6.0 else 0.1)
				for j in s.cluster:
					# the bomblets hop out and go off around the place
					var q := r2 + Vector2.from_angle(TAU * j / s.cluster + rng.randf_range(-0.3, 0.3)) * rng.randf_range(1.6, 3.8)
					var n := Shot.new()
					n.kind = "arc"
					n.arc_from = c3
					n.arc_to = v3(q)
					n.arc_d = rng.randf_range(0.4, 0.8)
					n.arc_h = 2.2
					n.pos = c3
					n.prev = c3
					n.dmg = s.dmg * 0.45
					n.el = s.el
					n.form = -1
					n.col = s.col
					n.radius = 1.9
					n.knock = 1.5
					n.life = 9.0
					shots.append(n)
					fx.telegraph(n.arc_to, n.radius, Color(s.col, 0.5), n.arc_d)
				if s.radius >= 6.0:
					# a missile: the blast walks outwards and leaves the ground burning
					for j in 6:
						var q := r2 + Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(1.5, s.radius * 0.8)
						get_tree().create_timer(0.1 + j * 0.08).timeout.connect(_blast.bind(q, s.radius * 0.42, s.dmg * 0.22, s.el, true, 0.6))
						pools.append({"p": q, "r": 1.8, "t": 4.5, "dps": s.dmg * 0.09, "el": D.FIRE, "tick": 0.0})
					fx.explosion(c3 + Vector3(0, 2.2, 0), s.radius * 0.8)
					fx.puff(Fx.K.RING, c3 + Vector3(0, -0.7, 0), Vector3.ZERO, 2.0, s.radius * 3.6, 0.6, Color(1.0, 0.95, 0.85, 0.7), 1.0, true)
				gone = true
		elif s.kind == "orb":
			var c2 := Vector2(s.pos.x, s.pos.z)
			if s.life > 0.0:
				s.pos += s.vel * dt
				s.life -= dt
				if arena.blocked(c2, Vector2(s.pos.x, s.pos.z)):
					s.pos = s.prev
					s.life = 0.0
			else:
				s.arc_t += dt
			var hang := s.life <= 0.0
			fx.puff(Fx.K.GLOW, s.pos, Vector3.ZERO, 1.7 if hang else 0.9, 1.0, 0.09, Color(s.col, 0.55))
			fx.puff(Fx.K.GLOW, s.pos, Vector3.ZERO, 0.95 if hang else 0.5, 0.5, 0.1, Color(0.03, 0.01, 0.06, 1.0), 0.0)
			if hang:
				for j in (1 if fx.low else 3):      # dust drawn in from all round
					var a := randf() * TAU
					var rr := randf_range(2.0, s.radius)
					var from := s.pos + Vector3(cos(a) * rr, randf_range(-0.9, 0.4), sin(a) * rr)
					fx.puff(Fx.K.GLOW, from, (s.pos - from) / 0.35, 0.2, 0.05, 0.35, s.col)
				if int(s.arc_t * 4.0) != int((s.arc_t - dt) * 4.0):
					fx.puff(Fx.K.RING, v3(c2) + Vector3(0, 0.1, 0), Vector3.ZERO, s.radius * 2.0, 0.6, 0.3, Color(s.col, 0.5), 1.0, true)
					for z in zeds:
						if z.state != 3 and not z.ally and z.pos.distance_to(c2) < s.radius:
							hurt(z, s.dmg * 0.07, s.el, (c2 - z.pos).normalized(), true, 0.5)
						elif s.form == 1 and s.el >= 0 and z.state != 3 and not z.ally and z.pos.distance_to(c2) < s.radius * 1.5:
							_mark(z, s.el, s.dmg * 0.05)      # spread: the element reaches past the pull
				for z in zeds:
					if z.state == 3 or z.ally:
						continue
					var to := c2 - z.pos
					var dist := to.length()
					if dist < s.radius:
						if dist > 0.7:
							z.knock = to / dist * 8.5 * (0.1 if z.boss else (0.45 if z.elite else 1.0))
						elif not z.boss:
							z.knock = Vector2.ZERO
							z.stun = maxf(z.stun, 0.2)
				if s.arc_t >= s.arc_d and s.form == 0 and s.bounce == 0:
					# bounce: it lets go here and moves on to the next pack, half as strong
					var nb := _next_body(c2, 11.0, zeds.filter(func(o): return o.pos.distance_to(c2) < s.radius))
					if nb:
						var n := Shot.new()
						n.kind = "orb"
						n.pos = s.pos
						n.prev = s.pos
						var go := v3(nb.pos) - v3(c2)
						n.vel = go.normalized() * 11.0
						n.life = go.length() / 11.0
						n.dmg = s.dmg * 0.5
						n.el = s.el
						n.form = 0
						n.bounce = 1
						n.col = s.col
						n.radius = s.radius * 0.8
						n.arc_d = s.arc_d * 0.7
						shots.append(n)
				if s.arc_t >= s.arc_d and s.form == 3:
					s.dmg *= 1.5      # burst: it lets go harder
				if s.arc_t >= s.arc_d:
					_blast(c2, s.radius * 0.55, s.dmg, s.el, true, 2.0)
					fx.shock(v3(c2), s.radius * 0.8, s.col)
					fx.puff(Fx.K.RING, v3(c2) + Vector3(0, 0.1, 0), Vector3.ZERO, 0.6, s.radius * 2.4, 0.4, Color(s.col, 0.8), 1.0, true)
					fx.light(s.pos, s.col, 6.0, 0.3, 14.0)
					fx.shake = maxf(fx.shake, 0.7)
					_hitstop(0.07)
					gone = true
		else:
			s.pos += s.vel * dt
			s.life -= dt
			var tail := s.pos - s.vel.normalized() * minf(1.6, s.vel.length() * 0.035) * s.tail
			fx.tracer(tail, s.pos, s.col, s.w)
			if s.core:
				fx.tracer(tail.lerp(s.pos, 0.4), s.pos, Color(1, 1, 1), s.w * 0.45)
			if s.saw and randf() < dt * 40.0:
				fx.sparks(s.pos, -s.vel.normalized(), 1, 1.2, Color(1.0, 0.8, 0.4), 5.0)
			var p2 := Vector2(s.pos.x, s.pos.z)
			if s.saw:
				fx.puff(Fx.K.GLOW, s.pos, Vector3.ZERO, 0.45, 0.2, 0.1, Color(0.9, 0.9, 0.95))
				if absf(s.pos.x) > arena.half_w - 0.4 and s.vel.x * s.pos.x > 0.0:
					# off the kerb and back across the road, a little meaner
					s.vel.x = -s.vel.x
					s.bounce += 1
					s.dmg *= 1.3
					s.pierce = maxi(s.pierce, 4)
					s.hit.clear()
					fx.hit(s.pos, Vector3(-signf(s.pos.x), 0, 0), Color(1, 0.85, 0.5), 4)
					if s.bounce > 5:
						gone = true
			if s.enemy:
				if _seg_dist(Vector2(s.prev.x, s.prev.z), p2, hpos) < 0.6:
					hurt_hero(s.dmg, p2 - Vector2(s.vel.x, s.vel.z))
					gone = true
			else:
				for z in zeds:
					if z.state == 3 or z.ally or s.hit.has(z):
						continue
					if _seg_dist(Vector2(s.prev.x, s.prev.z), p2, z.pos) < z.r + 0.12:
						_shot_hit(s, z)
						if s.pierce <= 0:
							gone = true
							break
						s.pierce -= 1
						s.dmg *= 0.85
				if not gone:
					for b: Dictionary in barrels:
						if b.hp > 0.0 and p2.distance_to(b.p) < 0.9:
							_hit_barrels(b.p, 0.5, s.dmg, s.el)
							gone = true
							break
			if not gone and s.life <= 0.0:
				if s.kind == "arrow" and not s.back:
					# the arrow turns round and may hit everything once more
					s.back = true
					s.hit.clear()
					s.life = 1.2
					s.pierce = 6
				else:
					gone = true
			if s.back:
				var home := v3(hpos) + Vector3(0, 1.2, 0) - s.pos
				s.vel = home.normalized() * s.vel.length()
				if home.length() < 0.8:
					gone = true
			if not gone and not s.back and not s.saw and s.pos.y - v3(p2).y < 3.0 and arena.blocked(Vector2(s.prev.x, s.prev.z), p2):
				fx.hit(s.pos, s.vel.normalized(), Color(1, 0.85, 0.6), 2)
				if s.wall > 0.0:
					_wall_hit(Vector2(s.prev.x, s.prev.z), p2, s.wall)
				gone = true
		if gone:
			shots[i] = shots[-1]
			shots.pop_back()
		else:
			i += 1


## The body nearest the hero that is not the one being shot: what the other hand of a pair of pistols takes.
func _second_target(g: GunRt) -> Zed:
	var best: Zed = null
	var bd: float = g.def.range + 0.5
	for z in zeds:
		if z.state == 3 or z.ally or z == target:
			continue
		var d := z.pos.distance_to(hpos) - z.r
		if d < bd and (d < 1.0 or not arena.blocked(hpos, z.pos)):
			bd = d
			best = z
	return best


func _seg_dist(a: Vector2, b: Vector2, p: Vector2) -> float:
	var ab := b - a
	var l2 := ab.length_squared()
	if l2 < 0.00001:
		return a.distance_to(p)
	return (a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0)).distance_to(p)


## What the form does once a rocket or a shell has gone off at p.
func _boom_form(s: Shot, p: Vector2) -> void:
	match s.form:
		0:   # bounce: what is left of it hops to the next body
			if s.bounce > 0:
				return
			var nb: Zed = null
			var nd := 8.0
			for o in zeds:
				var od := o.pos.distance_to(p)
				if o.state != 3 and not o.ally and od < nd and od > s.radius * 0.5:
					nd = od
					nb = o
			if nb:
				var n := Shot.new()
				n.kind = "arc"
				n.arc_from = v3(p) + Vector3(0, 0.8, 0)
				n.arc_to = v3(nb.pos)
				n.arc_d = 0.45
				n.arc_h = 2.4
				n.pos = n.arc_from
				n.prev = n.arc_from
				n.dmg = s.dmg * 0.5
				n.el = s.el
				n.form = 0
				n.bounce = 1
				n.col = s.col
				n.radius = s.radius * 0.7
				n.knock = s.knock * 0.6
				n.life = 9.0
				shots.append(n)
				fx.telegraph(n.arc_to, n.radius, Color(s.col, 0.5), n.arc_d)
		1:   # spread: the element reaches past the blast
			if s.el >= 0:
				for o in zeds:
					if o.state != 3 and not o.ally and o.pos.distance_to(p) < s.radius * 1.8:
						_mark(o, s.el, minf(s.dmg * 0.2, 40.0))
				fx.ring(v3(p), s.radius * 1.8, s.col, 0.35)
		2:   # pierce: a shell that lands digs in and goes off again
			get_tree().create_timer(0.35).timeout.connect(_blast.bind(p, s.radius * 0.8, s.dmg * 0.5, s.el, true, 0.6))
		4:   # split: three more around it
			for j in 3:
				var q := p + Vector2.from_angle(rng.randf() * TAU) * s.radius * 0.9
				get_tree().create_timer(0.16 + j * 0.08).timeout.connect(_blast.bind(q, s.radius * 0.6, s.dmg * 0.4, s.el, true, 0.5))


## the nearest living body to p that is not in `not_these`, within reach
func _next_body(p: Vector2, reach: float, not_these: Array) -> Zed:
	var best: Zed = null
	for o in zeds:
		if o.state != 3 and not o.ally and not not_these.has(o) and o.pos.distance_to(p) < reach:
			reach = o.pos.distance_to(p)
			best = o
	return best


## What the form adds to one tick of the laser on its target.
## Forms of the spray guns (pierce and spread are in the reach and the width of the cone itself).
func _stream_form(g: GunRt, first: Zed, wet: Array, m: Vector3, dir: Vector3, reach: float, dmg: float, col: Color) -> void:
	match g.form:
		0:   # bounce: it leaps from the nearest body to one the cone does not reach
			if first and alt % 3 == 0:
				var nb := _next_body(first.pos, 4.5, wet)
				if nb:
					var way := nb.pos - first.pos
					var from := v3(first.pos) + Vector3(0, 1.0 + first.alt, 0)
					for k in 3:
						_jet(g, from, d3(way) * randf_range(2.6, 3.6) + Vector3(0, 0.6, 0), 0.34, 0.7, col)
					hurt(nb, dmg * 2.6, g.el, way.normalized(), false, 0.3)
		3:   # burst: what has soaked in goes off
			if first and alt % 8 == 0:
				_blast(first.pos, 1.7, dmg * 3.5, g.el, false)
		4:   # split: two thinner jets, one to each side
			for side: float in [-0.85, 0.85]:
				var to_dir := dir.rotated(Vector3.UP, side)
				_jet(g, m + to_dir * 0.2, to_dir.rotated(Vector3.UP, randf_range(-0.12, 0.12)) * float(g.def.speed) * 0.9, reach * 0.8 / float(g.def.speed), 0.75, col)
				for z: Zed in zeds.duplicate():
					if z.state == 3 or z.ally or wet.has(z):
						continue
					var to := z.pos - hpos
					if to.length() - z.r < reach * 0.8 and absf(wrapf(atan2(to.x, to.y) - hface - side, -PI, PI)) < 0.28 and rng.randf() < 0.55:
						hurt(z, dmg * 0.9, g.el, to.normalized(), false, 0.1)


func _jet(g: GunRt, from: Vector3, vel: Vector3, life: float, size: float, col: Color) -> void:
	if g.def.id == "acid":
		fx.puff(Fx.K.BLOB, from, vel + Vector3(0, 1.5, 0), 0.24 * size, 0.12, life * 1.3, col, 0.0, false, 7.0)
	elif g.el == D.ICE:
		fx.frost(from, vel, size, life)
	else:
		fx.flame(from, vel, size, col, life)


## Forms of the railgun (burst is where it hits, pierce is the width of its lane). lane: the bodies the slug went through.
func _rail_form(g: GunRt, lane: Array, m: Vector3, d2: Vector2, amount: float, col: Color) -> void:
	if lane.is_empty():
		return
	match g.form:
		0:   # bounce: off the last body and through whoever stands the way of the next one
			var last: Zed = lane[0]
			for z: Zed in lane:
				if z.pos.distance_to(hpos) > last.pos.distance_to(hpos):
					last = z
			var nb := _next_body(last.pos, 8.0, lane)
			if nb:
				var way := (nb.pos - last.pos).normalized()
				_rail_line(v3(last.pos) + Vector3(0, 1.1 + last.alt, 0), way, 9.0, amount * 0.5, g.el, col, lane)
		1:   # spread
			if g.el >= 0:
				for z: Zed in lane:
					for o in zeds:
						if o.state != 3 and not o.ally and not lane.has(o) and o.pos.distance_to(z.pos) < 2.2:
							_mark(o, g.el, amount * 0.3)
					fx.ring(v3(z.pos), 2.2, col, 0.25)
		4:   # split: two thinner slugs to either side
			for side: float in [-0.24, 0.24]:
				_rail_line(m, d2.rotated(side), float(g.def.range), amount * 0.4, g.el, col, lane)


func _rail_line(from: Vector3, way: Vector2, reach: float, amount: float, el: int, col: Color, skip: Array) -> void:
	var a := Vector2(from.x, from.z)
	var b := a + way * reach
	var wall := 1.0
	while wall > 0.15 and arena.blocked(a, a.lerp(b, wall)):
		wall -= 0.1
	b = a.lerp(b, wall)
	fx.bolt(from, Vector3(b.x, from.y, b.y), col, 0.14, 0.22, 0.0)
	fx.bolt(from, Vector3(b.x, from.y, b.y), Color(1, 1, 1), 0.05, 0.16, 0.0)
	for o: Zed in zeds.duplicate():
		if o.state != 3 and not o.ally and not skip.has(o) and _seg_dist(a, b, o.pos) < o.r + 0.35:
			fx.hit(v3(o.pos) + Vector3(0, 1.1 + o.alt, 0), d3(way), col, 2)
			hurt(o, amount, el, way, false)


func _ray_form(g: GunRt, m: Vector3, to3: Vector3, amount: float, col: Color) -> void:
	var hit: Array = [target]
	match g.form:
		0:   # bounce: off the target and on to two more
			var from := target.pos
			for k in 2:
				var nb := _next_body(from, 5.0, hit)
				if nb == null:
					break
				hit.append(nb)
				amount *= 0.55
				fx.bolt(v3(from) + Vector3(0, 1.1, 0), v3(nb.pos) + Vector3(0, 1.1, 0), col, 0.06, 0.09, 0.0)
				hurt(nb, amount, g.el, (nb.pos - from).normalized(), false, 0.25)
				from = nb.pos
		1:   # spread
			if g.el >= 0 and alt % 5 == 0:
				for o in zeds:
					if o.state != 3 and not o.ally and o != target and o.pos.distance_to(target.pos) < 2.2:
						_mark(o, g.el, amount)
				fx.ring(v3(target.pos), 2.2, col, 0.2)
		2:   # pierce: the ray goes on to the end of its reach
			var a := Vector2(m.x, m.z)
			var b := a + (Vector2(to3.x, to3.z) - a).normalized() * float(g.def.range)
			fx.bolt(to3, Vector3(b.x, to3.y, b.y), col, 0.07, 0.09, 0.0)
			for o: Zed in zeds.duplicate():
				if o.state != 3 and not o.ally and o != target and _seg_dist(a, b, o.pos) < o.r + 0.25 and not arena.blocked(hpos, o.pos):
					hurt(o, amount * 0.7, g.el, (b - a).normalized(), false, 0.25)
		3:   # burst: every so often the heat lets go
			if alt % 7 == 0:
				_blast(target.pos, 1.6, amount * 3.0, g.el, false)
		4:   # split: two thinner rays on the nearest others
			for k in 2:
				var nb := _next_body(hpos, float(g.def.range), hit)
				if nb == null:
					break
				hit.append(nb)
				if not arena.blocked(hpos, nb.pos):
					fx.bolt(m, v3(nb.pos) + Vector3(0, 1.1, 0), col, 0.045, 0.09, 0.0)
					hurt(nb, amount * 0.4, g.el, (nb.pos - hpos).normalized(), false, 0.25)


## One push of the sonic gun from where the hero stands; returns the nearest body it met.
func _pressure(pd: Vector2, reach: float, arc_cos: float, dmg: float, knock: float, el: int) -> Zed:
	var first: Zed = null
	var fd := 1e9
	for z: Zed in zeds.duplicate():
		if z.state == 3 or z.ally:
			continue
		var to := z.pos - hpos
		var dist := to.length() - z.r
		if dist < reach and (dist < 1.0 or to.normalized().dot(pd) > arc_cos):
			var near: float = 1.0 - 0.5 * clampf(dist / reach, 0.0, 1.0)
			if dist < fd:
				fd = dist
				first = z
			z.knock += to.normalized() * knock * near * (0.15 if z.boss or z.elite else 1.0)
			if not z.boss:
				z.stun = maxf(z.stun, 0.45)
			hurt(z, dmg * near, el, to.normalized(), false)
	return first


## The edge of a blade passes ahead: everything in its arc is cut at once.
func _cut_lands(c: Dictionary) -> void:
	var g: GunRt = c.g
	var d: Dictionary = g.def
	var dmg: float = c.dmg
	var col: Color = c.col
	var dir: Vector3 = c.dir
	var aim: Zed = c.aim
	if aim != null and aim.state != 3 and aim.pos.distance_to(hpos) > 0.05:
		dir = d3((aim.pos - hpos).normalized())
	var aim_d: float = aim.pos.distance_to(hpos) if aim != null else 1.4
	# a blade: everything in the arc in front is cut at once
	var mreach: float = d.range * (1.25 if g.form == 2 else 1.0)      # pierce: a longer cut
	var mcos: float = cos(deg_to_rad(d.spread) * 0.5)
	var md := Vector2(dir.x, dir.z)
	var cut: Array = []
	var first: Zed = null
	var first_d := 1e9
	for z in zeds:
		if z.state == 3 or z.ally or z.alt > REACH_UP:
			continue
		var to := z.pos - hpos
		var dist := to.length() - z.r
		if dist < mreach and (dist < 0.6 or to.normalized().dot(md) > mcos):
			cut.append(z)
			if z.def.has("flyer") and z.move == "low":
				# hooked while it hangs low: three strikes in one pass pull it out of the air
				z.cuts += 1
				if z.cuts >= 3:
					z.cuts = 0
					z.stun = maxf(z.stun, 3.0)
					fx.text.emit(v3(z.pos) + Vector3(0, 3.6, 0), T.t("KÉO RƠI!", "PULLED DOWN!"), Kit.GOLD, 56)
					Sfx.play("interrupt", -2.0)
			if dist < first_d:
				first_d = dist
				first = z
	for z: Zed in cut:
		var to := (z.pos - hpos).normalized()
		z.knock += to * d.knock * (0.15 if z.boss or z.elite else 1.0)
		fx.hit(v3(z.pos) + Vector3(0, 1.1 * SC, 0), dir, col, 3)
		# a blade with focus puts its weight on the body nearest the edge
		hurt(z, dmg * (float(d.get("focus", 1.0)) if z == first else 1.0), g.el, to, false)
		if not z.boss:
			# steel makes them flinch; the axe leaves them reeling
			z.stun = maxf(z.stun, float(d.get("stun", 0.0 if z.elite else 0.22)))
		if z.state == 3 and not dead:
			hp = minf(max_hp, hp + max_hp * float(hdef.get("leech", 0.012)))      # a kill up close gives some health back
		elif (z.boss or z.elite) and z == first and not dead:
			hp = minf(max_hp, hp + max_hp * float(hdef.get("leech", 0.012)) / float(d.rate))      # and so does a second of cutting at a big one
	_hit_barrels(hpos + md * clampf(aim_d, 1.4, mreach), 1.5, dmg, g.el)
	if first:
		_cut_form(g, first, cut, dmg, mreach, mcos, md, col)
	var ce: Array = Hold.CUTS.get(String(c.cut).trim_suffix("~"), ["", 0, 0, 0, 0, 1.0, 0.0])
	var side: float = float(ce[5]) * (-1.0 if String(c.cut).ends_with("~") else 1.0)      # the trail runs the way the edge does
	var rise: float = ce[6]
	var mc := v3(hpos) + Vector3(0, 1.15, 0)
	var msw: float = maxf(deg_to_rad(d.spread), 1.75) * 0.5      # the trail is drawn wide, also for a narrow blade
	var mmid := atan2(dir.x, dir.z)
	var mcol := col.lerp(Color(1, 1, 1), 0.12)
	if d.has("thrust"):
		# a thrust: one broad streak to the end of the reach
		fx.bolt(mc + dir * 0.5, mc + dir * (mreach + 0.4), mcol, 0.42, 0.2, 0.0)
		fx.bolt(mc + dir * 0.5, mc + dir * (mreach + 0.4), Color(1, 1, 1), 0.14, 0.16, 0.0)
	else:
		# the cut: a wide crescent in the colour of the element, a white edge on it
		fx.slash(mc, mmid - side * msw, mmid + side * msw, mreach + 0.25, mreach * 0.62, mcol, 0.28, rise * 0.5, hero)
		fx.slash(mc, mmid - side * msw, mmid + side * msw, mreach + 0.3, mreach * 0.2, Color(1, 1, 1), 0.2, rise * 0.5, hero)
	fx.shake = maxf(fx.shake, 0.03 + 0.0015 * float(d.dmg))
	if first:
		Sfx.play("cut_heavy" if float(d.dmg) > 90.0 else "cut_hit", -6.0 if float(d.rate) < 5.0 else -9.0, randf_range(0.92, 1.1), 0.1)


## What the form fitted to a blade adds to a cut. `first` is the body nearest the edge, `cut` all that were hit.
func _cut_form(g: GunRt, first: Zed, cut: Array, dmg: float, reach: float, arc_cos: float, md: Vector2, col: Color) -> void:
	match g.form:
		0:   # bounce: the cut leaps on to two more bodies
			var from := first
			var hit := cut.duplicate()
			var power := dmg
			for k in 2:
				var nb: Zed = null
				var nd := 4.5
				for o in zeds:
					if o.state != 3 and not o.ally and not hit.has(o) and o.pos.distance_to(from.pos) < nd:
						nd = o.pos.distance_to(from.pos)
						nb = o
				if nb == null:
					break
				power *= 0.6
				fx.bolt(v3(from.pos) + Vector3(0, 1.1, 0), v3(nb.pos) + Vector3(0, 1.1, 0), col, 0.16, 0.18, 0.0)
				hurt(nb, power, g.el, (nb.pos - from.pos).normalized(), false)
				hit.append(nb)
				from = nb
		1:   # spread: the element jumps to the bodies around
			if g.el >= 0:
				for o in zeds:
					if o.state != 3 and not o.ally and not cut.has(o) and o.pos.distance_to(first.pos) < 2.0:
						_mark(o, g.el, dmg * 0.3)
				fx.ring(v3(first.pos), 2.0, col, 0.25)
		3:   # burst
			_blast(first.pos, 1.5, dmg * 0.5, g.el, false)
		4:   # split: a second, lighter cut behind the back
			for o in zeds:
				if o.state == 3 or o.ally or cut.has(o):
					continue
				var to := o.pos - hpos
				if to.length() - o.r < reach and to.normalized().dot(-md) > minf(arc_cos, 0.5):
					hurt(o, dmg * 0.5, g.el, to.normalized(), false)
			var back := atan2(-md.x, -md.y)
			fx.slash(v3(hpos) + Vector3(0, 1.15, 0), back - 1.0, back + 1.0, reach, reach * 0.4, col, 0.24, 0.1)


func _shot_hit(s: Shot, z: Zed) -> void:
	s.hit.append(z)
	var dir := Vector2(s.vel.x, s.vel.z).normalized()
	var at := v3(z.pos) + Vector3(0, 1.1 * SC, 0)
	fx.hit(at, s.vel.normalized(), s.col, 2)
	z.knock += dir * s.knock * (0.15 if z.boss or z.elite else 1.0)
	hurt(z, s.dmg, s.el, dir, false)
	if s.rico > 0:
		# off this body and on to the nearest other one, a little meaner
		var rb: Zed = null
		var rd := 7.0
		for o in zeds:
			if o.state != 3 and not o.ally and o != z and not s.hit.has(o) and o.pos.distance_to(z.pos) < rd and not arena.blocked(z.pos, o.pos):
				rd = o.pos.distance_to(z.pos)
				rb = o
		if rb:
			s.rico -= 1
			s.pos = at
			s.vel = (v3(rb.pos) + Vector3(0, 1.1 * SC, 0) - at).normalized() * s.vel.length()
			s.dmg *= 1.25 / 0.85
			s.pierce = maxi(s.pierce, 1)
			s.life = maxf(s.life, 0.5)
			fx.sparks(at, s.vel.normalized(), 3, 0.7, Color(1.0, 0.9, 0.5), 9.0)
			fx.puff(Fx.K.STAR, at, Vector3.ZERO, 0.6, 1.1, 0.06, Color(1.0, 0.95, 0.7))
			Sfx.play("bullet_wall", -9.0, 1.7, 0.05)
	if s.pin and z.state != 3:
		z.nails = mini(z.nails + 1, 8)
		z.slow = maxf(z.slow, 0.8)      # nailed to the road for a moment
	if s.saw and s.bounce == 0 and absf(s.vel.x) < s.vel.length() * 0.4:
		# the first body turns the blade towards the nearer kerb
		var sp := s.vel.length()
		s.vel = Vector3((1.0 if s.pos.x >= 0.0 else -1.0) * 0.72, 0.0, signf(s.vel.z) * 0.69 if s.vel.z != 0.0 else -0.69) * sp
	match s.form:
		0:   # bounce: on to the nearest other body
			if s.bounce < 2:
				var nb: Zed = null
				var nd := 5.5
				for o in zeds:
					if o.state != 3 and not o.ally and o != z and not s.hit.has(o) and o.pos.distance_to(z.pos) < nd:
						nd = o.pos.distance_to(z.pos)
						nb = o
				if nb:
					var n := Shot.new()
					n.kind = s.kind; n.pos = at; n.prev = at
					n.vel = (v3(nb.pos) + Vector3(0, 1.1, 0) - at).normalized() * s.vel.length()
					n.dmg = s.dmg * 0.7; n.el = s.el; n.form = 0; n.life = 0.4; n.col = s.col; n.bounce = s.bounce + 1
					n.hit = [z]; n.w = s.w
					shots.append(n)
		1:   # spread: the element jumps to the bodies around
			if s.el >= 0:
				for o in zeds:
					if o.state != 3 and not o.ally and o != z and o.pos.distance_to(z.pos) < 2.0:
						_mark(o, s.el, s.dmg * 0.3)
				fx.ring(v3(z.pos), 2.0, s.col, 0.25)
		3:   # explode
			_blast(z.pos, 1.5, s.dmg * 0.5, s.el, false)
		4:   # split into two
			if s.bounce < 1:
				for a: float in [-0.6, 0.6]:
					var n := Shot.new()
					n.kind = s.kind; n.pos = at; n.prev = at
					n.vel = s.vel.rotated(Vector3.UP, a)
					n.dmg = s.dmg * 0.5; n.el = s.el; n.form = 4; n.life = 0.22; n.col = s.col; n.bounce = 1
					n.hit = [z]; n.w = s.w * 0.8
					shots.append(n)


func _blast(p: Vector2, r: float, dmg: float, el: int, big: bool, knock := 1.0) -> void:
	var p3 := v3(p)
	if big:
		arena.blast(p, r, 95.0)      # a shell, a mine or a barrel: small bursts among the infected leave the houses alone
	if big:
		match el:
			D.ICE:
				fx.ice_burst(p3, r)
			D.ACID:
				fx.acid_splash(p3, r)
			D.ELEC:
				fx.shock(p3, r)
				fx.explosion(p3, r * 0.7, D.EL_COL[D.ELEC], false)
			_:
				fx.explosion(p3, r)
		arena.stain(p.x, p.y, r * 0.8, 1, 0.7)
		Sfx.play("boom_big" if r > 3.3 else "boom", -2.0, 1.0, 0.06)
	else:
		fx.puff(Fx.K.GLOW, p3 + Vector3(0, 0.8, 0), Vector3.ZERO, r, r * 2.2, 0.16, el_col(el))
		fx.ring(p3, r, el_col(el), 0.22)
	for z in zeds:
		if z.state != 3 and not z.ally:
			var d := z.pos.distance_to(p) - z.r
			if d < r:
				var dir := (z.pos - p).normalized()
				z.knock += dir * knock * 3.0 * (0.15 if z.boss else 1.0)
				hurt(z, dmg * (1.0 - 0.4 * clampf(d / r, 0.0, 1.0)), el, dir, false)
	_hit_barrels(p, r, dmg, el)


# ------------------------------------------------------------------ damage, marks, reactions
func hurt(z: Zed, amount: float, el: int, dir: Vector2, silent: bool, mark_chance := 1.0) -> void:
	if z.state == 3 or z.move == "barrel":
		return
	if gun().mut == 5 and not z.boss:      # tendrils cling to whatever is hit
		z.slow = maxf(z.slow, 1.2)
	if el == D.FIRE and not fuel.is_empty():
		_ignite(z.pos)
	if z.boss and OS.has_environment("HF_BOSS"):
		print("BOSSHIT %.0f el=%d t=%.1f hp=%.0f/%.0f" % [amount, el, time, z.hp, z.max_hp])
	var m := 1.0
	if z.brittle > 0.0:
		m *= 1.6
	if z.mark == D.ACID:
		m *= 1.2
	if el >= 0 and int(z.def.get("el", -1)) == el:
		m *= 0.45    # the infected hardly fear their own element
	if z.weak >= 0 and el == z.weak:
		m *= 2.0
		if z.state == 2 or z.state == 5:
			_interrupt(z)
	if z.freeze > 0.0:
		m *= 1.25
	if z.elite:
		m *= n_elite
	if z.perk == "armored" and not (z.weak >= 0 and el == z.weak):
		m *= 0.55
	if z.shield:
		if el >= 0 and el == int(z.def.get("melt", -2)):
			z.shield = false
			fx.text.emit(v3(z.pos) + Vector3(0, 2.8, 0), T.t("TAN GIÁP BĂNG!", "ICE SHELL MELTED!"), D.EL_COL[D.FIRE], 40)
		else:
			m *= 0.45    # the plate takes the rounds until a reaction (or fire, on ice) breaks it
	if z.ward > 0.0:
		z.ward -= amount * m * (2.0 if z.weak >= 0 and el == z.weak else 1.0)
		if z.ward <= 0.0:
			fx.text.emit(v3(z.pos) + Vector3(0, 2.8, 0), T.t("VỠ KHIÊN!", "WARD BROKEN!"), Kit.AMBER, 40)
			fx.ring(v3(z.pos), 2.0, Kit.BLUE, 0.3)
		m *= 0.15
	if z.hp < z.max_hp * 0.5:
		m *= n_low
	var dealt := amount * m
	z.hp -= dealt
	z.flash = 0.06
	z.num_acc += dealt
	if el >= 0:
		z.num_el = el
	if not silent and z.state == 1 and not z.boss and z.hp > 0.0 and dealt > z.max_hp * 0.18 and time - z.flinch_at > 1.2:
		# a hit that takes a good part of it makes it flinch
		z.flinch_at = time
		z.stun = maxf(z.stun, 0.2)
		z.rig.play("jolt" if el == D.ELEC else ["hit", "hit2", "hit3"][randi() % 3], 0.05, 1.7, true)
	if el >= 0 and (mark_chance >= 1.0 or rng.randf() < mark_chance) and int(z.def.get("el", -1)) != el:
		_mark(z, el, amount)
	if not silent:
		Sfx.play("flesh_hit", -14.0, 1.0, 0.06)
	if G.s.blood and not silent:
		# every hit throws blood along the shot; a hit that takes a large part of the body throws more
		var heavy := clampf(dealt / maxf(1.0, z.max_hp) * 2.0, 0.0, 1.0)
		fx.blood(v3(z.pos) + Vector3(0, 1.1 + z.alt, 0), d3(dir), 3 + int(heavy * 6.0), _blood_col(z), 0.9 + heavy * 0.7)
	if z.hp <= 0.0:
		_kill(z, dir, el)


func _blood_col(z: Zed) -> Color:
	return Color(0.5, 0.75, 0.1, 0.95) if int(z.def.get("el", -1)) == D.ACID else Color(0.55, 0.05, 0.06, 0.95)


func _mark(z: Zed, el: int, src: float) -> void:
	if z.state == 3 or z.react_cd > 0.0:
		return
	if z.mark >= 0 and z.mark != el:
		react(z, D.react_key(z.mark, el), src)
		return
	z.mark = el
	z.mark_t = mark_time
	match el:
		D.FIRE:
			z.burn = 2.5
			z.burn_dps = maxf(z.burn_dps, src * 0.35)
		D.ELEC:
			z.slow = maxf(z.slow, 0.5)
		D.ICE:
			z.slow = maxf(z.slow, 1.8)
			z.chill += 1
			if z.chill >= (14 if z.boss else 5):
				z.chill = 0
				z.freeze = 0.6 if z.boss else 1.6
				fx.puff(Fx.K.GLOW, v3(z.pos) + Vector3(0, 1, 0), Vector3.ZERO, 1.0, 2.0, 0.2, D.EL_COL[D.ICE])


func react(z: Zed, key: int, src: float) -> void:
	if z.shield:
		z.shield = false
		fx.text.emit(v3(z.pos) + Vector3(0, 2.8, 0), T.t("VỠ KHIÊN!", "SHIELD BROKEN!"), Kit.AMBER, 40)
	z.mark = -1
	z.mark_t = 0.0
	z.react_cd = 0.5
	z.chill = 0
	stats.reacts += 1
	G.s.stats.reacts += 1
	if c_leech:
		heal(max_hp * 0.015)
	if ult == ult_need - 1:
		Sfx.play("power_ready", -4.0)
	ult = mini(ult_need, ult + 1)
	var bonus := (1.875 if t_window else 1.5) if swap_bonus > 0.0 else 1.0
	# what set it off counts for no more than a strong shot of the guns carried:
	# the pool a reaction leaves must not feed the next reaction with its own damage
	var cap: float = gun().def.dmg * gun().power
	for q in guns:
		cap = maxf(cap, q.def.dmg * q.power)
	src = minf(src, cap * 1.5)
	var base := (26.0 + src * 1.1) * hpower * bonus * gun().power * react_mult * (1.35 if gun().mut == 7 else 1.0) * (1.5 if ult_t > 0.0 and ub == 1 and hdef.id == "chemist" else 1.0)
	var p := z.pos
	var p3 := v3(p)
	var info: Dictionary = D.REACT[key]
	var r := 3.0
	match key:
		1:   # overload: a wide blast
			r = 3.2
			_area(p, r, base * 1.5, 6.0, 0.0)
		2:   # steam: scalds and stuns
			r = 3.4
			_area(p, r, base * 0.8, 1.0, 1.7)
		3:   # chemical: blast and a burning pool
			r = 2.8
			_area(p, r, base * 1.15, 3.0, 0.0)
			pools.append({"p": p, "r": r * 0.8, "t": 4.0, "dps": base * 0.45, "el": D.FIRE, "tick": 0.0})
			fx.zone(p3, r * 0.8, Color(0.8, 1.0, 0.2, 0.9), 4.0)
			arena.stain(p.x, p.y, r * 0.7, 2, 0.8)
		6:   # shatter: one body breaks, its shards hit the next ones
			r = 2.4
			hurt(z, base * (4.0 if z.freeze > 0.0 else 2.4), -1, Vector2.ZERO, true)
			var n := 0
			for o in zeds:
				if o.state != 3 and not o.ally and o != z and o.pos.distance_to(p) < 4.5 and n < 5:
					n += 1
					fx.bolt(p3 + Vector3(0, 1, 0), v3(o.pos) + Vector3(0, 1, 0), D.EL_COL[D.ICE], 0.07, 0.14, 0.1)
					hurt(o, base * 0.7, -1, (o.pos - p).normalized(), true)
		7:   # live acid: the current runs through every acid-soaked body
			r = 2.6
			var n := 0
			var from := p3 + Vector3(0, 1, 0)
			for o in zeds:
				if o.state != 3 and not o.ally and o.pos.distance_to(p) < 7.0 and n < 7 and (o == z or o.mark == D.ACID or o.pos.distance_to(p) < 3.0):
					n += 1
					var to := v3(o.pos) + Vector3(0, 1, 0)
					fx.bolt(from, to, Color(0.75, 1.0, 0.3), 0.12, 0.2, 0.4)
					hurt(o, base * 1.0, -1, Vector2.ZERO, true)
					o.stun = maxf(o.stun, 0.5)
					from = to
		11:  # brittle: armour cracks, everything hurts more
			r = 2.6
			for o in zeds:
				if o.state != 3 and not o.ally and o.pos.distance_to(p) < r:
					o.brittle = 6.0
					hurt(o, base * 0.6, -1, Vector2.ZERO, true)
	fx.react(key, p3, r)
	# several at once are one event: one name on the screen that counts up, not a heap of words
	hud.chain(key)
	buzz(35, 0.6)
	arena.stain(p.x, p.y, r * 0.6, 1, 0.55)
	Sfx.play("react_" + info.id, -1.0, 1.0, 0.05)
	_slow = maxf(_slow, 0.05)
	if hdef.swap == "heal" and swap_bonus > 0.0:
		hp = minf(max_hp, hp + max_hp * 0.015)


func _area(p: Vector2, r: float, dmg: float, knock: float, stun: float) -> void:
	for o in zeds:
		if o.state != 3 and not o.ally:
			var d := o.pos.distance_to(p) - o.r
			if d < r:
				var dir := (o.pos - p).normalized()
				o.knock += dir * knock * (0.15 if o.boss else 1.0)
				if stun > 0.0:
					o.stun = maxf(o.stun, stun * (0.3 if o.boss else 1.0))
				hurt(o, dmg * (1.0 - 0.35 * clampf(d / r, 0.0, 1.0)), -1, dir, true)
	_hit_barrels(p, r, dmg, -1)


func _interrupt(z: Zed) -> void:
	z.state = 1
	z.move = ""
	z.charging = false
	z.stun = 2.0
	z.rig.play("hit", 0.1, 0.8, true)
	fx.text.emit(v3(z.pos) + Vector3(0, z.def.h * SC + 0.6 + z.alt, 0), T.t("NGẮT ĐÒN!", "INTERRUPTED!"), Kit.GOLD, 56)
	fx.shock(v3(z.pos), 2.0, el_col(z.weak))
	Sfx.play("interrupt", 0.0)


func _kill(z: Zed, dir: Vector2, el: int) -> void:
	if z.state == 3:
		return
	if z.def.has("undying") and not z.revived and not z.ally:
		z.revived = true
		z.hp = z.max_hp * 0.4
		z.state = 5
		z.move = "roar"
		z.move_t = 2.0
		z.charging = false
		z.stun = 0.0
		z.freeze = 0.0
		z.burn = 0.0
		z.rig.play("taunt", 0.1, 1.0, true)
		var up := v3(z.pos)
		fx.explosion(up, 3.0, Color(1.0, 0.15, 0.1), false)
		fx.ring(up, 5.0, Color(1.0, 0.15, 0.1), 0.7)
		fx.text.emit(up + Vector3(0, z.def.h * SC + 1.2, 0), T.t("NÓ ĐỨNG DẬY LẠI!", "IT GETS BACK UP!"), Kit.RED, 64)
		fx.shake = maxf(fx.shake, 0.7)
		Sfx.play("alpha_roar", 0.0)
		_pickup("medkit", z.pos + (hpos - z.pos).normalized() * (z.r + 2.5))
		return
	z.state = 3
	z.t = 0.0
	z.charging = false
	z.rig.inst("flash", Color(1, 1, 1, 0))
	z.rig.inst("status", Color(0, 0, 0, 0))
	z.rig.inst("frost", 0.0)
	z.rig.ap.speed_scale = 1.0
	if z.ally:
		z.rig.play("die_back", 0.1, 1.4, true)
		return
	stats.kills += 1
	step_kills += 1
	if gun().mut == 3:      # the maw feeds
		hp = minf(max_hp, hp + max_hp * 0.01)
	elif gun().mut == 4 and time - _sac_at > 0.1:      # the sac: what this gun kills goes off among the others
		_sac_at = time
		fx.puff(Fx.K.GLOW, v3(z.pos) + Vector3(0, 0.8, 0), Vector3.ZERO, 1.0, 2.6, 0.18, Color("ffb02e"))
		_blast(z.pos, 2.0, gun().def.dmg * gun().power * 2.5, gun().el, false)
	G.s.seen[z.kind] = int(G.s.seen.get(z.kind, 0)) + 1
	if z.perk == "burst":
		pools.append({"p": z.pos, "r": 2.4, "t": -0.9, "dps": z.dmg * 0.8, "el": D.ACID, "tick": 0.0, "foe": true, "life": 1.6})
		fx.telegraph(v3(z.pos), 2.4, Color(0.7, 1.0, 0.2), 0.9)
	if z.carrier:
		_pickup("mutation", z.pos)
	if z.courier:
		hunt_got += 1
		hunt_wait = 2.0
		_pickup("blueprint", z.pos)
		fx.text.emit(v3(z.pos) + Vector3(0, 3, 0), T.t("ĐÃ HẠ %d/3", "DOWN %d/3") % hunt_got, Kit.GOLD, 48)
	if z.def.has("ember") or z.perk == "blazing":
		pools.append({"p": z.pos, "r": 1.5, "t": -0.35, "dps": z.dmg * 0.6, "el": D.FIRE, "tick": 0.0, "foe": true, "life": 3.0})
		fx.telegraph(v3(z.pos), 1.5, Color(1.0, 0.45, 0.1), 0.35)
	if z.def.has("cloud"):
		pools.append({"p": z.pos, "r": 2.3, "t": -0.6, "dps": z.dmg * 0.6, "el": D.ACID, "tick": 0.0, "foe": true, "life": 4.0})
		fx.telegraph(v3(z.pos), 2.3, Color(0.7, 1.0, 0.2), 0.6)
		for k in 2:
			_spawn("walker", arena.resolve(z.pos + Vector2(rng.randf_range(-1.2, 1.2), rng.randf_range(-1.2, 1.2)), 0.5))
	if ult_t > 0.0 and ub == 1 and hdef.id == "striker":
		gun().ammo = _mag(gun())
	if gun().branch == 0:
		gun().ammo = mini(_mag(gun()), gun().ammo + 2)
	G.s.stats.kills += 1
	var p3 := v3(z.pos)
	# How it dies follows what killed it and how hard. z.end tells the body what to do afterwards:
	# 0 lies where it fell, 1 freezes and breaks, 2 melts away, 3 lies charred, 4 bursts.
	var force := z.knock.length()
	var over := -z.hp / maxf(1.0, z.max_hp)
	var behind := dir.length() > 0.1 and dir.dot(Vector2(sin(z.face), cos(z.face))) > 0.25
	var clip := "die_back"
	z.end = 0
	z.hold = 1.2 if fx.low else 3.0
	if z.def.has("tower"):
		# the Spire comes down into its own acid
		z.end = 2
		z.hold = 0.5
		clip = ""
		_hitstop(0.14)
		fx.acid_splash(p3, 6.0, 5.0)
		fx.ring(p3, 8.0, D.EL_COL[D.ACID], 0.7)
		fx.shake = maxf(fx.shake, 0.7)
	elif z.def.has("flyer"):
		z.end = 5
		falling = true      # the stage waits for the crash
		clip = ""
		z.fall = -3.5
		z.lane = (z.pos - hpos).normalized() * 2.5      # it comes down away from the hero
		_hitstop(0.12)
		fx.explosion(p3 + Vector3(0, z.alt + 1.0, 0), 2.6)
		Sfx.play("boom", -2.0)
	elif z.boss:
		clip = "die_slow" if z.rig.ap and z.rig.ap.has_animation("die_slow") else "die_back"
		_hitstop(0.12)
	elif z.freeze > 0.0 or (el == D.ICE and randf() < 0.5):
		z.end = 1
		z.hold = 0.18
		clip = ""
	elif G.s.blood and not z.def.get("big", false) and (force > 9.5 or (over > 1.5 and randf() < 0.35)):
		z.end = 4
		clip = ""
		_hitstop(0.045)
	elif el == D.ELEC:
		clip = "die_shock"
		fx.shock(p3 + Vector3(0, 0.9, 0), 1.1)
	elif el == D.ACID:
		z.end = 2
		z.hold = 0.55
		clip = "die_choke"
	elif el == D.FIRE or z.burn_dps > 0.0:
		z.end = 3
		clip = ["die_dying", "die_slow"][randi() % 2]
	elif force > 5.0:
		clip = ["die_fly", "die_blown", "die_knock"][randi() % 3]
	elif behind:
		clip = ["die_front", "die_behind"][randi() % 2]
	else:
		clip = ["die_back", "die_slow", "die_gut", "die_dying", "die_knock2", "die_back"][randi() % 6]
	if clip != "" and not (z.rig.ap and z.rig.ap.has_animation(clip)):
		clip = "die_front" if behind else "die_back"      # a library from before the new clips
	if not behind and dir.length() > 0.1 and z.end != 1:
		z.face = atan2(-dir.x, -dir.y)
	match z.end:
		1:
			z.rig.ap.speed_scale = 0.0       # caught as it stood
			z.rig.inst("frost", 1.0)
		3:
			z.rig.inst("status", Color(0.04, 0.03, 0.03, 0.82))
		4:
			z.rig.visible = false
			if G.s.blood:
				fx.death(p3, _blood_col(z), 2.3, d3(dir).normalized() if dir.length() > 0.1 else Vector3.ZERO)
			fx.shake = maxf(fx.shake, 0.3)
	if clip != "":
		z.rig.play(clip, 0.08, randf_range(1.25, 1.7), true)
	if G.s.blood:
		var gore := clampf(0.9 + z.knock.length() / 9.0 + (0.5 if z.def.get("big", false) else 0.0) + (0.9 if z.boss else 0.0), 0.9, 2.4)
		fx.death(p3, _blood_col(z), gore, d3(dir).normalized() if dir.length() > 0.1 else Vector3.ZERO)
		if z.end != 5:
			arena.stain(z.pos.x, z.pos.y, z.r * 1.8, 1, 0.5)
	Sfx.play("zed_die", -8.0, 1.0, 0.07)
	if G.s.blood:
		Sfx.play("gore_burst" if z.knock.length() > 6.0 or z.boss else "gore_splat", -8.0, 1.0, 0.09)
	if z.def.has("burst"):
		# a bloater bursts: acid on everything around, the hero included
		var r := 2.6
		fx.acid_splash(p3, r * 0.8, 1.6)
		Sfx.play("boom", -4.0)
		for o in zeds:
			if o.state != 3 and o != z and o.pos.distance_to(z.pos) < r:
				_mark(o, D.ACID, 12.0)
				hurt(o, 20.0 * hpower, -1, (o.pos - z.pos).normalized(), true)
		if hpos.distance_to(z.pos) < r * 0.8:
			hurt_hero(z.dmg * 1.2, z.pos)
	if z.drops:
		var n := 1 + (6 if z.elite else 0) + (25 if z.boss else 0)
		for i in n:
			if rng.randf() < 0.55 / MORE or z.elite or z.boss:
				_pickup("scrap", z.pos + Vector2(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.8, 0.8)))
		if z.elite and not z.boss and rng.randf() < 0.6:
			_pickup("blueprint", z.pos)
		if rng.randf() < (0.14 if boss else 0.02) / MORE * c_med and _on_ground("medkit") < 2 and hp < max_hp:
			_pickup("medkit", z.pos)
		if rng.randf() < 0.006 / MORE and temp_gun == null and _on_ground("gun") < 1 and stage.mission != "alpha":
			_pickup("gun", z.pos)
	if z.boss:
		stats.core += 1 if z.def.get("alpha", false) else 0
		stats.blueprint += 2
		if z.end != 5:
			fx.explosion(p3, 4.0, Color(0.8, 1.0, 0.3))
		_slow = 0.9
		buzz(260, 1.0)
		boss = null
		twin_wait = 0.0
		if z.def.has("twin"):
			for o in zeds:
				if o != z and o.state != 3 and o.kind == z.def.twin:
					# one twin down: the other must follow quickly or this one gets back up
					boss = o
					twin_wait = 7.0
					twin_down = {"kind": z.kind, "p": z.pos}
					_slow = 0.0
					fx.text.emit(p3 + Vector3(0, 4.2, 0), T.t("HẠ CON KIA TRONG 7 GIÂY!", "DROP THE OTHER ONE IN 7 SECONDS!"), Kit.AMBER, 56)


# ------------------------------------------------------------------ infected
## The element that breaks its moves: one the player owns, never its own.
func _set_weak(z: Zed) -> void:
	var own := int(z.def.get("el", D.REGIONS[stage.region].el))
	var pick: Array = []
	for e in 4:
		if e != own and e != z.weak and (e in G.s.elements):
			pick.append(e)
	if pick.is_empty():
		for e in 4:
			if e != own and (e in G.s.elements):
				pick.append(e)
	z.weak = pick[rng.randi() % pick.size()] if not pick.is_empty() else -1
	z.rig.inst("edge", Color(el_col(z.weak), 0.9))


## Patient Zero takes the next element: its big move and its weak point change with it.
func _shift(z: Zed) -> void:
	var el := (int(z.def.el) + 1) % 4
	z.def.el = el
	z.def.sig = D.SIG_OF[el]
	_set_weak(z)
	z.stun = maxf(z.stun, 1.6)    # the change costs it a moment: a window to hit the new weak point
	var p3 := v3(z.pos)
	fx.shock(p3, 3.2, D.EL_COL[el])
	fx.ring(p3, 4.5, D.EL_COL[el], 0.6)
	fx.zone(p3, z.r + 0.8, Color(D.EL_COL[el], 0.8), 1.6)
	fx.text.emit(p3 + Vector3(0, z.def.h * SC + 1.2, 0), T.t("ĐỘT BIẾN · HỆ %s", "MUTATION · %s") % el_name(el).to_upper(), D.EL_COL[el], 64)
	fx.shake = maxf(fx.shake, 0.5)
	Sfx.play("alpha_roar", -2.0)


func el_name(e: int) -> String:
	return [T.t("Lửa", "Fire"), T.t("Điện", "Shock"), T.t("Băng", "Ice"), T.t("Axit", "Acid")][e]


func _spawn(kind: String, at: Vector2, elite := false, ally := false, rise := true) -> Zed:
	var def: Dictionary = D.ZEDS[kind]
	if arena.open and not ally:
		at = arena.spot(at)
	var z := Zed.new()
	z.kind = kind
	if def.has("shift") or def.has("undying"):
		def = def.duplicate()    # this one changes as the fight goes on
		if def.has("shift"):
			def.el = int(opt.get("el0", absi(hash(G.week())) / 7 % 4))
			def.sig = D.SIG_OF[def.el]
	z.def = def
	var big: bool = def.get("big", false)
	z.rig = Rig.make(def.model, "big" if big else "zed")
	if z.rig.ap == null:
		# a body without bones: an empty player keeps the shared code simple
		z.rig.ap = AnimationPlayer.new()
		z.rig.add_child(z.rig.ap)
	var s := SC * float(def.get("size", 1.6 if def.get("alpha", false) else 1.0)) * (1.22 if elite and not def.has("size") else 1.0) * rng.randf_range(0.95, 1.06)
	z.lay = rng.randf_range(1.5, 4.0)
	z.rig.scale = Vector3.ONE * s
	add_child(z.rig)
	z.pos = at
	z.anchor = at
	z.size0 = s
	z.boss = big
	z.elite = elite or big
	var pw: float = stage.power
	z.max_hp = def.hp * (0.75 * (1.0 + 0.36 * stage.region) if def.get("alpha", false) else 1.7) * pow(pw, 1.25) * (5.0 if elite else 1.0) * (1.0 if ally else r_hp * e_hp * (BOSS_HP if big else MORE_HP))
	z.hp = z.max_hp
	z.spd = def.spd * rng.randf_range(0.9, 1.12) * (1.0 if ally else r_spd)
	z.dmg = def.dmg * (1.15 + (stage.n - 1) * 0.048) * r_dmg * e_dmg
	z.r = def.r * s / SC
	z.shield = def.get("shield", false) and not ally
	z.ally = ally
	z.drops = not ally
	z.face = rng.randf() * TAU
	if z.elite:
		_set_weak(z)
		if elite and not big and not ally and (stage.n >= 4 or opt.has("mode")):
			var tr: Dictionary = D.TRAITS[rng.randi() % D.TRAITS.size()]
			z.perk = tr.id
			if z.perk == "warded":
				z.ward = z.max_hp * 0.35
			fx.text.emit(v3(at) + Vector3(0, 3.2, 0), T.d(tr).to_upper(), Kit.AMBER, 38)
	if ally:
		z.life = 12.0 * (t_skill if hdef.swap == "raise" else 1.0)      # the practised move keeps the raised on their feet longer
		z.max_hp *= 0.6
		z.hp = z.max_hp
		z.rig.inst("ghost", 1.0)
	if rise and not big:
		z.state = 0
		z.rig.play("arise", 0.0, 1.8, true)
	else:
		z.state = 1
	z.rig.position = v3(at)
	if not big:
		z.rig.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	zeds.append(z)
	if def.has("flyer"):
		z.sacs = 4
		z.alt = 9.0
		z.move_t = 3.0
	if big:
		boss = z
		z.rig.play("taunt", 0.1, 1.0, true)
		z.state = 5
		z.move = "roar"
		z.move_t = 1.6
		Sfx.play("alpha_roar", 0.0)
	return z


func _zeds(dt: float) -> void:
	groan_t -= dt
	if groan_t <= 0.0 and not zeds.is_empty():
		groan_t = randf_range(1.6, 3.8)
		Sfx.play("zed_idle", -16.0 + minf(6.0, zeds.size() * 0.3))
	_dead_n = 0
	for q in zeds:
		if q.state == 3:
			_dead_n += 1
	var i := 0
	while i < zeds.size():
		var z := zeds[i]
		z.t += dt
		# bodies near the hero move at every picture, the rest at every second, those beyond the edge at every fourth
		if z.rig.ap and z.rig.ap.callback_mode_process == AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL:
			z.late += _raw
			var off := z.pos.distance_squared_to(hpos)
			if off < 30.0 or (i + Engine.get_process_frames()) % (2 if off < 190.0 else 4) == 0:
				z.rig.ap.advance(z.late)
				z.late = 0.0
		if z.state == 3:
			z.knock = z.knock.move_toward(Vector2.ZERO, dt * 20.0)
			z.pos += z.knock * dt
			z.rig.position = v3(z.pos)
			if z.end == 5:
				if _flyer_falls(z, dt):
					z.rig.queue_free()
					zeds[i] = zeds[-1]
					zeds.pop_back()
				else:
					i += 1
				continue
			var f0: float = z.hold + 1.1           # when the body starts to go
			var f1 := 0.7                          # how long that takes
			match z.end:
				1:
					f0 = 9.0
					if z.t > z.hold and z.rig.visible:
						# the frozen body breaks into pieces of ice
						z.rig.visible = false
						var c3 := v3(z.pos) + Vector3(0, 0.9, 0)
						fx.ice_burst(c3, 1.3)
						for k in (5 if fx.low else 11):
							var a := randf() * TAU
							fx.puff(Fx.K.SHARD, c3 + Vector3(0, randf_range(-0.5, 0.6), 0), Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 6.0) + Vector3(0, randf_range(1.5, 5.0), 0),
									randf_range(0.22, 0.45), 0.18, randf_range(0.6, 1.0), Color(0.75, 0.95, 1.0, 0.95), 0.6, false, 13.0, 0.0, NAN, randf_range(-9.0, 9.0))
						Sfx.play("react_shatter", -7.0, 1.0, 0.08)
					if z.t > z.hold + 0.3:
						f0 = 0.0
						f1 = 0.01
				2:
					f1 = 1.3
					z.rig.position.y -= clampf(z.t - z.hold, 0.0, 1.3) * (4.2 if z.def.has("tower") else 0.5)      # it sinks into its own pool
					if z.def.has("tower") and z.t < 1.8 and randf() < dt * 10.0:
						fx.acid_splash(v3(z.pos) + Vector3(randf_range(-1.6, 1.6), randf_range(0.5, 4.5), randf_range(-1.6, 1.6)), randf_range(1.2, 2.2))
					z.rig.inst("status", Color(0.45, 0.8, 0.1, clampf(z.t * 1.6, 0.0, 0.7)))
					if randf() < dt * 9.0:
						fx.puff(Fx.K.SMOKE, v3(z.pos) + Vector3(randf_range(-0.4, 0.4), 0.3, randf_range(-0.4, 0.4)), Vector3(0, 0.9, 0), 0.25, 0.7, 0.5, Color(0.6, 0.85, 0.2, 0.4), 0.0)
				3:
					if z.t < 3.0 and randf() < dt * 7.0:
						fx.flame(v3(z.pos) + Vector3(randf_range(-0.4, 0.4), randf_range(0.1, 0.5), randf_range(-0.4, 0.4)), Vector3(0, 1.2, 0), 0.32)
				4:
					f0 = 0.0
					f1 = 0.01
			if _dead_n > (8 if fx.low else 14) and z.end in [0, 3]:
				f0 = minf(f0, 1.1)                   # too many lie around: the older ones go sooner
			if z.t > f0 and z.rig.visible:
				z.rig.inst("fade", clampf((z.t - f0) / f1, 0.0, 1.0))
			if z.t > f0 + f1 + 0.1:
				z.rig.queue_free()
				zeds[i] = zeds[-1]
				zeds.pop_back()
				continue
			i += 1
			continue
		i += 1
		_zed_status(z, dt)
		if z.state == 3:
			continue
		if z.def.has("tower"):
			_tower(z, dt)
			continue
		if z.def.has("flyer"):
			_flyer(z, dt)
			continue
		var frozen := z.freeze > 0.0
		z.rig.ap.speed_scale = 0.0 if frozen else (0.55 if z.slow > 0.0 else 1.0) * (z.rig.ap.speed_scale if z.rig.ap.speed_scale > 1.2 else 1.0)
		if frozen or z.stun > 0.0:
			z.pos += z.knock * dt
			z.knock = z.knock.move_toward(Vector2.ZERO, dt * 18.0)
			z.pos = arena.resolve(z.pos, z.r, false)
			z.rig.position = v3(z.pos)
			continue
		if z.def.has("steady"):
			z.knock = Vector2.ZERO
		var goal := hpos
		if decoy_t > 0.0 and not z.boss:
			goal = decoy
		elif taunt_p != Vector2.INF and not z.boss and not z.ally and z.pos.distance_to(taunt_p) < (9.0 if taunt_t > 0.0 else 5.5):
			goal = taunt_p      # the robot is in the way, and it is louder than the hero
		if z.courier:
			# it runs for the far end; get it before it is gone
			goal = Vector2(clampf(z.pos.x, -3.0, 3.0), z.pos.y + 12.0 * z.run_dir)
			if z.pos.y < arena.z_top + 3.0 or z.pos.y > arena.z_bot - 3.0 or absf(z.pos.y - hpos.y) > 36.0:
				hunt_lost += 1
				hunt_wait = 2.0
				if auto:
					print("HUNT lost carrier at %s hero %s t=%.1f age=%.1f" % [z.pos.snapped(Vector2(0.1, 0.1)), hpos.snapped(Vector2(0.1, 0.1)), time, z.t])
				fx.text.emit(v3(hpos) + Vector3(0, 3, 0), T.t("NÓ THOÁT RỒI! %d/3", "IT GOT AWAY! %d/3") % hunt_lost, Kit.RED, 48)
				z.rig.queue_free()
				zeds.erase(z)
				i -= 1
				continue
		if z.ally:
			z.life -= dt
			if z.life <= 0.0:
				_kill(z, Vector2.ZERO, -1)
				continue
			var e := _nearest_enemy(z.pos, 9.0)
			goal = e.pos if e else hpos + Vector2(1.5, 1.0)
			_zed_ally(z, e, dt)
		var to := goal - z.pos
		var dist := to.length()
		if not z.ally and z.state != 0:
			_zed_own(z, dt)
		match z.state:
			0:
				if z.t > z.rig.length("arise") / 1.8 - 0.1:
					z.state = 1
			1:
				if z.boss and _boss_think(z, dt, dist):
					pass
				elif not z.ally and z.def.has("spit") and dist < 9.5 and dist > 2.2 and z.atk_cd <= 0.0:
					# a gob of acid (or of frost) lands where the hero stands now
					var sel: int = int(z.def.get("spit_el", D.ACID))
					z.atk_cd = 4.6
					z.state = 7
					z.t = 0.0
					z.rig.play("throw", 0.1, 1.5, true)
					Sfx.play("spit", -8.0, 1.0, 0.2)
					pools.append({"p": hpos, "r": 1.3, "t": -1.1, "dps": z.dmg * 0.7, "el": sel, "tick": 0.0, "foe": true, "life": 1.8 if sel == D.ACID else 3.0})
					fx.telegraph(v3(hpos), 1.3, D.EL_COL[sel], 1.1)
				elif not z.ally and z.def.has("zap") and dist < 8.5 and z.atk_cd <= 0.0:
					# a bolt that also jams the swap for a moment
					z.atk_cd = 4.8
					z.state = 7
					z.t = 0.0
					z.rig.play("throw", 0.1, 1.5, true)
					Sfx.play("spit", -8.0, 1.0, 0.2)
					pools.append({"p": hpos, "r": 1.4, "t": -0.85, "dps": z.dmg * 0.9, "el": D.ELEC, "tick": 0.0, "foe": true, "life": 0.25, "jam": true})
					fx.telegraph(v3(hpos), 1.4, D.EL_COL[D.ELEC], 0.85)
				elif not z.ally and z.def.has("leap") and dist < 8.0 and dist > 3.0 and z.atk_cd <= 0.0:
					z.atk_cd = 4.2
					z.state = 8
					z.t = 0.0
					z.move_p = hpos
					z.hit_once = false
					z.rig.play("stomp", 0.1, 1.6, true)
					fx.telegraph(v3(hpos), 1.3, Color(1.0, 0.25, 0.15), 0.7)
				elif not z.ally and z.def.has("ram") and dist < 9.0 and dist > 3.5 and z.atk_cd <= 0.0:
					z.atk_cd = 6.0
					z.state = 9
					z.t = 0.0
					z.move_p = to / maxf(dist, 0.001)
					z.hit_once = false
					z.rig.play("stomp", 0.1, 1.3, true)
					for k in 4:
						fx.telegraph(v3(z.pos + z.move_p * (1.4 + k * 1.8)), 1.1, Color(1.0, 0.25, 0.15), 0.8)
				elif not z.ally and z.def.has("scream") and dist < 12.0 and z.atk_cd <= 0.0:
					# a scream drives the pack around it faster
					z.atk_cd = 9.0
					z.state = 7
					z.t = 0.0
					z.rig.play("scream", 0.1, 1.2, true)
					fx.ring(v3(z.pos), 7.0, Color(1.0, 0.3, 0.25), 0.5)
					Sfx.play("scream", -6.0)
					for o in zeds:
						if o.state != 3 and not o.ally and o.pos.distance_to(z.pos) < 7.0:
							o.haste = 3.0
				elif not z.ally and z.def.has("torch") and dist < 5.0 and z.atk_cd <= 0.0:
					# a cone of flame straight ahead
					z.atk_cd = 4.5
					z.state = 7
					z.t = 0.0
					z.rig.play("throw", 0.1, 1.3, true)
					var td := to / maxf(dist, 0.001)
					for k in 3:
						var tp := z.pos + td * (1.4 + k * 1.5)
						pools.append({"p": tp, "r": 0.9 + k * 0.3, "t": -0.75, "dps": z.dmg * 0.8, "el": D.FIRE, "tick": 0.0, "foe": true, "life": 0.9})
						fx.telegraph(v3(tp), 0.9 + k * 0.3, D.EL_COL[D.FIRE], 0.75)
				elif not z.ally and z.def.has("shoot") and dist < 16.0 and dist > 5.0 and z.atk_cd <= 0.0 and not arena.blocked(z.pos, hpos):
					# a red line first, then the shot along it
					z.atk_cd = 5.5
					z.state = 10
					z.t = 0.0
					z.move_p = to / maxf(dist, 0.001)
					z.hit_once = false
					z.rig.play("throw", 0.1, 0.8, true)
					for k in 9:
						fx.telegraph(v3(z.pos + z.move_p * (1.5 + k * 1.9)), 0.42, Color(1.0, 0.15, 0.1), 1.1)
				elif not z.ally and dist < z.r + 0.95 and z.atk_cd <= 0.0:
					z.state = 2
					Sfx.play("zed_attack", -10.0, 1.0, 0.3)
					z.t = 0.0
					z.rig.play("attack", 0.1, 1.5, true)
				else:
					var dir := to / maxf(dist, 0.001)
					if arena.open and goal == hpos:
						if (i + Engine.get_process_frames()) % 3 == 0 or z.way == Vector2.ZERO:
							z.way = arena.steer(z.pos, dir, dist)
						dir = z.way
					# keep apart from the others
					# (each body looks round every third frame: with sixty of them that is the dearest sum here)
					var push := z.push
					if (i + Engine.get_process_frames()) % 3 == 0:
						push = Vector2.ZERO
						for o in zeds:
							if o == z or o.state == 3:
								continue
							var d := z.pos - o.pos
							var m := z.r + o.r
							if absf(d.x) < m and absf(d.y) < m:
								var l := d.length()
								if l < m and l > 0.001:
									push += d / l * (m - l) * 6.0 * (0.2 if z.boss and not o.boss else 1.0)
						z.push = push
					var v := dir * z.spd * (0.5 if z.slow > 0.0 else 1.0) * (1.25 if z.haste > 0.0 and z.kind != "runner" else 1.0)
					if G.s.blood and z.hp < z.max_hp * 0.6 and not z.ally:
						# the wounded leave a trail
						z.drip -= z.spd * dt
						if z.drip <= 0.0:
							z.drip = rng.randf_range(0.7, 1.5)
							fx.stain(v3(z.pos), rng.randf_range(0.2, 0.42), _blood_col(z))
					if z.ally and dist < 1.4:
						v = Vector2.ZERO
					if not z.ally and (z.def.has("spit") or z.def.has("scream")) and dist < 5.5:
						v = Vector2.ZERO     # these two hang back
					if not z.ally and (z.def.has("shoot") or z.def.has("mend")) and dist < 8.0:
						v = Vector2.ZERO     # so do the marksman and the mender
					z.pos += (v + push + z.knock) * dt
					z.face = lerp_angle(z.face, atan2(dir.x, dir.y), 1.0 - exp(-8.0 * dt))
					var clip: String = z.def.walk if v != Vector2.ZERO else "idle"
					z.rig.play(clip, 0.2, clampf(z.spd / maxf(0.5, float(z.def.spd)), 0.7, 1.4) * (1.4 if clip == "run" else 1.15))
			7:
				z.face = lerp_angle(z.face, atan2(to.x, to.y), 1.0 - exp(-10.0 * dt))
				if z.t > 0.8:
					z.state = 1
			10:
				# the marksman holds its aim, then fires along the line it showed
				z.face = lerp_angle(z.face, atan2(z.move_p.x, z.move_p.y), 1.0 - exp(-12.0 * dt))
				if z.t > 1.1 and not z.hit_once:
					z.hit_once = true
					var sh := Shot.new()
					sh.kind = "bullet"
					sh.pos = v3(z.pos + z.move_p * 0.8) + Vector3(0, 1.3, 0)
					sh.prev = sh.pos
					sh.vel = d3(z.move_p) * 36.0
					sh.dmg = z.dmg * 1.3
					sh.el = -1
					sh.form = -1
					sh.life = 0.55
					sh.col = Color(1.0, 0.3, 0.2)
					sh.enemy = true
					sh.w = 0.13
					shots.append(sh)
					fx.muzzle(sh.pos, d3(z.move_p), Color(1.0, 0.4, 0.3), 1.2)
					Sfx.play("shot_sniper", -7.0, 1.2)
				if z.t > 1.6:
					z.state = 1
			8:
				# a leap: a crouch, then through the air onto the marked spot
				var lp: Vector2 = z.move_p - z.pos
				z.face = lerp_angle(z.face, atan2(lp.x, lp.y), 1.0 - exp(-12.0 * dt))
				if z.t > 0.7:
					z.pos = z.pos.move_toward(z.move_p, 22.0 * dt)
					z.rig.play("charge", 0.05, 1.8)
					Sfx.play("brute_roar", -6.0, 1.0, 1.5)
					if z.pos.distance_to(z.move_p) < 0.2 or z.t > 1.2:
						if not z.hit_once and hpos.distance_to(z.pos) < 1.4:
							hurt_hero(z.dmg * 1.1, z.pos)
						z.hit_once = true
						z.state = 1
			9:
				# a ram: a stamp, then a straight rush
				z.face = lerp_angle(z.face, atan2(z.move_p.x, z.move_p.y), 1.0 - exp(-12.0 * dt))
				if z.t > 0.8:
					z.pos += z.move_p * 10.5 * dt
					z.rig.play("charge", 0.05, 1.6)
					if not z.hit_once and hpos.distance_to(z.pos) < z.r + 0.8:
						z.hit_once = true
						hurt_hero(z.dmg * 1.2, z.pos)
					if z.t > 1.5:
						z.state = 1
			2:
				z.face = lerp_angle(z.face, atan2(to.x, to.y), 1.0 - exp(-10.0 * dt))
				if z.t > 0.42:
					z.state = 1
					z.atk_cd = 0.9
					if dist < z.r + 1.35 and not z.ally:
						if (decoy_t > 0.0 and goal == decoy) or (taunt_p != Vector2.INF and goal == taunt_p):
							pass
						else:
							hurt_hero(z.dmg * (0.6 if z.def.get("big", false) else 1.0), z.pos)
							if z.perk == "frozen":
								chill_t = 1.6
			5:
				_boss_move(z, dt)
		if z.perk != "" and z.state != 3:
			_trait_tick(z, dt)
		if not gates.is_empty() and z.state != 3 and not z.boss:
			z.pos = _gate_push(z.pos, 0.45)
		if z.state == 1 and not z.boss and not z.ally:
			z.was_t += dt
			if z.pos.distance_squared_to(z.was_at) > 0.6:
				z.was_at = z.pos
				z.was_t = 0.0
			elif z.was_t > 2.5 and dist > 11.0:
				# shut in behind a house far from everyone: it comes up the road instead
				z.was_t = 0.0
				z.way = Vector2.ZERO
				z.pos = arena.spot(Vector2(rng.randf_range(-4.0, 4.0), clampf(hpos.y - 14.0, arena.z_top, arena.z_bot)))
		z.atk_cd = maxf(0.0, z.atk_cd - dt)
		z.haste = maxf(0.0, z.haste - dt)
		z.knock = z.knock.move_toward(Vector2.ZERO, dt * 18.0)
		if z.boss or z.state == 9 or z.knock != Vector2.ZERO or (i + Engine.get_process_frames()) % 2 == 0:
			z.pos = arena.resolve(z.pos, minf(z.r, 0.9), false)
		z.rig.position = v3(z.pos)
		z.rig.rotation.y = z.face


## What some of the later infected do on their own while they walk: leak, glow, heal, lay.
func _zed_own(z: Zed, dt: float) -> void:
	var d: Dictionary = z.def
	if not (d.has("fuel") or d.has("aura") or d.has("mend") or d.has("brood")):
		return
	z.lay -= dt
	if z.lay > 0.0:
		return
	if d.has("fuel"):
		z.lay = 0.5
		if fuel.size() < 70:
			fuel.append({"p": z.pos, "t": 16.0})
			arena.stain(z.pos.x, z.pos.y, 0.75, 1, 0.45)
	elif d.has("aura"):
		z.lay = 1.0
		fx.ring(v3(z.pos), 5.0, Color(0.3, 1.0, 0.75), 0.5)
		for o in zeds:
			if o != z and o.state != 3 and not o.ally and o.pos.distance_to(z.pos) < 5.0:
				o.haste = maxf(o.haste, 1.3)
	elif d.has("mend"):
		z.lay = 0.5
		var worst: Zed = null
		var wk := 0.95
		for o in zeds:
			if o != z and o.state != 3 and not o.ally and o.pos.distance_to(z.pos) < 7.0 and o.hp / o.max_hp < wk:
				wk = o.hp / o.max_hp
				worst = o
		if worst:
			worst.hp = minf(worst.max_hp, worst.hp + worst.max_hp * (0.006 if worst.boss else 0.05))
			fx.bolt(v3(z.pos) + Vector3(0, 1.3, 0), v3(worst.pos) + Vector3(0, 1.1, 0), Color(1.0, 0.3, 0.8), 0.07, 0.4, 0.25)
			fx.puff(Fx.K.GLOW, v3(worst.pos) + Vector3(0, 1.2, 0), Vector3.ZERO, 0.8, 1.4, 0.3, Color(1.0, 0.4, 0.85))
	elif d.has("brood"):
		z.lay = 7.5
		z.rig.play("scream", 0.1, 1.2, true)
		_lay_pod(arena.resolve(z.pos + Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)), 0.5), 4.5, 3)


## A pod on the road: break it, or it hatches.
func _lay_pod(at: Vector2, wait: float, n: int) -> void:
	var node: Node3D = arena.prop("env_hive_pod", v3(at), rng.randf() * 360.0, 0.42) if Arena.has_prop("env_hive_pod") else null
	barrels.append({"p": at, "r": 1.1, "hp": 26.0 * pow(stage.power, 1.25), "el": -2, "node": node, "name": "pod", "prey": true, "egg": wait, "n": n})
	fx.telegraph(v3(at), 1.1, Color(1.0, 0.7, 0.2), wait)


## Pods hatch, nests keep breeding, a live wire hangs between two conductors, fuel dries out.
func _things(dt: float) -> void:
	for b: Dictionary in barrels:
		if b.hp <= 0.0 or not b.has("prey"):
			continue
		if b.has("egg"):
			b.egg -= dt
			if b.egg <= 0.0:
				b.hp = 0.0
				fx.acid_splash(v3(b.p), 1.2)
				if b.node:
					b.node.queue_free()
				for k in int(b.n):
					_spawn("hatchling" if Arena.has_model("zed_hatchling") else "runner", arena.resolve(b.p + Vector2(rng.randf_range(-0.8, 0.8), rng.randf_range(-0.8, 0.8)), 0.3))
		elif b.has("nest") and b.p.distance_to(hpos) < 17.0:
			b.breed -= dt
			if b.breed <= 0.0:
				b.breed = 6.5
				fx.ring(v3(b.p), 1.8, Color(1.0, 0.7, 0.2), 0.4)
				for k in 2:
					_spawn("hatchling" if Arena.has_model("zed_hatchling") else "runner", arena.resolve(b.p + Vector2(rng.randf_range(-1.6, 1.6), rng.randf_range(0.8, 2.0)), 0.3))
	# conductors pair up in the order they came
	var last: Zed = null
	tether_cd -= dt
	for z in zeds:
		if z.state == 3 or z.ally or not z.def.has("tether"):
			continue
		if last == null:
			last = z
			continue
		if last.pos.distance_to(z.pos) < 13.0:
			if rng.randf() < dt * 14.0:
				fx.bolt(v3(last.pos) + Vector3(0, 1.5, 0), v3(z.pos) + Vector3(0, 1.5, 0), D.EL_COL[D.ELEC], 0.09, 0.12, 0.4)
			if tether_cd <= 0.0 and _seg_dist(last.pos, z.pos, hpos) < 0.55:
				tether_cd = 0.8
				hurt_hero(z.dmg * 0.7, hpos + Vector2(0, -1))
				fx.shock(v3(hpos), 1.2)
		last = null
	var i := 0
	while i < fuel.size():
		fuel[i].t -= dt
		if fuel[i].t <= 0.0:
			fuel.remove_at(i)
		else:
			i += 1
	if twin_wait > 0.0:
		twin_wait -= dt
		if twin_wait <= 0.0 and boss and boss.state != 3 and not twin_down.is_empty():
			# too slow: the one that fell is back on its feet
			var keep := boss
			var tz := _spawn(twin_down.kind, twin_down.p, true, false, false)
			tz.elite = true
			tz.hp = tz.max_hp * 0.5
			boss = keep
			fx.text.emit(v3(tz.pos) + Vector3(0, 4.2, 0), T.t("SONG SINH ĐỨNG DẬY!", "THE TWIN IS BACK UP!"), Kit.RED, 60)
			twin_down = {}


## Fire reaches fuel: the whole trail goes up, under the pack and under the hero alike.
func _ignite(p: Vector2, r := 1.3) -> void:
	var todo: Array = [p]
	var n := 0
	while not todo.is_empty() and n < 80:
		var c: Vector2 = todo.pop_back()
		var i := 0
		while i < fuel.size():
			var f: Dictionary = fuel[i]
			if c.distance_to(f.p) < (r if n == 0 else 1.5):
				fuel.remove_at(i)
				todo.append(f.p)
				pools.append({"p": f.p, "r": 1.15, "t": 3.5, "dps": 24.0 * stage.power, "el": D.FIRE, "tick": 0.0})
				pools.append({"p": f.p, "r": 1.0, "t": 3.5, "dps": 10.0 * (1.15 + (stage.n - 1) * 0.045), "el": D.FIRE, "tick": 0.0, "foe": true})
				fx.zone(v3(f.p), 1.15, Color(1.0, 0.45, 0.1, 0.9), 3.5)
			else:
				i += 1
		n += 1


func _nests_all() -> int:
	var n := 0
	for b: Dictionary in barrels:
		if b.has("nest"):
			n += 1
	return n


func _nests_done() -> int:
	var n := 0
	for b: Dictionary in barrels:
		if b.has("nest") and b.hp <= 0.0:
			n += 1
	return n


func _trait_tick(z: Zed, dt: float) -> void:
	match z.perk:
		"regen":
			z.hp = minf(z.max_hp, z.hp + z.max_hp * 0.02 * dt)
		"caller":
			z.perk_t += dt
			if z.perk_t >= 6.0:
				z.perk_t = 0.0
				fx.ring(v3(z.pos), 2.0, Kit.AMBER, 0.4)
				for k in 2:
					_spawn("walker", arena.resolve(z.pos + Vector2(rng.randf_range(-1.6, 1.6), rng.randf_range(-1.6, 1.6)), 0.5))
		"charged":
			z.perk_t += dt
			if z.perk_t >= 5.0:
				z.perk_t = 0.0
				pools.append({"p": z.pos, "r": 2.6, "t": -0.8, "dps": z.dmg * 0.8, "el": D.ELEC, "tick": 0.0, "foe": true, "life": 0.3})
				fx.telegraph(v3(z.pos), 2.6, D.EL_COL[D.ELEC], 0.8)
		"venom":
			z.perk_t += dt
			if z.perk_t >= 2.4:
				z.perk_t = 0.0
				pools.append({"p": z.pos, "r": 1.1, "t": -0.3, "dps": z.dmg * 0.5, "el": D.ACID, "tick": 0.0, "foe": true, "life": 3.0})
		"berserk":
			if z.hp < z.max_hp * 0.5 and z.perk_t == 0.0:
				z.perk_t = 1.0
				z.spd *= 1.6
				fx.text.emit(v3(z.pos) + Vector3(0, 3.0, 0), T.t("CUỒNG BẠO!", "BERSERK!"), Kit.RED, 40)


## One of the pack carries a growth. Drop it and the gun in hand mutates until the stage ends.
func _carrier() -> void:
	var z := _spawn("runner", arena.resolve(Vector2(rng.randf_range(-3, 3), hpos.y - 15.0), 0.5))
	z.carrier = true
	z.max_hp *= 3.0
	z.hp = z.max_hp
	var k: float = z.rig.scale.x
	var n := Sprite3D.new()
	n.texture = Kit.tex("ico_core")
	n.modulate = Color("a8e62e")
	n.pixel_size = 0.005 / k
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.shaded = false
	n.no_depth_test = true
	n.position = Vector3(0, (float(z.def.get("h", 1.8)) + 0.7) / k * SC, 0)
	z.rig.add_child(n)
	fx.text.emit(v3(z.pos) + Vector3(0, 3.4, 0), T.t("KẺ MANG ĐỒ!", "A CARRIER!"), Color("a8e62e"), 44)


func _nearest_enemy(p: Vector2, reach: float) -> Zed:
	var best: Zed = null
	var bd := reach
	for o in zeds:
		if o.state != 3 and not o.ally and o.pos.distance_to(p) < bd:
			bd = o.pos.distance_to(p)
			best = o
	return best


func _zed_ally(z: Zed, e: Zed, _dt: float) -> void:
	if e and z.atk_cd <= 0.0 and e.pos.distance_to(z.pos) < z.r + e.r + 0.9:
		z.atk_cd = 0.8
		z.rig.play("attack", 0.1, 1.6, true)
		hurt(e, 16.0 * hpower * t_pal, -1, (e.pos - z.pos).normalized(), true)


func _zed_status(z: Zed, dt: float) -> void:
	z.react_cd = maxf(0.0, z.react_cd - dt)
	z.slow = maxf(0.0, z.slow - dt)
	z.stun = maxf(0.0, z.stun - dt)
	z.brittle = maxf(0.0, z.brittle - dt)
	if z.freeze > 0.0:
		z.freeze -= dt
	if z.mark >= 0:
		z.mark_t -= dt
		if z.mark_t <= 0.0:
			z.mark = -1
			z.chill = 0
	if z.burn > 0.0:
		z.burn -= dt
		z.hp -= z.burn_dps * dt
		z.num_acc += z.burn_dps * dt
		z.num_el = D.FIRE
		if rng.randf() < dt * 7.0:
			fx.flame(v3(z.pos) + Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(0.5, 1.6) + z.alt, rng.randf_range(-0.3, 0.3)), Vector3(0, 1.4, 0), 0.45)
		if z.hp <= 0.0:
			_kill(z, Vector2.ZERO, D.FIRE)
			return
	else:
		z.burn_dps = 0.0
	if z.mark == D.ELEC and rng.randf() < dt * 5.0:
		fx.puff(Fx.K.CRACKLE, v3(z.pos) + Vector3(0, 1.1 + z.alt, 0), Vector3.ZERO, 0.8, 1.2, 0.12, D.EL_COL[D.ELEC])
	if z.mark == D.ACID and rng.randf() < dt * 4.0:
		fx.puff(Fx.K.BLOB, v3(z.pos) + Vector3(rng.randf_range(-0.3, 0.3), 1.3, rng.randf_range(-0.3, 0.3)), Vector3(0, 0.5, 0), 0.16, 0.08, 0.5, Color(0.6, 0.95, 0.15, 0.9), 0.4, false, 5.0)
	# look
	z.flash = maxf(0.0, z.flash - dt)
	z.rig.inst("flash", Color(1, 1, 1, float(z.def.get("flash", 0.08 if z.boss else 0.5)) if z.flash > 0.0 else 0.0))
	z.rig.inst("frost", 1.0 if z.freeze > 0.0 else (0.45 if z.mark == D.ICE else 0.0))
	var sc := Color(0, 0, 0, 0)
	if z.mark >= 0 and z.mark != D.ICE:
		sc = Color(D.EL_COL[z.mark], 0.9)
	elif z.brittle > 0.0:
		sc = Color(0.6, 1.0, 0.8, 0.6)
	z.rig.inst("status", sc)
	# damage numbers, a few per body and second
	z.num_t -= dt
	if z.num_acc >= 4.0 and z.num_t <= 0.0:
		z.num_t = 0.14
		var tier := 2 if z.num_acc > z.max_hp * 0.3 else (1 if z.num_acc > z.max_hp * 0.1 else 0)
		if z.boss:
			tier = 2 if z.num_acc > z.max_hp * 0.02 else (1 if z.num_acc > z.max_hp * 0.006 else 0)
		fx.number.emit(v3(z.pos) + Vector3(randf_range(-0.3, 0.3), z.def.h * SC * 0.9 + z.alt, 0), z.num_acc, NUM_COL[z.num_el] if z.num_el >= 0 else Color(1.0, 0.96, 0.84), tier)
		z.num_acc = 0.0
		z.num_el = -1


# the big ones: a charge for the brute; slam, acid volley and a call for the colossus.
# Every move shows where it lands first and can be walked out of. A hit with the weak element stops it.
## The Hive Spire does not walk. It breeds, lobs acid at the hero and whips the ground at its foot; one of its five
## sacs bursts at every fifth of its health, which costs it a moment and changes its weak point.
func _tower(z: Zed, dt: float) -> void:
	z.knock = Vector2.ZERO
	z.pos = z.anchor
	var swell := 1.0 + 0.012 * sin(time * 2.2) + 0.03 * maxf(0.0, z.stun) * sin(time * 38.0)
	z.rig.position = v3(z.pos)
	z.rig.rotation.y = deg_to_rad(float(z.def.get("yaw", 0.0)))
	z.rig.scale = Vector3(z.size0 * swell, z.size0 / swell, z.size0 * swell)
	var to_h := hpos - z.pos
	var dist := to_h.length()
	if dist < z.r + 0.6 and dist > 0.01:
		hpos = z.pos + to_h / dist * (z.r + 0.6)      # nobody walks through it
	var p3 := v3(z.pos)
	var left := clampi(int(ceilf(5.0 * z.hp / z.max_hp)), 0, 5)
	if left < z.sacs:
		z.sacs = left
		z.stun = maxf(z.stun, 2.4)
		_set_weak(z)
		fx.acid_splash(p3 + Vector3(0, 2.6, 0), 2.6)
		fx.ring(p3, 6.0, D.EL_COL[D.ACID], 0.6)
		fx.shake = maxf(fx.shake, 0.45)
		fx.text.emit(p3 + Vector3(0, z.def.h * SC + 1.0, 0), T.t("TÚI AXIT VỠ · CÒN %d", "ACID SAC BURST · %d LEFT") % left, D.EL_COL[D.ACID], 56)
		Sfx.play("alpha_roar", -3.0, 1.25)
		for k in 6:
			var a := k * TAU / 6.0 + rng.randf() * 0.6
			var pp := z.pos + Vector2(cos(a), sin(a)) * rng.randf_range(4.2, 7.5)
			var wait := 0.9 + k * 0.08
			pools.append({"p": pp, "r": 1.5, "t": -wait, "dps": z.dmg * 0.8, "el": D.ACID, "tick": 0.0, "foe": true, "life": 4.0})
			fx.telegraph(v3(pp), 1.5, D.EL_COL[D.ACID], wait)
	if z.freeze > 0.0 or z.stun > 0.0:
		return
	var rage := 0.75 if z.sacs <= 2 else 1.0
	z.brood_t -= dt
	if z.brood_t <= 0.0:
		z.brood_t = 6.5 * rage
		if zeds.size() - _dead_n < (16 if fx.low else 26):
			var kid := "hatchling" if Arena.has_model(D.ZEDS.hatchling.model) else "runner"
			for k in (3 if z.sacs > 2 else 5):
				var a := rng.randf() * TAU
				_spawn(kid, z.pos + Vector2(cos(a), sin(a)) * (z.r + 1.2))
			fx.ring(p3, z.r + 1.5, Color(0.8, 0.3, 0.25), 0.4)
			Sfx.play("zed_idle", -6.0, 0.7)
	z.move_t -= dt
	if z.move_t > 0.0:
		return
	if dist < 6.5:
		# the tendons whip the ground all round it
		z.move_t = 3.4 * rage
		pools.append({"p": z.pos, "r": 6.5, "t": -1.15, "dps": z.dmg * 1.6, "el": D.ACID, "tick": 0.0, "foe": true, "life": 0.3})
		fx.telegraph(p3, 6.5, Color(1.0, 0.25, 0.15), 1.15)
		Sfx.play("alpha_roar", -8.0, 0.8)
	else:
		# three gobs: where the hero stands and where the hero is heading
		z.move_t = 2.8 * rage
		var lead: Vector2 = drag.normalized() * 2.6 if drag.length() > 0.2 else Vector2.ZERO
		for k in 3:
			var pp: Vector2 = hpos + lead * k + Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * (0.0 if k == 0 else 1.0)
			var wait := 1.2 + k * 0.18
			pools.append({"p": pp, "r": 1.7, "t": -wait, "dps": z.dmg * 0.8, "el": D.ACID, "tick": 0.0, "foe": true, "life": 2.5})
			fx.telegraph(v3(pp), 1.7, D.EL_COL[D.ACID], wait)
			fx.bolt(p3 + Vector3(0, z.def.h * SC * 0.8, 0), v3(pp) + Vector3(0, 0.3, 0), D.EL_COL[D.ACID], 0.09, 0.25, 0.0)
		Sfx.play("spit", -4.0, 0.7, 0.1)


## The infected helicopter. Up there it hangs in front of the hero, out of reach of blades, and takes turns: a line of
## fire, a drop of infected, a dive along a marked lane. After a dive it stays low for a moment. A burst sac (every
## quarter of its health), a stun or a freeze drops it on the road, where everything reaches it.
func _flyer(z: Zed, dt: float) -> void:
	var rig := z.rig as Heli
	z.knock = Vector2.ZERO
	var g3 := v3(z.pos)
	var left := clampi(int(ceilf(4.0 * z.hp / z.max_hp)), 0, 4)
	if left < z.sacs:
		for k in range(left, z.sacs):
			fx.explosion(rig.sac_at(k), 1.9)
			rig.burst(k)
		z.sacs = left
		z.stun = maxf(z.stun, 4.5)
		z.move = ""
		_set_weak(z)
		fx.shake = maxf(fx.shake, 0.5)
		fx.text.emit(g3 + Vector3(0, z.alt + 3.6, 0), T.t("TÚI NHIÊN LIỆU NỔ · CÒN %d", "FUEL SAC BURST · %d LEFT") % left, D.EL_COL[D.FIRE], 56)
		Sfx.play("boom", 0.0, 0.9)
		Sfx.play("alpha_roar", -3.0, 1.3)
	# a short jolt only rocks it; a real stun or a freeze takes it out of the air
	var down := z.stun > 0.8 or z.freeze > 0.0 or (z.move == "down" and z.stun > 0.0)
	var to_h := hpos - z.pos
	var dist := to_h.length()
	var turn := 2.2
	var want := Vector2.ZERO        # where it leans: sideways, nose down
	if down:
		z.charging = false
		z.move = "down"
		rig.spin = move_toward(rig.spin, 0.0 if z.freeze > 0.0 else 0.12, dt * 1.4)
		if z.alt > 0.0:
			# it falls beside the hero, never on a roof where nobody can get to it
			z.fall += 13.0 * dt
			z.alt = maxf(0.0, z.alt - z.fall * dt)
			var spot: Vector2 = arena.resolve(hpos + (z.pos - hpos).normalized() * 4.2, z.r)
			z.pos = z.pos.move_toward(spot, dt * 7.0)
			rig.rotation.y += dt * 3.0
			z.face = rig.rotation.y
			fx.puff(Fx.K.SMOKE, g3 + Vector3(0, z.alt + 1.4, 0), Vector3(0, 1.5, 0), 0.6, 1.8, 0.8, Color(0.1, 0.08, 0.08, 0.5), 0.0)
			if z.alt <= 0.0:
				z.fall = 0.0
				z.pos = arena.resolve(z.pos, z.r)
				fx.ring(v3(z.pos), 3.4, Color(1.0, 0.7, 0.4), 0.35)
				fx.sparks(v3(z.pos) + Vector3(0, 0.3, 0), Vector3(1, 0, 0), 12, PI, Color(1.0, 0.8, 0.4), 9.0)
				fx.shake = maxf(fx.shake, 0.55)
				arena.stain(z.pos.x, z.pos.y, 2.0, 1, 0.5)
				Sfx.play("boom", -5.0, 0.8)
		want = Vector2(0.16, 0.05)
		if rng.randf() < dt * 7.0:
			fx.puff(Fx.K.SMOKE, v3(z.pos) + Vector3(rng.randf_range(-0.5, 0.5), 1.4 + z.alt, rng.randf_range(-0.5, 0.5)), Vector3(0, 1.8, 0), 0.4, 1.5, 0.9, Color(0.12, 0.1, 0.1, 0.45), 0.0)
			fx.sparks(v3(z.pos) + Vector3(0, 1.0 + z.alt, 0), Vector3.UP, 2, 1.2, Color(1.0, 0.8, 0.4), 6.0)
	else:
		rig.spin = move_toward(rig.spin, 1.0, dt * 1.2)
		z.fall = 0.0
		if z.move == "down":
			z.move = ""
			z.move_t = 1.6
		z.move_t -= dt
		match z.move:
			"rear":
				# it backs up and dips its nose at the lane it is about to cut
				z.alt = lerpf(z.alt, 1.5, dt * 2.6)
				want = Vector2(0, -0.35)
				turn = 7.0
				z.face = atan2(z.lane.x, z.lane.y)
				if z.move_t <= 0.0:
					z.move = "dive"
					z.move_t = 15.0 / 15.0
					z.hit_once = false
					Sfx.play("heli", -2.0, 1.5)
			"dive":
				z.alt = lerpf(z.alt, 0.35, dt * 6.0)
				z.pos += z.lane * 15.0 * dt
				want = Vector2(0, 0.5)
				turn = 12.0
				if not z.hit_once and dist < 2.1:
					z.hit_once = true
					hurt_hero(z.dmg * 1.7, z.pos)
					fx.sparks(v3(hpos) + Vector3(0, 1.2, 0), d3(z.lane), 10, 1.0, Color(1.0, 0.8, 0.5), 12.0)
				if rng.randf() < dt * 30.0:
					fx.puff(Fx.K.SMOKE, v3(z.pos) + Vector3(rng.randf_range(-1.6, 1.6), 0.15, rng.randf_range(-1.6, 1.6)), Vector3(0, 0.6, 0), 0.5, 1.7, 0.6, Color(0.55, 0.5, 0.45, 0.35), 0.0)
				if z.move_t <= 0.0:
					# heavy after the run: it turns low over the road, and that is the time to hit it
					z.move = "low"
					z.charging = false
					z.state = 1
					z.move_t = 4.6 if gun().def.kind == "melee" else 3.2
					z.cuts = 0
					z.lane = arena.resolve(hpos + (z.pos - hpos).normalized() * 3.6, z.r)
			"low":
				z.alt = lerpf(z.alt, 0.55, dt * 4.0)
				z.pos = z.pos.move_toward(z.lane, dt * 5.0)
				z.face = atan2(to_h.x, to_h.y)
				want = Vector2(0.12 * sin(time * 2.0), 0.0)
				if z.move_t <= 0.0:
					z.move = ""
					z.move_t = 1.8
			_:
				z.alt = lerpf(z.alt, 3.5 + 0.3 * sin(time * 1.3), dt * 1.3)
				var spot := hpos + Vector2(sin(time * 0.55) * 3.3, -5.4 + 0.9 * sin(time * 0.83))
				var go := (spot - z.pos).limit_length(4.6)
				z.pos += go * dt * 1.5
				z.face = atan2(to_h.x, to_h.y)
				want = Vector2(clampf(-go.x * 0.09, -0.3, 0.3), 0.1)
				if z.move_t <= 0.0 and z.alt > 2.7:
					_flyer_turn(z, to_h, dist)
	rig.bank = rig.bank.lerp(want, minf(1.0, dt * 4.0))
	if z.alt < 1.4 and z.move != "dive" and dist < z.r + 0.6 and dist > 0.01:
		hpos = z.pos + to_h / dist * (z.r + 0.6)      # nobody walks through it
	rig.position = v3(z.pos) + Vector3(0, z.alt + 1.36 * z.size0, 0)
	rig.rotation.y = lerp_angle(rig.rotation.y, z.face, minf(1.0, dt * turn))
	rig.pose(dt, v3(z.pos).y)


func _flyer_turn(z: Zed, to_h: Vector2, dist: float) -> void:
	var rage := 0.75 if z.sacs <= 2 else 1.0
	z.turn_n += 1
	var dir := to_h / maxf(0.01, dist)
	var g3 := v3(z.pos)
	# with a blade in the hero's hand it comes down every other time, or there would be nothing to cut
	var kind: int = z.turn_n % 3
	if gun().def.kind == "melee" and z.turn_n % 3 != 1:
		kind = 0
	elif gun().def.kind == "melee":
		kind = 1 + (z.turn_n / 3) % 2
	if kind == 0:
		z.move = "rear"
		z.state = 5
		z.charging = true
		z.move_t = 1.25
		z.lane = dir
		for k in 6:
			fx.telegraph(v3(z.pos + dir * (1.5 + k * 2.6)), 1.9, Color(1.0, 0.25, 0.15), 1.25)
		Sfx.play("alpha_roar", -4.0, 1.25)
	elif kind == 1:
		# a line of burning fuel walks across the hero, and a second one crosses it when it is angry
		z.move_t = 3.0 * rage
		for line in (2 if z.sacs <= 2 else 1):
			var way := dir.rotated(0.0 if line == 0 else PI * 0.5)
			for k in 7:
				var pp := hpos + way * (k - 2.6) * 1.9
				var wait := 0.85 + k * 0.1 + line * 0.35
				pools.append({"p": pp, "r": 1.25, "t": -wait, "dps": z.dmg * 0.85, "el": D.FIRE, "tick": 0.0, "foe": true, "life": 2.2})
				fx.telegraph(v3(pp), 1.25, D.EL_COL[D.FIRE], wait)
				fx.bolt(g3 + Vector3(0, z.alt + 0.6, 0), v3(pp) + Vector3(0, 0.3, 0), D.EL_COL[D.FIRE], 0.05, 0.16, 0.0)
		Sfx.play("spit", -2.0, 0.6, 0.1)
	else:
		# bodies drop out of the cabin
		z.move_t = 2.4 * rage
		if zeds.size() - _dead_n < (16 if fx.low else 26):
			for k in (3 if z.sacs > 2 else 5):
				var at := z.pos + dir * 1.5 + Vector2(rng.randf_range(-2.0, 2.0), rng.randf_range(-1.2, 1.2))
				_spawn(["runner", "walker", "runner", "hatchling", "hatchling"][k] if Arena.has_model(D.ZEDS.hatchling.model) else "runner", at)
				fx.bolt(g3 + Vector3(0, z.alt, 0), v3(at) + Vector3(0, 0.2, 0), Color(0.75, 0.2, 0.18), 0.12, 0.35, 0.1)
				fx.puff(Fx.K.SMOKE, v3(at) + Vector3(0, 0.2, 0), Vector3(0, 0.6, 0), 0.4, 1.3, 0.5, Color(0.5, 0.4, 0.35, 0.4), 0.0)
			Sfx.play("zed_idle", -4.0, 0.7)


## Dead in the air: it spins down burning, breaks up on the road and the wreck stays there. True when it is down.
func _flyer_falls(z: Zed, dt: float) -> bool:
	var rig := z.rig as Heli
	falling = true
	z.fall += 11.0 * dt
	z.alt = maxf(0.0, z.alt - z.fall * dt)
	z.pos += z.lane * dt
	var p3 := v3(z.pos)
	rig.spin = maxf(0.25, rig.spin - dt * 0.5)
	rig.rotation.y += dt * 6.5
	rig.bank = rig.bank.lerp(Vector2(0.45, 0.35), dt * 3.0)
	rig.position = p3 + Vector3(0, z.alt + 1.36 * z.size0, 0)
	rig.pose(dt, p3.y)
	for k in 2:
		fx.flame(rig.position + Vector3(randf_range(-0.8, 0.8), randf_range(0.0, 1.0), randf_range(-0.8, 0.8)), Vector3(0, 2.0, 0), 0.8, Color(1.0, 0.55, 0.15), 0.5)
	fx.puff(Fx.K.SMOKE, rig.position + Vector3(0, 0.8, 0), Vector3(0, 1.6, 0), 0.9, 2.6, 1.3, Color(0.07, 0.06, 0.06, 0.6), 0.0)
	if z.alt > 0.0 or z.t < 0.25:
		return false
	falling = false
	z.pos = arena.resolve(z.pos, 1.0)
	p3 = v3(z.pos)
	fx.explosion(p3 + Vector3(0, 0.5, 0), 5.0)
	fx.explosion(p3 + d3(z.lane).normalized() * 1.8 + Vector3(0, 0.4, 0), 2.8)
	fx.shake = maxf(fx.shake, 1.0)
	_hitstop(0.1)
	arena.blast(z.pos, 3.0, 95.0)
	arena.stain(z.pos.x, z.pos.y, 4.0, 1, 0.9)
	Sfx.play("boom_big", 1.0)
	Heli.crash(arena.set_root, p3, rig.rotation.y, z.size0)
	for k in 4:
		pools.append({"p": z.pos + Vector2(cos(k * 1.7), sin(k * 1.7)) * (0.5 + 0.5 * k), "r": 1.1, "t": 7.0, "dps": 0.0, "el": D.FIRE, "tick": 0.0})
	step_t = 0.0      # the crash is seen before the stage ends
	return true


func _boss_think(z: Zed, dt: float, dist: float) -> bool:
	z.move_t -= dt
	if z.move_t > 0.0:
		return false
	var alpha: bool = z.def.get("alpha", false)
	var rage := 0.82 if z.hp < z.max_hp * 0.5 else 1.0
	var roll := rng.randf()
	z.state = 5
	z.t = 0.0
	z.charging = true
	if not z.learned.is_empty():
		z.def.sig = z.learned[rng.randi() % z.learned.size()]
	if not alpha or (roll < 0.34 and dist > 4.0):
		z.move = "charge"
		z.move_p = (hpos - z.pos).normalized()
		z.move_t = 1.0 * rage
		z.rig.play("stomp", 0.15, 1.2, true)
		for k in 6:
			fx.telegraph(v3(z.pos + z.move_p * (1.5 + k * 1.7)), 1.3, Color(1.0, 0.25, 0.15), z.move_t)
	elif roll < 0.7:
		z.move = "slam"
		z.move_p = hpos
		z.move_t = 1.15 * rage
		z.rig.play("slam", 0.15, 1.1, true)
		fx.telegraph(v3(z.move_p), 3.0, Color(1.0, 0.25, 0.15), z.move_t)
	elif roll < 0.88 and z.def.has("sig") and rng.randf() < 0.6:
		z.move = "sig"
		z.move_t = 1.6
		z.rig.play("scream" if z.def.sig != "spikes" else "smash", 0.15, 1.0, true)
		var bel: int = int(z.def.get("el", D.SIG_OF.find(z.def.sig)))
		match z.def.sig:
			"fuel":
				# a line of fuel from the King to the hero, lit from his end; what holds fuel near him goes off too
				var fd := (hpos - z.pos).normalized()
				var fl := minf(z.pos.distance_to(hpos) + 5.0, 22.0)
				var c := 0
				while z.r + 1.0 + c * 1.7 < fl:
					var fp: Vector2 = z.pos + fd * (z.r + 1.0 + c * 1.7)
					var wait := 1.0 + c * 0.07
					pools.append({"p": fp, "r": 1.4, "t": -wait, "dps": z.dmg * 0.7, "el": bel, "tick": 0.0, "foe": true, "life": 3.2})
					fx.telegraph(v3(fp), 1.4, D.EL_COL[bel], wait)
					c += 1
				for o: Dictionary in barrels:
					if o.hp > 0.0 and not o.has("prey") and o.p.distance_to(z.pos) < 11.0:
						o.hp = 0.0
						fx.telegraph(v3(o.p), o.r, Color(1.0, 0.35, 0.1), 1.3)
						get_tree().create_timer(1.3).timeout.connect(_barrel_boom.bind(o))
			"grid":
				# the floor goes live in squares, one colour of the board and then the other; then it pulls
				for half in 2:
					for ix in range(-2, 3):
						for iy in range(-2, 3):
							if posmod(ix + iy, 2) != half:
								continue
							var gp := Vector2(ix * 3.0, snappedf(hpos.y, 3.0) + iy * 3.0)
							var wait := 0.95 + half * 0.85
							pools.append({"p": gp, "r": 1.45, "t": -wait, "dps": z.dmg * 0.9, "el": bel, "tick": 0.0, "foe": true, "life": 0.3})
							fx.telegraph(v3(gp), 1.45, D.EL_COL[bel], wait)
				pull_t = 2.4
			"blaze":
				# a ring of fire closes around the hero with one way out, then the middle goes up
				var out := PI * 0.5 if hpos.y < arena.z_top + 14.0 or (rng.randf() < 0.5 and hpos.y < arena.z_bot - 14.0) else -PI * 0.5
				for c in 10:
					var a := out + (c + 0.5) * TAU / 10.0
					if c == 0 or c == 9:
						continue     # the gap, up or down the road
					var fp := hpos + Vector2(cos(a), sin(a)) * 4.4
					pools.append({"p": fp, "r": 1.35, "t": -0.85, "dps": z.dmg * 0.6, "el": bel, "tick": 0.0, "foe": true, "life": 2.8})
					fx.telegraph(v3(fp), 1.35, D.EL_COL[bel], 0.85)
				pools.append({"p": hpos, "r": 2.5, "t": -2.1, "dps": z.dmg * 0.9, "el": bel, "tick": 0.0, "foe": true, "life": 1.2})
				fx.telegraph(v3(hpos), 2.5, D.EL_COL[bel], 2.1)
			"bars":
				# three rows of lightning across the road, one after another
				for row in 3:
					for c in 5:
						var bp := Vector2(-6.0 + c * 3.0, hpos.y + (row - 1) * 3.4)
						var wait := 0.9 + row * 0.38
						pools.append({"p": bp, "r": 1.4, "t": -wait, "dps": z.dmg * 1.0, "el": bel, "tick": 0.0, "foe": true, "life": 0.25})
						fx.telegraph(v3(bp), 1.4, D.EL_COL[bel], wait)
			"spikes":
				# three lines of ice running out from the king
				var d0 := (hpos - z.pos).normalized()
				for ang: float in [-0.42, 0.0, 0.42]:
					var dv := d0.rotated(ang)
					for c in 7:
						var sp: Vector2 = z.pos + dv * (z.r + 1.2 + c * 1.9)
						var wait := 0.8 + c * 0.1
						pools.append({"p": sp, "r": 1.2, "t": -wait, "dps": z.dmg * 0.55, "el": bel, "tick": 0.0, "foe": true, "life": 0.8})
						fx.telegraph(v3(sp), 1.2, D.EL_COL[bel], wait)
			"cloud":
				# a field of plague and a few that crawl out of it
				for c in 6:
					var cp := hpos + Vector2(rng.randf_range(-5.0, 5.0), rng.randf_range(-5.0, 5.0))
					pools.append({"p": cp, "r": 2.0, "t": -(1.0 + c * 0.15), "dps": z.dmg * 0.45, "el": bel, "tick": 0.0, "foe": true, "life": 5.0})
					fx.telegraph(v3(cp), 2.0, D.EL_COL[bel], 1.0 + c * 0.15)
				for c in 3:
					_spawn("walker", arena.resolve(z.pos + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)), 0.5))
	elif roll < 0.88 and z.def.has("cleave"):
		z.move = "cleave"
		z.move_p = (hpos - z.pos).normalized()
		z.move_t = 0.95 * rage
		z.rig.play("smash", 0.15, 1.2, true)
		var side := Vector2(-z.move_p.y, z.move_p.x)
		for k in [-1, 0, 1]:
			fx.telegraph(v3(z.pos + z.move_p * (z.r + 1.9) + side * k * 2.7), 1.7, Color(1.0, 0.25, 0.15), z.move_t)
	elif roll < 0.88:
		z.move = "volley"
		z.move_t = 1.0 * rage
		z.rig.play("throw", 0.15, 1.2, true)
		mines.clear() if false else null
		for k in 4:
			var q := hpos + Vector2(rng.randf_range(-3.5, 3.5), rng.randf_range(-3.5, 3.5))
			pools.append({"p": q, "r": 1.9, "t": -(z.move_t + k * 0.18), "dps": z.dmg * 0.45, "el": int(z.def.get("el", D.ACID)), "tick": 0.0, "foe": true, "life": 2.4})
			fx.telegraph(v3(q), 1.9, D.EL_COL[int(z.def.get("el", D.ACID))], z.move_t + k * 0.18)
	else:
		z.move = "call"
		z.move_t = 1.2
		z.rig.play("scream", 0.15, 1.0, true)
		Sfx.play("alpha_roar", -3.0)
	return true


func _boss_move(z: Zed, dt: float) -> void:
	z.move_t -= dt
	var to := hpos - z.pos
	match z.move:
		"roar":
			if z.move_t <= 0.0:
				z.state = 1
				z.move_t = 1.5
		"charge":
			z.face = lerp_angle(z.face, atan2(z.move_p.x, z.move_p.y), 1.0 - exp(-10.0 * dt))
			if z.move_t <= 0.0:
				z.move = "rush"
				z.hit_once = false
				z.move_t = 0.75
				z.rig.play("charge", 0.1, 1.6, true)
		"rush":
			z.pos += z.move_p * 15.0 * dt
			fx.puff(Fx.K.SMOKE, v3(z.pos), Vector3.ZERO, 0.8, 1.8, 0.4, Color(0.7, 0.65, 0.55, 0.45), 0.0)
			if to.length() < z.r + 0.9 and not z.hit_once:
				z.hit_once = true
				hurt_hero(z.dmg * 1.1, z.pos)
			if z.move_t <= 0.0:
				_boss_rest(z, 2.2)
		"slam":
			if z.move_t <= 0.0:
				var p3 := v3(z.move_p)
				fx.explosion(p3, 3.0, Color(0.9, 0.8, 0.5))
				arena.stain(z.move_p.x, z.move_p.y, 3.0, 1, 0.8)
				Sfx.play("boom", 0.0)
				if hpos.distance_to(z.move_p) < 3.0:
					hurt_hero(z.dmg * 1.1, z.move_p)
				_boss_rest(z, 2.4)
		"cleave":
			z.face = lerp_angle(z.face, atan2(z.move_p.x, z.move_p.y), 1.0 - exp(-10.0 * dt))
			if z.move_t <= 0.0:
				var side := Vector2(-z.move_p.y, z.move_p.x)
				var hit := false
				for k in [-1, 0, 1]:
					var cp: Vector2 = z.pos + z.move_p * (z.r + 1.9) + side * k * 2.7
					fx.explosion(v3(cp), 1.5, Color(1.0, 0.5, 0.2))
					hit = hit or hpos.distance_to(cp) < 1.7
				Sfx.play("boom", -2.0)
				fx.shake = maxf(fx.shake, 0.5)
				if hit:
					hurt_hero(z.dmg * 1.2, z.pos)
				_boss_rest(z, 2.2)
		"volley", "sig":
			if z.move_t <= 0.0:
				_boss_rest(z, 2.6)
		"call":
			if z.move_t <= 0.0:
				if z.def.has("hatch") and Arena.has_model("zed_hatchling"):
					for k in 2:
						_lay_pod(arena.resolve(z.pos + Vector2(rng.randf_range(-4, 4), rng.randf_range(-4, 4)), 0.5), 3.5, 4)
				else:
					for k in 4:
						_spawn("runner" if k % 2 == 0 else "walker", z.pos + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3)))
				_boss_rest(z, 3.0)


func _boss_rest(z: Zed, pause: float) -> void:
	z.state = 1
	z.move = ""
	z.charging = false
	z.move_t = pause * (0.7 if z.hp < z.max_hp * 0.5 else 1.0)
	# each third of an Alpha's health shakes a medkit loose
	var third := 3 - int(ceil(z.hp / z.max_hp * 3.0))
	if z.def.get("alpha", false) and third > z.phase:
		z.phase = third
		if z.def.has("shift"):
			_shift(z)
		_pickup("medkit", z.pos + (hpos - z.pos).normalized() * (z.r + 2.5))


# ------------------------------------------------------------------ things on the ground
func _barrels() -> void:
	var el: int = D.REGIONS[stage.region].el
	var kinds: Array = {
		"mall": [["env_mall_propane", D.FIRE, 1.0, 4.2], ["env_tanker", D.FIRE, 3.6, 4.5], ["env_mall_propane", D.FIRE, 1.0, 4.2]],
		"lockdown": [["env_lock_transformer", D.ELEC, 1.1, 4.2], ["env_lock_transformer", D.ELEC, 1.1, 4.2], ["env_tanker", D.FIRE, 3.6, 4.5]],
		"silence": [["env_snow_cryotank", D.ICE, 1.0, 4.2], ["env_snow_cryotank", D.ICE, 1.0, 4.2], ["env_tanker", D.FIRE, 3.6, 4.5]],
		"marsh": [["env_marsh_barrels", D.ACID, 1.2, 4.0], ["env_acidtank", D.ACID, 1.3, 3.6], ["env_marsh_barrels", D.ACID, 1.2, 4.0]],
		"fill": [["env_fill_pump", D.FIRE, 1.0, 4.4], ["env_tanker", D.FIRE, 3.6, 5.0], ["env_fill_pump", D.FIRE, 1.0, 4.4]],
		"reactor": [["env_reac_core", D.ELEC, 1.0, 4.4], ["env_lock_transformer", D.ELEC, 1.1, 4.2], ["env_reac_core", D.ELEC, 1.0, 4.4]],
		"hive": [["env_marsh_barrels", D.ACID, 1.2, 4.0], ["env_tanker", D.FIRE, 3.6, 4.5], ["env_snow_cryotank", D.ICE, 1.0, 4.2]],
	}.get(D.REGIONS[stage.region].id, [["env_tanker", D.FIRE, 3.6, 4.5], ["env_powerpole", D.ELEC, 0.4, 4.0], ["env_acidtank", D.ACID, 1.3, 3.6]])
	var z := arena.z_bot - 20.0
	while z > arena.z_top + 12.0:
		var k: Array = kinds[rng.randi() % kinds.size()]
		if Arena.has_prop(k[0]):
			var side := -1.0 if rng.randf() < 0.5 else 1.0
			var p := Vector2(side * (5.6 if k[0] != "env_powerpole" else 6.4), z)
			var n: Node3D
			if k[0] == "env_tanker":
				p.x = side * 5.3
				n = arena.prop(k[0], v3(p), rng.randf_range(-6, 6) + (180.0 if side > 0 else 0.0))
				arena.solid_line(p - Vector2(0, 4.2), p + Vector2(0, 4.2), 1.6)
			else:
				n = arena.prop(k[0], v3(p), rng.randf() * 360.0, 1.0, k[2])
			barrels.append({"p": p, "r": k[3], "hp": 60.0 * stage.power, "el": k[1], "node": n, "name": k[0]})
		z -= rng.randf_range(20.0, 30.0) * (0.62 if D.REGIONS[stage.region].id == "fill" else 1.0)
	var _unused := el


func _hit_barrels(p: Vector2, r: float, dmg: float, _el: int) -> void:
	for b: Dictionary in barrels:
		if b.hp > 0.0 and b.p.distance_to(p) < r + 1.2:
			b.hp -= dmg * (2.0 if _el == D.FIRE and b.has("prey") else 1.0)    # pods and nests burn
			if b.has("prey"):
				fx.hit(v3(b.p) + Vector3(0, 0.8, 0), Vector3.UP, Color(1.0, 0.7, 0.2), 2)
			if b.hp <= 0.0:
				get_tree().create_timer(0.08).timeout.connect(_barrel_boom.bind(b))


func _barrel_boom(b: Dictionary) -> void:
	var p: Vector2 = b.p
	var p3 := v3(p)
	if b.has("prey"):
		fx.explosion(p3, 1.6 if b.has("egg") else 3.0, Color(1.0, 0.7, 0.2), b.has("nest"))
		fx.acid_splash(p3, 1.2)
		Sfx.play("boom", -5.0, 1.3)
		if b.node:
			b.node.queue_free()
		if b.has("nest"):
			fx.text.emit(p3 + Vector3(0, 3, 0), T.t("ĐÃ ĐỐT %d/%d", "BURNT %d/%d") % [_nests_done(), _nests_all()], Kit.GOLD, 48)
		return
	if D.REGIONS[stage.region].id == "fill":
		# the rule of the Last Fill: one goes, and everything that holds fuel near it follows
		for o: Dictionary in barrels:
			if o != b and o.hp > 0.0 and not o.has("prey") and o.p.distance_to(p) < 15.0:
				o.hp = 0.0
				fx.telegraph(v3(o.p), o.r, Color(1.0, 0.35, 0.1), 0.5)
				get_tree().create_timer(0.5).timeout.connect(_barrel_boom.bind(o))
	var r: float = b.r
	match b.el:
		D.FIRE:
			fx.explosion(p3, r)
			fx.explosion(p3 + Vector3(1.5, 0, -1.2), r * 0.7)
			pools.append({"p": p, "r": r * 0.7, "t": 5.0, "dps": 30.0 * stage.power, "el": D.FIRE, "tick": 0.0})
			fx.zone(p3, r * 0.7, Color(1.0, 0.45, 0.1, 0.9), 5.0)
		D.ELEC:
			fx.shock(p3, r)
			fx.explosion(p3 + Vector3(0, 5.0, 0), 1.6, D.EL_COL[D.ELEC], false)
		D.ICE:
			fx.explosion(p3, r * 0.8, D.EL_COL[D.ICE], false)
			fx.ring(p3, r, D.EL_COL[D.ICE], 0.5)
			for z in zeds:
				if z.state != 3 and not z.ally and z.pos.distance_to(p) < r + z.r:
					z.freeze = maxf(z.freeze, 0.8 if z.boss else 2.6)
		D.ACID:
			fx.acid_splash(p3, r, 5.0)
			arena.stain(p.x, p.y, r * 0.8, 2, 0.9)
			pools.append({"p": p, "r": r * 0.7, "t": 5.0, "dps": 22.0 * stage.power, "el": D.ACID, "tick": 0.0})
	arena.stain(p.x, p.y, r, 1, 0.85)
	Sfx.play("boom", 2.0)
	fx.shake = 1.0
	for z in zeds:
		if z.state != 3 and not z.ally and z.pos.distance_to(p) < r + z.r:
			hurt(z, 140.0 * stage.power, b.el, (z.pos - p).normalized(), true)
			z.knock += (z.pos - p).normalized() * 8.0
	if hpos.distance_to(p) < r * 0.6:
		hurt_hero(18.0, p)
	if b.node and b.name != "env_powerpole":
		for m: MeshInstance3D in b.node.find_children("*", "MeshInstance3D", true, false):
			var mat: ShaderMaterial = m.material_override.duplicate()
			mat.set_shader_parameter("tint", Color(0.22, 0.2, 0.2))
			m.material_override = mat


func _pools(dt: float) -> void:
	var i := 0
	while i < pools.size():
		var q: Dictionary = pools[i]
		if q.t < 0.0:
			# a pool that is still on its way (a warning circle shows it)
			q.t += dt
			if q.t >= 0.0:
				q.t = q.get("life", 3.0)
				if int(q.el) == D.ACID:
					fx.acid_splash(v3(q.p), q.r, q.t)
				else:
					fx.zone(v3(q.p), q.r, Color(D.EL_COL[int(q.el)], 0.85), q.t)
					if int(q.el) == D.ELEC:
						fx.shock(v3(q.p), q.r)
					elif int(q.el) == D.FIRE:
						fx.explosion(v3(q.p), q.r * 0.6, D.EL_COL[D.FIRE], false)
				if q.get("foe", false) and hpos.distance_to(q.p) < q.r:
					hurt_hero(q.dps, q.p)
					if q.get("jam", false):
						swap_cd = maxf(swap_cd, 2.2)
						fx.text.emit(v3(hpos) + Vector3(0, 2.8, 0), T.t("KẸT NÚT ĐỔI SÚNG!", "SWAP JAMMED!"), D.EL_COL[D.ELEC], 40)
					if int(q.el) == D.ICE:
						chill_t = 1.6
			i += 1
			continue
		q.t -= dt
		q.tick -= dt
		if q.tick <= 0.0:
			q.tick = 0.4
			if q.get("foe", false):
				if hpos.distance_to(q.p) < q.r:
					hurt_hero(q.dps * 0.25, q.p)
					if int(q.el) == D.ICE:
						chill_t = 0.8
			else:
				for z in zeds:
					if z.state != 3 and not z.ally and z.alt < REACH_UP and z.pos.distance_to(q.p) < q.r + z.r:
						if z.boss:
							# pools piled under a big one count as one: it cannot be melted by standing still
							if time - z.pool_t < 0.35:
								continue
							z.pool_t = time
						hurt(z, q.dps * 0.4, q.el, Vector2.ZERO, true)
			if q.el == D.FIRE:
				for k in 3:
					var a := rng.randf() * TAU
					fx.flame(v3(q.p) + Vector3(cos(a), 0, sin(a)) * rng.randf() * q.r + Vector3(0, 0.3, 0), Vector3(0, 1.5, 0), 0.8, Color(1.0, 0.55, 0.15), 0.5)
		if q.t <= 0.0:
			pools.remove_at(i)
		else:
			i += 1
	# mines and bombs
	i = 0
	while i < mines.size():
		var m: Dictionary = mines[i]
		m.t -= dt
		var go: bool = m.get("bomb", false) and m.t <= 0.0
		if not m.get("bomb", false) and _count_near(m.p, 1.3) > 0:
			go = true
		if go:
			_blast(m.p, 2.4, 70.0 * hpower * float(m.get("k", 1.0)), m.el if m.el >= 0 else D.FIRE, true, 2.0)
		if go or m.t <= 0.0:
			mines.remove_at(i)
		else:
			i += 1
	if decoy_t > 0.0:
		decoy_t -= dt
	if not turret.is_empty():
		turret.t -= dt
		turret.fire -= dt
		var e := _nearest_enemy(turret.p, 9.0)
		if e and turret.fire <= 0.0:
			turret.fire = 0.22
			var from: Vector3 = turret.node.position + Vector3(0, 0.84 * SC, 0)
			var to := v3(e.pos) + Vector3(0, 1.0 + e.alt, 0)
			(turret.node.get_node("head") as Node3D).rotation.y = atan2(to.x - from.x, to.z - from.z)
			fx.tracer(from, to, el_col(turret.el), 0.08)
			fx.muzzle(from + (to - from).normalized() * 0.5, (to - from).normalized(), el_col(turret.el), 0.7)
			hurt(e, turret.dmg, turret.el, (e.pos - turret.p).normalized(), false)
		if turret.t <= 0.0:
			fx.explosion(turret.node.position, 1.2)
			turret.node.queue_free()
			turret = {}


func _pickup(kind: String, at: Vector2) -> void:
	var col: Color = {"scrap": Color(1.0, 0.7, 0.25), "blueprint": Kit.BLUE, "medkit": Kit.GREEN, "gun": Kit.GOLD, "mutation": Color("a8e62e")}[kind]
	var n := Sprite3D.new()
	n.texture = Kit.tex({"scrap": "ico_scrap", "blueprint": "ico_blueprint", "medkit": "ico_medkit", "gun": "ico_chest", "mutation": "ico_core"}[kind])
	if kind == "mutation":
		n.modulate = col
	n.pixel_size = 0.0034 if kind == "scrap" else 0.006
	n.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	n.shaded = false
	n.position = v3(at) + Vector3(0, 0.5, 0)
	add_child(n)
	pickups.append({"k": kind, "p": at, "n": n, "t": 0.0, "col": col, "v": Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, 2))})


func _on_ground(kind: String) -> int:
	var n := 0
	for q: Dictionary in pickups:
		if q.k == kind:
			n += 1
	return n


func _pickups(dt: float) -> void:
	var i := 0
	while i < pickups.size():
		var q: Dictionary = pickups[i]
		q.t += dt
		var d: float = hpos.distance_to(q.p)
		var pull := 3.2 if q.k == "scrap" else 1.6
		if q.t < 0.35:
			q.p += q.v * dt
		elif d < pull or (over and q.k == "scrap"):
			q.p = q.p.move_toward(hpos, dt * (8.0 + q.t * 6.0))
		q.n.position = v3(q.p) + Vector3(0, 0.45 + sin(q.t * 5.0) * 0.08, 0)
		if d < 0.6 and q.t > 0.35:
			match q.k:
				"scrap":
					stats.scrap += 1 + stage.n / 4
					Sfx.play("coin", -10.0, 1.0 + randf() * 0.3, 0.03)
				"blueprint":
					stats.blueprint += 1
					fx.pickup(v3(q.p), q.col)
					fx.text.emit(v3(q.p) + Vector3(0, 2, 0), T.t("+1 BẢN VẼ", "+1 BLUEPRINT"), q.col, 40)
					Sfx.play("pickup", -2.0)
				"medkit":
					heal(max_hp * 0.25 * t_med)
					Sfx.play("heal", -2.0)
				"mutation":
					var mg := guns[cur]
					mg.mut = rng.randi() % D.MUTS.size()
					if mg.mut == 6:
						mg.ammo = _mag(mg)
					var mu: Dictionary = D.MUTS[mg.mut]
					_show_gun()
					fx.pickup(v3(q.p), q.col)
					fx.text.emit(v3(q.p) + Vector3(0, 2.4, 0), "%s · %s" % [T.d(mu).to_upper(), T.d(mu, "d")], mu.col, 42)
					Sfx.play("levelup", 0.0)
				"gun":
					temp_gun = _gun(TEMP_GUNS[rng.randi() % TEMP_GUNS.size()], 10.0)
					_show_gun()
					fx.pickup(v3(q.p), q.col)
					fx.text.emit(v3(q.p) + Vector3(0, 2.2, 0), T.d(temp_gun.def).to_upper(), q.col, 48)
					Sfx.play("pickup", 0.0)
			q.n.queue_free()
			pickups.remove_at(i)
		else:
			i += 1


# ------------------------------------------------------------------ mission
func _mission() -> void:
	var zt := arena.z_top
	match stage.mission:
		"kill":
			steps = [{"t": "kills", "n": int((160 + stage.index * 6 + stage.region * 12) * MORE)}]
		"swarm":
			steps = [{"t": "kills", "n": int((320 + stage.region * 25) * MORE), "rate": 1.7}]
		"hold":
			steps = [{"t": "zone", "p": Vector2(0, -26), "r": 5.0, "time": 105.0, "vi": "Giữ vị trí", "en": "Hold the point", "rate": 1.3}]
		"generator":
			for k in 3:
				steps.append({"t": "zone", "p": Vector2([-3.0, 3.0, 0.0][k], -24.0 - k * 36.0), "r": 3.4, "time": 14.0, "vi": "Khởi động máy phát %d/3" % (k + 1), "en": "Start generator %d/3" % (k + 1), "prop": "env_generator"})
		"hunt":
			steps = [{"t": "hunt", "rate": 0.8}]
		"survive":
			steps = [{"t": "zone", "p": Vector2(0, -16), "r": 9999.0, "time": 95.0, "vi": "Trụ vững", "en": "Hold out", "rate": 1.35, "free": true}]
		"siege":
			steps = [{"t": "zone", "p": Vector2(0, -16), "r": 9999.0, "time": 120.0, "vi": "Vây hãm", "en": "Siege", "rate": 1.7, "free": true}]
		"sweep":
			steps = [{"t": "kills", "n": int((230 + stage.index * 6 + stage.region * 14) * MORE), "rate": 1.35}]
		"pump":
			steps = [{"t": "pump", "p": Vector2(0, -26), "r": 6.0, "time": 90.0, "rate": 1.25}]
		"cores":
			for k in 3:
				steps.append({"t": "zone", "p": Vector2([-3.0, 3.0, 0.0][k], -24.0 - k * 34.0), "r": 3.4, "time": 9.0, "vi": "Tắt lõi lò %d/3" % (k + 1), "en": "Shut core %d/3" % (k + 1), "prop": "env_reac_core", "limit_all": 170.0})
		"nests":
			steps = [{"t": "nests", "n": 5, "rate": 0.9}]
		"escort":
			steps = [{"t": "escort", "to": zt + 10.0}]
		"elite":
			var big_one := "brute"
			if stage.region > 0 and Arena.has_model(D.ZEDS[D.REGIONS[stage.region - 1].alpha].model):
				big_one = D.REGIONS[stage.region - 1].alpha    # the Alpha of the region before comes back, smaller
			steps = [{"t": "kills", "n": int(70 * MORE)}, {"t": "boss", "kind": big_one, "mini": stage.region > 0}]
			if stage.region >= 5 and Arena.has_model("alpha_twin_fire") and Arena.has_model("alpha_twin_ice"):
				steps[1] = {"t": "boss", "kind": "twin_fire"}     # from the Last Fill on, the big elite is a pair
		"rescue":
			steps = [{"t": "zone", "p": Vector2(3.0, zt + 14.0), "r": 2.8, "time": 3.0, "vi": "Đứng cạnh người sống sót", "en": "Stand by the survivor", "npc": true},
				{"t": "reach", "p": Vector2(0, 0), "r": 4.0, "vi": "Đưa người sống sót về trại", "en": "Bring the survivor back"}]
		"flee":
			steps = [{"t": "flee", "p": Vector2(0, zt + 6.0), "r": 4.5}]
		"bomb":
			steps = [{"t": "zone", "p": Vector2(0, zt + 12.0), "r": 3.4, "time": 9.0, "vi": "Gài bom vào ổ", "en": "Plant the bomb", "prop": "env_hive"},
				{"t": "reach", "p": Vector2(0, 0), "r": 4.0, "limit": 30.0 + (5.0 if stage.region > 0 else 0.0), "vi": "Rút về điểm đón", "en": "Get back to the pickup"}]
		"alpha":
			steps = [{"t": "boss", "kind": opt.get("boss", D.REGIONS[stage.region].alpha if D.ZEDS.has(D.REGIONS[stage.region].alpha) and Arena.has_model(D.ZEDS[D.REGIONS[stage.region].alpha].model) else "colossus")}]
		"endless":
			steps = [{"t": "endless", "rate": 1.2}]
	if opt.get("mode", "") == "range":
		steps = [{"t": "range", "rate": 0.0}]
	# The fork at the head of a stage (calm ring, wild ring) was taken out on 2027-01-02: the owner found it
	# out of place. The "fork" step and the wild way below are no longer reached.
	steps.append({"t": "evac", "time": 20.0, "rate": 1.5})
	if stage.mission == "endless" or opt.get("mode", "") == "range":
		steps.pop_back()
	if stage.mission == "alpha":
		steps.pop_back()
		steps.append({"t": "evac", "time": 6.0, "rate": 0.0})
	hpos = Vector2(0, arena.z_bot - 4.0)
	wall_z = arena.z_bot + 14.0
	_me_mark = _ring_mark()
	_goal_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.965
	tm.outer_radius = 1.0
	tm.rings = 48
	tm.ring_segments = 4
	_goal_ring.mesh = tm
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.albedo_color = Color(1.0, 0.8, 0.25, 0.9)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_goal_ring.material_override = gm
	_goal_ring.visible = false
	add_child(_goal_ring)
	_enter_step()


func _enter_step() -> void:
	step_t = 0.0
	step_kills = 0
	goal_pos = Vector2.INF
	if step_i >= steps.size():
		finish(true)
		return
	var s: Dictionary = steps[step_i]
	match s.t:
		"zone", "reach", "flee":
			goal_pos = s.p
			goal_r = s.r
			if s.get("free", false):
				goal_pos = Vector2.INF     # nowhere to stand: the clock runs wherever the hero fights
			if s.has("prop") and Arena.has_prop(s.prop):
				arena.prop(s.prop, v3(s.p + Vector2(0, -1.2)), rng.randf() * 360.0, 1.0, 0.8)
			if s.get("npc", false):
				survivor = Rig.make("npc_survivor", "hero")
				survivor.scale = Vector3.ONE * SC
				survivor.position = v3(s.p)
				add_child(survivor)
				survivor.play("alert")
		"pump":
			goal_pos = s.p
			goal_r = s.r
			tank_hp = 100.0
			var tp: Vector2 = s.p + Vector2(3.4, -1.0)
			tank_node = arena.prop("env_tanker", v3(tp), 6.0)
			arena.solid_line(tp - Vector2(0, 4.2), tp + Vector2(0, 4.2), 1.6)
			arena.prop("env_fill_pump", v3(s.p + Vector2(1.2, -3.0)), 0.0, 1.0, 0.8)
		"nests":
			for k in int(s.n):
				var np := arena.place(Vector2([-3.6, 3.6][k % 2], maxf(-22.0 - k * 22.0, arena.z_top + 8.0 + (4 - k) * 3.0)), 1.0)
				var nn: Node3D = arena.prop("env_hive_pod", v3(np), rng.randf() * 360.0, 1.0, 1.0) if Arena.has_prop("env_hive_pod") else arena.prop("env_hive", v3(np), 0.0, 0.7, 1.0)
				barrels.append({"p": np, "r": 1.6, "hp": 330.0 * pow(stage.power, 1.25), "el": -2, "node": nn, "name": "nest", "prey": true, "nest": true, "breed": 3.0})
		"boss":
			var z := _spawn(s.kind, Vector2(0, hpos.y - 15.0), true, false, false)
			z.elite = true
			if z.def.has("twin"):
				z.pos.x = -3.2
				var z2 := _spawn(z.def.twin, Vector2(3.2, hpos.y - 15.0), true, false, false)
				z2.elite = true
				boss = z
			if s.get("mini", false):
				z.max_hp *= 0.5
				z.hp = z.max_hp
			fx.text.emit(v3(z.pos) + Vector3(0, 5, 0), T.d(z.def).to_upper(), Kit.RED, 72)
		"fork":
			if stage.mission == "escort":
				_truck()
			for k in 2:
				var fp := Vector2(hpos.x * 0.62 - 2.5 + 5.0 * k, hpos.y - 10.0)
				fork.append(fp)
				var col: Color = Kit.RED if k == 1 else Kit.GREEN
				var ring := MeshInstance3D.new()
				var tm := TorusMesh.new()
				tm.inner_radius = 0.9
				tm.outer_radius = 1.0
				tm.rings = 40
				tm.ring_segments = 4
				ring.mesh = tm
				var gm := StandardMaterial3D.new()
				gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				gm.albedo_color = Color(col, 0.9)
				gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				ring.material_override = gm
				ring.scale = Vector3(1.8, 1.0, 1.8)
				ring.position = v3(fp) + Vector3(0, 0.08, 0)
				add_child(ring)
				var lab := Label3D.new()
				lab.text = T.t("LỐI ÊM", "CALM WAY") if k == 0 else T.t("LỐI DỮ\n×2 BẢN VẼ", "WILD WAY\n×2 BLUEPRINTS")
				lab.font = Kit.font("title")
				lab.font_size = 110
				lab.outline_size = 28
				lab.pixel_size = 0.0058
				lab.modulate = col.lightened(0.25)
				lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				lab.no_depth_test = true
				lab.position = v3(fp) + Vector3(0, 2.3, 0)
				add_child(lab)
				fork_nodes.append(ring)
				fork_nodes.append(lab)
		"escort":
			if truck == null:
				_truck()
		"evac":
			if Arena.has_prop("env_helicopter"):
				heli = arena.prop("env_helicopter", v3(hpos) + Vector3(0, 30, -40), 180.0)
			Sfx.play("heli", -2.0)
			fx.text.emit(v3(hpos) + Vector3(0, 3, 0), T.t("TRỰC THĂNG ĐANG TỚI!", "HELICOPTER INBOUND!"), Kit.GOLD, 56)
	_goal_ring.visible = goal_pos != Vector2.INF
	if _goal_ring.visible:
		_goal_ring.position = v3(goal_pos) + Vector3(0, 0.08, 0)
		_goal_ring.scale = Vector3(goal_r, 1.0, goal_r)


func _truck() -> void:
	truck = arena.prop("env_escort_truck", Vector3(0, 0, arena.z_bot - 12.0), 180.0)
	truck_z = arena.z_bot - 12.0
	hpos = Vector2(2.6, truck_z + 2.0)


## Left is the calm way. Right is wild: one more rule, three times the elites, double blueprints.
func _take_fork(k: int) -> void:
	for n: Node in fork_nodes:
		n.queue_free()
	fork_nodes = []
	var p3 := v3(hpos) + Vector3(0, 2.8, 0)
	if k == 1:
		wild = true
		r_elite *= 3.0
		var left: Array = []
		for r: Dictionary in D.RULES:
			if not (r.id in rules):
				left.append(r)
		var rl: Dictionary = left[rng.randi() % left.size()]
		_add_rule(rl.id)
		fx.text.emit(p3, T.t("LỐI DỮ · ", "WILD WAY · ") + T.d(rl), Kit.RED, 46)
		Sfx.play("alpha_roar", -6.0)
	else:
		fx.text.emit(p3, T.t("LỐI ÊM", "CALM WAY"), Kit.GREEN, 46)
		Sfx.play("pickup", -2.0)
	_next()


func _alive_kind(kind: String) -> int:
	var n := 0
	for z in zeds:
		if z.state != 3 and z.kind == kind and not z.ally:
			n += 1
	return n


# ------------------------------------------------------------------ the rule of each region
func _region_rule(dt: float) -> void:
	rule_t += dt
	match D.REGIONS[stage.region].id:
		"mall":
			# the power fails for a while: only the hero's lamp and the fire of the fight give light
			var off := fmod(rule_t, 26.0) > 17.0
			if off and dark < 0.05:
				fx.text.emit(v3(hpos) + Vector3(0, 3.2, 0), T.t("MẤT ĐIỆN!", "BLACKOUT!"), Kit.AMBER, 52)
				Sfx.play("swap", -4.0, 0.6)
			dark = move_toward(dark, 1.0 if off else 0.0, dt * 1.6)
			arena.env.ambient_light_energy = lerpf(0.62, 0.13, dark)
			arena.sun.light_energy = lerpf(1.12, 0.1, dark)
			if hero_lamp == null:
				hero_lamp = OmniLight3D.new()
				hero_lamp.omni_range = 9.5
				hero_lamp.light_color = Color(1.0, 0.9, 0.7)
				add_child(hero_lamp)
			hero_lamp.position = v3(hpos) + Vector3(0, 2.6, 0)
			hero_lamp.light_energy = 2.6 * dark
		"lockdown":
			# barred gates across the road open and shut on a beat
			if gates.is_empty() and Arena.has_prop("env_lock_gate") and not stage.mission in ["flee", "alpha", "hold", "endless", "swarm", "survive", "siege"]:
				var gz := arena.z_bot - 30.0
				while gz > arena.z_top + 16.0:
					var gn := arena.prop("env_lock_gate", Vector3(0, 0, gz), 0.0)
					gates.append({"z": gz, "node": gn, "shut": false, "off": rng.randf_range(0.0, 10.0)})
					gz -= 38.0
				if gates.is_empty():
					gates.append({"z": 1e9, "node": null, "shut": false, "off": 0.0})
			for g: Dictionary in gates:
				if g.node == null:
					continue
				var shut: bool = fmod(rule_t + float(g.off), 10.0) > 6.0 and absf(hpos.y - float(g.z)) > 0.6
				if shut != g.shut:
					g.shut = shut
					Sfx.play("swap", -8.0, 0.5)
				g.node.position.y = move_toward(g.node.position.y, 0.0 if g.shut else -3.2, dt * 6.0)
		"silence":
			# stand still too long and the cold gets in
			var moved := hpos.distance_to(_last_pos) / maxf(dt, 0.001)
			_last_pos = hpos
			still_t = still_t + dt if moved < 0.6 else maxf(0.0, still_t - dt * 4.0)
			hero.inst("frost", clampf((still_t - 1.5) / 2.5, 0.0, 1.0))
			if still_t > 4.5:
				still_t = 3.5
				hurt_hero(max_hp * 0.05, hpos + Vector2(0, 1))
				fx.text.emit(v3(hpos) + Vector3(0, 2.8, 0), T.t("CÓNG! ĐI ĐI!", "FREEZING! MOVE!"), D.EL_COL[D.ICE], 44)
		"reactor":
			# the floor discharges in bands across the road, on a beat; stand between two bands
			if rule_t > 9.0 and not stage.mission in ["alpha"]:
				rule_t = 0.0
				rule_n += 1
				var z0 := snappedf(hpos.y, 6.0) + (3.0 if rule_n % 2 == 1 else 0.0)
				for row in range(-2, 3):
					for c in 6:
						var bp := Vector2(-6.75 + c * 2.7, z0 + row * 6.0)
						pools.append({"p": bp, "r": 1.4, "t": -1.6, "dps": 11.0 * (1.15 + (stage.n - 1) * 0.045), "el": D.ELEC, "tick": 0.0, "foe": true, "life": 0.35})
						fx.telegraph(v3(bp), 1.4, D.EL_COL[D.ELEC], 1.6)
				Sfx.play("swap", -6.0, 0.7)
		"hive":
			# the flesh walls creep in from both sides; every reaction drives them back
			if _reacts_seen < 0:
				_reacts_seen = stats.reacts
			if stats.reacts > _reacts_seen:
				squeeze = maxf(0.0, squeeze - 0.45 * (stats.reacts - _reacts_seen))
				_reacts_seen = stats.reacts
			squeeze = minf(3.3, squeeze + dt * (0.05 if stage.mission == "alpha" else 0.075))
			if wall_nodes.is_empty() and Arena.has_prop("env_hive_wall"):
				for k in 12:
					wall_nodes.append(arena.prop("env_hive_wall", Vector3.ZERO, 90.0 if k % 2 == 0 else -90.0))
			var zs := snappedf(hpos.y, 6.0)
			for k in wall_nodes.size():
				var side := -1.0 if k % 2 == 0 else 1.0
				(wall_nodes[k] as Node3D).position = Vector3(side * (arena.half_w + 1.5 - squeeze), 0.0, zs + (k / 2 - 3) * 6.0)
		"marsh":
			# toxic pools keep opening around the hero
			if rule_t > 8.0 and not stage.mission in ["alpha"]:
				rule_t = 0.0
				var a := rng.randf() * TAU
				var mp := arena.resolve(hpos + Vector2(cos(a), sin(a)) * rng.randf_range(2.5, 6.0), 0.5)
				pools.append({"p": mp, "r": 2.1, "t": -1.6, "dps": 9.0 * (1.15 + (stage.n - 1) * 0.045), "el": D.ACID, "tick": 0.0, "foe": true, "life": 8.0})
				fx.telegraph(v3(mp), 2.1, Color(0.7, 1.0, 0.2), 1.6)


## A shut gate pushes a body back to the side it stands on.
func _gate_push(p: Vector2, r: float) -> Vector2:
	for g: Dictionary in gates:
		if g.shut and absf(p.y - float(g.z)) < r:
			p.y = float(g.z) + r * (1.0 if p.y >= float(g.z) else -1.0)
	return p


func _clock(sec: float) -> String:
	return "%d:%02d" % [int(sec) / 60, int(sec) % 60]


# ------------------------------------------------------------------ cards: twice a stage, one of three
func _card_due() -> bool:
	if over or dead or step_i >= steps.size() or steps[step_i].t == "fork" or opt.get("mode", "") == "range":
		return false
	if stage.mission == "endless":
		return time >= 35.0 * (picks + 1)
	return picks < 2 and (stats.kills >= [40, 128][picks] or time >= [30.0, 75.0][picks])


func _offer_cards() -> void:
	picks += 1
	var pool: Array = []
	for cc: Dictionary in D.CARDS:
		if cc.stack or not (cc.id in cards):
			pool.append(cc)
	var three: Array = []
	while three.size() < 3 and not pool.is_empty():
		three.append(pool.pop_at(rng.randi() % pool.size()))
	if (auto and not hand_cards) or auto_cards:
		_take_card(three[0].id)
		return
	paused = true
	var layer := CanvasLayer.new()
	layer.layer = 30
	add_child(layer)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(dim)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(c)
	var v := Kit.vbox(22)
	v.custom_minimum_size = Vector2(900, 0)
	c.add_child(v)
	v.add_child(Kit.outline(Kit.label(T.t("CHỌN MỘT THẺ", "PICK A CARD"), 96, Kit.GOLD, "title", HORIZONTAL_ALIGNMENT_CENTER), 12))
	v.add_child(Kit.label(T.t("Giữ tới hết ải", "Yours until the stage ends"), 30, Kit.DIM, "body", HORIZONTAL_ALIGNMENT_CENTER))
	for i in three.size():
		var cd: Dictionary = three[i]
		var b := Kit.button("", "dark", 24, Vector2(0, 220))
		var h := Kit.hbox(24)
		h.set_anchors_preset(Control.PRESET_FULL_RECT)
		h.offset_left = 30
		h.offset_right = -30
		h.offset_top = 10
		h.offset_bottom = -20
		h.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var art: String = cd.art
		var pic: Control
		if art.begins_with("el"):
			pic = Glyph.make("el", int(art.substr(2)), 120)
		elif art.begins_with("form"):
			pic = Glyph.make("form", int(art.substr(4)), 120, Kit.TEXT)
		elif art == "star":
			pic = Glyph.make("star", 0, 120, Kit.GOLD)
		elif art == "bolt":
			pic = Glyph.make("play", 0, 120, Kit.AMBER)
		else:
			pic = Kit.pic("ico_medkit", Vector2(120, 120))
		pic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		h.add_child(pic)
		var tv := Kit.vbox(0)
		tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tv.alignment = BoxContainer.ALIGNMENT_CENTER
		tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tv.add_child(Kit.label(T.d(cd).to_upper(), 52, Kit.GOLD, "title"))
		var ds := Kit.label(T.d(cd, "d"), 32, Kit.TEXT, "body")
		ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tv.add_child(ds)
		h.add_child(tv)
		b.add_child(h)
		b.name = "card%d" % i
		b.pressed.connect(func(): _card_answer.emit(cd.id))
		v.add_child(b)
		Kit.rise(b, 0.08 + 0.08 * i, 90.0)
	Sfx.play("star", -2.0)
	var id: String = await _card_answer
	layer.queue_free()
	_take_card(id)
	invuln = maxf(invuln, 1.0)
	paused = false


func _take_card(id: String) -> void:
	cards.append(id)
	match id:
		"rate":
			c_rate *= 1.18
		"dmg":
			c_dmg *= 1.18
		"reload":
			c_reload *= 0.65
		"swap":
			swap_cd_max = maxf(1.0, swap_cd_max - 0.6)
		"react":
			react_mult *= 1.3
		"mark":
			mark_time += 2.0
		"hp":
			max_hp *= 1.25
			heal(max_hp * 0.25)
		"speed":
			hdef.spd *= 1.1
		"med":
			c_med *= 3.0
		"scrap":
			c_scrap *= 1.4
		"ult":
			ult_need = maxi(4, ult_need - 3)
		"wave":
			c_wave = true
		"leech":
			c_leech = true
		"hunter":
			n_elite *= 1.25
	fx.ring(v3(hpos), 2.2, Kit.GOLD, 0.4)
	fx.text.emit(v3(hpos) + Vector3(0, 2.8, 0), T.d(D.card(id)).to_upper(), Kit.GOLD, 46)
	Sfx.play("levelup", -2.0)


func _mission_tick(dt: float) -> void:
	if over or dead or step_i >= steps.size():
		return
	var s: Dictionary = steps[step_i]
	step_t += dt
	var inside := goal_pos != Vector2.INF and hpos.distance_to(goal_pos) < goal_r
	match s.t:
		"fork":
			objective = T.t("Chọn lối: trái êm, phải dữ (gấp đôi bản vẽ)", "Pick a way: calm left, wild right (double blueprints)")
			progress = clampf(step_t / 16.0, 0.0, 1.0)
			for k in 2:
				if hpos.distance_to(fork[k]) < 1.8:
					_take_fork(k)
					return
			if step_t > 16.0:
				_take_fork(0)
				return
		"range":
			# the firing range: targets that stand still and hit for nothing, for as long as you like
			objective = T.t("Bãi thử súng · bấm tạm dừng để rời", "Firing range · pause to leave")
			progress = 0.0
			var standing := 0
			for z in zeds:
				if z.state != 3:
					standing += 1
			if standing < 7 and step_t > 0.6:
				step_t = 0.0
				var pool2: Array = ["walker", "walker_f", "runner", "dragger", "bloater", "riot"]
				var kind2: String = pool2[rng.randi() % pool2.size()]
				if not Arena.has_model(D.ZEDS[kind2].model):
					kind2 = "walker"
				var dz := _spawn(kind2, arena.resolve(Vector2(rng.randf_range(-5.0, 5.0), hpos.y - rng.randf_range(5.0, 11.0)), 0.5), rng.randf() < 0.2)
				dz.spd = 0.0
				dz.dmg = 0.0
		"hunt":
			objective = T.t("Hạ kẻ mang đồ trước khi nó thoát  %d/3  (lọt %d/3)", "Bring the carriers down before they get away  %d/3  (lost %d/3)") % [hunt_got, hunt_lost]
			progress = hunt_got / 3.0
			if hunt_got >= 3:
				_next()
				return
			if hunt_lost >= 3:
				finish(false)
				return
			var out := false
			for z in zeds:
				if z.courier and z.state != 3:
					out = true
					goal_pos = z.pos
					goal_r = 1.2
			hunt_wait -= dt
			if not out and hunt_wait <= 0.0:
				# with little road left ahead, the next one breaks out behind the hero and runs back down it
				var back := hpos.y < arena.z_top + 45.0
				var cz := _spawn("runner", arena.resolve(Vector2(rng.randf_range(-2.5, 2.5), hpos.y + (13.0 if back else -13.0)), 0.5))
				cz.courier = true
				cz.run_dir = 1.0 if back else -1.0
				cz.max_hp *= 10.0
				cz.hp = cz.max_hp
				cz.spd = 2.9
				var ck: float = cz.rig.scale.x
				var mark := Sprite3D.new()
				mark.texture = Kit.tex("ico_chest")
				mark.pixel_size = 0.006 / ck
				mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				mark.shaded = false
				mark.no_depth_test = true
				mark.position = Vector3(0, 2.5 / ck * SC, 0)
				cz.rig.add_child(mark)
				fx.text.emit(v3(cz.pos) + Vector3(0, 3.4, 0), T.t("KẺ MANG ĐỒ!", "A CARRIER!"), Kit.GOLD, 44)
			_goal_ring.visible = goal_pos != Vector2.INF
			if _goal_ring.visible:
				_goal_ring.position = v3(goal_pos) + Vector3(0, 0.08, 0)
				_goal_ring.scale = Vector3(goal_r, 1.0, goal_r)
		"endless":
			wave_lv = int(time / 30.0)
			e_hp = pow(1.17, wave_lv)
			e_dmg = 1.0 + wave_lv * 0.1
			objective = T.t("Vô tận · đợt %d · %s", "Endless · wave %d · %s") % [wave_lv + 1, _clock(time)]
			progress = fmod(time, 30.0) / 30.0
			if time >= boss_at and (boss == null or boss.state == 3):
				boss_at = time + 100.0
				n_boss += 1
				var own_boss := Arena.has_model("alpha_deathless")
				var bz := _spawn("deathless" if own_boss else (["brute", "butcher", "colossus"][(n_boss - 1) % 3] if Arena.has_model("alpha_butcher") else ("colossus" if n_boss % 3 == 0 else "brute")), Vector2(0, hpos.y - 15.0), true, false, false)
				if own_boss:
					bz.learned = ["bars", "spikes", "cloud", "blaze"].slice(0, mini(n_boss - 1, 4))
				bz.elite = true
				fx.text.emit(v3(bz.pos) + Vector3(0, 5, 0), T.d(bz.def).to_upper() + (T.t(" · LẦN %d", " · RETURN %d") % n_boss if own_boss and n_boss > 1 else ""), Kit.RED, 72)
		"kills":
			objective = T.t("Diệt zombie  %d/%d", "Kill the infected  %d/%d") % [mini(step_kills, s.n), s.n]
			progress = float(step_kills) / s.n
			if step_kills >= s.n:
				_next()
		"pump":
			# fuel flows while the hero stands by; everything that reaches the tanker tears at it
			if inside:
				s.acc = float(s.get("acc", 0.0)) + dt
			var tp: Vector2 = s.p + Vector2(3.4, -1.0)
			var at := 0
			for z in zeds:
				if z.state != 3 and not z.ally and absf(z.pos.x - tp.x) < 3.0 and absf(z.pos.y - tp.y) < 6.0:
					at += 1
			tank_hp -= dt * 0.3 * mini(at, 6)
			objective = T.t("Giữ xe bồn lúc bơm · xe còn %d%%", "Guard the tanker while it fills · tanker %d%%") % int(maxf(tank_hp, 0.0))
			progress = float(s.get("acc", 0.0)) / s.time
			if tank_hp <= 0.0:
				fx.explosion(v3(tp), 7.0)
				Sfx.play("boom", 3.0)
				fx.text.emit(v3(tp) + Vector3(0, 4, 0), T.t("XE BỒN NỔ!", "THE TANKER BLEW!"), Kit.RED, 64)
				hurt_hero(9999.0, tp)
			elif progress >= 1.0:
				fx.pickup(v3(goal_pos), Kit.GOLD)
				Sfx.play("pickup", 0.0)
				_next()
		"nests":
			var left := 0
			var nd := 1e9
			goal_pos = Vector2.INF
			for b: Dictionary in barrels:
				if b.has("nest") and b.hp > 0.0:
					left += 1
					if b.p.distance_to(hpos) < nd:
						nd = b.p.distance_to(hpos)
						goal_pos = b.p
			goal_r = 7.0
			objective = T.t("Đốt ổ kén  %d/%d", "Burn the nests  %d/%d") % [int(s.n) - left, int(s.n)]
			progress = float(int(s.n) - left) / float(s.n)
			_goal_ring.visible = goal_pos != Vector2.INF
			if _goal_ring.visible:
				_goal_ring.position = v3(goal_pos) + Vector3(0, 0.08, 0)
				_goal_ring.scale = Vector3(2.2, 1.0, 2.2)
			if left == 0:
				_next()
		"zone":
			if inside or s.get("free", false):
				s.acc = float(s.get("acc", 0.0)) + dt
			objective = T.d(s)
			if s.get("free", false):
				objective += "  %ds" % int(ceilf(maxf(0.0, float(s.time) - float(s.get("acc", 0.0)))))
			if s.has("limit_all"):
				# the cores of the reactor: all three before the clock runs out
				core_t += dt
				var cl: float = float(s.limit_all) - core_t
				objective += "  %ds" % int(maxf(0.0, cl))
				if cl <= 0.0:
					fx.explosion(v3(hpos), 6.0, D.EL_COL[D.ELEC])
					hurt_hero(9999.0, hpos + Vector2(0, -1))
			progress = float(s.get("acc", 0.0)) / s.time
			if progress >= 1.0:
				if s.get("npc", false) and survivor:
					survivor.play("cheer", 0.2)
				fx.pickup(v3(goal_pos), Kit.GOLD)
				Sfx.play("pickup", 0.0)
				_next()
		"reach":
			objective = T.d(s)
			progress = 1.0 - clampf(hpos.distance_to(goal_pos) / 90.0, 0.0, 1.0)
			if s.has("limit"):
				var left: float = s.limit - step_t
				objective += "  %ds" % int(maxf(0.0, left))
				if left <= 0.0:
					fx.explosion(v3(hpos), 5.0)
					hurt_hero(9999.0, hpos + Vector2(0, -1))
			if survivor:
				var sp := Vector2(survivor.position.x, survivor.position.z)
				var want := hpos + Vector2(1.2, 1.4)
				if sp.distance_to(want) > 0.4:
					sp = sp.move_toward(want, dt * 5.2)
					survivor.rotation.y = atan2(want.x - sp.x, want.y - sp.y)
					survivor.play("run", 0.2, 1.1)
				else:
					survivor.play("idle", 0.2)
				survivor.position = v3(sp)
			if inside:
				_next()
		"flee":
			objective = T.t("Chạy tới điểm đón!", "Run to the pickup!")
			progress = 1.0 - clampf((hpos.y - goal_pos.y) / absf(arena.z_top), 0.0, 1.0)
			wall_z -= dt * (2.9 + stage.region * 0.15)
			wall_z = minf(wall_z, hpos.y + 13.0)
			if rng.randf() < dt * 9.0:
				var zx := rng.randf_range(-arena.half_w, arena.half_w)
				fx.puff(Fx.K.SMOKE, Vector3(zx, 0.8, wall_z), Vector3(0, 0.6, -1), 1.5, 3.2, 1.2, Color(0.35, 0.5, 0.12, 0.6), 0.0)
			if hpos.y > wall_z - 1.0:
				hurt_hero(max_hp * 0.25, Vector2(hpos.x, wall_z))
				invuln = maxf(invuln, 1.0)    # a moment to break away before the wall bites again
			if inside:
				_next()
		"escort":
			var near := absf(hpos.y - truck_z) < 6.5
			if near:
				truck_z -= dt * 2.1
				truck.position.z = truck_z
				if rng.randf() < dt * 6.0:
					fx.puff(Fx.K.SMOKE, Vector3(rng.randf_range(-0.8, 0.8), 0.3, truck_z + 3.4), Vector3(0, 0.8, 1.5), 0.5, 1.5, 0.7, Color(0.3, 0.3, 0.3, 0.45), 0.0)
			objective = T.t("Hộ tống xe (đứng gần để xe chạy)", "Escort the truck (stay close)")
			progress = clampf((arena.z_bot - 12.0 - truck_z) / (arena.z_bot - 12.0 - s.to), 0.0, 1.0)
			if truck_z <= s.to:
				_next()
		"boss":
			if boss:
				objective = T.d(boss.def) + (T.t(" · hệ %s", " · %s") % el_name(int(boss.def.el)) if boss.def.has("shift") else "")
				progress = 1.0 - boss.hp / boss.max_hp
				if boss.def.has("twin"):
					# one bar for the two of them
					var sum := 0.0
					for z in zeds:
						if z.state != 3 and z.def.has("twin"):
							sum += z.hp
					progress = 1.0 - sum / (boss.max_hp * 2.0)
					if twin_wait > 0.0:
						objective += "  %ds" % int(ceilf(twin_wait))
			elif step_t > 1.0 and not falling:
				_next()
		"evac":
			var left: float = s.time - step_t
			objective = T.t("Trụ lại chờ trực thăng  %ds", "Hold out for the helicopter  %ds") % int(ceilf(maxf(0.0, left)))
			progress = step_t / s.time
			if heli:
				var k := clampf(step_t / s.time, 0.0, 1.0)
				k = 1.0 - (1.0 - k) * (1.0 - k)
				heli.position = (v3(hpos) + Vector3(0, 30, -40)).lerp(v3(hpos) + Vector3(0, 9.0, -5.0), k)
				heli.rotation.y += dt * 0.25
				if k > 0.5 and rng.randf() < dt * 14.0:
					var a := rng.randf() * TAU
					fx.puff(Fx.K.SMOKE, v3(hpos) + Vector3(cos(a) * 4.0, 0.2, sin(a) * 4.0 - 4.0), Vector3(cos(a), 0.1, sin(a)) * 4.0, 0.8, 2.4, 0.7, Color(0.75, 0.7, 0.6, 0.3), 0.0)
			if left <= 0.0:
				_next()
	# steady stream of infected; the rate follows the step
	if s.t != "boss" or boss == null or true:
		spawn_t -= dt
		var want := int((8.0 + stage.index * 1.3 + stage.region * 2.0 + minf(time * 0.06, 7.0)) * float(s.get("rate", 1.0)) * r_rate * CROWD)
		if s.t == "endless":
			want += wave_lv * 3
		if s.t == "boss":
			want = 5 if stage.mission == "alpha" else 12
		want = mini(want, int(CROWD_MAX * _ease))
		var alive := _coming.size()
		for z in zeds:
			if z.state != 3 and not z.ally:
				alive += 1
		if spawn_t <= 0.0 and alive < want and float(s.get("rate", 1.0)) > 0.0:
			spawn_t = rng.randf_range(0.8, 1.5) / float(s.get("rate", 1.0))
			# the further below the number, the more come at once, from more than one side
			var short := mini(want - alive, maxi(rng.randi_range(4, 7), (want - alive) / 2))
			while short > 0:
				var pack := mini(short, rng.randi_range(3, 6))
				_wave(pack)
				short -= pack
			if time > carrier_at and stage.n >= 3 and stage.mission != "alpha":
				carrier_at = time + 90.0 if stage.mission == "endless" else 1e9
				_carrier()
	if _goal_ring.visible:
		_goal_ring.rotation.y += dt * 0.6
		(_goal_ring.material_override as StandardMaterial3D).albedo_color.a = 0.55 + 0.35 * sin(time * 5.0)


func _next() -> void:
	step_i += 1
	_enter_step()


func _wave(n: int) -> void:
	var pool: Array = D.REGIONS[stage.region].zeds
	if pool.is_empty():
		pool = D.REGIONS[0].zeds
	var ahead := rng.randf() < (0.75 if stage.mission != "flee" else 0.95)
	var base := Vector2(rng.randf_range(-arena.half_w + 1.0, arena.half_w - 1.0), hpos.y - rng.randf_range(12.0, 16.0) if ahead else hpos.y + rng.randf_range(7.5, 9.0))
	base.y = clampf(base.y, arena.z_top - 1.0, arena.z_bot)
	if base.distance_to(hpos) < 6.5:
		base.y = hpos.y - 13.0
	for i in n:
		var kind := "walker" if rng.randf() < 0.5 else "walker_f"
		var thin := true
		var lv: int = stage.index + stage.region * 3
		var roll := rng.randf()
		var acc := 0.0
		for m: Array in D.REGIONS[stage.region].mix:
			# [kind, first stage of the region it shows in, share, most alive at once]
			if stage.index < int(m[1]) or (stage.mission == "alpha" and int(m[3]) > 0):
				continue
			acc += float(m[2])
			if roll < acc:
				if (int(m[3]) == 0 or _alive_kind(m[0]) < int(m[3])) and not (stage.mission == "flee" and m[0] in ["riot", "armored", "iceshell"]):
					kind = m[0]
					thin = int(m[3]) == 0      # the rare ones stay as strong as they were
				break
		if r_bloat and rng.randf() < 0.3:
			kind = "bloater"
		if not Arena.has_model(D.ZEDS[kind].model):
			kind = "walker"
		var elite: bool = lv >= 2 and rng.randf() < 0.022 / MORE * r_elite and kind != "bloater"
		var at := arena.resolve(base + Vector2(rng.randf_range(-2.2, 2.2), rng.randf_range(-2.2, 2.2)), 0.5)
		if D.ZEDS[kind].has("burrow"):
			var a := rng.randf() * TAU
			at = arena.resolve(hpos + Vector2(cos(a), sin(a)) * rng.randf_range(3.6, 5.6), 0.5)
			fx.telegraph(v3(at), 0.9, Color(0.75, 0.6, 0.4), 1.0)
		_coming.append([kind, at, elite, thin])
		for k in int(D.ZEDS[kind].get("pack", 1)) - 1:
			if _alive_kind(kind) < 24:
				_coming.append([kind, arena.resolve(at + Vector2(rng.randf_range(-1.6, 1.6), rng.randf_range(-1.6, 1.6)), 0.3), false, thin])


func _arrivals() -> void:
	if not _coming.is_empty():
		var c: Array = _coming.pop_front()
		var z := _spawn(c[0], c[1], c[2])
		if c[3] and not c[2]:
			z.dmg *= THIN_DMG


## Real time a frame takes, over two seconds: below about 27 pictures a second the pack shrinks, well above it grows back.
func _watch_speed() -> void:
	var now := Time.get_ticks_usec()
	var ms := minf((now - _ease_at) / 1000.0, 200.0)
	_ease_at = now
	_ease_t = lerpf(_ease_t, ms, 0.02) if _ease_t > 0.0 else 20.0
	if time > 6.0 and Engine.get_process_frames() % 60 == 0:
		if _ease_t > 37.0:
			_ease = maxf(0.5, _ease - 0.1)
			fx.low = true
		elif _ease_t < 24.0:
			_ease = minf(1.0, _ease + 0.05)


func finish(win: bool) -> void:
	if over:
		return
	over = true
	if opt.get("mode", "") == "range":
		G.save()
		get_tree().current_scene.go("shell", "home")
		return
	var n: int = stage.n
	var stars := 0
	if win:
		stars = 1 + (1 if hp >= max_hp * 0.5 else 0) + (1 if stats.reacts >= 10 else 0)
	var mode: String = opt.get("mode", "")
	var first: bool = win and G.s.cleared < n
	match mode:
		"elite":
			first = win and not G.s.elite.has(str(n))
		"night":
			first = win and not G.s.night.has(str(n))
		"daily":
			first = win and not G.daily_done()
		"weekly":
			first = win and not G.weekly_done()
		"endless":
			first = false
	var scrap := int((30 + n * 6 + stats.scrap) * (1.0 if win else 0.5) * (1.0 if first or not win else 0.6) * c_scrap * (1.5 if mode != "" else 1.0) * (1.0 + G.room_v("tower") * 0.01))
	if mode == "endless":
		scrap = int((stats.scrap + time * 1.5) * c_scrap)
	if wild:
		stats.blueprint = stats.blueprint * 2 + (1 if win else 0)
	if first and mode in ["elite", "night", "daily"]:
		stats.blueprint += 3 if mode == "night" else 2
	if first and mode == "weekly":
		stats.core += 2
	var xp := int((20 + n * 5) * (1.0 if win else 0.4) * (1.0 + G.room_v("yard") * 0.01))
	var res := {"win": win, "stage": n, "stars": stars, "scrap": scrap, "xp": xp, "blueprint": stats.blueprint,
		"core": stats.core if win else 0, "kills": stats.kills, "reacts": stats.reacts, "swaps": stats.swaps,
		"good_swaps": stats.good_swaps, "time": time, "first": first, "side": hp >= max_hp * 0.5,
		"mode": mode, "wild": wild, "opt": opt, "cards": cards, "rules": rules}
	if mode == "endless":
		res["best"] = time > float(G.s.best_endless)
		G.s.best_endless = maxf(float(G.s.best_endless), time)
	G.quest_add({"wins": 1 if win else 0, "kills": stats.kills, "reacts": stats.reacts, "good": stats.good_swaps,
		"boss": 1 if win and stage.mission in ["alpha", "elite"] else 0})
	G.add("scrap", scrap)
	G.add("blueprint", res.blueprint)
	G.add("core", res.core)
	var hs: Dictionary = G.hero_state()
	hs.xp += xp
	while hs.lv < 60 and hs.xp >= D.level_cost(hs.lv):
		hs.xp -= D.level_cost(hs.lv)
		hs.lv += 1
		res["level_up"] = hs.lv
	G.s.stats.swaps += stats.swaps
	G.s.stats.time += time
	G.s.stats["plays"] = int(G.s.stats.get("plays", 0)) + 1
	if win and stage.mission == "rescue":
		G.s.rescued["%s%d" % [mode, n]] = true     # one more in the shelter
	if win:
		match mode:
			"":
				G.s.stars[str(n)] = maxi(G.stars(n), stars)
				G.s.cleared = maxi(G.s.cleared, n)
				res["unlocked"] = G.unlock_by_progress()
			"elite":
				G.s.elite[str(n)] = true
			"night":
				G.s.night[str(n)] = true
			"daily":
				G.s.daily = {"day": G.today(), "done": true}
			"weekly":
				G.s.weekly = {"week": G.week(), "done": true}
		_won = true
		hud.leave()
		_clear_field()
		for i in (16 if fx.low else 34):      # gold falls round him
			var a := randf() * TAU
			fx.puff(Fx.K.SHARD, v3(hpos) + Vector3(0, 0.6, 0), Vector3(cos(a) * randf_range(1.0, 4.5), randf_range(6.0, 11.0), sin(a) * randf_range(1.0, 4.5)), 0.16, 0.12, randf_range(1.4, 2.6), [Kit.GOLD, Kit.AMBER, Color(1, 0.95, 0.75)][i % 3], 0.2, false, 9.0, 0.6, NAN, randf_range(-9, 9))
		_slow = maxf(_slow, 0.35)
		fx.wave(v3(hpos), 5.0, Kit.GOLD, 0.9)
		buzz(180, 0.8)
		if not dead:
			hero.hold.want = 0.0
			create_tween().tween_method(func(a: float):
				hface = a
				hero.rotation.y = a, wrapf(hface, -PI, PI), 0.35, 0.5).set_trans(Tween.TRANS_SINE)      # round to the camera
			hero.play("victory", 0.2, 1.0, true)
	else:
		G.s.stats.lost[str(n)] = int(G.s.stats.lost.get(str(n), 0)) + 1
	G.save()
	Sfx.play("win" if win else "lose", 0.0)
	get_tree().create_timer(2.0 if win else 0.4, true, false, true).timeout.connect(func(): done.emit(res))


# ------------------------------------------------------------------ frame
func v3(p: Vector2) -> Vector3:
	return Vector3(p.x, arena.ground(p) if arena and arena.open else 0.0, p.y)


## what leaves the muzzle besides the flash, gun by gun
func _gun_flash(d: Dictionary, m: Vector3, dir: Vector3, col: Color) -> void:
	match d.id:
		"shotgun":
			for k in (2 if fx.low else 4):
				fx.puff(Fx.K.SMOKE, m + dir * 0.4, dir.rotated(Vector3.UP, randf_range(-0.5, 0.5)) * randf_range(2.0, 5.0) + Vector3(0, 0.5, 0), 0.35, 1.3, 0.45, Color(0.85, 0.82, 0.75, 0.34), 0.0, false, 0.0, 3.0)
			fx.sparks(m + dir * 0.3, dir, 7, 0.6, Color(1.0, 0.85, 0.5), 16.0)
			fx.puff(Fx.K.RING, m + dir * 0.6 + Vector3(0, -1.1, 0), Vector3.ZERO, 0.5, 2.0, 0.16, col, 1.0, true)
			fx.light(m, col, 3.2, 0.1, 8.0)
		"minigun":
			fx.puff(Fx.K.STAR, m + dir * 0.25, Vector3.ZERO, 1.0, 1.5, 0.045, Color(1.0, 0.95, 0.7))
			fx.sparks(m + dir * 0.3, dir, 1, 0.25, Color(1.0, 0.9, 0.55), 14.0)
			if alt % 2 == 0:
				fx.light(m, Color(1.0, 0.85, 0.5), 2.4, 0.06, 6.0)
			if alt % 5 == 0:
				fx.puff(Fx.K.SMOKE, m, Vector3(0, 1.6, 0), 0.25, 0.9, 0.6, Color(0.7, 0.7, 0.7, 0.3), 0.0)
			fx.shake = maxf(fx.shake, 0.07)
		"sniper":
			fx.bolt(m, m + dir * float(d.range), col, 0.06, 0.45, 0.0)      # the path of the round hangs in the air
			fx.puff(Fx.K.RING, m + dir * 0.5, Vector3.ZERO, 0.4, 1.8, 0.18, Color(1, 1, 1, 0.8))
			fx.light(m, col, 3.6, 0.12, 9.0)
		"rifle":
			fx.puff(Fx.K.STAR, m + dir * 0.3, Vector3.ZERO, 0.9, 1.4, 0.05, Color(1.0, 0.95, 0.8))
			fx.sparks(m + dir * 0.3, dir, 2, 0.3, col, 14.0)
		"smg":
			fx.sparks(m + dir * 0.25, dir, 1, 0.45, col, 10.0)
		"nailgun":
			fx.sparks(m + dir * 0.2, dir, 2, 0.5, Color(0.9, 0.95, 1.0), 9.0)
		"sawgun":
			fx.sparks(m + dir * 0.3, dir, 6, 0.9, Color(1.0, 0.8, 0.4), 9.0)
			fx.puff(Fx.K.RING, m + dir * 0.4, Vector3.ZERO, 0.3, 1.2, 0.14, col)
		"bow":
			fx.puff(Fx.K.STREAK, m + dir * 0.6, dir * 3.0, 0.9, 1.4, 0.09, Color(1, 1, 1, 0.7), 1.0, true, 0.0, 0.0, atan2(-dir.z, dir.x), 0.0, 1.5)


## A wall took a shot. It shows what it lost; when that piece gives way it goes up in a blast.
func _wall_hit(a: Vector2, b: Vector2, amount: float) -> void:
	var got := arena.shot_hit(a, b, amount)
	if got == 0:
		return
	var p3 := v3(b) + Vector3(0, 1.1, 0)
	if got == 2:
		walls_broken += 1
		fx.explosion(p3, 2.4)
		fx.shake = maxf(fx.shake, 0.4)
		Sfx.play("boom", -3.0, 1.0, 0.1)
		Sfx.play("wall_break", -2.0, 1.0, 0.1)
		fx.number.emit(p3 + Vector3(0, 0.8, 0), amount, Color(0.93, 0.9, 0.82), 2)
		_hitstop(0.04)
	else:
		Sfx.play("bullet_wall", -11.0, 1.0, 0.07)
		_wall_num += amount
		if time - _wall_at > 0.16:
			_wall_at = time
			fx.number.emit(p3 + Vector3(randf_range(-0.3, 0.3), 0.4, 0), _wall_num, Color(0.82, 0.8, 0.74), 0)
			fx.puff(Fx.K.SMOKE, p3, Vector3(0, 0.8, 0), 0.3, 0.9, 0.4, Color(0.7, 0.66, 0.58, 0.4), 0.0)
			_wall_num = 0.0


## the fight holds its breath for a moment; never twice within a short while
func _hitstop(sec: float) -> void:
	if time - _stop_at > 0.6:
		_stop = sec
		_stop_at = time


func _exit_tree() -> void:
	Sfx.ambience("")


## a direction on the ground as a 3D vector (v3 is for places: it adds the height of the ground)
func d3(v: Vector2) -> Vector3:
	return Vector3(v.x, 0.0, v.y)


func _process(delta: float) -> void:
	if paused:
		return
	_raw = delta
	var dt := minf(delta, 0.05)
	if _stop > 0.0:
		_stop -= delta
		dt *= 0.06
	if _slow > 0.0:
		_slow -= delta
		dt *= 0.25
	time += dt
	if not over:
		_hero(dt)
	arena.tick(dt, hpos)
	_zeds(dt)
	_shots(dt)
	_pools(dt)
	_things(dt)
	_pickups(dt)
	_mission_tick(dt)
	if _card_due():
		_offer_cards()
	if not over:
		_region_rule(dt)
	if not _rules_told and time > 0.9:
		_rules_told = true
		for i in rules.size():
			fx.text.emit(v3(hpos) + Vector3(0, 3.0 + i * 0.9, -1.0), T.d(D.rule(rules[i])), Kit.RED, 42)
	if not over:
		_arrivals()
	_watch_speed()
	_camera(1.0 - exp(-7.0 * delta))
	_marks(delta)
	fx.hero = v3(hpos)


var _cam_focus := Vector3.ZERO


func _camera(k: float) -> void:
	var lead := -3.4
	var kx := 1.0 if arena.open else 0.62      # on an open map the camera stays over the hero
	var view: float = trial.get("view", VIEW_W)
	var far := 1.0
	var f := Vector3(hpos.x * kx, v3(hpos).y, hpos.y + lead)
	if boss and boss.state != 3:
		# a boss fight frames both of them, wherever the boss stands, and never loses the hero
		f.z = clampf((hpos.y + boss.pos.y) * 0.5 - 0.6, hpos.y - 7.5, hpos.y + 6.0)
		# across the screen both must fit whole: the picture moves over first, then it widens
		var wide := maxf(1.6, boss.r * 1.5 + 0.6)
		var x0 := minf(hpos.x - 2.2, boss.pos.x - wide)
		var x1 := maxf(hpos.x + 2.2, boss.pos.x + wide)
		if arena.open:
			f.x = clampf((x0 + x1) * 0.5, hpos.x - view * 0.62, hpos.x + view * 0.62)
			far = clampf((x1 - x0) / view, 1.0, 1.5)
		else:
			f.x = clampf((hpos.x + boss.pos.x) * 0.5, hpos.x - 2.2, hpos.x + 2.2) * kx
	if _won:      # the hero stands large in the upper half, the result comes up below
		f.x = hpos.x
		f.z = v3(hpos).z + 1.1
		far = 0.46
	_cam_focus = _cam_focus.lerp(f, k)
	_zoom = lerpf(_zoom, far, minf(1.0, k * 0.5))
	var dist := view * _zoom / (2.0 * tan(deg_to_rad(cam.fov * 0.5)))
	var pr := deg_to_rad(float(trial.get("pitch", PITCH)))
	var sh := Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * fx.shake * fx.shake * 0.35
	cam.position = _cam_focus + Vector3(0, sin(pr), cos(pr)) * dist + sh
	cam.rotation = Vector3(-pr, 0, 0)


# a simple pilot for unattended tests: keeps its distance, walks to the goal, swaps on marks
func _pilot() -> Vector2:
	var mv := Vector2.ZERO
	var near := _nearest_enemy(hpos, 5.0)
	# close enough is not enough when something stands between: the walk goes on until the goal is in sight
	var hidden: bool = arena.open and goal_pos != Vector2.INF and hpos.distance_to(goal_pos) > 1.8 \
			and arena.blocked(hpos, goal_pos + (hpos - goal_pos).normalized() * 1.3)
	if goal_pos != Vector2.INF and (hpos.distance_to(goal_pos) > goal_r * 0.6 or hidden):
		mv = arena.way(hpos, goal_pos) if arena.open else (goal_pos - hpos).normalized()
	elif truck:
		mv = Vector2(2.6 - hpos.x, truck_z + 1.5 - hpos.y).limit_length(1.0)
	if near and (gun().def.kind != "melee" or hp < max_hp * 0.4) and (goal_pos == Vector2.INF or near.pos.distance_to(hpos) < 2.4):
		mv = (mv * 0.5 + (hpos - near.pos).normalized()).normalized()
	if gun().def.kind == "melee":
		# a blade in hand: the scripted walk goes to them instead of backing off
		var prey := _nearest_enemy(hpos, 14.0)
		if prey and prey.pos.distance_to(hpos) > 1.6 and hp >= max_hp * 0.4:
			mv = arena.way(hpos, prey.pos) if arena.open else (prey.pos - hpos).normalized()
	for q: Dictionary in pools:
		if q.get("foe", false) and hpos.distance_to(q.p) < q.r + 0.8:
			mv = (hpos - q.p).normalized()
	if step_i < steps.size() and steps[step_i].t == "fork" and fork.size() == 2:
		mv = (fork[1 if opt.get("wild", false) else 0] - hpos).normalized()
	if hp < max_hp * 0.6:
		for q: Dictionary in pickups:
			if q.k == "medkit" and hpos.distance_to(q.p) < 14.0:
				mv = (q.p - hpos).normalized()
	var steel: bool = gun().def.kind == "melee" and hp >= max_hp * 0.4
	for q: Dictionary in pools:
		if q.get("foe", false) and hpos.distance_to(q.p) < q.r + 0.8:
			steel = false      # out of the acid first
	if steel and boss and boss.state != 3 and hpos.distance_to(boss.pos) < 14.0:
		mv = (boss.pos - hpos).normalized() if hpos.distance_to(boss.pos) > boss.r + 1.6 else Vector2.ZERO
	elif boss and boss.state != 3 and (gun().def.kind != "melee" or hp < max_hp * 0.4) and hpos.distance_to(boss.pos) < boss.r + 3.6:
		mv = (mv * 0.3 + (hpos - boss.pos).normalized()).normalized()
	if boss and boss.state == 5 and boss.move in ["slam", "charge", "rush"]:
		var away := hpos - (boss.move_p if boss.move == "slam" else boss.pos)
		if away.length() < 0.3:
			away = hpos - boss.pos
		mv = Vector2(away.y, -away.x).normalized() if boss.move != "slam" else away.normalized()
	if boss and boss.state != 3 and boss.move in ["rear", "dive"]:      # out of the lane, to the side it already leans to
		var side := Vector2(-boss.lane.y, boss.lane.x)
		mv = side if (hpos - boss.pos).dot(side) >= 0.0 else -side
	# blades never run dry, so with one in hand it swaps for the element the boss fears, or on two marks
	var steel_swap: bool = gun().def.kind == "melee" and (marked_count() >= 2 or (boss != null and boss.weak >= 0 and boss.weak != gun().el and gun_other_el() == boss.weak))
	if swap_cd <= 0.0 and (steel_swap or marked_count() >= 3 or gun().ammo <= 0 or ult >= ult_need):
		swap()
	return mv
