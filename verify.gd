extends SceneTree
var game
var failed=false
func _initialize():
	run.call_deferred()
func check(ok,msg):
	if not ok:
		failed=true
		printerr("FAILED ",msg)
func tap(prefix):
	for b in game.screen.get_children():
		if b is Button and b.text.begins_with(prefix) and not b.disabled:
			b.pressed.emit()
			return
	check(false,"button "+prefix)
func snap(tag):
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://.tools/"+tag+".png")
func walk(direction,count):
	for i in count: game.stage.walk(direction,.05)
	game._process(.016)
func reach(key):
	check(game.nearby==key,"expected "+key+" got "+game.nearby)
	game.interact()
func run():
	game=load("res://main.tscn").instantiate()
	game.archive.folder="user://qa_"+str(Time.get_ticks_usec())+"_"
	root.add_child(game)
	if DisplayServer.get_name()=="headless": game.music.volume=0
	await snap("menu")
	tap("SETTINGS")
	tap("Back")
	tap("EXTRAS")
	tap("Back")
	tap("NEW")
	tap("01")
	tap("Silhouette")
	await snap("create")
	tap("Begin")
	await snap("dance")
	tap("Talk to Zayne")
	tap("Promise")
	tap("Back")
	tap("Talk to Amara")
	tap("Ask")
	tap("Back")
	tap("Find")
	tap("Ask")
	tap("Run")
	await snap("waltz")
	tap("Right")
	for move in ["Left","Turn","Right","Right","Left","Turn","Left","Right","Left","Turn"]: tap(move)
	check(game.data.flags.dance=="Invented a step","dance recovery")
	tap("Stay")
	tap("I’ll")
	tap("Continue")
	tap("Hold")
	await create_timer(2.1).timeout
	tap("Get up")
	game._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	tap("Pause")
	tap("Return")
	tap("CONTINUE")
	tap("01")
	check(game.state=="play","resume room")
	check(game.data.bonds["Elian Vale"].trust==2,"guest trust isolation")
	var v1=game.data.duplicate(true)
	v1.erase("bonds")
	v1.version=1
	v1.trust=3
	v1.affection=4
	v1.fear=1
	for e in v1.history: e.erase("person")
	var legacy=game.archive.folder+"3"
	var old_file=FileAccess.open(legacy,FileAccess.WRITE)
	old_file.store_string(JSON.stringify(v1))
	old_file.close()
	var upgraded=game.archive.read(3)
	check(upgraded.version==2 and upgraded.bonds==game.data.bonds,"v1 ledger migration")
	check(game.archive.write(3,upgraded),"migration write")
	upgraded.history[0].trust="oops"
	check(not game.archive.write(3,upgraded) and game.archive.read(3).version==2,"reject invalid nested values")
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(legacy+suffix): DirAccess.remove_absolute(legacy+suffix)
	tap("Music box")
	tap("Back")
	for obj in ["Sofa","Bed","Radio","Wardrobe"]:
		game.nearby=obj
		game.interact()
		if obj=="Radio": tap("Leave")
		elif obj!="Wardrobe": tap("Return")
	check(game.data.flags.has("Bed") and game.data.flags.has("Sofa"),"furniture")
	check(game.data.profile.dress=="254462","wardrobe")
	var old=game.stage.hero.position
	for i in 15: game.stage.walk(Vector2.LEFT,.05)
	for i in 5: game.stage.walk(Vector2.DOWN,.05)
	game._process(.016)
	check(game.nearby=="Music box","walk to cabinet")
	game.interact()
	await snap("notes")
	for note in ["High","Low","Middle"]: tap(note)
	check(game.melody.is_empty() and not game.data.flags.has("cylinder"),"wrong melody")
	for note in ["Middle","High","Low"]: tap(note)
	tap("Enter Elian")
	tap("Return")
	check(game.data.flags.has("cylinder") and game.Story.linked(game.data),"Heartlink")
	game.resume_game()
	check(game.stage.music_lid.rotation.x < -1.7,"lid restored")
	game.stage.hero.position=old
	for i in 10: game.stage.walk(Vector2.UP,.05)
	check(game.stage.hero.position.z>.28,"collision")
	game.stage.hero.position=old
	await snap("room")
	game._process(.016)
	check(game.nearby=="Photograph","near photo")
	var touch=InputEventScreenTouch.new()
	touch.position=Vector2(205,581)
	touch.pressed=true
	game._input(touch)
	game._process(.05)
	check(game.stage.hero.position.x>.1,"touch movement")
	touch.pressed=false
	game._input(touch)
	check(game.axis==Vector2.ZERO,"release")
	game.interact()
	tap("Turn")
	tap("Check")
	tap("Messages")
	tap("Who")
	tap("Move")
	tap("Phone")
	tap("Evidence")
	tap("Back")
	tap("Contacts")
	await snap("contacts")
	tap("Amara Sol")
	tap("Call Amara")
	tap("Hang")
	tap("Back")
	var elian_trust=game.data.bonds["Elian Vale"].trust
	tap("Call Zayne")
	tap("Hang")
	check(game.data.flags.has("call_z"),"promise")
	check(game.data.bonds["Zayne Cross"].trust==1 and game.data.bonds["Elian Vale"].trust==elian_trust,"independent trust")
	tap("Memory")
	tap("Previous")
	tap("Next")
	await snap("garden")
	tap("Back")
	tap("Close")
	for i in 23: game.stage.walk(Vector2.RIGHT,.05)
	for i in 19: game.stage.walk(Vector2.UP,.05)
	game._process(.016)
	check(game.nearby=="Door","walk to door")
	game.interact()
	await snap("door")
	var branches={}
	for entry in game.Story.meeting:
		var d=game.data.duplicate(true)
		game.Story.remember(d,"met",entry)
		branches[d.flags.met]=d.history.back().response
		game.Story.remember(d,"met",entry)
		check(d.bonds["Elian Vale"].trust==game.data.bonds["Elian Vale"].trust+entry[2],"no duplicate")
	check(branches.size()==5,"meeting branches")
	tap("Show")
	tap("Continue")
	tap("Tell him")
	tap("Continue")
	tap("Face")
	check(game.resolve==4,"Amara aid")
	for i in 250:
		if game.state!="play": break
		game.tick_enemy(.05)
		game.pulse()
	check(game.data.phase=="choice","combat")
	tap("Give")
	tap("Continue")
	tap("Answer")
	tap("The line")
	check(game.data.phase=="end","chapter ending")
	tap("Return")
	tap("CONTINUE")
	tap("01")
	check(game.state=="end","resume")
	tap("Enter the rooftop")
	tap("Explore")
	check(game.stage.companion=="Elian","photo branch Elian")
	await snap("roof")
	walk(Vector2.RIGHT,15)
	walk(Vector2.UP,20)
	reach("Elian")
	tap("Investigate")
	walk(Vector2.LEFT,5)
	walk(Vector2.DOWN,7)
	reach("Mirror pool")
	tap("Reach")
	await snap("past")
	game.menu()
	tap("CONTINUE")
	tap("01")
	check(game.stage.past,"restore alternate reality")
	walk(Vector2.RIGHT,5)
	walk(Vector2.UP,7)
	reach("Elian")
	tap("Step away")
	walk(Vector2.UP,5)
	walk(Vector2.LEFT,36)
	reach("Telescope")
	tap("Leave")
	walk(Vector2.RIGHT,11)
	walk(Vector2.DOWN,11)
	reach("Mirror pool")
	tap("Return")
	walk(Vector2.DOWN,11)
	walk(Vector2.RIGHT,28)
	reach("Payphone")
	tap("Ask who")
	tap("Explore")
	check(game.archive.read(1).flags.receiver.begins_with("Ask"),"hidden payphone choice")
	tap("Phone")
	tap("Case")
	tap("Back")
	tap("Close")
	game.save()
	game.slot=2
	game.data=game.Story.fresh(game.data.profile)
	game.data.phase="room"
	game.resume_game()
	game.Story.remember(game.data,"Zayne Cross",game.Story.guests["Zayne Cross"][1])
	for obj in ["Sofa","Bed","Radio"]:
		game.nearby=obj
		game.interact()
		tap("Leave" if obj=="Radio" else "Return")
	game.nearby="Music box"
	game.interact()
	for note in ["Middle","High","Low"]: tap(note)
	tap("Listen")
	tap("Return")
	game.breach()
	tap("Protect")
	tap("Continue")
	check(not game.Case.remembered(game.data) and game.data.bonds["Elian Vale"].trust==-1,"protected caller")
	game.gentle=true
	game.battle()
	tap("Sit")
	tap("Keep")
	tap("Continue")
	check(game.data.bonds["Elian Vale"].trust==-3 and game.data.bonds["Zayne Cross"].trust==-1,"alternative ending")
	check(game.archive.read(2).phase=="call","second slot")
	check(game.archive.read(1).phase=="roof","slot isolation")
	tap("Answer")
	tap("The line")
	tap("Enter the rooftop")
	tap("Explore")
	check(game.stage.companion=="Nadia","photo branch Nadia")
	walk(Vector2.RIGHT,15)
	walk(Vector2.UP,20)
	reach("Nadia")
	tap("Investigate")
	check(game.data.bonds["Nadia Reyes"].trust==1,"Nadia meeting")
	game.nearby="Mirror pool"
	game.interact()
	tap("Reach")
	game.nearby="Telescope"
	game.interact()
	tap("Leave")
	game.nearby="Mirror pool"
	game.interact()
	tap("Return")
	var fork=game.data.duplicate(true)
	for result in ["Save the passenger","Save the driver"]:
		game.data=fork.duplicate(true)
		game.nearby="Payphone"
		game.interact()
		for control in game.screen.get_children():
			if control is Button: check(not control.text.begins_with("Ask who"),"third option requires exchange")
		tap(result)
		check(game.archive.read(2).flags.receiver==result,"payphone selection")
		tap("Explore")
	game.menu()
	for lead in [true,false]:
		game.create_profile()
		game.begin()
		tap("Find")
		tap("Take")
		if lead: tap("Let Elian")
		else:
			for move in ["Left","Turn","Right","Right","Left","Turn","Left","Right","Left","Turn"]: tap(move)
		check(game.data.flags.dance.begins_with("Let" if lead else "Matched"),"dance variant")
		game.menu()
	for suffix in ["",".bak",".tmp"]:
		var temp=game.archive.folder+"2"+suffix
		if FileAccess.file_exists(temp): DirAccess.remove_absolute(temp)
	var path=game.archive.folder+"1"
	var f=FileAccess.open(path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	check(game.archive.read(1).phase=="roof","backup recovery")
	for suffix in ["",".bak",".tmp"]:
		if FileAccess.file_exists(path+suffix): DirAccess.remove_absolute(path+suffix)
	await create_timer(.25).timeout
	game.music.stop_all()
	await create_timer(.5).timeout
	print("FAILED" if failed else "PLAYTHROUGH PASS")
	quit(int(failed))
