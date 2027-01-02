class_name Hold
extends SkeletonModifier3D
## How a hero holds each gun. The legs keep their clip; the arms are solved so both hands sit on the
## grips of the gun, and the gun itself is placed by the same numbers, so hands and gun always agree.
## Character space: +Z ahead, +Y up, -X is the hero's right. Distances are for a hero 1.8 m tall.

# stance per kind of hold: where the right hand goes, how the gun is tilted, how the back leans
const STANCE := {
	# two guns, arms out
	"dual": {"r": Vector3(-0.24, 1.33, 0.50), "l": Vector3(0.24, 1.33, 0.50), "pitch": 0.0, "lean": 0.06},
	# butt in the shoulder, cheek on the stock
	"rifle": {"r": Vector3(-0.15, 1.30, 0.20), "pitch": 0.0, "lean": 0.10},
	# long rifle: hand further back, eye behind the scope, deep lean
	"sniper": {"r": Vector3(-0.14, 1.36, 0.12), "pitch": 0.0, "lean": 0.16},
	# tube resting on the shoulder
	"launcher": {"r": Vector3(-0.19, 1.40, 0.16), "pitch": -0.06, "lean": 0.02},
	# hose guns held low at the hip
	"hip": {"r": Vector3(-0.27, 1.00, 0.02), "pitch": -0.04, "lean": -0.04, "yaw": 0.05},
	# heavy gun hung low beside the thigh, left hand on the carry handle, leaning back against its weight
	"heavy": {"r": Vector3(-0.30, 0.90, -0.16), "pitch": -0.05, "lean": -0.10, "yaw": 0.04},
	# bow arm straight out, string hand at the cheek
	"bow": {"l": Vector3(0.05, 1.40, 0.60), "r": Vector3(-0.10, 1.44, 0.06), "pitch": 0.0, "lean": 0.0},
	# power tool at the chest, elbows tucked in, looking over the top of it
	"nail": {"r": Vector3(-0.17, 1.20, 0.24), "pitch": -0.03, "lean": 0.06},
	# carried low across the body like a chainsaw, left hand on the top handle
	"saw": {"r": Vector3(-0.29, 0.98, -0.02), "pitch": -0.03, "lean": -0.06, "yaw": 0.08},
	# long gun clamped under the right arm like a lance, weight forward
	"lance": {"r": Vector3(-0.23, 1.05, -0.08), "pitch": 0.0, "lean": 0.14, "yaw": 0.03},
	# a blade: the hands belong to the clip, these numbers only serve while it is let go
	"blade": {"r": Vector3(-0.22, 1.10, 0.30), "pitch": 0.0, "lean": 0.0},
	# a shaft in both hands, point forward
	"spear": {"r": Vector3(-0.22, 1.08, 0.02), "pitch": 0.03, "lean": 0.12, "yaw": 0.10},
	# sprayer: tank at the ribs, the lance pointed a little down
	"spray": {"r": Vector3(-0.26, 1.00, 0.08), "pitch": -0.11, "lean": 0.02, "yaw": 0.04},
}
# per gun: hold kind, right grip and left support point in the gun's own space (barrel along +Z, origin at its centre)
const GUN := {
	"smg": {"hold": "dual", "grip": Vector3(0, -0.10, -0.03)},
	"shotgun": {"hold": "rifle", "grip": Vector3(0, -0.04, -0.20), "fore": Vector3(0, -0.05, 0.17)},
	"rifle": {"hold": "rifle", "grip": Vector3(0, -0.09, -0.13), "fore": Vector3(0, -0.03, 0.19)},
	"launcher": {"hold": "launcher", "grip": Vector3(0, -0.11, -0.08), "fore": Vector3(0, -0.13, 0.17)},
	"bazooka": {"hold": "launcher", "grip": Vector3(0, -0.10, 0.03), "fore": Vector3(0, -0.03, 0.27)},
	"pistols": {"hold": "dual", "grip": Vector3(0, -0.10, -0.03)},
	"sword": {"hold": "blade", "grip": Vector3(0, 0.0, -0.43), "fore": Vector3(0, 0.0, -0.31), "blade": true, "scale": 1.15, "stretch": 1.25},
	"katana": {"hold": "blade", "grip": Vector3(0, 0.0, -0.50), "fore": Vector3(0, 0.0, -0.37), "blade": true, "scale": 1.1, "stretch": 1.25},
	"knives": {"hold": "dual", "grip": Vector3(0, 0.0, -0.12), "blade": true, "scale": 1.2, "stretch": 1.3},
	"axe": {"hold": "blade", "grip": Vector3(0, 0.0, -0.48), "fore": Vector3(0, 0.0, -0.16), "blade": true},
	"spear": {"hold": "spear", "grip": Vector3(0, 0.0, -0.62), "fore": Vector3(0, 0.0, -0.12)},
	"ricochet": {"hold": "rifle", "grip": Vector3(0, -0.09, -0.13), "fore": Vector3(0, -0.03, 0.19)},
	"sonic": {"hold": "rifle", "grip": Vector3(0, -0.09, -0.30), "fore": Vector3(0, -0.10, 0.02)},
	"mortar": {"hold": "launcher", "grip": Vector3(0, -0.11, -0.08), "fore": Vector3(0, -0.13, 0.17)},
	"cluster": {"hold": "launcher", "grip": Vector3(0, -0.10, 0.03), "fore": Vector3(0, -0.03, 0.27)},
	"laser": {"hold": "rifle", "grip": Vector3(0, -0.09, -0.30), "fore": Vector3(0, -0.10, 0.02)},
	"rocketpod": {"hold": "launcher", "grip": Vector3(0, -0.10, 0.03), "fore": Vector3(0, -0.03, 0.27)},
	"blackhole": {"hold": "hip", "grip": Vector3(0, -0.10, -0.32), "fore": Vector3(0, -0.12, 0.08)},
	"hellfire": {"hold": "launcher", "grip": Vector3(0, -0.10, 0.03), "fore": Vector3(0, -0.03, 0.27)},
	"flamethrower": {"hold": "hip", "grip": Vector3(0, -0.02, -0.42), "fore": Vector3(0, -0.12, 0.06)},
	"sniper": {"hold": "sniper", "grip": Vector3(0, -0.07, -0.30), "fore": Vector3(0, -0.06, 0.10)},
	"tesla": {"hold": "rifle", "grip": Vector3(0, -0.09, -0.30), "fore": Vector3(0, -0.10, 0.02)},
	"cryo": {"hold": "hip", "grip": Vector3(0, -0.10, -0.32), "fore": Vector3(0, -0.12, 0.08)},
	"minigun": {"hold": "heavy", "grip": Vector3(0, 0.02, -0.56), "fore": Vector3(0, 0.24, -0.12)},
	"bow": {"hold": "bow", "grip": Vector3(0, 0.0, 0.0), "string": Vector3(0, 0.0, -0.42)},
	"nailgun": {"hold": "nail", "grip": Vector3(0, -0.09, -0.16), "fore": Vector3(0, -0.03, 0.12)},
	"sawgun": {"hold": "saw", "grip": Vector3(0, -0.02, -0.36), "fore": Vector3(0, 0.16, 0.08)},
	"railgun": {"hold": "lance", "grip": Vector3(0, -0.10, -0.40), "fore": Vector3(0, -0.09, 0.02)},
	"acid": {"hold": "spray", "grip": Vector3(0, -0.12, -0.36), "fore": Vector3(0, -0.05, 0.12)},
}

