extends SceneTree
## The cloud save against the real backend, with a throwaway password account in place of Google sign-in.
## CLOUD_EMAIL and CLOUD_PASSWORD come from the environment (backend/cloud_test.py sets them up and removes them).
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
	var c = root.get_node("Cloud")
	if g.path == "user://save.json":
		print("CLOUD refuses to run on the player's save: add -- --save=rel_cloud")
		quit(2)
		return
	c.set_process(false)
	c.forget()
	g.s = g.fresh()
	var login := {"email": OS.get_environment("CLOUD_EMAIL"), "password": OS.get_environment("CLOUD_PASSWORD")}
	var stranger: Array = await c.ask(c.GET, "/rest/v1/saves?select=user_id")
	check(stranger[0] in [401, 403] or (stranger[0] == 200 and stranger[1] is Array and stranger[1].is_empty()), "a stranger reads nothing: %s" % stranger[0])
	var enter: Array = await c.ask(c.POST, "/auth/v1/token?grant_type=password", login)
	check(c.keep(enter) and c.signed() and c.session.id != "", "signed in: %s" % enter[0])
	# first meeting: nothing in the cloud, so this phone's save goes up
	g.s.cleared = 7
	g.s.scrap = 4321
	g.s.stars = {"1": 3, "2": 2}
	await c.meet(true)
	var row = await c.pull()
	check(row is Dictionary and c.score(c.unpack(row)) == [7, 5], "the save reached the cloud")
	var other: Array = await c.ask(c.GET, "/rest/v1/saves?select=user_id")
	check(other[0] in [401, 403] or (other[1] is Array and other[1].is_empty()), "the publishable key alone still reads nothing")
	var forged: Array = await c.ask(c.POST, "/rest/v1/saves", {"user_id": "00000000-0000-0000-0000-000000000000", "data": {}}, c.session.access)
	check(forged[0] in [401, 403], "cannot write another player's row: %s" % forged[0])
	# a fresh sign-in with a different save asks; keeping the phone overwrites the cloud
	g.s.cleared = 9
	await c.meet(true)
	check(not c.choice.is_empty(), "two different saves: the player is asked")
	await c.keep_here()
	row = await c.pull()
	check(c.score(c.unpack(row)) == [9, 5] and c.choice.is_empty(), "keeping the phone overwrites the cloud")
	# a new phone takes the cloud save without asking, keeping its own settings
	g.s = g.fresh()
	g.s.lang = "en"
	c.synced = ""
	await c.meet(true)
	check(int(g.s.cleared) == 9 and int(g.s.scrap) == 4321 and g.s.lang == "en" and c.choice.is_empty(), "a new phone takes the cloud save")
	# signed in already: the one further along wins, both ways
	g.s.cleared = 12
	await c.meet()
	row = await c.pull()
	check(c.score(c.unpack(row)) == [12, 5], "a phone that is ahead saves itself")
	g.s.cleared = 3
	await c.meet()
	check(int(g.s.cleared) == 12, "a phone that is behind takes the cloud")
	# same distance, only this phone changed (spent money): it goes up without asking
	g.s.scrap = 100
	await c.meet()
	row = await c.pull()
	check(int(c.unpack(row).scrap) == 100 and c.choice.is_empty(), "same distance, local change saved")
	# split: one has more stages, the other more stars
	g.s.cleared = 10
	g.s.stars = {"1": 3, "2": 3, "3": 3}
	await c.meet()
	check(not c.choice.is_empty(), "a split is asked about")
	c.keep_cloud()
	check(int(g.s.cleared) == 12, "choosing the cloud takes it")
	# a purchase made on this phone is not dropped by the cloud
	g.s.owned = {"noads": true}
	g.s.cleared = 1
	await c.meet()
	check(int(g.s.cleared) == 12 and g.s.owned.get("noads", false), "adopting keeps what this phone bought")
	# the session refreshes itself
	c.session.until = 0.0
	check(await c.bearer() != "", "the pass is renewed with the refresh token")
	# delete: row and sign-in gone
	var token: String = c.session.access
	var who: String = c.session.id
	check(await c.erase() and not c.signed(), "account deleted")
	var after: Array = await c.ask(c.GET, "/rest/v1/saves?select=user_id&user_id=eq." + who, null, token)
	check(after[0] != 200 or (after[1] is Array and after[1].is_empty()), "no row is left: %s" % after[0])
	var again: Array = await c.ask(c.POST, "/auth/v1/token?grant_type=password", login)
	check(again[0] != 200, "the deleted account cannot sign in")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(c.file))
	print("CLOUD passed=", passed, " failed=", failed)
	quit(int(failed > 0))
