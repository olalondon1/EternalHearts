extends Node
const Case=preload("res://investigation.gd")
const Story=preload("res://story.gd")
const Stage=preload("res://stage.gd")
const Skyline=preload("res://skyline.gd")
const Archive=preload("res://archive.gd")
const Score=preload("res://score.gd")
var serif=preload("res://Cinzel.ttf")
var archive=Archive.new()
var music=Score.new()
var screen=CanvasLayer.new()
var stage
var data={}
var slot=1
var state=""
var reduced=false
var gentle=false
var stick
var finger=-2
var axis=Vector2.ZERO
var action
var nearby=""
var hp=3
var resolve=3
var cooldown=0.
var danger=0.
var meter
var save_timer=0.
var rose="efbc9f"
var cream="fff7ea"
var config=ConfigFile.new()
func _ready():
	add_child(music)
	add_child(screen)
	config.load("user://options.cfg")
	reduced=config.get_value("game","motion",false)
	gentle=config.get_value("game","gentle",false)
	music.volume=config.get_value("game","volume",.55)
	menu()

func clear(mode="dialog"):
	state=mode
	finger=-2
	axis=Vector2.ZERO
	for c in screen.get_children():
		screen.remove_child(c)
		c.queue_free()
	if is_instance_valid(stage): stage.process_mode=Node.PROCESS_MODE_INHERIT if mode in ["play","wedding","create"] else Node.PROCESS_MODE_DISABLED

func remove_world():
	if is_instance_valid(stage):
		remove_child(stage)
		stage.queue_free()
	stage=null

func put(c,x,y,w,h):
	c.size=Vector2(w,h)
	screen.add_child(c)
	c.position=Vector2(x,y)
	c.size=Vector2(w,h)
	return c
func style(color,border="00000000",radius=10):
	var s=StyleBoxFlat.new()
	s.bg_color=Color(color)
	s.border_color=Color(border)
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	return s
func panel(x,y,w,h,color="111329f7",border="69495b",radius=12):
	var p=Panel.new()
	p.add_theme_stylebox_override("panel",style(color,border,radius))
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return put(p,x,y,w,h)
func label(t,x,y,w,h,size=22,col="fff7ea",formal=false,center=false):
	var l=Label.new()
	l.clip_text=true
	l.text=t
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if formal: l.add_theme_font_override("font",serif)
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(col))
	return put(l,x,y,w,h)
func button(t,x,y,w,cb,primary=false,h=55):
	var b=Button.new()
	b.text=t
	b.add_theme_font_size_override("font_size",20)
	b.add_theme_stylebox_override("normal",style("edb69a" if primary else "1c1a34ed","edb69a" if primary else "87596a"))
	for key in ["hover","pressed","focus"]: b.add_theme_stylebox_override(key,style("a3395a","ffdfaa"))
	b.add_theme_color_override("font_color",Color("211332" if primary else cream))
	b.add_theme_color_override("font_hover_color",Color(cream))
	b.pressed.connect(func():
		if b.get_parent()!=screen: return
		music.tone(26)
		cb.call())
	return put(b,x,y,w,h)
func sky():
	var s=put(Skyline.new(),0,0,1280,720)
	s.motion=not reduced
	s.mouse_filter=Control.MOUSE_FILTER_IGNORE
func menu():
	remove_world()
	clear("menu")
	data={}
	music.mode="menu"
	sky()
	label("✦    A U R E L I A     /     2 3 : 5 9    ✦",47,68,575,40,16,rose,false,true)
	label("Eternal Hearts",14,107,645,103,66,cream,true,true)
	label("B E Y O N D     D E S T I N Y",46,213,575,41,22,rose,true,true)
	var exists=false
	for i in range(1,4):
		if archive.read(i): exists=true
	var b=button("CONTINUE" if exists else "CONTINUE   ·   No save",158,304,350,slots.bind(false),exists)
	b.disabled=not exists
	button("NEW DESTINY",158,372,350,slots.bind(true),not exists)
	button("MEMORIES",158,440,350,slots.bind(false,true))
	button("SETTINGS",158,508,350,settings)
	button("EXTRAS",158,576,350,extras)
func header(title):
	clear()
	sky()
	panel(130,55,1020,610)
	label(title,190,91,900,62,36,rose,true)
	button("Back",190,562,190,menu)
func extras():
	header("The ninety-ninth life")
	label("THE WEDDING THAT NEVER HAPPENED\n\nDrag the left circle or use WASD to move. Approach a gold marker and tap the action or press E. During a breach, let the shadow draw near, then pulse with Space.\n\nOriginal procedural city, characters and piano score • Cinzel under SIL OFL\n\nFirst playable   /   0.3",190,160,886,360)
func slots(fresh,gallery=false):
	header("New destiny" if fresh else ("Memory garden" if gallery else "Continue"))
	for i in range(1,4):
		var d=archive.read(i)
		var b=button("0%d     /     "%i+(str(d.profile.name)+"     •     "+d.phase.to_upper()+"     •     "+str(d.history.size())+" memories" if d else "Empty"),190,190+i*80,880,select.bind(i,fresh,gallery))
		b.disabled=not d and not fresh
