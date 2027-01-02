extends RefCounted
# Things that can be shot to pieces need a mesh of their own, and every one of
# them costs two draw calls. While nobody has touched them they are drawn with
# the square they stand in. The first hit takes a thing out of the square and
# shows its own mesh again, see loosen().
const Geo=preload("res://old/geometry.gd")
const LAYER=1

# Runs at the end of a load, when all lists are drawn but nobody waits for the squares.
static func gather(arena,squares,wide):
	Geo.settle()
	var kinds={}      # material back to category
	for key in Geo.Paint.cache:kinds[Geo.Paint.cache[key]]=key
	var moves={}      # what fades, opens or swings stays alone
	var free={}
	if arena.annex:
		for m in arena.annex.list:
			for n in m.nodes:free[n]=true
			if m.has("upper"):moves[m.upper]=true
		for c in arena.annex.covers:
			for n in c.nodes:moves[n]=true
	var sizes={}
	for t in arena.wreckage.targets:
		if t.kind in ["car","plane","heli","rig"] or t.has("model"):continue
		for i in t.parts.size():
			var node=t.parts[i]
			if t.kind=="house" and i<2 or moves.has(node) or not node is MeshInstance3D or node.get_child_count():continue
			if not Geo.sources.has(node):continue
			if not node.visible or node.transparency>0. or node.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_ON:continue
			var kind=kinds.get(node.material_override)
			if kind==null or t.kind!="house" and node.transform!=Transform3D.IDENTITY:continue
			if t.get("annex",false) and not free.has(node):continue
			var from=Geo.sources[node]
			from=from.job[0] if from.job else from
			if from._v.is_empty():continue
			var key=Vector2i((t.pos/wide).floor())
			if not squares.has(key):squares[key]={}
			var row=squares[key]
			if not row.has(kind):row[kind]=Geo.new()
			var g=row[kind]
			if not sizes.has(g):
				g.claim()
				sizes[g]=g._v.size()
			if not t.has("bundle"):t["bundle"]=[]
			t.bundle.append([g,sizes[g],from._v.size(),node])
			sizes[g]+=from._v.size()
			g.copy(node.transform,[from._v,from._n,from._c])
			node.layers=0
	var nodes={}
	for key in squares:
		for kind in squares[key]:
			var g=squares[key][kind]
			if g.filled():nodes[g]=g.build(arena,kind)
	for t in arena.wreckage.targets:
		if t.has("bundle"):
			for row in t.bundle:row[0]=nodes[row[0]].mesh

# Its corners in the square fall together, which leaves nothing to draw.
static func loosen(t):
	if not t.has("bundle"):return
	for row in t.bundle:
		var none=PackedByteArray()
		none.resize(row[2]*12)
		row[0].surface_update_vertex_region(0,row[1]*12,none)
		if is_instance_valid(row[3]):row[3].layers=LAYER
	t.erase("bundle")
