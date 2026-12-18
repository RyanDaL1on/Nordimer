extends Node2D

var opened := false
var glow := false
var angle := 0.0

func _process(dt):
	if opened and angle<1:
		angle = minf(1,angle+dt*5)
		queue_redraw()

var inside := false
var rng := RandomNumberGenerator.new()

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),Color(c))

func wood(x,y,w,h):
	rect(x,y,w,h,"30212a")
	for j in range(y,y+h-1,7):
		rect(x+1,j,w-2,6,["88553e","714331","784638","905d44"][rng.randi_range(0,3)])
		rect(x+1,j,w-2,1,"b07851")
		for k in w/12:
			rect(rng.randi_range(x+2,x+w-11),j+rng.randi_range(1,5),rng.randi_range(2,8),1,"52313991")

func beam(x,y,h):
	rect(x-4,y,8,h,"291e29")
	rect(x-3,y,5,h,"50302b")
	rect(x-3,y,1,h,"966441")
	for j in [y+4,y+h-6]:
		rect(x-2,j,2,2,"b38456")

func window(x,y):
	for r in [24,17]:
		draw_circle(Vector2(x,y),r,Color("fba74616"))
	rect(x-13,y-13,26,27,"362332")
	rect(x-11,y-11,22,23,"b67c51")
	rect(x-10,y-10,20,21,"3d2930")
	for i in [-9,1]:
		for j in [-9,1]:
			rect(x+i,y+j,8,9,"ffb151")
			rect(x+i+1,y+j+3,6,6,"ffdb82")
			rect(x+i+2,y+j+6,4,3,"fff2ad")
	rect(x-15,y+12,30,4,"372331")
	rect(x-15,y+11,30,2,"ba7d4d")

func doorway():
	rect(-16,-36,32,38,"231a24")
	rect(-14,-34,28,35,"916143")
	rect(-12,-32,24,33,"100f1b")
	if glow:
		for i in 4:
			draw_rect(Rect2(-14-i,-34-i,28+2*i,35+2*i),Color(1,1,1,0.9/(i+1)),false,1)
	if angle<1:
		draw_set_transform(Vector2(-11*angle,0),0,Vector2(1-0.8*angle,1))
		for x in range(-11,11,4):
			rect(x,-31,3,30,"875038" if x%3 else "754034")
		for y in [-27,-8]:
			rect(-11,y,20,3,"412732")
			rect(-9,y,2,2,"be9860")
		rect(6,-17,3,3,"f3bf62")
		draw_set_transform(Vector2.ZERO)
	else:
		rect(-11,-31,5,31,"62392c")
		rect(-7,-30,1,29,"b87940")
		rect(-8,-17,2,2,"ffcf71")
	rect(-17,0,34,3,"ba8761")
	rect(-19,3,38,3,"664338")

func _draw():
	rng.seed = 493
	if inside:
		rect(-620,-380,1240,760,"0c0e19")
		wood(-122,-100,244,40)
		wood(-122,-61,244,144)
		for y in range(-61,81,7):
			for x in range(-112+rng.randi_range(0,41),117,49):
				rect(x,y,1,6,"39232a")
				rect(x+2,y+2,1,1,"33232a")
		for x in [-121,121]:
			beam(x,-104,194)
			beam(x+signi(x)*7,-104,194)
		for x in [-74,0,74]:
			beam(x,-103,42)
		for y in [-105,-66,82]:
			rect(-131,y,262,7,"35222a")
			rect(-130,y,260,2,"a46c44")
		rect(-15,81,30,10,"15111c")
		rect(-14,81,28,3,"c58c54")
		return
	rect(-75,-12,150,17,"14243385")
	rect(-68,-53,136,54,"24202a")
	wood(-65,-50,130,48)
	for x in [-63,-19,19,63]:
		beam(x,-51,53)
	for x in [-41,41]:
		window(x,-25)
	for x in [-67,16]:
		rect(x,-3,51,5,"352931")
	# Chimney and overlapping slate shingles.
	rect(36,-98,16,36,"322835")
	for j in 6:
		rect(38,-96+j*5,12,4,"735052")
		rect(41+j%2*5,-96+j*5,1,4,"342532")
	rect(34,-101,20,5,"443244")
	rect(34,-101,20,1,"ae8380")
	for j in 8:
		var w := 55+j*3
		var y := -84+j*5
		rect(-w,y,w*2,8,"211e30")
		for x in range(-w+2,w-6,8):
			var shade = ["404260","555778","454963","343a59"][rng.randi_range(0,3)]
			rect(x,y,7,6,shade)
			rect(x,y+4,6,1,"747395")
	rect(-57,-87,114,5,"262138")
	rect(-56,-87,112,2,"79799a")
	rect(-78,-43,156,5,"322332")
	rect(-76,-43,152,1,"b5805e")
	for j in 30:
		var span := j+1
		rect(-span,-70+j,span*2,2,"302132")
		if span>4:
			rect(-span+4,-70+j,span*2-8,1,"80503d" if j%5 else "4c3032")
		for side in [-1,1]:
			rect(span*side-2,-71+j,4,4,"c18a58")
	draw_circle(Vector2(0,-50),6,Color("342032"))
	draw_circle(Vector2(0,-50),4,Color("ffcb69"))
	rect(-1,-54,2,9,"533439")
	rect(-4,-51,9,2,"533439")
	doorway()
