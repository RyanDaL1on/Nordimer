extends Node2D

# Separate, foot-sorted street furniture. Positions are relative to the crossroads.
const STALLS = [Vector2(-81,14),Vector2(98,34),Vector2(90,178),Vector2(-184,266),Vector2(-181,-92),Vector2(184,-90)]
const SIZE = [21,28,23,26,26,27]

func setup(town):
	position = town
	for i in STALLS.size():
		var prop = Node2D.new()
		prop.position = STALLS[i]
		prop.z_index = 2500+roundi((town.y+prop.position.y)*0.44)
		prop.draw.connect(paint.bind(prop,i))
		add_child(prop)

func blocked(p):
	for i in STALLS.size():
		var d = p-position-STALLS[i]
		if absf(d.x)<SIZE[i] and d.y>=-9 and d.y<5:
			return true
	return false

func box(m,x,y,w,h,c):
	m.draw_rect(Rect2(x,y,w,h),Color(c))

func paint(m,id):
	var w = SIZE[id]
	box(m,-w-3,-6,2*w+6,11,"0d1423aa")
	if id==0:
		for side in [-16,13]:
			box(m,side,-37,4,32,"492731")
			box(m,side,-37,1,32,"c08e57")
		box(m,-18,-26,36,4,"734432")
		box(m,-3,-26,6,4,"d6b17b")
		box(m,0,-22,1,16,"ca995d")
		box(m,-18,-11,36,10,"131b26")
		for row in 3:
			for col in 5:
				var x = -20+col*8
				var y = -8+row*4-abs(col-2)
				box(m,x,y,8,5,"1e2133")
				box(m,x+1,y,7,3,"6e7375" if (col+row)%2 else "555b67")
				box(m,x+1,y,5,1,"bcb09a")
		for j in 13:
			box(m,-10-j,-47+j,20+2*j,2,"392435")
			box(m,-9-j,-47+j,18+2*j,1,"97563d" if j%3 else "c58a57")
		box(m,12,-23,5,8,"f6ac57")
		box(m,13,-22,2,6,"fff9ad")
	elif id in [1,2]:
		for x in [-w+2,w-6]:
			box(m,x,-35,4,37,"301c29")
			box(m,x+1,-35,2,36,"995930")
		box(m,-w,-12,w*2,12,"341e26")
		for j in 3:
			box(m,-w+1,-11+j*4,w*2-2,3,"915234")
		for j in 11:
			var x = -w+4+j*4
			box(m,x,-15-j%2*3,4,4,"983634" if id==1 else "60925d")
			box(m,x,-15-j%2*3,2,1,"f5b772" if id==1 else "bec77d")
		for j in 8:
			var x = -w+j*7
			box(m,x,-37,7,17+j%2,"34212d")
			box(m,x,-36,7,14+j%2,("9f403e" if id==1 else "3d7864") if j%2 else "d4b788")
			box(m,x,-25,7,2,"6c4031")
	elif id==3:
		for i in 3:
			for j in 5-i:
				var x = -23+j*10+i*5
				var y = -5-i*8
				m.draw_circle(Vector2(x,y),5,Color("37232c"))
				m.draw_circle(Vector2(x,y),4,Color("b37242"))
				m.draw_circle(Vector2(x,y),2,Color("70402d"))
	else:
		box(m,-w,-7,w*2,10,"573634")
		for i in 17:
			var x = -w+3*i
			var y = -13-(i*7)%9
			box(m,x,y,2,-y-3,"547043")
			box(m,x-1,y,4,3,"dec28a" if id==4 else "ae7f9d")
		for y in [-8,-3]:
			box(m,-w,y,w*2,2,"b28356")
		for i in 6:
			box(m,-w+10*i,-11,3,13,"815133")
