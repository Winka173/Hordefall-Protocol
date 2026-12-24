extends RefCounted
# How pages come and go: one short push and fade, the same for every page.
# Deeper pages come from the right, going back comes from the left. Also the
# veil over the scene, the press of a button and the sounds of both.
const TIME=.19
const PUSH=34.
const PRESS=.13
# How far a page is from the fight or the title.
const DEPTH={"menu":0,"play":0,"flight":0,"evac":0,"departure":0,"death":1,"victory":1,"pause":1,"brief":1,"archive":1,"paths":1,"decision":1,"shop":1,"drill":1,
	"preferences":2,"service":2,"database":2,"options":2,"bag":2,"board":3,"research":3,"records18":3,"looks":3,"locker":3,"mods":3,"advanced":3,"keys":4,"credits":4,"licenses":5,"touch_layout":4}
# Pages that only stand over the live scene, and how much they darken it.
const VEIL={"menu":0.,"play":0.,"flight":0.,"evac":0.,"departure":0.,"touch_layout":0.,"brief":.16,"pause":.7,"death":.76,"victory":.6}
const BACK=["return","back","menu","afterword","stay"]
const GO=["deploy","retry","again","practice_build","evacuate","loop"]
var page=""
var since=9.
var way=0.
var push=Vector2.RIGHT
var dark=0.
var last_time=0
var keyed=false          # the last move came from keys or a pad
var asked=false          # true while a press by the player is being answered
var pressed=Rect2()
var pressed_at=-9999
var sheet:ColorRect

func setup(h):
	sheet=h.get_node_or_null("Veil")
	if sheet:return
	sheet=ColorRect.new()
	sheet.name="Veil"
	sheet.color=Color.WHITE
	sheet.show_behind_parent=true
	sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sheet.position=Vector2(-500,-500)
	sheet.size=Vector2(5000,4000)
	sheet.self_modulate=Color(0,0,0,0)
	h.add_child(sheet)

func name_of(g):
	var over=g.desk.bags.over if g.state in ["bag","paths"] else ""
	return "%s/%s/%s/%s"%[g.state,int(g.desk.more),over,int(g.desk.afterword==g.run_time_total)]

# Called at the start of every drawing. Pictures for tests stand still.
func step(h):
	var g=h.game
	var now=Time.get_ticks_msec()
	var dt=minf((now-last_time)*.001,.05)
	last_time=now
	since+=dt
	var next=name_of(g)
	if next!=page:
		var a=page.get_slice("/",0)
		var b=g.state
		var out=DEPTH.get(b,2)-DEPTH.get(a,2)
		if out==0:out=1 if next>page else -1
		way=1. if out>0 else -1.
		# The end of a run rises, everything else moves sideways.
		push=Vector2.DOWN if b in ["death","victory","pause"] else Vector2.RIGHT
		since=0. if page!="" else 9.
		page=next
	var goal=VEIL.get(g.state,.8)
	if g.stage.on(g) and goal>.7:goal=.66
	if g.mourning():goal=0.
	dark=goal if g.preview or g.loading_action else move_toward(dark,goal,dt*5.)
	if sheet:sheet.self_modulate=Color(.055,.05,.06,dark)
	var t=1. if g.preview or g.state in ["play","flight","evac","departure"] else clampf(since/TIME,0.,1.)
	var left=pow(1.-t,3.)
	var at=(push*PUSH*way*left).round()*h.zoom
	if h.position!=at:h.position=at
	return smoothstep(0.,.8,t)

# How long this page has stood, for numbers that count up.
func age(g):return 99. if g.preview else since

func down(area):return pressed==area and Time.get_ticks_msec()-pressed_at<PRESS*1000.

func touch(area):
	pressed=area
	pressed_at=Time.get_ticks_msec()

# One quiet tick when the marker moves.
func moved(g):
	keyed=true
	if g.preview:return
	g.sound.play("click",-23.,1.5,true)

# The sound of a choice says where it leads.
func cue(g,action):
	if g.state=="play" or g.state=="pause" and action.begins_with("slot"):
		g.sound.play("click")
		return
	if action in GO:
		g.sound.play("reload",-9.,.92,true)
		return
	if action=="hq" and not g.expedition_saved.is_empty() or action=="pause":
		g.sound.play("reload",-11.,1.1,true)
		return
	if action=="unlock" and g.account.credits>=35:
		g.sound.play("pickup",-8.,1.,true)
		return
	var tone=1.
	if action in BACK:tone=.78
	elif action in ["prev","forward","prevpage","nextpage","prevgroup","newgroup"]:tone=1.22
	elif action.begins_with("level_"):tone=1.02+.12*int(action.right(1))
	g.sound.play("click",-9.,tone,true)
