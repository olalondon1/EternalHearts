extends Node3D
var camera=Camera3D.new()
var hero
var partner
var enemy
var light
var obstacles=[]
var points={}
var clock=0.
var wedding=false
var rain=[]
var guests=[]
var frozen=false
var calm=false
var mats={}
var gold="d8a48f"
var wood="482d40"
var blue="25223e"
var ivory="fff1da"
var rng=RandomNumberGenerator.new()

func shape(parent,pos,size,col,kind=0,glow=false):
	var m=MeshInstance3D.new()
	if kind==0: m.mesh=BoxMesh.new()
	elif kind==1:
		m.mesh=SphereMesh.new()
		m.mesh.radial_segments=12
		m.mesh.rings=7
	else:
		m.mesh=CylinderMesh.new()
		m.mesh.height=1
		m.mesh.radial_segments=16
		if kind==3: m.mesh.top_radius=.25
	m.scale=size
	m.position=pos
	var key=col+str(glow)
	if not mats.has(key):
		var mat=StandardMaterial3D.new()
		mat.albedo_color=Color(col)
		mat.roughness=.48
		if glow: mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mats[key]=mat
	m.material_override=mats[key]
	parent.add_child(m)
	return m

func box(x,y,z,w,h,d,c,kind=0,lit=false):
	return shape(self,Vector3(x,y,z),Vector3(w,h,d),c,kind,lit)

func lamp(x,y,z,col,power,radius):
	var l=OmniLight3D.new()
	l.position=Vector3(x,y,z)
	l.light_color=Color(col)
	l.light_energy=power
	l.omni_range=radius
	add_child(l)
	return l

func person(pos,skin,hair,dress,skirt):
	var root=Node3D.new()
	root.position=pos
	add_child(root)
	var body=Node3D.new()
	root.add_child(body)
	for s in [-1,1]:
		var leg=Node3D.new()
		leg.position=Vector3(s*.115,.7,0)
		root.add_child(leg)
		shape(leg,Vector3(0,-.32,0),Vector3(.18,.68,.19),"181729",2)
		shape(leg,Vector3(0,-.62,.04),Vector3(.19,.15,.33),"100f20",1)
		var arm=shape(body,Vector3(s*.293,1.,0),Vector3(.16,.58,.19),dress,1)
		arm.rotation.z=s*.14
		shape(body,Vector3(s*.33,.74,0),Vector3(.136,.2,.16),skin,1)
	shape(body,Vector3(0,1.,0),Vector3(.56,.74,.38),dress,1)
	if skirt: shape(body,Vector3(0,.54,0),Vector3(.86,.89,.76),dress,3)
	shape(body,Vector3(0,.87,0),Vector3(.55,.055,.39),gold,2)
	shape(body,Vector3(0,1.35,0),Vector3(.19,.24,.19),skin,2)
	shape(body,Vector3(0,1.56,0),Vector3(.48,.55,.48),skin,1)
	shape(body,Vector3(0,1.70,-.045),Vector3(.55,.38,.56),hair,1)
	if skirt: shape(body,Vector3(0,1.40,-.16),Vector3(.55,.75,.32),hair,1)
	for s in [-1,1]:
		shape(body,Vector3(.094*s,1.56,.218),Vector3(.059,.069,.029),"20152b",1)
		shape(body,Vector3(.233*s,1.45,0),Vector3(.045,.085,.045),gold,1,true)
	shape(body,Vector3(0,1.458,.219),Vector3(.09,.019,.022),"973657",1)
	shape(body,Vector3(0,1.27,.141),Vector3(.08,.12,.07),gold,1,true)
	return root

