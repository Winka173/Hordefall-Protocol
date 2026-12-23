extends RefCounted
# Coordinates local to the existing section cuts. Every roof fitting is
# baked into the same mesh so that it follows breaches and indoor cutaways.
const Geo=preload("res://geometry.gd")
const TRIM="524941"
const TIN="938469"
const GLASS="4a6567"

static func roof(w,old,id,c):
	if id in [0,1,7,8,24]:
		old.box(Vector3(-2.6,3.63,-1.46),Vector3(.69,1.48,.58),"86503c")
		old.box(Vector3(-2.6,4.37,-1.46),Vector3(.79,.16,.67),TRIM)
		for i in 3:old.box(Vector3(1.7+i*.49,3.35,1.44),Vector3(.46,.06,1.28),GLASS,Vector3(.259,0,0))
		return old
	var r=Geo.new()
	var med=id in [10,11,12,13,14,30]
	var depot=id in [2,16,17,21,31,32,33,36]
	var field=id in [9,25,26,27,28,29,30]
	var shop=id in [3,4,5,6,15,19]
	for side in [-1,1]:
		for i in 6:
			w.box(Vector3(side*3.691,.66+i*.38,0),Vector3(.044,.054,5.33),c if i%2 else TIN)
		w.box(Vector3(side*3.54,1.48,2.81),Vector3(.24,2.61,.14),TRIM)
		w.box(Vector3(side*2.31,2.51,2.82),Vector3(2.27,.21,.14),c)
		for i in 2:
			w.box(Vector3(side*(1.93+.79*i),1.85,2.89),Vector3(.047,1.15,.055),TRIM)
	if depot:
		# Three north-facing sawtooth bays.
		for i in 3:
			var x=-2.64+i*2.64
			r.box(Vector3(x,3.14,0),Vector3(2.81,.15,5.94),c,Vector3(0,0,.31))
			r.box(Vector3(x+1.29,3.15,0),Vector3(.13,.81,5.79),GLASS)
			r.box(Vector3(x+1.27,3.61,0),Vector3(.2,.1,6.02),TIN)
			for j in 6:
				r.box(Vector3(x,3.22,j*1.12-2.8),Vector3(2.82,.078,.084),TRIM,Vector3(0,0,.31))
				r.box(Vector3(x+1.31,3.14,j*1.12-2.8),Vector3(.15,.92,.093),TRIM)
			for side in [-1,1]:
				r.box(Vector3(x,2.94,side*2.82),Vector3(2.64,.48,.09),TIN)
				r.box(Vector3(x+.63,3.23,side*2.82),Vector3(1.42,.31,.12),TIN,Vector3(0,0,.31))
	else:
		r.box(Vector3(0,2.83,0),Vector3(7.84,.23,5.94),TRIM)
		for i in 7:r.box(Vector3(-3.24+i*1.08,2.954,0),Vector3(1.059,.046,5.49),["746e60","756d5d","817766"][(i+id)%3])
		for side in [-1,1]:
			r.box(Vector3(0,3.,side*2.91),Vector3(7.88,.42,.17),c)
			r.box(Vector3(side*3.82,3.,0),Vector3(.18,.42,5.84),c)
			r.box(Vector3(side*3.82,3.23,0),Vector3(.22,.065,5.96),TIN)
		if med:
			r.solid(Vector3(-.8,3,0),Vector3(4.29,.071,4.29),"cdbf9f",1.,Vector3.ZERO,12)
			for size in [Vector3(3.32,.064,.95),Vector3(.95,.074,3.32)]:r.box(Vector3(-.8,3.06,0),size,"9f3625")
		if field:
			antenna(r)
			for i in 6:r.box(Vector3(-2.5+i*.91,3.2,2.34),Vector3(.886,.48,.58),"887551",Vector3(0,.044*sin(i*5.),0))
		if shop:
			for i in 13:
				var pos=Vector3((i-6)*.559,2.7,3.22)
				var stripe=c if i%2==0 else "d1b780"
				r.box(pos,Vector3(.56,.14,1.24),stripe,Vector3(.23,0,0))
				r.box(pos+Vector3(0,-.21,.57),Vector3(.56,.24,.086),stripe)
			for i in 3:r.box(Vector3(-2.+i*1.13,3.16,-.62),Vector3(1.04,.35,2.42),GLASS,Vector3(.15,0,0))
		if not med and not shop and not field:
			for i in 3:
				var p=Vector3(-2.6+i*1.38,3.41,-.7)
				r.solid(p,Vector3(1.28,1.03,1.28),"656c5d",.92)
				r.solid(p+Vector3.UP*.52,Vector3(1.21,.13,1.21),TRIM)
				r.rod(p,p+Vector3(0,0,2.28),.119,TIN)
		# Weathered air handler, fan grille and return duct.
		r.box(Vector3(2.72,3.26,-.59),Vector3(1.51,.69,2.48),"988e76")
		for j in 2:
			var p=Vector3(2.72,3.62,-1.13+1.09*j)
			r.solid(p,Vector3(1.04,.07,1.04),"353937",1.,Vector3.ZERO,12)
			for k in 5:r.box(p+Vector3.UP*.05,Vector3(.94,.054,.045),TIN,Vector3(0,k*PI/5,0))
		for j in 5:r.box(Vector3(2.72,3.11+.095*j,.662),Vector3(1.25,.046,.065),TRIM)
	r.box(Vector3(0,3.19,3.),Vector3(4.39,.98,.086),"322e28")
	r.box(Vector3(0,2.75,3.02),Vector3(4.39,.066,.054),"d39c3e")
	return r

static func antenna(r):
	var tip=Vector3(-2.1,5.48,-.64)
	for v in [Vector3(-.56,0,-.42),Vector3(.56,0,-.42),Vector3(0,0,.55)]:
		r.rod(tip+v-Vector3.UP*2.54,tip,.062,TRIM)
	for i in 4:
		var p=tip-Vector3.UP*(.4+i*.41)
		r.rod(p-Vector3.RIGHT*.62,p+Vector3.RIGHT*.62,.037,TIN)
	r.solid(tip,Vector3(.23,.27,.23),"d84b28")
