extends Node2D

const SWORD = "Iron sword"
const WEAPONS = [SWORD,"Axe","Saber","Frostbrand","Rapier","Foil"]
const TREASURES = {
	"Ruby":["..#####..",".#wgrrr#.","#wgrrrrd#","#grrrrdd#",".#rrrdd#.","..#rdd#..","...#d#...","....#...."],
	"Key":[".###.","#gyg#","#g.g#","#ygy#",".#g#.",".#y#.",".#g#.",".#ygg",".#g#.",".#ygg",".###."],
	"Coin":["..#####..",".#ggggg#.","#gwwgggd#","#gyyyggd#","#gyggygd#","#gyyyggd#","#gggggdd#",".#ddddg#.","..#####.."],
	"Elixir":["..#dd#..",".#WWWW#.","..#ss#..","..#ws#..",".#wsss#.","#wJJJJJ#","#wsbbbb#","#sbbbbb#","#JbbbbJ#",".#JJJJ#.","..####.."],
	"Chalice":["#ggggggg#","#wypppyd#",".#ggrgd#.",".#dgggd#.","..#ddd#..","...#g#...","...#g#...",".#ggggg#.","#ddddddd#"],
	"Crown":["....g....","g..gyg..g","gg.ggg.gg","gygggggyg","dgggrgggd","drrgggrrd","dgggggggd","#########"]
}
const SHAPES = {
	"Axe":["....#....","...#g#..#","..##d###w",".#JJdMMsw",".#DJdMMsw","..##dJJsw","...#d##sw","...#d#.#w","...#d#..#","...#d#...","...#d#...","...#d#...","...#d#..."],
	"Saber":[".......#.","......#w#",".....#sw#","....#sw#.","....#sw#.","...#bsw#.","...#bsw#.","...#sw#..","...#sw#..","...#sw#..","...#sw#..","...#sw#..",".gg#sb#.."],
	"Frostbrand":["....W....","...#s#...","..#sWs#..",".#bsWsb#.","..#sWs#..","..#sWs#..","..#bWb#..","..#sWs#..","..#sWs#..","..#sWs#..","..#sWs#..","W.#sWs#.W","#s#bWb#s#"],
	"Rapier":["....W....","....W....","....W....","....W....","....W....","....W....","....W....","....W....","....W....","...#W....","...#W....","...#W...g","...#W..g."]
}
var damage := 1
const SCROLL = "Fireball scroll"
const COOKED = "Roast venison"
const MEAT = "Raw deer meat"
const VENISON = ["....#####...","..##wwwww#..",".#wwrrrrrw#.","#wrrrwwrrrw#","#wrwwrrwrrw#","#wrrrwwrrrw#",".#wrrrrrrw#.","..#wwwww##..","...#####...."]
const BREAD = "Bread slice"
const DENTED = "Dented helmet"
const BROKEN = "Fractured helmet"
const SLICE = ["..dddddd..",".dggggggd.","dgwwwwwwgd","dgwpwwwpgd","dgwwwpwwgd",".dgwwwwgd.",".dgwpwwgd.",".dgwwwpgd.",".dgwwwwgd.",".dggggggd.","..dddddd.."]
const HELMET = "Iron helmet"
const HERO = preload("res://hero.gd")
const FIZZLE_DURATION = 1.45
const COLORS = {"W":"effaff","M":"a3c0d3","J":"607a99","D":"36455c","y":"f7bf65","#":"141221","w":"fffbe3","s":"b0dded","b":"6282a7","g":"ffc961","d":"96532b","r":"cc4626","p":"f2d092"}
const BLADE = [
	"....#....","...#w#...","...#ws#..","...#ws#..","...#ws#..","...#ws#..",
	"...#ws#..","...#ws#..","...#sb#..","...#sb#..","...#sb#..","...#sb#..",
	"#..#sb#.#","#ggggggg#",".##grg##.","...#d#...","...#d#...","...#g#...","....#...."]
