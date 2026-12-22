# Run once with the 1.8 project and then with this checkout, using the same
# isolated profile. No game data or signing keys are required in the repo.
extends SceneTree
var g
var errors=[]
func _initialize():
	if not "profile-migration-19" in OS.get_user_data_dir():
		push_error("APPDATA must be an isolated profile-migration-19 directory")
		quit(1)
		return
	g=preload("res://main.tscn").instantiate()
	g.preview=true
	root.add_child(g)
	run.call_deferred()

func check(condition,label):
	if not condition:errors.append(label)

func run():
	g.setting_fx=false
	g.setting_music=false
	g.sound.settings(false,false)
	if ProjectSettings.get_setting("application/config/version")=="1.8.0":
		g.account.research=[0,1,3]
		g.account.mastery[2]=90
		g.chosen_seed=6418
		g.job=2
		g.launching=true
		g.start(false,"expedition")
		g.choice("skip")
		g.expedition.phase=5
		g.op.threat.boss(g,Vector2(3.,-1.),1)
		g.current_boss.health=523
		g.current_boss.shield=132.
		g.lob(Vector2.ZERO,Vector2(4.,1.2),58,.75)
		g.preview=false
		g.checkpoint()
		g.preview=true
		print("1.8 checkpoint saved")
	else:
		g.preview=false
		g.read_save()
		g.preview=true
		g.choice("hq")
		check(g.state=="play" and g.op.enabled and g.run_seed==6418,"legacy operation")
		check(g.account.research==[0,1,3] and g.account.mastery.get(2,0)==90,"profile")
		check(g.current_boss.health==523 and g.current_boss.shield==132.,"warden")
		check(g.current_boss.has_meta("alpha_state") and g.current_boss.guard.visible,"rig")
		check(g.incidents.any(func(e):return e[1]=="shell" and e[8]=="BLAST"),"legacy shell")
		for i in 35:g.tick(.03)
		check(g.op.s.sources.has("BLAST"),"old projectile")
		g.checkpoint()
		g.menu()
		g.choice("hq")
		check(g.current_boss.has_meta("alpha_state") and g.op.s.sources.has("BLAST"),"second restore")
		print("1.9 loaded 1.8 checkpoint with Warden, shell, research and mastery")
	g.menu()
	await process_frame
	print("PASS " if not errors else "FAIL ",errors)
	quit(int(not errors.is_empty()))
