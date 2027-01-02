extends Node
# The score: which piece plays when. qa/score.cjs writes the pieces.
# Day, night, tension and assault are four layers of one stream, so they stay
# locked to the sample. Only their weights change.
enum {DAY,NIGHT,TENSE,ASSAULT}
const LAYERS=["day","night","tense","assault"]
const STINGS=["sting_alpha","sting_assault","sting_survived","sting_clear","sting_death","sting_find"]
# One bar of every field piece, in seconds. Drums enter on a bar line.
const BAR=2.
const LEVEL={"menu":-8.,"field":-9.,"alpha":-9.}
const CUE=-7.
# Seconds until the next piece may start. The Alpha's sting ends on a downbeat.
const LEAD={"sting_alpha":3.2,"sting_clear":4.6,"sting_death":6.2}
# Seconds to fade in and out.
const RISE={"menu":2.4,"field":3.,"alpha":.02}
const FALL={"menu":1.1,"field":.5,"alpha":.8}
const AWAKE=["play","flight","evac","departure","route","shop"]
var on=true
var scene="menu"
var piece=""
var boss=false
var mood=0.
var night=false
var duck=0.
var weight=[1.,0.,0.,0.]
var field=AudioStreamPlayer.new()
var decks={"menu":AudioStreamPlayer.new(),"field":field,"alpha":AudioStreamPlayer.new()}
var gain={"menu":0.,"field":0.,"alpha":0.}
var horns=[AudioStreamPlayer.new(),AudioStreamPlayer.new()]
var horn=0
var parts={}
var asked=[]
var said={}
var last_cue=""
var hold=0.
var dip=0.
var under=0.
var muffle=0.
var dark=0.
var pulse=0.
var drums=0.
var fight=false
var pending=false
var gate=0
var bar=-1
var run=null
var phase=-1
var spent=false
var clock=0.
var haze=AudioEffectLowPassFilter.new()
var bus=-1
var own_level=0.     # set by the player, in dB

func _ready():
	bus=AudioServer.get_bus_index("Music")
	if bus<0:
		AudioServer.add_bus()
		bus=AudioServer.bus_count-1
		AudioServer.set_bus_name(bus,"Music")
		AudioServer.add_bus_effect(bus,haze)
	else:haze=AudioServer.get_bus_effect(bus,0)
	AudioServer.set_bus_effect_enabled(bus,0,false)
	for out in decks.values()+horns:
		out.bus="Music"
		add_child(out)
	if on:ask()

# Files come in on another thread. The title theme is first.
func ask():
	if asked or parts:return
	asked=["menu"]+LAYERS+["alpha"]+STINGS
	for key in asked:ResourceLoader.load_threaded_request("res://old/music/"+key+".ogg")

func fetch():
	if not asked:return
	var path="res://old/music/"+asked[0]+".ogg"
	if ResourceLoader.load_threaded_get_status(path)==ResourceLoader.THREAD_LOAD_IN_PROGRESS:return
	var key=asked.pop_front()
	var stream=ResourceLoader.load_threaded_get(path)
	parts[key]=stream
	if not stream:return
	stream.loop=not key in STINGS
	if decks.has(key):decks[key].stream=stream
	if key==LAYERS[-1]:
		var together=AudioStreamSynchronized.new()
		together.stream_count=LAYERS.size()
		for i in LAYERS.size():
			together.set_sync_stream(i,parts[LAYERS[i]])
			together.set_sync_stream_volume(i,linear_to_db(maxf(.001,weight[i])))
		field.stream=together

func turn(value):
	on=value
	if on:
		if is_inside_tree():ask()
		return
	for key in decks:
		decks[key].stop()
		gain[key]=0.
	for out in horns:out.stop()
	hold=0.

func voices():
	var total=0
	for out in decks.values()+horns:total+=int(out.playing)
	return total

# A few bars that belong to one moment. Everything else steps back for them.
func cue(key):
	if clock<said.get(key,-99.)+(1.5 if key=="sting_find" else 9.):return false
	said[key]=clock
	last_cue=key
	hold=maxf(hold,LEAD.get(key,0.))
	under=1.4
	if on and parts.get(key):
		var out=horns[horn]
		horn=1-horn
		out.stream=parts[key]
		out.volume_db=CUE
		out.play()
	return true