const PAPER = [
	".##########.","#gwwwwwwwpg#","#dggggggggd#",".#pwwwwwgp#.",".#pdddddgp#.",
	".#pwwwrwgp#.",".#pwrrrwgp#.",".#prrgrrgp#.",".#pwrgrwgp#.",".#pwwwwwgp#.",
	"#gggggggggd#","#pwwwwwwppd#",".##########."]
var loot := {HELMET:Vector2(-10,-58), SWORD:Vector2(-64,12), SCROLL:Vector2(67,-14)}
var stacks := preload("res://stacks.gd").new()
var slots := ["","","","","","","","",""]
const BRONZE = ["Bronze chest plate","Scuffed bronze plate","Dented bronze plate","Cracked bronze plate","Broken bronze plate"]
const STEEL = ["Steel-toed boots","Dented steel boots","Broken steel boots"]
const LEGS = ["Leather leggings","Worn leggings","Torn leggings"]
const SILK = ["Widow mail","Scuffed mail","Frayed mail","Torn mail","Split mail","Ragged mail","Ruined mail"]
var reprieve := false
var lantern := 0.0
const ARMOR = {0:[HELMET,DENTED,BROKEN],1:BRONZE,2:LEGS,3:STEEL}
const EQUIPMENT = [HELMET,BRONZE[0],"Leggings",STEEL[0]]
const SCROLLS = {SCROLL:"Fireball","Ice scroll":"Ice","Lantern scroll":"Lantern"}
var tome := {}
var notice := ""
var notice_time := 0.0

func tier(item):
	return 3 if item in SILK else (2 if item in BRONZE else 1)

func record_scroll(item):
	var spell = SCROLLS[item]
	if not tome.has(spell):
		tome[spell] = 1
		var free = memory.find("")
		if free>=0 and not memory.has(spell):
			memory[free] = spell
		notice = spell
		notice_time = 3.0

func migrate_scrolls(items):
	for i in items.size():
		if SCROLLS.has(items[i]):
			record_scroll(items[i])
			items[i] = ""

var memory := ["","",""]
var opened := false
var casting := false
var typed := ""
var cast_help := 0.0
var near := ""
var smoke_origin := Vector2.ZERO
var swing := 0.0
var duration := 0.32
var armed := false
var heading := Vector2.RIGHT
var reach := 0.0
var spread := 0.0
var weapon := ""
var resolved := false

const COST = {"":2,SWORD:15,"Saber":15,"Rapier":15,"Foil":15,"Frostbrand":15,"Axe":10}
var puffs := []
var active_hand := 4

func consumable(item):
	return item in [BREAD,COOKED] or item in preload("res://activities.gd").EFFECTS

func attack(hand := -1):
	if hand in [4,5] and consumable(slots[hand]):
		eat(hand)
		return
	if swing>0:
		return
	var chosen = hand if hand>=0 else (4 if slots[4] in WEAPONS else 5)
	if consumable(slots[chosen]):
		return
	var cost = COST[slots[chosen]]
	var world = get_parent()
	if world.stamina<cost or hero.tired:
		return
	world.stamina -= cost
	world.recovery = world.tuning["Regen delay (s)"]
	if world.stamina<=0:
		hero.tired = true
	active_hand = chosen
	weapon = slots[active_hand]
	armed = weapon in WEAPONS
	damage = 3 if weapon=="Axe" else (2 if armed else 1)
	heading = hero.aim.normalized()
	reach = 42.0 if armed else 21.0
	spread = deg_to_rad(43 if armed else 32)
	duration = get_parent().tuning["Sword time (s)"] if armed else 0.24
	match weapon:
		"Axe":
			reach = 34
			duration *= 1.45
		"Saber":
			spread = deg_to_rad(57)
			duration *= 0.84
		"Rapier","Foil":
			reach = 52
			spread = deg_to_rad(22)
		"Frostbrand":
			reach = 46
	swing = duration
	resolved = false

