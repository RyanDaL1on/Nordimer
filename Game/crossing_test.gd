extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var bridge = f.terrain.bridge
	f.hero.position = bridge+Vector2(75,-13)
	var use = InputEventKey.new()
	use.keycode = KEY_E
	use.pressed = true
	f._input(use)
	assert(not f.terrain.restored)
	f.brood.slain = true
	f._input(use)
	assert(f.terrain.restored)
	var stop = f.travel(f.hero.position,Vector2(400,0))
	assert(stop.x>bridge.x+f.terrain.span and stop.x<bridge.x+f.terrain.span+28)
	f.hero.position = stop
	var data = f.snapshot()
	f.terrain.restored = false
	f.resume_game(data)
	assert(f.terrain.restored and f.valid(f.hero.position))
	for route in preload("res://pilgrim.gd").ROUTES:
		for i in range(1,route.size()):
			var p = route[i-1]
			while p.distance_to(route[i])>8:
				assert(f.valid(p-f.FEET),str(p))
				p = p.move_toward(route[i],8)
	print("PASS crossing, checkpoint persistence and pilgrim roads")
	quit()
