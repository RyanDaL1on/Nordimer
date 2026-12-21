extends Node2D

const HOME = {
	"Bed":Rect2(-104,-45,34,51),
	"Mending bench":Rect2(-36,-52,44,25),
	"Kitchenette":Rect2(53,-52,52,26),
	"Chest":Rect2(-105,40,38,23),
	"House book":Rect2(62,25,39,27)
}
const DESK = Rect2(-31,-28,62,24)
const DISPLAYS = {"Mending bench":Rect2(-105,-52,44,25),"Kitchenette":Rect2(53,-52,52,26),"Chest":Rect2(-105,26,38,23)}
var world
var t := 0.0

func blocked(p):
	match world.room_id:
		0:
			for r in HOME.values():
				if r.has_point(p):
					return true
		1,6:
			if DESK.grow(3).has_point(p) or (absf(p.x)<32 and p.y<0):
				return true
			if world.room_id==1:
				for r in DISPLAYS.values():
					if r.has_point(p):
						return true
			else:
				return absf(p.x)>68 and p.y< -20
	return false

func target(mouse=null):
	var feet = world.hero.position+world.FEET
	var nearest := 25.0
	var result := ""
	var options = HOME if world.room_id==0 else {}
	if world.room_id==1:
		options = {"Furnisher":DESK}
	for key in options:
		var r: Rect2 = options[key]
		var hit = r.grow_individual(4,30 if key=="Furnisher" else 12,4,4)
		var d = feet.distance_to(feet.clamp(r.position,r.end))
		if d<nearest and (mouse==null or hit.has_point(mouse)):
			result = key
			nearest = d
	return result

func _process(dt):
	if visible:
		t += dt
		queue_redraw()

