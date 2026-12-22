extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	var t = f.trails
	f.gear.slots.fill("Coin")
	for i in t.POINTS.size():
		f.hero.position = t.POINTS[i]+Vector2(0,5)
		assert(f.valid(f.hero.position),str(i))
		assert(t.interact())
		if t.DIALS.has(i):
			assert(t.interact())
	assert(t.steps==[6,6])
	if "--preview" in OS.get_cmdline_user_args():
		f.set_physics_process(false)
		for i in [5,11]:
			f.hero.position = t.POINTS[i]+Vector2(0,12)
			f.camera.position = t.POINTS[i]
			t.interact()
			await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://../Images/World/Wayfarer%d.png"%i)
	assert(f.gear.loot.has("Coin|trail1_2"))
	f.gear.loot.erase("Coin|trail1_2")
	f.resume_game(f.snapshot())
	assert(t.steps==[6,6])
	assert(t.interact() and not f.gear.loot.has("Coin|trail1_2"))
	for code in [KEY_J,KEY_ESCAPE]:
		var event = InputEventKey.new()
		event.pressed = true
		event.keycode = code
		f._input(event)
		assert(t.book==(code==KEY_J))
	print("Wayfarer trails passed")
	quit()
