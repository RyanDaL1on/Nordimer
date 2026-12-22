extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	await process_frame
	if "--preview" in OS.get_cmdline_user_args():
		f.set_physics_process(false)
		for pair in [["FrostRoad",f.CRYPT.GATE+Vector2(0,44)],["AmberRoad",f.VAULT.GATE+Vector2(0,49)],["Span",f.terrain.bridge+Vector2(f.terrain.span/2,-13)],["Smith",Vector2(0,30)]]:
			if pair[0]=="Smith":
				f.change_room(true,2)
			f.terrain.restored = true
			f.hero.position = pair[1]
			f.camera.position = pair[1]
			f.camera.force_update_scroll()
			f._process(0.01)
			await process_frame
			await RenderingServer.frame_post_draw
			var im = root.get_texture().get_image()
			im.resize(480,270,Image.INTERPOLATE_NEAREST)
			im.save_png("res://../Images/World/"+pair[0]+".png")
	else:
		var t = Time.get_ticks_msec()
		for i in 120:
			await RenderingServer.frame_post_draw
			if i==60:
				var im = root.get_texture().get_image()
				im.resize(480,270)
				im.save_png("res://../Tools/survey.png")
		print("120 frames ms ",Time.get_ticks_msec()-t)
	quit()