func block(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func table(w,trim):
	for x in [2,w-8]:
		block(x,10,6,14,"341e26")
		block(x+1,12,3,10,"75432e")
	block(0,-4,w,21,"291b28")
	for j in 3:
		block(1,-3+j*5,w-2,4,"995936")
		block(2,-3+j*5,w-4,1,"ce8850")
	block(1,13,w-2,2,trim)
	for x in [3,w-5]:
		block(x,13,2,2,"ffe08b")

func furniture(key,r,display=false):
	draw_set_transform(r.position)
	var w = int(r.size.x)
	var trim = "f2bd52" if key in world.upgrades else "67352a"
	block(-2,12,w+5,12,"25192b77")
	if display:
		block(-6,-7,w+12,38,"553044")
		draw_rect(Rect2(-4,-5,w+8,34),Color("d09754"),false)
	if key!="Chest":
		table(w,trim)
	match key:
		"Chest":
			block(0,-4,38,27,"291c28")
			for j in 5:
				block(1,-3+j*5,36,4,"b36c38" if j<2 else "78422d")
			for x in [4,30]:
				block(x,-3,4,25,"393445")
				block(x,-3,2,25,"a3a3a4")
			block(0,6,38,3,"281b25")
			block(15,5,8,9,"ffcb60")
			block(18,8,2,4,"65352c")
		"Mending bench":
			block(4,-10,24,6,"354151")
			block(3,-11,26,2,"c5d7d6")
			block(10,-5,11,8,"677989")
			block(6,2,19,4,"354151")
			block(33,-7,3,16,"f2ba63")
			block(29,-8,11,6,"313041")
			block(30,-7,9,3,"a2b8cb")
		"Kitchenette":
			block(0,-15,w,37,"382735")
			for j in 4:
				for x in 5:
					block(1+x*10,-14+j*9,9,8,"80605a" if (j+x)%2 else "9a7462")
			block(1,2,w-2,2,trim)
			block(15,0,22,20,"291f29")
			for i in 5:
				var h = roundi(9+4*sin(t*8+i*2))
				block(16+i*4,19-h,4,h,"fc692a")
				block(17+i*4,23-h,2,h-4,"ffdb71")
			block(13,-14,25,10,"262432")
			block(16,-12,17,2,"627079")
			block(10,-16,31,3,"b9aea1")
			for i in 3:
				block(19+i*6+roundi(sin(t*3+i)),-19-int(t*8+i*5)%12,2,4,"fff3cc77")
		"House book":
			block(6,-6,27,16,"692231")
			for x in [8,20]:
				block(x,-7,11,14,"ffe3a6")
				for j in 3:
					block(x+2,-4+3*j,7,1,"a8724c")
			block(19,-5,1,15,"ad4140")
	draw_set_transform(Vector2.ZERO)

func resident(id):
	var walking = id in [2,3,4,5]
	var x = roundi(71*sin(t*0.73+id)) if walking else 0
	var y = roundi(14*sin(t*1.46+id)) if walking else -31
	var step = roundi(sin(t*10)*2) if walking else 0
	draw_set_transform(Vector2(x,y))
	block(-9,-2,19,4,"21162788")
	for side in [-1,1]:
		block(side*4-2,-6,5,7+step*side,"312331")
	var coat = ["","46887d","b94d40","486da0","788354","966096","623d78"][id]
	var lift = roundi(sin(t*3))
	var hair = ["","693728","39252c","ba6c39","4f2c24","aa7852","e6dac7"][id]
	var palette = {"#":"241d2e","h":hair,"H":Color(hair).lightened(0.22),"s":"d58e62","S":"ffcc94","c":coat,"C":Color(coat).lightened(0.23),"d":Color(coat).darkened(0.35),"g":"ffc766","w":"fff1c7","b":"653a32"}
	var rows = [
		"....#######....",
		"...#hHHHHhh#...",
		"..#hHHhhhhhh#..",
		"..#hhhSSShhh#..",
		"..#hhSSSSSSh#..",
		"..#hsS#SS#Sh#..",
		"..#ssS#SS#Ss#..",
		"...#sSSSsSS#...",
		"....#sSbbS#....",
		"...#CwssswC#...",
		"..#CccwwwccC#..",
		".#CccdcgccdcC#.",
		".#ccd#cccc#dc#.",
		"..##bBBggbb##..",
		"...#dccgccd#...",
		"..#dcccdcccd#..",
		"..#ddddddddd#..",
		"...#########..."]
	palette["B"] = "925135"
	if id==6:
		rows[7] = "...#hSSSsSh#..."
		rows[8] = "....#HhhhH#...."
		rows[9] = "...#CwHHHwC#..."
	for j in rows.size():
		for i in 15:
			var c = rows[j][i]
			if c!=".":
				if j==5 and c=="#" and i in [6,9] and fmod(t,3)<0.13:
					c = "S"
				block(i-7,j-25+lift,1,1,palette[c])
	for side in [-1,1]:
		var arm = -13+lift+side*roundi(2*sin(t*(9 if walking else 3)))
		block(side*6-2,arm,5,5,"291f2a")
		block(side*6-1,arm,3,2,coat)
		block(side*6-1,arm+2,3,2,"edaa79")
	if id==6:
		block(-5,-29+lift,11,5,"392543")
		block(-7,-25+lift,15,2,"ffcc69")
		block(-1,-27+lift,3,3,"b54940")
	elif id==1:
		block(-6,-26+lift,12,3,"904530")
		block(-7,-24+lift,15,2,"db9755")
		block(-4,-13+lift,9,5,"754333")
		block(-3,-12+lift,6,1,"cf9452")
	draw_set_transform(Vector2.ZERO)

func _draw():
	var id = world.room_id
	var near = target()
	if near!="":
		var r = DESK if id==1 else HOME[near]
		for i in 2:
			draw_rect(r.grow(1+i),Color(1,1,1,0.34/(i+1)),false)
	if id==0:
		for key in HOME:
			if key!="Bed":
				furniture(key,HOME[key])
		return
	resident(id)
	if id in [1,6]:
		draw_set_transform(DESK.position)
		table(62,"daa152")
		block(12,-3,14,11,"ffdda0")
		block(14,0,9,1,"a27a52")
		block(48,-4,6,8,"482333")
		block(49,-12,4,9,"ffdb8b")
		block(50,-16,2,4,"fff6ac")
		draw_set_transform(Vector2.ZERO)
	if id==1:
		for key in DISPLAYS:
			furniture(key,DISPLAYS[key],true)
	if id==6:
		for side in [-1,1]:
			draw_set_transform(Vector2(side*88-16,-47))
			table(32,"d49b42")
			world.gear.icon(self,"Ruby" if side==1 else "Key",Vector2(side*88,-46))
			draw_set_transform(Vector2.ZERO)
