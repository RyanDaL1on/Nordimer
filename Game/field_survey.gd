extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var field = preload("res://campaign.gd").new()
	root.add_child(field)
	field.set_physics_process(false)
	var locations = {"Home":Vector2.ZERO,"Village":field.terrain.TOWN,"Marsh":Vector2(0,500),"Northwest":field.wilds.SITES[0],"Blue":field.CRYPT.GATE+Vector2(0,73)}
	for title in locations:
		field.hero.position = locations[title]
		field.camera.position = field.hero.position
		field.camera.force_update_scroll()
		field._process(0.01)
		for i in 8:
			await RenderingServer.frame_post_draw
		var t = Time.get_ticks_msec()
		for i in 120:
			await RenderingServer.frame_post_draw
		print(title," 120 frames ms ",Time.get_ticks_msec()-t," static MB ",OS.get_static_memory_usage()/1048576)
		var im = root.get_texture().get_image()
		im.resize(480,270)
		im.save_png("res://../Images/World/Survey"+title+".png")
	quit()
