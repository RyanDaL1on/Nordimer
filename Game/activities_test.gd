extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var g = f.gear
	g.slots[6] = g.MEAT
	f.activities.use()
	assert(g.slots[6]==g.MEAT)
	f.hero.position = f.sites.posts.FIRES[0]-f.FEET
	f.activities.use()
	assert(g.slots[6]==g.COOKED)
	var data = f.snapshot()
	data.erase("adventure")
	data.slots[6] = "Bone"
	data.stacks[0]["Bone"] = 2
	data.slots[7] = "Coin"
	data.memory = ["Ward","",""]
	data.tome = {"Ward":1}
	data.wayfarers[0] = [3,6]
	f.resume_game(data)
	assert(g.stacks.count(g.slots,6)==4 and g.slots[7]=="")
	assert(not g.memory.has("Ward") and not g.tome.has("Ward"))
	assert(f.trails.steps==[1,6])
	f.resume_game(f.snapshot())
	assert(g.stacks.count(g.slots,6)==4)
	g.slots[4] = "Frostbrand"
	var dog = f.spawn_tar(f.hero.position+Vector2.RIGHT*22)
	dog.hp = 8
	f.hero.aim = Vector2.RIGHT
	g.attack(4)
	g.strike()
	assert(dog.frozen>0)
	g.strike()
	assert(dog.frozen>1)
	g.slots[4] = "Foil"
	g.swing = 0
	dog.position = f.hero.position+Vector2(46,0)
	g.attack(4)
	g.strike()
	assert(dog.hp==1)
	print("PASS fire roasting, legacy goods, quest migration, Ward retirement and Frostbrand")
	quit()
