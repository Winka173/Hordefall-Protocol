extends RefCounted

# One shader and one texture binding per batch. Projection and swatch selection
# run in the vertex stage. Damage uses the identical model-space coordinates.
enum { MACHINE, UNIFORM, HOST, VEHICLE, STRUCTURE, OUTDOOR, AIRCRAFT, FACE, MUTATION, SCORCHED, RIFLE, FLESH, BURLAP, TIMBER, GROWTH, RIG, WORKS, CONCRETE }
const SHEETS=[
	preload("res://old/art/hardware.jpg"),
	preload("res://old/art/pilot.jpg"),
	preload("res://old/art/infected.jpg"),
	preload("res://old/art/motors.jpg"),
	preload("res://old/art/shelter.jpg"),
	preload("res://old/art/frontier.jpg")
]
# Added to a category for bodies built part by part: the same with a faint pattern.
const BODY=1000
const LOOKUP=[0,1,2,3,4,5,3,2,2,3,0,1,5,5,2,3,0,4]
const MEANS=[
	Vector4(.233,.306,.435,.227),Vector4(.386,.427,.235,.315),
	Vector4(.502,.296,.348,.328),Vector4(.406,.388,.212,.175),
	Vector4(.428,.407,.447,.714),Vector4(.226,.271,.483,.437)
]
const SURFACE=preload("res://old/art/surface.gdshader")
static var enabled=not "--stock-art" in OS.get_cmdline_user_args()
static var cache={}

static func bind(mat,category):
	if not enabled:return
	var soft=category>=BODY
	category%=BODY
	mat.set_shader_parameter("paint_role",4 if category==GROWTH else category/100)
	var role=category/100
	category%=100
	var index=LOOKUP[category]
	# Landmark timber and growth reuse two families at a finer grain.
	mat.set_shader_parameter("paint_family",{TIMBER:OUTDOOR,GROWTH:MUTATION,RIG:VEHICLE,WORKS:MACHINE}.get(category,category))
	mat.set_shader_parameter("paint_grain",{TIMBER:.4,GROWTH:.45}.get(category,1.))
	# Skin and clothes of the old make sit beside grown bodies, which are plain
	# facets: the pattern of the sheet steps back there.
	var power={TIMBER:.6,GROWTH:.62}.get(category,1.)
	if (role or soft) and preload("res://old/flesh.gd").on:power*=.3
	mat.set_shader_parameter("paint_power",power)
	mat.set_shader_parameter("paint_floor",.14 if category>=TIMBER and category!=CONCRETE else 1.)
	mat.set_shader_parameter("sways",category==OUTDOOR)
	mat.set_shader_parameter("paint_atlas",SHEETS[index])
	mat.set_shader_parameter("paint_mean",MEANS[index])

static func surface(category):
	if not cache.has(category):
		if enabled:
			var mat=ShaderMaterial.new()
			mat.shader=SURFACE
			bind(mat,category)
			cache[category]=mat
		else:
			var base=StandardMaterial3D.new()
			base.vertex_color_use_as_albedo=true
			base.vertex_color_is_srgb=true
			base.roughness=1.
			base.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
			cache[category]=base
	return cache[category]

static func actor(kind,key):
	if key.begins_with("relay-core") or key.begins_with("socket") or key=="riot":return MACHINE
	if kind==0:return FLESH if key=="skull" else UNIFORM
	# Hundreds carry the role in the picture: body, legs or growth.
	var role=100 if key in ["body","skull","muzzle","arm1","arm-1"] else (200 if key in ["leg","calf"] else 300)
	if key=="skull" or key=="muzzle":return FACE+role
	if kind in [6,7,8] or key.begins_with("mantle"):return MUTATION+role
	return HOST+role

static func object_type(kind):
	match kind:
		"plane","heli":return AIRCRAFT
		"car","pump":return VEHICLE
		"house","fence":return STRUCTURE
		"bags":return BURLAP
		"rig":return RIG
		"works":return WORKS
		"timber":return TIMBER
		"growth":return GROWTH
	return MACHINE
