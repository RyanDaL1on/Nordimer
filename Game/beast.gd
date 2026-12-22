extends "res://tar.gd"

const NAMES = ["Grey wolf","Bog leech"]
const PACK = [Vector2(-1230,-1730),Vector2(-1920,-2810),Vector2(750,-3190)]
const BOG = [Vector2(-680,974),Vector2(798,1230),Vector2(-260,560)]
const WOLF = [
	"..................#....#.....",
	".................#i#..#h#....",
	"..............###ii###hi#....",
	"............##hiisihhhhi#....",
	".....#######hhiihhhffhhih#...",
	"#...#hhhiiiiihhhffffrriii###.",
	"##.#hhhhhhhhhhhffffffhttttt##",
	"#h#hhffffhhhhhffhhffff#ttt##.",
	".#hhfffffffffffhhiihhf#......",
	"..#ffhhfffffffhhhiihh#.......",
	"...#fhhiihhhhhhffhih#........",
	"....#hhh#######ffhh#.........",
	"....#fh#.......#ff#.........."]
const LEECH = [
	"...............######...",
	".............##iihhhh#..",
	"............#ihhtttthh#.",
	"...........#ihht#ff#th#.",
	"..........#ihfhtfrrfth#.",
	".....#####hhffht#ff#th#.",
	"...##ihihihfffhhtttth#..",
	".##hhfhfhfffffhhhhh##...",
	"#hhhhfffffffff#####.....",
	".#############.........."]
var kind := 0
var target_point := Vector2.ZERO
var home := Vector2.ZERO

static func spawn(field,p,index):
	var actor = new()
	actor.kind = index
	actor.hp = 3 if index==0 else 2
	actor.world = field
	actor.position = field.travel(p,Vector2.ZERO)
	actor.home = actor.position
	field.add_child(actor)
	field.dogs.append(actor)
	return actor

func hit(amount):
	if hp<=0:
		return
	super.hit(amount)
	if hp==0:
		flash = 0.48
		world.lab.serial += 1
		world.gear.loot["Fang|wild"+str(world.lab.serial)] = position
		world.gear.queue_redraw()

func tick(dt):
	queue_redraw()
	phase += dt
	if hp<=0:
		flash -= dt
		if flash<=0:
			queue_free()
		return
	if frozen>0:
		frozen = maxf(0,frozen-dt)
		modulate = Color("80deff") if frozen>0 else Color.WHITE
		return
	flash = maxf(0,flash-dt)
	clock += dt
	stepping = false
	if clock<0:
		return
	var offset = world.hero.position-position
	if attacking:
		var windup = 0.52 if kind==0 else 0.78
		if clock<windup:
			return
		var next = position.move_toward(target_point,dt*(254 if kind==0 else 155))
		position = world.travel(position,next-position)
		if position.distance_to(world.hero.position)<14:
			world.spear_hit(facing)
			attacking = false
		if position.distance_to(target_point)<2 or clock>windup+0.38:
			attacking = false
		if not attacking:
			clock = -0.94 if kind==0 else -1.3
		return
	var leash = 176 if kind==0 else 66
	if offset.length()>leash or home.distance_to(world.hero.position)>leash:
		if position.distance_to(home)>3:
			position = world.travel(position,position.direction_to(home)*dt*29)
			stepping = true
		return
	facing = offset.normalized()
	if offset.length()<(69 if kind==0 else 49) and clear_line(position,world.hero.position):
		target_point = world.hero.position
		attacking = true
		clock = 0
	elif kind==0:
		stepping = true
		var flank = facing.rotated(0.48 if sin(phase)>0 else -0.48)
		position = world.travel(position,flank*dt*52)

func _draw():
	draw_rect(Rect2(-11,10,23,3),Color("0c151b99"))
	var crouch = attacking and clock<(0.52 if kind==0 else 0.78)
	var sy = clampf(flash/0.48,0,1) if hp<=0 else (0.78 if crouch else 1.0)
	var bob = roundi(sin(phase*(14 if stepping else 3)))
	draw_set_transform(Vector2(0,12),0,Vector2(-1 if facing.x<0 else 1,sy))
	if kind==0:
		for j in 4:
			var stride = roundi(sin(phase*15+j*PI)*3) if stepping else 0
			var x = [-10,-7,4,7][j]
			draw_line(Vector2(x,-9),Vector2(x+stride,-1),Color("171621"),3)
			draw_rect(Rect2(x+stride,-2,3,2),Color("69545a"))
		pixels(self,WOLF,Vector2(-14,-19+bob),flash>0)
	else:
		pixels(self,LEECH,Vector2(-12,-11+bob),flash>0)
		for j in 3:
			draw_rect(Rect2(-11+j*6,-2,7,1),Color("678689"))
	if crouch:
		draw_rect(Rect2(7,-14 if kind==0 else -8,4,2),Color("ffb665"))
		draw_set_transform(Vector2.ZERO)
		draw_dashed_line(Vector2.ZERO,target_point-position,Color("f3ac6688"),1,3)
