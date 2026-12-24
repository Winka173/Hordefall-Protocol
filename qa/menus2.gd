extends "screens.gd"
# Pictures of the pages changed in docs/progress/menus-2.md. QA_LANG, QA_SHEET
# and QA_DESKTOP as in screens.gd. Sheets: qa/ui-14-<QA_SHEET>-<n>.png.
func still(n=3):
	for i in n:
		g.stage.tick(g,.05)
		await process_frame

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.hud.set_script(load("res://../qa/trace_hud.gd"))
	g.hud.game=g
	g.hud._ready()
	lang=int(OS.get_environment("QA_LANG")) if OS.has_environment("QA_LANG") else 1
	tag=OS.get_environment("QA_SHEET") if OS.has_environment("QA_SHEET") else "menus2"
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=not OS.has_environment("QA_DESKTOP")
	g.language=lang
	g.chosen_seed=5247
	g.account.credits=1240
	g.job=2
	g.title_time=9.
	await still()
	await note("title")
	g.choice("hq")
	await still()
	await note("brief")
	g.choice("forward")
	g.account.classes=[0,1,2]
	g.job=10
	await still()
	await note("brief-locked")
	g.job=2
	g.loading_action="deploy"
	await note("card")
	g.loading_action=""
	g.choice("deploy")
	g.choice("skip")
	g.tick(.02)
	g.choice("pause")
	await note("pause")
	g.choice("pause")
	g.kills=148
	g.run_time_total=431.
	g.armor=0
	g.hurt=0.
	g.player.health=5.
	g.injure(40,"FIRE",null,"enemy.33","slam")
	if g.state!="death":g.finish(false)
	await note("lost")
	g.op.s.won=true
	g.op.s.zones=[12,8,31,29]
	g.op.s.map=29
	g.state="victory"
	await note("won")
	g.choice("afterword")
	await note("details")
	g.choice("afterword")
	g.expedition_saved={}
	g.choice("again")
	check(g.state=="play" and g.op.enabled and g.op.s.job==2 and g.kills==0,"again goes straight out, state "+g.state)
	print("PASS []" if errors.is_empty() else "FAIL %s"%[errors])
	quit()
