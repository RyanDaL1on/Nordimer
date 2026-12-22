extends SceneTree
var f

func _initialize():
	run.call_deferred()

func click(button):
	var event = InputEventMouseButton.new()
	event.button_index = button
	event.pressed = true
	f._input(event)

func capture(title):
	if "--preview" not in OS.get_cmdline_user_args():
		return
	f.camera.position = f.hero.position
	f.camera.force_update_scroll()
	f._process(0.01)
	await process_frame
	await RenderingServer.frame_post_draw
	var im = root.get_texture().get_image()
	im.resize(720,405,Image.INTERPOLATE_LANCZOS)
	im.save_png("res://../Images/World/"+title+".png")

func run():
	f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	var g = f.gear
	for i in 2:
		assert(g.stacks.add(g.slots,g.BREAD))
	assert(g.transfer(6,5))
	assert(not g.fits("Raw deer meat",4) and not g.fits("Coin",5))
	g.slots[4] = g.SWORD
	var start = f.stamina
	click(MOUSE_BUTTON_RIGHT)
	assert(g.stacks.count(g.slots,5)==2 and g.swing==0)
	f.health = 1
	click(MOUSE_BUTTON_RIGHT)
	assert(f.health==2 and g.stacks.count(g.slots,5)==1 and f.stamina==start)
	g.stacks.add(g.slots,g.BREAD)
	f.resume_game(f.snapshot().duplicate(true))
	assert(g.slots[5]==g.BREAD and g.stacks.count(g.slots,5)==2)
	g.opened = true
	await capture("BreadHand")
	g.opened = false
	assert(g.transfer(4,5))
	f.health = 1
	click(MOUSE_BUTTON_LEFT)
	assert(f.health==2 and g.stacks.count(g.slots,4)==1)
	f.health = 1
	click(MOUSE_BUTTON_LEFT)
	assert(g.slots[4]=="")
	g.slots[4] = "Elixir"
	f.stamina = 0
	click(MOUSE_BUTTON_LEFT)
	assert(f.stamina==f.capacity() and g.slots[4]=="")
	click(MOUSE_BUTTON_RIGHT)
	assert(g.swing>0 and f.stamina==start-15)
	g.swing = 0
	var v = f.terrain
	for y in range(-4700,1800,4):
		var edge = v.west_edge[y+v.OFFSET]
		assert(edge> -3900 and not v.ground(Vector2(edge-1,y)))
	for x in range(-2600,3500,4):
		var edge = v.north_edge[x+v.OFFSET]
		assert(edge> -5400 and not v.ground(Vector2(x,edge-1)))
	for tree in f.trees:
		assert(not v.cliff_canopy(tree.position))
	var data = f.snapshot().duplicate(true)
	data.position = Vector2(v.west_edge[v.OFFSET-3100]-35,-3113)
	data.trees.append(data.position)
	f.resume_game(data)
	assert(f.valid(f.hero.position) and f.hero.position.distance_to(Vector2.ZERO)>3000)
	await capture("RidgeEdge")
	var posts = f.sites.posts
	for e in posts.guards():
		for j in e[4].size():
			var a = e[4][j-1]
			var b = e[4][j]
			assert(f.travel(a,b-a).distance_to(b)<2,str(a))
	for i in 2:
		var base = posts.BASES[i]
		assert(f.dogs.filter(func(d): return d.position.distance_to(base)<140).size()==6)
		f.hero.position = base+posts.CACHE+Vector2(0,6)
		await capture("TarPost"+str(i))
		var key = InputEventKey.new()
		key.keycode = KEY_E
		key.pressed = true
		f._input(key)
		assert(f.panel.visible and f.panel.storage_id==i+3)
		f.panel.drop(9,6)
		f.panel.hide()
		f.resume_game(f.snapshot().duplicate(true))
		assert(posts.caches[i][0]=="" and g.stacks.count(g.slots,6)==(3 if i==0 else 5))
	assert(f.dogs.size()==44)
	print("PASS hand stacks, clicks, cliff boundaries, migration, patrols and both caches")
	quit()
