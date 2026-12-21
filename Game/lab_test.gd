extends SceneTree

var field

func _initialize():
	run.call_deferred()

func mouse(x,y,down,button=MOUSE_BUTTON_LEFT):
	var event := InputEventMouseButton.new()
	event.position = Vector2(x,y)
	event.button_index = button
	event.pressed = down
	field._input(event)

func toggle():
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Q
	key.pressed = true
	field._input(key)

func run():
	field = load("res://meadow.tscn").instantiate()
	root.add_child(field)
	field.set_physics_process(false)
	var lab = field.lab
	assert(not lab.visible)
	toggle()
	assert(lab.visible)
	mouse(334,68,true)
	field.advance(0.1,Vector2.RIGHT,false,false)
	assert(field.hero.position.x==1)
	mouse(468,68,false)
	assert(field.tuning["Walk speed"]==250)
	mouse(350,68,true,MOUSE_BUTTON_WHEEL_DOWN)
	assert(field.tuning["Walk speed"]==249)
	mouse(400,35,true)
	mouse(468,68,true)
	mouse(468,68,false)
	assert(field.stamina==300)
	mouse(450,250,true)
	assert(field.stamina==75 and field.tuning["Walk speed"]==67)
	mouse(350,35,true)
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(preload("res://preview_path.gd").path("Lab"))
	for i in 3:
		mouse(342+29*i,215,true)
		mouse(130+60*i,200,false)
	assert(field.gear.loot.size()==6)
	assert(field.dogs.is_empty())
	mouse(429,215,true)
	mouse(200,90,false)
	assert(field.dogs.size()==1 and field.dogs[0].hp==4)
	var count = field.trees.size()
	mouse(458,215,true)
	mouse(260,80,false)
	assert(field.trees.size()==count+1)
	for i in 3:
		var p = field.get_canvas_transform().affine_inverse()*Vector2(130+60*i,200)
		field.hero.position = p-Vector2(21,0)
		field.hero.aim = Vector2.RIGHT
		field.gear.pickup()
		assert(field.gear.tome.has("Fireball") if i==1 else field.gear.slots[6+int(i==2)]==lab.catalog[i])
	assert(field.gear.loot.size()==3)
	toggle()
	assert(not lab.visible)
	toggle()
	mouse(453,36,true)
	assert(lab.page==3)
	mouse(334,68,true)
	mouse(334,68,false)
	mouse(380,92,true)
	assert(lab.free_cam)
	var origin = field.hero.position
	field._physics_process(0.1)
	assert(is_equal_approx(field.camera.zoom.x,0.1) and field.hero.position==origin)
	field.camera.position = Vector2(130,0)
	field.camera.force_update_scroll()
	mouse(360,192,true)
	mouse(340,215,true)
	mouse(220,135,false)
	assert(field.gear.loot.has("Axe|4"))
	mouse(220,135,true)
	mouse(247,135,false)
	assert(field.gear.loot["Axe|4"].x>130)
	mouse(380,92,true)
	assert(not lab.free_cam and field.camera.position==origin)
	print("Lab toggle, live movement, slider, wheel, reset and duplicate drops, zoom, detach and relocation passed")
	quit()
