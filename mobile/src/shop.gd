extends Control
## The shop page: the day's free gifts (rewarded adverts), then the packs with Play's own prices.

var shell                      # set by the shell, used for toasts
var list: VBoxContainer


func _ready() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	list = Kit.vbox(18)
	var pad := Kit.margin(list, 30, 10, 30, 30)
	pad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(pad)
	Market.changed.connect(redraw)
	redraw()


func redraw() -> void:
	for c in list.get_children():
		list.remove_child(c)
		c.queue_free()
	_head(T.t("QUÀ MỖI NGÀY", "DAILY GIFTS"))
	var free := T.t("NHẬN", "CLAIM") if Market.no_ads() else T.t("XEM QUẢNG CÁO", "WATCH AD")
	_row("ico_gem", T.t("%d kim cương", "%d gems") % Market.GEMS_EACH,
		T.t("Còn %d lượt hôm nay", "%d left today") % Market.gems_left(),
		free, Market.gems_left() > 0 and Market.can_watch(), func(): Market.claim_gems())
	_row("ico_scrap", T.t("%d phế liệu", "%d scrap") % Market.free_scrap(),
		T.t("Còn %d lượt hôm nay", "%d left today") % Market.scrap_left(),
		free, Market.scrap_left() > 0 and Market.can_watch(), func(): Market.claim_scrap())
	_head(T.t("CỬA HÀNG", "PACKS"))
	if not Market.open():
		var why := Kit.label(T.t("Chưa lấy được giá từ Google Play. Kiểm tra mạng và tài khoản Google rồi mở lại.",
			"Prices from Google Play are not here yet. Check your connection and Google account, then reopen.")
			if OS.get_name() == "Android" else T.t("Mua hàng chỉ có trên điện thoại Android.", "Purchases work on Android phones only."),
			28, Kit.DIM, "body")
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(why)
	for id in Market.ORDER:
		var g: Dictionary = Market.GOODS[id]
		var owned: bool = Market.has(id)
		var ready: bool = Market.open() and Market.price(id) != ""
		var label: String = T.t("ĐÃ MUA", "OWNED") if owned else (Market.price(id) if ready else "...")
		_row(g.art, g[T.lang], g["note_" + T.lang], label, ready and not owned, func(): Market.buy(id))


func _head(text: String) -> void:
	list.add_child(Kit.label(text, 40, Kit.AMBER, "title"))


func _row(art: String, title: String, note: String, action: String, on: bool, run: Callable) -> void:
	var p := Kit.panel(Color(0.139, 0.144, 0.121, 0.94), 22, 3, Color(1, 1, 1, 0.12))
	var h := Kit.hbox(18)
	p.add_child(Kit.margin(h, 18, 16, 18, 16))
	h.add_child(Kit.pic(art, Vector2(110, 110)))
	var v := Kit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	var t := Kit.label(title.to_upper(), 38, Kit.TEXT, "title")
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(t)
	var n := Kit.label(note, 25, Kit.DIM, "body")
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(n)
	h.add_child(v)
	var b := Kit.button(action, "go", 32, Vector2(260, 100))
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.disabled = not on
	b.pressed.connect(run)
	h.add_child(b)
	list.add_child(p)
