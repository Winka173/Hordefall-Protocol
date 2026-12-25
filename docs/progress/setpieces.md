# One big moment per region

`game/setpiece.gd` is the frame: ground, shot, clock, harm, open ways, save. `game/setpieces_a.gd` (0-10), `setpieces_b.gd` (11-21) and `setpieces_c.gd` (22-32) hold the moments. No other file has to be touched. A region without one is left alone. A book is `extends RefCounted`, `const Frame=preload("res://setpiece.gd")` and `static var BOOK={11:Flood,...}`. One class per region:

```gdscript
class Flood:
	extends Frame.Piece
	func _init():
		SITES=[[-5.6,20.,0.]]        # x, y, degrees in drawing metres; the first with room is taken
		ROOM=[[0,0,2.,2.]]           # x, z, half x, half z of its own ground, kept free of filler
		STILL=true                   # idle() moves no model: all are drawn as one until the first hit
		WARN=1.6; WIDE=5.            # seconds of warning, metres the camera steps back
		HARM=[[9.,0]]; FILM=[.5,1.2] # for the test: where it surely hits, seconds worth a picture
	func build():pass                # models, k.wall(...), k.trigger(...)
	func idle(g,dt):pass             # untouched and near; struck(g): hit, still holding
	func warn(g,t,dt):pass           # t from 0 to WARN; on(t,dt,x) is true once at x
	func begin(g):pass
	func run(g,t,dt):return true     # true ends it
	func after(g,dt):pass            # optional: every frame near it once it is over
	func rest(g):pass                # final pose and k.block(...); also called after loading
```

Metres of a piece: x to the right, z towards its front (to the camera at 0 degrees). `k` is the frame.

- Place: `k.p(x,z)` point, `k.way(x,z)` direction, `k.spot(Vector3)` world, `k.own(point)` back.
- Build: `k.model(draw,where,look,parent)`, `k.glow`, `k.wall(x,z,hx,hz,low)`, `k.trigger(x,z,hx,hz,draw,lamp)`. The trigger is always red, worn, striped and lamplit (`lamp` 0: no bulb). `k.light(x,z,y,tint,reach)` goes out at the start. Everything built with `wall`/`trigger` stops blocking when the moment starts.
- Signs: `k.cracks` + `k.crack(n,u)`, `k.arrows(g,a,b,half)`, `k.shadow`, `k.tremble`, `k.crumbs`, `k.steam`, `k.sparks`, `k.hear(g,key,q,db,pitch)`. Marks vanish at `begin`.
- Harm: `k.round_`, `k.strip(g,a,b,half,foes,hero,push,blow)`, `k.strike` (any shape). One name of a blow hurts nobody twice. An Alpha loses at most 14 % per blow. The frame never deals the player more than 70 in all.
- Force: `k.boom` (fire, crater, harm), `k.wash` (carries people along), `k.smash` (houses, cars, trees), `k.thump` (camera), `k.dust`, `k.spray`, `k.river` + `k.flow` (steel or water), `k.jet` + `k.grow` (column of FIRE, STEAM, WATER), `k.pillar`. Heat haze blots out see-through sheets: keep fires behind a river. Cold `k.jet` columns look like solid tubes when narrow or dense: take a wide foot, a tip near zero and a high `cut`, or puffs.
- Moves: `k.toss` and `k.fall` depend on time only, so everything lies the same after loading. Draw luck from `k.dice` during `build`, keep what `rest` needs in `k.notes`. After `rest` the frame draws all models of one material together (`gather`); a node with the meta `live` stays alone.
- Way: `fits` wants level ground, a clear way and 3 m to relay and exits. `k.block(g,x,z,hx,hz,turn,low)` sets a wall only where all goals stay in reach, or thirds of it.

Save: `piece` in the run (`phase`, `hp`, `left`, `notes`). Saved in the warning it warns again, saved in the run it is over. A save without `piece` gets no moment, so its streets stay as dealt. Call `k.arena.rng` only with its state put back.

Events and middle parts keep off its ground (`k.taken`). While one of them goes on within 15 m the worn part sparks and holds (`k.crowded`).
- Pick a site: `QA_OUT=dir QA_ONLY=11 qa/setpiece_ground.gd` writes walls, goals and a picture of the ground around the relay. Hand-made pieces in `plan.furnish` that place without `open()` do not give way: read the plan.

Test: `qa/setpieces.gd`, `QA_ONLY=ids` (about 11 regions fit in one run); with a window `QA_OUT=dir` gives a film sheet per region, `QA_NIGHT=1` the dark, `QA_LOW=1` low graphics and no blood, `QA_FRAME=n` the plans of a run of that age. The last numbers of a line are the meshes it draws: idle, running, after. All regions 0-32 have a moment. 26 Dec, headless on the main tree, seed 4415: all 33 pass. Seed 77 with low graphics and no blood (private copy): all pass, but region 17 has no reinforcement lane on one side there, with or without its moment. All seen in day pictures; 14, 19, 25 and 32 also at night; 29 in both plans. Nothing here moves parts of targets or foe meshes, so `loosen` and `Crowd.out` are not needed: outside harm goes through `wreckage.pressure`. Never tried: a phone, a whole run played by hand, other seeds, most regions at night. Not run since the last edit: the two lines at the end of `visit` in the test that hold events back (without them an event beside the part makes it hold, and the test reports "not set off … crowded true").