func build(profile,ceremony=false,rooftop=false):
	wedding=ceremony
	rng.seed=99
	add_child(camera)
	camera.current=true
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=10.5
	camera.position=Vector3(0,13,12)
	camera.look_at(Vector3(0,.25,0))
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("181334")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d6c3ff")
	env.ambient_light_energy=.44
	camera.environment=env
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-54,-32,0)
	sun.light_color=Color("ffe5cd")
	sun.light_energy=.72
	sun.shadow_enabled=true
	light=sun
	if rooftop: return
	for i in 28:
		box(0,-.11,-4.05+i*.3,14,.2,.292,["694355","714858","744f5c"][i%3] if not wedding else "af8393")
	for x in [-6.96,6.96]:
		box(x,1.4,0,.16,2.8,8.4,blue)
		box(x,2.83,0,.2,.06,8.4,gold)
	for i in 39:
		var x=-15+i*.8
		var h=rng.randf_range(3,9)
		box(x,h/2-4,-7,.78,h,2,"27284e")
		for j in 12:
			if rng.randf()>.4: box(x,h-4.2-j*.43,-5.98,.32,.15,.05,"fbb783" if i%2 else "869cff",0,true)
	for s in [-1,1]:
		box(s*5,1.65,-4.2,4,3.3,.2,blue)
		for i in 7: box(s*(3+i*.09),1.64,-3.94,.18,3.3,.3,"76194a",2)
		lamp(s*3,2,-2,"ff9e78",1.6,5)
	for x in range(-3,4): box(x,1.6,-4.15,.06,3.2,.07,gold)
	for y in [.1,1.1,3.2]: box(0,y,-4.15,6,.063,.08,gold)
	hero=person(Vector3(0,0,1),profile.skin,profile.hair,profile.dress,profile.skirt)
	partner=person(Vector3(4.85,0,-2.62),"ad674c","27182b","1a2049",false)
	if wedding:
		box(0,.012,0,3,.026,8,"992148")
		for s in [-1,1]:
			box(s*1.42,.033,0,.04,.022,8,gold)
			for j in 5:
				var z=-3+j*1.5
				box(s*2,.6,z,.075,1.2,.075,gold,2)
				box(s*2,1.26,z,.22,.36,.22,"ffeaba",1,true)
				person(Vector3(s*3,0,z),"bf8064","362239",["863766","353666","e69977"][j%3],j%2==0).rotation.y=-s*1.57
		for i in 55:
			var a=i*PI/54
			box(cos(a)*2,1.1+sin(a)*2,-2,.33,.32,.35,[ivory,"ec7896",gold][i%3],1)
		camera.projection=Camera3D.PROJECTION_PERSPECTIVE
		camera.fov=39
		for i in 135:
			var drop=box(rng.randf_range(-4,4),rng.randf_range(0,5),rng.randf_range(-2.9,2.9),.006,.094,.006,"cce0ff",0,true)
			rain.append(drop)
		for child in get_children():
			if child is Node3D and child.get_child_count()==3 and child!=hero and child!=partner: guests.append(child)
		return
	partner.visible=false
	box(4.85,1.33,-4.02,1.7,2.66,.16,wood)
	for x in [4.06,5.64]: box(x,1.33,-3.91,.05,2.66,.04,gold)
	box(5.41,1.17,-3.85,.15,.15,.14,gold,1)
	box(-4.93,.36,-2.54,3.02,.73,2.99,wood)
	box(-4.93,.81,-2.54,2.94,.29,2.91,ivory)
	box(-4.93,.99,-2.04,2.97,.16,2,"8b3962")
	for x in [-5.62,-4.23]: box(x,1.02,-3.47,1.24,.26,.67,ivory,1)
	for i in 4: box(0,.012+i*.006,0,5.6-i*.19,.014,4.1-i*.19,["372544",gold,"382342","6b2849"][i],2)
	box(0,.39,-2.87,4,.62,1.29,"214152")
	box(0,.95,-3.4,4,1.12,.33,"225565")
	for x in [-1.8,1.8]:
		box(x,.75,-2.85,.4,.65,1.37,"326675")
		box(x*.72,.97,-3,.65,.65,.28,gold).rotation.z=.25
	box(0,.42,-.56,2.42,.13,1.1,wood,2)
	box(0,.22,-.56,1,.43,.7,gold,2)
	box(.43,.5,-.56,.61,.03,.45,ivory,0,true).rotation.y=.2
	box(.43,.52,-.56,.48,.02,.35,"ad7590").rotation.y=.2
	for x in [-.65,-.38,-.91]:
		box(x,.65,-.56,.13,.34,.13,ivory,2)
		box(x,.86,-.56,.07,.15,.07,"ffe199",1,true)
	lamp(-.61,1.25,-.57,"ffa360",1.8,2.6)
	for x in [-5.85,5.85]:
		box(x,.43,2.4,1.78,.86,1.1,wood)
		box(x,.88,2.4,1.83,.08,1.15,gold)
		box(x,1.22,2.4,.12,.76,.12,gold,2)
		box(x,1.64,2.4,.7,.55,.7,"ffcb96",3,true)
		lamp(x,1.95,2.4,"ffae7a",2,4)
	for z in [-1.3,1.0]:
		box(6.23,.39,z,.68,.8,.68,"ad7155",2)
		for i in 13:
			var leaf=box(6.23+rng.randf_range(-.33,.33),1.25,z+rng.randf_range(-.3,.3),.23,1.43,.29,"266657",1)
			leaf.rotation.z=rng.randf_range(-.82,.82)
	obstacles=[Rect2(-6.8,-4,3.7,3.32),Rect2(-2.34,-4,4.68,2.15),Rect2(-1.48,-1.39,2.96,1.68),Rect2(-7,1.5,2.42,1.79),Rect2(4.58,1.5,2.42,1.79),Rect2(5.55,-2,1.45,3.7)]
	points={"Photograph":Vector3(.43,.62,-.56),"Bed":Vector3(-4.93,1,-1.65),"Sofa":Vector3(0,1,-2.67),"Door":Vector3(4.85,1,-3.7),"Wardrobe":Vector3(-5.65,1,2.4),"Radio":Vector3(5.65,1,2.4)}
	enemy=Node3D.new()
	add_child(enemy)
	enemy.position=Vector3(-3,0,1)
	enemy.visible=false
	shape(enemy,Vector3(0,1,0),Vector3(1.14,2,.93),"110d25",3)
	shape(enemy,Vector3(0,2,0),Vector3(.79,.95,.81),"160920",1)
	for s in [-1,1]:
		shape(enemy,Vector3(s*.16,2,.37),Vector3(.19,.05,.1),"ff245e",1,true)

