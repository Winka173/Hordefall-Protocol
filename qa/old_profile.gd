extends "operation.gd"
# A whole player.cfg written by an earlier build must open: every record and
# option kept, the waiting run playable, and a second save must hold the same.
#   QA_PROFILE=<path of a COPY of player.cfg>   The original is never opened.
func kept(old,new,where):
	for key in old:
		if not new.has(key):
			errors.append(where+"."+str(key)+" is gone")
		elif old[key] is Dictionary and new[key] is Dictionary:kept(old[key],new[key],where+"."+str(key))
		elif old[key] is Array and new[key] is Array:
			if new[key].size()<old[key].size():errors.append(where+"."+str(key)+" is shorter")
		elif typeof(old[key]) in [TYPE_INT,TYPE_FLOAT] and new[key]<old[key]:errors.append("%s.%s fell from %s to %s"%[where,key,old[key],new[key]])

func reopen():
	g.account=g.Operation.account()
	g.expedition_saved={}
	g.saved={}
	g.preview=false
	g.read_save()
	g.preview=true

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.sound.settings(false,false)
	var path=OS.get_environment("QA_PROFILE")
	var old=ConfigFile.new()
	check(old.load(path)==OK,"no profile to open")
	if errors:
		await done()
		return
	DirAccess.copy_absolute(path,ProjectSettings.globalize_path("user://player.cfg"))
	reopen()
	kept(old.get_value("profile","account"),g.account,"account")
	for key in old.get_section_keys("options"):
		var was=old.get_value("options",key)
		var now=g.get(key)
		if was is Array:check(now is Array and now.size()>=was.size(),"option "+key)
		elif was is Dictionary:kept(was,now,key)
		else:check(typeof(now)==typeof(was) and now==was,"option %s was %s, is %s"%[key,was,now])
	var run_data=old.get_value("profile","expedition",{})
	print("waiting run: ",run_data.get("room","none"),", ",roundi(run_data.get("elapsed",0.))," s, kills ",run_data.get("kills",0))
	g.setting_fx=false
	g.setting_music=false
	g.menu()
	await snap("old-menu")
	if run_data:
		g.start(true,"expedition")
		if g.state=="pause":g.choice("resume")
		check(g.state=="play","waiting run opens as "+g.state)
		check(g.kills==run_data.kills and g.room==run_data.room,"waiting run differs")
		print("guns ",g.primary," / ",run_data.get("primary"),"; foes ",g.enemies.size())
		await snap("old-run")
		for i in 300:
			g.player.health=120.
			g.tick(1./30.)
			if i%60==0:await process_frame
		check(g.state=="play","waiting run stops as "+g.state)
		await snap("old-run-later")
	# Written by this build and read again
	g.preview=false
	g.checkpoint()
	g.preview=true
	g.menu()
	reopen()
	kept(old.get_value("profile","account"),g.account,"second account")
	if run_data:
		g.start(true,"expedition")
		if g.state=="pause":g.choice("resume")
		check(g.state=="play","second open "+g.state)
	await done()
