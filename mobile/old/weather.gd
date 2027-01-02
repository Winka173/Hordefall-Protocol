extends RefCounted
# Weather, time of day and the light of a place, from layout version 6 on.
# A plan comes from the run seed, so a route can show it before the trip and an
# old save keeps the fixed light of its map. Drawing costs one batch for all
# that falls, one more mist sheet in thick air and three small lamps.
const Flesh=preload("res://old/flesh.gd")
const Routes=preload("res://old/routes.gd")
const Geo=preload("res://old/geometry.gd")
const Under=preload("res://old/underground.gd")
enum {CLEAR,OVERCAST,FOG,RAIN,STORM,SNOW,ASH,DUST,SPORES}
const NAMES=["CLEAR","OVERCAST","FOG","RAINFALL","THUNDERSTORM","SNOWFALL","ASH FALL","DUST WIND","SPORE DRIFT"]
const NAMES_VI=["Quang đãng","Nhiều mây","Sương mù","Mưa","Mưa giông","Tuyết rơi","Tro bay","Gió bụi","Bào tử bay"]
const HOURS=["DAWN","DAY","DUSK","NIGHT"]
const HOURS_VI=["Bình minh","Ban ngày","Chạng vạng","Ban đêm"]
const EFFECTS=["No effect on the fight.","Softer shadows. No effect on the fight.","Shorter sight for both sides.",
	"Fires die sooner. Electricity jumps further.","Thunder hides gunfire. Electricity jumps further.",
	"Everyone moves a little slower.","Haze shortens sight a little.","Wind muffles gunfire. Shorter sight.",
	"Fires burn longer. Slightly shorter sight."]
const EFFECTS_VI=["Không ảnh hưởng giao tranh.","Bóng đổ nhạt hơn, không ảnh hưởng giao tranh.","Cả hai bên đều khó nhìn xa.",
	"Lửa chóng tắt. Điện lan xa hơn.","Sấm át tiếng súng. Điện lan xa hơn.",
	"Ai cũng di chuyển chậm hơn một chút.","Khói tro làm khó nhìn xa hơn đôi chút.","Gió át bớt tiếng súng. Khó nhìn xa.",
	"Lửa cháy lâu hơn. Khó nhìn xa hơn đôi chút."]
# Radio call: the sky and its one important effect.
const CALLS=[["SKY CLEARS","BACK TO NORMAL"],["OVERCAST","SOFTER SHADOWS"],["FOG","SHORTER SIGHT FOR BOTH SIDES"],["RAINFALL","FIRES DIE SOONER"],["THUNDERSTORM","THUNDER HIDES GUNFIRE"],["SNOWFALL","EVERYONE MOVES SLOWER"],["ASH FALL","HAZE SHORTENS SIGHT"],["DUST WIND","WIND MUFFLES GUNFIRE"],["SPORE DRIFT","FIRES BURN LONGER"]]
# Everything that blends while one weather gives way to another.
const LOOK={
	"gloom":[0.,.7,.62,.86,1.,.5,.66,.4,.36],
	"mist":[.42,.62,1.15,.42,.36,.42,.72,.72,.85],
	"tinge":[0.,.1,.3,.24,.3,.2,.42,.46,.36],
	"fall":[0.,0.,0.,.62,1.,.85,.62,.7,.5],
	"splash":[0.,0.,0.,.7,1.,0.,0.,0.,0.],
	"fog":[0.,0.,.74,.12,.2,.24,.34,.42,.3],
	"wet":[0.,0.,.18,.8,1.,0.,0.,0.,0.],
	"lay":[0.,0.,0.,0.,0.,.86,.6,.36,.2],
	"wind":[.3,.4,.22,.8,1.4,.6,.5,2.4,.4],
	"sight":[1.,1.,.68,1.,.92,.94,.88,.8,.9],
	"pace":[1.,1.,1.,1.,1.,.94,1.,1.,1.],
	"douse":[0.,0.,0.,.7,.9,.3,0.,0.,-.35],
	"hush":[1.,1.,1.,.85,.8,1.,1.,.7,1.]}
const TINGE=["ffffff","a9b4bd","aab8bf","7f97aa","6c83a0","dbe6f2","9a7d70","d3a467","a5b56b"]
const COVER=["ffffff","ffffff","ffffff","ffffff","ffffff","dde5ea","5a524e","a98d62","8c9150"]
# speed, size, colour, long streak, sway, glow
const FALL={
	RAIN:[Vector3(-2.6,-19.,.8),Vector2(.019,.5),"c2d8e6a8",1.,0.,0.],
	STORM:[Vector3(-6.4,-22.,1.7),Vector2(.022,.66),"c6daeab4",1.,0.,0.],
	SNOW:[Vector3(-.9,-1.75,.35),Vector2(.052,.052),"f3f8ffdc",0.,.42,0.],
	ASH:[Vector3(-.62,-.86,.24),Vector2(.062,.034),"a49a94c8",0.,.55,0.],
	DUST:[Vector3(-9.5,-.35,2.7),Vector2(.022,.54),"d9b98452",1.,.2,0.],
	SPORES:[Vector3(-.34,.28,.13),Vector2(.05,.05),"cddc72c8",0.,.6,1.]}
