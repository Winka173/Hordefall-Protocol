class_name Wait
extends CanvasLayer
## Shown while a stage is built: where it is, one thing worth knowing, a strip that moves while something still moves.
## The last part of a load holds the main thread, so this picture is drawn first and stays on the screen meanwhile.

const TIPS := [
	["Đổi súng khi địch đang dính hệ khác để nổ phản ứng.", "Swap guns while the infected carry another element: that sets off a reaction."],
	["Điểm yếu của trùm hiện cạnh thanh máu. Đánh đúng hệ đó làm gấp đôi sát thương và ngắt đòn.", "The boss's weak element shows by its health bar. It takes double damage from it and loses its move."],
	["Trên bản đồ có nhà, tường bắn vỡ được. Đi xuyên qua để cắt đuôi cả bầy.", "Walls of houses break under fire. Go through them to lose the pack."],
	["Vòng đỏ dưới đất là nơi đòn sắp giáng xuống. Bước ra ngoài là thoát.", "A red ring on the ground is where a blow will land. Step out of it."],
	["Dao kiếm không cần đạn và hồi máu khi hạ địch, nhưng không với tới thứ đang bay.", "Blades need no rounds and give health back on a kill, but cannot reach what flies."],
	["Dạng Xuyên hợp với hàng dài. Dạng Lan hợp để chuẩn bị phản ứng.", "Pierce suits long lines. Spread sets up reactions."],
	["Khiên của địch vỡ ngay khi dính phản ứng.", "A reaction breaks an enemy's shield at once."],
	["Băng rồi Điện làm vỡ vụn. Lửa rồi Axit gây nổ hóa chất.", "Ice then shock shatters. Fire then acid makes a chemical blast."],
	["Kén phải bắn vỡ trước khi nở.", "Shoot pods before they hatch."],
]

var n := 1
var opt := {}
var _root: Control
var _bar: Control
var _t := 0.0


func _ready() -> void:
	layer = 90
	var st: Dictionary = D.stage(n)
	var region: Dictionary = D.REGIONS[st.region]
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)
	var bg := TextureRect.new()
	bg.texture = Kit.tex("bg_title.jpg")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.42, 0.42, 0.40)
	_root.add_child(bg)
	var v := Kit.vbox(18)
	v.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	v.offset_left = 70
	v.offset_right = -70
	v.offset_top = -620
	v.offset_bottom = -150
	v.alignment = BoxContainer.ALIGNMENT_END
	_root.add_child(v)
	var what: String = {"range": T.t("BÃI THỬ SÚNG", "FIRING RANGE"), "weekly": T.t("TRÙM TUẦN", "WEEKLY BOSS"), "endless": T.t("VÔ TẬN", "ENDLESS"), "daily": T.t("THỬ THÁCH NGÀY", "DAILY CHALLENGE")}.get(opt.get("mode", ""), T.t("ẢI %d-%d", "STAGE %d-%d") % [(n - 1) / 10 + 1, (n - 1) % 10 + 1])
	v.add_child(Kit.outline(Kit.label(what, 40, Kit.AMBER, "head"), 8))
	var place := Kit.outline(Kit.label(str(region.vi if T.lang == "vi" else region.name).to_upper(), 84, Kit.TEXT, "title"), 12)
	place.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(place)
	v.add_child(Kit.tape(14))
	var q: Array = TIPS[(n * 7 + int(G.s.stats.kills)) % TIPS.size()]
	var tip := Kit.outline(Kit.label(T.t(q[0], q[1]), 34, Kit.TEXT, "body"), 6)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.custom_minimum_size.y = 130
	v.add_child(tip)
	var track := ColorRect.new()
	track.color = Color(1, 1, 1, 0.12)
	track.custom_minimum_size.y = 8
	track.clip_contents = true
	v.add_child(track)
	_bar = ColorRect.new()
	_bar.color = Kit.AMBER
	_bar.size = Vector2(220, 8)
	track.add_child(_bar)


func _process(dt: float) -> void:
	_t += dt
	var w: float = _bar.get_parent().size.x
	_bar.position.x = (0.5 - 0.5 * cos(_t * 2.6)) * maxf(0.0, w - _bar.size.x)


func leave() -> void:
	var tw := create_tween()
	tw.tween_interval(0.12)
	tw.tween_property(_root, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)
