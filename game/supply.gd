extends RefCounted

var stock=-1
var rerolls=0
var locked=false
var policy=-1
var quota=0
var pot=0
var infection=false
var recovered=0
var cost=8
var notice=""
var bought={}
var bonus=0

func record():
	return {"stock":stock,"locked":locked,"policy":policy,"quota":quota,"pot":pot,"infection":infection,"bonus":bonus}

func restore(data):
	for key in record():
		if data.has(key):set(key,data[key])

func shop(game):
	recovered=0
	for item in game.drops:
		if item[1]==4:
			game.player.health=minf(120,game.player.health+12)
		else:
			recovered+=1
			game.scrap+=1
		item[2].queue_free()
		item[3].queue_free()
	game.drops.clear()
	if not locked or stock<0:stock=game.random_part()
	game.selections=[stock]
	rerolls=0
	bought.clear()
	notice="LOOT RECOVERED   +"+str(recovered) if recovered>0 else ""
	if quota>0:notice="CONTRACT    /    "+str(quota)+" MORE KILLS"

func spend(game,value):
	if game.scrap<value:
		notice="NEED "+str(value-game.scrap)+" MORE SCRAP"
		return false
	game.scrap-=value
	notice=""
	game.sound.play("pickup")
	return true

func refresh(game):
	var last=stock
	for i in 12:
		stock=game.random_part()
		if stock!=last:break
	game.selections=[stock]
	locked=false

func choice(game,key):
	match key:
		"mod":
			cost=8
			if spend(game,cost):
				game.attach(stock)
				if game.state!="parts":refresh(game)
		"roll":
			if locked:notice="UNPIN THE OFFER FIRST"
			elif spend(game,3+rerolls*2):
				rerolls+=1
				refresh(game)
		"pin":
			locked=not locked
			notice="HELD FOR NEXT STOP" if locked else "OFFER RELEASED"
		"salvage":
			if game.primary==1 or bought.has(key):notice="NO SPARE WEAPON"
			else:
				bought[key]=true
				game.scrap+=9
				game.primary=1
				game.gun=1
				game.player.equip(1,game.parts)
				notice="WEAPON DISMANTLED   +9"
		"insurance":
			if policy>=0:notice="ALREADY INSURED"
			elif spend(game,11):
				policy=game.primary
				notice="NEXT RUN    /    "+game.GUNS[policy]
		"contract":
			if quota>0:notice=str(quota)+" KILLS LEFT"
			elif spend(game,6):
				quota=15
				pot=21
				notice="HUNT 15 INFECTED    /    +21"
		"serum":
			if not infection and game.player.health>21:
				game.player.health-=20
				infection=true
				notice="TRADE   -20 HP    /    +15% DAMAGE"
			else:notice="TRADE UNAVAILABLE"
		"crate":
			if bought.has(key):notice="CRATE EMPTY"
			elif spend(game,6):
				bought[key]=true
				if (game.run_seed+game.room*17)%3==0:
					game.tools+=1
					notice="FOUND ONE TOOL"
				else:
					game.armor+=1
					game.tools+=2
					notice="ARMOR   +1    /    TOOLS   +2"
		"tune":
			if bonus>=3:notice="FULLY UPGRADED"
			elif spend(game,14+bonus*4):
				bonus+=1
				notice="DAMAGE   +"+str(bonus*6)+"%"
		_:return false
	return true

func kill(game):
	if quota<=0:return
	quota-=1
	if quota==0:
		game.scrap+=pot
		game.notify_player("CONTRACT COMPLETE    +"+str(pot))
		game.unlock("BOUNTY HUNTER")
		pot=0