func strike():
	resolved = true
	if "brood" in get_parent() and get_parent().brood.visible:
		get_parent().brood.strike(self)
	for dog in get_parent().dogs:
		var offset: Vector2 = dog.position-hero.position
		if offset.length()<=reach and (offset.is_zero_approx() or absf(heading.angle_to(offset))<=spread):
			if dog.get_script()==preload("res://watchman.gd") and (dog.blocks(hero.position) or not dog.clear_line(hero.position,dog.position)):
				continue
			if weapon=="Foil" and dog.hp>0 and offset.length()>=38:
				dog.hit(damage+1)
				continue
			if weapon=="Frostbrand" and dog.hp>0:
				dog.frozen = maxf(dog.frozen,1.8 if dog.get_meta("chilled",false) else 0.45)
				dog.set_meta("chilled",not dog.get_meta("chilled",false))
			dog.hit(damage)

func sweep_phase(progress:float) -> float:
	match weapon:
		"Axe": return smoothstep(0.21,0.49,progress)
		"Saber": return smoothstep(0.04,0.58,progress)
		"Frostbrand": return smoothstep(0,0.7,progress)
	return clampf(progress*1.65,0,1)

func draw_attack():
	if not armed:
		return
	var progress := 1.0-swing/duration
	if weapon in ["Rapier","Foil"]:
		var thrust := smoothstep(0.1,0.35,progress)*(1-smoothstep(0.38,0.75,progress))
		var tip: Vector2 = hero.position+heading*(16+thrust*36)
		draw_line(tip-heading*22,tip,Color(0.82,0.97,1,thrust),2)
		return
	var sweep := sweep_phase(progress) if progress<0.7 else 1+(progress-0.7)*2.5
	# Short tapered streaks fade behind the moving blade.
	for band in 3:
		for i in 24:
			var t := sweep-i*0.024-band*0.055
			if t<0 or t>1:
				continue
			var ray := heading.rotated(lerpf(-spread,spread,1-t if weapon=="Saber" else t))
			if weapon=="Frostbrand" and i%5==0:
				draw_circle(hero.position+ray*(reach+i*0.25),1,Color("75dfff"))
			var radius := reach-band*5-i*0.16
			var width := (1.0-i/24.0)*(3.5-band)
			draw_line(hero.position+ray*radius,hero.position+ray*(radius-width),Color(0.79,0.97,1.0,width*0.24),2)

var smoke := 0.0
var shots := []
var hud := preload("res://inventory.gd").new()
@onready var hero = get_parent().hero

func _ready():
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.gear = self
	layer.add_child(hud)

func closest():
	near = ""
	var best := INF
	var dot = hero.aim_point()
	var full = slots.find("",6)<0
	for item in loot:
		if full and not stacks.accepts(slots,item.get_slice("|",0)) and not SCROLLS.has(item.get_slice("|",0)):
			continue
		if hero.position.distance_to(loot[item])>get_parent().tuning["Pickup radius"]:
			continue
		var distance: float = dot.distance_to(loot[item])
		if distance>8:
			distance = 9+hero.position.distance_to(loot[item])
		if distance < best:
			best = distance
			near = item

func pickup():
	closest()
	if near == "":
		return
	var found = near.get_slice("|",0)
	if SCROLLS.has(found):
		record_scroll(found)
		loot.erase(near)
		closest()
		return
	if not stacks.add(slots,found):
		return
	loot.erase(near)
	closest()

func drop_item(index):
	if index<0 or slots[index]=="":
		return
	var world = get_parent()
	var p = hero.position
	var fallback = hero.position
	for i in 8:
		var next = world.travel(hero.position,hero.aim.rotated(i*PI/4)*minf(15,world.tuning["Pickup radius"]-1))
		if next.distance_to(hero.position)>8 and world.valid(next):
			fallback = next
			if loot.values().any(func(q): return next.distance_to(q)<9):
				continue
			p = next
			break
	if p==hero.position:
		p = fallback
	world.lab.serial += 1
	loot[slots[index]+"|"+str(world.lab.serial)] = p
	stacks.take(slots,index)
	if swing>0 and index==active_hand:
		swing = 0
		hero.punch = 0
	sync_helmet()
	closest()
	queue_redraw()

