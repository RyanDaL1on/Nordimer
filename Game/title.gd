extends Node2D

const GOLD = Color("f4cf87")
const LIGHT = Color("fff3cb")
var lettering = SystemFont.new()
var flow := 0.0
var host
var available := false
var saved := false
var confirming := false
var selected := 0
var error := ""
var buttons := [Rect2(165,116,150,30),Rect2(165,153,150,30),Rect2(165,190,150,30)]
var choices := [Rect2(133,183,98,30),Rect2(249,183,98,30)]

func _process(dt):
	if is_visible_in_tree():
		var previous = int(flow)
		flow += dt*7
		if int(flow)!=previous:
			queue_redraw()

func _ready():
	lettering.font_names = PackedStringArray(["Old English Text MT","Gabriola","Georgia"])
	selected = 1 if available else 0

func choose(i):
	if confirming:
		if i==0:
			host.start(0,true)
		else:
			confirming = false
			selected = 1 if available else 0
	elif i!=1 or available:
		host.start(i)
	queue_redraw()

func _input(event):
	if not host or host.field:
		return
	var list := choices if confirming else buttons
	if event is InputEventMouseMotion or event is InputEventMouseButton:
		for i in list.size():
			if list[i].has_point(event.position) and (confirming or i!=1 or available):
				selected = i
				queue_redraw()
				if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
					get_viewport().set_input_as_handled()
					choose(i)
				return
	if event is InputEventKey and event.pressed and not event.echo:
		get_viewport().set_input_as_handled()
		match event.keycode:
			KEY_ESCAPE:
				if confirming:
					choose(1)
			KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:
				choose(selected)
			KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT:
				var step := -1 if event.keycode in [KEY_UP,KEY_LEFT] else 1
				selected = posmod(selected+step,list.size())
				if not confirming and not available and selected==1:
					selected += step
				queue_redraw()

func label(s,x,y,size,color):
	draw_string(ThemeDB.fallback_font,Vector2(x-220,y),s,HORIZONTAL_ALIGNMENT_CENTER,440,size,color)

func px(x,y,w,h,c):
	draw_rect(Rect2(round(x),round(y),w,h),Color(c))

func landscape():
	var rng = RandomNumberGenerator.new()
	rng.seed = 31
	for i in 51:
		px(0,i*3,480,3,Color("0a0d20").lerp(Color("aa6671"),pow(i/51.0,1.45)))
	for i in 154:
		px(rng.randi_range(0,479),rng.randi_range(0,99),1,1,"dabba6")
	for r in [48,37,30]:
		draw_circle(Vector2(396,49),r,Color("ffce8e0b"))
	draw_circle(Vector2(396,49),23,Color("ffd8ac"))
	for i in 44:
		var x = rng.randi_range(0,480)
		var y = rng.randi_range(51,119)
		px(x,y,rng.randi_range(9,94),2,"ab758877")
		px(x+13,y-2,22,2,"b7878c55")
	for k in 3:
		for x in range(0,480,2):
			var ridge = absf(fmod(x+42*k,121)-60)
			var y = 58+32*k+ridge*0.82+12*sin(x*0.031)+5*sin(x*0.17)+rng.randi_range(-2,2)
			px(x,y,2,205-y,["514258","302e48","20263a"][k])
			if ridge<29:
				px(x,y,2,rng.randi_range(1,10)+ridge*0.22,["bd9397","776078","424057"][k])
			if k==2:
				px(x,y-rng.randi_range(1,9),2,10,"20263a")
	for y in range(157,270):
		var f = (y-157)/113.0
		px(0,y,480,1,Color("645046").lerp(Color("171a28"),f))
		for j in 34:
			var x = rng.randi_range(0,479)
			px(x,y,rng.randi_range(2,10),1,"ae754555" if j%3 else "25192666")
		var mid = 362+sin(f*8-1)*38
		var span = 4+f*f*61
		px(mid-span-3,y,span*2+6,1,"1a1b29")
		px(mid-span,y,span*2,1,Color("ab8393").lerp(Color("243755"),f))
		for i in 5:
			px(mid-span+fposmod(rng.randf_range(0,span*2)+int(flow),span*2),y,rng.randi_range(1,7),1,"f1af7988" if i==0 else "98b6cb66")
	for i in 19:
		var x = [17,39,61,85,110,137,312,338,412,438,464,25,53,78,103,129,329,426,451][i]
		var y = 161+i/11*14+rng.randi_range(-4,4)
		var tall = i in [3,9]
		var h = 45 if tall else rng.randi_range(10,18)
		px(x-10,y-h,22,h,"131829")
		px(x-9,y-h,13,h-2,"3d3040")
		for j in range(37 if tall else 13):
			var w = 13-j*(0.34 if tall else 1)
			px(x-w,y-h-j,w*2+1,1,"171628")
			px(x,y-h-j,w,1,"733947" if j%3 else "975055")
		if tall:
			px(x,y-h-46,1,12,"141629")
			px(x-3,y-h-43,7,1,"141629")
		for row in (3 if tall else 1):
			for a in [-6,0,7]:
				px(x+a,y-9-row*12,2,5,"ffb75c" if rng.randf()>0.3 else "5e4450")
	for j in 6:
		px(354,184+j,65,1,"a96a42" if j==0 else "221c29")
	for x in range(356,419,9):
		px(x,180,2,13,"211725")
	px(355,181,62,1,"2c1c29")
	for side in [-1,1]:
		for i in 32:
			var x = (0 if side==1 else 480)+side*rng.randi_range(0,136)
			var h = int(55*pow(rng.randf(),3))+6
			for j in range(0,h,2):
				var w = 1+j*0.21+2*sin(j)
				px(x-w,269-h+j,2*w,3,"0c1020")
	for i in 340:
		var x = rng.randi_range(0,480)
		px(x,270-rng.randi_range(1,10),1,12,"0a0d18")

func _draw():
	landscape()
	for j in [4,2,0]:
		draw_string(lettering,Vector2(0,78+j),"Nordimer",HORIZONTAL_ALIGNMENT_CENTER,480,72,[LIGHT,GOLD,Color("7d473b"),GOLD,Color("161221")][j])
	draw_line(Vector2(165,99),Vector2(315,99),Color("a78457"))
	draw_colored_polygon(PackedVector2Array([Vector2(235,99),Vector2(240,94),Vector2(245,99),Vector2(240,104)]),GOLD)
	var list := choices if confirming else buttons
	var names := ["Yes","No"] if confirming else ["New Game","Continue","Flat World"]
	if confirming:
		draw_rect(Rect2(44,113,392,113),Color("0c1426fa"))
		draw_rect(Rect2(44,113,392,113),GOLD,false)
		label("You already have a game running.",240,136,14,LIGHT)
		label("Do you want to overwrite this game file",240,155,12,LIGHT)
		label("and create a new game?",240,171,12,LIGHT)
	for i in list.size():
		var rect: Rect2 = list[i]
		var active := selected==i
		var disabled := not confirming and i==1 and not available
		draw_rect(rect,Color("49212a") if active else Color("10121c"))
		draw_rect(rect,GOLD if active else Color("47566a"),false)
		label(names[i],int(rect.get_center().x),int(rect.position.y)+20,14,Color("788398") if disabled else (GOLD if active else LIGHT))
		if active:
			draw_circle(rect.position+Vector2(11,15),2,GOLD)
			draw_circle(rect.end-Vector2(11,15),2,GOLD)
	if error!="":
		label(error,240,249,12,LIGHT)
