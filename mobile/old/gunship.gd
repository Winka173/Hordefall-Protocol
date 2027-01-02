extends RefCounted
const Flight=preload("res://old/flight.gd")
const Hoist=preload("res://old/hoist.gd")
const Under=preload("res://old/underground.gd")
var chopper
var s={"center":Vector2.ZERO,"t":0.,"next":2.,"burst":0}

func launch(game,record=null):
	if is_instance_valid(chopper):return
	s=record.duplicate(true) if record else {"center":game.flat(game.player),"t":0.,"next":2.,"burst":0}
	if Under.at(game.arena):
		# Under rock the same guns come up through the floor.
		if not s.has("at"):s["at"]=Under.spot(game,s.center)
		chopper=Hoist.raise(game,"guns",s.at)
		tick(game,0.)
		return
	chopper=Flight.new()
	game.level.add_child(chopper)
	chopper.construct(game,false,true)
	chopper.scale=Vector3.ONE*.72
	chopper.hatch.position.z=-1.6
	tick(game,0.)

func tick(game,dt):
	if not is_instance_valid(chopper):return
	s.t+=dt
	var t=s.t
	if t>19.:
		chopper.queue_free()
		chopper=null
		return
	if chopper is Hoist:
		serve(game,t)
		return
	var fade=smoothstep(0.,2.,t)-smoothstep(15.,19.,t)
	chopper.engine.volume_db=-38.+fade*22.
	chopper.engine.stream_paused=not game.setting_fx or game.state!="play"
	chopper.rotor.rotation.y=t*21.
	chopper.tail.rotation.y=t*34.
	chopper.warning.light_energy=1.6 if fmod(t,.98)<.21 else 0.
	var lateral=-1. if t<9. else 1.
	var offset=Vector2(sin(t*.43)*7.+lateral*22.*(1.-fade),-1.7+cos(t*.54)*1.6)
	var at=s.center+offset
	chopper.position=game.world(at,6.7+.24*sin(t*2.7)+3.*(1.-fade))
	chopper.rotation=Vector3(-.03,cos(t*.43)*1.23,.12*sin(t*.43))
	if t<s.next or t>15.:return
	s.next+=.154 if s.burst%5!=4 else .86
	var z=game.nearest(s.center,13.)
	if not z:return
	var end=game.flat(z)
	var muzzle=chopper.to_global(Vector3(-1.2,.32,.81))
	game.beam(muzzle,z.position+Vector3.UP,.049,"ffdf89",.091)
	game.damage(z,26,at.direction_to(end),false,false,"GUNSHIP")
	s.burst+=1
	if s.burst%10==0:game.lob(at,end,89,.78,"GUNSHIP")

# Same time, same rate and same hits as the machine in the air.
func serve(game,t):
	chopper.pose(smoothstep(0.,1.7,t)-smoothstep(16.8,18.8,t))
	chopper.engine.volume_db=-24. if t<1.8 or t>16.7 else -40.
	chopper.engine.stream_paused=not game.setting_fx or game.state!="play"
	if t<s.next or t>15.:return
	s.next+=.154 if s.burst%5!=4 else .86
	var z=game.nearest(s.at,13.)
	if not z:return
	var end=game.flat(z)
	chopper.look(s.at,end)
	game.beam(chopper.muzzle(.2 if s.burst%2 else -.2),z.position+Vector3.UP,.049,"ffdf89",.091)
	game.damage(z,26,s.at.direction_to(end),false,false,"GUNSHIP")
	s.burst+=1
	if s.burst%10==0:game.lob(s.at,end,89,.78,"GUNSHIP")
