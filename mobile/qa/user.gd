extends Node
## A player who touches everything: every page and sheet of the base is opened by real clicks on real buttons, pictured,
## and read with a critical eye (words cut off, words on words, faint words, small buttons, words left untranslated).
## Args: --save=fresh|mid|rich --lang=vi|en --tag=x --part=0..n of --of=n

var out := "F:/HordefallAssets/qa/ut"
var main: Node
var kind := "rich"
var tag := "a"
var part := 0
var of := 1
var base: Dictionary
var seen := {}
var bad := {}
var shots := 0
const DEEP := 4
const SKIP := ["GOOGLE", "SIGN IN", "ĐĂNG XUẤT", "SIGN OUT", "XÓA TÀI KHOẢN", "DELETE", "ENGLISH", "TIẾNG VIỆT"]
const VN := "ăâđêôơưáàảãạấầẩẫậắằẳẵặéèẻẽẹếềểễệíìỉĩịóòỏõọốồổỗộớờởỡợúùủũụứừửữựýỳỷỹỵ"


func _ready() -> void:
	main = get_parent()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--kind="):
			kind = a.trim_prefix("--kind=")
		elif a.begins_with("--lang="):
			T.lang = a.trim_prefix("--lang=")
		elif a.begins_with("--tag="):
			tag = a.trim_prefix("--tag=")
		elif a.begins_with("--part="):
			part = int(a.trim_prefix("--part="))
		elif a.begins_with("--of="):
			of = int(a.trim_prefix("--of="))
	DirAccess.make_dir_recursive_absolute(out)
	var lang: String = T.lang
	G.s = G.fresh()
	G.s.lang = lang
	if kind != "fresh":
		var far := 80 if kind == "rich" else 14
		G.s.cleared = far
		G.s.scrap = 2184500 if kind == "rich" else 940
		G.s.blueprint = 812 if kind == "rich" else 9
		G.s.core = 64 if kind == "rich" else 1
		G.s.gem = 12940 if kind == "rich" else 45
		for n in far:
			G.s.stars[str(n + 1)] = 3 if n % 3 else 2
		G.unlock_by_progress()
		if kind == "rich":
			G.s.elements = [0, 1, 2, 3]
			G.s.forms = [0, 1, 2, 3, 4]
			for h: String in G.s.heroes:
				G.s.heroes[h].lv = 60
				G.s.heroes[h].rank = 4
			for g: String in G.s.arsenal:
				G.s.arsenal[g].lv = 60
				G.s.arsenal[g].tier = 3
			for z: String in D.ZEDS:
				G.s.seen[z] = 1234
			G.quest_add({"wins": 3, "kills": 460, "reacts": 120, "good": 90, "boss": 3})
	base = G.s.duplicate(true)
	Engine.time_scale = 3.0
	await _reset()
	await _visit([], 0)
	print("USER done %s/%s: %d pictures, %d views, %d remarks" % [kind, T.lang, shots, seen.size(), bad.size()])
	for k: String in bad:
		print("BAD ", k, "  @", bad[k])
	get_tree().quit()


func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout


func _reset() -> void:
	G.s = base.duplicate(true)
	T.lang = G.s.lang
	main.go("shell", "home")
	await _wait(0.9)


func _all(n: Node, got: Array) -> void:
	for c in n.get_children(true):
		if c is CanvasItem and not c.visible:
			continue
		if c is CanvasLayer and not c.visible:
			continue
		got.append(c)
		_all(c, got)


## what is on top: a sheet or a question covers the rest
func _top() -> Node:
	var every: Array = []
	_all(main, every)
	var best: Node = main
	var rank := -1
	var full := Vector2(get_viewport().get_visible_rect().size) * 0.95
	for c in every:
		if c is ColorRect and c.size.x >= full.x and c.size.y >= full.y and c.color.a > 0.4 and c.mouse_filter == Control.MOUSE_FILTER_STOP and c.is_visible_in_tree():
			var layer: CanvasLayer = null
			var p: Node = c
			while p:
				if p is CanvasLayer:
					layer = p
					break
				p = p.get_parent()
			var r: int = layer.layer if layer else 0
			if r >= rank:
				rank = r
				best = c if c.get_child_count() > 0 else c.get_parent()
	return best


