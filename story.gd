extends RefCounted
const meeting=[
["You were going to marry me.","I’ve never seen you before. So why did I just check my ring finger?",1,2,1],
["I think I’ve seen you in a dream.","A ballroom with no ceiling? I wake up just before the music stops.",2,1,0],
["Sorry. Wrong apartment.","Then why is your name stitched inside my coat? Here. See for yourself.",-1,0,2],
["Show the photograph in silence.","That’s my father in the front row. He died before I was born.",3,0,1],
["Why are you here?","A woman paid me to deliver a key. She had your face. A little older.",1,0,0]]
const vows=[
["I’ll remember you, even if it hurts.","Then remember this. I stepped on your foot first.",2,2,0],
["I want us to have an ordinary life.","Tuesday groceries. A leaky roof. I could live a hundred lives like that.",1,3,0]]
const endings=[
["Give Elian the photograph","He tears it in half. Both halves grow a new picture. In his, you wear the veil.",3,1,0],
["Keep the evidence and lock the door","Through the wood, he says your wedding vow word for word. Then the hallway goes quiet.",-2,0,2]]
const ELIAN="Elian Vale"
const ZAYNE="Zayne Cross"
const AMARA="Amara Sol"
const NADIA="Nadia Reyes"
const CONTACTS=[ELIAN,ZAYNE,AMARA,NADIA]
const ATTRIBUTES=["trust","affection","fear"]

static func fresh(profile):
	var d={"version":2,"phase":"wedding","profile":profile,"x":0.,"z":1.,"history":[],"flags":{}}
	rebuild(d)
	return d

static func participant(key):
	match key:
		"Zayne Cross","call_z","missed_z": return ZAYNE
		"Amara Sol","call_a": return AMARA
		"nadia","case_file": return NADIA
		"reflection","lens","exchange","receiver": return "Unknown"
		"veil","sms","Radio": return "Unknown"
		_: return ELIAN

static func apply_event(data,event):
	event.person=participant(event.id)
	var bond=data.bonds[event.person]
	for field in ATTRIBUTES: bond[field]+=int(event[field])

static func rebuild(data):
	data.bonds={}
	for person in CONTACTS+["Unknown"]:
		data.bonds[person]={"trust":0,"affection":0,"fear":0}
	for event in data.history: apply_event(data,event)
	for field in ATTRIBUTES: data.erase(field)
	data.version=2

static func remember(data,key,entry):
	if data.flags.has(key): return
	data.flags[key]=entry[0]
	var event={"id":key,"place":data.phase,"life":99,"date":Time.get_datetime_string_from_system(),"choice":entry[0],"response":entry[1],"trust":entry[2],"affection":entry[3],"fear":entry[4]}
	apply_event(data,event)
	data.history.append(event)

static func linked(data):
	return data.bonds[ELIAN].trust>=4

const guests={
	"Zayne Cross":[
		"“I promised I wouldn’t cry. The caterer has very strong onions.” Zayne folds his toast. “You’ll still call me when you’re in trouble, right?”",
		["Promise to call if anything goes wrong.","Good. I’ve been carrying two phones for seven years. Both of them have your number.",0,1,0],
		["Let him finish the toast.","To my two best friends. If anyone objects, please use the complaint box. It’s the ice bucket.",0,1,0]],
	"Amara Sol":[
		"“Hold out your hand. Your pulse stopped when the bells rang. Mine did too.” She turns her watch over. The second hand is tracing the same three seconds.",
		["Ask her to keep counting.","One. Two. Three. Your pulse comes back whenever Elian looks your way. Please don’t tell him until I know why.",1,0,0],
		["Tell her about the rain.","I caught a drop in my glass. Look. There’s a whole street in it, and someone’s running toward us.",0,0,1]]
}
