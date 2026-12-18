extends SceneTree

const MAP = preload("res://campaign.gd")
var field

func _initialize():
	run.call_deferred()

func capture(title):
	if "--preview" in OS.get_cmdline_user_args():
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://../"+title+".png")

func run():
	field = MAP.new()
	root.add_child(field)
	field.set_physics_process(false)
	await capture("Homestead")
	field.gear.slots[4] = field.gear.SWORD
	field.gear.slots[5] = field.gear.SWORD
	field.hero.aim = Vector2(1,-1).normalized()
	field.hero.queue_redraw()
	field.camera.position = Vector2(-145,-133)
	await capture("Mountains")
	field.camera.position = Vector2.ZERO
	await capture("Dual")
	field.gear.slots[4] = ""
	field.gear.slots[5] = ""
	for d in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
		var edge = field.travel(Vector2.ZERO,d*520)
		assert(field.valid(edge))
		assert(edge.length()<320)
	assert(not field.valid(Vector2(270,0)))
	assert(not field.valid(Vector2(0,148)))
	field.hero.position = field.DOOR+Vector2(0,4)
	field.advance(0.2,Vector2.UP,false,false)
	assert(not field.inside and field.at_door())
	field._process(0.2)
	assert(field.home.glow)
	var e := InputEventKey.new()
	e.pressed = true
	e.physical_keycode = KEY_E
	field._input(e)
	assert(field.home.opened and not field.inside)
	field.advance(0.12,Vector2.UP,false,false)
	assert(field.inside and field.trees.is_empty())
	await capture("Interior")
	var saved = field.snapshot()
	field.free()
	field = MAP.new()
	root.add_child(field)
	field.set_physics_process(false)
	field.resume_game(saved)
	assert(field.inside and field.home.opened)
	field.advance(0.32,Vector2.DOWN,false,false)
	assert(not field.inside and field.trees.size()>25)
	field.hero.position = Vector2(144,-21)
	field.camera.position = Vector2(165,58)
	await capture("River")
	print("PASS valley boundaries, door glow, entry, saved interior and exit")
	quit()
