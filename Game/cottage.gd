extends Node2D

var room := 0
var plot := 0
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
	if plot>=3:
		village_home()
	elif shop==5:
		stilt_hut()
	else:
		exterior()
		frontage()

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
	var pitch = [1.0,0.72,1.35,0.82,1.54][shop]
	if shop==0 and position.y< -500:
		pitch = 1.18 if style==1 else 0.8
	draw_set_transform(Vector2(0,12*(pitch-1)),0,Vector2(1,pitch))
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
		var slope := Transform2D(Vector2(1,-0.86),Vector2(side*1.08,pitch),Vector2(-83,-12-43*pitch))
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
	draw_set_transform_matrix(Transform2D(Vector2(1,-0.86),Vector2.DOWN,Vector2(-83,-13-43*pitch)))
	rect(0,-2,86,6,"352737")
	rect(0,-2,86,2,"bf9070")
	draw_set_transform(Vector2.ZERO)
	draw_set_transform(Vector2(0,-33*(pitch-1)))
	rect(-59,-116,17,47,"312432")
	for j in 9:
		rect(-57,-114+j*5,13,4,"935b4e")
		rect(-53+j%2*4,-114+j*5,1,4,"472733")
	rect(-61,-74,21,6,"312432")
	rect(-60,-74,19,2,"ad7564")
	rect(-61,-118,21,5,"422d38")
	rect(-61,-118,21,2,"bd9284")
	draw_set_transform(Vector2.ZERO)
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
	if shop in [1,2]:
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

func stilt_hut():
	for x in [-118,-83,-41,12]:
		beam(x,-18,57 if x<0 else 22)
		rect(x-4,37 if x<0 else 4,10,2,"19252c")
	wood(-120,-31,85,51)
	for y in range(-29,20,7):
		rect(-121,y,88,2,"36262a")
		rect(-121,y-1,86,1,"be7945")
	for x in [-119,-82,-37]:
		beam(x,-32,54)
	for x in [-101,-59]:
		window(x,-4)
	var east = Transform2D(Vector2(1,-0.86),Vector2.DOWN,Vector2.ZERO)
	draw_set_transform_matrix(east)
	wood(-36,-56,72,56)
	doorway(east)
	draw_set_transform(Vector2.ZERO)
	for j in 8:
		var x = j*4-5
		rect(x,-2+j*2,5,23,"301f26")
		rect(x,-2+j*2,3,22,"bc8047")
		rect(x,-2+j*2,1,22,"f0c281")
	for y in [0,24]:
		draw_line(Vector2(-6,y-13),Vector2(27,y+3),Color("46262a"),4)
		for x in [-5,24]:
			rect(x,y-16+x*0.5,4,19,"643927")
			rect(x,y-16+x*0.5,4,2,"eda856")
	for y in range(0,50):
		var w = y+4
		rect(-79-w,-79+y,w*2,2,"57352b" if y%6 else "332229")
	for side in [-1,1]:
		draw_set_transform_matrix(Transform2D(Vector2(1,-0.86),Vector2(side*1.1,1),Vector2(-79,-79)))
		for i in 85:
			var h = rng.randi_range(49,58)
			rect(i,0,2,h,"302526")
			rect(i,0,1,h-3,["8b6838","a47a41","62482d","75562e"][rng.randi()%4])
			rect(i,h-10,1,rng.randi_range(5,17),"44522c")
		for j in [2,18,36]:
			rect(0,j,85,3,"452c27")
			rect(0,j,85,1,"c69756")
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2(-79,-48),11,Color("201929"))
	draw_circle(Vector2(-79,-48),8,Color("9df6cc"))
	draw_circle(Vector2(-76,-51),7,Color("201929"))

func frontage():
	match shop:
		1:
			# Forge with a stone furnace and tall flue.
			for j in 19:
				rect(-119,-91+j*5,19,5,"252335")
				rect(-118,-91+j*5,17,4,"686173" if j%2 else "504d58")
			rect(-122,-95,25,6,"292332")
			rect(-128,1,36,32,"302937")
			rect(-122,9,24,21,"140f19")
			for i in 10:
				rect(-121+2*i,27-i%3*3,2,4+i%3*3,"ff9c43")
		2:
			for x in [-118,-97,-62,-43]:
				rect(x,14,3,23,"463126")
			for x in [-116,-59]:
				rect(x,17,18,10,"59352d")
				for j in 9:
					rect(x+2*j,11+j%3,3,7,"59854b")
					rect(x+2*j,9+j%3,2,3,"d6a4ee")
			for i in 17:
				rect(-123+i*5,-11,5,9+i%2*4,"44796c" if i%2 else "c8bc84")
		3:
			for x in [-119,-44]:
				beam(x,-12,53)
			rect(-126,-10,94,7,"503021")
			for i in 8:
				rect(-128,35+i,99,1,"c38a58" if i%3 else "6d4033")
			for i in 4:
				rect(-128+i*9,24,8,10,"462c24")
				draw_circle(Vector2(-124+i*9,28),3,Color("d59454"))
		4:
			for j in 19:
				rect(-123,-21-j*4,25,4,"52485b" if j%2 else "706473")
			for j in 32:
				rect(-129+j*0.57,-97-j,38-j*1.14,1,"352740" if j%4 else "59385c")
			rect(-111,-145,2,22,"d7ae63")
			rect(-109,-145,19,10,"8a2038")
			for x in [-120,-44]:
				rect(x,-13,6,47,"9d8d7f")
				rect(x-2,-13,10,5,"edc681")
		0:
			if position.y< -500:
				for i in 4:
					draw_line(Vector2(-119+i*19,-9),Vector2(-100+i*19,31),Color("412429"),3)
				if style==1:
					for j in 16:
						rect(-95+j,-57-j,32-j*2,2,"693939")
					window(-79,-50)
				else:
					rect(-122,22,85,8,"403021")
					for j in 26:
						rect(-122+3*j,16-j%4,3,8,"648148")

