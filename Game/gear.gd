extends Node2D

const SWORD = "Iron sword"
const SCROLL = "Fireball scroll"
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
var slots := ["","","","","","","","",""]
const EQUIPMENT = [HELMET,"Chest plate","Leggings","Boots"]
var memory := ["","",""]
var opened := false
var casting := false
var typed := ""
var near := ""
var smoke_origin := Vector2.ZERO
var swing := 0.0
var duration := 0.32
var armed := false
var heading := Vector2.RIGHT
var reach := 0.0
var spread := 0.0
var resolved := false

func attack():
	if swing>0:
		return
	armed = slots[4]==SWORD or slots[5]==SWORD
	heading = hero.aim.normalized()
	reach = 42.0 if armed else 21.0
	spread = deg_to_rad(43 if armed else 32)
	duration = get_parent().tuning["Sword time (s)"] if armed else 0.24
	swing = duration
	resolved = false

func strike():
	resolved = true
	for dog in get_parent().dogs:
		var offset: Vector2 = dog.position-hero.position
		if offset.length()<=reach and (offset.is_zero_approx() or absf(heading.angle_to(offset))<=spread):
			dog.hit(2 if armed else 1)

func draw_attack():
	var progress := 1.0-swing/duration
	var start := heading.angle()-spread
	var finish := heading.angle()+spread
	var color := Color("b4efff") if armed else Color("ffd198")
	var points := PackedVector2Array([hero.position])
	for i in 25:
		points.append(hero.position+Vector2.from_angle(lerpf(start,finish,i/24.0))*reach)
	var fade := minf(1.0,swing/duration*3)
	draw_colored_polygon(points,Color(color,0.16*fade))
	draw_arc(hero.position,reach,start,finish,24,Color(color,0.8*fade),1)
	for i in [1,25]:
		draw_line(hero.position,points[i],Color(color,0.35*fade))
	if armed:
		var sweep := lerpf(start,finish,clampf(progress*1.65,0,1))
		draw_line(hero.position+Vector2.from_angle(sweep)*12,hero.position+Vector2.from_angle(sweep)*reach,Color(color,0.7*fade),2)
	else:
		var grip: Vector2 = hero.position+hero.hand_position(5)
		var fist := grip.lerp(hero.position+heading*18,sin(PI*progress))
		draw_line(grip,fist,Color("e3d6b4"),4)
		draw_rect(Rect2(fist.round()-Vector2(3,3),Vector2(6,6)),Color("291d23"))
		draw_rect(Rect2(fist.round()-Vector2(2,2),Vector2(4,4)),Color("ffbd89"))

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
	var best: float = get_parent().tuning["Pickup radius"]
	for item in loot:
		var distance: float = hero.position.distance_to(loot[item])
		if distance < best:
			best = distance
			near = item

func pickup():
	closest()
	if near == "":
		return
	var pocket := slots.find("",6)
	if pocket < 0:
		return
	slots[pocket] = near.get_slice("|",0)
	loot.erase(near)
	if slots[pocket] == SCROLL:
		memory[0] = "Fireball"
	closest()

func fits(item, index):
	if item == "" or index >= 6:
		return true
	return item == SWORD if index >= 4 else item == EQUIPMENT[index]

func transfer(a,b):
	if not fits(slots[a],b) or not fits(slots[b],a):
		return false
	var previous = slots[a]
	slots[a] = slots[b]
	slots[b] = previous
	hero.helmet = slots[0] == HELMET
	hero.queue_redraw()
	return true

