extends Node2D

# Index 0 and 6 are the original camp locations. Other stops are scenery.
const POINTS = [
	Vector2(368,-78),Vector2(368,-362),Vector2(28,-362),Vector2(-326,-362),
	Vector2(-326,-985),Vector2(-326,-1050),
	Vector2(1868,-2140),Vector2(1260,-88),Vector2(1810,-2720),
	Vector2(2080,-2720),Vector2(2370,-2720),Vector2(2370,-3030)]
const ACTIVE = [0,4,6,7]
const TITLES = ["The stolen bell","The forgotten rod"]
const CALLS = ["Enid • Our bell lies at Ash Chapel, northwest of home.", "Venn • I left my rod in the ruined fort south of town."]
const RETURN = ["Return the bell to Enid east of the cottage.", "Bring the rod to Venn on the north road in town."]
const THANKS = ["Enid • The bell is home. Take my silver crown.", "Venn • Take my foil. Strike with the very tip."]
const POSTS = [[Vector2(-36,-19),Vector2(36,-19)],[Vector2(-38,3),Vector2(38,3),Vector2(0,-30)]]
const TARGETS = [4,7]
var steps := [0,0]
var turns := [2,3]
var book := false
var message := ""
var timer := 0.0
var world
var page := Control.new()
var models := []

func setup(field,layer):
	world = field
	layer.add_child(page)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page.draw.connect(write)
	for i in POINTS.size():
		var model = Node2D.new()
		model.position = POINTS[i]
		model.z_index = 2498+roundi(model.position.y*0.44)
		model.draw.connect(paint.bind(model,i))
		add_child(model)
		models.append(model)

func clear_site(p):
	for q in POINTS.slice(0,8):
		if q.distance_squared_to(p)<4900:
			return true
	return false

func blocked(p):
	for q in POINTS.slice(0,7):
		if absf(q.x-p.x)<19 and p.y>=q.y-12 and p.y<=q.y:
			return true
	return false

var pulse := 0.0

func tick(dt):
	var frame = int(pulse*6)
	pulse += dt
	if frame!=int(pulse*6):
		for i in [0,6,11]:
			if models[i].visible:
				models[i].queue_redraw()
	if timer>0:
		timer = maxf(0,timer-dt)
		if timer==0:
			page.queue_redraw()
	for m in models:
		m.visible = not world.inside and world.active_at(m.position)

func toggle():
	book = not book
	timer = 0
	page.queue_redraw()

func guards():
	var result = []
	for b in 2:
		if steps[b]>=2:
			continue
		for offset in POSTS[b]:
			var p = POINTS[TARGETS[b]]+offset
			result.append([p,4,Vector2.DOWN,false,PackedVector2Array([p]),0,b==0,b==1 and offset.x==0])
	return result

func defended(b):
	for dog in world.dogs:
		if is_instance_valid(dog) and dog.hp>0 and dog.patrol.size()==1 and dog.patrol[0]-POINTS[TARGETS[b]] in POSTS[b]:
			return true
	return false

func interact():
	for i in ACTIVE:
		if POINTS[i].distance_to(world.hero.position+world.FEET)>43:
			continue
		var b = int(i/6)
		if i==TARGETS[b]:
			if steps[b]>=2:
				return false
			if defended(b):
				message = ["The dead guard the funeral cart.","The Tar still hold the fort."][b]
			else:
				steps[b] = 2
				message = RETURN[b]
				models[i].queue_redraw()
		elif steps[b]>=2:
			message = THANKS[b]
			if steps[b]==2:
				steps[b] = 6
				var prize = ["Crown","Foil"][b]
				if not world.gear.stacks.add(world.gear.slots,prize):
					world.gear.loot[prize+"|quest"+str(b)] = POINTS[i]+Vector2(0,16)
				world.gear.queue_redraw()
				models[5].queue_redraw()
				models[0].queue_redraw()
		else:
			steps[b] = 1
			message = CALLS[b]
		timer = 5
		page.queue_redraw()
		return true
	return false

func line_at(y,s,color="decb9d",size=13):
	page.draw_string(preload("res://script_font.gd").get_face(),Vector2(18,y),s,HORIZONTAL_ALIGNMENT_CENTER,444,size+4,Color(color))

