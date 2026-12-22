extends Node2D

const EXTRA = [Vector2(-271,-148),Vector2(-216,-315),Vector2(17,-582),Vector2(266,-699),Vector2(329,-890),Vector2(24,-1140)]
const STONE = preload("res://stonework.gd")
const ID = 8
const GATE = Vector2(1890,310)
const EXIT = Rect2(48,-1312,56,18)
const ALTAR = Vector2(0,-1250)
const HALLS = [Rect2(-134,-136,268,236),Rect2(-300,-122,222,72),Rect2(-300,-346,110,236),Rect2(-300,-370,452,88),Rect2(-138,-520,276,210),Rect2(-36,-650,72,142),Rect2(-152,-740,304,135),Rect2(90,-724,274,90),Rect2(244,-952,120,258),Rect2(-124,-967,446,82),Rect2(-155,-1080,310,178),Rect2(-36,-1194,72,144),Rect2(-135,-1312,270,165),
	Rect2(-458,-127,166,62),Rect2(-458,-87,66,151),Rect2(-602,-32,210,152)]
const GATES = [-553,-1104]
const BOARDS = [-430,-993]
const SPIKES = [Vector2(-245,-190),Vector2(-245,-268),Vector2(-80,-328),Vector2(0,-626),Vector2(189,-680),Vector2(304,-771),Vector2(304,-853),Vector2(180,-926),Vector2(0,-1174)]
const SIZES = [Vector2(100,30),Vector2(90,40),Vector2(110,30),Vector2(70,40),Vector2(100,40),Vector2(110,30),Vector2(100,50),Vector2(100,30),Vector2(70,30)]
func pit(i):
	return Rect2(SPIKES[i]-SIZES[i]*0.5,SIZES[i])

const GUARDS = [Vector2(55,-68),Vector2(-242,-126),Vector2(-187,-333),Vector2(65,-355),Vector2(-96,-678),Vector2(118,-682),Vector2(296,-718),Vector2(254,-928),Vector2(-74,-945),Vector2(76,-1014),Vector2(-83,-1210),Vector2(74,-1202)]
var runes := [1,1,1]
const TARGET = [2,1,2]
const START = [true,true,true,true,false,true]
var lamps := START.duplicate()
var elapsed := 0.0
var selected := -1

func open(i):
	return runes==TARGET if i==0 else not lamps.has(false)

func switch_pos(i):
	return Vector2((i-1)*70,BOARDS[0]) if i<3 else Vector2((i-5.5)*39,BOARDS[1])

func aim(dot,origin=null,radius=0):
	for i in 9:
		if not open(int(i>=3)) and dot.distance_to(switch_pos(i))<=13:
			return i
	var best = -1
	if origin!=null:
		for i in 9:
			var distance = origin.distance_to(switch_pos(i))
			if not open(int(i>=3)) and distance<=radius:
				best = i
				radius = distance
	return best

func press(i):
	if i<0 or open(int(i>=3)):
		return
	if i<3:
		runes[i] = runes[i]%4+1
		var next = (i+1)%3
		runes[next] = (runes[next]+1)%4+1
	else:
		for j in 6:
			if absi(j-(i-3))<=1:
				lamps[j] = not lamps[j]
	queue_redraw()

func valid(feet):
	for i in 2:
		if not open(i) and absf(feet.y-GATES[i])<8:
			return false
	if Rect2(-33,-1262,66,29).has_point(feet):
		return false
	for hall in HALLS:
		if hall.has_point(feet):
			return true
	return false

func phase(i):
	return fmod(elapsed+i*0.81,2.8)

func tick(world,dt):
	elapsed += dt
	selected = aim(world.hero.aim_point(),world.hero.position,world.tuning["Pickup radius"])
	for i in SPIKES.size():
		if phase(i)>2.12 and pit(i).has_point(world.hero.position+world.FEET):
			world.spear_hit(Vector2.DOWN)
	queue_redraw()

