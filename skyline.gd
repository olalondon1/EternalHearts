extends Control
var time=0.0
var motion=true
func _process(dt):
	if motion:
		time+=dt
		queue_redraw()

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func _draw():
	var rng=RandomNumberGenerator.new()
	rng.seed=991
	var moon=Vector2(926,208)
	for y in range(0,510,3):
		rect(0,y,1280,3,Color("0b1026").lerp(Color("685697"),pow(y/510.,1.4)).lerp(Color("ffaf91"),pow(y/510.,5)))
	for i in 260:
		var p=Vector2(rng.randf_range(0,1280),rng.randf_range(0,400))
		draw_circle(p,rng.randf_range(.4,1.7),Color(1,.91,.8,.55+.38*sin(time+i)))
	for i in 60:
		draw_circle(moon,355-i*4,Color(1,.65,.68,.009))
	draw_circle(moon,107,Color("fff1d7"))
	draw_arc(moon,121,0,TAU,128,Color("fce1ab90"),1.3,true)
	draw_arc(moon,128,0,TAU,128,Color("fce1ab60"),1,true)
	for i in 42:
		rect(rng.randi_range(0,1190),rng.randi_range(160,409),rng.randi_range(50,310),rng.randf_range(1,7),"ffdbcc15")
	for layer in 3:
		var x=-50
		var ink=["74628b","423762","211c40"][layer]
		while x<1280:
			var w=rng.randi_range(19,54)
			var top=rng.randi_range(260,411)+layer*33+int(max(0,95-abs(x-910)*.6))
			rect(x,top,w,512-top,ink)
			rect(x+w*.23,top-10,w*.55,12,ink)
			if rng.randf()<.25:
				rect(x+w*.5,top-49,2,45,ink)
				rect(x+w*.5,top-50,2,3,"ffd299")
			for j in range(x+4,x+w-3,7):
				for k in range(top+5,509,10):
					if rng.randf()<.37: rect(j,k,3,4,"fbc494af" if j%3 else "86afff95")
			x+=w+1
	rect(0,510,1280,211,"181733")
	for i in 1300:
		var x=rng.randf_range(0,1280)
		var y=rng.randf_range(511,720)
		rect(x+sin(i+time)*5,y,rng.randf_range(2,45),1.7,"ffbd9082" if abs(x-910)<rng.randf_range(6,135) else "5c62bc44")
	for x in range(0,800,4):
		rect(x,0,4,720,Color(.033,.038,.106,clamp(1.-pow(x/800.,2.6),0,1)))
	var dark=Color("0a0a1c")
	for x in range(580,1290,46): rect(x,568,6,152,dark)
	rect(580,562,700,10,dark)
	rect(580,562,700,2,"efaf90")
	rect(550,653,730,67,dark)
	# Two figures framed by the moon
	for a in [0,1]:
		var p=Vector2(889+a*65,388-a*19)
		draw_circle(p,24,dark)
		draw_line(p,p+Vector2(0,53),dark,26)
		var pts=PackedVector2Array([p+Vector2(-26,28),p+Vector2(26,28),p+Vector2(18,110),Vector2(p.x+83,655),Vector2(p.x-113,655),p+Vector2(-20,100)])
		if a==0:
			draw_colored_polygon(pts,dark)
			draw_circle(p+Vector2(-18,13),18,dark)
			draw_polyline(PackedVector2Array([p+Vector2(-19,-14),p+Vector2(-28,4),p+Vector2(-46,93),Vector2(707,610)]),Color("f9dabcaf"),2,true)
		else:
			rect(p.x-30,p.y+28,60,125,dark)
			for signum in [-1,1]: draw_line(p+Vector2(signum*13,145),Vector2(p.x+signum*18,657),dark,25)
		draw_line(p+Vector2(0,40),Vector2(922,494),dark,17)
		draw_arc(p,24,3.6,5.6,30,Color("ffe0b5"),1.8,true)
	for i in 69:
		var t=time*rng.randf_range(.4,1.2)+i
		var pos=Vector2(fposmod(rng.randf()*1350-26*t,1350),fposmod(75*t,748))
		draw_set_transform(pos,t,Vector2(1,.55+.35*sin(t)))
		draw_circle(Vector2.ZERO,rng.randf_range(1,7),Color("ee7587be"))
	draw_set_transform(Vector2.ZERO)