func select(i,fresh,gallery):
	slot=i
	data=archive.read(i)
	if fresh:
		if data:
			header("Replace this life?")
			label("The first wedding scene will overwrite "+data.profile.name+"’s save in slot "+str(slot)+".",190,195,850,120)
			button("Create new character",190,370,420,create_profile,true)
		else: create_profile()
	elif gallery: memories(menu)
	else: resume_game()
func settings():
	header("Settings")
	var slider=HSlider.new()
	slider.max_value=100
	slider.value=music.volume*100
	slider.value_changed.connect(func(v):
		music.volume=v/100.
		save_options())
	label("Sound level",190,180,300,49)
	put(slider,460,180,540,50)
	button("Reduced motion   /   "+("On" if reduced else "Off"),190,280,580,toggle.bind(true))
	button("Gentle encounters   /   "+("On" if gentle else "Off"),190,358,580,toggle.bind(false))
	label("Gentle mode allows you to calm the shadow without combat.",190,435,860,63,19,rose)
func toggle(motion):
	if motion: reduced=not reduced
	else: gentle=not gentle
	save_options()
	settings()
func save_options():
	config.set_value("game","motion",reduced)
	config.set_value("game","gentle",gentle)
	config.set_value("game","volume",music.volume)
	config.save("user://options.cfg")
func create_profile():
	data=Story.fresh({"name":"Ari","skin":"a86348","hair":"291929","dress":"a01d4d","skirt":true})
	customize()
func customize():
	remove_world()
	clear("create")
	stage=Stage.new()
	add_child(stage)
	stage.build(data.profile)
	stage.hero.position=Vector3(1.45,0,1.6)
	stage.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	stage.camera.fov=34
	stage.camera.position=Vector3(2.55,1.58,5.65)
	stage.camera.look_at(Vector3(.47,1,1.6))
	panel(52,45,595,630)
	label("Who will you be?",98,81,510,65,35,rose,true)
	label("YOUR NAME    /    AGE 27",98,155,470,40,16)
	var field=LineEdit.new()
	field.text=data.profile.name
	field.max_length=16
	field.add_theme_font_size_override("font_size",24)
	field.text_changed.connect(func(t): data.profile.name=t.strip_edges())
	put(field,98,201,494,55)
	var row=0
	for key in ["skin","hair","dress"]:
		label({"skin":"Skin","hair":"Hair","dress":"Fabric"}[key],98,291+row*64,130,50)
		var colors={"skin":["542f29","a86348","cf9065","f1be99"],"hair":["291929","804034","e2aa61","cdcada"],"dress":["a01d4d","254462","317968","f3ddb8"]}[key]
		for j in 4:
			var b=button("✓" if colors[j]==data.profile[key] else "",245+86*j,291+row*64,76,change.bind(key,colors[j]),false,49)
			b.add_theme_stylebox_override("normal",style(colors[j],rose))
		row+=1
	button("Silhouette   /   "+("Gown" if data.profile.skirt else "Suit"),98,490,494,change.bind("skirt",not data.profile.skirt))
	button("Back",98,578,124,menu)
	button("Begin the ceremony",237,578,355,begin,true)
func change(key,v):
	data.profile[key]=v
	customize()
func begin():
	if data.profile.name=="": data.profile.name="Ari"
	save()
	resume_game()
func save():
	if not data: return
	if is_instance_valid(stage) and not stage.wedding and state!="create":
		data.x=stage.hero.position.x
		data.z=stage.hero.position.z
	if not archive.write(slot,data): label("Save failed • Check storage",420,0,440,45,20,rose)
func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_CLOSE_REQUEST,NOTIFICATION_APPLICATION_FOCUS_OUT] and state in ["play","dialog","wedding","phone"]:
		if data and is_instance_valid(stage): save()
		axis=Vector2.ZERO
		finger=-2
func resume_game():
	remove_world()
	if data.phase=="end": return ending()
	if data.phase=="roof":
		stage=preload("res://rooftop.gd").new()
		add_child(stage)
		stage.calm=reduced
		stage.create(data)
		music.mode="roof"
		play()
		return
	stage=Stage.new()
	add_child(stage)
	stage.calm=reduced
	stage.build(data.profile,data.phase=="wedding")
	if stage.wedding:
		music.mode="menu"
		if data.flags.has("vow"):
			freeze()
			return
		reception()
		return
	stage.add_music_box(data.flags.has("cylinder"))
	stage.hero.position=Vector3(data.x,0,data.z)
	if stage.obstacles.back().has_point(Vector2(data.x,data.z)): stage.hero.position.z=1.57
	music.mode="room"
	if data.phase=="choice" and data.flags.has("choice"): call_self()
	elif data.phase=="choice": decision()
	elif data.phase=="fight": battle()
	elif data.phase=="door": meeting()
	elif data.phase=="call": call_self()
	else: play()
func say(who,words,choices):
	clear("wedding" if is_instance_valid(stage) and stage.wedding else "dialog")
	var y=505-choices.size()*61
	panel(104,y,1072,692-y)
	label(who,145,y+17,990,39,20,rose,true)
	label(words,145,y+57,985,103,23)
	for i in choices.size(): button(choices[i][0],145,y+168+i*61,990,choices[i][1],i==0,51)
