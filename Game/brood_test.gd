extends SceneTree

func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	f.hero.position = f.VALLEY.CAVE+Vector2(0,-34)
	f.advance(0.016,Vector2.UP,false,false)
	var b = f.brood
	assert(b.visible and f.room_id==10)
	assert(not f.valid(Vector2(0,-249)))
	f.hero.position = Vector2(0,-193)
	f.gear.heading = Vector2.UP
	f.gear.reach = 42
	f.gear.strike()
	assert(b.open and f.valid(Vector2(0,-249)))
	if "--preview" in OS.get_cmdline_user_args():
		f.hero.position = Vector2(0,-120)
		f.camera.position = f.hero.position
		f.camera.force_update_scroll()
		b.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../Images/Dungeons/Brood.png")
	var boss = b.spiders.back()
	f.hero.position = Vector2(0,-321)
	f.camera.position = f.hero.position
	f.camera.force_update_scroll()
	b.tick(f,1)
	b.tick(f,0.1)
	assert(boss.mode=="brace")
	assert(b.spell([boss.p,Vector2.UP,"ice"]))
	assert(boss.mode=="rest" and boss.frozen>0)
	b.damage(boss,8)
	b.tick(f,1.5)
	b.tick(f,0.6)
	b.tick(f,0.1)
	assert(boss.mode=="venom")
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../Images/Dungeons/BellWidow.png")
	b.tick(f,0.8)
	assert(b.pools.size()==1)
	b.pools.clear()
	boss.mode = "hunt"
	b.tick(f,0.01)
	assert(boss.mode=="ascend")
	var target = boss.aim
	f.hero.position.x += 48
	b.pools.clear()
	b.tick(f,1.3)
	assert(boss.mode=="rest" and boss.p==target and f.health==2)
	var before = f.capacity()
	for i in 3:
		assert(b.spell([boss.p,Vector2.UP,"fireball"]))
	assert(b.slain and f.capacity()==before+15)
	var save = f.snapshot().duplicate(true)
	f.change_room(false)
	assert(f.hollow.cleared and not f.inside)
	f.resume_game(save)
	assert(f.room_id==10 and b.slain and f.capacity()==before+15)
	f.change_room(false)
	b.slain = false
	f.change_room(true,10)
	f.health = 0
	f.respawn()
	assert(f.health==2 and not f.inside and f.hero.position==f.VALLEY.CAVE and f.valid(f.hero.position))
	print("Brood encounter passed")
	quit()
