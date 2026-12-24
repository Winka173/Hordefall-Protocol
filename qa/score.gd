extends SceneTree
# The score: layers stay locked over the loop, and each moment gets its piece.
const Sound=preload("res://audio.gd")
const Expedition=preload("res://expedition.gd")
class Stage extends Node:
	var state="menu"
	var mode="expedition"
	var expedition=Expedition.new()
var bad=[]
var stage=Stage.new()
var a=Sound.new()
var s

func _init():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use isolated profile-exp19 APPDATA")
		quit(1)
		return
	run.call_deferred()

func check(ok,text):
	if not ok:bad.append(text)

# Runs the music for some seconds without waiting for them. Bar lines need real time.
func pass_time(seconds,boss=false,night=false,health=100.):
	for i in int(seconds/.05):
		if stage.state=="play":a.mix_threat(.05,3,boss,health,night)
		s._process(.05)

func real(seconds,boss=false):
	var until=Time.get_ticks_msec()+int(seconds*1000.)
	var last=Time.get_ticks_msec()
	while Time.get_ticks_msec()<until:
		await process_frame
		var dt=(Time.get_ticks_msec()-last)*.001
		last=Time.get_ticks_msec()
		if stage.state=="play":a.mix_threat(dt,3,boss)
		s._process(dt)

func level(key):return s.decks[key].volume_db if s.decks[key].playing else -80.

func seams():
	var n=0
	for key in s.LAYERS+["menu","alpha"]:
		var stream=s.parts[key]
		var frames=roundi(stream.get_length()*44100.)
		if key in s.LAYERS:
			if n==0:n=frames
			check(frames==n and n==96*44100,"%s has %d frames"%[key,frames])
		# Mix across the end, and the opening by itself. After the join both must agree.
		var p=stream.instantiate_playback()
		p.start(0.)
		var head=p.mix_audio(1.,6000)
		var q=stream.instantiate_playback()
		q.start(stream.get_length()-.1)
		var tail=q.mix_audio(1.,4410+6000)
		var best=1e9
		var at=0
		for shift in range(-64,65):
			var e=0.
			for i in range(600,3000,7):e+=(tail[4410+i+shift]-head[i]).length_squared()
			if e<best:
				best=e
				at=shift
		var jump=0.
		var usual=0.
		for i in range(4000,4800):
			var d=(tail[i]-tail[i-1]).length()
			if absi(i-4410-at)<4:jump=maxf(jump,d)
			else:usual=maxf(usual,d)
		print("note %s joins %d frames off, step %.4f against %.4f, rest %.5f"%[key,at,jump,usual,best])
		check(absi(at)<=1 and best<.05,"%s loop off by %d, rest %.4f"%[key,at,best])
		check(jump<=usual*2.+.004,"%s clicks at the join"%key)

func run():
	root.add_child(stage)
	var began=Time.get_ticks_usec()
	stage.add_child(a)
	print("note ready in %d ms"%((Time.get_ticks_usec()-began)/1000))
	s=a.score
	s.set_process(false)
	var slow=0
	while s.asked:
		await process_frame
		var t=Time.get_ticks_usec()
		s._process(.016)
		slow=maxi(slow,Time.get_ticks_usec()-t)
	print("note longest frame while loading %.1f ms"%(slow*.001))
	for key in s.parts:check(s.parts[key]!=null,"missing "+key)
	check(s.field.stream is AudioStreamSynchronized and s.field.stream.stream_count==4,"layers are not one stream")
	check(a.music==s.field and a.music.bus==&"Music" and AudioServer.get_bus_index("Music")>0,"no Music bus")
	seams()
	# Menu, then a quiet day, then night.
	pass_time(4)
	check(s.piece=="menu" and level("menu")>-9. and level("field")<-60.,"menu")
	stage.state="play"
	pass_time(5)
	check(s.piece=="field" and level("field")>-10. and level("menu")<-60.,"day")
	check(s.weight[0]>.99 and s.weight[1]<.02 and s.weight[2]<.02 and s.weight[3]<.02,"day layers %s"%[s.weight])
	pass_time(5,false,true)
	check(s.weight[1]>.99 and s.weight[0]<.02,"night layers %s"%[s.weight])
	# Danger brings the pulse in, and it goes again.
	a.danger=.42
	pass_time(5)
	check(s.weight[2]>.95 and s.weight[3]<.02,"tense layers %s"%[s.weight])
	# The assault: its call waits for a bar line, the drums for the next.
	stage.expedition.phase=Expedition.Phase.HORDE_ASSAULT
	a.danger=.7
	await real(5.2)
	check(s.last_cue=="sting_assault","no assault call")
	check(s.fight and s.weight[3]>.9 and s.weight[0]<.65,"assault layers %s"%[s.weight])
	var at=fmod(s.field.get_playback_position(),2.)
	print("note layers %s, bar %.2f"%[s.weight,at])
	# A blast pushes the music down, for a moment.
	var before=level("field")
	a.duck=.8
	pass_time(.4)
	check(level("field")<before-4.,"no duck")
	pass_time(2.5)
	check(level("field")>before-1.,"duck stays")
	# A pause is muffled and keeps its place. The menu setting stops all.
	stage.state="pause"
	pass_time(1)
	var bus=AudioServer.get_bus_index("Music")
	check(s.field.playing and AudioServer.is_bus_effect_enabled(bus,0) and s.haze.cutoff_hz<1200.,"pause")
	stage.state="play"
	pass_time(1)
	check(not AudioServer.is_bus_effect_enabled(bus,0),"muffled after the pause")
	# Quiet before the Alpha, its arrival, its track and its end.
	stage.expedition.lull=20.
	pass_time(5)
	check(s.last_cue=="sting_survived" and s.weight[3]<.02 and s.weight[2]>.2,"lull %s %s"%[s.last_cue,s.weight])
	stage.expedition.phase=Expedition.Phase.BOSS_ENCOUNTER
	pass_time(1.5,true)
	check(s.last_cue=="sting_alpha" and s.piece=="" and level("field")<-60.,"arrival")
	pass_time(2.5,true)
	check(s.piece=="alpha" and level("alpha")>-10. and level("field")<-60.,"alpha track")
	a.danger=0.
	pass_time(2)
	check(s.last_cue=="sting_clear" and level("alpha")<-60.,"clear")
	pass_time(8)
	check(s.piece=="field" and level("field")>-10.,"field after the alpha")
	# Death with an Alpha near must not ring as a win.
	pass_time(4,true)
	stage.state="death"
	pass_time(1)
	check(s.last_cue=="sting_death" and level("alpha")<-60. and level("field")<-60.,"death %s"%s.last_cue)
	pass_time(9)
	check(s.piece=="menu","after death")
	stage.expedition=Expedition.new()
	stage.state="play"
	pass_time(5)
	check(s.piece=="field" and s.last_cue=="sting_death","new run %s"%s.last_cue)
	a.settings(true,false)
	pass_time(1)
	check(s.voices()==0,"music setting off")
	a.settings(true,true)
	pass_time(4)
	check(s.piece=="field" and s.voices()==1,"music setting on")
	stage.queue_free()
	await process_frame
	await process_frame
	print("PASS []" if not bad else "FAIL %s"%[bad])
	quit(bad.size())