const TYPICAL=[34,24,14,18,10,0,0,0,0]
# Regions whose sky differs from the usual one, in the order of the enum.
const SKIES={1:[26,26,14,22,12,0,0,0,0],6:[20,26,6,14,8,0,26,0,0],8:[18,18,24,26,14,0,0,0,0],10:[34,20,10,14,8,0,0,14,0],
	11:[16,16,18,30,20,0,0,0,0],12:[36,16,24,16,8,0,0,0,0],13:[32,16,10,14,10,0,0,18,0],14:[12,14,34,18,8,0,0,0,14],
	15:[26,16,4,6,4,0,0,44,0],16:[8,18,0,0,0,74,0,0,0],17:[8,18,0,0,4,0,70,0,0],18:[18,18,20,10,14,20,0,0,0],
	20:[22,28,20,14,16,0,0,0,0],21:[24,20,16,14,6,0,0,0,20],22:[24,26,14,20,16,0,0,0,0],23:[22,28,8,16,8,0,18,0,0],
	25:[100,0,0,0,0,0,0,0,0],26:[20,24,18,16,8,0,0,0,14],27:[30,20,10,12,14,0,0,14,0],28:[4,12,20,6,6,0,0,0,52],29:[50,16,26,8,0,0,0,0,0],
	30:[38,10,0,6,6,0,0,40,0],31:[12,16,30,22,20,0,0,0,0],32:[34,20,20,18,8,0,0,0,0]}
# What a sky can turn into. The region must know that weather as well.
const NEXT=[[OVERCAST,FOG,DUST],[RAIN,CLEAR,SNOW,ASH],[CLEAR,OVERCAST],[STORM,OVERCAST,FOG],[RAIN,OVERCAST],[OVERCAST,CLEAR],[OVERCAST,CLEAR],[CLEAR,OVERCAST],[FOG,OVERCAST]]
# hour: sun colour and strength, sky colour and strength, ground in shadow and in the open, night
const DAY=[
	[4.,"94a4cc",.23,"56638a",.33,Vector3(.052,.090,.200),Vector3(.052,.090,.200),1.],
	[5.,"9c93cc",.32,"5f6ea6",.43,Vector3(.115,.16,.31),Vector3(.21,.205,.35),.72],
	[6.1,"ffae7c",.38,"7f86ad",.41,Vector3(.20,.235,.36),Vector3(.60,.44,.365),.14],
	[8.,"ffd3a0",1.0,"93a4b6",.62,Vector3(.54,.60,.70),Vector3(1.78,1.54,1.22),0.],
	[11.,"ffe6c0",1.15,"9aacb8",.66,Vector3(.62,.69,.77),Vector3(2.02,1.88,1.56),0.],
	[15.,"ffe2b0",1.18,"94aac4",.62,Vector3(.58,.66,.80),Vector3(2.02,1.82,1.46),0.],
	[17.,"ffc382",1.05,"8894bc",.56,Vector3(.42,.49,.74),Vector3(1.90,1.42,.92),0.],
	[18.4,"ff9a62",.74,"7a80b8",.52,Vector3(.27,.30,.62),Vector3(1.42,.80,.54),.18],
	[19.3,"d88a94",.44,"6670b0",.48,Vector3(.17,.19,.46),Vector3(.62,.38,.50),.5],
	[20.1,"a0abd4",.38,"6271a0",.45,Vector3(.125,.190,.375),Vector3(.165,.235,.425),.92],
	[21.4,"98a8d0",.28,"5a698f",.38,Vector3(.078,.128,.252),Vector3(.078,.128,.252),1.],
	[22.8,"94a4cc",.23,"56638a",.33,Vector3(.052,.090,.200),Vector3(.052,.090,.200),1.]]
# The cast of a region over its hours: what the light turns towards by day and
# after dark. Only the balance of the colours counts, never the strength.
const GRADE={"homes":["fff0d2","b6ccff"],"city":["f1eaf4","c9c0ff"],"clinic":["e0f3ee","a9e2ec"],"guard":["f0ecd2","bfd2e4"],
	"works":["f8e4cc","d3c4e2"],"farm":["ffe7b4","c2ccf4"],"woods":["e2f0d2","a6d6e4"],"marsh":["e2f0bc","a4e2c4"],"rock":["ffddac","d2c2ec"],
	"snow":["deecff","acd0ff"],"ash":["f6d8c6","e4b8c4"],"coast":["dcf0f8","a0d6f2"],"plant":["e8f4d2","b0ecc4"],"hive":["f6d4d0","e8a8d0"],"under":["f4ead8","f2e8d6"]}
