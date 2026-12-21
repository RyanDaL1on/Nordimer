extends Node2D

var room := 0
var style := 0
var shop := 0
var opened := false
var glow := false
var angle := 0.0

func _process(dt):
	if opened and angle<1:
		angle = minf(1,angle+dt*5)
		queue_redraw()

var inside := false
var rng := RandomNumberGenerator.new()

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func wood(x,y,w,h):
	rect(x,y,w,h,"30212a")
	for j in range(y,y+h-1,7):
		rect(x+1,j,w-2,6,["88553e","714331","784638","905d44"][rng.randi_range(0,3)])
		rect(x+1,j,w-2,1,"b07851")
		for k in w/12:
			rect(rng.randi_range(x+2,x+w-11),j+rng.randi_range(1,5),rng.randi_range(2,8),1,"52313991")

func beam(x,y,h):
	rect(x-4,y,8,h,"291e29")
	rect(x-3,y,5,h,"50302b")
	rect(x-3,y,1,h,"966441")
	for j in [y+4,y+h-6]:
		rect(x-2,j,2,2,"b38456")

func window(x,y):
	for row in 14:
		var width = 2+row
		rect(x-width,y-26+row,width*2,1,"291c2b")
		if row>2:
			rect(x-width+2,y-26+row,width*2-4,1,"85523b")
		if row>5:
			rect(x-width+5,y-26+row,width*2-10,1,"ffb34f")
		rect(x-1,y-26+row,2,1,"432837")
	for r in [24,17]:
		draw_circle(Vector2(x,y),r,Color("fba74616"))
	rect(x-13,y-13,26,27,"362332")
	rect(x-11,y-11,22,23,"b67c51")
	rect(x-10,y-10,20,21,"3d2930")
	for i in [-9,1]:
		for j in [-9,1]:
			rect(x+i,y+j,8,9,"ffb151")
			rect(x+i+1,y+j+3,6,6,"ffdb82")
			rect(x+i+2,y+j+6,4,3,"fff2ad")
	for side in [-1,1]:
		for j in range(-8,10,6):
			draw_line(Vector2(x+side*9,y+j),Vector2(x+side,y+j+6),Color("743a2c"),0.65)
			draw_line(Vector2(x+side,y+j),Vector2(x+side*9,y+j+6),Color("743a2c"),0.65)
	rect(x-15,y+12,30,4,"372331")
	rect(x-15,y+11,30,2,"ba7d4d")

func doorway(base: Transform2D):
	draw_set_transform_matrix(base)
	rect(-16,-36,32,38,"231a24")
	rect(-14,-34,28,35,"916143")
	rect(-12,-32,24,33,"100f1b")
	if glow:
		for i in 2:
			draw_rect(Rect2(-14-i,-34-i,28+2*i,35+2*i),Color(1,1,1,0.38/(i+1)),false,1)
	if angle<1:
		draw_set_transform_matrix(base*Transform2D(0,Vector2(1-0.8*angle,1),0,Vector2(-11*angle,0)))
		for x in range(-11,11,4):
			rect(x,-31,3,30,"875038" if x%3 else "754034")
		for y in [-27,-8]:
			rect(-11,y,20,3,"412732")
			rect(-9,y,2,2,"be9860")
		rect(6,-17,3,3,"f3bf62")
		draw_set_transform_matrix(base)
	else:
		rect(-11,-31,5,31,"62392c")
		rect(-7,-30,1,29,"b87940")
		rect(-8,-17,2,2,"ffcf71")
	rect(-17,0,34,3,"ba8761")
	rect(-19,3,38,3,"664338")

func _draw():
	rng.seed = 493+style
	if inside:
		rect(-4500,-3200,9000,6400,"0c0e19")
		wood(-122,-61,244,144)
		for y in range(-61,81,7):
			for x in range(-112+rng.randi_range(0,41),117,49):
				rect(x,y,1,6,"39232a")
				rect(x+2,y+2,1,1,"33232a")
		for x in [-121,121]:
			beam(x,-66,156)
			beam(x+signi(x)*7,-66,156)
		for y in [-66,82]:
			rect(-131,y,262,7,"35222a")
			rect(-130,y,260,2,"a46c44")
		if room!=0:
			rect(-15,81,30,10,"15111c")
			rect(-14,81,28,3,"c58c54")
			return
		# Carved walnut frame, linen pillow and a folded red quilt.
		rect(-103,-48,34,55,"291b24")
		rect(-101,-46,30,49,"814732")
		rect(-99,-42,26,42,"d3b79b")
		rect(-97,-41,22,10,"af907d")
		rect(-97,-42,21,9,"fff0ce")
		rect(-94,-41,14,2,"ffffff")
		rect(-100,-29,28,30,"632334")
		rect(-99,-29,24,26,"a53c43")
		for x in [-97,-78]:
			rect(x,-26,1,23,"e59658")
		for y in [-21,-13,-5]:
			rect(-89,y,5,1,"e59658")
			rect(-87,y-2,1,5,"e59658")
		for y in range(-24,0,4):
			rect(-86,y,11,1,"8b303d")
			rect(-97,y,4,1,"c44b46")
		rect(-100,-30,28,4,"f0d8b2")
		for y in [-49,-2]:
			rect(-102,y,32,6,"4d2929")
			rect(-102,y,32,2,"ad643c")
			for x in [-103,-74]:
				rect(x,y-3,5,10,"502b2a")
				rect(x,y-3,5,3,"db9251")
		rect(-15,81,30,10,"15111c")
		rect(-14,81,28,3,"c58c54")
		return
	exterior()