## The cuts. Each is one strike inside a clip: where it winds up, where the edge passes straight ahead, where it has
## spent itself (seconds), how far the blade is turned in the fist so that its edge leads (degrees), which way it
## sweeps (+1 from the hero's right to the left) and how much it rises on the way. Measured with qa/strike.gd.
const CUTS := {
	"s1": ["triple", 0.20, 0.42, 0.69, 24.0, -1.0, -0.12], "s2": ["triple", 0.97, 1.19, 1.43, 33.0, 1.0, -0.35], "s3": ["triple", 1.69, 1.91, 2.15, 14.0, -1.0, -0.1],
	"down": ["double", 0.12, 0.30, 0.48, 27.0, 1.0, -0.5], "up": ["double", 0.62, 0.80, 0.96, 28.0, -1.0, 0.5],
	"draw": ["ual_attack", 0.24, 0.44, 0.72, 67.0, 1.0, -0.4], "back": ["chop", 0.11, 0.34, 0.58, 53.0, -1.0, 0.0], "rise": ["upslash", 0.12, 0.28, 0.49, -131.0, 1.0, 0.5],
	"fell": ["attack", 0.12, 0.37, 0.67, 79.0, -1.0, -0.5], "reap1": ["reap", 0.12, 0.33, 0.55, 44.0, -1.0, -0.05], "reap2": ["reap", 0.99, 1.16, 1.37, -169.0, 1.0, 0.1],
	"drop": ["judgment", 0.07, 0.29, 0.52, 27.0, -1.0, -0.4], "shove": ["shove", 0.08, 0.33, 0.73, 0.0, 1.0, 0.0],
}
const SPINE := {"Spine": 0.45, "Chest": 0.75, "UpperChest": 1.0}
const ARMS := ["Neck", "Head", "RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand", "LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand"]
const LEGS := ["RightUpperLeg", "RightLowerLeg", "RightFoot", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot"]
const ROLL := 32.0             # how a blade lies in the fist between cuts

var gun_id := ""
var nodes: Array = []          # gun models; two for a dual hold
var weight := 1.0              # 1 holding and aiming, 0 the clip owns the arms (roll, cheer, death)
var want := 1.0
var kick := 0.0                # recoil, set by the shot, fades here
var low := 0.0                 # 1 = muzzle down and relaxed, for the base screens
var aim_pitch := 0.0
var _b := {}
var _len := {}
var _chest_rest := Vector3(0, 1.37, 0)
var _k := 1.0
var _gun_sv := Vector3.ONE     # size of the model in the hands; z is its length
var _rest_inv := {}            # hand bone -> the turn that undoes its rest pose
var planted := true           # standing: a cut takes the legs too; on the move the legs keep running
var _sw_anim: Animation        # the clip of the cut going on
var _sw_cut: Array = []        # its entry in CUTS
var _sw_t := 0.0
var _sw_wind := 0.1            # seconds from the start to the edge passing ahead
var _sw_len := 0.0
var _sw_mirror := false
var _sw := 0.0                 # how far the cut owns the body
var _plant := 1.0
var _sw_from := {}             # bone -> where it was when this cut began, to ease out of
var _sw_now := {}
var _jab := -1.0               # a thrust with both hands on the shaft: its time, or -1
var _jab_wind := 0.1
static var _trk := {}          # clip -> {bone name: rotation track, "y": track of the hips' place}


func setup(sk: Skeleton3D, hero_height: float) -> void:
	for n in ["UpperChest", "Chest", "Spine", "Head", "RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand",
			"LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightMiddleDistalEnd", "LeftMiddleDistalEnd", "Hips", "Neck"] + LEGS:
		_b[n] = sk.find_bone(n)
	for s in ["Right", "Left"]:
		_len[s + "1"] = sk.get_bone_global_rest(_b[s + "UpperArm"]).origin.distance_to(sk.get_bone_global_rest(_b[s + "LowerArm"]).origin)
		_len[s + "2"] = sk.get_bone_global_rest(_b[s + "LowerArm"]).origin.distance_to(sk.get_bone_global_rest(_b[s + "Hand"]).origin)
	_chest_rest = sk.get_bone_global_rest(_b["UpperChest"]).origin
	for n in ["RightHand", "LeftHand"]:
		_rest_inv[n] = sk.get_bone_global_rest(_b[n]).basis.orthonormalized().inverse()
	_k = hero_height / 1.8


func equip(id: String, gun_nodes: Array, gun_scale := 1.0, stretch := 1.0) -> void:
	gun_id = id
	nodes = gun_nodes
	_gun_sv = Vector3(gun_scale, gun_scale, gun_scale * stretch)
	_sw_anim = null
	_sw = 0.0
	_sw_from.clear()
	_sw_now.clear()
	_jab = -1.0


## A cut: the whole strike of a clip, turn of the hips included. The edge passes straight ahead `wind` seconds from now.
func swing(a: Animation, entry: Array, wind: float, dur: float, mirror := false) -> void:
	if a == null:
		return
	_sw_from = _sw_now.duplicate() if _sw > 0.05 else {}
	_sw_mirror = mirror
	_sw_anim = a
	_sw_cut = entry
	_sw_t = 0.0
	_sw_wind = maxf(0.03, wind)
	_sw_len = _sw_wind + clampf(dur - _sw_wind, 0.08, (float(entry[3]) - float(entry[2])) * 1.7)


## a thrust of a weapon held in both hands
func jab(wind: float) -> void:
	_jab = 0.0
	_jab_wind = maxf(0.03, wind)


static func _tracks(a: Animation) -> Dictionary:
	if not _trk.has(a):
		var tr := {}
		for t in a.get_track_count():
			var bn := String(a.track_get_path(t).get_concatenated_subnames())
			if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
				tr[bn] = t
			elif a.track_get_type(t) == Animation.TYPE_POSITION_3D and bn == "Hips":
				tr["y"] = t
		_trk[a] = tr
	return _trk[a]


## Lays the strike over the clip that is playing: hips and chest turn as they do in the strike (that is where a cut
## gets its force), the arms follow, and the legs too when the hero stands.
func _cut(sk: Skeleton3D, delta: float) -> void:
	_sw_t += delta
	var done := _sw_t >= _sw_len
	_sw = move_toward(_sw, 0.0 if done else 1.0, delta * (7.0 if done else 22.0))
	if done and _sw <= 0.0:
		_sw_anim = null
		_sw_now.clear()
		return
	_plant = move_toward(_plant, 1.0 if planted else 0.0, delta * 8.0)
	var ct: float
	if _sw_t < _sw_wind:
		var k := _sw_t / _sw_wind
		ct = lerpf(_sw_cut[1], _sw_cut[2], k * k * 0.4 + k * 0.6)
	else:
		var k := clampf((_sw_t - _sw_wind) / (_sw_len - _sw_wind), 0.0, 1.0)
		ct = lerpf(_sw_cut[2], _sw_cut[3], 1.0 - (1.0 - k) * (1.0 - k))
	var tr := _tracks(_sw_anim)
	var memo := {}
	var mm := {}
	var ease_in := clampf(_sw_t / 0.06, 0.0, 1.0)
	var pose := func(bi: int) -> Basis:
		return _gm(sk, _sw_anim, tr, ct, bi, memo, mm) if _sw_mirror else _fk(sk, _sw_anim, tr, ct, bi, memo)
	# hips: all the way when standing, in part over running legs
	var hi: int = _b["Hips"]
	var hg := sk.get_bone_global_pose(hi)
	hg.basis = Basis(hg.basis.get_rotation_quaternion().slerp((pose.call(hi) as Basis).get_rotation_quaternion(), _sw * lerpf(0.4, 1.0, _plant)))
	if tr.has("y"):
		hg.origin.y = lerpf(hg.origin.y, _sw_anim.position_track_interpolate(tr["y"], ct).y, _sw * _plant)
	sk.set_bone_global_pose(hi, hg)
	for bn: String in SPINE:
		var bi: int = _b[bn]
		var par := sk.get_bone_parent(bi)
		var goal: Basis = pose.call(bi)
		var loc: Basis = (pose.call(par) as Basis).inverse() * goal
		var here := sk.get_bone_global_pose(par).basis.orthonormalized()
		_lay(sk, bi, loc.get_rotation_quaternion().slerp((here.inverse() * goal).orthonormalized().get_rotation_quaternion(), float(SPINE[bn])), _sw, ease_in)
	for bn: String in ARMS:
		var bi: int = _b[bn]
		if bi >= 0:
			_lay(sk, bi, ((pose.call(sk.get_bone_parent(bi)) as Basis).inverse() * (pose.call(bi) as Basis)).orthonormalized().get_rotation_quaternion(), _sw, ease_in)
	if _plant > 0.01:
		for bn: String in LEGS:
			var bi: int = _b[bn]
			if bi >= 0:
				_lay(sk, bi, ((pose.call(sk.get_bone_parent(bi)) as Basis).inverse() * (pose.call(bi) as Basis)).orthonormalized().get_rotation_quaternion(), _sw * _plant, ease_in)


func _lay(sk: Skeleton3D, bi: int, q: Quaternion, w: float, ease_in: float) -> void:
	if _sw_from.has(bi) and ease_in < 1.0:
		q = (_sw_from[bi] as Quaternion).slerp(q, ease_in)      # out of the last cut into this one
	_sw_now[bi] = q
	sk.set_bone_pose_rotation(bi, sk.get_bone_pose_rotation(bi).slerp(q, w))


## the basis of a bone in the clip
func _fk(sk: Skeleton3D, a: Animation, tr: Dictionary, ct: float, bi: int, memo: Dictionary) -> Basis:
	if memo.has(bi):
		return memo[bi]
	var nm := sk.get_bone_name(bi)
	var par := sk.get_bone_parent(bi)
	var out: Basis
	if par < 0 or nm == "Root" or nm == "Armature":
		out = sk.get_bone_global_rest(bi).basis.orthonormalized()
	else:
		var loc: Basis = Basis(a.rotation_track_interpolate(tr[nm], ct)) if tr.has(nm) else sk.get_bone_rest(bi).basis.orthonormalized()
		out = _fk(sk, a, tr, ct, par, memo) * loc
	memo[bi] = out
	return out


## the same with left and right changed over: each bone takes the turn its partner makes away from rest, seen in a
## mirror, so it does not matter how the rig lays out its left and right bones
func _gm(sk: Skeleton3D, a: Animation, tr: Dictionary, ct: float, bi: int, memo: Dictionary, mm: Dictionary) -> Basis:
	if mm.has(bi):
		return mm[bi]
	var nm := sk.get_bone_name(bi)
	var out: Basis = sk.get_bone_global_rest(bi).basis.orthonormalized()
	if tr.has(nm) or nm == "Hips":
		var other := nm
		if nm.begins_with("Left"):
			other = "Right" + nm.substr(4)
		elif nm.begins_with("Right"):
			other = "Left" + nm.substr(5)
		var oi := sk.find_bone(other)
		if oi < 0:
			oi = bi
		out = Basis.FLIP_X * (_fk(sk, a, tr, ct, oi, memo) * sk.get_bone_global_rest(oi).basis.orthonormalized().inverse()) * Basis.FLIP_X * out
	mm[bi] = out
	return out


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or gun_id == "" or not GUN.has(gun_id):
		return
	weight = move_toward(weight, want, delta * 7.0)
	kick = move_toward(kick, 0.0, delta * 1.4)
	var g: Dictionary = GUN[gun_id]
	var st: Dictionary = STANCE[g.hold]
	var bladed: bool = g.has("blade")
	if _sw_anim != null:
		_cut(sk, delta)
	# a blade is not aimed like a gun: whatever clip plays has the arms, and a cut is laid over it
	var w := 0.0 if bladed else weight * (1.0 - _sw)
	# the hands ride on the chest, so breathing and steps of the clip carry through
	var chest := sk.get_bone_global_pose(_b["UpperChest"]).origin
	var base := chest - _chest_rest * 1.0
	base.x *= 0.5
	var pitch: float = st.pitch + aim_pitch - low * 0.55
	var yaw: float = st.get("yaw", 0.0)
	var gb := Basis.from_euler(Vector3(-pitch, yaw, 0.0))
	var back := gb * Vector3(0, 0, -kick * 0.09)
	var drop := Vector3(0, -0.16, 0.02) * low
	var slide := 0.0
	if _jab >= 0.0:
		# drawn back a little, driven out to full reach, then home; the front hand lets the shaft run through it
		_jab += delta
		var out := 0.0
		if _jab < _jab_wind:
			out = lerpf(-0.16, 0.42, pow(_jab / _jab_wind, 1.6))
		else:
			out = 0.42 * (1.0 - smoothstep(0.05, 0.26, _jab - _jab_wind))
		if _jab > _jab_wind + 0.26:
			_jab = -1.0
		slide = out * 0.8
		back += gb * Vector3(0.10 * maxf(0.0, out), 0.10 * maxf(0.0, out), out)
		var si: int = _b["UpperChest"]
		var sp := sk.get_bone_global_pose(si)
		sp.basis = Basis(Vector3.UP, out * 1.1 * w) * Basis(Vector3.RIGHT, out * 0.35 * w) * sp.basis
		sk.set_bone_global_pose(si, sp)
	# lean of the back
	if w > 0.01 and absf(float(st.lean)) > 0.001:
		var ci: int = _b["Spine"]
		var cp := sk.get_bone_global_pose(ci)
		cp.basis = Basis(Vector3.RIGHT, float(st.lean) * w * (1.0 - low)) * cp.basis
		sk.set_bone_global_pose(ci, cp)
	var r_t := Vector3.ZERO
	var l_t := Vector3.ZERO
	var has_l := true
	var xf: Array = []
	match g.hold:
		"dual":
			r_t = base + (st.r as Vector3) * _k + back + drop
			l_t = base + (st.l as Vector3) * _k + back * 0.6 + drop
			xf.append(Transform3D(gb, r_t - gb * ((g.grip as Vector3) * _gun_sv)))
			xf.append(Transform3D(gb, l_t - gb * ((g.grip as Vector3) * _gun_sv)))
		"bow":
			l_t = base + (st.l as Vector3) * _k + drop
			xf.append(Transform3D(gb, l_t - gb * ((g.grip as Vector3) * _gun_sv)))
			r_t = xf[0] * ((g.string as Vector3) * _gun_sv) + Vector3(0, 0, kick * 0.2)
		_:
			r_t = base + (st.r as Vector3) * _k + back + drop
			var t := Transform3D(gb, r_t - gb * ((g.grip as Vector3) * _gun_sv))
			xf.append(t)
			l_t = t * ((g.fore as Vector3) * _gun_sv - Vector3(0, 0, slide))
	# the gun: in the hold when aiming, else it rides in the right hand
	var hand := sk.get_bone_global_pose(_b["LeftHand" if g.hold == "bow" else "RightHand"])
	for i in nodes.size():
		var n: Node3D = nodes[i]
		if not is_instance_valid(n):
			continue
		var held: Transform3D = xf[mini(i, xf.size() - 1)]
		var hb: Transform3D = sk.get_bone_global_pose(_b["LeftHand"]) if i == 1 else hand
		var loose := Transform3D(Basis(), hb.origin)
		if g.has("blade") or _sw > 0.01:
			# a blade follows the turn of the fist, its handle in the palm; so does a gun while the arms shove
			var side := "Left" if i == 1 else "Right"
			var lb: Basis = hb.basis.orthonormalized() * (_rest_inv[side + "Hand"] as Basis)
			var palm := hb.origin
			if g.has("blade"):
				# turned in the fist so that the edge leads the cut, and lying in the palm, not on the wrist
				var roll := ROLL
				if _sw > 0.01 and not _sw_cut.is_empty() and (i == 1) == _sw_mirror:
					roll = rad_to_deg(lerp_angle(deg_to_rad(ROLL), deg_to_rad(float(_sw_cut[4])), _sw))
				lb = lb * Basis(Vector3(0, 0, 1), deg_to_rad(roll if i == 1 else -roll))
				var tip: int = _b[side + "MiddleDistalEnd"]
				if tip >= 0:
					palm = palm.lerp(sk.get_bone_global_pose(tip).origin, 0.45)
			loose = Transform3D(lb, palm - lb * ((g.grip as Vector3) * _gun_sv))
		var t := loose.interpolate_with(held, w)
		t.basis = t.basis * Basis.from_scale(_gun_sv)
		n.transform = t
	if w <= 0.01:
		return
	var fwd := gb * Vector3(0, 0, 1)
	_arm(sk, "Right", r_t, Vector3(-0.5, -1.0, -0.35), fwd if g.hold != "bow" else Vector3(0.4, 0, -1).normalized(), w)
	if has_l:
		var ldir := (fwd + Vector3(-0.55, 0.1, 0)).normalized() if g.hold in ["rifle", "sniper", "launcher", "hip", "nail", "lance", "spray", "spear"] else fwd
		if g.hold in ["heavy", "saw"]:
			ldir = Vector3(-0.8, -0.3, 0.4).normalized()
		_arm(sk, "Left", l_t, Vector3(0.55, -1.0, -0.2), ldir, w)


## two-bone reach: shoulder stays, elbow bends towards the pole, the wrist lands on the target
func _arm(sk: Skeleton3D, side: String, target: Vector3, pole: Vector3, hand_dir: Vector3, w: float) -> void:
	var iu: int = _b[side + "UpperArm"]
	var il: int = _b[side + "LowerArm"]
	var ih: int = _b[side + "Hand"]
	var ie: int = _b[side + "MiddleDistalEnd"]
	var l1: float = _len[side + "1"]
	var l2: float = _len[side + "2"]
	var up := sk.get_bone_global_pose(iu)
	var a := up.origin
	var to := target - a
	var d := clampf(to.length(), 0.06, (l1 + l2) * 0.995)
	var dir := to.normalized()
	var ca := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
	var pp := pole - dir * pole.dot(dir)
	pp = pp.normalized() if pp.length() > 0.001 else Vector3.DOWN
	var elbow := a + dir * (l1 * ca) + pp * (l1 * sqrt(maxf(0.0, 1.0 - ca * ca)))
	var wrist := a + dir * d
	var cur := (sk.get_bone_global_pose(il).origin - a).normalized()
	var q := Quaternion(cur, (elbow - a).normalized())
	up.basis = Basis(Quaternion().slerp(q, w)) * up.basis
	sk.set_bone_global_pose(iu, up)
	var lo := sk.get_bone_global_pose(il)
	cur = (sk.get_bone_global_pose(ih).origin - lo.origin).normalized()
	q = Quaternion(cur, (wrist - lo.origin).normalized())
	lo.basis = Basis(Quaternion().slerp(q, w)) * lo.basis
	sk.set_bone_global_pose(il, lo)
	var h := sk.get_bone_global_pose(ih)
	var hd := (sk.get_bone_global_pose(ie).origin - h.origin) if ie >= 0 else (h.origin - lo.origin)
	if hd.length() > 0.0001:
		q = Quaternion(hd.normalized(), hand_dir.normalized())
		h.basis = Basis(Quaternion().slerp(q, w)) * h.basis
		sk.set_bone_global_pose(ih, h)
