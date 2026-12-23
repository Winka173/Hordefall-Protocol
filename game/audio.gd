extends Node
var effects=true
var samples={}
var pool=[]
var cursor=0
var music=AudioStreamPlayer.new()
var thumps=[]
var next_thump=0
var rng=RandomNumberGenerator.new()

func _ready():
	rng.seed=873
	for key in ["pistol","rifle","shotgun","boom","flame","click","reload","hit","hurt","pickup","spit","start","death","wreck","alarm","metal","radio","crush","howl","shock","ice","heartbeat","rasp0","rasp1"]:
		samples[key]=load("res://sounds/"+key+".wav")
	for i in 20:
		var voice=AudioStreamPlayer.new()
		pool.append(voice)
		add_child(voice)
	for i in 6:
		var src=AudioStreamPlayer2D.new()
		src.max_distance=1550
		src.panning_strength=1.36
		spatial.append(src)
		add_child(src)
	for i in 3:
		var thump=AudioStreamPlayer.new()
		thump.stream=preload("res://sounds/pressure.wav")
		add_child(thump)
		thumps.append(thump)
	add_child(music)
	music.stream=preload("res://sounds/drift.wav")
	music.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	music.stream.loop_end=music.stream.get_length()*music.stream.mix_rate
	music.volume_db=-12
	music.play()

func settings(fx,song):
	effects=fx
	if not fx:
		for voice in pool+spatial+thumps:voice.stop()
	if not song:music.stop()
	elif not music.playing:music.play()

func play(key):
	if not effects:return
	var voice=pool[cursor]
	cursor=(cursor+1)%pool.size()
	voice.stream=samples[key]
	voice.pitch_scale=rng.randf_range(.91,1.08)
	voice.volume_db=-14 if key in ["flame","hit","spit","crush","metal","ice","radio"] else -7
	if key=="boom":voice.volume_db=-12.
	voice.play()

func impact(offset,weight):
	if not effects:return
	var voice=thumps[next_thump]
	next_thump=(next_thump+1)%thumps.size()
	voice.pitch_scale=1.18-weight*.29+rng.randf_range(-.04,.04)
	voice.volume_db=-13.+weight*9.
	voice.play()
	duck=maxf(duck,.83)
	warning("metal",offset,-25.+weight*4.,.65)

func _exit_tree():
	music.stop()
	for voice in pool+spatial+thumps:voice.stop()

var spatial=[]
var index=0
var duck=0.
var pulse=0.
func warning(key,offset,db=-8.,pitch=1.):
	if not effects:return
	var src=spatial[index]
	index=(index+1)%spatial.size()
	src.position=get_viewport().get_visible_rect().size*.5+(offset*Vector2(72,60)).limit_length(660)
	src.stream=samples[key]
	src.volume_db=db
	src.pitch_scale=pitch
	src.play()

func mix_threat(dt,count,boss,health=120.,night=false):
	duck=maxf(0,duck-dt)
	var pressure=1. if boss else clampf((count-4)*.052,0,1)
	music.volume_db=move_toward(music.volume_db,-14+4*pressure-(7 if duck>0 else 0),dt*23)
	music.pitch_scale=move_toward(music.pitch_scale,(.84 if night else .93)+.072*pressure,.048*dt)
	pulse-=dt
	if health<=40. and pulse<=0.:
		var urgency=clampf((40.-health)/40.,0.,1.)
		pulse=.88-.37*urgency
		warning("heartbeat",Vector2.ZERO,-18.+urgency*6.,1.+urgency*.1)
	elif music.playing and pressure>.47 and pulse<=0:
		pulse=.78-.31*pressure
		warning("boom",Vector2.ZERO,-32+pressure*5,.55)

