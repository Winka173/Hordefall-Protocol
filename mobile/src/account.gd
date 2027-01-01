extends Control
## The Account block of Settings: sign in, sign out, delete account (two taps), choose between two saves,
## and the advert privacy choice.

var box: VBoxContainer
var armed := false        # the first tap on "delete" only asks


func _ready() -> void:
	box = Kit.vbox(14)
	box.set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_child(box)
	box.minimum_size_changed.connect(_fit)
	Cloud.changed.connect(redraw)
	Market.changed.connect(redraw)
	redraw()


func _fit() -> void:
	custom_minimum_size.y = box.get_combined_minimum_size().y


func _line(text: String, col := Kit.DIM, size := 28) -> void:
	var l := Kit.label(text, size, col, "body", HORIZONTAL_ALIGNMENT_CENTER)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)


func _button(text: String, kind: String, run: Callable, on := true) -> void:
	var b := Kit.button(text, kind, 32, Vector2(0, 92))
	b.disabled = not on
	b.pressed.connect(run)
	box.add_child(b)


func redraw() -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	if Cloud.enabled():
		box.add_child(Kit.label(T.t("TÀI KHOẢN", "ACCOUNT"), 36, Kit.AMBER, "title"))
		if Cloud.signed():
			_signed_in()
		else:
			_signed_out()
		if Cloud.note != "":
			_line(Cloud.note, Kit.TEXT)
	if Market.privacy_choice():
		_button(T.t("QUYỀN RIÊNG TƯ QUẢNG CÁO", "AD PRIVACY"), "dark", func(): Market.open_privacy())
	_fit.call_deferred()


func _signed_out() -> void:
	_line(T.t("Không bắt buộc. Đăng nhập để giữ tiến trình khi đổi máy.", "Optional. Sign in to keep your progress on another phone."))
	if Cloud.busy:
		_line(T.t("Đang đăng nhập...", "Signing in..."), Kit.TEXT)
	elif Cloud.waiting:
		_line(T.t("Chọn tài khoản trong trình duyệt rồi quay lại game.", "Pick an account in the browser, then come back."), Kit.TEXT)
		_button(T.t("HỦY", "CANCEL"), "dark", func(): Cloud.cancel())
	else:
		_button(T.t("ĐĂNG NHẬP GOOGLE", "SIGN IN WITH GOOGLE"), "go", func(): Cloud.begin())


func _signed_in() -> void:
	_line(Cloud.email(), Kit.TEXT, 32)
	if not Cloud.choice.is_empty():
		var there := Cloud.score(Cloud.unpack(Cloud.choice))
		var here := Cloud.score(G.s)
		_line(T.t("Bản lưu trên mây khác máy này. Giữ bản nào?", "The cloud save differs from this phone. Which one stays?"), Kit.AMBER)
		_button(T.t("MÁY NÀY: %d ải, %d sao", "THIS PHONE: %d stages, %d stars") % here, "dark", func(): Cloud.keep_here())
		_button(T.t("TRÊN MÂY: %d ải, %d sao", "CLOUD: %d stages, %d stars") % there, "dark", func(): Cloud.keep_cloud())
	elif Cloud.saved_at > 0:
		_line(T.t("Đã lưu lên mây", "Saved to the cloud"), Kit.GREEN)
	_button(T.t("ĐĂNG XUẤT", "SIGN OUT"), "dark", func(): Cloud.sign_out(), not Cloud.busy)
	_button(T.t("BẤM LẦN NỮA ĐỂ XÓA HẲN", "TAP AGAIN TO DELETE") if armed else T.t("XÓA TÀI KHOẢN", "DELETE ACCOUNT"),
		"red", _delete, not Cloud.busy)


func _delete() -> void:
	if not armed:
		armed = true
		redraw()
		return
	armed = false
	await Cloud.erase()
