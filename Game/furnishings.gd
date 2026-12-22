extends Node2D

const HOME = {
	"Bed":Rect2(-104,-45,34,51),
	"Mending bench":Rect2(-40,-46,44,25),
	"Kitchenette":Rect2(45,-44,52,26),
	"Chest":Rect2(-99,35,38,23),
	"House book":Rect2(68,15,39,27)
}
const DESK = Rect2(-31,-28,62,24)
const DISPLAYS = {"Mending bench":Rect2(-105,-52,44,25),"Kitchenette":Rect2(53,-52,52,26),"Chest":Rect2(-105,26,38,23)}
var world
var t := 0.0

func blocked(p):
	if world.room_id==world.fen.ID:
		return world.fen.WITCH.grow(3).has_point(p) or (absf(p.x)>62 and p.y< -17)
	if world.room_id in [2,3,4,5] and absf(p.x)>65 and p.y< -20:
		return true
	match world.room_id:
		0:
			for r in HOME.values():
				if r.has_point(p):
					return true
			return Rect2(75,45,21,14).has_point(p)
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

func target():
	var feet = world.hero.position+world.FEET
	var nearest := INF
	var result := ""
	if world.room_id==world.fen.ID:
		return "Morwen" if world.fen.WITCH.has_point(world.hero.aim_point()) or world.hero.position.distance_to(world.hero.position.clamp(world.fen.WITCH.position,world.fen.WITCH.end))<=world.tuning["Pickup radius"] else ""
	var options = HOME if world.room_id==0 else {}
	if world.room_id==1:
		options = {"Furnisher":DESK}
	for key in options:
		var r: Rect2 = options[key]
		var hit = r.grow_individual(0,30 if key=="Furnisher" else (15 if key=="Kitchenette" else 5),0,0)
		var d = feet.distance_to(feet.clamp(r.position,r.end))
		var gap = world.hero.position.distance_to(world.hero.position.clamp(r.position,r.end))
		if hit.has_point(world.hero.aim_point()) and d<47:
			return key
		if gap<=world.tuning["Pickup radius"] and gap<nearest:
			result = key
			nearest = gap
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
	for i in range(3,w-6,7):
		block(i,1+i%8,5,1,"703528")
		block(i+1,2+i%8,3,1,"d48b52")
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
			for x in [4,30]:
				for y in [-1,5,14,20]:
					block(x+1,y,2,1,"fff4be")
			for j in 4:
				block(10+j,10+3*j,8,1,"512d29")
				block(23,10+3*j,5,1,"bd7041")
			block(9,-2,20,1,"f3b963")
			block(16,6,6,1,"fff59d")
		"Mending bench":
			block(4,-10,24,6,"354151")
			block(3,-11,26,2,"c5d7d6")
			block(10,-5,11,8,"677989")
			block(6,2,19,4,"354151")
			block(33,-7,3,16,"f2ba63")
			block(29,-8,11,6,"313041")
			block(30,-7,9,3,"a2b8cb")
			for i in 5:
				block(5+i,-8+i,20-i,1,"505f73")
			block(11,-3,3,5,"a6b9c5")
			block(8,3,16,1,"95a8ba")
			for i in 3:
				block(24+i*3,3-i,2,3,"3b2b32")
				block(24+i*3,3-i,2,1,"ffe6ac")
			block(33,5,3,2,"754332")
			block(4,12,11,10,"3d2b31")
			for i in 3:
				block(5+i*3,12,2,8-i,"ab6843")
				block(5+i*3,11,2,3,"dcb06a")
			block(17,13,17,7,"402635")
			block(18,14,15,4,"88472d")
			block(23,15,5,2,"e8b45d")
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
			block(14,-15,23,1,"ea7942")
			block(9,-13,5,5,"1b1726")
			block(38,-13,5,5,"1b1726")
			block(18,-9,3,4,"778593")
			block(21,-9,1,4,"545971")
			block(20,-15,4,1,"ffbf67")
			for x in [3,42]:
				for j in 3:
					block(x,3+5*j,7,4,"542d2b")
					block(x+1,3+5*j,4,2,"cc8754")
				block(x,-20,6,6,"48272b")
				block(x+1,-19,4,4,"a8573e")
				block(x+2,-22,2,3,"f6c477")
			block(12,19,28,3,"413037")
			for x in range(15,37,5):
				block(x,15,2,6,"392334")
			for i in 3:
				block(19+i*6+roundi(sin(t*3+i)),-19-int(t*8+i*5)%12,2,4,"fff3cc77")
		"House book":
			block(6,-6,27,16,"692231")
			for x in [8,20]:
				block(x,-7,11,14,"ffe3a6")
				for j in 3:
					block(x+2,-4+3*j,7,1,"a8724c")
			block(19,-5,1,15,"ad4140")
			block(4,-5,4,6,"291d31")
			for i in 8:
				block(5-i,-6-i,3,1,"efcf96")
			block(32,0,5,3,"68362d")
			block(33,-9,3,9,"fff0bd")
			block(34,-14,2,5,"ffaf41")
			block(33,-12,2,3,"fff4bc")
	draw_set_transform(Vector2.ZERO)

func resident_position(id):
	if id in [2,3,4,5]:
		return Vector2(roundi(71*sin(t*0.73+id)),roundi(14*sin(t*1.46+id)))
	return Vector2(0,-31)