func eat(index):
	if index>=4 and slots[index] in preload("res://activities.gd").EFFECTS:
		var effect = preload("res://activities.gd").EFFECTS[slots[index]]
		var field = get_parent()
		if (effect[0] and field.health==1) or (effect[1] and field.stamina<field.capacity()):
			field.health = mini(2,field.health+effect[0])
			field.stamina = minf(field.capacity(),field.stamina+effect[1])
			hero.injured = field.health<2
			hero.queue_redraw()
			stacks.take(slots,index)
		return
	if index<4 or slots[index] not in [BREAD,COOKED] or get_parent().health!=1:
		return
	stacks.take(slots,index)
	get_parent().health = 2
	hero.injured = false
	hero.queue_redraw()

func sync_helmet():
	hero.helmet = slots[0] in [HELMET,DENTED,BROKEN]
	hero.wear = 2 if slots[0]==BROKEN else int(slots[0]==DENTED)
	hero.queue_redraw()

func repaired(item):
	if item in SILK:
		return SILK[0]
	for stages in ARMOR.values():
		if item in stages:
			return stages[0]
	return item

func absorb():
	for i in ARMOR:
		var stages = SILK if i==1 and slots[i] in SILK else ARMOR[i]
		var wear = stages.find(slots[i])
		if wear>=0 and wear<stages.size()-1:
			slots[i] = stages[wear+1]
			sync_helmet()
			return true
	if reprieve and get_parent().health==1:
		reprieve = false
		lantern = maxf(3,lantern)
		return true
	return false

func fits(item, index):
	if index==1 and item in SILK:
		return true
	if ARMOR.has(index) and item in ARMOR[index]:
		return true
	if item == "" or index >= 6:
		return true
	return (item in WEAPONS or consumable(item)) if index >= 4 else item == EQUIPMENT[index]

func transfer(a,b):
	if not fits(slots[a],b) or not fits(slots[b],a):
		return false
	stacks.move(slots,a,0,slots,b,0)
	sync_helmet()
	hero.queue_redraw()
	return true

func handle(event):
	if opened and (event is InputEventMouseButton or event is InputEventMouseMotion):
		hud.pointer(event)
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event.keycode if event.keycode else event.physical_keycode
		if casting:
			if event.unicode>=97 and event.unicode<=122:
				key = event.unicode-32
			if key == KEY_ESCAPE:
				casting = false
			elif key == KEY_BACKSPACE:
				typed = typed.left(maxi(0,typed.length()-1))
			elif key >= KEY_A and key <= KEY_Z:
				typed += String.chr(key).to_lower()
				if memory.has(typed.capitalize()) and tome.get(typed.capitalize(),0)>0:
					if typed=="lantern":
						lantern = 45.0
					else:
						shots.append([hero.position+hero.aim*14,hero.aim,typed])
					casting = false
				elif not memory.any(func(word): return word.to_lower().begins_with(typed)):
					casting = false
					smoke_origin = hero.position
					smoke = FIZZLE_DURATION
					typed = ""
			return true
		if opened and key==KEY_E:
			eat(hud.hover)
			hud.reset()
			return true
		if key == KEY_I or (opened and key == KEY_ESCAPE):
			opened = not opened
			hud.reset()
			if opened:
				hud.point_at(get_viewport().get_mouse_position())
			return true
		if not opened:
			if key == KEY_E:
				pickup()
			if key == KEY_F:
				if not memory.any(func(spell): return tome.get(spell,0)>0):
					cast_help = 3
					return true
				else:
					cast_help = 0
					typed = ""
					casting = true
					hero.moving = false
	if not opened and not casting and event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		attack(4 if event.button_index==MOUSE_BUTTON_LEFT else 5)
	return opened or casting

