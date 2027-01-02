extends Node
## Checks the advert hooks with the fake store: revive after a fall, double scrap and the way out of the result screen.

var out := "F:/HordefallAssets/qa"
var b: Battle
var fails := 0


func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func find(root: Node, text: String) -> Button:
	for n in root.find_children("*", "Button", true, false):
		if text in (n as Button).text:
			return n
	return null


func _ready() -> void:
	G.s = G.fresh()
	Market.use_fake()
	Market.fake_finish = true
	var main := get_parent()
	main.battle(1)
	while main.waiting:
		await get_tree().process_frame
	b = main.screen
	await wait(2.0)
	check(Market.can_revive(), "a revive is on offer")
	b.hurt_hero(99999.0, b.hpos + Vector2(0, 1))
	check(b.dead, "the hero fell")
	await wait(3.0)
	get_viewport().get_texture().get_image().save_png(out + "/ads_revive.png")
	var yes := find(b, T.t("HỒI SINH", "REVIVE"))
	check(yes != null, "the revive prompt shows")
	check(b.paused, "the fight stands still while the prompt is open")
	if yes:
		yes.pressed.emit()
	await wait(1.0)
	check(not b.dead and b.hp > 0.0 and not b.over, "the hero is back: hp %d" % int(b.hp))
	check(not Market.can_revive(), "no second revive in the same stage")
	b.invuln = 0.0
	b.hurt_hero(99999.0, b.hpos + Vector2(0, 1))
	await wait(3.5)
	check(b.over, "the second fall ends the stage")
	await wait(2.5)
	var before: int = G.s.scrap
	var dbl := find(b, "+")
	check(dbl != null, "the result screen offers double scrap")
	get_viewport().get_texture().get_image().save_png(out + "/ads_result.png")
	if dbl:
		dbl.pressed.emit()
	await wait(0.5)
	check(int(G.s.scrap) > before, "scrap doubled: %d -> %d" % [before, int(G.s.scrap)])
	check(not Market.can_double(), "no second doubling")
	var camp := find(b, T.t("VỀ TRẠI", "CAMP"))
	if camp:
		camp.pressed.emit()
	await wait(1.0)
	check(main.screen != b and Market.can_revive(), "left to the camp, the offers are fresh again")
	print("ADS %s, %d failed" % ["OK" if fails == 0 else "BAD", fails])
	get_tree().quit()
