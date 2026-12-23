extends SceneTree
# Deterministic one-shot synthesis. Run with Godot --headless --path game --script ../qa/dusk_sounds.gd.
const RATE=24000
var random=RandomNumberGenerator.new()

func _initialize():
	random.seed=7239
	var beat=PackedFloat32Array()
	for i in RATE/2:
		var t=float(i)/RATE
		var v=0.
		for start in [0.,.185]:
			var x=t-start
			if x<0:continue
			var wave=TAU*((69. if start==0 else 88.)*x+.83*(1.-exp(-x*37.)))
			var envelope=smoothstep(0.,.012,x)*exp(-x*23.)*(1. if start==0 else .54)
			v+=envelope*(sin(wave)+.41*sin(wave*2.)+.19*sin(wave*2.91))
		beat.append(v)
	save("heartbeat",beat)
	for id in 2:
		var buffer=PackedFloat32Array()
		var phase=0.
		var slow=0.
		var fast=0.
		var low=0.
		var throat=0.
		var last=0.
		var length=1.9 if id==0 else 2.46
		for i in int(RATE*length):
			var t=float(i)/RATE
			var x=t/length
			var n=random.randf_range(-1.,1.)
			slow=lerpf(slow,n,.026)
			fast=lerpf(fast,n,.24)
			var breath=fast-slow
			var f=(73. if id==0 else 54.)+18.*sin(PI*x)+5.*sin(t*27.)+3.*sin(t*11.)+12.*slow
			phase+=TAU*f/RATE
			var glottal=pow(maxf(0.,sin(phase)),9.)*(.75+.36*cos(phase*.5))
			var airy=breath*(.36+glottal*.83)
			var raw=glottal+airy
			low=lerpf(low,raw,.016)
			var formant=390.+120.*sin(x*4.6)+id*190.
			var next=(raw-low)*.035+1.957*cos(TAU*formant/RATE)*throat-.958*last
			last=throat
			throat=next
			var env=smoothstep(.01,.23,x)*(1.-smoothstep(.49,.997,x))*(.7+.3*cos(x*13.))
			buffer.append((.16*airy+.4*(raw-low)+.52*throat)*env)
		save("rasp"+str(id),buffer)
	quit()

func save(key,samples):
	var wave=AudioStreamWAV.new()
	wave.mix_rate=RATE
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	var bytes=PackedByteArray()
	bytes.resize(samples.size()*2)
	var peak=.001
	for sample in samples:peak=maxf(peak,absf(sample))
	for i in samples.size():bytes.encode_s16(2*i,roundi(samples[i]*30000./peak))
	wave.data=bytes
	var path=ProjectSettings.globalize_path("res://sounds/"+key+".wav")
	print(key," ",wave.get_length()," ",wave.save_to_wav(path))
