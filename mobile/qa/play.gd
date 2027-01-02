extends Node
## Unattended stage: the pilot plays, pictures are saved. Args: --stage=N --hero=id --guns=a,b --shots=5,11,18 --name=x

var out := "F:/HordefallAssets/qa"
var b: Battle
var t := 0.0
var marks: Array = [5.0, 11.0, 18.0]
var label := "play"
var i := 0
var end_at := 0.0
var opt := {}
var els: Array = []
var demo := -1.0                  # --demo=T: swap at T, full-charge swap at T+6, with pictures after each
var demo_i := 0
var tour := -1.0                  # --tour=T (open stages): at T the stick is held towards the nearest house, the hero shoots a way in, then the pilot plays on
var tour_i := 0
var forms := []                   # --forms=a,b: the form fitted to each slot
var until := 420.0                # --until=T: stop at T, for a film of a fixed length
var tour_t := 0.0
var house := Vector2.ZERO
var wall_dir := Vector2.ZERO


func _ready() -> void:
	var stage := 1
	G.s = G.fresh()
	G.s.arsenal.smg.el = D.FIRE
	G.s.arsenal.smg.form = 0
	G.s.arsenal.shotgun.el = D.ELEC
	G.s.arsenal.shotgun.form = 3
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--stage="):
			stage = int(a.trim_prefix("--stage="))
		elif a.begins_with("--hero="):
			G.s.hero = a.trim_prefix("--hero=")
		elif a.begins_with("--forms="):
			forms = Array(a.trim_prefix("--forms=").split(",")).map(func(x): return int(x))
		elif a.begins_with("--guns="):
			G.s.guns = Array(a.trim_prefix("--guns=").split(","))
		elif a.begins_with("--shots="):
			marks = Array(a.trim_prefix("--shots=").split(",")).map(func(x): return float(x))
		elif a.begins_with("--demo="):
			demo = float(a.trim_prefix("--demo="))
			marks = [demo + 0.5, demo + 1.4, demo + 6.5, demo + 7.5, demo + 9.0, demo + 11.0]
		elif a.begins_with("--name="):
			label = a.trim_prefix("--name=")
		elif a.begins_with("--lang="):
			T.lang = a.trim_prefix("--lang=")
			G.s.lang = T.lang
		elif a.begins_with("--tier="):
			for k in G.s.arsenal:
				G.s.arsenal[k].tier = int(a.trim_prefix("--tier="))
		elif a.begins_with("--els="):
			els = Array(a.trim_prefix("--els=").split(",")).map(func(x): return int(x))
		elif a.begins_with("--boss="):
			opt["boss"] = a.trim_prefix("--boss=")
		elif a.begins_with("--mode="):
			opt["mode"] = a.trim_prefix("--mode=")
		elif a.begins_with("--rules="):
			opt["rules"] = Array(a.trim_prefix("--rules=").split(","))
		elif a.begins_with("--tour="):
			tour = float(a.trim_prefix("--tour="))
		elif a.begins_with("--until="):
			until = float(a.trim_prefix("--until="))
		elif a == "--open":
			opt["open"] = true
		elif a == "--corridor":
			opt["open"] = false
		elif a == "--wild":
			opt["wild"] = true
		elif a.begins_with("--speed="):
			Engine.time_scale = float(a.trim_prefix("--speed="))
		elif a.begins_with("--lv="):
			for k in G.s.arsenal:
				G.s.arsenal[k].lv = int(a.trim_prefix("--lv="))
			G.s.heroes[G.s.hero].lv = int(a.trim_prefix("--lv="))
	for k in G.s.guns:
		G.s.arsenal[k].own = true
		if not forms.is_empty() and k in G.s.guns:
			G.s.arsenal[k].form = forms[G.s.guns.find(k) % forms.size()]
		if G.s.arsenal[k].el < 0:
			G.s.arsenal[k].el = D.FIRE if k == G.s.guns[0] else D.ELEC
	G.s.elements = [0, 1, 2, 3]
	for k in mini(els.size(), G.s.guns.size()):
		if D.gun(G.s.guns[k]).innate < 0:
			G.s.arsenal[G.s.guns[k]].el = els[k]
	b = Battle.new()
	b.setup([stage, opt])
	b.auto = true
	add_child(b)
	b.done.connect(func(res):
		print("RESULT ", JSON.stringify(res), " hp=", int(b.hp), " cards=", b.cards, " rules=", b.rules, " wild=", b.wild)
		end_at = t + 0.3)


var fell := false
var had_boss := false