func resident(id):
	var walking = id in [2,3,4,5]
	var x = resident_position(id).x
	var y = resident_position(id).y
	var step = roundi(sin(t*10)*2) if walking else 0
	draw_set_transform(Vector2(x,y))
	block(-9,-2,19,4,"21162788")
	draw_set_transform(Vector2(x,y),0,Vector2(0.88,1.12))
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
	for side in [-1,1]:
		block(side*4,-15+lift,1,7,"352435")
		block(side*3,-12+lift,1,4,"bf8b56")
		block(side*2-1,-21+lift,3,0.5,"4f322d")
		block(side*2,-20+lift,0.5,0.5,"efc282")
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
	if id==world.fen.ID:
		witch(near!="")
		return
	if near!="":
		var r = DESK if id==1 else HOME[near]
		for i in 2:
			draw_rect(r.grow(1+i),Color(1,1,1,0.34/(i+1)),false)
	if id==0:
		# Fringed rug with stepped corner motifs.
		for j in range(-28,35,4):
			block(j,1,2,57,"d6a46a")
		block(-32,4,69,51,"382032")
		block(-30,6,65,47,"6e3241")
		draw_rect(Rect2(-27,9,59,41),Color("dc9955"),false)
		for side in [-1,1]:
			for i in range(0,24,3):
				block(2+i*side,17+i/2,2,2,"edb86d")
				block(2+i*side,41-i/2,2,2,"edb86d")
		for x in [-25,23]:
			for y in [12,40]:
				block(x,y,7,6,"bd653a")
				block(x+2,y+1,3,4,"f0bd69")
		# Low oak stool tucked beside the reading table.
		for x in [77,91]:
			block(x,50,3,9,"472632")
		block(75,45,21,10,"34202b")
		block(76,46,19,6,"b57343")
		block(77,47,17,1,"e8a761")
		for i in range(0,60,3):
			block(i-28,7,1,2,"d4915d")
			block(i-28,50,1,2,"d4915d")
		for key in HOME:
			if key!="Bed":
				furniture(key,HOME[key])
		return
	if id in [2,3,4,5]:
		for side in [-1,1]:
			var x = side*85
			draw_set_transform(Vector2(x-18,-44))
			table(36,["9b6449","6b9481","bd8849","977895"][id-2])
			draw_set_transform(Vector2.ZERO)
			var goods = [["Iron sword","Leather leggings"],["Salve","Bog iris"],["Bread slice","Yarrow"],["Bone","Silver dace"]]
			world.gear.icon(self,goods[id-2][0 if side<0 else 1],Vector2(x,-49))
		for j in range(-30,31,3):
			block(-35,j,70,3,"513035" if id%2 else "253742")
			block(-32,j,2,2,"d59c64")
			block(30,j,2,2,"d59c64")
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

func witch(focus):
	block(-37,-46,74,84,"29182d")
	block(-35,-44,70,80,"82577c")
	block(-33,-42,66,76,"382441")
	for side in [-1,1]:
		draw_set_transform(Vector2(side*86-20,-44))
		table(40,"986146")
		for i in 4:
			var x = 4+i*9
			var h = 6+i*2
			block(x,-h,7,h+3,"201d32")
			block(x+2,-h-4,3,5,"ce965f")
			block(x+1,-h+3,5,h-1,["8fd4b7","d07793","9082ce","d39a4b"][i])
			block(x+1,-h+2,2,3,"fff6e5")
	draw_set_transform(Vector2.ZERO)
	if focus:
		draw_circle(Vector2(0,-22),24,Color("b6ffd21e"))
	var bob = roundi(sin(t*2))
	draw_set_transform(Vector2(-11,-46+bob))
	var colors = {"k":"171222","v":"493357","l":"82669d","s":"d69c6c","w":"e6dfcf","d":"887b84","g":"ebc25e","e":"83f8cb"}
	var rows = [
		"...........kkkkkk","..........kllvkk",".........kllvkk","........kllvvk",
		".......kllvvvvk","......kllvvvvvvk",".....kllvvvvvvvk",".....kgggggggggk",
		"...kkvvvvvvvvvvvkk","kklvvvvvvvvvvvvvvvkkk","kkkkkkkkkkkkkkkkkkkkk",
		"....kdwwsssssswwdk","....kdwsksssskswdk","....kdwsssssssswdk",
		"....kwdssssskswdwk","...kdwwkssssskwwdk","...kdwwvkkkkkvwwdk",
		"..klvdwvvvgvvvwdvvk","..klvvwvvgegvvwvvvk","..klvvvvvvgvvvvvvvk",
		".klvvkvvvvvvvvvkvvvk",".klvvkvvvvvvvvvkvvvk",".ksskvvvvvvvvvvvkssk",
		"..kkvvvvvvvvvvvvvkk","...klvvvvvvvvvvvvk","..kllvvvvvvvvvvvvvk"]
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x]!=".":
				block(x,y,1,1,colors[rows[y][x]])
	draw_set_transform(Vector2.ZERO)
	block(-10,-19,20,16,"151522")
	block(-13,-17,26,10,"161624")
	block(-10,-14,3,6,"4f5462")
	block(-14,-21,28,5,"242338")
	block(-11,-20,22,3,"77e4b4")
	for j in 6:
		var age = fmod(t*12+j*3,18)
		block(roundi(8*sin(j*3+age*0.2)),-21-age,2,2,Color(0.6,1,0.74,1-age/18))
