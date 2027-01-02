class_name ArenaOpen
extends Arena
## A stage laid on a stretch of road inside a region of the earlier game (res://old).
## The earlier main node runs as a world server: it owns the ground, the houses and their walls, the flow
## the dead follow and the wreckage. The battle keeps its own frame, x across the road and -z along it.
## This class turns the battle's points into world metres and back, so the missions need not know.

## which earlier map each mobile region is cut from (index of the earlier Catalog.MAPS)
const PLAN_OF := {"suburb": 0, "mall": 3, "lockdown": 5, "silence": 16, "marsh": 14, "fill": 7, "reactor": 22, "hive": 28}
const LAYOUT_SEED := 53808    # the same seed every time: a stage always looks the same
const ROAM := 30.0            # metres the hero may leave the road to either side

var game                      # the earlier main.gd, in preview mode
var at := Vector2.ZERO        # world place of the stage origin
var c := 1.0                  # the stage frame turned into the world: cos and sin of its yaw
var s := 0.0
var frame3 := Transform3D.IDENTITY   # the same as a 3D transform, for the battle node
var picked := ""              # name of the road, for logs


static func known(region_index: int) -> bool:
	return PLAN_OF.has(D.REGIONS[region_index].id) and ResourceLoader.exists("res://old/main.tscn")


func w(p: Vector2) -> Vector2:
	return at + Vector2(p.x * c + p.y * s, -p.x * s + p.y * c)


func l(q: Vector2) -> Vector2:
	var d := q - at
	return Vector2(d.x * c - d.y * s, d.x * s + d.y * c)


func setup_open(region_index: int, length: float, seed_value: int, stage_index: int) -> void:
	open = true
	region = region_index
	rng.seed = seed_value
	sun = DirectionalLight3D.new()    # stand-ins: the world brings its own light
	env = Environment.new()
	var t0 := Time.get_ticks_msec()
	_boot(PLAN_OF[D.REGIONS[region].id])
	var st := _stretch(length, stage_index)
	var from: Vector2 = st[0]
	var dir: Vector2 = st[1]
	z_top = -float(st[2])
	z_bot = 6.0
	at = from + dir * 8.0
	s = -dir.x
	c = -dir.y
	frame3 = Transform3D(Basis(Vector3.UP, atan2(s, c)), Vector3(at.x, 0.0, at.y))
	area = Rect2(-ROAM - 6.0, z_top - 24.0, ROAM * 2.0 + 12.0, -z_top + 24.0 + 18.0)
	game.refresh_flow(w(Vector2(0.0, z_bot - 4.0)))
	print("OPEN region=%d road=%s length=%d at=%s ms=%d walls=%d" % [region, picked, int(-z_top), at.snapped(Vector2(0.1, 0.1)), Time.get_ticks_msec() - t0, game.arena.walls.size()])


func _boot(map: int) -> void:
	game = load("res://old/main.tscn").instantiate()
	game.preview = true            # no saves are read, and its own frame loop stays off
	game.top_level = true          # it stays in world metres while the battle is turned onto the road
	add_child(game)
	game.sound.settings(false, false)
	game.setting_fx = false
	game.launching = true
	game.chosen_seed = LAYOUT_SEED
	game.hosted_map = map          # the run starts in this region, so the world is built once
	game.start(false, "expedition")
	game.choice("skip")
	var wx = game.op.weather
	if wx.active:
		# a clear early afternoon: the stage must read on a phone, whatever the run's own sky would be
		wx.s.merge({"kind": 0, "past": 0, "then": -1, "wet": 0.0, "lay": 0.0, "cover": -1, "clock": 13.0}, true)
		wx.blend()
		wx.light(game.arena)
	# The stage is read on a small screen: shadows short and see-through, a little more light in them
	# (docs/KE_HOACH_POLISH.md, 3). The sun of the map itself stands lower and throws them twice as long as a body.
	var sun0: DirectionalLight3D = game.arena.sun
	if sun0:
		sun0.shadow_opacity = Battle.trial.get("shadow", 0.5)
		var tall: float = Battle.trial.get("sun", 1.9)
		sun0.look_at_from_position(Vector3.ZERO, Vector3(0.73, -0.87 * tall, -0.83))
		sun0.light_energy *= float(Battle.trial.get("light", 1.0))
		game.arena.ambient.ambient_light_energy *= float(Battle.trial.get("ambient", 1.15))
	game.hud.visible = false
	game.player.visible = false
	game.camera.current = false
	for light: Light3D in [game.lamp, game.lamp_fill, game.flash_light]:
		light.visible = false


