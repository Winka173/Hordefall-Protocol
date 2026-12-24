extends "landmarks.gd"
# The ground sheets read back from the device equal the painted ones.
func run():
	g.sound.settings(false,false)
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	var Area=g.Area
	var rows=[]
	var spent=[]
	for k in 2:
		Area.made.clear()
		var t=Time.get_ticks_msec()
		visit(8)
		spent.append(Time.get_ticks_msec()-t)
		var m=Area.made[8]
		rows.append([m[0],m[1].get_data(),m[2].get_data()])
	check(rows[0]==rows[1],"sheets differ")
	# The painting itself, then the reading, without the rest of the map.
	var area=g.arena.area
	var alone=[]
	for k in 6:
		Area.made.clear()
		area.bytes=PackedByteArray()
		if k%2==0:DirAccess.remove_absolute(area.sheet_file())
		var t=Time.get_ticks_msec()
		area.sheets()
		alone.append(Time.get_ticks_msec()-t)
	print("SHEET load ms ",spent," painted and read in turn ",alone)
	await done()
