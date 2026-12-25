extends "operation.gd"
# Two ways a run once lost something: staying on after a region whose middle
# part had moved the exit, and leaving for the title from the bag of the pause page.
func fresh(id):
	g.menu()
	g.expedition_saved={}
	g.account.wins=1
	g.job=0
	g.chosen_seed=id
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")
	check(g.op.enabled and g.bag.on and g.state=="play","deployment")

func from_disk():
	g.expedition_saved={}
	g.preview=false
	g.read_save()
	g.preview=true
	return g.expedition_saved

func run():
	if not "profile-exp19" in OS.get_user_data_dir():
		push_error("Use an isolated profile")
		quit(1)
		return
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.mobile=false
	stay_on()
	await process_frame
	await kept_bag()
	done()

# A plain relay call has no model at the exit, but its place can have moved.
func stay_on():
	fresh(7100)
	var ex=g.expedition
	check(ex.evac.kind==0 and ex.evac.marker==null,"plain call expected")
	ex.evac.s.pos=ex.evac.sites[0]+Vector2(3,0)
	g.room=3
	g.op.s.won=true
	g.op.leave(g)
	g.op.panel(g,"decision")
	g.choice("stay")
	check(g.state=="play" and g.op.s.endless and g.op.s.stage=="","stuck on the decision page")
	check(ex.evac.s.pos==Vector2.ZERO,"exit did not return to the relay")
	for i in 30:g.tick(1./30.)
	check(g.state in ["play","decision","deal"],"endless does not run: "+g.state)

func kept_bag():
	fresh(7101)
	var tray=g.bag.s.tray
	tray.clear()
	for id in [0,1]:tray.append({"kind":"item","id":id,"rank":1,"lock":false})
	g.preview=false
	g.choice("pause")
	check(g.state=="pause","pause")
	g.choice("bag")
	check(g.state=="bag","bag page")
	g.bag.scrap(g,0)
	var purse=g.scrap
	g.choice("return")
	check(g.state=="pause","back on the pause page")
	g.hud.motion.asked=false
	g.choice("menu")
	g.preview=true
	var data=from_disk()
	check(data.get("scrap",-1)==purse,"scrap lost on the way to the title: %s, had %d"%[data.get("scrap"),purse])
	g.choice("hq")
	await process_frame
	check(g.op.enabled and g.scrap==purse and g.bag.s.tray.size()==1,"bag went back to its old state")
	# A finished or a lost run must not come back through the same door.
	for paid in [true,false]:
		g.expedition_saved={}
		if paid:g.op.s.paid=true
		else:
			fresh(7102)
			g.player.health=0.
		g.preview=false
		g.choice("menu")
		g.preview=true
		check(g.expedition_saved.is_empty(),"an ended run was saved, paid "+str(paid))
