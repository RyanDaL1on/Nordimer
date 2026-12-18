extends "res://meadow.gd"

# First map placeholder. Flat World keeps meadow.gd's original grove and loot.
func grove():
	gear.loot.clear()
	for p in [Vector2(-206,-62),Vector2(-177,-88),Vector2(-153,-55),Vector2(-222,-10),Vector2(164,-64),Vector2(195,-34),Vector2(217,-92),Vector2(185,106)]:
		plant(p)

func snapshot() -> Dictionary:
	var enemies := []
	for dog in dogs:
		if dog.hp>0:
			enemies.append([dog.position,dog.hp,dog.facing])
	var pines := []
	for pine in trees:
		pines.append(pine.position)
	return {
		"version":1,"position":hero.position,"aim":hero.aim,"tired":hero.tired,
		"stamina":stamina,"recovery":recovery,"cooldown":cooldown,
		"slots":gear.slots.duplicate(),"memory":gear.memory.duplicate(),
		"loot":gear.loot.duplicate(),"serial":lab.serial,"tuning":tuning.duplicate(),
		"trees":pines,"dogs":enemies
	}

func resume_game(data: Dictionary):
	for pine in trees:
		pine.free()
	trees.clear()
	for p in data.trees:
		plant(p)
	for entry in data.dogs:
		var dog = spawn_tar(entry[0])
		dog.hp = entry[1]
		dog.facing = entry[2]
	hero.position = data.position
	hero.aim = data.aim
	hero.tired = data.tired
	center = hero.position
	camera.position = center.round()
	stamina = data.stamina
	recovery = data.recovery
	cooldown = data.cooldown
	tuning.merge(data.tuning,true)
	lab.serial = data.serial
	gear.slots = data.slots
	gear.memory = data.memory
	gear.loot = data.loot
	hero.helmet = gear.slots[0]==gear.HELMET
	sort_actors()
	hero.queue_redraw()
