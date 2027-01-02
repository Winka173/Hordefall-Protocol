extends Node
## The same moments of the game every time, at the size of a phone (1080 x 2220), for comparing before and after.
## --tag=before  --only=fight,boss  ->  F:/HordefallAssets/qa/mo_<tag>_<moment>.png, and numbers about the picture.

const SIZE := Vector2i(1080, 2220)
## name: [stage, options, level, game seconds, guns, elements, hero]
const PLAN := {
	"start": [3, {}, 4, 2.2, ["smg", "shotgun"], [0, 1], "striker"],
	"fight": [3, {}, 4, 13.0, ["smg", "shotgun"], [0, 1], "striker"],
	"peak": [34, {}, 40, 26.0, ["rifle", "launcher"], [0, 3], "engineer"],
	"swap": [24, {}, 24, 16.0, ["rifle", "shotgun"], [2, 1], "striker"],
	"boss": [10, {}, 12, 24.0, ["smg", "shotgun"], [0, 1], "striker"],
	"heli": [30, {"mode": "weekly", "boss": "gunship"}, 30, 13.0, ["rifle", "smg"], [2, 1], "juggernaut"],
	"hive": [73, {}, 73, 16.0, ["rifle", "shotgun"], [0, 1], "sniper"],
	"blade": [14, {}, 16, 15.0, ["katana", "smg"], [2, 1], "blade"],
	"end": [1, {}, 12, 999.0, ["smg", "shotgun"], [0, 1], "striker"],
}

var out := "F:/HordefallAssets/qa"
var tag := "now"
var only: Array = []
var vp: SubViewport
var won := {}


func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):
			tag = a.trim_prefix("--tag=")
		elif a.begins_with("--only="):
			only = Array(a.trim_prefix("--only=").split(","))
		elif a.begins_with("--trial="):
			for q in a.trim_prefix("--trial=").split(","):
				Battle.trial[q.get_slice(":", 0)] = float(q.get_slice(":", 1))
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)      # or every time is a multiple of the screen's own
	vp = SubViewport.new()
	vp.size = SIZE
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.msaa_3d = get_viewport().msaa_3d
	vp.handle_input_locally = false
	add_child(vp)
	await _menus()
	for k: String in PLAN:
		if only.is_empty() or k in only:
			await _battle(k)
	print("MOMENTS DONE")
	get_tree().quit()


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png("%s/mo_%s_%s.png" % [out, tag, n])


func _rich() -> void:
	G.s = G.fresh()
	G.s.cleared = 6
	G.s.scrap = 18450
	G.s.blueprint = 12
	G.s.gem = 129
	G.s.stars = {"1": 3, "2": 3, "3": 2, "4": 3, "5": 1, "6": 2}
	G.unlock_by_progress()
	G.s.arsenal.smg.el = D.FIRE
	G.s.arsenal.smg.form = 0
	G.s.arsenal.shotgun.el = D.ELEC
	G.s.arsenal.shotgun.form = 3


func _menus() -> void:
	for p: String in ["home", "brief", "heroes", "armory", "settings", "result"]:
		if not only.is_empty() and not p in only:
			continue
		_rich()
		var sh: Control = load("res://src/shell.gd").new()
		sh.setup("stages" if p == "brief" else ("home" if p in ["result", "settings"] else p))
		vp.add_child(sh)
		await _wait(0.3)
		if p == "brief":
			sh.page_node.brief(7)
		elif p == "settings":
			sh.settings()
		elif p == "result":
			var r: CanvasLayer = load("res://src/result.gd").new()
			r.res = {"win": true, "stage": 7, "stars": 3, "scrap": 412, "xp": 55, "blueprint": 2, "core": 0, "kills": 86, "reacts": 14, "swaps": 11, "good_swaps": 7, "time": 172.0, "first": true, "side": true, "level_up": 15, "unlocked": [["gun", "launcher"]]}
			sh.add_child(r)
		await _wait(2.4 if p == "result" else 1.1)
		await _snap(p)
		sh.queue_free()
		await _wait(0.1)


