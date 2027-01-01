extends Node
## Pictures and checks of the later screens: quests, difficulties and modes, branches, cards, the fork.

var out := "F:/HordefallAssets/qa"
var main: Node
var fails := 0


func check(ok: bool, what: String) -> void:
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		fails += 1


func wait(sec: float) -> void:
	await get_tree().create_timer(sec, true, false, true).timeout


func shot(name: String) -> void:
	await wait(1.2)
	get_viewport().get_texture().get_image().save_png("%s/ui2_%s.png" % [out, name])


func btn(root: Node, id: String) -> Button:
	return root.find_child(id, true, false) as Button


func _ready() -> void:
	main = get_parent()
	G.s = G.fresh()
	G.s.cleared = 10
	G.s.scrap = 18450
	G.s.blueprint = 12
	G.s.core = 4
	G.s.gem = 129
	for n in 10:
		G.s.stars[str(n + 1)] = 3 if n < 7 else 2
		if n < 4:
			G.s.elite[str(n + 1)] = true
	G.unlock_by_progress()
	G.s.arsenal.smg.lv = 60
	G.s.arsenal.smg.tier = 3
	G.s.arsenal.smg.branch = 0
	G.s.heroes.striker.lv = 41
	G.s.heroes.striker.rank = 2
	G.s.heroes.striker.ult = 1
	G.quest_add({"wins": 3, "kills": 260, "reacts": 12, "good": 9, "boss": 1})
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--lang="):
			T.lang = a.trim_prefix("--lang=")
			G.s.lang = T.lang
	main.go("shell", "home")
	await shot("home")
	var gems: int = G.s.gem
	check(Quests.pending() >= 3, "things wait in the quests: %d" % Quests.pending())
	btn(main.screen, "quests").pressed.emit()
	await shot("quests")
	btn(main.screen, "in0").pressed.emit()
	await wait(0.3)
	btn(main.screen, "d0").pressed.emit()
	await wait(0.3)
	btn(main.screen, "c0").pressed.emit()
	await wait(0.3)
	check(int(G.s.gem) == gems + 4, "check-in and a daily job paid 4 gems: %d -> %d" % [gems, int(G.s.gem)])
	check(int(G.s.scrap) == 18450 + 300, "the first star chest paid scrap")
	check(btn(main.screen, "in0").disabled and btn(main.screen, "d0").disabled, "nothing pays twice")
	main.go("shell", "heroes")
	await shot("heroes")
	main.go("shell", "armory")
	await shot("armory")
	main.go("shell", "stages")
	await wait(0.4)
	btn(main.screen, "diff_elite").pressed.emit()
	await shot("stages_elite")
	main.screen.page_node.brief(2)
	await shot("brief_elite")
	main.screen.close_popup()
	main.screen.page_node.mode_brief("daily")
	await shot("daily")
	main.screen.close_popup()
	main.screen.page_node.mode_brief("endless")
	await wait(0.4)
	btn(main.screen, "go").pressed.emit()
	await wait(2.0)
	var b: Battle = main.screen
	check(b.stage.mission == "endless", "endless started")
	b._offer_cards()
	await shot("cards")
	check(b.paused, "the fight waits for the card")
	btn(b, "card1").pressed.emit()
	await wait(0.4)
	check(b.cards.size() == 1 and not b.paused, "one card taken: %s" % str(b.cards))
	b.invuln = 0.0
	b.time = 83.0
	b.hurt_hero(99999.0, b.hpos + Vector2(0, 1))
	await wait(4.5)
	check(b.over, "the fall ends the endless run")
	await shot("result_endless")
	main.battle(2)
	await wait(2.5)
	b = main.screen
	check(b.steps[0].t == "fork" and b.fork.size() == 2, "stage 2 opens with a fork")
	await shot("fork")
	b.hpos = b.fork[1]
	await wait(0.5)
	check(b.wild and b.rules.size() == 1, "the red ring is the wild way: %s" % str(b.rules))
	print("UI2 %s, %d failed" % ["OK" if fails == 0 else "BAD", fails])
	get_tree().quit()
