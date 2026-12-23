extends Node
var voices=[]
var cursor=0
var mode="menu"
var beat=0
var timer=0.
var bank={}
var volume=.55
func _ready():
	for i in 12:
		var voice=AudioStreamPlayer.new()
		add_child(voice)
		voices.append(voice)
	for n in [0,5,7,8,10,12,14,15,17,19,22,24,26,27,-12,-5,-24]:
		var stream=AudioStreamWAV.new()
		stream.format=AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate=16000
		var samples=PackedByteArray()
		samples.resize(64000)
		for i in 32000:
			var t=i/16000.
			var p=t*TAU*146.832*pow(2,n/12.)
			samples.encode_s16(i*2,int(11000*min(1.,t*88)*exp(-3.45*t)*(sin(p)+.34*sin(2.003*p)+.12*sin(3*p))))
		stream.data=samples
		bank[n]=stream
func tone(n):
	if volume==0: return
	var a=voices[cursor]
	cursor=(cursor+1)%voices.size()
	a.stop()
	a.stream=bank[n]
	a.volume_db=linear_to_db(volume)
	a.play()
func _process(dt):
	timer-=dt
	if timer>0 or mode=="silent": return
	timer=.29 if mode=="fight" else .56
	var tune=[12,19,26,24,8,15,22,19,5,12,17,19,7,14,22,17]
	if mode=="fight": tune=[-24,-12,-5,-24]
	if mode=="room": tune=[0,19,15,7,12,10,5,17]
	if mode=="roof": tune=[7,19,14,22,5,12,17,26,10,22,15,24]
	tone(tune[beat%tune.size()])
	beat+=1

func stop_all():
	mode="silent"
	for a in voices:
		a.stop()
		a.stream=null