func block(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func build_floor():
	# Bake the stonework once, independently of the animated traps.
	var layer = Node2D.new()
	layer.z_index = -1
	layer.draw.connect(func():
		layer.draw_rect(Rect2(-4000,-4000,8000,8000),Color("080917"))
		var rng = RandomNumberGenerator.new()
		rng.seed = 914
		for r in HALLS:
			for x in range(r.position.x,r.end.x-20,24):
				STONE.wall_row(layer,x,r.position.y-5,rng)
			layer.draw_rect(r.grow(9),Color("483343"))
			layer.draw_rect(r.grow(6),Color("937255"))
			layer.draw_rect(r.grow(4),Color("241e31"))
		# Clip a single world-space bond to the footprint of all halls.
		var tiles = {}
		for r in HALLS:
			layer.draw_rect(r,Color("221e32"))
			for y in range(floori(r.position.y/16)*16,r.end.y,16):
				for x in range(floori(r.position.x/24)*24,r.end.x,24):
					var tile = Rect2(x,y,23,15)
					if not tiles.has(tile):
						tiles[tile] = []
					tiles[tile].append(tile.intersection(r))
		for tile in tiles:
			var color = Color(["39334a","3d364b","43394c","383349"][rng.randi()%4])
			for part in tiles[tile]:
				if part.has_area():
					layer.draw_rect(part,color)
					if part.position.y==tile.position.y:
						layer.draw_rect(Rect2(part.position,Vector2(part.size.x,1)),Color("51475c"))
		for tile in tiles:
			if tile in tiles[tile]:
				STONE.age(layer,tile.position+Vector2(2,1),rng)
	)
	add_child(layer)

func _ready():
	build_floor()

func _draw():
	for i in SPIKES.size():
		draw_set_transform(pit(i).position)
		block(0,0,SIZES[i].x,SIZES[i].y,"181828")
		for x in range(5,SIZES[i].x,10):
			for y in range(3,SIZES[i].y,10):
				block(x-3,y,7,5,"070816")
				if phase(i)>1.4:
					block(x-2,y,5,2,"ff603c")
				if phase(i)>2.12:
					for j in 11:
						var w = 3-int(j/3)
						block(x-w,y-j,w*2+1,1,"a6a1b5")
						block(x,y-j,1,1,"fff2d7")
	for i in 2:
		draw_set_transform(Vector2(0,GATES[i]))
		for x in [-44,34]:
			block(x,-30,11,40,"623c41")
			block(x,-33,11,6,"e0ac61")
		for side in [-1,1]:
			for j in 9:
				var x = side*(35-j*4)
				var y = -34-j-0.25*j*j
				block(x-3,y,7,9,"191723")
				block(x-2,y,5,7,"70637a")
				block(x-2,y,1,6,"af9380")
			for j in 5:
				block(side*39-5,-26+j*7,10,1,"361f2a")
		block(-4,-61,8,9,"b18d51")
		block(-2,-60,4,6,"74d3b5" if open(i) else "871e36")
		if not open(i):
			for x in range(-30,35,10):
				block(x,-27,5,34,"141626")
				block(x,-27,2,34,"9f8794")
			block(-36,-23,72,5,"ab7048")
			block(-36,-5,72,4,"ab7048")
		draw_set_transform(Vector2(0,BOARDS[i]-57))
		block(-104,17,208,7,"161323")
		block(-100,12,200,8,"776974")
		block(-96,-19,192,35,"1e1b2d")
		block(-94,-17,188,31,"62596b")
		block(-90,-14,180,26,"3a3549")
		block(-99,-21,198,6,"8e8291")
		block(-98,-21,196,1,"c2ac94")
		for side in [-1,1]:
			for j in 4:
				block(side*95-5,j*8-15,11,7,"82717a")
				block(side*95-5,j*8-15,2,7,"ae9887")
			for j in 5:
				block(side*86+j*2,-21,2,3+(j*7)%11,"556447")
		var lines = [["Match the gold marks.","Each turn moves the next twice."],["Light all six.","Neighbors turn together."]][i]
		for j in 2:
			draw_string(preload("res://script_font.gd").get_face(),Vector2(-90,-3+j*12),lines[j],HORIZONTAL_ALIGNMENT_CENTER,180,14,Color("ffdfa1"))
	for i in 9:
		draw_set_transform(switch_pos(i))
		block(-15,-13,30,30,"191829")
		block(-13,-12,26,24,"736073")
		block(-11,-10,22,20,"312941")
		for x in [-11,10]:
			for y in [-10,9]:
				block(x,y,2,2,"c29361")
		if i==selected:
			draw_rect(Rect2(-16,-14,32,32),Color("fff0bd"),false)
		if i<3:
			for line in 2:
				var n = TARGET[i] if line==0 else runes[i]
				for k in n:
					block(k*6-3*n+1,-27 if line==0 else -5,4,10,"ffcd73" if line==0 else "89ebdb")
		else:
			for r in [10,8,5]:
				draw_circle(Vector2.ZERO,r,Color("6fffe144" if r>5 else "9bffed") if lamps[i-3] else Color("241d35"))
			draw_arc(Vector2.ZERO,10,0,TAU,24,Color("d6a661"),1)
			for side in [-1,1]:
				block(side*7,-1,2,2,"edcc84")
				block(-1,side*7,2,2,"edcc84")
	for y in [-80,-360,-660,-930,-1200]:
		for side in [-1,1]:
			draw_set_transform(Vector2(112*side,y))
			for r in range(6,0,-1):
				draw_circle(Vector2.ZERO,r*9,Color("f6894010"))
			block(-7,0,14,10,"25192a")
			block(-6,-3,12,4,"d29354")
			block(-4,-10,8,8,"e96028")
			block(-2,-13,4,11,"ffdb74")
	draw_set_transform(ALTAR)
	for r in [46,40,36]:
		draw_arc(Vector2.ZERO,r,0,TAU,48,Color("daa057"))
	block(-32,-12,64,28,"181629")
	block(-30,-11,60,19,"916046")
	block(-27,-8,54,14,"4d3040")
	block(-32,8,64,3,"ffce76")
	STONE.doorway(self,EXIT.position)
	for i in 5:
		block(-27,75+i*5,54,4,"aca4af")
