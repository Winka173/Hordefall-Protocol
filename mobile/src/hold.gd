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
	"sword": {"hold": "rifle", "grip": Vector3(0, 0.0, -0.43), "fore": Vector3(0, 0.0, -0.31), "blade": true, "guard": "walk_sword", "scale": 1.15, "stretch": 1.25},
	"katana": {"hold": "rifle", "grip": Vector3(0, 0.0, -0.50), "fore": Vector3(0, 0.0, -0.37), "blade": true, "guard": "walk_sword", "scale": 1.1, "stretch": 1.25},
	"knives": {"hold": "dual", "grip": Vector3(0, 0.0, -0.12), "blade": true, "guard": "idle", "scale": 1.2, "stretch": 1.3},
	"axe": {"hold": "rifle", "grip": Vector3(0, 0.0, -0.48), "fore": Vector3(0, 0.0, -0.16), "blade": true, "guard": "walk_sword"},
	"spear": {"hold": "rifle", "grip": Vector3(0, 0.0, -0.45), "fore": Vector3(0, 0.0, -0.18), "blade": true, "guard": "walk_sword"},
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

## how much of a slash clip each bone takes during a cut
const UPPER := {"Spine": 0.5, "Chest": 0.7, "UpperChest": 0.85, "RightShoulder": 1.0, "RightUpperArm": 1.0, "RightLowerArm": 1.0, "RightHand": 1.0,
	"LeftShoulder": 1.0, "LeftUpperArm": 1.0, "LeftLowerArm": 1.0, "LeftHand": 1.0}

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
var _sw_anim: Animation        # the slash clip a cut borrows its upper body from
var _sw_t := 0.0
var _sw_mirror := false
var guard: Animation           # the clip whose arms a blade is carried with (set by Rig.equip)
var _guard_t := 0.0
var _sw_len := 0.0
var _sw := 0.0                 # how far the cut owns the upper body
var _sw_q := {}                # bone -> rotation easing towards the clip
static var _win := {}          # clip -> [time of the strike, {bone name: track}]


func setup(sk: Skeleton3D, hero_height: float) -> void:
	for n in ["UpperChest", "Chest", "Spine", "Head", "RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand",
			"LeftShoulder", "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightMiddleDistalEnd", "LeftMiddleDistalEnd"]:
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
	_sw_q.clear()


## A cut with a blade: for `dur` seconds the strike of a slash clip owns spine and arms, the legs keep their clip.
func swing(a: Animation, dur: float, mirror := false) -> void:
	if a == null:
		return
	if mirror != _sw_mirror:
		_sw_q.clear()
	_sw_mirror = mirror
	_sw_anim = a
	_sw_t = 0.0
	_sw_len = maxf(0.08, dur)


## The pose of a clip with left and right changed over, for the bones of UPPER: {bone name: local rotation}. Each
## bone takes the turn its partner makes away from rest, seen in a mirror, so it does not matter how the rig's
## left and right bones are laid out.
func _mirror_pose(sk: Skeleton3D, a: Animation, tr: Dictionary, ct: float) -> Dictionary:
	var memo := {}
	var mm := {}
	var out := {}
	for bn: String in UPPER:
		var bi: int = _b.get(bn, -1)
		if bi < 0:
			continue
		var par := sk.get_bone_parent(bi)
		var gp: Basis = _gm(sk, a, tr, ct, par, memo, mm) if par >= 0 else Basis()
		out[bn] = (gp.inverse() * _gm(sk, a, tr, ct, bi, memo, mm)).orthonormalized().get_rotation_quaternion()
	return out


## the basis of a bone in the clip, with the hips at rest
func _fk(sk: Skeleton3D, a: Animation, tr: Dictionary, ct: float, bi: int, memo: Dictionary) -> Basis:
	if memo.has(bi):
		return memo[bi]
	var nm := sk.get_bone_name(bi)
	var par := sk.get_bone_parent(bi)
	var out: Basis
	if par < 0 or nm == "Hips":
		out = sk.get_bone_global_rest(bi).basis.orthonormalized()
	else:
		var loc: Basis = Basis(a.rotation_track_interpolate(tr[nm], ct)) if tr.has(nm) else sk.get_bone_rest(bi).basis.orthonormalized()
		out = _fk(sk, a, tr, ct, par, memo) * loc
	memo[bi] = out
	return out


## the same for the mirrored pose
func _gm(sk: Skeleton3D, a: Animation, tr: Dictionary, ct: float, bi: int, memo: Dictionary, mm: Dictionary) -> Basis:
	if mm.has(bi):
		return mm[bi]
	var nm := sk.get_bone_name(bi)
	var out: Basis = sk.get_bone_global_rest(bi).basis.orthonormalized()
	if sk.get_bone_parent(bi) >= 0 and nm != "Hips":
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


