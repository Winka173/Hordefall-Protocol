extends RefCounted

# A finger owns exactly one stick until it lifts. A swipe starting on a
# nearby combat button can become a stick gesture before the button fires.
const DRAG=23.
const NEAR_STICK=["cast","switch","current_gun","reload","tool","dash","big"]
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
var aim_start=0
var aim_moved=false
var settled=null
var carry=0.

func reset(g):
	taps.clear()
	if edit_id>=0:g.stick_offset[edit_side]=edit_original
	edit_id=-1
	throw_slot=-1
	throw_pulled=false
	settled=null
	carry=0.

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
	if dist<.01 or dist>15.*g.op.weather.sight or dir.dot(delta)<dist*limit:return false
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
	# The pull is full near the target and fades to nothing at the edge, so the
	# aim always moves the way the thumb moves and never jumps on or off.
	var angle=deg_to_rad(11.2 if g.aim_assist==1 else 23.8)
	var held=g.locked_target
	g.locked_target=null
	var least=angle
	for z in g.enemies:
		if not can_lock(g,z,p,dir,cos(angle)):continue
		var off=absf(dir.angle_to(p.direction_to(g.flat(z))))
		# The one already aimed at wins a close call, not a clear one.
		if z==held:off-=KEEP
		if off<least:
			least=off
			g.locked_target=z
	if g.locked_target==null:return dir
	var gap=dir.angle_to(p.direction_to(g.flat(g.locked_target)))
	return dir.rotated(gap*(1.-smoothstep(angle*.54,angle,absf(gap))))

const KEEP=.087

# Changing from one target to the next is a quick turn of the wrist instead of
# a cut. A flick of the thumb is not slowed down.
func settle(g,want,dt):
	if g.locked_target!=settled:
		if settled!=null and g.locked_target!=null:
			var turn=want.angle_to(g.aim)
			carry=turn if absf(turn)<.6 else 0.
		settled=g.locked_target
	carry*=exp(-dt*48.)
	if absf(carry)<.004:carry=0.
	return want.rotated(carry) if carry else want

# Full speed at two thirds of the way out. A resting thumb stands still.
func gait(v):
	var push=v.length()
	return Vector2.ZERO if push<.1 else v/push*clampf((push-.1)/.52,.2,1.)

# A short tap on the aiming half is one shot at whoever is closest.
func snap_shot(g):
	var had=g.aim
	if g.aim_assist and not auto(g,g.flat(g.player)):g.aim=had
	g.locked_target=null
	g.feel.ask("shot")


# One hand: the stick may start anywhere, the hero aims and fires, one button
# does what the moment asks for.
func single(g):return g.one_hand and g.mobile and g.mode!="range" and not g.convoy.driving

const SHORT=[3,23,26,32]
func auto(g,p):
	var reach=5.9 if g.gun in SHORT else 12.5
	var best=null
	var cost=reach
	for z in g.enemies:
		# Sleepers are left alone. Shooting them is a choice, not an accident.
		if z.has_meta("sleep") or not can_lock(g,z,p,g.aim,-1.1):continue
		var d=p.distance_to(g.flat(z))
		if d>reach:continue
		var score=d-(1.6 if z==g.locked_target else 0.)-(1.2 if z.has_meta("elite") else 0.)
		if score>=cost:continue
		if g.barrel_safe and g.arena.barrels.any(func(b):return b[0].distance_squared_to(p)<13. and barrel_in_line(b[0]-p,p.direction_to(g.flat(z)))):continue
		cost=score
		best=z
	g.locked_target=best
	if best:g.aim=p.direction_to(g.flat(best))
	elif g.walking.length()>.2:g.aim=g.walking.normalized()
	return best!=null

func pack(g):
	var z=g.locked_target
	if not is_instance_valid(z) or z.health<=0 or g.mix.stock<=0:return false
	if z.kind==7 or z.has_meta("elite"):return true
	return g.enemies.filter(func(o):return o.health>0 and not o.has_meta("sleep") and g.flat(o).distance_squared_to(g.flat(z))<10.).size()>=3

# A grenade for a pack or a big one, otherwise the way out.
func big(g):
	if g.state!="play":return
	if pack(g) or g.dash_wait>0. and g.mix.stock>0 and is_instance_valid(g.locked_target):g.choice("throw")
	else:g.choice("dash")

func movement(g,p):
	if single(g):return true
	return (p.x<g.get_viewport().get_visible_rect().size.x*.5)!=g.left_handed

func drag(g,id,p):
	var reach=84.*g.stick_scale
	if id==g.throw_id:pull(g,p)
	elif id==g.move_id:
		# The stick trails a thumb that runs off, so turning back is immediate.
		if not g.fixed_sticks:g.move_base+=(p-g.move_base)-(p-g.move_base).limit_length(reach*1.15)
		g.stick=((p-g.move_base)/reach).limit_length()
	elif id==g.aim_id:
		g.cross=((p-g.aim_base)/reach).limit_length()
		if g.cross.length()>g.zone_dead:aim_moved=true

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
		aim_start=Time.get_ticks_msec()
		aim_moved=false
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
		if not aim_moved and not e.canceled and g.state=="play" and Time.get_ticks_msec()-aim_start<220:snap_shot(g)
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
		if action=="throw" and g.mix.live(g):g.choice("throw")
		elif action=="throw" or action.begins_with("slot_"):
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
