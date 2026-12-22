extends SceneTree

func _initialize():
	test.call_deferred()

func test():
	var f = preload("res://campaign.gd").new()
	root.add_child(f)
	var a = f.activities
	var s = f.gear.slots
	f.hero.position = a.BEDS[0]-f.FEET
	assert(a.harvest() and not a.harvest())
	assert(s[6]=="Yarrow")
	f.inside = true
	f.room_id = 9
	a.use()
	assert(a.rod)
	a.use()
	assert(s[6]=="Salve")
	f.health = 1
	f.gear.eat(6)
	assert(f.health==2 and s[6]=="")
	f.inside = false
	f.hero.position = a.POOLS[0]-f.FEET
	a.use()
	assert(a.line==0)
	a.line = 0.5
	a.use()
	assert(s[6]=="Fen eel")
	a.use()
	a.line = 0.58
	a.use()
	assert(s[7]=="Goldfin")
	f.inside = true
	f.room_id = 3
	a.use()
	assert(a.choices.size()==2 and s[6]=="Fen eel")
	a.choose(KEY_ESCAPE)
	assert(a.choices.is_empty())
	a.use()
	a.choose(KEY_1)
	assert(s[6]=="Coin")
	s[8]="Bone"
	a.use()
	assert(s[7]=="" and s[8]=="Bone" and f.gear.stacks.count(s,6)==3)
	s[8]=""
	for i in 3:
		f.gear.stacks.take(s,6)
	f.room_id = 0
	f.hero.position = Vector2(65,-14)
	s[6] = "Raw deer meat"
	s[7] = "Yarrow"
	a.use()
	assert(a.choices.size()==2)
	a.choose(KEY_1)
	assert(s[6]=="Hunter stew" and s[7]=="")
	f.stamina = 0
	f.gear.eat(6)
	assert(f.stamina==60 and s[6]=="")
	f.inside = false
	var saved = f.snapshot()
	assert(saved.foraging==[true,[0]])
	f.resume_game(saved)
	assert(a.rod and a.picked==[0])
	print("Activities OK")
	quit()
