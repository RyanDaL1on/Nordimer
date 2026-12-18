extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	root.transparent_bg = true
	var hero = preload("res://hero.gd")
	for row in 8:
		for frame in 8:
			var actor = hero.new()
			actor.position = Vector2(16+32*frame,16+32*row)
			actor.aim = Vector2.RIGHT.rotated(row*TAU/8)
			actor.travel = actor.aim
			actor.moving = true
			actor.phase = frame*TAU/8
			actor.show_indicator = false
			root.add_child(actor)
	await process_frame
	await RenderingServer.frame_post_draw
	var sheet := root.get_texture().get_image().get_region(Rect2i(0,0,256,256))
	sheet.save_png("res://../Walk.png")
	quit()