func _battle(k: String) -> void:
	var q: Array = PLAN[k]
	_rich()
	G.s.cleared = maxi(6, int(q[0]) - 1)
	G.s.hero = q[6]
	G.s.heroes[q[6]].own = true
	G.s.heroes[q[6]].lv = q[2]
	G.s.guns = q[4].duplicate()
	G.s.elements = [0, 1, 2, 3]
	for i in 2:
		var st: Dictionary = G.s.arsenal[q[4][i]]
		st.own = true
		st.lv = q[2]
		st.tier = int(q[2]) / 15
		if D.gun(q[4][i]).innate < 0:
			st.el = q[5][i]
		if int(st.form) < 0:
			st.form = 3 if i else 0
	seed(7)
	var b := Battle.new()
	b.setup([q[0], q[1].duplicate()])
	b.auto = true
	won.clear()
	b.done.connect(func(res): won[k] = res)
	vp.add_child(b)
	Engine.time_scale = 4.0
	while b.time < float(q[3]) - 1.2 and not won.has(k) and not (k == "end" and b.over):
		await get_tree().process_frame
	Engine.time_scale = 1.0
	if k == "end":
		await _wait(0.9)
		await _snap("end")
		while not won.has(k):
			await get_tree().process_frame
		var r: CanvasLayer = load("res://src/result.gd").new()
		r.res = won[k]
		b.add_child(r)
		await _wait(2.4)
		await _snap("won")
	elif k == "swap":
		# the moment after a swap that sets off reactions
		b.swap_cd = 0.0
		var guard := 0
		while b.marked_count() < 3 and guard < 240:
			guard += 1
			await get_tree().process_frame
		b.swap_cd = 0.0
		b.swap()
		await _wait(0.30)
		await _snap("swap")
	else:
		await _wait(0.5)
		await _measure(b, k)
		await _snap(k)
		if OS.has_environment("HF_PROF"):
			await _costs(b)
	b.queue_free()
	await _wait(0.1)


## what a crowd costs: the whole frame, then without animation, then without the bodies; and the script part alone
func _costs(b: Battle) -> void:
	b.fx.low = b.fx.low
	var t0 := Time.get_ticks_usec()
	for i in 20:
		b._zeds(0.0001)
	print("PROF bodies %d: _zeds %.2f ms" % [b.zeds.size(), (Time.get_ticks_usec() - t0) / 20000.0])
	for q in ["_hero", "_shots", "_pools", "_mission_tick", "_things", "_pickups"]:
		t0 = Time.get_ticks_usec()
		for i in 20:
			b.call(q, 0.0001)
		print("PROF %s %.2f ms" % [q, (Time.get_ticks_usec() - t0) / 20000.0])
	t0 = Time.get_ticks_usec()
	for i in 20:
		b._pilot()
	print("PROF pilot %.2f ms" % ((Time.get_ticks_usec() - t0) / 20000.0))
	for j in 3:
		t0 = Time.get_ticks_usec()
		var z := b._spawn("walker", b.hpos + Vector2(3, -6))
		var t1 := Time.get_ticks_usec()
		b.hurt(z, 1.0, 0, Vector2(0, 1), true)
		var t2 := Time.get_ticks_usec()
		b._kill(z, Vector2(0, -1), -1)
		print("PROF spawn %.2f ms, hurt %.2f ms, kill %.2f ms" % [(t1 - t0) / 1000.0, (t2 - t1) / 1000.0, (Time.get_ticks_usec() - t2) / 1000.0])
	t0 = Time.get_ticks_usec()
	for i in 20:
		b.fx._process(0.0001)
	print("PROF fx %.2f ms" % ((Time.get_ticks_usec() - t0) / 20000.0))
	t0 = Time.get_ticks_usec()
	for i in 20:
		b.arena.tick(0.0001, b.hpos)
	print("PROF arena %.2f ms" % ((Time.get_ticks_usec() - t0) / 20000.0))
	b.paused = true
	for what: String in ["still", "no animation", "no bodies", "no effects"]:
		for z in b.zeds:
			if what == "no animation" and z.rig.ap:
				z.rig.ap.active = false
			elif what == "no bodies":
				z.rig.visible = false
		if what == "no effects":
			b.fx.visible = false
			b.fx.set_process(false)
		for i in 5:
			await get_tree().process_frame
		t0 = Time.get_ticks_usec()
		for i in 60:
			await get_tree().process_frame
		print("PROF %s: frame %.2f ms" % [what, (Time.get_ticks_usec() - t0) / 60000.0])


## a second of play: frame time, and how much the camera trembles (its second difference, in millimetres a frame)
func _measure(b: Battle, k: String) -> void:
	var ms: Array = []
	var jerk := 0.0
	var p0: Vector3 = b.cam.position
	var p1 := p0
	var n := 0
	var last := Time.get_ticks_usec()
	while n < 45:
		await get_tree().process_frame
		var now := Time.get_ticks_usec()
		ms.append((now - last) / 1000.0)
		last = now
		var p2: Vector3 = b.cam.position
		jerk += (p2 - 2.0 * p1 + p0).length()
		p0 = p1
		p1 = p2
		n += 1
	ms.sort()
	print("SCRIPT %.1f ms" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0))
	print("NUM %s frame median %.1f ms, slowest %.1f ms, camera tremble %.1f mm, bodies %d, draw calls %d, hero %.1f%% of height" % [k, ms[ms.size() / 2], ms[-1], jerk / n * 1000.0,
		b.zeds.size(), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), _tall(b)])


func _tall(b: Battle) -> float:
	var foot := b.cam.unproject_position(b.to_global(b.v3(b.hpos)))
	var head := b.cam.unproject_position(b.to_global(b.v3(b.hpos) + Vector3(0, 1.8 * Battle.SC, 0)))
	return absf(foot.y - head.y) / SIZE.y * 100.0
