extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var r = f.relics
	var data = f.snapshot()
	data.erase("reliquaries")
	for item in r.SCROLL.values():
		data.loot[item+"|trail"] = Vector2.ZERO
	f.resume_game(data)
	assert(f.gear.loot.is_empty())
	for id in [7,8]:
		f.change_room(true,id)
		for p in r.SPOTS[id]+r.POSTS[id]:
			assert(f.valid(p))
		var p = r.SPOTS[id][r.selected[id]]
		f.hero.position = p+Vector2(0,15) if f.valid(p+Vector2(0,15)) else p
		var save = f.snapshot()
		r.selected[id] = (r.selected[id]+1)%3
		f.resume_game(save)
		assert(r.SPOTS[id][r.selected[id]]==p)
		if "--preview" in OS.get_cmdline_user_args():
			f.gear.notice_time = 0
			f.camera.position = Vector2(-473,-257) if id==7 else Vector2(-459,0)
			f.camera.force_update_scroll()
			f._process(0.01)
			await process_frame
			await RenderingServer.frame_post_draw
			var im = root.get_texture().get_image()
			im.resize(480,270,Image.INTERPOLATE_NEAREST)
			im.save_png("res://../Images/Dungeons/Reliquary%d.png"%id)
		var key = InputEventKey.new()
		key.keycode = KEY_E
		key.pressed = true
		f._input(key)
		assert(f.gear.tome.has(f.gear.SCROLLS[r.SCROLL[id]]))
		f.change_room(false)
		f.change_room(true,id)
		assert(r.claimed and not r.interact(f))
		f.change_room(false)
	print("PASS guarded galleries, legacy roads, scroll discovery and persistence")
	quit()