func dance():
	say("Elian Vale","Your friend Zayne just asked the orchestra to play his ringtone. Dance with me before they agree?",[["Take his hand",waltz],["Ask about the woman in black",stranger],["Return to the guests",reception]])
func stranger():
	Story.remember(data,"veil",["Followed the stranger","She wore my ring on a chain.",0,0,1])
	say("The Veiled One","She opens her palm. Your ring hangs on a chain. “You asked me to stop you if you ever got this far.”",[["Run back to Elian",waltz]])
func vow():
	say("The last dance","His hand trembles against your waist. “If we could start over tomorrow, what would you wish for?”",options(Story.vows,"vow",freeze))
func options(entries,key,next):
	var out=[]
	for e in entries: out.append([e[0],choose.bind(key,e,next)])
	return out
func choose(key,e,next):
	Story.remember(data,key,e)
	save()
	say("Elian Vale",e[1],[["Continue",next]])
func freeze():
	music.stop_all()
	stage.frozen=true
	stage.process_mode=Node.PROCESS_MODE_DISABLED
	say("11:59 PM   /   The last note","The violinist’s bow hangs still. A drop of rain rests in the air between you. Only Elian moves.\n“If you remember who I really am, promise me you will still love me.”",[["Hold on",fracture]])
	stage.process_mode=Node.PROCESS_MODE_DISABLED
func fracture():
	clear("transition")
	music.tone(-24)
	var veil=panel(0,0,1280,720,"060617","060617",0)
	veil.modulate.a=0
	var tween=create_tween()
	if not reduced:
		stage.shatter()
		tween.tween_property(stage.camera,"fov",88.,.42)
		tween.parallel().tween_property(stage.light,"light_energy",6.,.42)
	tween.tween_property(veil,"modulate:a",1.,.65)
	tween.tween_interval(.6)
	tween.tween_callback(wake)
func wake():
	data.phase="room"
	save()
	resume_game()
	say("Aurelia   /   Seven years earlier","At midnight the ceiling split like an eggshell. Now you’re barefoot in a stranger’s apartment. A wedding photograph slips from your hand onto the table.",[["Get up",play]])
var markers={}
func play():
	clear("play")
	var fighting=data.phase=="fight"
	panel(24,20,735,75)
	var goal="Find the photograph on the coffee table"
	if data.flags.has("photo"): goal="Phone   /   Read the unknown message"
	if data.flags.has("sms"): goal="Someone is knocking   /   Approach the door"
	if data.phase=="roof": goal=roof_goal()
	if fighting: goal="Pulse when the shadow is within 3 metres"
	label(goal,46,29,700,54,23)
	button("Pause",1117,25,134,pause_game)
	panel(55,495,172,172,"211332a0","ecb493",86)
	stick=panel(106,546,70,70,"e8bdaaaa","ffdfbb",35)
	markers={}
	if fighting:
		meter=label("",44,103,920,56,22,cream)
		action=button("Pulse",975,575,260,pulse,true,82)
	else:
		for key in stage.points:
			markers[key]=label("◆",0,0,40,40,23,"ffd6a5",false,true)
		button("Phone",958,25,143,phone)
		if data.phase=="roof":
			label("LIFE 98" if stage.past else "LIFE 99",771,26,180,51,22,rose,true,true)
		elif not data.flags.has("cylinder"):
			button("Music box   %d/3"%Case.found(data),766,25,179,notebook.bind(play))
		action=button("Explore",957,586,282,interact,true,72)
		action.visible=false
		nearby=""
func pause_game():
	save()
	say("Paused   /   Life 99","Your place in this life is saved. A paused battle restarts when loaded from the title screen.",[["Resume",play],["Memories",memories.bind(play)],["Return to title",menu]])
func _input(e):
	if state=="steps" and e is InputEventKey and e.pressed and not e.echo:
		var index=[KEY_LEFT,KEY_UP,KEY_RIGHT].find(e.keycode)
		if index>=0: step_dance(index)
		return
	if state!="play": return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE: pause_game()
		elif data.phase=="fight":
			if e.keycode==KEY_SPACE: pulse()
		elif e.keycode==KEY_E: interact()
		elif e.keycode==KEY_P: phone()
		return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1):
		var idx=e.index if e is InputEventScreenTouch else -1
		if e.pressed and e.position.distance_to(Vector2(141,581))<127 and finger==-2: finger=idx
		if not e.pressed and idx==finger:
			finger=-2
			axis=Vector2.ZERO
	if (e is InputEventScreenDrag or e is InputEventScreenTouch) and finger==e.index or (e is InputEventMouseMotion or e is InputEventMouseButton) and finger==-1:
		axis=((e.position-Vector2(141,581))/65).limit_length()