const CAST=["homes","city","clinic","city","homes","guard","works","farm","coast","city","city","coast","woods","farm","marsh","rock","snow","ash",
	"guard","guard","clinic","clinic","plant","works","guard","under","clinic","guard","hive","farm","rock","coast","farm"]

static func cast(region,night):
	var row=GRADE[CAST[clampi(region,0,CAST.size()-1)]]
	var c=Color(row[0]).lerp(Color(row[1]),night)
	return Color(c.r,c.g,c.b)/maxf(.01,c.get_luminance())
# Light of a place after dark: colour, strength, reach, height, manner.
const PLACES={"sodium":["ffab4d",1.75,8.2,4.3,"hum"],"emergency":["ff4632",1.7,7.4,2.9,"beat"],"cold":["9fe4f2",1.6,7.2,2.9,"steady"],"fire":["ff8a3a",2.,7.4,1.5,"flame"]}
const MOOD={2:"cold",20:"cold",21:"cold",22:"cold",26:"cold",5:"emergency",11:"emergency",18:"emergency",19:"emergency",24:"emergency",25:"emergency",27:"emergency",6:"fire",17:"fire"}
const BLEND=16.
var active=false
var s={}
var sight=1.
var pace=1.
var hush=1.
var arc=1.
var dark=0.
var flash=0.
var arena
var rng=RandomNumberGenerator.new()
var now={}
var fires=0.
var rainfall
var haze
var lamps=[]
var fixtures=[]
var voices=[]
var refresh=0.
var search=0.
var next_flash=6.
var rumble=-1.
var masked=0.
var swell=0.
var told=false
var mist

static func weights(id):return SKIES.get(id,TYPICAL)

static func pick(rng,row):
	var total=0
	for n in row:total+=n
	var roll=rng.randi_range(1,total)
	for i in row.size():
		roll-=row[i]
		if roll<=0:return i
	return 0

# The whole forecast of a zone: first weather, the one that follows or -1,
# when it turns and the hour on arrival.
const ARRIVAL=[15.9,18.1,20.1,22.6]
static func plan(seed_id,room,id):
	var rng=Routes.stream(seed_id,room,id,8831)
	var row=weights(id)
	var first=pick(rng,row)
	var then=-1
	var at=rng.randf_range(80.,170.)
	var turns=rng.randf()<.5
	var after=NEXT[first].filter(func(n):return row[n]>0)
	var choice=rng.randi_range(0,9)
	if turns and after:then=after[choice%after.size()]
	# The first region opens in plain daylight. Bad weather may still follow.
	if room==0 and first in [FOG,RAIN,STORM]:first=CLEAR
	if then==first:then=-1
	# Night falls through a run: afternoon, dusk, dark, deep night.
	var late=Routes.stream(seed_id,0,0,3307).randf_range(-.3,.3)
	return {"kind":first,"then":then,"at":at,"clock":ARRIVAL[clampi(room,0,3)]+late}

static func hour(clock):
	var h=fposmod(clock,24.)
	if h<4.8 or h>=19.7:return 3
	if h<8.:return 0
	return 1 if h<17.3 else 2

static func forecast(g,id):
	if g.op.s.version<6 or not g.op.tactics.paired(g):return {}
	var row=plan(g.run_seed,g.room+1,id)
	if g.op.Rules.active(g.op.s,g.op.Rules.DARK):row.clock=24.
	return row

static func title(kind,vi):return NAMES_VI[kind].to_upper() if vi else NAMES[kind]

static func line(row,vi):
	var text=title(row.kind,vi)
	if row.then>=0:text+="  >  "+title(row.then,vi)
	return text+"   /   "+(HOURS_VI[hour(row.clock)].to_upper() if vi else HOURS[hour(row.clock)])

func pack():return s.duplicate() if active else {}

func restore(data):s=data.duplicate()