# Called by the effects while a run is played.
func hear(level,alpha,is_night,back):
	mood=level
	night=is_night
	duck=back
	if alpha!=boss:
		boss=alpha
		cue("sting_alpha" if boss else "sting_clear")

func _process(dt):
	fetch()
	clock+=dt
	var game=get_parent().get_parent()
	if game and "state" in game:
		follow(game)
		blend(dt,game.state)

# Where the run stands: menu, field, or what comes after the end.
func follow(game):
	var state=game.state
	if game.expedition!=run:
		run=game.expedition
		phase=-1
		boss=false
	if state in AWAKE:scene="field"
	elif state=="menu":scene="menu"
	elif state in ["death","victory"] and scene=="field":
		scene="after"
		cue("sting_death" if state=="death" else "sting_clear")
	if scene!="field":
		boss=false
		pending=false
		mood=0.
		phase=-1
		return
	if game.mode!="expedition":return
	var ex=run
	var over=ex.phase==ex.Phase.HORDE_ASSAULT and ex.lull>=0.
	if phase>=0:
		if ex.phase==ex.Phase.HORDE_ASSAULT and phase<ex.phase:pending=true
		if over and not spent:cue("sting_survived")
	phase=ex.phase
	spent=over

func blend(dt,state):
	hold=maxf(0.,hold-dt)
	under=maxf(0.,under-dt)
	piece="" if hold>0. else ("menu" if scene!="field" else ("alpha" if boss else "field"))
	dip=move_toward(dip,5. if duck>0. and state=="play" or under>0. else 0.,dt*(45. if duck>0. or under>0. else 11.))
	for key in decks:
		var out=decks[key]
		var here=key==piece and on
		if here and not out.playing and out.stream:
			out.play()
			bar=-1
		gain[key]=move_toward(gain[key],float(here and out.playing),dt/(RISE if here else FALL)[key])
		if gain[key]<=0. and not here:
			if out.playing:out.stop()
			continue
		out.volume_db=LEVEL[key]+linear_to_db(maxf(.0005,sin(gain[key]*PI*.5)))-dip-(5. if scene=="after" else 0.)
	# A stopped run is heard through a wall.
	muffle=move_toward(muffle,float(scene=="field" and not state in AWAKE),dt*4.)
	haze.cutoff_hz=20000.*pow(.045,muffle)
	AudioServer.set_bus_effect_enabled(bus,0,muffle>.01)
	AudioServer.set_bus_volume_db(bus,-3.*muffle+own_level)
	layers(dt)

func layers(dt):
	# Between the assault and the Alpha only the pulse goes on.
	var level=minf(mood,.3) if spent else mood
	var now=int(field.get_playback_position()/BAR) if field.playing else -1
	var line=now!=bar and now>=0
	bar=now
	if line and gate>0:
		gate-=1
		if gate==0:fight=true
	elif line and pending:
		# Its rise fills one bar, the drums answer on the next.
		pending=false
		gate=1
		cue("sting_assault")
	elif gate==0 and not pending:
		if fight and level<.4:fight=false
		elif not fight and level>.6 and line:fight=true
	if boss or scene!="field":
		fight=false
		pending=false
		gate=0
	dark=move_toward(dark,float(night),dt*.25)
	pulse=move_toward(pulse,smoothstep(.1,.42,level),dt*.7)
	drums=move_toward(drums,float(fight),dt/(.1 if fight else 2.6))
	var back=lerpf(lerpf(1.,.8,pulse),.56,drums)
	var want=[cos(dark*PI*.5)*back,sin(dark*PI*.5)*back,sqrt(pulse),sqrt(drums)]
	for i in 4:
		if absf(want[i]-weight[i])<.002 and not want[i] in [0.,1.]:continue
		if want[i]==weight[i]:continue
		weight[i]=want[i]
		if field.stream:field.stream.set_sync_stream_volume(i,linear_to_db(maxf(.001,want[i])))

func _exit_tree():
	turn(false)
	# A load still under way would outlive the game.
	for key in asked:ResourceLoader.load_threaded_get("res://old/music/"+key+".ogg")
	asked=[]