func _process(dt):
	if state!="play": return
	var dir=axis+Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
	stick.position=Vector2(106,546)+axis*51
	stage.walk(dir.limit_length(),min(dt,.06))
	save_timer+=dt
	if save_timer>6:
		save_timer=0
		if dir.length()>.01: save()
	if data.phase=="fight":
		tick_enemy(dt)
		return
	nearby=""
	var dist=2.36
	for key in stage.points:
		var p=stage.points[key]
		markers[key].position=stage.camera.unproject_position(p+Vector3.UP*(.57+.07*sin(stage.clock*3)))-Vector2(20,20)
		var d=Vector2(stage.hero.position.x-p.x,stage.hero.position.z-p.z).length()
		if d<dist:
			nearby=key
			dist=d
	action.visible=nearby!=""
	action.text=("Other self" if data.phase=="roof" and stage.past and nearby==stage.companion else nearby)+"   /   E"
func interact():
	if nearby=="": return
	if data.phase=="roof":
		roof_interact()
		return
	match nearby:
		"Photograph":
			clear()
			sky()
			panel(130,430,1020,240)
			label("AURELIA    /    The wedding photograph",168,453,940,50,27,rose,true)
			label("You recognise the two figures. The date is seven years from today.",168,516,952,50)
			button("Turn it over",168,587,360,photo,true)
		"Door":
			if data.flags.has("sms"):
				data.phase="door"
				save()
				meeting()
			else: say("The door","The deadbolt is on the outside.",[["Step away",play]])
		"Wardrobe":
			data.profile.dress="254462" if data.profile.dress!="254462" else "a01d4d"
			save()
			resume_game()
		"Music box":
			if data.flags.has("cylinder"):
				say("Wax cylinder   /   Life 98",response_for("cylinder"),[["Put it back",play]])
			else:
				melody=[]
				notebook(play,true)
		"Radio","Bed","Sofa":
			var obj=nearby
			var clue=Case.clues[obj]
			var note=Case.notes[{"Bed":2,"Sofa":0,"Radio":1}[obj]]
			music.tone(note)
			Story.remember(data,obj,["Searched the "+obj.to_lower(),clue[1],0,0 if obj=="Radio" else 1,0])
			save()
			say(clue[2],clue[1],[["Leave it playing" if obj=="Radio" else "Return",play],["Review evidence",notebook.bind(play)]])
func photo():
	var note="This is our 99th life. Please don't let me die again."
	Story.remember(data,"photo",["Turned over the photograph",note,0,1,1])
	save()
	music.tone(27)
	say("In your own handwriting",note+"\n\nYour phone vibrates. There’s no SIM card in it.",[["Check phone",phone],["Put it away",play]])
func phone():
	clear("phone")
	panel(398,29,484,662,"0b1026","ddaf93",36)
	label(("00:07" if data.phase=="roof" else "00:01")+"     /     A U R E L I A",439,68,400,45,17,rose)
	label(data.profile.name,439,127,400,71,32,cream,true)
	label("Elian Vale   ·   29\nTrust  %d      Affection  %d      Fear  %d"%[data.bonds[Story.ELIAN].trust,data.bonds[Story.ELIAN].affection,data.bonds[Story.ELIAN].fear],439,196,404,80,20)
	button("Contacts",439,280,196,contacts)
	if data.phase=="roof": button("Case notes",645,280,195,case_notes)
	else: button("Evidence",645,280,195,notebook)
	button("Messages"+("    •    1 new" if data.flags.has("photo") and not data.flags.has("sms") else ""),439,351,401,messages,true)
	button("Memory garden",439,433,401,memories.bind(phone))
	if data.phase!="roof" and data.flags.get("Zayne Cross","").begins_with("Promise"):
		button("Call Zayne" if not data.flags.has("call_z") else "Zayne  /  Call log",439,510,401,call_friend)
	button("Close",439,580,401,play)
func messages():
	if data.phase=="roof":
		var sender="Zayne"
		var text="Your key was in my jacket. So was a photo of us at a wedding I never went to."
		if data.flags.has("missed_z"): text=response_for("missed_z")
		elif data.flags.has("call_z"): text="Thanks for calling. I rang the hotel. They said the rooftop phone was ripped out seven years ago."
		say(sender+"   /   00:07",text,[["Back",phone]])
		return
	if not data.flags.has("photo"):
		say("Zayne   /   Yesterday","If my best man speech turns up in your coat, burn it. I rhymed marriage with carriage. Twice.",[["Back",phone]])
	elif data.flags.has("sms"):
		say("Unknown   /   00:01",data.flags.sms+"\nThree knocks. A fourth from inside the mirror.",[["Close",play]])
	else:
		say("Unknown   /   00:01","Whatever is standing behind you, please don't turn around. When he knocks, ask him what he lost.",[["Who are you?",reply.bind(true)],["Read without replying",reply.bind(false)]])
func reply(answer):
	var msg="“I’m the one you left at the altar.”" if answer else "The sender deleted their next message."
	Story.remember(data,"sms",["Asked who sent the warning" if answer else "Left on read",msg,0,0,int(answer)])
	save()
	music.mode="silent"
	for i in 3: get_tree().create_timer(.35*i+.01).timeout.connect(music.tone.bind(-24))
	say("Knock. Knock. Knock.",msg+"\nThe reflection in the window smiles before you do. Someone is at the door.",[["Move toward the door",play]])
