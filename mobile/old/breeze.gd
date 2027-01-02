extends RefCounted
# Wind and shock waves in everything that grows. The plants bend in the vertex
# stage of art/surface.gdshader, this file only tells the shader what blows.
# geometry.gd leaf() marks which triangles of a batch belong to a plant.
const PLACES=3
var clock=0.
var waves=[]      # [where, seconds since, size]

func clear():
	waves.clear()
	show(null)

func blast(at,size):
	if waves.size()>=PLACES:waves.pop_front()
	waves.append([at,0.,clampf(size,.35,1.5)])

func tick(g,dt):
	clock=fmod(clock+dt,3600.)
	for w in waves.duplicate():
		w[1]+=dt
		if w[1]>2.6:waves.erase(w)
	show(g)

func show(g):
	var wind=Vector3(-.94,0.,.26)
	var force=.55
	if g:
		wind=g.air.wind
		# A storm bends more than a calm day, but never like a blast.
		force=.36+.42*minf(maxf(g.air.gust-.55,0.)/.5,1.9)
	RenderingServer.global_shader_parameter_set("sky_wind",Vector4(wind.x,wind.z,force,clock))
	for i in PLACES:
		var w=waves[i] if i<waves.size() else null
		RenderingServer.global_shader_parameter_set("sky_push%d"%i,Vector4(w[0].x,w[0].y,w[1],w[2]) if w else Vector4.ZERO)
	var walk=Vector4.ZERO
	if g and g.player.visible:walk=Vector4(g.player.position.x,g.player.position.z,.95,1.)
	RenderingServer.global_shader_parameter_set("sky_walk",walk)