# Runs before the scenery is built, so the map knows if its lamps must burn.
func prepare(g):
	active=g.op.s.version>=6 and g.op.tactics.paired(g) and not g.drill.profile
	told=s.has("t")
	if not active:return
	if s.get("room",-1)!=g.room or s.get("map",-1)!=g.op.s.map:
		told=false
		var row=plan(g.run_seed,g.room,g.op.s.map)
		s={"room":g.room,"map":g.op.s.map,"kind":row.kind,"past":row.kind,"then":row.then,"at":row.at,"clock":row.clock,"t":0.,"mix":1.,"wet":LOOK.wet[row.kind]*.7,"lay":LOOK.lay[row.kind]*.6,"cover":row.kind if LOOK.lay[row.kind]>0. else -1,"turns":0}
		if g.op.Rules.active(g.op.s,g.op.Rules.DARK):s.clock=24.
	# An older save may still carry a fog into the rock.
	if Under.at(g.arena):s.merge({"kind":CLEAR,"past":CLEAR,"then":-1,"wet":0.,"lay":0.,"cover":-1},true)
	rng.seed=g.run_seed*61+g.room*17+int(s.t)
	arena=g.arena
	arena.weather=self
	rainfall=null
	haze=null
	blend()
	light(arena)
	arena.night=dark>.45

func value(key):return lerpf(LOOK[key][int(s.past)],LOOK[key][int(s.kind)],s.mix)

func blend():
	for key in LOOK:now[key]=value(key)
	sight=now.sight
	pace=now.pace
	arc=1.4 if s.wet>.42 and s.kind!=FOG else 1.
	hush=now.hush*(.45 if masked>0. else 1.)

static func sample(clock):
	var h=fposmod(clock,24.)
	var a=DAY[-1]
	var b=DAY[0]
	for i in DAY.size():
		if DAY[i][0]>h:
			b=DAY[i]
			a=DAY[i-1]
			break
	if h<DAY[0][0] or h>=DAY[-1][0]:return DAY[0].slice(1).map(func(v):return Color(v) if v is String else v)
	var t=smoothstep(a[0],b[0],h)
	var out=[]
	for i in range(1,8):
		if a[i] is String:out.append(Color(a[i]).lerp(Color(b[i]),t))
		else:out.append(lerp(a[i],b[i],t))
	return out

# Every light value of the map comes from here. Scenery calls it as well when
# somebody flips `night` by hand, for pictures and for the lab.
func light(a,outage=false):
	var under=Under.at(a)
	if a.ground_material and not under and a.night!=(dark>.45):
		s.clock=24. if a.night else 12.
	var row=Under.light(outage) if under else sample(s.clock)
	dark=row[6]
	if outage and not under:
		row=sample(24.)
		row[1]=.18
	if not a.sun or not a.ground_material:return
	var gloom=now.gloom
	var tone=Color(TINGE[int(s.past)]).lerp(Color(TINGE[int(s.kind)]),s.mix)
	var hue=now.tinge
	var warm=fires*.16
	var sun=row[0].lerp(Color("aab6c4"),gloom*.6*(1.-dark*.6)).lerp(tone,hue*.5)
	var sky=row[2].lerp(tone,hue*.45*(1.-.5*dark)).lerp(Color("ff9552"),warm)
	var glare=Color(1.25,1.4,1.75)
	a.sun.light_color=sun.lerp(Color("cfdcff"),flash)
	a.sun.light_energy=row[1]*(1.-.3*gloom)+flash*.85
	a.sun.shadow_opacity=1.-.5*gloom*(1.-flash)
	a.ambient.ambient_light_color=sky.lerp(Color("b9c9f2"),flash*.7)
	a.ambient.ambient_light_energy=row[3]*(1.-.06*gloom)+flash*.3
	var tint=Vector3(tone.r,tone.g,tone.b)
	tint/=maxf(.01,tint.dot(Vector3(.3,.59,.11)))
	# The place has its own cast on top of the hour and the sky.
	var place=cast(a.region,dark)
	var wash=Vector3(place.r,place.g,place.b)
	a.sun.light_color=Color(a.sun.light_color.r*place.r,a.sun.light_color.g*place.g,a.sun.light_color.b*place.b)
	a.ambient.ambient_light_color=Color(a.ambient.ambient_light_color.r*place.r,a.ambient.ambient_light_color.g*place.g,a.ambient.ambient_light_color.b*place.b)
	var soft=lerp(row[5],row[4]*1.5,gloom*.62)
	var shade=row[4]*lerp(Vector3.ONE,tint,hue*.55)+Vector3(.05,.017,0.)*warm*4.*dark
	var shine=soft*lerp(Vector3.ONE,tint,hue*.55)+Vector3(.05,.017,0.)*warm*4.*dark
	shade*=wash
	shine*=wash
	if Flesh.on:
		# A night to see by: blue, never black. Days are a little sunnier.
		shade*=lerpf(1.,1.9,dark)
		shine*=lerpf(1.12,1.9,dark)
		a.ambient.ambient_light_energy*=lerpf(1.,1.45,dark)
		a.sun.light_energy*=lerpf(1.2,1.3,dark)
	var bolt=Vector3(glare.r,glare.g,glare.b)*flash*.21
	a.ground_material.set_shader_parameter("night",row[6])
	a.ground_material.set_shader_parameter("shade",shade+bolt)
	a.ground_material.set_shader_parameter("shine",shine+bolt*1.5)
	a.ground_material.set_shader_parameter("wet",s.wet)
	var cover=Color(COVER[maxi(0,int(s.cover))])
	a.ground_material.set_shader_parameter("cover",Vector4(cover.r,cover.g,cover.b,s.lay))
	RenderingServer.global_shader_parameter_set("sky_cover",Vector4(cover.r,cover.g,cover.b,s.lay))
	RenderingServer.global_shader_parameter_set("sky_wet",s.wet)
	RenderingServer.global_shader_parameter_set("sky_dark",clampf(row[6]*1.2,0.,1.))
	var bright=clampf((shine.x+shine.y+shine.z)*.62,.28,1.)
	var veil=Color(tone.r,tone.g,tone.b).lerp(Color(sky.r,sky.g,sky.b),.35)
	var smoke=Vector3(veil.r,veil.g,veil.b)*bright*(1.-.34*dark)+bolt*.6
	if a.vapor:
		a.vapor.set_shader_parameter("night",row[6])
		a.vapor.set_shader_parameter("density",now.fog)
		a.vapor.set_shader_parameter("tint",smoke)
		a.vapor.set_shader_parameter("wind",Vector2(-.9,.3)*now.wind)
	if haze:
		haze.visible=now.fog>.2
		haze.material_override.set_shader_parameter("density",now.fog*.5)
		haze.material_override.set_shader_parameter("tint",smoke*1.06)
		haze.material_override.set_shader_parameter("wind",Vector2(-1.6,.2)*now.wind)
	if rainfall:
		var kind=int(s.kind) if LOOK.fall[int(s.kind)]>0. and (s.mix>.35 or LOOK.fall[int(s.past)]<=0.) else int(s.past)
		rainfall.visible=now.fall>.02 and FALL.has(kind)
		if rainfall.visible:
			var f=FALL[kind]
			var m=rainfall.material_override
			var c=Color(f[2])
			var lit=lerpf(1.,clampf(bright*1.25,.42,1.),1. if f[5]<=0. else .3)
			m.set_shader_parameter("tint",Color(minf(1.,c.r*lit+flash*.4),minf(1.,c.g*lit+flash*.4),minf(1.,c.b*lit+flash*.45),c.a))
			m.set_shader_parameter("speed",f[0])
			m.set_shader_parameter("size",f[1])
			m.set_shader_parameter("streak",f[3])
			m.set_shader_parameter("sway",f[4])
			m.set_shader_parameter("glow",f[5])
			m.set_shader_parameter("amount",now.fall*(LOOK.fall[kind]/maxf(.01,maxf(LOOK.fall[int(s.kind)],LOOK.fall[int(s.past)]))))
			m.set_shader_parameter("splash",now.splash)