func _process(dt: float) -> void:
	t += dt
	if demo >= 0.0 and not b.over and ((demo_i == 0 and t >= demo) or (demo_i == 1 and t >= demo + 6.0)):
		if demo_i == 1:
			b.ult = b.ult_need
		b.swap_cd = 0.0
		b.swap()
		demo_i += 1
	if tour >= 0.0 and b.arena.open and not b.over:
		b.auto_cards = true
		_tour(dt)
	if b.boss:
		had_boss = true
	if had_boss and not fell and (b.falling or b.boss == null):      # the boss goes down: pictures of it, whenever that is
		fell = true
		marks.resize(i)
		marks.append_array([t + 0.3, t + 1.0, t + 2.0, t + 3.5])
	if i < marks.size() and t >= marks[i]:
		get_viewport().get_texture().get_image().save_png("%s/%s_%d.png" % [out, label, i])
		var nz: Battle.Zed = b._nearest_enemy(b.hpos, 30.0)
		print("WHERE t=%.1f hero %s aim=%s near=%s d=%.1f blocked=%s swap_cd=%.1f" % [t, b.hpos.snapped(Vector2(0.1, 0.1)), b.target != null, nz.pos.snapped(Vector2(0.1, 0.1)) if nz else null, nz.pos.distance_to(b.hpos) if nz else -1.0, b.arena.blocked(b.hpos, nz.pos) if nz else false, b.swap_cd])
		print("SHOT %d t=%.1f hp=%d kills=%d reacts=%d swaps=%d zeds=%d fps=%d obj=%s" % [i, t, b.hp, b.stats.kills, b.stats.reacts, b.stats.swaps, b.zeds.size(), Engine.get_frames_per_second(), b.objective])
		i += 1
	if (end_at > 0.0 and t > end_at) or t > until:
		if end_at == 0.0:
			if b.boss:
				print("BOSS left %d%%" % int(100.0 * b.boss.hp / b.boss.max_hp))
			print("TIMEOUT step=%d obj=%s hp=%d kills=%d zeds=%d goal=%.1f m blocked=%s" % [b.step_i, b.objective, b.hp, b.stats.kills, b.zeds.size(), b.hpos.distance_to(b.goal_pos) if b.goal_pos != Vector2.INF else -1.0, b.arena.blocked(b.hpos, b.goal_pos) if b.goal_pos != Vector2.INF else false])
		get_tree().quit()


## a walk for the camera: the stick is held towards the nearest house that can be reached, so the hero shoots
## its wall open and walks in; then the pilot plays again
func _tour(dt: float) -> void:
	var ao := b.arena as ArenaOpen
	match tour_i:
		0:
			if t >= tour:
				var best := 1e9
				for w: Dictionary in ao.game.arena.wreckage.targets:
					if w.kind != "house" or not w.intact:
						continue
					var q := ao.l(w.pos)
					# only a house the hero can walk straight up to: nothing in the way until seven metres short of it
					var near := q + q.direction_to(b.hpos) * 7.0
					if absf(q.x) < ArenaOpen.ROAM - 4.0 and q.y > ao.z_top and q.distance_to(b.hpos) < best and q.distance_to(b.hpos) > 8.0 and not ao.blocked(b.hpos, near):
						best = q.distance_to(b.hpos)
						house = q
				print("TOUR house at ", house.snapped(Vector2(0.1, 0.1)), " hero ", b.hpos.snapped(Vector2(0.1, 0.1)), " dist ", snappedf(best, 0.1))
				b.auto = false
				tour_i = 1 if best < 1e8 else 9
				tour_t = 0.0
		1:
			tour_t += dt
			b.drag = b.hpos.direction_to(house)
			if tour_t > 9.0 and b.hpos.distance_to(house) > 12.0:
				print("TOUR gave up, dist ", snappedf(b.hpos.distance_to(house), 0.1))
				b.drag = Vector2.ZERO
				b.auto = true
				tour_i = 9
			elif b.hpos.distance_to(house) < 9.0 or tour_t > 12.0:
				# close enough: look around for a piece of wall that shots can break, and hold the stick on it
				var best_d := 99.0
				for k in 32:
					var dv := Vector2.from_angle(TAU * k / 32.0)
					var far: float = ao.breakable(b.hpos, dv, 10.0)
					if far > 1.2 and far < best_d and dv.dot(b.hpos.direction_to(house)) > 0.3:
						best_d = far
						wall_dir = dv
				print("TOUR wall %s at %.1f m, hero to house %.1f" % [wall_dir.snapped(Vector2(0.01, 0.01)), best_d, b.hpos.distance_to(house)])
				tour_i = 2 if best_d < 90.0 else 6
				tour_t = 0.0
		2:
			tour_t += dt
			b.drag = wall_dir * 0.5          # the stick points at the wall: nobody stands that way, so the hero shoots it
			if b.gun().ammo <= 0 and b.swap_cd <= 0.0:
				b.swap()                     # as a player would: the other gun while this one reloads
			if b.walls_broken > 0 or tour_t > 9.0:
				print("TOUR wall broken=%d after %.1f s" % [b.walls_broken, tour_t])
				tour_i = 6
				tour_t = 0.0
		6:
			tour_t += dt
			b.drag = b.hpos.direction_to(house)
			if b.hpos.distance_to(house) < 1.5 or tour_t > 4.0:
				print("TOUR inside dist ", snappedf(b.hpos.distance_to(house), 0.1))
				b.drag = Vector2.ZERO
				tour_i = 7
				tour_t = 0.0
		7:
			tour_t += dt
			if tour_t > 2.0:
				b.auto = true
				tour_i = 9
