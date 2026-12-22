extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	root.transparent_bg = true
	root.content_scale_size = Vector2i(480,270)
	root.size = Vector2i(960,540)
	var hero = preload("res://hero.gd")
	for row in 8:
		for frame in 11:
			var actor = hero.new()
			actor.position = Vector2(16+32*frame,16+32*row)
			actor.helmet = frame == 9
			if actor.helmet:
				actor.position.y += 1
			actor.aim = Vector2.RIGHT.rotated(row*TAU/8)
			actor.travel = actor.aim
			actor.moving = frame < 8
			actor.phase = frame*TAU/8
			if frame==10:
				actor.punch = 0.4
				actor.punch_dir = actor.aim
			actor.show_indicator = false
			root.add_child(actor)
	await process_frame
	await RenderingServer.frame_post_draw
	var sheet := root.get_texture().get_image().get_region(Rect2i(0,0,512,512))
	sheet.save_png(preload("res://preview_path.gd").path("Walk"))
	save_poses(256,"Idle")
	save_poses(288,"Helmet")
	save_poses(320,"Punch")
	quit()

func save_poses(x: int, title: String):
	var idle := root.get_texture().get_image().get_region(Rect2i(x*2,0,64,512))
	var poses := Image.create_empty(512,64,false,idle.get_format())
	for i in 8:
		poses.blit_rect(idle,Rect2i(0,64*i,64,64),Vector2i(64*i,0))
	poses.resize(1024,128,Image.INTERPOLATE_NEAREST)
	poses.save_png(preload("res://preview_path.gd").path(title))