func memories(back,index=-1):
	clear()
	sky()
	panel(86,38,1108,642,"101126f5")
	label("Memory Garden   /   Life 99",138,68,997,58,33,rose,true)
	button("Back",141,581,204,back)
	if not data.history:
		label("Your first memory will bloom at the wedding.",145,205,940,95)
		return
	var count=data.history.size()
	if index<0: index=count-1
	var garden=preload("res://garden.gd").new()
	garden.memories=data.history
	garden.selected=index
	garden.animate=not reduced
	garden.mouse_filter=Control.MOUSE_FILTER_IGNORE
	put(garden,131,131,1018,190)
	for i in count:
		var p=garden.point(i)+garden.position
		var hit=button("",p.x-30,p.y-30,60,memories.bind(back,i),false,60)
		hit.tooltip_text=data.history[i].choice
		for k in ["normal","hover","focus","pressed"]: hit.add_theme_stylebox_override(k,StyleBoxEmpty.new())
	var event=data.history[index]
	panel(137,321,1005,226,"201c38ef")
	label("%02d / %02d     •     %s"%[index+1,count,event.place.to_upper()+"     •     "+event.person],169,337,910,40,17,rose)
	label(event.choice,169,378,939,45,24)
	label(event.response,169,425,933,75,20)
	label("Trust  %+d      Affection  %+d      Fear  %+d"%[event.trust,event.affection,event.fear],169,501,928,34,17,rose)
	if count>1:
		button("Previous",705,581,198,memories.bind(back,posmod(index-1,count)))
		button("Next",919,581,223,memories.bind(back,(index+1)%count),true)
func meeting():
	stage.closeup()
	stage.partner.visible=true
	if data.flags.has("met"):
		say("Elian Vale",response_for("met"),[["Continue",breach]])
	else: say("Elian Vale","“Have we met somewhere before?” He looks straight through you. There’s no ring.",options(Story.meeting,"met",breach))
func breach():
	if data.flags.has("cylinder") and not data.flags.has("confession"):
		var line="His thumb traces a circle on your palm. “You heard the ambulance, didn’t you?”" if Case.remembered(data) else "“That address on the recording. It’s where my sister disappeared.” Elian takes a step back."
		say("The missing minute",line,[["Tell him what you heard",confession.bind(true)],["Protect the caller’s secret",confession.bind(false)]])
		return
	var msg="“I lost seven years,” he whispers." if data.flags.has("sms") and data.flags.sms.begins_with("Asked") else "He drops a key. Its shadow stands up."
	if data.flags.has("call_z"): msg="“Zayne told you about the key?” Elian drops it. Its shadow stands up."
	elif data.flags.has("Amara Sol"): msg="One. Two. Three. Your pulse stops. Elian turns, and it starts again."
	elif data.flags.get("dance","").begins_with("Matched"): msg="Elian traces your dance steps. Behind him, a shadow misses the last turn."
	say("Reality fracture",msg+"\nA faceless guest crawls out of the floor. Stay close enough to strike and move away before it touches you.",[["Face the guest",battle]])
func battle():
	stage.overhead()
	data.phase="fight"
	stage.partner.visible=true
	stage.enemy.visible=true
	stage.light.light_color=Color("c273ef")
	music.mode="fight"
	hp=3
	resolve=4 if data.flags.has("call_a") else 3
	cooldown=0.
	danger=0.
	save()
	if gentle: say("A quiet fracture","The guest holds out a shaking hand.",[["Sit with it until dawn",decision]])
	else: play()
func tick_enemy(dt):
	var foe=stage.enemy
	var delta=stage.hero.position-foe.position
	var distance=delta.length()
	cooldown=max(0.,cooldown-dt)
	foe.position+=delta.normalized()*min(distance,dt*(1.45+.19*(3-hp)))
	foe.rotation.y=atan2(delta.x,delta.z)
	danger=danger+dt if distance<1.12 else 0.
	if danger>.95:
		resolve-=1
		danger=0.
		music.tone(-24)
		if resolve<=0:
			say("The hour repeats","You wake with a key in your palm. This time you remember how it moves.",[["Retry",battle],["Let Elian lead you out",decision]])
			return
	meter.text="Resolve %d   /   Guest %d   •   %.1f m    %s"%[resolve,hp,distance,"SOUL BOND" if Story.linked(data) else ""]
	action.disabled=cooldown>0 or distance>3
	action.text="Pulse now" if not action.disabled else ("Recharging" if cooldown>0 else "Out of reach")
func pulse():
	if cooldown>0 or stage.hero.position.distance_to(stage.enemy.position)>3: return
	hp-=2 if Story.linked(data) else 1
	music.tone(24)
	cooldown=.8
	danger=0.
	var dir=stage.enemy.position-stage.hero.position
	stage.enemy.position+=dir.normalized()*1.8
	stage.enemy.position.x=clamp(stage.enemy.position.x,-6.4,6.4)
	stage.enemy.position.z=clamp(stage.enemy.position.z,-3.6,3.6)
	if not reduced:
		var ring=stage.shape(stage.hero,Vector3(0,.18,0),Vector3(.25,.025,.25),"a0ceff",2,true)
		var wave=ring.create_tween()
		wave.tween_property(ring,"scale",Vector3(6,.012,6),.23)
		wave.tween_callback(ring.queue_free)
	if hp<=0: decision()
