extends "res://tar.gd"

var art := preload("res://skeleton_art.gd").new()

func _ready():
	art.position.y = 13
	add_child(art)

func impact():
	var offset: Vector2 = world.hero.position-origin
	if offset.length()<=38 and (offset.is_zero_approx() or absf(facing.angle_to(offset))<0.87) and clear_line(origin,world.hero.position):
		world.spear_hit(facing)

func _draw():
	var flip = -1 if facing.x>0 else 1
	art.scale.x = flip
	art.step = roundi(sin(phase)*3) if stepping else 0
	art.modulate = Color("ff5948") if flash>0 else Color.WHITE
	art.direction = facing*Vector2(flip,1)
	art.swing = smoothstep(0.51,0.85,clock) if attacking and clock<0.95 else -1.0
	art.queue_redraw()
