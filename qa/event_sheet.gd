extends "event_life.gd"
# One sheet with the raised events and the returns, for the eye. Not headless.
const W2=480
const H2=320
var sheet
var at=0

func live(t,p=null,aim=null,el=-1):
	for i in roundi(t/.04):
		g.player.health=100.
		if p!=null:g.player.position=g.surface(g.resolve(p,.34))
		if aim!=null:
			g.aim=g.flat(g.player).direction_to(aim)
			g.mix.core=el
			g.firing=true
		g.mouse_mode=false
		g.tick(.04)
	g.firing=false

func take(name):
	for i in 12:g.track(.1)
	g.hud.queue_redraw()
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	var w=mini(img.get_width(),int(img.get_height()*1.5*.86))
	var crop=img.get_region(Rect2i((img.get_width()-w)/2,int(img.get_height()*.07),w,int(img.get_height()*.86)))
	crop.resize(W2,H2,Image.INTERPOLATE_LANCZOS)
	sheet.blit_rect(crop,Rect2i(0,0,W2,H2),Vector2i(at%4*W2,at/4*H2))
	printerr("NOTE picture ",at," ",name)
	at+=1
	sheet.save_jpg(ProjectSettings.globalize_path("res://../qa/event-sheet%s.jpg"%OS.get_environment("QA_TAG")),.9)

func begin(id,thread={},off=Vector2(2.6,3.4)):
	var j=fresh(id,thread)
	live(.5,j.pos+off)
	return e.current()

func run():
	g.sound.settings(false,false)
	P=g.op.director.Play
	sheet=Image.create(W2*4,H2*4,false,Image.FORMAT_RGB8)
	if OS.has_environment("QA_PLACES"):
		# Four events each on several grounds: does the place leave them in the open?
		for map in OS.get_environment("QA_PLACES").split(","):
			go(1,int(map),5247)
			g.expedition.phase=0
			for id in [68,55,46,11]:
				var j=begin(id)
				live(.6,j.pos+Vector2(2.4,3.))
				var q=j.pos
				printerr("NOTE place ",map," ",id," moved ",snappedf(g.resolve(q,1.2).distance_to(q),.01))
				await take("%s %d"%[map,id])
		quit()
		return
	go(int(OS.get_environment("QA_ROOM")) if OS.has_environment("QA_ROOM") else 0,int(OS.get_environment("QA_MAP")) if OS.has_environment("QA_MAP") else 2,5247)
	g.expedition.phase=0
	var off=Vector2(2.6,3.4)
	var j=begin(5)
	j.status="engaged"
	j.work=5.2
	live(1.6,j.pos+off)
	await take("medics")
	j=begin(9)
	live(2.6,j.pos+Vector2(3,4),j.pos+Vector2(-.7,-.2),0)
	await take("outpost burns")
	j=begin(11,{"id":11,"back":72})
	live(2.,j.pos+off,j.pos+Vector2(.2,-.2),1)
	await take("turret")
	j=begin(37)
	live(2.4,j.pos+off)
	await take("sac")
	live(1.8,j.pos+Vector2(3,3.6),j.pos,0)
	await take("sac burns")
	j=begin(46)
	live(1.,j.spots[1]+Vector2(2,2.6))
	await take("trail")
	live(.8,j.spots[-1]+Vector2(1.6,2.6))
	await take("cart")
	j=begin(50,{"id":50,"back":71})
	live(2.4,j.pos+Vector2(.6,1.2))
	await take("scientist")
	j=begin(55)
	live(1.6,j.spots[0]+Vector2(2.4,2.8),j.spots[0]+Vector2(0,-.6),1)
	await take("breaker")
	j=begin(58)
	live(2.,j.pos+Vector2(2.4,3.),P.seat(j),2)
	await take("cells")
	j=begin(68)
	live(2.,j.pos+Vector2(1.6,2.4))
	await take("wounded")
	j=begin(75)
	live(1.,j.pos+off)
	await take("ice")
	j.thaw=.93
	live(.9,j.pos+Vector2(2.6,3.6),P.seat(j),0)
	await take("out of the ice")
	j=begin(0,{"id":0,"back":68,"look":"c5"})
	live(2.5,j.pos+off)
	await take("on watch")
	j=fresh(24,{"id":24,"back":12})
	live(.6,j.pos+Vector2(1.6,2.6))
	await take("drone")
	j=begin(78,{"id":78,"back":30},Vector2(4,5))
	live(1.6,(e.current().spots[0] if e.current().spots else e.current().pos)+Vector2(2.4,3.2))
	await take("nest")
	quit()