func decision():
	stage.closeup()
	data.phase="choice"
	stage.enemy.visible=false
	stage.partner.visible=true
	stage.light.light_color=Color("ffceb9")
	music.mode="room"
	save()
	if data.flags.get("Zayne Cross","").begins_with("Promise") and not data.flags.has("call_z"):
		Story.remember(data,"missed_z",["Broke my promise to Zayne","I waited by both phones. Next time, let me help.",-1,0,1])
		save()
	var clue="The veil slips. It’s you." if data.flags.has("veil") else "The shadow leaves a wet veil behind."
	if data.flags.get("confession","")=="Shared the recording": clue="“We find my sister together.” He holds out his hand."
	elif data.flags.has("confession"): clue="“You know more than you’re saying.” His hand falls."
	var vow_line="“You said you’d remember.”" if data.flags.get("vow","").contains("remember") else "“Weren’t we meant to buy oranges on Tuesday?”"
	say("Destiny butterfly",clue+" "+vow_line+"\nElian reaches for the photograph. “Please. I need to know who I was.”",options(Story.endings,"choice",call_self))
func call_self():
	data.phase="call"
	save()
	music.mode="silent"
	music.tone(27)
	say("Incoming call   /   "+data.profile.name,"Your own number. Your own face on the screen. Seven missed calls, all dated tomorrow.",[["Answer",warning]])
func warning():
	music.tone(-12)
	say(data.profile.name+"   /   11:59 PM","“Listen carefully. I'm you, seven years from now. Whatever you do, don't fall in love with that person again.”",[["The line goes dead",ending]])
func ending():
	if data.phase!="end":
		data.phase="end"
		save()
	remove_world()
	clear("end")
	music.mode="silent"
	panel(0,0,1280,720,"03030a","03030a",0)
	var a=label("C H A P T E R    T W O",0,210,1280,60,23,rose,false,true)
	var b=label("The Stranger Who Remembered",0,284,1280,94,49,cream,true,true)
	for l in [a,b]:
		l.modulate.a=0
		l.create_tween().tween_property(l,"modulate:a",1.,1.6)
	label("Aurelia    /    The Vale Hotel    /    00:07",0,425,1280,65,21,rose,false,true)
	button("Return to title",308,548,285,menu)
	button("Enter the rooftop garden",611,548,373,enter_roof,true)

func response_for(key):
	for event in data.history:
		if event.id==key: return event.response
	return ""

func reception():
	var choices=[["Find Elian",dance]]
	for guest in Story.guests:
		if not data.flags.has(guest): choices.append(["Talk to "+guest,visit_guest.bind(guest)])
	say("Chapter One    /    11:59 PM","The Wedding That Never Happened\nAurelia cheers below us. Rain falls through a cloudless sky.",choices)

func visit_guest(guest):
	var conversation=Story.guests[guest]
	var choices=[]
	for entry in conversation.slice(1):
		choices.append([entry[0],guest_choice.bind(guest,entry)])
	say(guest,conversation[0],choices)

func guest_choice(guest,entry):
	Story.remember(data,guest,entry)
	save()
	say(guest,entry[1],[["Back to the reception",reception]])

func call_friend():
	if not data.flags.has("call_z"):
		Story.remember(data,"call_z",["Kept my promise to Zayne","You sound seven years older. Listen. A man called Elian left a key for you. I’ve never met him, but I know his laugh.",1,1,0])
		save()
		music.tone(19)
	say("Zayne Cross   /   Connected",response_for("call_z"),[["Hang up",phone]])

const measures=[[0,1,2],[2,0,1],[0,2,0,1]]
const moves=["Left","Turn","Right"]
var measure=0
var step_index=0
var slips=0
var prompt
var guidance
var step_buttons=[]

func waltz():
	if data.flags.has("dance"):
		vow()
		return
	measure=0
	step_index=0
	slips=0
	clear("wedding")
	state="steps"
	panel(136,443,1008,248)
	guidance=label("",164,450,952,50,21,rose,false,true)
	prompt=label("",164,500,952,64,32,cream,true,true)
	step_buttons=[]
	for i in 3:
		step_buttons.append(button(moves[i],183+i*310,591,292,step_dance.bind(i),false,68))
	button("Let Elian lead",1010,33,229,finish_dance.bind(true))
	show_measure()

func show_measure():
	var sequence=measures[measure]
	var parts=PackedStringArray()
	for i in sequence.size():
		parts.append("·" if i<step_index else moves[sequence[i]])
	prompt.text="    /    ".join(parts)
	guidance.text="Follow Elian’s steps   •   %d of 3"%(measure+1)
	for i in 3:
		step_buttons[i].add_theme_stylebox_override("normal",style("903255" if i==sequence[step_index] else "1c1a34",rose))

func step_dance(index):
	if state!="steps": return
	if index!=measures[measure][step_index]:
		slips+=1
		guidance.text="“That was my foot.” He laughs. “Try "+moves[measures[measure][step_index]].to_lower()+".”"
		music.tone(5)
		return
	music.tone([15,22,19][index])
	stage.dance_step(index)
	step_index+=1
	if step_index==measures[measure].size():
		measure+=1
		step_index=0
	if measure==measures.size(): finish_dance(false)
	else: show_measure()

