extends Node
## Root: the base screens or a battle. "-- --qa=<name>" runs a picture script instead.

var screen: Node
var ui: CanvasLayer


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


func go(what: String, arg = null) -> void:
	if screen:
		screen.queue_free()
		screen = null
	screen = load("res://src/%s.gd" % what).new()
	if arg != null and screen.has_method("setup"):
		screen.setup(arg)
	if "main" in screen:
		screen.main = self
	if screen is Control:
		ui.add_child(screen)
	else:
		add_child(screen)


func battle(n: int, o := {}) -> void:
	go("battle", [n, o])
	(screen as Battle).done.connect(_result)


func _result(res: Dictionary) -> void:
	var r: CanvasLayer = load("res://src/result.gd").new()
	r.res = res
	r.main = self
	screen.add_child(r)