## A nearly straight stretch of road for a stage of this length: [start, direction, length], in world metres.
## Each stage of a region takes another one, so ten stages show ten places of the map.
func _stretch(need: float, stage_index: int) -> Array:
	var ar = game.arena.area
	var want := need
	while want >= 40.0:
		var found: Array = []
		for r: Dictionary in ar.roads:
			var pts: PackedVector2Array = r.points
			var i := 0
			while i < pts.size() - 2:
				var j := i
				var run := 0.0
				while j < pts.size() - 1 and run < want + 16.0:
					run += pts[j].distance_to(pts[j + 1])
					j += 1
				if run < want + 16.0:
					break
				var a: Vector2 = pts[i]
				var b: Vector2 = pts[j]
				var bend := 0.0
				for k in range(i + 1, j):
					bend = maxf(bend, Geometry2D.get_closest_point_to_segment(pts[k], a, b).distance_to(pts[k]))
				var wa: Vector2 = ar.to(a)
				var wb: Vector2 = ar.to(b)
				var mid := (wa + wb) * 0.5
				if bend < 2.6 + maxf(0.0, want - 80.0) * 0.06 and ar.hold(wa).distance_to(wa) < 0.5 and ar.hold(wb).distance_to(wb) < 0.5 and ar.hold(mid).distance_to(mid) < 0.5:
					var apart := true
					for f: Array in found:
						if (f[0] as Vector2).distance_to(wa) < 34.0 and (f[3] as Vector2).distance_to(wb) < 34.0:
							apart = false
					if apart:
						found.append([wa, wa.direction_to(wb), str(r.name), wb])
						i = j - 1
				i += 2
		if not found.is_empty():
			var f: Array = found[(stage_index * 7 + 3) % found.size()]
			picked = f[2]
			if stage_index % 2 == 1:
				return [f[3], -(f[1] as Vector2), want]    # every other stage walks it the other way
			return [f[0], f[1], want]
		want *= 0.85
	picked = "start"
	return [ar.start_point(), Vector2(0, -1), 40.0]


func ground(p: Vector2) -> float:
	return game.arena.terrain.height(w(p))


func resolve(p: Vector2, r: float, keep_in := true) -> Vector2:
	if keep_in:
		p.x = clampf(p.x, -ROAM, ROAM)
		p.y = clampf(p.y, z_top - 2.0, z_bot + 1.0)
	p = super(p, r, false)
	return l(game.resolve(w(p), r))


func blocked(a: Vector2, b: Vector2) -> bool:
	if super(a, b):
		return true
	var wa := w(a)
	var d := w(b) - wa
	var far := d.length()
	if far < 0.05:
		return false
	return game.shot_limit(wa, d / far, far) < far - 0.25


## the way a body at p should walk to reach the hero: along the flow, around the walls
func steer(p: Vector2, dir: Vector2, dist: float) -> Vector2:
	var wp := w(p)
	var cell: Vector2i = game.nav_cell(wp)
	if game.flow.has(cell) and (dist > 2.0 or game.parted(cell)):
		var next: Vector2i = game.flow[cell]
		if next != cell:
			var wd: Vector2 = wp.direction_to(game.nav_point(next))
			return Vector2(wd.x * c - wd.y * s, wd.x * s + wd.y * c)
	return dir


## the nearest place to p from where the hero can be reached
func spot(p: Vector2) -> Vector2:
	var wp := w(p)
	var cell: Vector2i = game.nav_cell(wp)
	if game.flow.is_empty():
		return p
	for r in 14:
		var best := INF
		var got := cell
		for i in range(-r, r + 1):
			for o: Vector2i in ([Vector2i(i, -r), Vector2i(i, r), Vector2i(-r, i), Vector2i(r, i)] if r else [Vector2i.ZERO]):
				if game.flow.has(cell + o):
					var q: Vector2 = game.nav_point(cell + o)
					var d := q.distance_squared_to(wp)
					if d < best and game.resolve(q, 0.5).distance_squared_to(q) < 0.01:
						best = d
						got = cell + o
		if best < INF:
			return l(game.nav_point(got)) if r else p
	return p