func finish_dance(lead):
	var entry=["Matched Elian step for step","“You know the steps.” His eyes fill. “I made this dance up in a dream.”",1,2,0]
	if lead: entry=["Let Elian lead","“Close your eyes. I’ve got you.” He hums a tune you thought only your mother knew.",1,1,0]
	elif slips>0: entry=["Invented a step","“Let’s keep that bit where we both trip. Then we’ll always know it’s our dance.”",0,2,0]
	Story.remember(data,"dance",entry)
	save()
	say("Elian Vale",entry[1],[["Stay close",vow]])

func contacts():
	clear("phone")
	sky()
	panel(173,50,934,619)
	label("Contacts",223,81,800,66,36,rose,true)
	for i in Story.CONTACTS.size():
		var person=Story.CONTACTS[i]
		var stats=data.bonds[person]
		button(person,222,161+i*97,295,profile_view.bind(person),i==0,73)
		label("Trust  %d      Affection  %d      Fear  %d"%[stats.trust,stats.affection,stats.fear],550,161+i*97,509,73,20)
	button("Back to phone",222,575,259,phone)

func profile_view(person):
	var summary={
		Story.ELIAN:"A wedding ring left a mark on his hand seven years too early.",
		Story.ZAYNE:"Your oldest friend keeps two phones. Both have your number.",
		Story.NADIA:"Detective Reyes filed eight missing persons reports on the same night.",
		Story.AMARA:"Dr Sol once counted your pulse with a watch that ran backwards."
	}
	var choices=[]
	if data.phase!="roof" and person==Story.AMARA and data.flags.has(person):
		choices.append(["Call Amara" if not data.flags.has("call_a") else "Replay Amara’s message",call_amara])
	if data.phase!="roof" and person==Story.ZAYNE and data.flags.get(person,"").begins_with("Promise"):
		choices.append(["Call Zayne" if not data.flags.has("call_z") else "Open call log",call_friend])
	for i in range(data.history.size()-1,-1,-1):
		if data.history[i].person==person:
			choices.append(["Most recent memory",memories.bind(profile_view.bind(person),i)])
			break
	choices.append(["Contacts",contacts])
	say(person,summary[person],choices)

func call_amara():
	if not data.flags.has("call_a"):
		var memory="My watch just started again. I can hear a music box through your phone. Try the cabinet near the foot of the bed."
		if data.flags.has("cylinder"): memory="There are two heartbeats on that recording. Both are yours. One of them stops when the song ends."
		Story.remember(data,"call_a",["Asked Amara about the missing pulse",memory,1,0,0])
		save()
	say("Amara Sol   /   00:02",response_for("call_a"),[["Hang up",contacts]])

var melody=[]
var melody_label
var feedback
func notebook(back=phone,at_box=false):
	clear()
	panel(0,0,1280,720,"08091ccd","00000000",0)
	panel(106,44,1068,631,"13142cfb","946077",20)
	label("The missing minute",153,80,870,55,37,rose,true)
	label("Music box    /    %d of 3 clues"%Case.found(data),153,143,935,43,20)
	var i=0
	for obj in Case.clues:
		var known=data.flags.has(obj)
		var x=154+329*i
		panel(x,210,310,134,"28203c","916473" if known else "494059")
		label(obj.to_upper(),x+23,223,257,43,16,rose)
		label(Case.clues[obj][2] if known else "Unexamined",x+23,270,280,46,21,cream if known else "988ba7")
		i+=1
	button("Back",154,578,195,back)
	if data.flags.has("cylinder"):
		label("Recovered recording   /   Life 98",154,372,931,53,24,rose,true)
		label(response_for("cylinder"),154,428,930,122,23)
		return
	label(Case.hint(data),154,360,979,62,23,rose)
	if not at_box or Case.found(data)<3:
		label("The music box is on a small cabinet at the foot of the bed. Open it before answering the door to investigate the last minute of your previous life.",154,430,908,115,22)
		return
	melody_label=label("·     /     ·     /     ·",154,434,960,62,29,cream,true,true)
	feedback=label("Play the three notes in the order of the inscription.",154,502,960,42,19,rose,false,true)
	for j in 3:
		button(Case.keys[j],387+247*j,578,228,play_note.bind(j),j==1)

func play_note(index):
	music.tone(Case.notes[index])
	melody.append(index)
	var sequence=PackedStringArray()
	for i in 3:
		sequence.append(Case.keys[melody[i]] if i<melody.size() else "·")
	melody_label.text="    /    ".join(sequence)
	feedback.text="The cylinder turns…"
	if melody.size()<3: return
	if melody!=Case.solution:
		feedback.text="The spring winds back. Try again from the first note."
		melody=[]
		return
	stage.open_box()
	say("Soul echo   /   Life 98","The lid opens. You hear a siren fighting its way through traffic. A brass cylinder turns, and for a moment you can feel Elian’s heartbeat in your wrists.",[[Case.outcomes[0][0],recording.bind(0)],[Case.outcomes[1][0],recording.bind(1)]])

