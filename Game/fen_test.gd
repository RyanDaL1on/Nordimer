extends SceneTree
var f

func _initialize():
	run.call_deferred()

func use():
	var key = InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_E
	f._input(key)

func converse():
	f.hero.position = Vector2(0,7)
	f.hero.aim = Vector2.UP
	use()
	assert(f.panel.visible and f.panel.mode=="Morwen")

func confirm():
	var e = InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.position = f.fen.BUTTON.get_center()
	e.pressed = true
	f._input(e)
	assert(not f.panel.visible)

func snap(title,p):
	if "--preview" in OS.get_cmdline_user_args():
		f.camera.position = p
		f.camera.force_update_scroll()
		f.hero.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
		var image = root.get_texture().get_image()
		if title in ["Characters/FenParty","Characters/Longbow"]:
			var mid = image.get_size()/2
			image = image.get_region(Rect2i(mid-Vector2i(191,74),Vector2i(382,148)))
			image.resize(764,296,Image.INTERPOLATE_NEAREST)
		image.save_png("res://../Images/"+title+".png")

func visit():
	f.hero.position = f.fen.DOOR+Vector2(20,-13)
	f.hero.aim = Vector2.LEFT
	use()
	assert(f.hut.opened)
	f.advance(0.24,Vector2.LEFT,false,false)
	assert(f.inside and f.room_id==9)

func run():
	f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var fen = f.fen
	for tree in f.trees:
		assert(not fen.within(tree.position))
	for lily in fen.LILIES:
		assert(fen.within(lily))
	for bank in f.terrain.river:
		assert(not fen.within(bank))
	var legacy = f.snapshot()
	legacy.erase("fen")
	legacy.erase("fen_boundary")
	legacy.trees.append(fen.DOOR)
	legacy.position = fen.DOOR-Vector2(15,13)
	f.resume_game(legacy)
	assert(f.valid(f.hero.position) and f.hero.position.distance_to(fen.DOOR)<50)
	var p = f.travel(Vector2.ZERO,Vector2(0,260))
	assert(p.y==260)
	p = f.travel(p,Vector2(42,0))
	assert(f.travel(p,Vector2(0,132)).is_equal_approx(Vector2(42,392)))
	f.hero.position = fen.DOOR+Vector2(48,12)
	f.hero.aim = Vector2.DOWN
	await snap("World/Fen",fen.DOOR+Vector2(-25,-43))
	visit()
	await snap("Homes/Morwen",Vector2.ZERO)
	converse()
	await snap("Interface/Lilies",Vector2.ZERO)
	confirm()
	assert(fen.stage==1)
	f.hero.position = Vector2(0,57)
	f.advance(0.15,Vector2.DOWN,false,false)
	assert(not f.inside)
	for task in 2:
		for point in fen.TASKS[task]:
			f.hero.position = point+Vector2(0,21)
			assert(f.valid(f.hero.position) and f.travel(f.hero.position,Vector2.ZERO)==f.hero.position)
			f.hero.aim = Vector2.UP
			var n = fen.found.size()
			use()
			use()
			assert(fen.found.size()==n+1)
			f.resume_game(f.snapshot().duplicate(true))
			assert(fen.found.size()==n+1)
		visit()
		f.resume_game(f.snapshot().duplicate(true))
		assert(f.inside and f.room_id==9)
		f.gear.slots[8]="Coin"
		f.gear.slots[7]="Coin"
		f.gear.slots[6]="Coin"
		converse()
		confirm()
		assert(fen.found.size()==3)
		f.gear.slots[6]=""
		converse()
		confirm()
		assert(f.gear.slots[6]==fen.GIFTS[task])
		f.gear.transfer(6,4+task)
		assert(f.gear.slots[4+task]==fen.GIFTS[task])
		if task==0:
			converse()
			confirm()
			f.change_room(false)
	assert(fen.stage==4)
	fen.talk()
	assert(f.gear.slots.count("Foil")==1 and f.gear.slots.count("Axe")==1)
	f.gear.attack(4)
	assert(f.gear.reach==52)
	f.change_room(false)
	f.hero.position = Vector2(0,95)
	f.hero.aim = Vector2.DOWN
	f.gear.slots[4]=""
	f.gear.slots[5]=""
	f.hero.moving = false
	f.spawn_watch(Vector2(-28,95))
	f.spawn_tar(Vector2(36,95))
	f.sort_actors()
	await snap("Characters/FenParty",Vector2(0,95))
	var archer = f.spawn_watch(Vector2(54,155),true)
	archer.facing = Vector2.LEFT
	archer.attacking = true
	archer.clock = 0.51
	await snap("Characters/Longbow",Vector2(54,155))
	print("PASS swamp approach, migration, witch, both quests, reloads, full pockets and weapons")
	quit()
