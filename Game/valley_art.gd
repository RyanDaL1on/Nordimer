extends RefCounted

static func limb(m,a,b,w):
	m.draw_line(a,b,Color("151b24"),w+3)
	m.draw_line(a,b,Color("685d50"),w)
	m.draw_line(a-Vector2(1,1),b-Vector2(1,1),Color("b5aa83"),maxi(1,w-3))
	for p in [a,b]:
		m.draw_circle(p,w*0.6,Color("928668"))
		m.draw_rect(Rect2(p-Vector2(2,2),Vector2(3,2)),Color("c3b891"))

static func giant(m,r):
	for i in 60:
		var x = r.randi_range(-99,99)
		var y = r.randi_range(-23,31)
		m.draw_rect(Rect2(x,y,15,4),Color("10152287"))
	for side in [-1,1]:
		m.draw_set_transform(Vector2.ZERO,0,Vector2(side,1))
		limb(m,Vector2(6,-31),Vector2(53,-52),11)
		limb(m,Vector2(53,-52),Vector2(69,12),8)
		limb(m,Vector2(46,-50),Vector2(62,12),4)
		for k in 5:
			limb(m,Vector2(62+k*2,12),Vector2(69+3*k,20-k),3)
		limb(m,Vector2(33,-92),Vector2(49,-65),8)
		limb(m,Vector2(49,-65),Vector2(26,-33),6)
		limb(m,Vector2(40,-99),Vector2(3,-93),6)
		for i in 6:
			var w = 30-abs(i-2)*3
			var y = -91+i*7
			limb(m,Vector2(0,y),Vector2(w,y+5),4)
			limb(m,Vector2(w,y+5),Vector2(w-6,y+10),3)
		for j in 12:
			var h = r.randi_range(7,34)
			m.draw_rect(Rect2(26+j*2,-99+abs(j-5),2,h),Color("284239"))
			m.draw_rect(Rect2(25+j*2,-99+abs(j-5),2,h/2),Color("617049"))
	m.draw_set_transform(Vector2.ZERO)
	for j in 13:
		m.draw_rect(Rect2(-5,-105+j*6,10,5),Color("635945"))
		m.draw_rect(Rect2(-4,-105+j*6,6,3),Color("c4b695"))
	m.draw_set_transform(Vector2(-5,-115),-0.19)
	var skull = ["....########....","..##gggggggg##..",".#gwwwwggggggd#.",".#wwwwgggdgggd#.","#gwwggggggdgggd#","#gggwwgggdggggd#","#gggggggggggggd#","#gd###dggd###dd#",".#####dggd#####.",".#d###g##g###d#.",".#ggggd##dgggd#.","..##gggggggd##..","...#gwgwgwgd#...","...#d######d#...","....#gddddd#....",".....######....."]
	for y in skull.size():
		for x in 16:
			var c = skull[y][x]
			if c!=".":
				m.draw_rect(Rect2(x*3-24,y*3-24,3,3),Color({"#":"151820","g":"a59979","w":"d4cca6","d":"6d6356"}[c]))
	m.draw_set_transform(Vector2(0,-26),0.12)
	m.draw_rect(Rect2(-96,-6,138,14),Color("101827"))
	m.draw_rect(Rect2(-95,-4,135,9),Color("5c6870"))
	m.draw_rect(Rect2(-95,-4,135,3),Color("c5c3ac"))
	m.draw_rect(Rect2(41,-3,42,7),Color("653526"))
	m.draw_rect(Rect2(37,-20,6,40),Color("b68a52"))
	m.draw_rect(Rect2(79,-6,8,12),Color("987046"))
	for x in [-34,21]:
		for j in 4:
			limb(m,Vector2(x+j*3,-7),Vector2(x+j*3-3,2),2)
	m.draw_set_transform(Vector2.ZERO)

static func stone(side,j):
	return Vector2(side*(50+(j%2)*44+posmod(13*j+side*5,13+j)-6),42+j*16)

static func grave_blocked(q):
	if absf(q.x)>117 or q.y<30 or q.y>162:
		return false
	var j = clampi(roundi((q.y-42)/16),0,7)
	var offset = q-stone(signi(roundi(q.x)),j)
	return absf(q.x)>20 and absf(offset.x)<11 and absf(offset.y)<6

static func graves(m):
	var r = RandomNumberGenerator.new()
	r.seed = 583
	for side in [-1,1]:
		for i in 860:
			var x = side*r.randi_range(24,123)
			var y = r.randi_range(18,163)
			m.draw_rect(Rect2(x,y,6,3),Color(["631f32","94302a","552333","ad4131"][i%4]))
		for j in 8:
			var p = stone(side,j)
			m.draw_set_transform(p,r.randf_range(-0.18,0.18))
			var h = r.randi_range(19,32)
			m.draw_rect(Rect2(-10,-4,22,6),Color("171c29"))
			m.draw_rect(Rect2(-7,-h,15,h),Color("171c29"))
			m.draw_rect(Rect2(-6,-h,11,h-5),Color("646474"))
			m.draw_rect(Rect2(-6,-h,2,h-4),Color("a99484"))
			m.draw_rect(Rect2(-4,-h-3,8,4),Color("848187"))
			m.draw_rect(Rect2(-1,-h+2,2,11),Color("24212d"))
			m.draw_rect(Rect2(-4,-h+5,8,2),Color("292635"))
			m.draw_set_transform(Vector2.ZERO)
