extends SceneTree
func _initialize():
	run.call_deferred()

func snap(f,label):
	if "--preview" in OS.get_cmdline_user_args():
		f.camera.position = f.hero.position
		f.camera.force_update_scroll()
		f._process(0.01)
		await process_frame
		await RenderingServer.frame_post_draw
		var im = root.get_texture().get_image()
		im.resize(480,270,Image.INTERPOLATE_NEAREST)
		im.save_png("res://../Images/World/"+label+".png")

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var data = f.snapshot()
	data.erase("deep_fen")
	var delta = Vector2(331,225)-f.sites.CAMPS[0]
	var moved = 0
	for entry in data.dogs:
		if entry.size()>5 and entry[4].size()==4 and entry[4][0].distance_to(f.sites.CAMPS[0])<55:
			entry[0] += delta
			for j in 4:
				entry[4][j] += delta
			moved += 1
	assert(moved==2)
	f.resume_game(data)
	assert(f.snapshot().dogs.filter(func(e):return e[0].distance_to(f.sites.CAMPS[0])<55).size()==2)
	var scenes = {"Fen":f.fen.DOOR+Vector2(48,12),"Planks":Vector2(-74,525),"Turnoff":Vector2(1008,-684)}
	for place in scenes:
		f.hero.position = scenes[place]
		await snap(f,place)
	f.change_room(true,4)
	var slots = f.gear.slots
	var stacks = f.gear.stacks
	slots[6] = "Coin"
	f.parish.speak(f)
	assert(f.parish.buy(f,KEY_1) and slots[6]=="Bread slice")
	f.change_room(false)
	f.change_room(true,5)
	slots[6] = "Ruby"
	slots[7] = "Bone"
	slots[8] = ""
	f.parish.speak(f)
	await snap(f,"Eda")
	f.activities.use()
	assert(f.activities.choices==[6])
	f.activities.choose(KEY_ESCAPE)
	assert(slots[6]=="Ruby")
	stacks.add(slots,"Bone")
	stacks.add(slots,"Bone")
	f.activities.use()
	await snap(f,"Exchange")
	f.activities.choose(KEY_2)
	assert(stacks.count(slots,7)==1 and slots[7]=="Coin")
	f.activities.use()
	f.activities.choose(KEY_1)
	assert(stacks.count(slots,7)==9)
	f.change_room(false)
	f.change_room(true,6)
	f.parish.speak(f)
	assert(f.parish.buy(f,KEY_1) and slots.has("Rapier") and stacks.count(slots,7)==4)
	print("PASS patrol migration, food, exchange, cancellation and mayor")
	quit()