func _process(dt):
	lantern = maxf(0,lantern-dt)
	cast_help = maxf(0,cast_help-dt)
	notice_time = maxf(0,notice_time-dt)
	if not opened:
		smoke = maxf(0,smoke-dt)
		if swing>0 and not resolved and swing-dt<=duration*0.65:
			strike()
		swing = maxf(0,swing-dt)
		hero.punch = 0.0 if armed or swing<=0 else 1.0-swing/duration
		hero.punch_dir = heading
		closest()
		for puff in puffs:
			puff[1] -= dt
		puffs = puffs.filter(func(p): return p[1]>0)
		for i in range(shots.size()-1,-1,-1):
			shots[i][0] += shots[i][1]*get_parent().tuning["Fireball speed"]*dt
			if shots[i][2]=="fireball":
				var view = get_viewport_rect().grow(-2)
				var screen = get_canvas_transform()*shots[i][0]
				if not view.has_point(screen):
					var edge = screen.clamp(view.position,view.end)
					puffs.append([get_canvas_transform().affine_inverse()*edge,0.22])
					shots.remove_at(i)
					continue
			var hit := false
			if "brood" in get_parent() and get_parent().brood.visible and get_parent().brood.spell(shots[i]):
				puffs.append([shots[i][0],0.22,shots[i][2]])
				shots.remove_at(i)
				continue
			for dog in get_parent().dogs:
				if dog.hp>0 and dog.position.distance_to(shots[i][0])<15:
					if shots[i][2]=="ice":
						dog.frozen = 2.0
					dog.hit(1 if shots[i][2]=="ice" else 2)
					if shots[i][2]=="ice" and dog.hp>0:
						dog.flash = 0
						dog.queue_redraw()
					hit = true
					break
			if hit:
				puffs.append([shots[i][0],0.22,shots[i][2]])
			if hit or (shots[i][2]!="fireball" and shots[i][0].distance_to(hero.position)>600) or not get_parent().can_place_projectile(shots[i][0]):
				shots.remove_at(i)
	queue_redraw()
	hud.queue_redraw()

# Reflect about the shaft, then turn the beard toward the ground on downsweeps.
func axe_pixel(x:int,y:int,angle:float) -> Vector2:
	if sin(angle)<-0.0001:
		x = 8-x
	if cos(angle)<-0.0001 and y<=8:
		y = 8-y
	return Vector2(x-4,y-9)

