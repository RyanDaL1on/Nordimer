extends Node2D

const SWORD = "Iron sword"
const SCROLL = "Fireball scroll"
const COLORS = {"#":"141221","w":"fffbe3","s":"b0dded","b":"6282a7","g":"ffc961","d":"96532b","r":"cc4626","p":"f2d092"}
const BLADE = [
	"....#....","...#w#...","...#ws#..","...#ws#..","...#ws#..","...#ws#..",
	"...#ws#..","...#ws#..","...#sb#..","...#sb#..","...#sb#..","...#sb#..",
	"#..#sb#.#","#ggggggg#",".##grg##.","...#d#...","...#d#...","...#g#...","....#...."]
const PAPER = [
	".##########.","#gwwwwwwwpg#","#dggggggggd#",".#pwwwwwgp#.",".#pdddddgp#.",
	".#pwwwrwgp#.",".#pwrrrwgp#.",".#prrgrrgp#.",".#pwrgrwgp#.",".#pwwwwwgp#.",
	"#gggggggggd#","#pwwwwwwppd#",".##########."]
var loot := {SWORD:Vector2(-64,12), SCROLL:Vector2(67,-14)}
var slots := ["","","","","","","","",""]
const EQUIPMENT = ["Helmet","Chest plate","Leggings","Boots"]
var memory := ["","",""]
var opened := false
var casting := false
var typed := ""
var near := ""
var message := ""
var timer := 0.0
var swing := 0.0
var smoke := 0.0
var shots := []
var hud := preload("res://inventory.gd").new()
@onready var hero = get_parent().hero

func _ready():
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.gear = self
	layer.add_child(hud)

func tell(note):
	message = note
	timer = 2.0

func closest():
	near = ""
	var best := 29.0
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
		tell("Pockets full")
		return
	slots[pocket] = near
	loot.erase(near)
	if near == SCROLL:
		memory[0] = "Fireball"
		tell("Fireball memorized    /    F to cast")
	else:
		tell("Iron sword    /    I to equip")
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
					smoke = 0.45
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
				else:
					tell("Find the Fireball scroll first")
	if not opened and not casting and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		if slots[4] == SWORD or slots[5] == SWORD:
			if swing <= 0:
				swing = 0.32
		else:
			tell("Equip a sword in either hand")
	return opened or casting

func _process(dt):
	if not opened:
		timer -= dt
		smoke = maxf(0,smoke-dt)
		swing = maxf(0,swing-dt)
		closest()
		for i in range(shots.size()-1,-1,-1):
			shots[i][0] += shots[i][1]*235*dt
			if not Rect2(-342,-210,684,420).has_point(shots[i][0]):
				shots.remove_at(i)
	queue_redraw()
	hud.queue_redraw()

func icon(canvas,item,p,angle=0.0,outline=false):
	var rows = BLADE if item == SWORD else PAPER
	canvas.draw_set_transform(p.round(),angle)
	for y in rows.size():
		for x in rows[y].length():
			var c = rows[y][x]
			if c != ".":
				var pixel := Vector2(x-4,y-9) if item == SWORD else Vector2(x-6,y-6)
				if outline:
					canvas.draw_rect(Rect2(pixel-Vector2.ONE,Vector2(3,3)),Color.WHITE)
				else:
					canvas.draw_rect(Rect2(pixel,Vector2.ONE),Color(COLORS[c]))
	canvas.draw_set_transform(Vector2.ZERO)

func held_pose(slot: int) -> Transform2D:
	return Transform2D(hero.aim.angle()+PI/2,hero.position+hero.hand_position(slot))

func _draw():
	for item in loot:
		var p: Vector2 = loot[item]
		var angle := 0.72 if item == SWORD else -0.2
		draw_rect(Rect2(p+Vector2(-8,7),Vector2(16,3)),Color("10132988"))
		p.y += round(sin(hero.time*3))
		if near == item:
			for radius in [19,15,11]:
				draw_circle(p,radius,Color(1,1,1,0.1+0.04*sin(hero.time*6)))
			icon(self,item,p,angle,true)
		icon(self,item,p,angle)
		if item == SCROLL:
			draw_rect(Rect2(p+Vector2(-21,-23),Vector2(42,12)),Color("121321ce"))
			draw_string(ThemeDB.fallback_font,p+Vector2(-21,-14),"Fireball",HORIZONTAL_ALIGNMENT_CENTER,42,9,Color("ffda87"))
		else:
			var glint := fmod(hero.time,2.0)
			if glint < 0.42:
				var shine := p+Vector2(1,-8*glint/0.42).rotated(angle)
				draw_line(shine-Vector2.RIGHT*2,shine+Vector2.RIGHT*2,Color.WHITE)
				draw_line(shine-Vector2.UP*2,shine+Vector2.UP*2,Color.WHITE)
	for slot in [4,5]:
		if slots[slot] != SWORD:
			continue
		var side := -1 if slot == 4 else 1
		var pose := held_pose(slot)
		var grip := pose.origin
		var angle := pose.get_rotation()
		if swing > 0:
			var progress := 1.0-swing/0.32
			angle += side*1.35*sin(TAU*progress)
			for i in 13:
				var ray := Vector2.UP.rotated(angle+side*i*0.055)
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
		for i in 9:
			draw_circle(hero.position+Vector2.UP.rotated(i*TAU/9)*(1-smoke*2)*19,3,Color(0.85,0.86,0.94,smoke*2))
