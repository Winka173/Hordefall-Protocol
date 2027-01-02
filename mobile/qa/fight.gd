extends Node
## A player in the fight, through the real front door: camp, FIGHT, fingers on the glass, cards, pause, result, next.
## Args: --stages=1,2,3 --tag=x --speed=4 --every=6 --hero=id --guns=a,b --els=0,1 --mode=x --boss=x --lose --fresh

var out := "F:/HordefallAssets/qa/ut"
var main: Node
var tag := "b"
var stages: Array = [1]
var speed := 4.0
var every := 8.0
var hero := "striker"
var guns: Array = ["smg", "shotgun"]
var els: Array = [0, 1]
var mode := ""
var boss := ""
var lose := false
var fresh := false
var bad := {}
var shots := 0


func _ready() -> void:
	main = get_parent()
	for a in OS.get_cmdline_user_args():
		var v := a.get_slice("=", 1)
		match a.get_slice("=", 0):
			"--tag": tag = v
			"--stages": stages = Array(v.split(",")).map(func(x): return int(x))
			"--speed": speed = float(v)
			"--every": every = float(v)
			"--hero": hero = v
			"--guns": guns = Array(v.split(","))
			"--els": els = Array(v.split(",")).map(func(x): return int(x))
			"--mode": mode = v
			"--boss": boss = v
			"--lose": lose = true
			"--fresh": fresh = true
			"--lang": T.lang = v
	DirAccess.make_dir_recursive_absolute(out)
	for n: int in stages:
		await _stage(n)
	print("FIGHT done %s: %d pictures, %d remarks" % [tag, shots, bad.size()])
	for k: String in bad:
		print("BAD %s  @%s" % [k, bad[k]])
	get_tree().quit()


func _remark(what: String, where: String) -> void:
	what = RegEx.create_from_string("[0-9]+ m").sub(what, "# m", true)
	if not bad.has(what):
		bad[what] = where


func _wait(s: float) -> void:
	await get_tree().create_timer(s, true, false, true).timeout


