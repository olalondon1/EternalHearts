extends Control

# Stable petal colours and shapes for each saved choice.
var memories=[]
var selected=0
var elapsed=0.
var animate=true
func _process(delta):
	if animate:
		elapsed+=delta
		queue_redraw()
func point(i):
	var n=memories.size()
	return Vector2((i+.5)*size.x/max(1,n),109+27*sin(i*2.2))
func _draw():
	for i in memories.size():
		var p=point(i)
		var e=memories[i]
		var seed_value=abs((e.id+e.choice).hash())
		var hue="e28ba6" if e.affection>0 else ("a99cfb" if e.fear>0 else "ffbe86")
		var start=Vector2(p.x+8*sin(i),183.)
		var c=Color(hue)
		var centre=p+Vector2(3*sin(elapsed+i),0)
		draw_line(start,centre,Color("739687"),2,true)
		for side in [-1,1]:
			var leaf=start.lerp(centre,.25+.1*side)
			draw_set_transform(leaf+Vector2(side*8,-6),-side*.64,Vector2(1,.36))
			draw_circle(Vector2.ZERO,12,Color("579289"))
		draw_set_transform(Vector2.ZERO)
		if i==selected:
			for r in range(26,48,3): draw_circle(centre,r,Color(c,.044))
			draw_arc(centre,34,0,TAU,60,Color("f8d4a3"),1.4,true)
		var count=5+seed_value%5
		for j in count:
			var angle=j*TAU/count+elapsed*.05+seed_value%10
			draw_set_transform(centre+Vector2.from_angle(angle)*11,angle,Vector2(1,.48+seed_value%4*.08))
			draw_circle(Vector2.ZERO,11,c.lerp(Color("fff8df"),j*.035))
		draw_set_transform(Vector2.ZERO)
		draw_circle(centre,5,Color("ffdf9b"))
	for i in 44:
		draw_circle(Vector2(fmod(i*119.81,size.x),100+67*sin(i+elapsed*.36)),1.5,Color(1,.87,.61,.5))