func handle(event):
	if opened and (event is InputEventMouseButton or event is InputEventMouseMotion):
		hud.pointer(event)
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event.keycode if event.keycode else event.physical_keycode
		if casting:
			if key == KEY_ESCAPE:
				casting = false
			elif key == KEY_BACKSPACE:
				typed = typed.left(-1)
			elif key >= KEY_A and key <= KEY_Z:
				typed += String.chr(key).to_lower()
				if typed == "fireball":
					shots.append([hero.position+hero.aim*14,hero.aim])
					casting = false
				elif not "fireball".begins_with(typed):
					casting = false
					smoke_origin = hero.position
					smoke = FIZZLE_DURATION
					typed = ""
			return true
		if key == KEY_I or (opened and key == KEY_ESCAPE):
			opened = not opened
			hud.reset()
			return true
		if not opened:
			if key == KEY_E:
				pickup()
			if key == KEY_F:
				if memory.has("Fireball"):
					typed = ""
					casting = true
					hero.moving = false
	if not opened and not casting and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		attack()
	return opened or casting

func _process(dt):
	if not opened:
		smoke = maxf(0,smoke-dt)
		if swing>0 and not resolved and swing-dt<=duration*0.65:
			strike()
		swing = maxf(0,swing-dt)
		closest()
		for i in range(shots.size()-1,-1,-1):
			shots[i][0] += shots[i][1]*get_parent().tuning["Fireball speed"]*dt
			if not Rect2(-342,-210,684,420).has_point(shots[i][0]):
				shots.remove_at(i)
	queue_redraw()
	hud.queue_redraw()

func icon(canvas,item,p,angle=0.0,outline=false):
	var rows = BLADE if item == SWORD else PAPER
	if item == HELMET:
		rows = HERO.IRON + HERO.VISOR
		angle = 0.0
	canvas.draw_set_transform(p.round(),angle)
	for y in rows.size():
		for x in rows[y].length():
			var c = rows[y][x]
			if c != ".":
				var pixel := Vector2(x-4,y-9) if item == SWORD else Vector2(x-rows[y].length()*0.5,y-6)
				if outline:
					canvas.draw_rect(Rect2(pixel-Vector2.ONE,Vector2(3,3)),Color.WHITE)
				else:
					canvas.draw_rect(Rect2(pixel,Vector2.ONE),Color(COLORS[c]))
	canvas.draw_set_transform(Vector2.ZERO)

func held_pose(slot: int) -> Transform2D:
	return Transform2D(hero.aim.angle()+PI/2,hero.position+hero.hand_position(slot))

func _draw():
	for id in loot:
		var item: String = id.get_slice("|",0)
		var p: Vector2 = loot[id]
		var angle := 0.72 if item == SWORD else -0.2
		draw_rect(Rect2(p+Vector2(-8,7),Vector2(16,3)),Color("10132988"))
		p.y += round(sin(hero.time*3))
		if near == id:
			for radius in [19,15,11]:
				draw_circle(p,radius,Color(1,1,1,0.1+0.04*sin(hero.time*6)))
			icon(self,item,p,angle,true)
		icon(self,item,p,angle)
		if item == SWORD:
			var glint := fmod(hero.time,2.0)
			if glint < 0.42:
				var shine := p+Vector2(1,-8*glint/0.42).rotated(angle)
				draw_line(shine-Vector2.RIGHT*2,shine+Vector2.RIGHT*2,Color.WHITE)
				draw_line(shine-Vector2.UP*2,shine+Vector2.UP*2,Color.WHITE)
	if swing>0:
		draw_attack()
	for slot in [4,5]:
		if slots[slot] != SWORD:
			continue
		var pose := held_pose(slot)
		var grip := pose.origin
		var angle := pose.get_rotation()
		if swing > 0 and armed:
			var progress := 1.0-swing/duration
			angle = heading.angle()+PI/2+lerpf(-spread,spread,minf(1,progress*1.65))
			for i in 13:
				var ray := Vector2.UP.rotated(angle-i*0.055)
				draw_line(grip+ray*13,grip+ray*16,Color(0.7,0.95,1,0.8-i*0.06),1.5)
		icon(self,SWORD,grip-Vector2(0.5,7.5).rotated(angle),angle)
		draw_rect(Rect2(grip.round()-Vector2.ONE,Vector2(2,2)),Color("ffbd89"))
	for shot in shots:
		var p: Vector2 = shot[0]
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
