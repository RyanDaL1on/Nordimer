extends SceneTree
func _initialize():
	run.call_deferred()

func run():
	var field = preload("res://campaign.gd").new()
	root.add_child(field)
	field.set_physics_process(false)
	var g = field.gear
	g.tome = {"Ward":1,"Lantern":1}
	g.memory = ["Ward","Lantern",""]
	var energy = field.stamina
	for key in "FWARDFLANTERN":
		var k = InputEventKey.new()
		k.keycode = key.unicode_at(0)
		k.pressed = true
		g.handle(k)
	assert(g.ward==6 and g.lantern==45 and field.stamina==energy-20)
	field.night._process(0.01)
	assert(field.night.travelling_light.visible)
	g.slots[6] = g.SILK[0]
	assert(g.transfer(6,1))
	assert(g.absorb() and g.ward==0 and g.slots[1]==g.SILK[0])
	for i in 4:
		assert(g.absorb())
	assert(not g.absorb() and g.tier(g.slots[1])==3 and g.repaired(g.slots[1])==g.SILK[0])
	g._process(46)
	assert(g.lantern==0)
	print("PASS typed Ward and Lantern, energy, mail wear and repair tier")
	quit()