func _name(b: Button) -> String:
	var w := b.text
	if w == "":
		var sub: Array = []
		_all(b, sub)
		for s in sub:
			if s is Label and s.text != "":
				w += s.text + " "
	return (str(b.name) if not str(b.name).begins_with("@") else "") + "|" + w.strip_edges()


func _sig(top: Node) -> String:
	var every: Array = []
	_all(top, every)
	var w := ""
	for c in every:
		if c is Label or c is Button:
			w += str(c.text) + "/"
	var re := RegEx.create_from_string("[0-9]+")
	return str(re.sub(w, "#", true).hash())


func _click(at: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		e.position = at
		e.global_position = at
		get_viewport().push_input(e, true)
		await get_tree().process_frame
		await get_tree().process_frame


func _find(id: String) -> Button:
	var every: Array = []
	_all(_top(), every)
	for c in every:
		if c is Button and _name(c) == id:
			return c
	return null


func _press(id: String) -> bool:
	var b := _find(id)
	if b == null:
		return false
	var p: Node = b.get_parent()
	while p:
		if p is ScrollContainer:
			p.ensure_control_visible(b)
			await get_tree().process_frame
		p = p.get_parent()
	await get_tree().process_frame
	await _click(b.get_global_rect().get_center())
	await _wait(0.75)
	return true


func _visit(path: Array, depth: int) -> void:
	if main.screen is Battle:
		return
	var top := _top()
	var sig := _sig(top)
	if seen.has(sig):
		return
	seen[sig] = path
	var where := " > ".join(path) if not path.is_empty() else "home"
	await _look(top, where)
	if depth >= DEEP:
		return
	var every: Array = []
	_all(top, every)
	var ids: Array = []
	var group := {}
	for c in every:
		if c is Button and not c.disabled:
			var id := _name(c)
			var skip := id in ids
			for w in SKIP:
				if w in id.to_upper():
					skip = true
			if skip:
				continue
			# of a long row of like things only a few are opened
			var g := str(c.get_parent().get_path()) + str(c.size.round())
			group[g] = int(group.get(g, 0)) + 1
			if int(group[g]) > (60 if depth <= 1 and kind == "rich" and ("TƯỚNG" in where or "HERO" in where or "VŨ KHÍ" in where or "WEAPON" in where) else 4):
				continue
			ids.append(id)
	for i in ids.size():
		if depth == 0 and i % of != part:
			continue
		await _reset()
		var ok := true
		for step: String in path:
			ok = ok and await _press(step)
		if not ok:
			_remark("cannot be reached a second time", where)
			break
		var before := _sig(_top())
		var was := G.s.hash()
		if not await _press(ids[i]):
			_remark("button gone: " + str(ids[i]), where)
			continue
		if main.waiting or main.screen is Battle:
			var guard := 0
			while main.waiting and guard < 900:
				guard += 1
				await get_tree().process_frame
			continue
		if _sig(_top()) == before and G.s.hash() == was and depth > 0 and not str(ids[i]).split("|")[0] in ["home", "heroes", "armory", "stages", "shop"]:
			_remark("nothing seems to happen: " + str(ids[i]).left(50), where)
			continue
		await _visit(path + [ids[i]], depth + 1)


func _remark(what: String, where: String) -> void:
	if not bad.has(what):
		bad[what] = where.left(140)


func _look(top: Node, where: String) -> void:
	var every: Array = []
	_all(top, every)
	var scroll: ScrollContainer = null
	for c in every:
		if c is ScrollContainer and c.get_v_scroll_bar().max_value > c.size.y + 8.0:
			scroll = c
	var page := 0
	while true:
		await RenderingServer.frame_post_draw
		var img := get_viewport().get_texture().get_image()
		_read(every, img, where)
		img.save_png("%s/%s_%03d.png" % [out, tag, shots])
		print("VIEW %s_%03d %s" % [tag, shots, where])
		shots += 1
		page += 1
		if scroll == null or page > 7:
			break
		var from := scroll.scroll_vertical
		scroll.scroll_vertical += int(scroll.size.y * 0.9)
		await get_tree().process_frame
		await get_tree().process_frame
		if scroll.scroll_vertical == from:
			break


func _read(every: Array, img: Image, where: String) -> void:
	var full := get_viewport().get_visible_rect()
	var k := img.get_width() / full.size.x
	var words: Array = []
	for c in every:
		if not (c is Label or c is Button) or not c.is_visible_in_tree():
			continue
		var r: Rect2 = c.get_global_rect()
		var clip := full
		var p: Node = c.get_parent()
		var faint: float = c.modulate.a * c.self_modulate.a
		while p and p is CanvasItem:
			faint *= (p as CanvasItem).modulate.a
			if p is ScrollContainer:
				clip = clip.intersection(p.get_global_rect())
			p = p.get_parent()
		if c is Button and c.text == "" and r.size.y < 64.0:
			_remark("small button %s %s" % [_name(c).left(30), r.size.round()], where)
		if c.text == "":
			continue
		var text: String = c.text
		if not clip.intersects(r):
			continue
		if not full.grow(2.0).encloses(r) and clip == full:
			_remark("off the screen: '%s' %s" % [text.left(40), r], where)
		if clip != full and not clip.grow(4.0).encloses(r):
			continue
		var f: Font = c.get_theme_font("font")
		var fs: int = c.get_theme_font_size("font_size")
		var wide: float = 0.0
		for line in text.split("\n"):
			wide = maxf(wide, f.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF and wide > r.size.x + 3.0:
			_remark("cut off: '%s' needs %d has %d" % [text.left(40), wide, r.size.x], where)
		if c is Button and wide + 16.0 > r.size.x:
			_remark("tight button: '%s' needs %d has %d" % [text.left(40), wide, r.size.x], where)
		if c is Button and (r.size.y < 64.0 or r.size.x < 64.0):
			_remark("small button: '%s' %s" % [text.left(30), r.size.round()], where)
		if fs < 24:
			_remark("small words %d: '%s'" % [fs, text.left(40)], where)
		if "%" in text and ("%d" in text or "%s" in text) or "<null>" in text or "res://" in text:
			_remark("raw words: '%s'" % text.left(40), where)
		if T.lang == "en":
			for ch in text.to_lower():
				if ch in VN and text != "TIẾNG VIỆT":
					_remark("Vietnamese in English: '%s'" % text.left(50), where)
					break
		if c is Label and c.autowrap_mode == TextServer.AUTOWRAP_OFF:
			var w := Vector2(wide, fs * 0.8)
			var at := r.get_center() - w * 0.5
			if c.horizontal_alignment == HORIZONTAL_ALIGNMENT_LEFT:
				at.x = r.position.x
			elif c.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT:
				at.x = r.end.x - wide
			words.append([c, Rect2(at, w), text])
		# how the words stand out from what lies round them
		var col: Color = c.get_theme_color("font_disabled_color" if c is Button and c.disabled else "font_color")
		if faint > 0.9 and not (c is Button and c.disabled):
			var sum := 0.0
			var n := 0
			for i in 24:
				var q := Vector2(lerpf(r.position.x, r.end.x, (i % 12) / 11.0), r.position.y + 2.0 if i < 12 else r.end.y - 2.0) * k
				if Rect2(Vector2.ZERO, img.get_size()).has_point(q):
					sum += img.get_pixelv(Vector2i(q)).srgb_to_linear().get_luminance()
					n += 1
			if n > 0:
				var a := col.srgb_to_linear().get_luminance() + 0.05
				var b := sum / n + 0.05
				var ratio := maxf(a, b) / minf(a, b)
				if ratio < 2.6 and c.get_theme_constant("outline_size") < 5:
					_remark("faint words %.1f: '%s'" % [ratio, text.left(40)], where)
	for i in words.size():
		for j in range(i + 1, words.size()):
			var o: Rect2 = (words[i][1] as Rect2).intersection(words[j][1])
			if o.get_area() > 0.12 * minf((words[i][1] as Rect2).get_area(), (words[j][1] as Rect2).get_area()):
				_remark("words on words: '%s' and '%s'" % [str(words[i][2]).left(30), str(words[j][2]).left(30)], where)
