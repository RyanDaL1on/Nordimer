extends "res://tar.gd"

const ART = preload("res://gothic.gd")

func impact():
	var offset: Vector2 = world.hero.position-origin
	if offset.length()<=38 and (offset.is_zero_approx() or absf(facing.angle_to(offset))<0.87) and clear_line(origin,world.hero.position):
		world.spear_hit(facing,2)

func swinging():
	return attacking and clock>=0.5 and clock<=0.86

func blocks(source):
	return not swinging() and facing.dot((source-position).normalized())>0.5

func _draw():
	var flip = -1 if facing.x>0 else 1
	var step = sin(phase)*2 if stepping else 0
	var bob = absf(step)*0.4 if stepping else sin(breath)*0.4
	var tint = Color("ff5948") if flash>0 else Color.WHITE
	draw_rect(Rect2(-10,12,20,3),Color("09091599"))
	draw_set_transform(Vector2.ZERO,0,Vector2(flip,1))
	ART.stride(self,"Gothic-Watchman",step,bob,tint)
	draw_set_transform(Vector2.ZERO)
	var shield = Vector2(8*flip,6) if swinging() else Vector2(5*flip+facing.x*2,1+facing.y*3)
	ART.layer(self,"shield",shield.round()+Vector2(0,bob),tint)
	draw_set_transform(Vector2.ZERO,0,Vector2(flip,1))
	if not attacking:
		ART.layer(self,"blade",Vector2(0,bob),tint)
	else:
		var dir = facing*Vector2(flip,1)
		var ray = dir.rotated(lerpf(-1.25,1.25,smoothstep(0.5,0.86,clock)))
		var palm = Vector2(-5,-2)+ray*7
		draw_line(Vector2(-5,-6),palm,Color("d6bd99"),2)
		draw_line(palm,palm+ray*23,Color("596374"),3)
		draw_line(palm,palm+ray*23,Color("e0ebe7"))
		draw_line(palm-ray.orthogonal()*4,palm+ray.orthogonal()*4,Color("be9357"),2)
