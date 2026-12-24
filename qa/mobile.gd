extends "operation.gd"

func finger(id,p,down,cancel=false):
	var e=InputEventScreenTouch.new()
	e.index=id
	e.pressed=down
	e.position=p
	e.canceled=cancel
	g._input(e)

func drag(id,p):
	var e=InputEventScreenDrag.new()
	e.index=id
	e.position=p
	g._input(e)

func spot(name):
	for a in g.hud.actions:
		if a[1]==name:return a[0].get_center()
	check(false,"missing "+name)
	return Vector2.ZERO

func clear_of_buttons():
	var h=g.hud
	for left in [true,false]:
		g.left_handed=left
		await snap("touch-bounds")
		for k in [.8,1.,1.2]:
			g.stick_scale=k
			for dx in [-48,0,48]:
				for dy in [-48,0,48]:
					for side in 2:
						g.stick_offset[side]=Vector2(dx,dy)
						var pos=h.stick_pos(side)
						for a in h.actions:
							var r=a[0]
							check(pos.distance_to(pos.clamp(r.position,r.end))>=89.*k,"overlap "+a[1]+" "+str([pos,side,k]))
	g.stick_offset=[Vector2.ZERO,Vector2.ZERO]
	g.stick_scale=1.
	g.left_handed=false

