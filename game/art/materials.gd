extends RefCounted

# One shader and one texture binding per batch. Projection and swatch selection
# run in the vertex stage. Damage uses the identical model-space coordinates.
enum { MACHINE, UNIFORM, HOST, VEHICLE, STRUCTURE, OUTDOOR, AIRCRAFT, FACE, MUTATION, SCORCHED, RIFLE, FLESH, BURLAP }
const SHEETS=[
	preload("res://art/hardware.jpg"),
	preload("res://art/pilot.jpg"),
	preload("res://art/infected.jpg"),
	preload("res://art/motors.jpg"),
	preload("res://art/shelter.jpg"),
	preload("res://art/frontier.jpg")
]
const LOOKUP=[0,1,2,3,4,5,3,2,2,3,0,1,5]
const MEANS=[
	Vector4(.233,.306,.435,.227),Vector4(.386,.427,.235,.315),
	Vector4(.502,.296,.348,.328),Vector4(.406,.388,.212,.175),
	Vector4(.428,.407,.447,.714),Vector4(.226,.271,.483,.437)
]
const SURFACE=preload("res://art/surface.gdshader")
static var enabled=not "--stock-art" in OS.get_cmdline_user_args()
static var cache={}

static func bind(mat,category):
	if not enabled:return
	var index=LOOKUP[category]
	mat.set_shader_parameter("paint_family",category)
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
	if key=="skull" or key=="muzzle":return FACE
	if kind in [6,7,8] or key.begins_with("mantle"):return MUTATION
	return HOST

static func object_type(kind):
	match kind:
		"plane","heli":return AIRCRAFT
		"car","pump":return VEHICLE
		"house","fence":return STRUCTURE
		"bags":return BURLAP
	return MACHINE