func walk(dir,dt):
	var step=dir.limit_length()*dt*4
	for v in [Vector3(step.x,0,0),Vector3(0,0,step.y)]:
		var pos=hero.position+v
		var ok=abs(pos.x)<6.48 and abs(pos.z)<3.7
		for r in obstacles:
			if r.has_point(Vector2(pos.x,pos.z)): ok=false
		if ok: hero.position=pos
	if dir.length()>.05: hero.rotation.y=atan2(dir.x,dir.y)
	for i in [1,2]:
		hero.get_child(i).rotation.x=(1 if i==1 else -1)*sin(clock*12)*dir.length()*.48
	camera.position.x=lerp(camera.position.x,hero.position.x*.21,min(1.,dt*4))

func _process(dt):
	clock+=dt
	if not hero: return
	hero.get_child(0).position.y=.014*sin(clock*3)
	if wedding:
		if frozen: return
		for drop in rain:
			drop.position.y=fposmod(drop.position.y-dt*4.8,5.)
		for guest in guests:
			guest.rotation.z=.043*sin(clock*3+guest.position.z)
		if calm: clock=0.
		var v=Vector3(.55,0,0).rotated(Vector3.UP,clock*.64)
		hero.position=-v+Vector3.RIGHT*offset_step
		partner.position=v+Vector3.RIGHT*offset_step
		hero.rotation.y=clock*.64+PI/2+spin
		partner.rotation.y=clock*.64-PI/2
		camera.position=Vector3(2*sin(clock*.24),2.13,5.4+cos(clock*.29))
		camera.look_at(Vector3(0,.63,0))

func shatter():
	for child in get_children():
		if child is MeshInstance3D and child.position.y>0.2:
			var direction=child.position.normalized()
			var t=child.create_tween().set_parallel()
			t.tween_property(child,"position",child.position+direction*6,.85).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			t.tween_property(child,"rotation:x",rng.randf_range(-4,4),.85)
func closeup():
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	camera.fov=35
	camera.position=Vector3(4.9,1.67,.7)
	camera.look_at(Vector3(4.85,.91,-2.62))
	hero.visible=false
func overhead():
	hero.visible=true
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=10.5
	camera.position=Vector3(0,13,12)
	camera.look_at(Vector3(0,.25,0))

var offset_step=0.
var spin=0.
var step_animation
func dance_step(index):
	if calm: return
	if step_animation: step_animation.kill()
	step_animation=create_tween().set_trans(Tween.TRANS_SINE)
	if index==1:
		spin=0.
		step_animation.tween_property(self,"spin",TAU,.48)
	else:
		spin=0.
		step_animation.tween_property(self,"offset_step",(index-1)*.43,.21)
		step_animation.tween_property(self,"offset_step",0.,.25)

var music_lid
func add_music_box(opened):
	var x=-3.05
	var z=2.63
	obstacles.append(Rect2(x-1,z-.81,2,1.62))
	points["Music box"]=Vector3(x,1.22,z)
	box(x,.43,z,1.28,.85,.82,wood)
	box(x,.88,z,1.34,.06,.88,gold)
	box(x,1.07,z,1.03,.34,.66,"301836")
	box(x,1.21,z,1.05,.05,.67,gold)
	for i in 3:
		box(x+(i-1)*.26,1.27,z,.17,.07,.42,["a698ef","ffad9e","ecd06c"][i],0,true)
		box(x+(i-1)*.26,1.07,z+.34,.085,.085,.055,gold,1,true)
	music_lid=Node3D.new()
	add_child(music_lid)
	music_lid.position=Vector3(x,1.32,z-.34)
	shape(music_lid,Vector3(0,0,.34),Vector3(1.09,.105,.7),"813159")
	shape(music_lid,Vector3(0,.06,.34),Vector3(.37,.04,.37),gold,2,true)
	shape(music_lid,Vector3(0,-.06,.34),Vector3(.83,.03,.49),"9483c2",0,true)
	if opened: music_lid.rotation.x=-1.82

func open_box():
	if calm: music_lid.rotation.x=-1.82
	else: music_lid.create_tween().tween_property(music_lid,"rotation:x",-1.82,.7)