func run():
	g.setting_music=false
	g.setting_fx=false
	g.sound.settings(false,false)
	g.mobile=true
	g.chosen_seed=47102
	g.job=2
	g.choice("hq")
	g.choice("practice_build")
	# Parts and their throw button are still what a real run uses.
	g.mix.open=false
	g.choice("return")
	await snap("touch")
	await clear_of_buttons()
	var cast=spot("cast")
	var b=g.op.build
	var gun=g.gun
	finger(0,cast,true)
	drag(0,cast+Vector2(120,-55))
	check(g.move_id==0 and g.stick.x>.7 and not b.s.active,"cast swallowed movement")
	var switch=spot("switch")
	finger(1,switch,true)
	drag(1,switch+Vector2(-105,-45))
	check(g.aim_id==1 and g.cross.x<-.7 and g.gun==gun,"switch swallowed aim")
	finger(2,cast,true)
	finger(2,cast,false)
	check(b.s.active>0 and g.state=="play","cast while holding")
	await snap("touch-dual")
	finger(3,g.hud.view*.5,true)
	check(g.state=="pause" and g.move_id==-1 and g.aim_id==-1 and g.stick==Vector2.ZERO and g.cross==Vector2.ZERO,"three-finger pause")
	g.pause()
	await snap("touch-return")
	finger(0,switch,true)
	finger(0,switch,false,true)
	check(g.gun==gun,"canceled switch")
	finger(0,switch,true)
	finger(0,switch,false)
	check(g.gun==0,"tap switch")
	g.left_handed=true
	g.fixed_sticks=true
	g.stick_scale=1.2
	await snap("touch-southpaw")
	check(g.hud.stick_hint(false).contains("with the right stick") and g.hud.stick_hint(true).begins_with("RIGHT"),"left handed tips")
	g.controller=true
	check(g.hud.stick_hint(false).contains("with the left stick") and g.hud.stick_hint(true).begins_with("LEFT"),"gamepad tips")
	g.controller=false
	var middle=g.hud.view.x*.5
	check(spot("switch").x<middle and spot("reload").x<middle,"mirrored guns")
	check(spot("tool").x>middle and spot("dash").x>middle and spot("cast").x>middle,"mirrored abilities")
	var move=g.hud.stick_pos(0)
	var aim=g.hud.stick_pos(1)
	var outside=Vector2(g.hud.left+3,aim.y)
	finger(7,outside,true)
	check(g.aim_id==-1,"off-stick tap fired")
	finger(7,outside,false)
	g.fixed_sticks=false
	var saved_left=g.hud.left
	g.hud.left=outside.x+40
	finger(7,outside,true)
	check(g.aim_id==-1,"unsafe-area tap fired")
	finger(7,outside,false)
	g.hud.left=saved_left
	g.fixed_sticks=true
	finger(2,move+Vector2(60,0),true)
	finger(3,move+Vector2(30,0),true)
	check(g.aim_id<0 and g.stick.x>.5,"second movement touch became a shot")
	finger(3,move,false)
	finger(1,aim+Vector2(0,75),true)
	check(g.move_id==2 and g.aim_id==1 and g.cross.y>.6,"fixed southpaw")
	finger(2,move,false,true)
	finger(1,aim,false,true)
	finger(0,cast,true)
	g.pause()
	finger(0,cast,false)
	check(g.touch.taps.is_empty(),"pending tap survived pause")
	g.choice("options")
	g.choice("advanced")
	g.choice("touch_layout")
	var home=g.hud.stick_pos(0)
	finger(1,home,true)
	drag(1,home+Vector2(-90,10))
	finger(1,home+Vector2(-90,10),false)
	check(g.hud.stick_pos(0).x<home.x-80,"layout drag")
	g.choice("stick_opacity")
	g.language=1
	await snap("touch-editor")
	check(is_equal_approx(g.stick_opacity,.4),"opacity")
	var offset=g.stick_offset[0]
	finger(1,g.hud.stick_pos(0),true)
	drag(1,home)
	finger(1,home,false,true)
	check(g.stick_offset[0]==offset,"interrupted layout drag")
	g.choice("reset_layout")
	check(g.stick_offset[0]==Vector2.ZERO and g.stick_opacity==1.,"reset layout")
	g.pause()
	check(g.state=="advanced","exit layout")
	g.pause()
	g.pause()
	g.language=0
	check(g.state=="pause","settings exit")
	g.choice("defaults")
	check(not g.left_handed and not g.fixed_sticks and g.stick_scale==1.,"reset touch")
	g.pause()
	g.parts.assign([0])
	g.ranks.assign([1])
	await snap("touch-rack")
	var origin=g.hud.stick_pos(0)+Vector2(30,0)
	var aim_origin=g.hud.stick_pos(1)
	var toss=spot("throw")
	finger(0,origin,true)
	drag(0,origin+Vector2(330,0))
	finger(1,aim_origin,true)
	drag(1,aim_origin+Vector2(0,-175))
	# The movement stick trails the thumb, the aiming stick stays put.
	check(g.move_base.x>origin.x+200. and g.stick==Vector2.RIGHT and g.cross==Vector2.UP,"floating sticks beyond radius")
	finger(2,toss,true)
	drag(2,toss+Vector2(90,0))
	finger(2,toss,false,true)
	check(g.throw_id==-1 and g.parts.size()==1,"canceled throw consumed a part")
	finger(2,toss,true)
	drag(2,toss+Vector2(90,0))
	finger(2,toss+Vector2(90,0),false)
	check(g.throw_id==-1 and g.parts.is_empty() and g.stick==Vector2.RIGHT and g.cross==Vector2.UP,"independent throw")
	var other=spot("switch")
	finger(2,other,true)
	finger(2,other,false)
	check(g.gun==gun and g.move_id==0 and g.aim_id==1,"third finger switch")
	finger(1,aim_origin,false)
	check(g.cross==Vector2.ZERO and g.stick==Vector2.RIGHT,"release aim only")
	finger(0,origin,false)
	check(g.stick==Vector2.ZERO,"release movement")
	g.parts.assign([0,1])
	g.ranks.assign([1,1])
	g.left_handed=true
	g.mix.open=true
	await snap("touch-grenade")
	var pin=spot("throw")
	finger(4,pin,true)
	finger(4,pin,false)
	check(g.mix.ready>0. and g.mix.lobs.size()==1 and g.parts.size()==2,"grenade tap")
	g.mix.clear()
	g.mix.open=false
	await snap("touch-equipped")
	var slot=spot("slot_1")
	check(spot("throw").x<g.hud.view.x*.5,"mirrored throw")
	finger(4,slot,true)
	finger(4,slot,false)
	check(g.selected==1 and g.parts.size()==2,"slot tap")
	# The chosen part moves into the throw button.
	await snap("touch-chosen")
	slot=spot("throw")
	var goal=slot+Vector2(92,-123)
	finger(4,slot,true)
	drag(4,goal)
	await snap("touch-throw")
	check(g.touch.throwing(g) and g.throw_radius(g.touch.throw_kind)==4.66,"preview radius")
	drag(4,slot)
	await snap("touch-cancel")
	finger(4,slot,false)
	check(g.parts.size()==2 and g.throw_id==-1,"drag back consumed part")
	finger(4,slot,true)
	drag(4,goal)
	g.preview=false
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	g.preview=true
	finger(4,goal,false)
	check(g.state=="pause" and g.parts.size()==2 and g.throw_id==-1,"focus cancels throw")
	g.pause()
	await snap("touch-unpaused")
	finger(4,slot,true)
	drag(4,goal)
	finger(4,goal,false)
	check(g.parts==[0],"slot drag threw wrong part")
	g.menu()
	g.choice("mode_range")
	await snap("touch-range")
	await clear_of_buttons()
	print("Mobile action bounds, twin sticks, swipes, taps, cancel, pause, fixed, left hand and range")
	await done()
