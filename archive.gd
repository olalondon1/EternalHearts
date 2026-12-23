extends RefCounted
var folder="user://life"
func write(slot,state):
	var path=folder+str(slot)
	var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(state))
	f.close()
	if not read_file(path+".tmp"): return false
	if read_file(path):
		if DirAccess.rename_absolute(path,path+".bak")!=OK: return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK
func read_file(path):
	if not FileAccess.file_exists(path): return {}
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path))!=OK: return {}
	var data=parser.data
	if not (data is Dictionary) or (data.get("version")!=1 and data.get("version")!=2): return {}
	if not data.has_all(["profile","phase","history","x","z","flags"]): return {}
	if data.phase not in ["wedding","room","door","fight","choice","call","end","roof"]: return {}
	if not (data.profile is Dictionary and data.history is Array and data.flags is Dictionary): return {}
	if data.phase=="roof" and not data.get("past") is bool: return {}
	if not (data.profile.get("name") is String and data.profile.get("skirt") is bool): return {}
	for field in ["skin","hair","dress"]:
		if not data.profile.get(field) is String or not data.profile[field].is_valid_html_color(): return {}
	if not numeric(data.x) or not numeric(data.z) or abs(data.x)>7 or abs(data.z)>4.2: return {}
	for val in data.flags.values():
		if not val is String: return {}
	var seen={}
	for event in data.history:
		if not event is Dictionary: return {}
		for key in ["id","choice","response","place"]:
			if not event.get(key) is String: return {}
		if seen.has(event.id) or data.flags.get(event.id)!=event.choice: return {}
		seen[event.id]=true
		for field in ["trust","affection","fear"]:
			if not numeric(event.get(field)): return {}
	if seen.size()!=data.flags.size(): return {}
	preload("res://story.gd").rebuild(data)
	return data

func numeric(value):
	return (value is float or value is int) and is_finite(value)

func read(slot):
	for suffix in ["",".tmp",".bak"]:
		var d=read_file(folder+str(slot)+suffix)
		if d: return d
	return {}
