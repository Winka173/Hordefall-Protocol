extends RefCounted

# A finger owns exactly one stick until it lifts. A swipe starting on a
# nearby combat button can become a stick gesture before the button fires.
const DRAG=23.
const NEAR_STICK=["cast","switch","current_gun","reload","tool","dash"]
var taps={}

func movement(g,p):
	return (p.x<g.get_viewport().get_visible_rect().size.x*.5)!=g.left_handed

func drag(g,id,p):
	var reach=84.*g.stick_scale
	if id==g.throw_id:g.throw_vec=p-g.throw_origin
	elif id==g.move_id:g.stick=((p-g.move_base)/reach).limit_length()
	elif id==g.aim_id:g.cross=((p-g.aim_base)/reach).limit_length()

func begin(g,id,p,move):
	if move:
		if g.move_id>=0:return
		g.move_id=id
		g.move_base=g.hud.stick_pos(0) if g.fixed_sticks else p
	else:
		if g.aim_id>=0:return
		g.aim_id=id
		g.aim_base=g.hud.stick_pos(1) if g.fixed_sticks else p
		g.mouse_mode=false
	if g.fixed_sticks:drag(g,id,p)

func release(g,e):
	var id=e.index
	if taps.has(id):
		var tap=taps[id]
		taps.erase(id)
		if not e.canceled and g.state=="play" and tap.origin.distance_to(e.position)<DRAG and tap.action!="current_gun":
			g.choice(tap.action)
	if id==g.throw_id:
		g.throw_id=-1
		if not e.canceled and g.state=="play":
			var old=g.aim
			if g.throw_vec.length()>28:g.aim=Vector2(g.throw_vec.x,g.throw_vec.y*1.48).normalized()
			g.throw_part()
			g.aim=old
		g.throw_vec=Vector2.ZERO
	if id==g.move_id:
		g.move_id=-1
		g.stick=Vector2.ZERO
	if id==g.aim_id:
		g.aim_id=-1
		g.cross=Vector2.ZERO

func handle(g,e):
	var p=e.position
	var id=e.index
	if e is InputEventScreenDrag:
		if g.state!="play":return
		if taps.has(id):
			var tap=taps[id]
			if tap.origin.distance_to(p)<DRAG:return
			taps.erase(id)
			begin(g,id,tap.origin,tap.move)
		drag(g,id,p)
		return
	g.mobile=true
	g.controller=false
	if not e.pressed or e.canceled:
		release(g,e)
		return
	if g.state!="play":
		g.hud.hit(p)
		return
	var move=movement(g,p)
	for entry in g.hud.actions:
		if not entry[0].has_point(p):continue
		var action=entry[1]
		if action=="throw":
			if g.throw_id<0:
				g.throw_id=id
				g.throw_origin=p
				g.throw_vec=Vector2.ZERO
		elif action in NEAR_STICK and (g.move_id if move else g.aim_id)<0:
			taps[id]={"origin":p,"action":action,"move":move}
		elif action!="current_gun":g.choice(action)
		return
	if g.three_pause and g.move_id>=0 and g.aim_id>=0:
		g.pause()
		return
	begin(g,id,p,move)
