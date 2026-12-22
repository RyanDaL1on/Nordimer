extends "res://tar.gd"

func carries_bow():
	return true

func in_view(p):
	var screen = get_canvas_transform()*p
	return get_viewport_rect().grow(-22).has_point(screen)

func tick(dt):
	if leaving_cover(dt):
		return
	if hp<=0 or frozen>0:
		super.tick(dt)
		return
	breath += dt*4
	flash = maxf(0,flash-dt)
	clock += dt
	stepping = false
	var delta = world.hero.position-position
	if delta.length()<202 and in_view(position) and clear_line(position,world.hero.position):
		facing = delta.normalized()
		if not attacking and clock>=0 and flash<=0:
			attacking = true
			clock = 0
		if attacking and clock>=0.68:
			world.arrows.append([position+facing*12,facing,1.7])
			attacking = false
			clock = -1.25
	else:
		attacking = false
		if not patrol.is_empty():
			if position.distance_to(patrol[waypoint])<4:
				waypoint = (waypoint+1)%patrol.size()
			facing = position.direction_to(patrol[waypoint])
			stepping = true
			phase += dt*8
			position = world.travel(position,facing*24*dt)
	queue_redraw()
