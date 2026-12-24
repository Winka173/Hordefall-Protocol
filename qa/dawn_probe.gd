extends SceneTree
# Prints the floor under given points of the Dawn Field drawing and saves the
# sheet of floors without starting the game.
func _initialize():
	var Area=load("res://area.gd")
	var a=Area.new()
	a.id=29
	a.plan=load("res://area_dawn.gd").new()
	a.lay()
	a.drawing=a.bounds
	a.sheets()
	var zone=Area.made[29][2]
	for v in [[-60,80],[-60,130],[-100,120],[-100,50],[0,60],[-20,-4],[50,30]]:
		var c=zone.get_pixel(int(v[0]/Area.FINE+zone.get_width()*.5),int(v[1]/Area.FINE+zone.get_height()*.5))
		print(v," kind ",int(c.a*8.)," tint ",c.to_html())
	zone.convert(Image.FORMAT_RGB8)
	zone.save_png(OS.get_environment("QA_DIR").path_join("dawn-zones.png"))
	quit()
