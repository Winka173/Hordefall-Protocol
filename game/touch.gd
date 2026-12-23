extends RefCounted

# A finger owns exactly one stick until it lifts. A swipe starting on a
# nearby combat button can become a stick gesture before the button fires.
const DRAG=23.
const NEAR_STICK=["cast","switch","current_gun","reload","tool","dash"]
var taps={}
var edit_id=-1
var edit_side=0
var edit_delta=Vector2.ZERO
var edit_original=Vector2.ZERO
var throw_slot=-1
var throw_kind=-1
var throw_button=false
var throw_pulled=false
var throw_start=0

func reset(g):
	taps.clear()
	if edit_id>=0:g.stick_offset[edit_side]=edit_original
	edit_id=-1
	throw_slot=-1
	throw_pulled=false

func edit_layout(g,e):
	if e is InputEventScreenDrag:
		if e.index==edit_id:
			var center=g.hud.limit_stick(edit_side,e.position+edit_delta)
			g.stick_offset[edit_side]=center-g.hud.stick_home(edit_side)
		return
	if not e.pressed or e.canceled:
		if edit_id==e.index:
			if e.canceled:g.stick_offset[edit_side]=edit_original
			edit_id=-1
		return
	if edit_id>=0:return
	for side in 2:
		var delta=g.hud.stick_pos(side)-e.position
		if delta.length()>95.*g.stick_scale:continue
		edit_delta=delta
		edit_side=side
		edit_original=g.stick_offset[side]
		edit_id=e.index
		return
	g.hud.hit(e.position)

func pull(g,p):
	g.throw_vec=p-g.throw_origin
	if g.throw_vec.length()>=28.:throw_pulled=true

func throwing(g):
	return g.throw_id>=0 and throw_slot>=0 and throw_slot<g.parts.size() and g.parts[throw_slot]==throw_kind and not g.convoy.driving

func throw_direction(g):
	if g.throw_vec.length()<28.:return g.aim
	return Vector2(g.throw_vec.x,g.throw_vec.y*1.48).normalized()

func finish_throw(g,e):
	var valid=throwing(g) and not e.canceled and g.state=="play"
	g.throw_id=-1
	if valid:
		pull(g,e.position)
		var tap=not throw_pulled and Time.get_ticks_msec()-throw_start<260
		if g.throw_vec.length()>=28. or (tap and throw_button):
			g.selected=throw_slot
			g.throw_part(throw_direction(g))
		elif tap:g.choice("slot_"+str(throw_slot))
	g.throw_vec=Vector2.ZERO
	throw_slot=-1
	throw_pulled=false

func barrel_in_line(delta:Vector2,axis:Vector2):
	return delta.dot(axis)>0. and absf(delta.cross(axis))<.46

func can_lock(g,z,p,dir,limit):
	if not is_instance_valid(z) or z.health<=0 or not z.visible or z.is_queued_for_deletion():return false
	var delta=g.flat(z)-p
	var dist=delta.length()
	if dist<.01 or dist>15. or dir.dot(delta)<dist*limit:return false
	return g.shot_limit(p,delta/dist,dist)>=dist-.26

func assisted(g,p,dir):
	if not g.aim_assist:
		g.locked_target=null
		return dir
	if g.barrel_safe:
		for drum in g.arena.barrels:
			var delta=drum[0]-p
			if delta.length_squared()<12.96 and barrel_in_line(delta,dir):
				g.locked_target=null
				return dir
	var angle=deg_to_rad(8. if g.aim_assist==1 else 17.)
	if not can_lock(g,g.locked_target,p,dir,cos(angle*1.4)):
		g.locked_target=null
		var best=cos(angle)
		for z in g.enemies:
			if not can_lock(g,z,p,dir,best):continue
			g.locked_target=z
			best=dir.dot(p.direction_to(g.flat(z)))
	return p.direction_to(g.flat(g.locked_target)) if g.locked_target else dir


func movement(g,p):
	return (p.x<g.get_viewport().get_visible_rect().size.x*.5)!=g.left_handed

func drag(g,id,p):
	var reach=84.*g.stick_scale
	if id==g.throw_id:pull(g,p)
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
	if id==g.throw_id:finish_throw(g,e)
	if id==g.move_id:
		g.move_id=-1
		g.stick=Vector2.ZERO
	if id==g.aim_id:
		g.aim_id=-1
		g.locked_target=null
		g.cross=Vector2.ZERO

func handle(g,e):
	if g.state=="touch_layout":
		edit_layout(g,e)
		return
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
	# A press in the cutout or a system gesture margin must not pull the trigger.
	# Releases and existing drags still reach their owners beyond the safe area.
	if p.x<g.hud.left or p.x>g.hud.right or p.y<g.hud.top or p.y>g.hud.bottom:return
	var move=movement(g,p)
	for entry in g.hud.actions:
		if not entry[0].has_point(p):continue
		var action=entry[1]
		if action=="throw" or action.begins_with("slot_"):
			if g.throw_id<0 and g.parts and not g.convoy.driving:
				throw_button=action=="throw"
				throw_slot=clampi(g.selected,0,g.parts.size()-1) if throw_button else int(action.trim_prefix("slot_"))
				if throw_slot>=g.parts.size():return
				throw_kind=g.parts[throw_slot]
				throw_start=Time.get_ticks_msec()
				throw_pulled=false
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
	if g.fixed_sticks:
		var center=g.hud.stick_pos(0 if move else 1)
		if center.distance_to(p)>89.*g.stick_scale+16.:return
	begin(g,id,p,move)
