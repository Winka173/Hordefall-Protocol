extends Node
## Root: the base screens or a battle. "-- --qa=<name>" runs a picture script instead.

var screen: Node
var ui: CanvasLayer
var _ahead := false
var waiting: Wait      # the picture shown while a stage is built


func _ready() -> void:
	# a Control needs a canvas parent to know the size of the screen
	ui = CanvasLayer.new()
	add_child(ui)
	get_tree().root.theme = Kit.theme()
	# the cloud save replaced ours: rebuild the camp. A clash is settled by the player in Settings.
	Cloud.adopted.connect(func():
		if not Cloud.in_battle():
			go("shell", "home"))
	Cloud.conflict.connect(func():
		if screen and screen.has_method("toast"):
			screen.toast(T.t("Máy và đám mây có hai bản lưu khác nhau. Mở Cài đặt để chọn.", "This phone and the cloud hold different saves. Open Settings to choose.")))
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--qa="):
			var q: Node = load("res://qa/%s.gd" % a.trim_prefix("--qa=")).new()
			add_child(q)
			return
	go("title")
	print("TITLE at %d ms" % Time.get_ticks_msec())


## The old maps come with a large pile of scripts: they are read behind the menu, so the first stage does not wait
## for them.
## While that goes on any other script has to wait its turn, so ours are all read first and it starts only when the
## camp is on the screen.
func read_ahead() -> void:
	if _ahead:
		return
	_ahead = true
	for i in 3:
		await get_tree().process_frame
	var t0 := Time.get_ticks_msec()
	for f in ResourceLoader.list_directory("res://src"):
		if f.ends_with(".gd"):
			load("res://src/" + f)
	print("CAMP at %d ms, own scripts %d ms" % [t0, Time.get_ticks_msec() - t0])
	ResourceLoader.load_threaded_request("res://old/main.tscn", "", false)
	while ResourceLoader.load_threaded_get_status("res://old/main.tscn") == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	print("READ AHEAD took %d ms" % (Time.get_ticks_msec() - t0))


func go(what: String, arg = null) -> void:
	if screen:
		screen.queue_free()
		screen = null
	if what == "battle":
		Kit.drop()
	screen = load("res://src/%s.gd" % what).new()
	if arg != null and screen.has_method("setup"):
		screen.setup(arg)
	if "main" in screen:
		screen.main = self
	if screen is Control:
		ui.add_child(screen)
	else:
		add_child(screen)
	if what == "shell":
		read_ahead()


func battle(n: int, o := {}) -> void:
	if waiting:
		return
	waiting = Wait.new()
	waiting.n = n
	waiting.opt = o
	add_child(waiting)
	while ResourceLoader.load_threaded_get_status("res://old/main.tscn") == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	for i in 3:      # the picture has to be on the screen before the build holds everything up
		await get_tree().process_frame
	go("battle", [n, o])
	(screen as Battle).done.connect(_result)
	# The first pictures of a stage are the slow ones: the phone builds its shaders for them. A light too weak to see
	# makes it build those of a muzzle flash as well, behind the picture and not at the first shot.
	(screen as Battle).fx.light((screen as Battle).v3((screen as Battle).hpos) + Vector3(0, 3, 0), Color.WHITE, 0.003, 0.6, 40.0)
	var t0 := Time.get_ticks_msec()
	for i in 4:
		await RenderingServer.frame_post_draw
	print("FIRST PICTURES %d ms" % (Time.get_ticks_msec() - t0))
	waiting.leave()
	waiting = null


func _result(res: Dictionary) -> void:
	var r: CanvasLayer = load("res://src/result.gd").new()
	r.res = res
	r.main = self
	screen.add_child(r)