func write():
	if book:
		page.draw_rect(Rect2(12,12,456,246),Color("14171c"))
		page.draw_rect(Rect2(16,16,448,238),Color("847351"),false)
		line_at(46,"✦   Valley journal   ✦","edc074",18)
		if steps==[0,0]:
			line_at(130,"The first page is blank.")
		for b in 2:
			var n = steps[b]
			if n==0:
				continue
			var y = 78+b*78
			line_at(y,TITLES[b]+("   •   Complete" if n==6 else ""),"edc074",15)
			line_at(y+20,["Ash Chapel","Ruined fort"][b],"90b4ad")
			line_at(y+40,THANKS[b] if n==6 else (RETURN[b] if n==2 else CALLS[b]))
		if world.parish.asked or world.brood.slain:
			var objective = "Seek the webbed hollow north of town."
			if world.brood.slain:
				objective = "Play the flute at the eastern span with E."
			if world.terrain.restored:
				objective = "The eastern span • Complete"
			line_at(217,objective,"edc074")
		line_at(241,"J   /   Escape","998d79")
	elif timer>0:
		page.draw_rect(Rect2(15,225,450,32),Color("101318ee"))
		var shop = world.parish
		var id = shop.offer
		if world.inside and id==world.room_id and shop.STOCK.has(id):
			page.draw_rect(Rect2(15,201,450,24),Color("101318ee"))
			line_at(219,"1  %s (%d)     2  %s (%d)   •   coins" % [shop.STOCK[id][0],shop.COST[id][0],shop.STOCK[id][1],shop.COST[id][1]],"edc074")
		line_at(246,message+"   [J]")

func box(m,x,y,w,h,c):
	m.draw_rect(Rect2(x,y,w,h),Color(c))

func beam(m,x,y,u,v,c,w=2):
	m.draw_line(Vector2(x,y),Vector2(u,v),Color(c),w)

func paint(m,i):
	var b := int(i/6)
	var lit = steps[b]>=2 if i in TARGETS else steps[b]==6
	var oak = "704631"
	var pale = "b88451"
	var dark = "271f25"
	var iron = "666673"
	var glow = "ffe091" if lit else "bb633d"
	for n in 30:
		var x = (n*31)%83-41
		var y = (n*17)%25-16
		box(m,x,y,4+n%5,2,"332f34" if n%2 else "57423b")
	box(m,-21,-7,43,9,"171c23")
	if i==7:
		if not lit:
			beam(m,-16,0,13,-24,"15121a",4)
			beam(m,-16,0,13,-24,pale,2)
			beam(m,13,-24,18,-4,"cad9cd",1)
			box(m,16,-7,4,5,"cf4a32")
		return
	if i in [8,9,10,11]:
		return
	match i:
		0,6,11:
			for x in range(-26,26):
				var y = -39+int(abs(x)*0.84)
				box(m,x,y,1,-y-5,["673a38","354c50","524034"][b+int(i==11)])
				if x%5==0:
					box(m,x,y,1,-y-6,dark)
				box(m,x,y,1,2,pale)
			for k in range(16):
				box(m,-int(k/2),-20+k,k+1,1,"15161a")
			if i==0 and lit:
				box(m,-20,-18,8,10,"d7a144")
				box(m,-22,-9,12,2,"ffe296")
			if i!=11 or lit:
				seated(m,i)
		1,5,10:
			for x in [-20,13]:
				for k in range(8 if i!=10 else 5):
					box(m,x,-6-k*6,8,5,iron if i!=10 else oak)
					box(m,x,-6-k*6,2,5,"918978" if i!=10 else pale)
			for k in range(20):
				var y = -45-k if i!=10 else -30-int(k*0.45)
				box(m,k-20,y,41-k*2,3,"463640" if k%4 else "815748")
			beam(m,-24,-29,22,-29,oak,4)
			if i==10:
				beam(m,-18,-27,15,-7,pale)
				box(m,-3,-18,7,3,"983935")
			elif i==5:
				beam(m,0,-69,0,-53,pale)
				beam(m,-5,-64,5,-64,pale)
				beam(m,0,-29,0,-16,pale,1)
			else:
				beam(m,0,-38,1,-16,pale)
				beam(m,-19,-23,-30,-4,oak,4)
		2,3:
			for x in [-28,-13,0,13,28]:
				var y = -36+int(abs(x)*0.62)
				box(m,x-5,y,10,-y-3,iron)
				box(m,x-5,y,2,-y-3,"958f87")
				box(m,x-4,y,9,2,"aca19a")
				if i==2:
					box(m,x-1,y+2,2,10,dark)
					box(m,x-3,y+5,6,2,dark)
		4:
			# Oak funeral bier, iron-bound wheels and the sexton's wax stamp.
			beam(m,-19,-12,35,-19,dark,5)
			beam(m,-19,-13,35,-20,pale,2)
			for j in 3:
				box(m,-23,-20+j*4,46,5,dark)
				box(m,-22,-19+j*4,44,3,oak)
				box(m,-21,-19+j*4,42,1,pale)
			for x in [-16,16]:
				box(m,x-1,-21,3,12,iron)
				m.draw_circle(Vector2(x,-6),10,Color(dark))
				for j in 8:
					var end = Vector2.RIGHT.rotated(j*PI/4)*8
					beam(m,x,-6,x+end.x,-6+end.y,pale,1)
				m.draw_circle(Vector2(x,-6),8,Color("825232"),false,2)
				m.draw_circle(Vector2(x,-6),9,Color("a3a2a0"),false,1)
				box(m,x-2,-8,5,5,dark)
				box(m,x-1,-7,3,3,pale)
			if not lit:
				m.draw_circle(Vector2(0,-40),3,Color("d79743"),false,2)
				for j in 16:
					var w = 4+mini(3,j)+maxi(0,j-10)
					box(m,-w,-38+j,w*2+1,1,dark)
					box(m,1-w,-38+j,w*2-2,1,"945329")
					box(m,2-w,-38+j,w-1,1,"da9842")
					box(m,3-w,-38+j,2,1,"f9d888")
				box(m,-13,-24,27,4,dark)
				box(m,-12,-24,25,2,"efb451")
				for side in [-1,1]:
					beam(m,0,-15,side*4,-4,"8b2434",3)
				m.draw_circle(Vector2(0,-13),6,Color("461529"))
				m.draw_circle(Vector2(0,-14),5,Color("b53938"))
				m.draw_circle(Vector2(0,-14),4,Color("ef7653"),false,1)
				box(m,-1,-17,2,7,"691824")
				box(m,-3,-15,6,2,"691824")
		7,9:
			for x in [-24,22]:
				box(m,x,-36,4,35,oak)
				box(m,x,-35,1,34,pale)
			beam(m,-26,-31,27,-31,pale)
			for x in [-14,0,14]:
				beam(m,x,-30,x,-18,pale,1)
				if i==9:
					m.draw_circle(Vector2(x,-14),5,Color("ccc1a9"),false,1)
				else:
					box(m,x-3,-22,6,10,"923f34")
		8:
			for k in 11:
				var p = Vector2.RIGHT.rotated(k*TAU/11)*16
				box(m,int(p.x)-3,int(p.y*0.4)-8,7,5,iron)
			beam(m,-16,-7,0,-33,pale)
			beam(m,16,-7,0,-33,oak)
			box(m,-6,-17,12,8,dark)
	box(m,-24,-13,3,12,oak)
	box(m,-25,-17,5,6,dark)
	box(m,-24,-16,3,4,glow)