func icon(canvas,item,p,angle=0.0,outline=false,held=false):
	var rows = BLADE if item in WEAPONS else PAPER
	if item in TREASURES:
		rows = TREASURES[item]
	if item in preload("res://activities.gd").GOODS:
		rows = preload("res://activities.gd").GOODS[item]
	if item=="Foil":
		rows = SHAPES.Rapier.slice(0,10)+["....W....","..ggWgg..","...ggg..."]+BLADE.slice(13)
	if item in SHAPES:
		rows = SHAPES[item]+BLADE.slice(13)
	if item in [MEAT,COOKED]:
		rows = VENISON
	if item==BREAD:
		rows = SLICE
		angle = 0
	if item in [HELMET,DENTED,BROKEN]:
		rows = (HERO.CRACKED if item==BROKEN else (HERO.DENT if item==DENTED else HERO.IRON)) + HERO.VISOR
		angle = 0.0
	if item in BRONZE:
		rows = HERO.PLATE.duplicate()
		if item!=BRONZE[0]:
			rows[2] = "#y#BBBLy#"
		if item==BRONZE.back():
			rows[4] = "#LLB##LL#"
	elif item in SILK:
		rows = ["..##...##..","##Js###sJ##","#bJMsWsMJb#","#DJ#www#JD#",".#Jw#W#wJ#.",".#DJwwwJD#.",".#JsDWDsJ#.",".#sDJWJDs#.",".#JDJsJDJ#.","..#######.."]
		for j in SILK.find(item):
			rows[8-j] = ".#D#J#J#D#."
	elif item in LEGS:
		rows = ["#########","#dyygyyd#","#ddpppdd#","#pd###pd#","#yd#.#yd#","#dd#.#dd#","#pd#.#pd#","#dd#.#dd#","####.####"]
		if item!=LEGS[0]:
			rows[4] = "#d##.#yd#"
		if item==LEGS[2]:
			rows[7] = "#d##.##d#"
	elif item in STEEL:
		rows = ["####..####..","#dd#..#dd#..","#dy#..#dy#..","#dd#..#dd#..","#ddM#.#ddM#.","#dWMM##dWMM#","############"]
		if item!=STEEL[0]:
			rows[5] = "#dJ#M##dJ#M#"
		if item==STEEL[2]:
			rows[4] = "#d##..#d##.."
	if item==SWORD and not outline:
		canvas.draw_set_transform(p.round()+Vector2(0,6).rotated(angle),angle+0.29)
		preload("res://gothic.gd").layer(canvas,"blade",Vector2(7,0))
		canvas.draw_set_transform(Vector2.ZERO)
		return
	canvas.draw_set_transform(p.round(),angle)
	for y in rows.size():
		for x in rows[y].length():
			var c = rows[y][x]
			if item==COOKED:
				c = {"r":"d","w":"p"}.get(c,c)
			if c != ".":
				var pixel := Vector2(x-4,y-9) if item in WEAPONS else Vector2(x-rows[y].length()*0.5,y-6)
				if held and item=="Axe":
					pixel = axe_pixel(x,y,angle)
				if outline:
					canvas.draw_rect(Rect2(pixel-Vector2.ONE,Vector2(3,3)),Color(0.83,0.92,1,0.19))
				else:
					canvas.draw_rect(Rect2(pixel,Vector2.ONE),Color({"Ice scroll":"47bcff","Lantern scroll":"59ad79"}.get(item,COLORS[c]) if c in ["r","g"] and item in SCROLLS else HERO.COLORS[c] if item in BRONZE else COLORS[c]))
	canvas.draw_set_transform(Vector2.ZERO)

func held_pose(slot: int) -> Transform2D:
	return Transform2D(hero.aim.angle()+PI/2,hero.position+hero.hand_position(slot))

func _draw():
	if lantern>0:
		draw_circle(hero.position+Vector2(10,-18),3,Color("fff1ac"))
	for id in loot:
		if not get_parent().active_at(loot[id]):
			continue
		var item: String = id.get_slice("|",0)
		var p: Vector2 = loot[id]
		var angle := 0.72 if item in WEAPONS else -0.2
		if id=="Frostbrand|altar":
			angle = PI/2
		draw_rect(Rect2(p+Vector2(-8,7),Vector2(16,3)),Color("10132988"))
		p.y += round(sin(hero.time*3))
		if hero.position.distance_to(loot[id])<=get_parent().tuning["Pickup radius"] and (SCROLLS.has(item) or stacks.accepts(slots,item)):
			for radius in [13,10]:
				draw_circle(p,radius,Color(1,1,1,0.055+0.015*sin(hero.time*6)))
			icon(self,item,p,angle,true)
		icon(self,item,p,angle)
		if item in WEAPONS:
			var glint := fmod(hero.time,2.0)
			if glint < 0.42:
				var shine := p+Vector2(1,-8*glint/0.42).rotated(angle)
				draw_line(shine-Vector2.RIGHT*2,shine+Vector2.RIGHT*2,Color.WHITE)
				draw_line(shine-Vector2.UP*2,shine+Vector2.UP*2,Color.WHITE)
	if swing>0:
		draw_attack()
	for puff in puffs:
		var fade = puff[1]/0.22
		var ice = puff.size()>2 and puff[2]=="ice"
		for i in 9:
			var pos = puff[0]+Vector2.RIGHT.rotated(i*TAU/9)*(3+9*(1-fade))
			draw_rect(Rect2(pos.round(),Vector2(3,3)),Color(0.55,0.94,1,fade) if ice else Color(1,0.65,0.29,fade))
	for shot in shots:
		var p: Vector2 = shot[0]
		if shot[2]=="ice":
			draw_circle(p,10,Color("59deff55"))
			draw_line(p-shot[1]*17,p,Color("58bfff"),3)
			draw_colored_polygon(PackedVector2Array([p+shot[1]*8,p+shot[1].orthogonal()*4,p-shot[1]*6,p-shot[1].orthogonal()*4]),Color("cbffff"))
			continue
		for i in range(12,0,-1):
			var tail: Vector2 = p-shot[1]*i*1.7+shot[1].orthogonal()*sin(hero.time*30+i)*2
			draw_circle(tail.round(),maxf(1,5-i*0.34),Color("f15927"))
		draw_circle(p,12,Color("ff7d2833"))
		draw_circle(p,6,Color("ff6320"))
		draw_circle(p,4,Color("ffca38"))
		draw_circle(p,2,Color("fffee1"))
	if smoke>0:
		var age := 1.0-smoke/FIZZLE_DURATION
		for i in 9:
			var offset := Vector2.UP.rotated(i*TAU/9)*(6+16*(1-pow(1-age,3)))
			offset.y -= age*age*12
			draw_circle((smoke_origin+offset).round(),3.5-age*2,Color(0.85,0.86,0.94,0.85*(1-age)))