# Fixed light for every map without weather.
static func plain(a,outage=false):
	var night=a.night or outage
	RenderingServer.global_shader_parameter_set("sky_cover",Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("sky_wet",0.)
	RenderingServer.global_shader_parameter_set("sky_dark",float(night))
	a.ground_material.set_shader_parameter("night",float(night))
	a.ground_material.set_shader_parameter("shade",Vector3(.085,.138,.268) if night else Vector3(.275,.324,.377))
	a.ground_material.set_shader_parameter("shine",Vector3(.085,.138,.268) if night else Vector3(.66,.61,.50))
	if a.vapor:a.vapor.set_shader_parameter("night",float(night))
	a.sun.light_color=Color("7b94cd" if night else "f6c79c")
	a.sun.light_energy=.18 if outage else (.32 if a.night else .42)
	a.ambient.ambient_light_color=Color("4c6091" if night else "8597a3")
	a.ambient.ambient_light_energy=.44 if night else .37

# The sun stands low at both ends of the day and keeps still inside a zone.
func aim_sun(sun):
	if Under.at(arena):
		# Light from the ceiling. Shadows come from the torch alone, which also
		# saves drawing every hall a second time.
		sun.look_at_from_position(Vector3.ZERO,Vector3(.22,-1.,-.4))
		sun.shadow_enabled=false
		return
	var h=fposmod(s.clock,24.)
	var low=maxf(1.-absf(h-6.)/2.6,1.-absf(h-18.)/2.2)
	if low<=0.:return
	low=minf(1.,low*1.3)
	sun.look_at_from_position(Vector3.ZERO,Vector3(.73,-.87,-.83).lerp(Vector3(.98,-.62,-.62) if h<12. else Vector3(.62,-.6,-1.02),low))

func mount(g):
	arena=g.arena
	fixtures=[]
	lamps=[]
	voices=[]
	if not active:return
	aim_sun(arena.sun)
	var low=g.reduced
	rainfall=MeshInstance3D.new()
	rainfall.mesh=curtain(low)
	rainfall.material_override=ShaderMaterial.new()
	rainfall.material_override.shader=preload("res://old/sky_fall.gdshader")
	rainfall.material_override.render_priority=3
	rainfall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rainfall.custom_aabb=AABB(Vector3(-400,-60,-400),Vector3(800,200,800))
	g.level.add_child(rainfall)
	haze=null
	if not low:
		haze=MeshInstance3D.new()
		haze.mesh=PlaneMesh.new()
		haze.mesh.size=Vector2(185,185)
		haze.position.y=2.9
		haze.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		haze.material_override=ShaderMaterial.new()
		haze.material_override.shader=preload("res://old/low_mist.gdshader")
		haze.material_override.set_shader_parameter("grain",arena.vapor.get_shader_parameter("grain"))
		haze.material_override.set_shader_parameter("base",0.)
		g.level.add_child(haze)
	for i in (2 if low else 3):
		var lamp=OmniLight3D.new()
		lamp.visible=false
		lamp.light_energy=0.
		g.level.add_child(lamp)
		lamps.append([lamp,null])
	for key in ["rain","gale","thunder"]:
		var voice=Voice.new()
		voice.game=g
		voice.stream=load("res://old/sounds/"+key+".wav")
		voice.volume_db=-60.
		if key!="thunder":
			voice.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
			voice.stream.loop_end=int(voice.stream.get_length()*voice.stream.mix_rate)
		g.level.add_child(voice)
		voices.append(voice)
	survey(g)
	blend()
	light(arena)

# Rain keeps falling in menus but falls silent with the rest of the game.
class Voice extends AudioStreamPlayer:
	var game
	func _init():bus="World"
	func _process(_dt):stream_paused=not game.sound.effects or game.state!="play"

static func curtain(low):
	var rng=RandomNumberGenerator.new()
	rng.seed=5511
	var verts=PackedVector3Array()
	var uv=PackedVector2Array()
	var pair=PackedVector2Array()
	var tint=PackedColorArray()
	var drops=360 if low else 980
	var crowns=70 if low else 240
	for i in drops+crowns:
		var home=Vector3(rng.randf(),rng.randf(),rng.randf())
		var two=Vector2(rng.randf(),rng.randf())
		for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
			verts.append(home)
			uv.append(corner)
			pair.append(two)
			tint.append(Color(float(i>=drops),0,0))
	var rows=[]
	rows.resize(Mesh.ARRAY_MAX)
	rows[Mesh.ARRAY_VERTEX]=verts
	rows[Mesh.ARRAY_TEX_UV]=uv
	rows[Mesh.ARRAY_TEX_UV2]=pair
	rows[Mesh.ARRAY_COLOR]=tint
	var mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,rows)
	return mesh

