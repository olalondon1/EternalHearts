extends RefCounted

const clues={
	"Bed":["Needle","A tailor’s receipt for ninety-nine suits. A needle pins it to the pillow.","Needle   /   High note"],
	"Sofa":["Moon","A silver moon has come loose from the lining. It’s still warm.","Moon   /   Low note"],
	"Radio":["Rain","“Eight guests vanished from the Vale hotel.” Your name comes first. A shower of rain cuts off the broadcast.","Rain   /   Middle note"]
}
const keys=["Low","Middle","High"]
const notes=[12,17,22]
const solution=[1,2,0]
const outcomes=[
	["Enter Elian’s memory","I kept the music box under my coat. You were still breathing. I thought if I kept turning the key, the ambulance would come.",2,1,1],
	["Listen from the hallway","The recording ends with a woman giving an address. Your apartment. Then a second voice says, “He must never know who called.”",0,0,1]
]

static func found(data):
	var n=0
	for obj in clues:
		if data.flags.has(obj): n+=1
	return n

static func hint(data):
	for obj in clues:
		if not data.flags.has(obj): return "Search the "+obj.to_lower()+" for the next note."
	return "Rain falls first. The needle strikes next. The moon rises last."

static func remembered(data):
	return data.flags.get("cylinder","")==outcomes[0][0]
