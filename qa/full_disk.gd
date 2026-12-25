extends "operation.gd"
# A save that cannot be written whole leaves the last good one in place.
func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	g.preview=false
	g.best=111
	g.save_game()
	g.best=222
	g.save_game()
	var at="user://"+g.file_for("player")
	var good=FileAccess.get_file_as_bytes(at)
	check(good.size()>50,"no save")
	check(g.written("user://probe",good) and FileAccess.get_file_as_bytes("user://probe")==good,"copy differs")
	# A folder in the way stands for a disk that refuses the file.
	DirAccess.remove_absolute("user://"+g.file_for("pending"))
	DirAccess.make_dir_absolute("user://"+g.file_for("pending"))
	g.best=333
	g.save_game()
	check(FileAccess.get_file_as_bytes(at)==good,"good save lost")
	g.best=0
	g.read_save()
	check(g.best==222,"read back %d"%g.best)
	DirAccess.remove_absolute("user://"+g.file_for("pending"))
	# A save cut short falls back to the one before it.
	var f=FileAccess.open(at,FileAccess.WRITE)
	f.store_buffer(good.slice(0,good.size()/2))
	f.close()
	g.read_save()
	check(g.best==111,"no fallback %d"%g.best)
	var t=Time.get_ticks_usec()
	for i in 10:g.save_game()
	print("save ",(Time.get_ticks_usec()-t)/10000.," ms")
	g.preview=true
	await done()