# Lamp posts, clinics, bunkers and forges that can carry a light after dark.
func survey(g):
	var mood=MOOD.get(arena.region,"sodium")
	var draw=Routes.stream(g.run_seed,g.room,g.op.s.map,6127)
	var cut=g.op.Rules.active(g.op.s,g.op.Rules.DARK)
	for t in arena.wreckage.targets:
		if t.kind!="pole":continue
		var alive=draw.randf()<.62
		fixtures.append({"p":t.pos+Vector2(1.24,.1),"t":t,"look":"sodium","on":alive and not cut})
	for b in arena.get_meta("district").buildings:
		var roll=draw.randf()
		if mood=="sodium" and not cut:continue
		fixtures.append({"p":b[0]+Vector2(0,3.5*b[4].footprint.y).rotated(-b[3]),"t":b[4],"look":"emergency" if cut else mood,"on":roll<(.4 if cut else .72)})

# A repaired grid or a house with working power lights the street around it.
func powered(g,p):
	for lot in g.op.front.lots.list:
		if lot.state==6 and lot.p.distance_to(p)<9.:return true
	for r in g.op.front.grid.groups.values():
		if r.mode>=0 and r.p.distance_to(p)<13.:return true
	return false

func assign(g):
	var at=g.flat(g.player)
	var near=[]
	if dark>.2:
		for f in fixtures:
			var d=f.p.distance_to(at)
			if d>21.:continue
			if f.t.has("hp") and f.t.hp.all(func(h):return h<=0.):continue
			if not f.on and not powered(g,f.p):continue
			near.append([d,f])
	near.sort_custom(func(a,b):return a[0]<b[0])
	near.resize(mini(near.size(),lamps.size()))
	var wanted=near.map(func(row):return row[1])
	for l in lamps:
		if l[1] in wanted:wanted.erase(l[1])
		elif l[0].light_energy<=.02:l[1]=null
	for l in lamps:
		if l[1]==null and wanted:
			l[1]=wanted.pop_front()
			var look=PLACES[l[1].look]
			l[0].position=g.surface(l[1].p,look[3])
			l[0].light_color=Color(look[0])
			l[0].omni_range=look[2]
	for l in lamps:l.resize(2);l.append(l[1]!=null and near.any(func(row):return is_same(row[1],l[1])))

