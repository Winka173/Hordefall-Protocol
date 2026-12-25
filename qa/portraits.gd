extends SceneTree
# Portraits of the infected and Alphas that have no painted picture, made from
# the real models and written into the sheets of the collection. Run again
# whenever a body changes, then import:
#   gd.sh PROFILE 118 --path game --script ../qa/portraits.gd
# QA_IDS=96,97,b44,c0 picks tiles (default the sixteen classes c0-c15, the
# ordinary species whose painting shows another outline, 80-109 and b40-b45), the rest of a sheet
# stays. QA_OUT=file.png writes a contact sheet and leaves the sheets alone.
const Actor=preload("res://actor.gd")
const Breed=preload("res://breed_rig.gd")
const W=preload("res://wardrobe.gd")
const Rags=preload("res://rags.gd")
# All that the clothes ask of a game: the district, here the town.
const TOWN={"feel":{"ambience":{"place":0}}}
const CELL=256
const BIG=768
# Where the picture sits: share from the head to the middle of the body, width in
# metres, turn, height of the camera, shift sideways, walking speed
const FRAME={
	"c0":[.0,1.4,26,.1,.0],"c1":[-.1,1.5,24,.1,.14],"c2":[-.1,1.6,18,.1,0.],"c3":[-.05,1.45,24,.1,0.],
	"c4":[.05,1.75,16,.1,0.],"c5":[.1,1.7,24,.1,-.08],"c6":[-.05,1.4,28,.1,0.],"c7":[.02,1.6,18,.1,0.],
	"c8":[.0,1.45,24,.1,0.],"c9":[-.08,1.75,18,.1,0.],"c10":[.0,1.5,24,.1,0.],"c11":[.05,1.45,24,.1,0.],
	"c12":[.05,1.3,28,.1,.04],"c13":[-.08,1.5,20,.1,0.],"c14":[-.08,1.6,24,.1,0.],"c15":[.0,1.35,24,.1,0.],
	"11":[.3,1.2,40,.12,0.,3.4],"15":[.22,1.35,40,.15,.03],"16":[.95,2.6,40,.28,.02],"17":[.02,1.15,30,.08,0.],"18":[.22,1.6,24,.1,0.],
	"21":[.22,2.1,24,.1,.05],"27":[.35,2.8,16,.12,.12],"29":[.02,2.4,24,.1,0.],"34":[-.18,1.45,24,.05,.03],"35":[.03,1.3,16,.1,0.],
	"38":[.15,1.6,24,.1,0.],"39":[.18,1.5,20,.1,.04],"43":[.06,1.5,16,.1,0.],"55":[-.25,1.6,24,.05,0.],"57":[.0,1.5,16,.1,0.],
	"60":[.75,3.2,30,.15,.03],"64":[.1,2.7,16,.1,0.],"73":[.25,1.7,24,.1,0.],"76":[.0,3.,20,.1,.14],"78":[.08,1.6,24,.1,0.],
	"80":[.12,1.45,6,.1,0.],"81":[.3,2.,42,.22,.0],"82":[.3,2.,30,.1,0.],"83":[.12,1.55,0,.1,0.],"84":[.1,1.7,30,.1,0.],
	"85":[.2,1.9,30,.1,0.],"86":[.15,1.6,14,.1,0.],"87":[.1,1.9,30,.1,0.],"88":[.12,1.5,30,.1,0.],"89":[.12,1.55,30,.1,0.],
	"90":[.35,1.7,48,.18,-.04],"91":[.25,1.75,48,.2,.02],"92":[1.,1.45,40,.4,0.],"93":[.3,2.1,48,.2,.02],"94":[.25,2.,48,.2,.04],"95":[.35,1.9,40,.2,.02],
	"96":[.3,2.1,40,.25,.08],"97":[-.12,2.5,30,.1,-.02],"98":[.12,1.9,42,.1,-.08],"99":[.2,2.1,34,.05,0.],
	"100":[.2,1.85,20,.08,.1],"101":[.4,2.1,30,.3,0.],"102":[-.02,1.35,14,.0,0.],"103":[.35,1.8,30,.1,0.],"104":[.1,1.75,34,.12,-.02],
	"105":[.15,1.9,26,.0,0.],"106":[.15,1.6,8,.0,0.],"107":[.0,1.55,24,.1,0.],"108":[.15,1.7,26,.1,0.],"109":[.35,2.4,24,.12,0.],
	"b40":[.05,3.,8,.1,0.],"b41":[.12,3.3,18,.1,0.],"b42":[.15,3.4,30,.1,0.],"b43":[.1,3.,4,.05,0.],"b44":[.2,3.1,46,.14,-.02],"b45":[.4,4.2,26,.22,0.]}
# Light behind the head, so that one row does not look like one picture
# Ordinary species told by a part that their painting does not have.
const REDRAWN=[11,15,16,17,18,21,27,29,34,35,38,39,43,55,57,60,64,73,76,78]
const AIR=["2a3a52","24404a","3a3150","2f3d33","43302a","263850"]

