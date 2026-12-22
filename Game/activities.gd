extends Node2D

# Pocket goods use the same sprite grid as gear. The rod stays on the bank kit.
const GOODS = {
	"Silver dace":[".....##....","....#J#..#.","..##ss###s#",".#MsssssM#.","#M#MMMMMJ#.","#sJJJJJD#J#",".######..##"],
	"Fen eel":[".....####.",".##.#JMMJ#","#M##JM##J#","#MMMJ#.#D#","#D#D#.#JJ#",".###.#MM#.","....#M#J#.",".....###.."],
	"Goldfin":["...#g##....","..#dyy#..##",".##ypp###y#","#p#pgyydd#.","#ggyddd#dy#",".##dd##..##","..#g#......"],
	"Yarrow":["..ww..pp.",".wpw.wpw.","..d..dd..","...d.d..J","J..dd..J.","JJ.d.JJ..","..JdJ....","...d.....","...d....."],
	"Bog iris":[".b..s..b.",".sbWsbsb.","..bsgsb..","...bJb...","J...D...J",".J..D..J.",".JJ.D.J..","...JD.J..","....DJ..."],
	"Salve":["..######..",".#yppppy#.","..#dddd#..",".#wwwwwp#.","#pppppppd#","#ddppppdd#","#dddwdddd#",".########."],
	"Seared fish":["...M..M...","..J..J....","...J..J...","..######..",".#dywdyw##","#dypdypdd#",".#ddddd##.","..#####..."],
	"Hunter stew":["..M..J..M..","...J..J....",".##g##p###.","#dpprddypr#","#JJMMMMMJJ#",".#DJJJJJD#.","..#DDDDD#..","...#####..."],
	"Bone broth":["...J.M....","..J...J...","..#####.##",".#pyyyp#D#","#JJMMMJJ#.","#DMMMMMD#.",".#DJJJD#..","..#####..."],
	"Night tonic":["...#d#...","..#MMM#..","...#s#...","..#MsM#..",".#MbbJM#.","#MsbbJJJ#","#MbbsbJJ#",".#JJJJJ#.","..#####.."]
}
const EFFECTS = {"Salve":[1,0],"Seared fish":[0,45],"Hunter stew":[1,60],"Bone broth":[0,30],"Night tonic":[1,120],"Elixir":[0,120]}
const RECIPES = [
	["Silver dace","Seared fish"],["Fen eel","Seared fish"],["Goldfin","Seared fish"],
	["Raw deer meat","Yarrow","Hunter stew"],["Bone","Bone broth"],
	["Yarrow","Salve"],["Bog iris","Fang","Night tonic"],["Bog iris","Elixir"]
]
const POOLS = [Vector2(-324,432),Vector2(-46,515),Vector2(146,372),Vector2(340,406),Vector2(119,267)]
const BEDS = [Vector2(62,-22),Vector2(116,25),Vector2(184,-25),Vector2(33,359),Vector2(-38,450),Vector2(103,300)]
const PRICES = {"Silver dace":1,"Fen eel":1,"Goldfin":2,"Fang":1,"Ruby":3,"Hunter stew":2,"Night tonic":2}
var rod := false
var picked := []
var line := -1.0
var anchor := Vector2.ZERO
var marsh := false
var hint := ""
var timer := 0.0
var world

func _ready():
	world = get_parent()
	z_index = 3890

func water(p):
	for pool in POOLS:
		if p.distance_to(pool)<46:
			return 1
	if (p.y<850 and absf(p.x-world.terrain.east(p.y))<44) or (p.y>1500 and absf(p.y-world.terrain.southern_bank(p.x))<48):
		return 2
	return 0

func herb(p):
	for i in BEDS.size():
		if i not in picked and p.distance_to(BEDS[i])<29:
			return i
	return -1

func tell(message):
	hint = message
	timer = 2.4

func give(item):
	var index = world.gear.slots.find("",6)
	if index<0:
		tell("Make room in your pockets")
		return false
	world.gear.slots[index] = item
	tell(item)
	return true

func harvest():
	var i = herb(world.hero.position+world.FEET)
	if i<0:
		return false
	if give("Yarrow" if i<3 else "Bog iris"):
		picked.append(i)
	return true

func recipes():
	var result = []
	for row in RECIPES:
		if world.room_id==9 and row.back() not in ["Salve","Night tonic","Elixir"]:
			continue
		var ready = true
		for item in row.slice(0,-1):
			if world.gear.slots.find(item,6)<0:
				ready = false
		if ready:
			result.append(row)
	return result

func sales():
	var result = []
	for i in range(6,9):
		if world.gear.slots[i] in PRICES:
			result.append(i)
	return result

