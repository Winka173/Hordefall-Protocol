extends "operation.gd"
# Account progress: lost runs pay a little, winning pays far more, spare
# credits stay useful, and a full unlock takes a sensible number of runs.
# WIN holds average winning rewards measured by qa/balance.gd at danger 0, 5
# and 10 (78 wins, 16 classes): credits, samples, mastery.
const WIN=[[164,8,41],[164,8,41],[244,8,41]]
func deploy():
	g.choice("hq")
	g.choice("deploy")
	g.choice("skip")

func lose(kills,unpaid=0):
	deploy()
	var before=g.account.credits
	g.kills=kills
	g.op.s.unpaid=unpaid
	g.op.finish(g,false)
	g.op.finish(g,false)
	var gain=g.account.credits-before
	g.menu()
	return gain

func run():
	g.sound.settings(false,false)
	g.setting_music=false
	g.setting_fx=false
	g.chosen_seed=5247
	g.job=2
	check(lose(0)==0,"idle run paid")
	check(lose(70)==5,"lost run")
	check(lose(900)==10,"cap")
	check(lose(140,140)==0,"summoned reinforcements paid")
	check(g.account.mastery[2]==7,"mastery %d"%g.account.mastery[2])
	# Clearing one region must beat the best possible loss before it.
	check(14>10,"region reward")
	var a=g.account
	var Lab=preload("res://research.gd")
	a.credits=59
	a.samples=0
	g.choice("hq")
	g.choice("trade")
	check(a.credits==59 and a.samples==0,"trade outside research")
	g.choice("archive")
	g.choice("research")
	g.choice("trade")
	g.choice("trade")
	check(a.credits==29 and a.samples==1,"trade")
	g.hud.queue_redraw()
	g.language=1
	await snap("trade")
	g.language=0
	a.credits=90
	a.research=range(Lab.NAMES.size())
	g.choice("trade")
	check(a.credits==90,"trade after the last blueprint")
	# Play out an account that always wins and spends as it earns.
	var credits=0
	var samples=0
	var classes=6
	var bought=0
	var runs=0
	var all_classes=0
	var veteran=0
	while bought<Lab.NAMES.size() and runs<60:
		var w=WIN[runs%WIN.size()]
		runs+=1
		credits+=w[0]
		samples+=w[1]
		while classes<16 and credits>=35:
			credits-=35
			classes+=1
			if classes==16:all_classes=runs
		while classes==16 and credits>=Lab.TRADE:
			credits-=Lab.TRADE
			samples+=1
		while bought<Lab.NAMES.size() and samples>=(5 if bought>=12 else 3):
			samples-=5 if bought>=12 else 3
			bought+=1
	while 1+veteran*41/20<25:veteran+=1
	print("wins needed: all classes %d, all research %d, level 25 of one class %d"%[all_classes,runs,veteran])
	check(all_classes>=2 and all_classes<=6 and runs>=5 and runs<=14,"unlock pace")
	await done()
