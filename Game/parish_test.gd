extends SceneTree
func _initialize():
	run.call_deferred()
func run():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	f.set_physics_process(false)
	f.change_room(true,2)
	f.gear.slots[6] = "Coin"
	f.parish.speak(f)
	assert(f.parish.buy(f,KEY_2))
	assert(f.gear.slots[6]=="Leather leggings")
	assert(f.gear.transfer(6,2))
	assert(f.gear.absorb() and f.gear.absorb())
	assert(f.gear.slots[2]=="Torn leggings")
	assert(f.gear.repaired(f.gear.slots[2])=="Leather leggings")
	f.change_room(false)
	f.change_room(true,6)
	f.parish.speak(f)
	assert(f.snapshot().mayor)
	print("PASS smith, leggings, mayor")
	quit()
