extends "res://tar.gd"

var burst := 0.0
var rest := 0.0
var turn := 0.0
var home := Vector2.ZERO
var rng := RandomNumberGenerator.new()

func _init():
	hp = 2

func _ready():
	home = position
	rng.randomize()

func hit(amount):
	if hp<=0:
		return
	super.hit(amount)
	turn = 0
	if hp==0:
		world.lab.serial += 1
		world.gear.loot[world.gear.MEAT+"|"+str(world.lab.serial)] = position

func tick(dt):
	flash = maxf(0,flash-dt)
	if hp<=0:
		if flash<=0:
			queue_free()
		return
	if frozen>0:
		frozen = maxf(0,frozen-dt)
		modulate = Color("72dcff") if frozen>0 else Color.WHITE
		return
	var away: Vector2 = position-world.hero.position
	if away.length()>520:
		return
	breath += dt*3
	turn -= dt
	rest -= dt
	burst -= dt
	pursuit = maxf(0,pursuit-dt)
	if away.length()<65:
		if pursuit<=0:
			turn = 0
		pursuit = maxf(pursuit,1.2)
	if turn<=0:
		turn = rng.randf_range(0.6,1.6)
		stepping = rng.randf()>0.35
		facing = Vector2.RIGHT.rotated(rng.randf_range(0,TAU))
		if position.distance_to(home)>100:
			facing = position.direction_to(home)
		if pursuit>0:
			stepping = true
			facing = away.normalized().rotated(rng.randf_range(-0.55,0.55)) if away.length()>1 else Vector2.LEFT
	if pursuit>0 and not stepping:
		turn = 0
	if stepping and flash<=0:
		var old := position
		if pursuit>0 and rest<=0:
			burst = 0.28
			rest = rng.randf_range(3.5,5.0)
		var stride: float = (88 if burst>0 else (56 if pursuit>0 else 20))*dt
		position = world.travel(old,facing*stride)
		if old.distance_to(position)<stride*0.4:
			facing = facing.rotated(1.57)
		phase += stride*0.23
	queue_redraw()

static func head(canvas,p,sgn):
	canvas.draw_set_transform(p,0,Vector2(sgn,1))
	for x in [-3,1]:
		canvas.draw_polyline(PackedVector2Array([Vector2(x,-1),Vector2(x-3,-6),Vector2(x-3,-10)]),Color("efc589"),1)
		canvas.draw_line(Vector2(x-3,-6),Vector2(x-6,-8),Color("efc589"))
	canvas.draw_rect(Rect2(-7,-5,4,3),Color("c58750"))
	canvas.draw_rect(Rect2(-5,-3,10,6),Color("321f23"))
	canvas.draw_rect(Rect2(-4,-2,8,6),Color("ae633b"))
	canvas.draw_rect(Rect2(-3,-2,7,2),Color("dc9953"))
	canvas.draw_rect(Rect2(1,1,7,4),Color("75402b"))
	canvas.draw_rect(Rect2(1,3,6,2),Color("ffdc9d"))
	canvas.draw_rect(Rect2(6,1,3,2),Color("211a25"))
	canvas.draw_rect(Rect2(-2,-4,6,1),Color("d78b4e"))
	canvas.draw_rect(Rect2(-1,0,2,2),Color("efb676"))
	canvas.draw_rect(Rect2(1,-1,2,2),Color("181420"))
	canvas.draw_rect(Rect2(1,-1,0.65,0.65),Color("ffe8be"))
	for side in [-1,1]:
		var antler = Vector2(side*2,-4)
		for j in 4:
			var next = antler+Vector2(-1,-2)
			canvas.draw_line(antler,next,Color("c9ab88"),0.75)
			if j%2:
				canvas.draw_line(antler,antler+Vector2(1,-2),Color("ead2a4"),0.65)
			antler = next
	canvas.draw_set_transform(Vector2.ZERO)

func _draw():
	var s := -1 if facing.x<0 else 1
	var bob := roundi(abs(sin(phase))*3) if stepping else roundi(sin(breath))
	draw_rect(Rect2(-12,11,24,4),Color("10132988"))
	draw_set_transform(Vector2.ZERO,0,Vector2(s,1))
	for i in 4:
		var x := (-9 if i<2 else 4)+int(i%2)*4
		var step := roundi(sin(phase+(i%2+i/2)*PI)*5) if stepping else 0
		var hoof := Vector2(x+step+(1 if i%2 else -1),12-maxf(0,step)*0.7)
		draw_polyline(PackedVector2Array([Vector2(x,1-bob),Vector2(x+(-2 if i<2 else 1)+step*0.4,7-bob),hoof]),Color("67372b" if i%2 else "bd7445"),2)
		draw_rect(Rect2(hoof,Vector2(3,2)),Color("241928"))
	draw_line(Vector2(-9,-3-bob),Vector2(-14,-7-bob),Color("fce1bf"),3)
	draw_rect(Rect2(-10,-5-bob,20,7),Color("40222a"))
	draw_rect(Rect2(-8,-6-bob,16,10),Color("40222a"))
	draw_rect(Rect2(-9,-5-bob,18,8),Color("ac5932"))
	draw_rect(Rect2(-7,-6-bob,14,3),Color("d78644"))
	draw_rect(Rect2(-6,-7-bob,6,1),Color("e39a5c"))
	draw_rect(Rect2(-9,-2-bob,4,6),Color("8a442a"))
	draw_rect(Rect2(-6,1-bob,12,2),Color("f2c48d"))
	for j in 24:
		var p = Vector2(-8+(j*13)%16,-5+(j*3)%7-bob)
		draw_line(p,p+Vector2(-1,0.5),Color("efb468" if j%2==0 else "874124"),0.5)
	for x in [-7,-4,0,4]:
		draw_rect(Rect2(x,-4+x%2-bob,2,1),Color("ffd68d"))
	draw_line(Vector2(6,-bob),Vector2(10,-9-bob),Color("a95c33"),6)
	draw_line(Vector2(9,-bob),Vector2(12,-8-bob),Color("f7c98e"),2)
	head(self,Vector2(11*s,-10-bob),s)
	self_modulate = Color("ff5555") if flash>0 else Color.WHITE
