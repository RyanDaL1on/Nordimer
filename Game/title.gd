extends Node2D

const GOLD = Color("f4cf87")
const LIGHT = Color("fff3cb")
const FONT = {
	"N":[17,25,25,21,19,19,17],"O":[14,17,17,17,17,17,14],
	"R":[30,17,17,30,20,18,17],"D":[30,17,17,17,17,17,30],
	"I":[31,4,4,4,4,4,31],"M":[17,27,21,21,17,17,17],
	"E":[31,16,16,30,16,16,31]}
var host
var available := false
var saved := false
var confirming := false
var selected := 0
var error := ""
var buttons := [Rect2(165,116,150,30),Rect2(165,153,150,30),Rect2(165,190,150,30)]
var choices := [Rect2(133,183,98,30),Rect2(249,183,98,30)]

func _ready():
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

func landscape():
	var rng := RandomNumberGenerator.new()
	rng.seed = 45
	for i in 47:
		draw_rect(Rect2(0,i*4,480,4),Color("080d21").lerp(Color("38607b"),i/47.0))
	for i in 130:
		draw_rect(Rect2(rng.randi_range(0,479),rng.randi_range(2,143),1,1),Color("a4c9d7"))
	var moon := Vector2(381,54)
	for i in [52,40,31]:
		draw_circle(moon,i,Color("b7eeff0c"))
	draw_circle(moon,22,Color("d5e9df"))
	draw_circle(moon+Vector2(-8,-6),20,Color("213953"))
	for k in 3:
		var shade := Color(["28445c","1c324b","12253e"][k])
		for x in range(0,480,2):
			var y := roundi(112+23*k+18*sin(x*0.035+k)+10*sin(x*0.072)+rng.randf_range(-2,2))
			draw_rect(Rect2(x,y,2,190-y),shade)
	draw_rect(Rect2(0,190,480,80),Color("18364b"))
	for i in 450:
		var y := rng.randi_range(191,269)
		var x := rng.randi_range(0,480)
		var glint := absf(x-378)<rng.randf_range(4,28)
		draw_rect(Rect2(x,y,rng.randi_range(2,14),1),Color("72a4aa") if glint else Color("234659"))
	# Abbey spires framed against the lake.
	for x in [62,103,341,369,407,429]:
		var peak = 78+posmod(x*13,63)
		draw_rect(Rect2(x-8,peak+27,17,85),Color("101728"))
		for j in 30:
			var w = 1+int(j*j/95)
			draw_rect(Rect2(x-w,peak+j,w*2+1,1),Color("0b1021"))
			draw_rect(Rect2(x-w,peak+j,1,1),Color("637284"))
		draw_rect(Rect2(x,peak-7,1,10),Color("0b1021"))
		draw_rect(Rect2(x-2,peak-5,5,1),Color("0b1021"))
		for y in range(peak+35,183,16):
			for a in [-4,0,4]:
				draw_rect(Rect2(x+a,y,2,7),Color("d69856" if (y+a)%3==0 else "364258"))
				draw_rect(Rect2(x+a,y-1,1,2),Color("927149"))
	for k in 2:
		var ink := Color(["112335","090f21"][k])
		for side in [-1,1]:
			for i in 24:
				var d := rng.randi_range(0,157-k*62)
				var x: int = 240+side*(240-d)
				var bottom := 198+24*k+int(0.13*d)
				var h := int((1.0-d/180.0)*rng.randf_range(48,135))+40*k
				draw_rect(Rect2(x-2,bottom-h,5,h+80),ink)
				for j in range(0,h,2):
					var w := int(1+j*0.155+4*sin(j*0.31)+rng.randf_range(-1,2))
					draw_rect(Rect2(x-w,bottom-h+j,2*w+1,2),ink)
	for i in 28:
		var p := Vector2(rng.randi_range(0,480),rng.randi_range(144,269))
		draw_circle(p,5,Color("e2ff9022"))
		draw_rect(Rect2(p,2*Vector2.ONE),Color("e6ff94"))

func _draw():
	landscape()
	for layer in [1,0]:
		var x := 123
		for letter in "NORDIMER":
			for row in 7:
				for col in 5:
					if FONT[letter][row] & (16>>col):
						draw_rect(Rect2(x+col*5,48+row*5+layer*4,5,5),Color("5e3a36") if layer else LIGHT.lerp(GOLD,row/6.0))
			x += 30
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
