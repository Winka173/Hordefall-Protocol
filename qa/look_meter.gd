extends "res://combo_look.gd"
# The look of the combinations with a stopwatch on it.
var spent={}
func note(key,from):
	var t=Time.get_ticks_usec()-from
	var row=spent.get(key,[0,0,0])
	spent[key]=[row[0]+1,row[1]+t,maxi(row[2],t)]
func draw(g,c,dt):
	var t=Time.get_ticks_usec()
	super(g,c,dt)
	note("draw",t)
func ground(g,e,a,b,r,sup,mix):
	var t=Time.get_ticks_usec()
	var out=super(g,e,a,b,r,sup,mix)
	note("ground%d"%e,t)
	return out
func fireball(g,p,size,sup):
	var t=Time.get_ticks_usec()
	super(g,p,size,sup)
	note("fireball",t)
func splash(g,p,r):
	var t=Time.get_ticks_usec()
	super(g,p,r)
	note("splash",t)
func shards(g,p,r,sup=false):
	var t=Time.get_ticks_usec()
	super(g,p,r,sup)
	note("shards",t)
func dress(g,c):
	var t=Time.get_ticks_usec()
	super(g,c)
	note("dress",t)
func text():
	var out=""
	for k in spent:if spent[k][1]>300:out+=" %s %dx avg %d max %d us;"%[k,spent[k][0],spent[k][1]/spent[k][0],spent[k][2]]
	return out
