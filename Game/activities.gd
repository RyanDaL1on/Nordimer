extends Node2D

const GOODS = {
	"Salve":["..######..",".#yppppy#.","..#dddd#..",".#wwwwwp#.","#pppppppd#","#ddppppdd#","#dddwdddd#",".########."],
	"Night tonic":["...#d#...","..#MMM#..","...#s#...","..#MsM#..",".#MbbJM#.","#MsbbJJJ#","#MbbsbJJ#",".#JJJJJ#.","..#####.."]
}
const EFFECTS = {"Salve":[1,0],"Night tonic":[1,120],"Elixir":[0,120]}
var hint := ""
var timer := 0.0
var world

func _ready():
	world = get_parent()
	z_index = 3890

func tell(message):
	hint = message
	timer = 2.4

func quote(item):
	return [1,{"Ruby":8,"Chalice":4,"Crown":6,"Elixir":1,"Night tonic":1}.get(item,0)]

func sales():
	var result = []
	for i in range(6,9):
		var rate = quote(world.gear.slots[i])
		if rate[1]>0 and world.gear.stacks.count(world.gear.slots,i)>=rate[0]:
			result.append(i)
	return result

var choices := []

func choose(key):
	var index = key-KEY_1
	if key==KEY_ESCAPE:
		choices.clear()
	elif index>=0 and index<choices.size():
		var option = choices[index]
		choices.clear()
		use(option)

func use(selected=null):
	if not world.inside:
		var slots = world.gear.slots
		var meat = slots.find(world.gear.MEAT,6)
		if meat>=0 and near_fire():
			if not world.gear.stacks.exchange(slots,[meat],world.gear.COOKED):
				tell("Pockets full")
			else:
				tell("Roast venison")
			world.gear.queue_redraw()
		return
	if world.room_id==5:
		world.parish.offer = 0
		world.trails.timer = 0
		world.trails.page.queue_redraw()
		var offers = sales()
		if offers.is_empty():
			tell("Bring valuables or potions")
			return
		if selected==null:
			choices = offers
			return
		if not offers.is_empty():
			var i = offers[0] if selected==null else selected
			if i not in offers:
				return
			var slots = world.gear.slots
			var rate = quote(slots[i])
			var price = rate[1]
			var inputs = []
			inputs.resize(rate[0])
			inputs.fill(i)
			if not world.gear.stacks.exchange(slots,inputs,"Coin",price):
				tell("Pockets full")
				return
			world.gear.queue_redraw()
			tell("Sold for %d" % price)

func near_fire():
	for p in world.sites.CAMPS+world.sites.posts.FIRES+world.sites.posts.BASES:
		if p.distance_to(world.hero.position+world.FEET)<36:
			return true
	return false

func _process(dt):
	timer -= dt
	queue_redraw()

func _draw():
	if world.panel.visible or world.gear.opened or world.gear.casting or world.lab.visible or world.health<=0:
		return
	var p = world.hero.position.round()+Vector2(0,-30)
	if not choices.is_empty():
		var origin = world.camera.position.round()-Vector2(126,65)
		draw_rect(Rect2(origin,Vector2(252,48+choices.size()*18)),Color("12151afa"))
		draw_rect(Rect2(origin,Vector2(252,48+choices.size()*18)),Color("ab8f60"),false)
		var heading = "Sell goods"
		draw_string(preload("res://script_font.gd").get_face(),origin+Vector2(12,19),heading+"       Esc to cancel",0,-1,15,Color("efca84"))
		for j in choices.size():
			var opt = choices[j]
			var name_of_item = world.gear.slots[opt]
			var price = quote(name_of_item)[1]
			var title = "%s    /    %d %s" % [name_of_item,price,"coin" if price==1 else "coins"]
			draw_string(preload("res://script_font.gd").get_face(),origin+Vector2(12,39+j*18),str(j+1)+"    "+title,0,-1,14,Color("f1e3c5"))
		return
	var msg = hint if timer>0 else ""
	if msg!="":
		var font = preload("res://script_font.gd").get_face()
		var width = font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
		draw_rect(Rect2(p+Vector2(-width/2-4,-10),Vector2(width+8,13)),Color("12151ae8"))
		draw_string(font,p-Vector2(width/2,0),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("efdab7"))
