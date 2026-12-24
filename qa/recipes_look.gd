extends "look.gd"
# One sheet of the twelve secret recipes: the trick at play zoom, then the gun.
# QA_LOOK=recipes (needed), QA_TAG, QA_HOUR as in look.gd. Writes qa/look-recipes-*.png
const AT=[.75,.6,.8,.9,1.2,1.1,.7,.8,.8,1.2,.62,1.]

func recipes(tag):
	var book=c.secret.get_script()
	var cells=[]
	for i in book.LIST.size():
		var row=book.LIST[i]
		var gun=row[book.GUNS][0]
		c.secret.forget()
		set_gun(gun,row[book.EL],row[book.SHAPE])
		g.bag.s.fit.grip=[18,1] if row[book.PART]=="lung" else null
		g.bag.s.fit.form=[8,1] if row[book.PART]=="tendon" else null
		pack(7,4.6,700.,1.9)
		await go(.2)
		c.charge=9.
		# One round is enough, and the sixth of six is the one that counts.
		pull(gun)
		if gun==5:
			c.sweep()
			g.ammo[gun]=1
			g.shot_time=0.
			g.shoot()
		await go(.1)
		for k in 3:
			if c.secret.things:break
			c.charge=9.
			pull(gun)
			await go(.1)
		print("note %d %s started %s, bodies %d"%[i,book.NAMES[i][0],c.stats.get("recipe%d"%i,0),g.enemies.size()])
		await go(AT[i])
		cells.append(await cut(home+ahead*5.2))
		g.aim=Vector2(1,.25).normalized()
		await go(.45)
		cells.append(await cut(home+Vector2(.5,0),CELL,4.))
		c.stats.clear()
	board(cells,4,"recipes-"+tag)