func recording(index):
	var entry=Case.outcomes[index]
	Story.remember(data,"cylinder",entry)
	save()
	say("Heartlink   /   Elian" if index==0 else "Outside the door",entry[1],[["Return to the apartment",play]])

func confession(shared):
	var entry=["Shared the recording","“My sister drove that ambulance. She went out on a call at midnight and never made it home.”",1,1,0] if shared else ["Protected the caller","“I know what it costs to keep a secret. I just wish you’d let me help carry it.”",-1,0,1]
	Story.remember(data,"confession",entry)
	save()
	say("Elian Vale",entry[1],[["Continue",breach]])

func enter_roof():
	data.phase="roof"
	data.x=0.
	data.z=2.65
	data.past=false
	save()
	resume_game()
	var line="Elian sends you a photograph of the hotel roof. You find him beside the railing with half a photograph in his hand." if stage.companion=="Elian" else "Detective Reyes recognises the rooftop in your photograph. She meets you there with eight missing persons files."
	say("Seven minutes after midnight",line+" The lift descends behind you.",[["Explore the garden",play]])

func roof_goal():
	if data.flags.has("receiver"): return "The call is over   /   Revisit the garden"
	if not data.flags.has("nadia") and not data.flags.has("rooftop_elian"): return "Find "+stage.companion+" by the eastern railing"
	if data.flags.has("lens"): return "Return through the mirror pool" if stage.past else "Answer the red payphone"
	return "Look through the western telescope" if stage.past else "Step to the mirror pool in the centre"

func case_notes():
	var notes=roof_goal()
	if data.flags.has("lens"): notes+="\nThe room across the street is number 714. The phone rings on both sides of the glass."
	if data.flags.has("receiver"): notes=response_for("receiver")
	say("Vale Hotel   /   Case notes",notes,[["Back to phone",phone]])

func roof_interact():
	match nearby:
		"Mirror pool":
			if not data.flags.has("nadia") and not data.flags.has("rooftop_elian"):
				say("Still water","Two figures appear in the water. The one at the eastern railing is waving you over.",[["Step away",play]])
				return
			var destination="Return to life 99" if stage.past else "Reach into life 98"
			say("Reality fracture","The water reflects a different sky. For one second you can see the city before the wedding and the ruins it left behind.",[[destination,shift_roof],["Stay here",play]])
		"Telescope":
			if not stage.past:
				say("Vale observatory","A brass plate reads, “For the stars we lost.” Through the lens, the hospital across the street is a dark, empty shell.",[["Step back",play]])
			else:
				Story.remember(data,"lens",["Looked into room 714","You’re asleep in a hospital bed. A woman in an ambulance uniform holds the phone to your ear. Her name badge reads Iona Vale.",0,0,1])
				save()
				say("Room 714",response_for("lens")+" The payphone rings in life 99.",[["Leave the telescope",play]])
		"Payphone":
			if data.flags.has("receiver"):
				say("The last call",response_for("receiver"),[["Explore",play],["Return to title",menu]])
			elif stage.past or not data.flags.has("lens"):
				say("Out of service","The handset is warm. On the dial someone has scratched a tiny telescope.",[["Hang up",play]])
			else:
				var line="“This is Iona. I’ve got one minute before the crash. Tell me who to get out of the car.”"
				if data.flags.has("exchange"): line+=" You remember the third seat."
				var choices=[["Save the passenger",answer_roof.bind(0)],["Save the driver",answer_roof.bind(1)]]
				if data.flags.has("exchange"): choices.append(["Ask who is in the back seat",answer_roof.bind(2)])
				say("Iona Vale   /   Emergency line",line,choices)
		_:
			if stage.past:
				Story.remember(data,"exchange",["Faced the other me","You always count two people in the ambulance. Look again. Who took the photograph from the back seat?",0,0,1])
				save()
				say("The other "+data.profile.name,response_for("exchange"),[["Step away",play]])
			else:
				var detective=stage.companion=="Nadia"
				var key="nadia" if detective else "rooftop_elian"
				var line="Your photo puts me at a wedding seven years from now. I’m the detective who closed the case. See the pool? Look at the telescope in its reflection." if detective else "My sister used to polish that telescope with her sleeve. The last time I saw her, she walked into the pool and came out seven years older."
				Story.remember(data,key,["Met "+stage.companion+" on the roof",line,1,0,0])
				save()
				say(stage.companion,line,[["Investigate",play]])

func shift_roof():
	data.past=not stage.past
	stage.set_time(data.past)
	music.tone(-12 if data.past else 22)
	save()
	play()

func answer_roof(index):
	var answers=[
		["Save the passenger","The ambulance doors slam. Elian is breathing. Across the street, every light in the hospital goes out except yours.",0,1,0],
		["Save the driver","“Thank you,” Iona whispers. Her voice comes from behind you. In the photograph Elian’s place is empty.",0,0,1],
		["Ask about the back seat","“You are,” Iona says. “You’re holding the camera.” The shutter clicks. A photograph slides out of the coin slot, still wet.",0,0,1]]
	Story.remember(data,"receiver",answers[index])
	save()
	say("The stranger who remembered",response_for("receiver")+"\nEnd of the Chapter Two preview.",[["Explore the garden",play],["Return to title",menu]])