func exterior():
	# An east-facing long wall and a south gable meet at the corner.
	var east := Transform2D(Vector2(1,-0.86),Vector2.DOWN,Vector2.ZERO)
	draw_set_transform_matrix(east)
	wood(-38,-46,76,47)
	for x in [-36,36]:
		beam(x,-46,48)
	doorway(east)
	for x in [-26,26]:
		rect(x-6,-31,12,19,"341f26")
		rect(x-4,-29,8,15,"ffbc56")
		rect(x-4,-23,8,2,"68362c")
		rect(x-1,-29,2,15,"68362c")
	draw_set_transform(Vector2.ZERO)
	wood(-122,-12,84,46)
	for x in [-120,-80,-39]:
		beam(x,-13,48)
	for x in [-100,-59]:
		window(x,10)
	rect(-124,30,89,5,"3b2931")
	for j in 39:
		var w := j+5
		rect(-80-w,-51+j,2*w,2,"794634" if j%6 else "452931")
	for side in [-1,1]:
		for j in 40:
			var x = -80+side*(j+3)
			rect(x,-53+j,side*3,6,"241c29")
			rect(x,-52+j,side*2,2,"be855c")
			if j%7==0:
				rect(x,-46+j,2,3,"563238")
	rect(-125,-13,90,5,"442836")
	draw_circle(Vector2(-80,-28),7,Color("38242c"))
	draw_circle(Vector2(-80,-28),5,Color("ffcd72"))
	rect(-81,-33,2,10,"633328")
	rect(-85,-29,10,2,"633328")
	# Alternating rows of shingles on the two roof planes.
	var colors = [["54577b","383b5b","78789a"],["965144","67313a","c17b57"],["397070","264758","5c9691"],["765776","503855","aa7883"]][style]
	for side in [-1,1]:
		var slope := Transform2D(Vector2(1,-0.86),Vector2(side*1.08,1),Vector2(-83,-55))
		draw_set_transform_matrix(slope)
		rect(0,0,84,44,"251c2c")
		for j in 7:
			for k in 10:
				var x := k*8+1+(j%2)*3
				var c := Color(colors[0 if side==1 else 1]).lightened(rng.randf_range(-0.09,0.1))
				rect(x,j*6,7,5,c)
				rect(x+1,j*6+1,3,0.5,c.lightened(0.12))
				rect(x+5,j*6+2,1,2,c.darkened(0.25))
				if (j*9+k+style)%11==0:
					rect(x,j*6+4,4,1,"535942")
					rect(x+1,j*6+3,2,1,"758152")
				rect(x,j*6+4,7,1,colors[2] if side==1 else colors[0])
		rect(0,41,84,3,"2d2335")
		rect(0,0,3,44,"c18a58")
	draw_set_transform_matrix(Transform2D(Vector2(1,-0.86),Vector2.DOWN,Vector2(-83,-56)))
	rect(0,-2,86,6,"352737")
	rect(0,-2,86,2,"bf9070")
	draw_set_transform(Vector2.ZERO)
	rect(-59,-116,17,47,"312432")
	for j in 9:
		rect(-57,-114+j*5,13,4,"935b4e")
		rect(-53+j%2*4,-114+j*5,1,4,"472733")
	rect(-61,-74,21,6,"312432")
	rect(-60,-74,19,2,"ad7564")
	rect(-61,-118,21,5,"422d38")
	rect(-61,-118,21,2,"bd9284")
	for x in [-118,-42]:
		for j in 21:
			var u = x+roundi(sin(j*0.6)*2)
			rect(u,-9+j,1,2,"27332c")
			if j%2==0:
				rect(u+1-j%4,-9+j,3,2,"465737")
				rect(u+1-j%4,-9+j,2,1,"75804b")
	for x in [-123,-39]:
		rect(x,25,6,9,"383647")
		rect(x+1,26,4,3,"7b7167")
	if shop==5:
		# Moon sigil and long curtains of bog moss.
		draw_circle(Vector2(-80,-28),11,Color("14202a"))
		draw_circle(Vector2(-80,-28),8,Color("94fadb"))
		draw_circle(Vector2(-77,-31),7,Color("14202a"))
		for i in 28:
			var x = i*3
			rect(-40+x,-14-int(x*0.86),3,5+int(7*(1+sin(i*1.7))),"465935")
			rect(-40+x,-14-int(x*0.86),1,5+i%7,"8a9855")
	elif shop in [1,2]:
		for i in 12:
			var c := "ffe1ac" if i%2 else ("b44740" if shop==1 else "337b6e")
			rect(-128+i*8,-10,8,14,c)
			rect(-128+i*8,4,8,4,Color(c).darkened(0.25))
		rect(-94,9,28,22,"2e1d29")
		rect(-92,11,24,18,"825038")
		if shop==1:
			draw_line(Vector2(-85,24),Vector2(-74,14),Color("fff3c8"),3)
			draw_line(Vector2(-86,18),Vector2(-79,25),Color("efae52"),2)
		else:
			rect(-82,13,5,6,"ffdfae")
			draw_circle(Vector2(-80,22),5,Color("96f5be"))


	elif shop>=3:
		rect(-98,-7,36,29,"30202c")
		rect(-96,-5,32,25,"76412d" if shop==3 else "453962")
		if shop==3:
			rect(-91,4,22,5,"ffd782")
			for x in [-89,-74]:
				rect(x,9,3,6,"ecae61")
		else:
			for x in [-90,-82,-74]:
				rect(x,2 if x!=-82 else -1,4,11,"ffdb76")
			rect(-90,9,20,5,"ffdb76")
