extends SceneTree

# Bake the native splash once. Run with --resolution 1440x810.
func _initialize():
	var card=Splash.new()
	card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.process_mode=Node.PROCESS_MODE_DISABLED
	root.add_child(card)
	save_frame.call_deferred()

func save_frame():
	await process_frame
	await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	if frame.get_size()!=Vector2i(1440,810):
		printerr("Use --resolution 1440x810")
		quit(1)
		return
	var result=frame.save_png("res://startup.png")
	print("Splash frame ",frame.get_size()," result ",result)
	quit(result)

class Splash extends Control:
	const EMBLEM=preload("res://icon.png")
	const FONT=preload("res://BarlowCondensed-ExtraBold.ttf")
	const GOLD=Color("ffe45c")
	const PAPER=Color("fff1da")
	var elapsed=0.
	var status="LOADING"

	func title(text,center,px,tint):
		draw_string(FONT,center+Vector2(-380,px*.35),text,HORIZONTAL_ALIGNMENT_CENTER,760,px,tint)

	func _draw():
		draw_rect(Rect2(Vector2.ZERO,size),Color("191617"))
		var c=size*.5
		var dark=Color("231f20")
		draw_rect(Rect2(0,c.y-298,size.x,568),dark)
		for y in [-298,270]:
			draw_line(Vector2(0,c.y+y),Vector2(size.x,c.y+y),Color("453c34"),2.)
		for sign in [-1.,1.]:
			var p=c+Vector2(0,-140)
			draw_line(p+Vector2(sign*133,0),p+Vector2(sign*411,0),Color("534535"),2.)
			draw_line(p+Vector2(sign*133,0),p+Vector2(sign*163,0),GOLD,3.)
		draw_texture_rect(EMBLEM,Rect2(c-Vector2(104,244),Vector2(208,208)),false)
		title("HORDEFALL",c+Vector2(0,18),94,GOLD)
		title("PROTOCOL",c+Vector2(0,94),67,PAPER)
		for i in 17:
			var x=c.x-202.+i*24.
			var y=c.y+165
			var phase=fposmod(elapsed*.64-i/17.,1.)
			var color=Color("534336").lerp(GOLD,clampf(1.-phase*3.,0.,1.))
			draw_line(Vector2(x,y+10),Vector2(x+10,y),color,10.)
		title(status,c+Vector2(0,218),23,PAPER)
		title("FLIGHT  07     /     "+str(ProjectSettings.get_setting("application/config/version")),c+Vector2(0,327),19,Color("b7a28c"))