## Where a thing of a mission goes. The battle asks for a spot beside the road; here that spot may lie in a
## truck or behind a wall, so the first one of a few around it is taken that is free and seen from the road.
func place(p: Vector2, r: float) -> Vector2:
	for dz: float in [0.0, 4.0, -4.0, 8.0, -8.0]:
		var mid := Vector2(0.0, p.y + dz)
		if game.resolve(w(mid), 0.5).distance_to(w(mid)) > 0.1:
			continue                   # the road itself is taken here
		for x: float in [p.x, 0.0, -p.x, p.x * 0.5, -p.x * 0.5]:
			var q := Vector2(x, p.y + dz)
			if game.resolve(w(q), r).distance_to(w(q)) < 0.1 and not blocked(mid, q):
				return q
	return resolve(p, r)


func tick(dt: float, hero: Vector2) -> void:
	var wh := w(hero)
	game.player.position = game.surface(wh)
	game.follow_flow(wh)
	game.update_effects(dt)
	if game.arena.has_meta("district"):
		game.arena.get_meta("district").reveal(wh, dt)     # the roof over the hero fades


## an explosion reaches the houses, the trees and the set pieces around it
func blast(p: Vector2, r: float, amount: float) -> void:
	game.arena.wreckage.pressure(game, w(p), r, amount)
	if game.arena.wreckage.dirty:      # a wall, a roof or a floor gave way
		Sfx.play("wall_break", -3.0, 1.0, 0.12)
		Sfx.play("debris", -6.0, 1.0, 0.25)


## A shot from a to b was stopped on the way: what stands there takes it.
## Answers 0 when nothing breakable was hit, 1 when a wall took the hit, 2 when that piece of wall gave way.
func shot_hit(a: Vector2, b: Vector2, amount: float) -> int:
	var wa := w(a)
	var d := w(b) - wa
	var far := d.length()
	if far < 0.05:
		return 0
	var reach: float = game.shot_limit(wa, d / far, far)
	if reach >= far:
		return 0
	var wr = game.arena.wreckage
	var was: bool = wr.dirty
	wr.dirty = false
	var what: String = wr.shot(game, wa + d / far * reach, d / far, amount)
	if OS.has_environment("HF_WALL"):
		var pt := wa + d / far * reach
		var info := "-"
		for wall: Array in game.arena.area.walls(pt):
			if wall.size() >= 5 and wr.distance_to_wall(pt + d / far * 0.004, wall) < 0.05:
				var t: Dictionary = wr.targets[wall[3]]
				info = "%s strip %d hp %.0f of %.0f" % [t.kind, wall[4], float(t.hp[wall[4]]), float(t.max)]
		print("WALL what=%s amount=%.0f reach=%.2f far=%.2f %s" % [what, amount, reach, far, info])
	var broke: bool = wr.dirty
	wr.dirty = was or broke
	if broke:
		return 2
	return 0 if what == "stone" else 1


func breakable(a: Vector2, dir: Vector2, reach: float) -> float:
	var wa := w(a)
	var wd := Vector2(dir.x * c + dir.y * s, -dir.x * s + dir.y * c)
	var far: float = game.shot_limit(wa, wd, reach)
	if far >= reach - 0.05:
		return -1.0
	var point := wa + wd * far
	var wr = game.arena.wreckage
	for wall: Array in game.arena.area.walls(point):
		if wall.size() >= 5 and wr.distance_to_wall(point + wd * 0.004, wall) < 0.05:
			var t: Dictionary = wr.targets[wall[3]]
			if float(t.hp[wall[4]]) > 0.0:
				return far
	return -1.0


var _lead := {}
var _lead_to := Vector2i(99999, 0)
var _lead_at := 0


func way(a: Vector2, b: Vector2) -> Vector2:
	var wa := w(a)
	var wb := w(b)
	var to_cell: Vector2i = game.nav_cell(wb)
	var now := Time.get_ticks_msec()
	if to_cell != _lead_to or now - _lead_at > 600:
		_lead = game.lead(wa, wb)
		_lead_to = to_cell
		_lead_at = now
	var cell: Vector2i = game.nav_cell(wa)
	if _lead.has(cell) and _lead[cell] != cell:
		var wd: Vector2 = wa.direction_to(game.nav_point(_lead[cell]))
		return Vector2(wd.x * c - wd.y * s, wd.x * s + wd.y * c)
	return a.direction_to(b)


func stain(_x: float, _z: float, _r: float, _kind := 1, _strength := 0.85) -> void:
	pass    # the ground belongs to the earlier game; its own effects mark it