## where the strike sits in a slash clip: the moment arm and chest turn fastest
static func _window(a: Animation) -> Array:
	if _win.has(a):
		return _win[a]
	var tr := {}
	for t in a.get_track_count():
		if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			tr[a.track_get_path(t).get_concatenated_subnames()] = t
	var speeds: Array[float] = []
	var prev := {}
	for i in int(a.length * 30.0) + 1:
		var sum := 0.0
		for b: String in ["RightUpperArm", "RightLowerArm", "UpperChest"]:
			if tr.has(b):
				var q: Quaternion = a.rotation_track_interpolate(tr[b], i / 30.0)
				if prev.has(b):
					sum += (prev[b] as Quaternion).angle_to(q)
				prev[b] = q
		speeds.append(sum)
	var peak := a.length * 0.5
	var best := 0.0
	for i in range(1, speeds.size() - 1):
		var v := speeds[i - 1] + speeds[i] * 2.0 + speeds[i + 1]
		if v > best:
			best = v
			peak = i / 30.0
	_win[a] = [peak, tr]
	return _win[a]


func _process_modification_with_delta(delta: float) -> void:
	var sk := get_skeleton()
	if sk == null or gun_id == "" or not GUN.has(gun_id):
		return
	weight = move_toward(weight, want, delta * 7.0)
	kick = move_toward(kick, 0.0, delta * 1.4)
	var g: Dictionary = GUN[gun_id]
	var st: Dictionary = STANCE[g.hold]
	var bladed: bool = g.has("blade") and guard != null
	if bladed and weight > 0.01:
		# a blade is not aimed like a gun: the arms keep the guard of a sword clip, the legs keep their own clip
		_guard_t = fmod(_guard_t + delta, guard.length)
		var gtr: Dictionary = _window(guard)[1]
		for bn: String in UPPER:
			var bi: int = _b.get(bn, -1)
			if bi >= 0 and gtr.has(bn):
				var gk: float = weight * (0.4 if bn in ["Spine", "Chest", "UpperChest"] else 1.0)
				sk.set_bone_pose_rotation(bi, sk.get_bone_pose_rotation(bi).slerp(guard.rotation_track_interpolate(gtr[bn], _guard_t), gk))
	if _sw_anim != null:
		_sw_t += delta
		var p := _sw_t / _sw_len
		_sw = move_toward(_sw, 1.0 if p < 0.72 else 0.0, delta * (14.0 if p < 0.72 else 9.0))
		if p >= 1.0 and _sw <= 0.0:
			_sw_anim = null
			_sw_q.clear()
		else:
			var win := _window(_sw_anim)
			var peak: float = win[0]
			var ct := lerpf(maxf(0.0, peak - minf(0.24, _sw_len * 0.7)), minf(_sw_anim.length, peak + minf(0.30, _sw_len * 0.9)), clampf(p, 0.0, 1.0))
			var flipped: Dictionary = _mirror_pose(sk, _sw_anim, win[1], ct) if _sw_mirror else {}
			for bn: String in UPPER:
				var bi: int = _b.get(bn, -1)
				if bi < 0 or not (flipped.has(bn) if _sw_mirror else win[1].has(bn)):
					continue
				var q: Quaternion = flipped[bn] if _sw_mirror else _sw_anim.rotation_track_interpolate(win[1][bn], ct)
				var have: Quaternion = (_sw_q.get(bi, q) as Quaternion).slerp(q, minf(1.0, delta * 26.0))
				_sw_q[bi] = have
				sk.set_bone_pose_rotation(bi, sk.get_bone_pose_rotation(bi).slerp(have, _sw * float(UPPER[bn])))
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
			l_t = t * ((g.fore as Vector3) * _gun_sv)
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
			var lb: Basis = hb.basis.orthonormalized() * (_rest_inv["LeftHand" if i == 1 else "RightHand"] as Basis)
			loose = Transform3D(lb, hb.origin - lb * ((g.grip as Vector3) * _gun_sv))
		var t := loose.interpolate_with(held, w)
		t.basis = t.basis * Basis.from_scale(_gun_sv)
		n.transform = t
	if w <= 0.01:
		return
	var fwd := gb * Vector3(0, 0, 1)
	_arm(sk, "Right", r_t, Vector3(-0.5, -1.0, -0.35), fwd if g.hold != "bow" else Vector3(0.4, 0, -1).normalized(), w)
	if has_l:
		var ldir := (fwd + Vector3(-0.55, 0.1, 0)).normalized() if g.hold in ["rifle", "sniper", "launcher", "hip", "nail", "lance", "spray"] else fwd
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
