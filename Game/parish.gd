extends RefCounted

const STOCK = {2:["Iron sword","Leather leggings"],3:["Salve","Elixir"],4:["Bread slice","Roast venison"],5:["Elixir","Night tonic"],6:["Rapier","Steel-toed boots"]}
const COST = {2:[1,1],3:[1,3],4:[1,1],5:[3,4],6:[5,4]}
const TALK = {
	2:"Oren • Arms and armor.",
	3:"Iva • Salves and restorative elixirs.",
	4:"Linn • Bread and venison, warm from the hearth.",
	5:"Eda • B Exchange goods • Rubies fetch 8 coins.",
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
	var index = 0 if key==KEY_1 else 1
	var item = STOCK[offer][index]
	var price = COST[offer][index]
	offer = 0
	if pocket<0 or world.gear.stacks.count(world.gear.slots,pocket)<price:
		say(world,"Need %d coin(s) in your pockets." % price)
	else:
		var inputs = []
		inputs.resize(price)
		inputs.fill(pocket)
		if not world.gear.stacks.exchange(world.gear.slots,inputs,item):
			say(world,"Pockets full.")
			return true
		say(world,"Purchased "+item+".")
		world.gear.queue_redraw()
	return true