func shine(g,dt):
	var out=g.fx_field.power_cut>0.
	for i in lamps.size():
		var l=lamps[i]
		var goal=0.
		if l[1]!=null and l.size()>2 and l[2]:
			var look=PLACES[l[1].look]
			goal=look[1]*smoothstep(.2,.75,dark)
			var t=s.t+i*3.7
			match look[4]:
				"hum":
					if out:goal=0.
					elif fposmod(t,7.3)<.5 and not calm(g):goal*=.35+.65*float(int(t*17.)%3>0)
				"beat":goal*=.8 if calm(g) else .38+.62*pow(.5+.5*sin(t*2.6),2.)
				"flame":goal*=.84+.1*sin(t*9.)+.07*sin(t*17.3)
		l[0].light_energy=move_toward(l[0].light_energy,goal,dt*7.)
		l[0].visible=l[0].light_energy>.01

static func calm(g):return g.shake_setting==0

# Torch strength follows the light instead of jumping from day to night.
func beam(g):
	if not active:return
	var d=clampf(dark+.22*now.gloom,0.,1.)
	g.lamp_fill.light_energy=lerpf(.29,.52,d)
	if g.dark_time<=0. and g.gear!=5:g.lamp.light_energy=lerpf(1.12,2.9 if not Flesh.on else 4.4,d)*(1.-.12*now.fog)

func roof(g):
	var found
	var p=g.flat(g.player)
	for b in g.story.district.buildings:
		if not b[4].intact:continue
		var size=b[4].footprint
		var q=(p-b[0]).rotated(b[3]).abs()
		if q.x<3.7*size.x and q.y<2.85*size.y:found=b
	return found

func turn(g,kind):
	if kind==s.kind:return
	s.past=s.kind
	s.kind=kind
	s.mix=0.
	s.turns+=1
	g.story.say(g,"    /    ".join(CALLS[kind]))
	g.expedition.dirty=true

func strike(g):
	next_flash=rng.randf_range(9.,19.)
	swell=1.
	rumble=rng.randf_range(.5,1.5)

func tick(g,dt):
	if not active:return
	s.t+=dt
	s.mix=minf(1.,s.mix+dt/BLEND)
	if g.op.s.endless:
		s.clock+=dt*.0095
		# The sky keeps moving for as long as the squad holds the field.
		if s.t>s.at and s.mix>=1.:
			s.at=s.t+rng.randf_range(130.,210.)
			var row=weights(g.op.s.map)
			var after=NEXT[int(s.kind)].filter(func(n):return row[n]>0)
			if after:turn(g,after[rng.randi_range(0,after.size()-1)])
	else:
		if not g.op.Rules.active(g.op.s,g.op.Rules.DARK) and s.t<420.:s.clock+=dt*.0028
		if s.then>=0 and s.t>=s.at:
			var kind=int(s.then)
			s.then=-1
			turn(g,kind)
	if not told and s.t>7. and g.story.radio_time<=0.:
		told=true
		if s.kind>=FOG:g.story.say(g,"    /    ".join(CALLS[int(s.kind)]))
	# The ground answers slowly: puddles stay behind and snow piles up.
	s.wet=move_toward(s.wet,now.wet,dt*(.03 if now.wet>s.wet else .009))
	if LOOK.lay[int(s.kind)]>0.:
		if s.cover!=s.kind:
			if s.lay<=.02:s.cover=s.kind
			else:s.lay=maxf(0.,s.lay-dt*.03)
		else:s.lay=move_toward(s.lay,LOOK.lay[int(s.kind)],dt*.0045)
	else:s.lay=maxf(0.,s.lay-dt*(.012 if now.wet>.3 else .0012))
	if now.douse!=0.:
		var fx=g.fx_field
		for f in fx.fires:f[1]-=dt*now.douse
		if now.douse>0.:
			for f in fx.burning_debris:f[1]-=dt*now.douse*.4
	masked=maxf(0.,masked-dt)
	if s.kind==STORM and s.mix>.5:
		next_flash-=dt
		if next_flash<=0.:strike(g)
	if rumble>0.:
		rumble-=dt
		if rumble<=0.:
			masked=3.2
			if g.sound.effects and voices:
				voices[2].volume_db=-7. if roof(g)==null else -12.
				voices[2].pitch_scale=rng.randf_range(.84,1.1)
				voices[2].play()
				g.sound.duck=1.4
	swell=maxf(0.,swell-dt*(.7 if calm(g) else 2.3))
	# Two quick strokes, or one slow and faint swell without screen motion.
	flash=.2*sin(swell*PI) if calm(g) else maxf(smoothstep(.6,.88,swell),.7*smoothstep(.3,.5,swell)*(1.-smoothstep(.5,.62,swell)))
	fires=move_toward(fires,minf(1.,(g.fx_field.fires.size()+.5*g.fx_field.burning_debris.size())*.2),dt*.6)
	blend()
	if g.air:g.air.mist=now.mist
	refresh-=dt
	if refresh<=0. or flash>0. or swell>0.:
		refresh=.2
		if arena.night!=(dark>.45):
			# Dusk ends inside a zone: the landmark lamp and the music follow.
			arena.night=dark>.45
			if arena.night and arena.sector and arena.get_meta("landmark").root.find_children("*","OmniLight3D",true,false).is_empty():arena.sector.glow(arena)
		light(arena)
	search-=dt
	if search<=0.:
		search=.35
		assign(g)
		var b=roof(g)
		var m=rainfall.material_override
		if b!=null:
			var size=b[4].footprint
			m.set_shader_parameter("shelter",Vector4(b[0].x,b[0].y,3.85*size.x,3.05*size.y))
			m.set_shader_parameter("shelter_axis",Vector2.RIGHT.rotated(-b[3]))
		else:m.set_shader_parameter("shelter",Vector4.ZERO)
		var hush_in=-7. if b!=null else 0.
		mist=[linear_to_db(maxf(.0005,now.splash))*1.2-15.+hush_in,linear_to_db(maxf(.0005,clampf((now.wind-.35)*.42+now.fall*.12,0.,1.)))-13.+hush_in]
	shine(g,dt)
	for i in 2:
		var v=voices[i]
		if mist==null:break
		v.volume_db=move_toward(v.volume_db,maxf(-60.,mist[i]),dt*(40. if v.volume_db<-40. else 9.))
		if v.volume_db>-52. and not v.playing and g.sound.effects:v.play()
		elif v.volume_db<=-52. and v.playing:v.stop()