# All carried props use this two-pass renderer.
func draw_held(canvas,face,behind):
	for slot in [4,5]:
		var hidden: bool = face in [5,6,7] or (face in [0,4] and slot==5)
		if hidden!=behind:
			continue
		if consumable(slots[slot]):
			icon(canvas,slots[slot],hero.hand_position(slot).round())
			continue
		if slots[slot] not in WEAPONS:
			continue
		var pose := held_pose(slot)
		var grip: Vector2 = pose.origin-hero.position
		var angle := pose.get_rotation()
		if swing > 0 and armed and slot==active_hand:
			var progress := 1.0-swing/duration
			var phase := sweep_phase(progress)
			var rest := angle
			var drive = smoothstep(0.08,0.35,progress)*(1-smoothstep(0.46,0.96,progress))
			var shoulder = Vector2(signf(grip.x)*5,-5)
			grip += heading*(8*drive-2*sin(progress*PI*2))+heading.orthogonal()*lerpf(-6,6,phase)*drive
			var elbow = shoulder.lerp(grip,0.52)+Vector2(signf(shoulder.x)*3,2)*(1-drive)
			var arm = PackedVector2Array([shoulder,elbow,grip])
			canvas.draw_polyline(arm,Color("100f1a"),5)
			canvas.draw_polyline(arm,Color("d7cebb"),3)
			canvas.draw_line(elbow,grip,Color("afa599"),2)
			var cut := heading.angle()+PI/2+lerpf(-spread,spread,1-phase if weapon=="Saber" else phase)
			angle = lerp_angle(cut,rest,smoothstep(0.7,1,progress))
			if weapon in ["Rapier","Foil"]:
				angle = lerp_angle(heading.angle()+PI/2,rest,smoothstep(0.75,1,progress))
				var old := grip
				grip += heading*12*smoothstep(0.1,0.35,progress)*(1-smoothstep(0.38,0.75,progress))
				canvas.draw_line(old,grip,Color("211726"),5)
				canvas.draw_line(old,grip,Color("eecba4"),3)
			else:
				for i in 13:
					var ray := Vector2.UP.rotated(angle-i*0.055*(-1 if weapon=="Saber" else 1))
					var tint := Color("8adfff") if weapon=="Frostbrand" else Color("fff3db")
					canvas.draw_line(grip+ray*13,grip+ray*16,Color(tint,(0.8-i*0.06)*(1-smoothstep(0.6,0.95,progress))),2.5 if weapon=="Axe" else 1.5)
		var handle = 6.0 if slots[slot]==SWORD else 7.5
		icon(canvas,slots[slot],grip-Vector2(0.5,handle).rotated(angle),angle,false,true)
		canvas.draw_rect(Rect2(grip.round()-Vector2.ONE,Vector2(2,2)),Color("855b42"))
