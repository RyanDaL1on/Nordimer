extends RefCounted

const STOCK = {2:["Iron sword","Leather leggings"],3:["Salve","Bog iris"]}
const TALK = {
	2:"Oren • One coin each. 1 Sword    2 Leggings",
	3:"Iva • One coin. 1 Salve    2 Iris    B Sell",
	4:"Linn • Blue flames north of home mark the crypt.",
	5:"Eda • Follow amber skulls southeast off the road.",
	6:"Mayor • North of town, cut the silk. Find our flute."
}
var asked := false
var offer := 0

func say(world,line):
	world.trails.message = line
	world.trails.timer = 5
	world.trails.page.queue_redraw()

func speak(world):
	var id = world.room_id
	if not TALK.has(id):
		return
	offer = id
	var line = TALK[id]
	if id==6:
		asked = true
		if world.brood.slain:
			line = "Mayor • Play at the east bridge with E."
		if world.terrain.restored:
			line = "Mayor • The span holds. We keep watch tonight."
	say(world,line)

func buy(world,key):
	if offer!=world.room_id or not STOCK.has(offer) or world.trails.timer<=0:
		return false
	if key not in [KEY_1,KEY_2]:
		return false
	var pocket = world.gear.slots.find("Coin",6)
	var item = STOCK[offer][0 if key==KEY_1 else 1]
	if pocket<0:
		say(world,"Bring a coin in your pocket.")
	else:
		if not world.gear.stacks.exchange(world.gear.slots,[pocket],item):
			say(world,"Pockets full.")
			return true
		say(world,"Purchased "+item+".")
		world.gear.queue_redraw()
	offer = 0
	return true
