extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var t = f.trails
	for i in range(6,9):
		f.gear.slots[i] = "Axe"
	for b in 2:
		f.hero.position = t.POINTS[b*6]+Vector2(0,5)
		assert(t.interact() and t.steps[b]==1)
		f.hero.position = t.POINTS[t.TARGETS[b]]+Vector2(0,5)
		assert(f.valid(f.hero.position))
		assert(t.interact() and t.steps[b]==1)
		f.resume_game(f.snapshot())
		var n = 0
		for dog in f.dogs:
			if dog.patrol.size()==1 and dog.position.distance_to(f.hero.position)<60:
				assert(f.valid(dog.position),str(dog.position))
				dog.hit(10)
				n += 1
		assert(n==2+b)
		assert(t.interact() and t.steps[b]==2)
		f.resume_game(f.snapshot())
		f.hero.position = t.POINTS[b*6]+Vector2(0,5)
		assert(t.interact() and t.steps[b]==6)
		var key = ["Crown|quest0","Foil|quest1"][b]
		assert(f.gear.loot.has(key))
		f.gear.loot.erase(key)
		assert(t.interact() and not f.gear.loot.has(key))
	assert(t.guards().is_empty())
	for code in [KEY_J,KEY_ESCAPE]:
		var event = InputEventKey.new()
		event.pressed = true
		event.keycode = code
		f._input(event)
		assert(t.book==(code==KEY_J))
	print("Wayfarer trails passed")
	quit()