const BACK="shader_type spatial;render_mode unshaded,shadows_disabled;
uniform vec3 air:source_color;uniform float seed;
float h(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 p){vec2 i=floor(p);vec2 f=fract(p);f=f*f*(3.-2.*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void fragment(){
	vec2 p=UV-vec2(.5,.46);
	float c=0.;float a=.5;vec2 q=UV*3.2+seed;
	for(int i=0;i<5;i++){c+=a*n(q);q=q*2.03+7.1;a*=.5;}
	float r=length(p*vec2(1.,.9));
	float glow=smoothstep(.62,.05,r)*(.35+1.05*c);
	ALBEDO=vec3(.011,.015,.024)+mix(vec3(dot(air,vec3(.33))),air,.72)*(.2+glow*.8)*(.4+1.*c);
}"
# Broad strokes instead of facets, then grain and a dark edge.
const BRUSH="shader_type canvas_item;
uniform float grain=.035;
// Next to a painting: olive and grey instead of toy colours, and inked edges.
uniform float mute=0.;
float h(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
	vec3 best=vec3(0.);float low=1e9;
	const int R=4;
	for(int k=0;k<4;k++){
		vec3 m=vec3(0.);vec3 s=vec3(0.);float c=0.;
		for(int i=0;i<=R;i++){for(int j=0;j<=R;j++){
			vec2 o=vec2(float(i),float(j))*vec2(k==1||k==3?-1.:1.,k>1?-1.:1.);
			vec3 v=texture(TEXTURE,UV+o*TEXTURE_PIXEL_SIZE).rgb;
			m+=v;s+=v*v;c+=1.;
		}}
		m/=c;s=abs(s/c-m*m);
		float e=s.r+s.g+s.b;
		if(e<low){low=e;best=m;}
	}
	vec3 sharp=texture(TEXTURE,UV).rgb;
	vec3 c=mix(best,sharp,.22);
	float l=dot(c,vec3(.3,.59,.11));
	c=mix(vec3(l),c,.86-.34*mute);
	c*=mix(vec3(1.),vec3(.9,.86,.74),mute);
	vec2 d=TEXTURE_PIXEL_SIZE*2.5;
	vec3 ex=abs(texture(TEXTURE,UV+vec2(d.x,0.)).rgb-texture(TEXTURE,UV-vec2(d.x,0.)).rgb);
	vec3 ey=abs(texture(TEXTURE,UV+vec2(0.,d.y)).rgb-texture(TEXTURE,UV-vec2(0.,d.y)).rgb);
	float ink=dot(ex+ey,vec3(.33));
	c*=1.-.62*mute*smoothstep(.1,.5,ink);
	c=pow(c,vec3(.86));
	c=mix(c,c*c*(3.-2.*c),.4);
	c+=vec3(-.006,.0,.012)*(1.-l);
	float r=length(UV-vec2(.5,.47));
	c*=1.-.5*smoothstep(.44,.76,r);
	c+=(h(floor(UV*384.))-.5)*grain*(.4+l);
	COLOR=vec4(c,1.);
}"
var stage
var page
var sheet
var cam
var back
var fill
var key

func option(key,fallback):return OS.get_environment(key) if OS.has_environment(key) else fallback
func _initialize():run.call_deferred()

func model(id):
	seed(id.hash())
	var z=Actor.new()
	stage.add_child(z)
	if id.begins_with("c"):
		z.create(0)
		W.dress(z,W.bare("j"+id.substr(1)))
	elif id.begins_with("b"):
		var n=int(id.substr(1))
		z.create(7)
		z.alpha(preload("res://threat.gd").SKINS[n])
		preload("res://alpha_rig.gd").attach(z,n)
		z.set_meta("boss",n)
	else:
		var n=int(id)
		var body=preload("res://threat.gd").BODIES[n]
		z.create(body[0])
		if body[1]:z.costume(body[1])
		z.set_meta("type_id",n)
		z.vitality=100
		preload("res://threat.gd").Specimens.mount(z,n)
		z.set_meta("look",n*11)
		Rags.dress(TOWN,z)
		if z.breed==27:z.set_meta("breed",{"high":1.})
	# The same moment of the idle sway in every run, face to the camera.
	z.breath=float(option("QA_BREATH","0"))
	var speed=FRAME[id][5] if FRAME.has(id) and FRAME[id].size()>5 else 0.
	for i in 24:z.animate(.03,float(option("QA_SPEED",str(speed))),0.)
	if id.begins_with("b"):
		load("res://titan_rig.gd").pose(z,0.,"")
		preload("res://alpha_points.gd").show(z,1.,.25,[true,true])
	return z

func bounds(node):
	var box
	for n in node.find_children("*","MeshInstance3D",true,false):
		if not n.mesh or not n.is_visible_in_tree():continue
		var b=n.global_transform*n.get_aabb()
		box=b if box==null else box.merge(b)
	return box

func lamp(turn,tint,energy,shadow=false):
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=turn
	sun.light_color=Color(tint)
	sun.light_energy=energy
	sun.shadow_enabled=shadow
	sun.directional_shadow_max_distance=60
	stage.add_child(sun)
	return sun

# The code goes in first: a material that takes an empty shader stays grey.
func ink(code):
	var shader=Shader.new()
	shader.code=code
	var mat=ShaderMaterial.new()
	mat.shader=shader
	return mat

func build():
	RenderingServer.global_shader_parameter_set("sky_dark",0.)
	stage=SubViewport.new()
	stage.size=Vector2i(BIG,BIG)
	stage.msaa_3d=Viewport.MSAA_4X
	stage.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	stage.own_world_3d=true
	root.add_child(stage)
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("06080c")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("52637e")
	env.environment.ambient_light_energy=.62
	env.environment.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	stage.add_child(env)
	# Warm key from the upper left, cold edges from behind, as in the paintings.
	key=lamp(Vector3(-46,-52,0),"ffd9b0",1.25,true)
	lamp(Vector3(-24,146,0),"7fb2ff",1.5)
	lamp(Vector3(-12,-150,0),"6f8fd0",.8)
	fill=lamp(Vector3(-8,-14,0),"ffe6cc",.0)
	cam=Camera3D.new()
	cam.fov=20.
	stage.add_child(cam)
	back=MeshInstance3D.new()
	back.mesh=QuadMesh.new()
	back.material_override=ink(BACK)
	back.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cam.add_child(back)
	page=SubViewport.new()
	page.size=Vector2i(BIG,BIG)
	page.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(page)
	sheet=TextureRect.new()
	sheet.texture=stage.get_texture()
	sheet.size=Vector2(BIG,BIG)
	sheet.material=ink(BRUSH)
	page.add_child(sheet)

func shoot(id):
	var row=FRAME.get(id,[.15,1.6,30,.1,0.])
	var z=model(id)
	z.rotation_degrees.y=row[2]
	for i in 2:await process_frame
	var box=bounds(z)
	var focus=z.head.global_position.lerp(box.get_center(),row[0])
	var width=row[1]
	# A cap must not swallow the face.
	var hero=id.begins_with("c")
	fill.light_energy=.3 if hero else (.2 if FRAME.has(id) and int(id)<80 and id[0]!="b" else 0.)
	var beside=not hero and id[0]!="b" and int(id)<80
	key.light_energy=.8 if hero else (1. if beside else 1.25)
	sheet.material.set_shader_parameter("mute",.35 if hero else (1. if beside else 0.))
	focus.y-=width*.06
	focus.x+=width*row[4]
	var far=width*.5/tan(deg_to_rad(cam.fov*.5))
	cam.position=focus+Vector3(0,row[3]*far,far)
	cam.look_at(focus)
	cam.near=.1
	cam.far=far+40.
	back.position=Vector3(0,0,-far-9.)
	back.mesh.size=Vector2.ONE*2.*(far+9.)*tan(deg_to_rad(cam.fov*.5))*1.02
	var n=int(id.trim_prefix("b").trim_prefix("c"))
	var air=Color(AIR[n%AIR.size()])
	back.material_override.set_shader_parameter("air",Vector3(air.r,air.g,air.b))
	back.material_override.set_shader_parameter("seed",n*3.7)
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	var img=page.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.resize(CELL,CELL,Image.INTERPOLATE_LANCZOS)
	# The painted sheets keep a dark seam between two pictures.
	for i in CELL:
		for p in [Vector2i(i,0),Vector2i(0,i),Vector2i(i,CELL-1),Vector2i(CELL-1,i)]:img.set_pixelv(p,Color("07090b"))
	z.queue_free()
	await process_frame
	return img

func run():
	build()
	var ids=[]
	if OS.has_environment("QA_IDS"):ids=Array(OS.get_environment("QA_IDS").split(","))
	else:
		for i in 16:ids.append("c"+str(i))
		for i in REDRAWN:ids.append(str(i))
		for i in range(80,110):ids.append(str(i))
		for i in range(40,46):ids.append("b"+str(i))
	var out=option("QA_OUT","")
	var sheets={}
	var shots=[]
	for id in ids:
		var img=await shoot(id)
		if out:
			shots.append(img)
			continue
		var boss=id.begins_with("b")
		var n=int(id.trim_prefix("b").trim_prefix("c"))-(40 if boss else 0)
		var path=ProjectSettings.globalize_path("res://art/"+("titan" if boss else ("operators" if id.begins_with("c") else "hosts"))+str(n/16)+".jpg")
		if not sheets.has(path):
			sheets[path]=Image.load_from_file(path) if FileAccess.file_exists(path) else Image.create(CELL*4,CELL*4,false,Image.FORMAT_RGB8)
			sheets[path].convert(Image.FORMAT_RGB8)
		sheets[path].blit_rect(img,Rect2i(0,0,CELL,CELL),Vector2i(n%4,n%16/4)*CELL)
	if out:
		var sheet=Image.create(CELL*6,CELL*ceili(shots.size()/6.),false,Image.FORMAT_RGB8)
		for i in shots.size():sheet.blit_rect(shots[i],Rect2i(0,0,CELL,CELL),Vector2i(i%6,i/6)*CELL)
		sheet.save_png(out)
	else:
		for path in sheets:sheets[path].save_jpg(path,.92)
	print("PASS [] ",ids.size()," portraits ",sheets.keys())
	quit()