func seated(m,i):
	var cloak = ["973f37","41676a","735239"][0 if i==0 else (1 if i==6 else 2)]
	var colors = {"#":"171622","b":"4d3027","B":"955232","g":"d79d52","h":"d5ba96" if i==0 else "794330","c":cloak,"C":Color(cloak).lightened(0.19),"d":Color(cloak).darkened(0.38),"s":"b76a46","S":"e7a66b","p":"413647","w":"dbc597"}
	var rows = [
		".....######.....",
		"....#hhhhhB#....",
		"...#hhhhhhhB#...",
		"...#hhSSSSsh#...",
		"...#hs#SS#sb#...",
		"...#hsSSSssb#...",
		"...#hhsbbshb#...",
		"..#Cchhhhhdc#...",
		".#CCccggccCcd#..",
		".#Ccccdgccdcdd#.",
		".#Cc#cdgcd#ccd#.",
		".#Cc#ccgcd#ccd#.",
		".#dcCbbgbbCcd#..",
		"..#dcSSssscd#...",
		"..###bbbgb###...",
		".#ppp####ppp#...",
		".#pbb#..#pbb#...",
		".#bBb#..#bBb#...",
		".#bbb#..#bbb#...",
		"#BBbb#..#bbBB#..",
		"######..######.."]
	if i==0:
		rows[6] = "...#hhsssbhh#..."
		rows[7] = "..#Cchwwwbhc#..."
	elif i==6:
		rows[1] = "....#ggBBBB#...."
		rows[2] = "..#BBBBBBBBB#..."
	box(m,-10,-7,19,8,"291922")
	box(m,-9,-7,17,2,"ae7042")
	var lift = int(sin(pulse*2+i)>0.5)
	for y in rows.size():
		for x in rows[y].length():
			var k = rows[y][x]
			if k!=".":
				box(m,x-8,y-19-(lift if y<13 else 0),1,1,colors[k])
	for j in 9:
		var a = Vector2.RIGHT.rotated(j*TAU/9)
		box(m,21+roundi(a.x*8),5+roundi(a.y*4),4,3,"605456")
	beam(m,17,4,29,8,"41242b",3)
	beam(m,17,8,29,4,"754133",3)
	for j in 5:
		var h = roundi(6+3*sin(pulse*9+j*2))
		box(m,18+j*2,5-h,2,h,"ef742e")
		box(m,18+j*2,6-h/2,2,h/2,"ffdc81")
	if i==6:
		beam(m,13,-22,10,1,"c39867")
		beam(m,13,-22,18,-10,"926339")
		beam(m,18,-10,10,1,"926339")
	else:
		box(m,-18,-7,10,8,"43232a")
		box(m,-17,-6,8,5,"a44639")
		box(m,-14,-6,2,5,"e6b964")
		box(m,-16,-5,6,1,"e6b964")