func prompt():
	if world.inside:
		if world.room_id==9 and not rod:
			return "B   Take Morwen’s reed rod"
		if world.room_id==3:
			var offers = sales()
			if offers.size()>1:
				return "B   Choose goods to sell"
			if offers.is_empty():
				return "I buy fish, stew, tonics, fangs and rubies"
			var item = world.gear.slots[offers[0]]
			return "B   Sell %s for %d" % [item,PRICES[item]]
		if world.room_id==9 or (world.room_id==0 and world.decor.target()=="Kitchenette"):
			var options = recipes()
			if options.size()>1:
				return "B   Choose recipe"
			if options.size():
				var row = options[0]
				return "B   "+" + ".join(row.slice(0,-1))+" → "+row.back()
			return "Yarrow heals • Add fang to iris for tonic" if world.room_id==9 else "Bring fish, bone or venison with yarrow"
	else:
		var p = world.hero.position+world.FEET
		if herb(p)>=0:
			return "E   Harvest"
	return ""

var choices := []

func choose(key):
	var index = key-KEY_1
	if key==KEY_ESCAPE:
		choices.clear()
	elif index>=0 and index<choices.size():
		var option = choices[index]
		choices.clear()
		use(option)

func use(selected=null):
	if world.inside:
		if world.room_id==9 and not rod:
			rod = true
			tell("Reed rod • B at pools and riverbanks")
		elif world.room_id==3:
			var offers = sales()
			if selected==null and offers.size()>1:
				choices = offers
				return
			if not offers.is_empty():
				var i = offers[0] if selected==null else selected
				if i not in offers:
					return
				var slots = world.gear.slots
				var price = PRICES[slots[i]]
				if slots.slice(6).count("")+1<price:
					tell("Make room for %d coins" % price)
					return
				slots[i] = "Coin"
				for j in price-1:
					slots[slots.find("",6)] = "Coin"
				tell("Sold for %d" % price)
		elif world.room_id==9 or (world.room_id==0 and world.decor.target()=="Kitchenette"):
			var options = recipes()
			if selected==null and options.size()>1:
				choices = options
				return
			if not options.is_empty():
				var row = options[0] if selected==null else selected
				if row not in options:
					return
				for item in row.slice(1,-1):
					world.gear.slots[world.gear.slots.find(item,6)] = ""
				world.gear.slots[world.gear.slots.find(row[0],6)] = row.back()
				tell(row.back())
		return
	var p = world.hero.position+world.FEET
	if line>=0:
		if absf(marker()-0.5)<0.13 and line>0.35:
			give("Goldfin" if absf(marker()-0.5)<0.035 else ("Fen eel" if marsh else "Silver dace"))
		else:
			tell("The hook came back bare")
		line = -1
	elif rod and water(p):
		line = 0
		anchor = p
		marsh = water(p)==1

func marker():
	return pingpong(line*0.86,1.0)

func _process(dt):
	timer -= dt
	if line>=0:
		line += dt
		if line>4 or world.inside or world.health<=0 or anchor.distance_to(world.hero.position+world.FEET)>6 or world.gear.opened or world.gear.casting or world.lab.visible:
			line = -1
	queue_redraw()

func _draw():
	if not world.inside:
		for i in BEDS.size():
			if i not in picked and world.active_at(BEDS[i]):
				world.gear.icon(self,"Yarrow" if i<3 else "Bog iris",BEDS[i])
	if world.panel.visible or world.gear.opened or world.gear.casting or world.lab.visible or world.health<=0:
		return
	var p = world.hero.position.round()+Vector2(0,-30)
	if not choices.is_empty():
		var origin = world.camera.position.round()-Vector2(126,65)
		draw_rect(Rect2(origin,Vector2(252,48+choices.size()*18)),Color("12151afa"))
		draw_rect(Rect2(origin,Vector2(252,48+choices.size()*18)),Color("ab8f60"),false)
		var heading = "Sell goods" if world.room_id==3 else "Prepare"
		draw_string(ThemeDB.fallback_font,origin+Vector2(12,19),heading+"       Esc to cancel",0,-1,11,Color("efca84"))
		for j in choices.size():
			var opt = choices[j]
			var title
			if opt is int:
				var name_of_item = world.gear.slots[opt]
				title = name_of_item+"    /    "+str(PRICES[name_of_item])+" coin"
			else:
				title = " + ".join(opt.slice(0,-1))+" → "+opt.back()
			draw_string(ThemeDB.fallback_font,origin+Vector2(12,39+j*18),str(j+1)+"    "+title,0,-1,10,Color("f1e3c5"))
		return
	var msg = hint if timer>0 else prompt()
	if line>=0:
		msg = "B   Hook in gold"
		draw_rect(Rect2(p+Vector2(-40,4),Vector2(80,4)),Color("1a1923"))
		draw_rect(Rect2(p+Vector2(-10,4),Vector2(20,4)),Color("b68340"))
		draw_rect(Rect2(p+Vector2(round(marker()*80)-40,3),Vector2(2,6)),Color.WHITE)
		draw_line(anchor+Vector2(4,-12),anchor+Vector2(13,-29),Color("b88755"),1)
	if msg!="":
		var font = ThemeDB.fallback_font
		var width = font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,8).x
		draw_rect(Rect2(p+Vector2(-width/2-4,-10),Vector2(width+8,13)),Color("12151ae8"))
		draw_string(font,p-Vector2(width/2,0),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,8,Color("efdab7"))
