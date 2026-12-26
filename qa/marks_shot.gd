extends "flesh_shot.gd"
# One picture of every warning on the ground at once, with the display on and a
# find at the feet. QA_OUT, QA_MAPS, QA_HOURS as in flesh_shot.gd
const Mark=preload("res://telegraph.gd")
func run():
	g.sound.settings(false,false)
	g.setting_fx=false
	g.setting_music=false
	g.mobile=false
	g.mouse_mode=false
	g.chosen_seed=4415
	g.launching=true
	g.start(false,"expedition")
	g.choice("skip")
	visit(int(option("QA_MAPS","0")))
	place(option("QA_SPOT","start"))
	for z in g.enemies:z.queue_free()
	g.enemies.clear()
	sky(0,float(option("QA_HOURS","12")))
	g.state="play"
	g.preview=false
	var p=g.flat(g.player)
	g.bag.lay(g,{"kind":"gear","id":2,"rank":1,"pos":p+Vector2(.6,.5),"set":1})
	for i in 6:g.tick(.016)
	g.disc(p+Vector2(-5,-1.5),2.88,"f59643",.23,"crack")
	g.disc(p+Vector2(-3.5,3.4),1.41,"ff9741",.11,"crack")
	g.disc(p+Vector2(-7.4,3.),1.96,"bcf945",.24,"pool")
	for m in [[Mark.STAY,Vector2(4.4,-3.2),2.,"c2e954",3],[Mark.STAY,Vector2(7.6,1.),1.8,"ff7a30",4],[Mark.LEAVE,Vector2(3.6,3.6),1.9,"ff5a4a",0]]:
		var k=Mark.lay(g,g.level,m[0],p+m[1],m[2],m[3],{"time":.5,"duration":1.},m[4])
	var lane=Mark.lay(g,g.level,Mark.LANE,p+Vector2(1.5,-5.),1.,"ff4f8a",{"time":.6,"duration":1.},0,0,p+Vector2(-7,-5.6))
	g.banner=0.
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_jpg(option("QA_OUT","user://marks")+".jpg",.93)
	print("PASS []")
