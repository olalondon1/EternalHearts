extends "res://stage.gd"

var past=false
var pool
var stars=[]
var city=[]
var blooms=[]
var companion
var ghost

func create(data):
	build(data.profile,false,true)
	rng.seed=714
	camera.position=Vector3(0,10,13)
	camera.look_at(Vector3(0,.7,0))
	camera.size=10.9
	camera.environment.background_color=Color("241e4a")
	for i in 18:
		box(0,-.12,-4.25+i*.5,14,.23,.493,"353657" if i%2 else "373855")
	for s in [-1,1]:
		box(s*6.93,.35,0,.14,.72,8.95,"191935")
		box(s*6.93,.77,0,.16,.06,8.95,gold)
		for z in [-3.72,3.72]:
			box(s*4.6,.21,z,3.84,.45,.98,"252344")
			for i in 17:
				var x=s*(2.85+i*.214)
				var leaf=box(x,.57,z,.34,.77,.61,"226261",1)
				leaf.rotation.z=rng.randf_range(-.6,.6)
				blooms.append(box(x,.94+rng.randf_range(-.12,.16),z,.22,.22,.23,["ed829b","f8ba86","b497ff"][i%3],1,true))
			obstacles.append(Rect2(s*4.6-2.18,z-.85,4.36,1.7))
		for z in [-2.56,2.56]:
			var x=s*6.18
			box(x,1.17,z,.09,2.34,.09,gold,2)
			box(x,2.37,z,.37,.48,.37,"ffda9c",1,true)
			lamp(x,2.28,z,"ffaf67",2.6,4)
	for x in range(-7,8):
		box(x,.45,-4.4,.06,.89,.06,gold,2)
	box(0,.89,-4.4,14,.06,.06,gold)
	for i in 32:
		var x=-15.5+i
		var h=rng.randf_range(4.9,8.3)
		city.append(box(x,h/2-6,-6.5,.98,h,1.2,"191938"))
		for y in 8:
			for j in 2:
				if rng.randf()>.57: box(x-.21+j*.42,h-6.25-y*.42,-5.88,.19,.12,.04,"ffbf93" if i%2 else "929cfc",0,true)
	for i in 3:
		box(0,.045+i*.05,0,3.72-i*.24,.12,3.72-i*.24,[blue,gold,"543858"][i],2)
	pool=box(0,.23,0,3.03,.07,3.03,"467699",2,true)
	for r in [1.27,.87,.44]:
		var ring=Node3D.new()
		add_child(ring)
		for i in 16:
			var a=i*TAU/16
			shape(ring,Vector3(cos(a)*r,.29,sin(a)*r),Vector3(.064,.045,.064),ivory,1,true)
		stars.append(ring)
	obstacles.append(Rect2(-1.78,-1.78,3.56,3.56))
	# Brass telescope on the west parapet.
	for i in 3:
		var a=i*TAU/3
		var leg=box(-4.8+.21*cos(a),.67,-1.55+.21*sin(a),.065,1.55,.065,gold,2)
		leg.rotation=Vector3(-.33*sin(a),0,.33*cos(a))
	box(-4.8,1.52,-1.55,.36,1.89,.36,"c49159",2).rotation.z=1.22
	box(-5.63,1.82,-1.55,.51,.2,.51,"91daef",2,true).rotation.z=1.22
	obstacles.append(Rect2(-5.46,-2.14,1.32,1.24))
	# Public phone under a copper canopy.
	for x in [4.22,5.35]:
		box(x,1.16,1.47,.11,2.32,.12,"b44958")
	box(4.78,2.32,1.47,1.49,.21,1.05,"ca5069")
	box(4.78,1.23,1.47,.98,1.98,.18,"362742")
	box(4.78,1.67,1.61,.76,.28,.09,"ffe3ab",0,true)
	box(4.51,1.1,1.7,.15,.66,.15,"0d1026",2)
	for y in 3:
		for x in 3: box(4.74+x*.13,.89+y*.15,1.655,.085,.082,.06,ivory)
	obstacles.append(Rect2(3.95,.95,1.67,1.1))
	hero=person(Vector3(data.x,0,data.z),data.profile.skin,data.profile.hair,data.profile.dress,data.profile.skirt)
	companion="Elian" if data.flags.get("choice","").begins_with("Give") else "Nadia"
	if companion=="Elian": partner=person(Vector3(4.4,0,-1.82),"ad674c","27182b","1a2049",false)
	else: partner=person(Vector3(4.4,0,-1.82),"b57453","372134","24575d",true)
	partner.rotation.y=-.65
	ghost=person(Vector3(4.4,0,-1.82),data.profile.skin,"eae2f4","8273be",data.profile.skirt)
	obstacles.append(Rect2(3.94,-2.28,.92,.92))
	points={companion:partner.position+Vector3.UP*1.2,"Mirror pool":Vector3(0,.25,0),"Telescope":Vector3(-4.8,1.55,-1.55),"Payphone":Vector3(4.8,1.55,1.47)}
	set_time(data.get("past",false))

func set_time(before):
	past=before
	partner.visible=not past
	ghost.visible=past
	light.light_color=Color("a992ff" if past else "ffd0a6")
	camera.environment.background_color=Color("492353" if past else "181934")
	pool.material_override.albedo_color=Color("9b5aaa" if past else "437a99")
	for flower in blooms: flower.visible=not past
	for i in city.size(): city[i].rotation.z=sin(i)*.18 if past else 0.
func _process(dt):
	super(dt)
	if calm: return
	for i in stars.size(): stars[i].rotation.y+=dt*(i+1)*(.23 if past else -.23)
	if ghost: ghost.position.y=.08+.08*sin(clock*2)