# A small sky sign for the route card and the map. Straight strokes only.
static func icon(h,p,kind,tint):
	if kind==CLEAR:
		for i in 4:
			var d=Vector2.from_angle(i*PI/4.)*11.
			h.line(p-d,p+d,tint,2)
		h.poly([p+Vector2(0,-7),p+Vector2(7,0),p+Vector2(0,7),p+Vector2(-7,0)],tint)
		return
	if kind in [FOG,DUST]:
		for i in 4:h.line(p+Vector2(-12+(i%2)*4,-8+i*5),p+Vector2(8+(i%2)*4,-8+i*5),tint,2)
		return
	if kind==SPORES or kind==ASH:
		for q in [Vector2(-8,-6),Vector2(3,-9),Vector2(9,0),Vector2(-3,1),Vector2(-9,8),Vector2(4,9)]:h.poly([p+q+Vector2(0,-3),p+q+Vector2(3,0),p+q+Vector2(0,3),p+q+Vector2(-3,0)],tint)
		return
	h.poly([p+Vector2(-13,1),p+Vector2(-9,-6),p+Vector2(-3,-6),p+Vector2(1,-11),p+Vector2(8,-8),p+Vector2(13,-1),p+Vector2(11,3),p+Vector2(-11,3)],tint)
	if kind==RAIN:
		for x in [-8,-1,6]:h.line(p+Vector2(x+2,6),p+Vector2(x-1,13),tint,2)
	elif kind==STORM:h.poly([p+Vector2(1,4),p+Vector2(-5,11),p+Vector2(-1,11),p+Vector2(-3,17),p+Vector2(5,9),p+Vector2(1,9),p+Vector2(4,4)],"ffd35a")
	elif kind==SNOW:
		for x in [-8,0,8]:h.poly([p+Vector2(x,6),p+Vector2(x+3,9),p+Vector2(x,12),p+Vector2(x-3,9)],tint)

# On the field map: today's sky, the hour and what it changes.
func board(h,c):
	if not active:return
	var vi=h.game.language==1
	if Under.at(arena):
		h.label("DƯỚI LÒNG ĐẤT" if vi else "UNDERGROUND",c+Vector2(-503,-240),19,"d6e4ee",0)
		return
	icon(h,c+Vector2(-494,-240),int(s.kind),"d6e4ee")
	h.label(title(int(s.kind),vi)+"   /   "+(HOURS_VI[hour(s.clock)].to_upper() if vi else HOURS[hour(s.clock)]),c+Vector2(-472,-240),19,"d6e4ee",0)
	h.label(EFFECTS_VI[int(s.kind)] if vi else EFFECTS[int(s.kind)],c+Vector2(0,238),18,"d6e4ee")