func _snap(what: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s_%03d.png" % [out, tag, shots])
	print("VIEW %s_%03d %s" % [tag, shots, what])
	shots += 1


## ten pictures a tenth of a second apart, cut round the hero (top) and round the nearest body (bottom)
func _film(b: Battle, where: String) -> void:
	var z: Battle.Zed = b._nearest_enemy(b.hpos, 9.0)
	var strip: Image = null
	var k := get_viewport().get_texture().get_image().get_width() / get_viewport().get_visible_rect().size.x
	var s := int(430 * k)
	for i in 10:
		await _wait(0.09)
		if b.paused:
			return
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		if strip == null:
			strip = Image.create(s * 10, s * 2, false, img.get_format())
		var spots: Array = [b.hud.to_screen(b.v3(b.hpos) + Vector3(0, 1, 0))]
		if z and is_instance_valid(z.rig):
			spots.append(b.hud.to_screen(b.v3(z.pos) + Vector3(0, 1, 0)))
		for j in spots.size():
			var at: Vector2i = Vector2i((spots[j] * k).round()) - Vector2i(s, s) / 2
			strip.blit_rect(img, Rect2i(at, Vector2i(s, s)), Vector2i(i * s, j * s))
	strip.save_png("%s/%s_film_%03d.png" % [out, tag, shots])
	print("VIEW %s_film_%03d %s film hero %s, body %s" % [tag, shots, where, b.hdef.id, z.kind if z else "-"])


func _save(n: int) -> void:
	var lang: String = T.lang
	G.s = G.fresh()
	G.s.lang = lang
	if fresh and n == 1:
		return
	G.s.cleared = n - 1
	G.s.elements = [0, 1, 2, 3]
	G.unlock_by_progress()
	G.s.hero = hero
	G.s.heroes[hero].own = true
	G.s.heroes[hero].lv = maxi(1, n)
	G.s.guns = guns.duplicate()
	for i in 2:
		var st: Dictionary = G.s.arsenal[guns[i]]
		st.own = true
		st.lv = maxi(1, n)
		st.tier = mini(n / 15, 3)
		if D.gun(guns[i]).innate < 0:
			st.el = els[i]
		if int(st.form) < 0:
			st.form = 3 if i else 0


func _button(words: Array) -> Button:
	for b: Button in main.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and not b.disabled:
			for w: String in words:
				if b.text == w or str(b.name) == w:
					return b
	return null


func _tap(at: Vector2, touch := false) -> void:
	for down in [true, false]:
		var e: InputEvent = InputEventScreenTouch.new() if touch else InputEventMouseButton.new()
		if touch:
			e.index = 5
		else:
			e.button_index = MOUSE_BUTTON_LEFT
			e.global_position = at
		e.position = at
		e.pressed = down
		get_viewport().push_input(e, true)
		await get_tree().process_frame
		await get_tree().process_frame


func _hit(words: Array, where: String) -> bool:
	var b := _button(words)
	if b == null:
		_remark("no button %s" % str(words), where)
		return false
	await _tap(b.get_global_rect().get_center())
	return true


## a real thumb for a few seconds: push, turn, let go, swap
func _thumb(b: Battle, where: String) -> void:
	Engine.time_scale = 1.0
	var at := Vector2(360, 1500)
	var from := b.hpos
	var e := InputEventScreenTouch.new()
	e.index = 1
	e.position = at
	e.pressed = true
	get_viewport().push_input(e, true)
	for i in 50:
		var d := InputEventScreenDrag.new()
		d.index = 1
		d.position = at + Vector2(sin(i * 0.12) * 110.0, -100.0)
		get_viewport().push_input(d, true)
		await get_tree().process_frame
		await get_tree().process_frame
	await _snap(where + " thumb on the stick")
	if b.hpos.distance_to(from) < 1.0:
		_remark("the stick does not move the hero", where)
	e = InputEventScreenTouch.new()
	e.index = 1
	e.position = at
	e.pressed = false
	get_viewport().push_input(e, true)
	await get_tree().process_frame
	if b.drag != Vector2.ZERO:
		_remark("hero goes on after the thumb is lifted", where)
	var was := b.cur
	await _tap(b.hud.swap_centre(), true)
	await _wait(0.1)
	if b.cur == was:
		_remark("the swap button does not swap", where)
	# pause and back
	await _tap(b.hud.root.find_children("*", "Button", true, false)[0].get_global_rect().get_center())
	await _wait(0.2)
	if not b.paused:
		_remark("the pause button does not pause", where)
	else:
		await _snap(where + " paused")
		await _hit(["CHƠI TIẾP", "RESUME"], where)
		await _wait(0.1)
		if b.paused:
			_remark("resume does not resume", where)


func _stage(n: int) -> void:
	_save(n)
	var where := "stage %d %s" % [n, mode]
	main.go("shell", "home")
	await _wait(0.6)
	if mode == "" and not lose:
		await _hit(["VÀO TRẬN", "FIGHT"], where)
	else:
		main.battle(n, {"mode": mode, "boss": boss} if boss != "" else ({"mode": mode} if mode != "" else {}))
	await _wait(0.15)
	if main.waiting:
		await _snap(where + " loading")
	while main.waiting:
		await get_tree().process_frame
	if not main.screen is Battle:
		_remark("the fight does not start", where)
		return
	var b: Battle = main.screen
	var got := {}
	b.done.connect(func(r): got["res"] = r)
	await _wait(0.4)
	await _snap(where + " begins")
	if n == stages[0]:
		await _thumb(b, where)
	b.hand_cards = true
	b.auto = not lose
	Engine.time_scale = speed
	var films := 0
	var next := b.time + every
	var t0 := Time.get_ticks_msec()
	var still := {}         # body -> [place, since]
	var lonely := 0.0
	var last := b.time
	var off := 0.0
	while got.is_empty() and Time.get_ticks_msec() - t0 < 170000:
		await get_tree().process_frame
		var dt: float = b.time - last
		last = b.time
		if b.paused and not lose or b.paused and b.dead:
			Engine.time_scale = 1.0
			await _wait(0.6)
			await _snap(where + (" a card" if not b.dead else " fallen"))
			if b.dead:
				await _hit(["THÔI", "NO", "no", "BỎ QUA", "GIVE UP", "CHỊU THUA"], where)
			else:
				await _hit(["card%d" % (shots % 3)], where)
			await _wait(0.2)
			b.auto = not lose
			Engine.time_scale = speed
			last = b.time
			continue
		if b.time > next:
			next = b.time + every
			Engine.time_scale = 1.0
			await _snap("%s t=%d %s" % [where, b.time, b.objective])
			if films < 1 and b.time > every * 1.5 and not b.paused and not b.dead and not b.over:
				films += 1
				await _film(b, where)
			Engine.time_scale = speed
		if b.over or dt <= 0.0:
			continue
		# what a player would call odd
		var near := 0
		var screen := get_viewport().get_visible_rect()
		for z in b.zeds:
			if z.state == 3 or z.ally:
				continue
			if screen.has_point(b.hud.to_screen(b.v3(z.pos))):
				near += 1
			if z.state == 1 and not z.boss and z.stun <= 0.0 and z.freeze <= 0.0 and z.pos.distance_to(b.hpos) > 2.5 and not z.def.has("tower") and not z.def.has("shoot") and not z.def.has("mend") and not z.def.has("spit") and not z.def.has("scream"):
				var s: Array = still.get(z, [z.pos, b.time])
				if z.pos.distance_to(s[0]) > 0.5:
					s = [z.pos, b.time]
				elif b.time - float(s[1]) > 6.0:
					_remark("%s stands stuck for 6 s, %.0f m away" % [z.kind, z.pos.distance_to(b.hpos)], "%s t=%d at %s hero %s" % [where, b.time, z.pos.round(), b.hpos.round()])
				still[z] = s
				if z.rig.ap and z.rig.cur == "" :
					_remark("%s has no movement at all" % z.kind, where)
		lonely = 0.0 if near > 0 or b.boss else lonely + dt
		if lonely > 7.0:
			_remark("nobody on the screen for 7 s", "%s t=%d %s" % [where, b.time, b.objective])
		if b.boss and b.boss.state != 3 and not screen.grow(-10.0).has_point(b.hud.to_screen(b.v3(b.boss.pos) + Vector3(0, 1.0 + b.boss.alt, 0))):
			off += dt
			if off > 3.0:
				_remark("the boss stays out of the picture for 3 s", "%s t=%d %s" % [where, b.time, b.boss.kind])
		else:
			off = 0.0
		if not b.dead and not screen.grow(-30.0).has_point(b.hud.to_screen(b.v3(b.hpos) + Vector3(0, 1, 0))):
			_remark("the hero leaves the picture", "%s t=%d" % [where, b.time])
	Engine.time_scale = 1.0
	if got.is_empty():
		_remark("the stage does not end", "%s t=%d %s" % [where, b.time, b.objective])
		return
	var r: Dictionary = got.res
	print("RESULT stage %d %s win=%s stars=%d time=%d kills=%d hurt=%d hp=%d/%d ease=%.1f" % [n, mode, r.win, r.stars, r.time, r.kills, b.stats.hurt, b.hp, b.max_hp, b._ease])
	await _wait(2.2)
	await _snap(where + " result")
	if not await _hit(["ẢI TIẾP", "NEXT"] if r.win and n < 10 and mode == "" else ["VỀ TRẠI", "CAMP"], where):
		return
	await _wait(0.8)
	while main.waiting:
		await get_tree().process_frame
	if r.win and n < 10 and mode == "" and not main.screen is Battle:
		_remark("NEXT does not lead to the next stage", where)
