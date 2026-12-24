extends SceneTree
# Bakes the icon pages art/items0..2.jpg from game/passive_art.gd: painted
# surfaces, ink lines where the form turns, the same dark ground as art/grafts.
# Run in a window, then import. Not part of the test suite.
const Art=preload("res://passive_art.gd")
const Geo=preload("res://geometry.gd")
const EDGE=384
var view
var cam

func _initialize():run.call_deferred()

func shot():
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	return view.get_texture().get_image()

func run():
	view=SubViewport.new()
	view.size=Vector2i(EDGE,EDGE)
	view.transparent_bg=true
	view.own_world_3d=true
	view.msaa_3d=Viewport.MSAA_8X
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	cam=Camera3D.new()
	view.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=1.5
	cam.position=Vector3(2.6,2.5,6.2)
	cam.look_at(Vector3.ZERO)
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("a9b4cb")
	env.ambient_light_energy=.62
	cam.environment=env
	for row in [[Vector3(-42,-28,0),"ffe6bd",1.9],[Vector3(-12,150,0),"86b4e8",.9]]:
		var light=DirectionalLight3D.new()
		view.add_child(light)
		light.rotation_degrees=row[0]
		light.light_color=Color(row[1])
		light.light_energy=row[2]
	var normals=ShaderMaterial.new()
	normals.shader=Shader.new()
	normals.shader.code="shader_type spatial;\nrender_mode unshaded,fog_disabled;\nvarying vec3 n;varying float d;\nvoid vertex(){n=normalize((MODELVIEW_MATRIX*vec4(NORMAL,0.)).xyz);d=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).z;}\nvoid fragment(){vec3 c=n*.5+.5;ALBEDO=vec3(c.x,c.y,clamp((d+8.6)*.42,0.,1.));}"
	var pages=[]
	for i in 3:
		var page=Image.create_empty(1024,1024,false,Image.FORMAT_RGB8)
		page.fill(Color("171717"))
		pages.append(page)
	for id in Art.TOTAL:
		var m=Geo.new()
		Art.draw(m,id)
		var node=m.build(view,Art.paint(id))
		var turn=Basis(Vector3.UP,.12)
		var box=Transform3D(cam.global_basis.inverse()*turn,Vector3.ZERO)*node.mesh.get_aabb()
		cam.size=maxf(box.size.x,box.size.y)*1.34
		node.transform=Transform3D(turn,-(cam.global_basis*Vector3(box.get_center().x,box.get_center().y,0.)))
		var color=await shot()
		node.material_override=normals
		var form=await shot()
		node.queue_free()
		await process_frame
		var tile=ink(color,form,id>=Art.PACT)
		tile.resize(256,256,Image.INTERPOLATE_LANCZOS)
		pages[id/16].blit_rect(tile,Rect2i(0,0,256,256),Vector2i(id%4,(id/4)%4)*256)
	for i in 3:pages[i].save_jpg(ProjectSettings.globalize_path("res://art/items%d.jpg"%i),.93)
	print("PASS []")
	quit()

func ink(color,form,cursed):
	var out=Image.create_empty(EDGE,EDGE,false,Image.FORMAT_RGB8)
	var ground=Color("171717")
	var halo=Color("8d3fae") if cursed else Color("3d3a33")
	for y in EDGE:
		for x in EDGE:
			var c=color.get_pixel(x,y)
			var glow=clampf(1.-Vector2(x-EDGE*.5,y-EDGE*.5).length()/(EDGE*.47),0.,1.)
			var back=ground.lerp(halo,glow*glow*(.55 if cursed else .35))
			if x<4 or y<4 or x>=EDGE-4 or y>=EDGE-4:
				out.set_pixel(x,y,back)
				continue
			var a=form.get_pixel(x,y)
			var line=0.
			for d in [Vector2i(2,0),Vector2i(0,2),Vector2i(-2,0),Vector2i(0,-2)]:
				var b=form.get_pixel(x+d.x,y+d.y)
				line=maxf(line,absf(a.a-b.a)*1.4)
				if a.a>.5 and b.a>.5:
					line=maxf(line,smoothstep(.16,.42,absf(a.b-b.b)*3.4))
					line=maxf(line,smoothstep(.34,.8,Vector2(a.r-b.r,a.g-b.g).length())*.62)
			# Painted icons are clearer than the field: lift, saturate, keep deep darks.
			var v=Color(minf(1.,c.r*1.2),minf(1.,c.g*1.2),minf(1.,c.b*1.2))
			var grey=v.get_luminance()
			v=Color(grey,grey,grey).lerp(v,1.02).clamp()
			v=v.lerp(Color(v.r*v.r,v.g*v.g,v.b*v.b),.22)
			var mixed=back.lerp(v,c.a)
			out.set_pixel(x,y,mixed.lerp(Color("0d0b0c"),clampf(line,0.,.92)))
	return out