func masonry(x,y,w,h):
	rect(x,y,w,h,"322f39")
	for row in range(0,h,7):
		var left = 0
		while left<w:
			var width = mini(w-left,rng.randi_range(11,20))
			rect(x+left,y+row,width-1,6,["62616a","77737a","827875","555964"][rng.randi()%4])
			rect(x+left,y+row,width-1,1,"9d958d")
			rect(x+left+2,y+row+4,2,1,"46414a")
			left += width

func gable(center,base,width,height,planks,trim):
	for j in height:
		var half = int(width*(1-j/float(height)))
		rect(center-half,base-j,2*half+1,1,planks if j%6 else "35242d")
		for signum in [-1,1]:
			var edge = center+signum*half
			rect(edge-4,base-j,9,2,"211d29")
			rect(edge-3,base-j,6,1,trim if j%7 else "452c30")
	rect(center-2,base-height,4,height,"40292c")
	rect(center-width,base,width*2,4,"301f27")

func tiled_roof(x,y,w,h,colors):
	for j in range(h):
		var inset = roundi((h-j)*0.42)
		rect(x+inset,y+j,w-inset*2,1,colors[0])
		if j%7==0:
			rect(x+inset,y+j,w-inset*2,1,colors[1])
		for col in range(x+inset+3,x+w-inset-4,13):
			rect(col+(j/7)%2*5,y+j,1,1,colors[2])
	rect(x-1,y+h,w+2,5,"201a26")
	rect(x,y+h,w,1,colors[2])

func village_home():
	var w = preload("res://valley.gd").WIDTH[plot]
	rect(-w-4,-5,w*2+8,12,"17162099")
	match plot:
		3:
			# Apothecary with a plaster front, blue slate and herb baskets.
			rect(-w,-53,w*2,54,"c6ae90")
			for x in [-66,-24,21,61]:
				beam(x,-53,56)
			tiled_roof(-74,-104,148,50,["47617b","27354a","91b4b9"])
			gable(0,-51,28,34,"9b896f","698e99")
			for x in [-47,44]:
				window(x,-27)
				rect(x-15,-10,30,9,"644235")
				for i in 17:
					rect(x-15+i*2,-13-i%4,3,7,"476336")
					rect(x-15+i*2,-16-i%4,2,2,"cc83af")
			for x in range(-68,66,4):
				var h = rng.randi_range(2,16)
				rect(x,-53,4,h,"354631")
				rect(x,-53,2,h-2,"839054")
			rect(-8,-54,16,14,"322331")
			rect(-2,-53,4,6,"8ef3ce")
			rect(-5,-48,10,6,"6fc9ac")
		4:
			wood(-w,-54,w*2,55)
			for x in [-47,-18,15,43]:
				beam(x,-55,57)
			gable(0,-52,53,48,"744436","ac5c43")
			window(-32,-24)
			rect(23,-36,18,24,"33232b")
			for i in 5:
				rect(24+3*i,-35,2,21,"8d543b")
			draw_line(Vector2(24,-15),Vector2(39,-34),Color("be7548"),3)
		5:
			masonry(-w,-55,w*2,56)
			masonry(21,-109,17,63)
			rect(18,-113,23,6,"34303a")
			tiled_roof(-63,-88,126,36,["52584c","34352e","858350"])
			gable(-23,-51,35,37,"514238","6a6546")
			for x in [-34,33]:
				window(x,-25)
			for x in range(-57,57,3):
				var h = rng.randi_range(3,25)
				rect(x,-54,3,h,"394932")
				rect(x,-53,2,h/2,"808946")
		6:
			# The mayor's hall has twin stone towers and a vaulted timber porch.
			masonry(-w,-71,w*2,70)
			tiled_roof(-89,-123,178,53,["69394a","342537","ac6360"])
			for x in [-67,67]:
				masonry(x-19,-92,38,91)
				gable(x,-93,22,54,"533348","9e6259")
				window(x,-55)
				rect(x-7,-36,14,31,"862340")
				rect(x-2,-32,4,23,"e6b566")
				rect(x-5,-27,10,3,"e6b566")
			gable(0,-59,41,41,"674032","ab7250")
			for x in [-33,27]:
				beam(x,-56,57)
			for x in [-8,0,8]:
				rect(x-3,-51,6,9,"eac16c")
			rect(-11,-44,22,3,"ffdd8c")
	doorway(Transform2D.IDENTITY)
	draw_set_transform(Vector2.ZERO)
