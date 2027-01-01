extends SceneTree
## Shop and adverts with every answer faked. Run:
##   godot --headless --path mobile -s res://qa/rel_market_test.gd -- --save=rel_market
var passed := 0
var failed := 0


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, what: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		print("FAIL ", what)


func run() -> void:
	var g = root.get_node("G")
	var m = root.get_node("Market")
	if g.path == "user://save.json":
		print("MARKET refuses to run on the player's save: add -- --save=rel_market")
		quit(2)
		return
	g.s = g.fresh()
	m.client = null
	check(not m.open() and m.price("hordefall_gems_s") == "", "no store on a desk: nothing is sold, no price")
	m.buy("hordefall_gems_s")
	check(int(g.s.gem) == 20, "a buy without a store takes and gives nothing")
	m.use_fake()
	var gem := int(g.s.gem)
	var scrap := int(g.s.scrap)
	# every pack, exactly what it says
	for row in [["hordefall_gems_s", 30], ["hordefall_gems_m", 180], ["hordefall_gems_l", 400], ["hordefall_gems_xl", 900]]:
		for i in 2:
			m.buy(row[0])
			gem += row[1]
			check(int(g.s.gem) == gem, "%s gives %d each time" % row)
	for i in 2:
		m.buy("hordefall_starter")
	gem += 60
	check(int(g.s.gem) == gem and int(g.s.scrap) == scrap + 2000 and m.has("hordefall_starter"), "starter once: 60 gems, 2000 scrap")
	check(not g.s.heroes.sniper.own, "sharpshooter locked at the start")
	for i in 2:
		m.buy("hordefall_hero_pack")
	gem += 100
	check(int(g.s.gem) == gem and g.s.heroes.sniper.own and m.has("hordefall_hero_pack"), "hero pack once: hero and 100 gems")
	# already unlocked by play: gems instead
	g.s.owned.erase("hero_pack")
	m.buy("hordefall_hero_pack")
	gem += 300
	check(int(g.s.gem) == gem, "hero already owned: 100 + 200 gems")
	# daily gifts
	check(m.gems_left() == 3 and m.scrap_left() == 3, "three claims a day")
	m.fake_finish = false
	await m.claim_gems()
	await m.claim_scrap()
	check(int(g.s.gem) == gem and m.gems_left() == 3 and m.scrap_left() == 3, "advert not finished: nothing, no claim used")
	m.fake_finish = true
	scrap = int(g.s.scrap)
	for i in 6:
		await m.claim_gems()
		await m.claim_scrap()
	gem += 6
	check(int(g.s.gem) == gem and m.gems_left() == 0, "gems stop after 3 claims of 2")
	check(int(g.s.scrap) == scrap + 3 * m.free_scrap() and m.scrap_left() == 0, "scrap stops after 3 claims")
	# the buttons are off when the day is used up
	var shop: Control = load("res://src/shop.gd").new()
	root.add_child(shop)
	await process_frame
	var buttons := shop.find_children("*", "Button", true, false)
	check(buttons.size() == 2 + m.ORDER.size(), "shop shows 2 gifts and every pack: %d" % buttons.size())
	check(buttons[0].disabled and buttons[1].disabled, "gift buttons off when used up")
	check(buttons[2 + m.ORDER.find("hordefall_starter")].disabled, "owned pack button off")
	check(not buttons[2 + m.ORDER.find("hordefall_gems_s")].disabled, "bags stay on sale")
	g.s.ads.day = "2000-01-01"
	check(m.gems_left() == 3 and m.scrap_left() == 3, "a new day brings the claims back")
	g.s.ads.day = "2999-01-01"
	g.s.ads.gem = 3
	check(m.gems_left() == 0, "a clock turned back does not reset")
	# revive and double
	m.fake_finish = false
	check(not await m.offer_revive() and m.can_revive(), "revive: closed early gives nothing and stays offered")
	m.fake_finish = true
	check(await m.offer_revive(), "revive watched")
	check(not await m.offer_revive(), "only one revive a stage")
	scrap = int(g.s.scrap)
	m.fake_finish = false
	check(not await m.offer_double(150) and int(g.s.scrap) == scrap, "double: closed early pays nothing")
	m.fake_finish = true
	check(await m.offer_double(150) and int(g.s.scrap) == scrap + 150, "double pays the reward again")
	check(not await m.offer_double(150) and int(g.s.scrap) == scrap + 150, "double only once")
	await m.after_result()
	check(m.can_revive() and m.can_double(), "next stage offers both again")
	# interstitial rules
	g.s.ads.rounds = 0
	m.fake_shown = 0
	m.last_between = -9999.0
	g.s.cleared = 4
	for i in 6:
		await m.after_result()
	check(m.fake_shown == 0, "none before 5 stages")
	g.s.cleared = 5
	g.s.ads.rounds = 0
	for i in 2:
		await m.after_result()
	check(m.fake_shown == 0, "not on the 1st and 2nd result")
	await m.after_result()
	check(m.fake_shown == 1, "on the 3rd")
	for i in 3:
		await m.after_result()
	check(m.fake_shown == 1, "not twice within 150 s")
	m.last_between -= 151.0
	for i in 3:
		await m.after_result()
	check(m.fake_shown == 2, "again after 150 s")
	# remove ads
	m.buy("hordefall_noads")
	check(m.no_ads(), "ads bought off")
	m.last_between = -9999.0
	for i in 9:
		await m.after_result()
	check(m.fake_shown == 2, "no interstitial after Remove ads")
	g.s.ads.day = "2000-01-01"
	m.fake_finish = false
	gem = int(g.s.gem)
	for i in 5:
		await m.claim_gems()
	check(int(g.s.gem) == gem + 6 and m.gems_left() == 0, "Remove ads: gifts come at once, limit stays")
	# Play sends purchases again at every start
	gem = int(g.s.gem)
	var owned := {"response_code": 0, "purchases": [{"purchase_state": 1, "purchase_token": "a",
		"is_acknowledged": true, "product_ids": ["hordefall_noads", "hordefall_starter", "hordefall_hero_pack"]}]}
	m.on_purchases(owned)
	check(int(g.s.gem) == gem, "owned goods are not granted twice")
	var bag := {"response_code": 0, "purchases": [{"purchase_state": 1, "purchase_token": "b", "product_ids": ["hordefall_gems_s"]}]}
	m.on_purchases(bag)
	m.on_purchases(bag)
	check(int(g.s.gem) == gem + 30, "one token is granted once")
	gem = int(g.s.gem)
	m.on_purchases({"response_code": 0, "purchases": [{"purchase_state": 2, "purchase_token": "c", "product_ids": ["hordefall_gems_s"]}]})
	m.on_purchases({"response_code": 6, "purchases": []})
	check(int(g.s.gem) == gem, "pending or failed answers give nothing")
	# a reinstall gets its one-time goods back
	g.s = g.fresh()
	m.on_purchases(owned)
	check(m.has("hordefall_noads") and m.has("hordefall_starter") and g.s.heroes.sniper.own, "restore after reinstall")
	# the save keeps it all
	m.on_purchases(bag)
	var kept := [int(g.s.gem), g.s.owned.duplicate(), g.s.tokens.duplicate()]
	g.load_game()
	check(int(g.s.gem) == kept[0] and g.s.owned == kept[1] and g.s.tokens == kept[2], "owned and tokens survive a restart")
	m.on_purchases(bag)
	check(int(g.s.gem) == kept[0], "still granted once after a restart")
	var acc: Control = load("res://src/account.gd").new()
	root.add_child(acc)
	await process_frame
	await process_frame
	check(acc.find_children("*", "Button", true, false).size() == 1 and acc.custom_minimum_size.y > 100, "account block builds, signed out")
	shop.free()
	acc.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
	print("MARKET passed=", passed, " failed=", failed)
	quit(int(failed > 0))
