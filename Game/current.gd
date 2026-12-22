extends Node2D

var seconds := 0.0
var sections := []

func _process(dt):
	seconds += dt
	if seconds>600:
		seconds -= 600
	queue_redraw()

func _draw():
	var camera := get_viewport().get_camera_2d()
	if not camera:
		return
	var half := Vector2(240,135)/camera.zoom+Vector2(20,20)
	var view := Rect2(camera.position-half,half*2)
	var hero = get_parent().get_parent().get("hero")
	if not hero:
		return
	var extent = Vector2(480,270)/1.15
	view = view.intersection(Rect2(hero.position-extent,extent*2))
	for section in sections:
		if not view.intersects(section[0]):
			continue
		for streak in section[1]:
			var age := fposmod(seconds*streak[2]+streak[3],1.0)
			var p: Vector2 = streak[0].lerp(streak[1],age)
			if not view.has_point(p):
				continue
			var color := Color(0.57,0.92,1.0,sin(age*PI)*0.55)
			draw_line(p.round(),(p-(streak[1]-streak[0])*0.15).round(),color)
			draw_rect(Rect2(p.round()+Vector2(2,3),Vector2(4,1)),color)
			if streak[3]<0.25:
				for j in 3:
					var ripple = p+Vector2(sin(age*TAU+j)*3,2*j)
					draw_line(ripple,ripple+Vector2(5-j,0),Color(0.56,0.77,0.86,0.35*sin(PI*age)),0.5)
