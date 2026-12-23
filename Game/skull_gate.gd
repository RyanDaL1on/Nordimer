extends Node2D

var variant := false

func _draw():
	var rng := RandomNumberGenerator.new()
	rng.seed = 654
	if not variant:
		preload("res://valley_art.gd").graves(self)
	for peak in [Vector2(-54,80),Vector2(49,94),Vector2(1,131)]:
		for j in range(0,int(peak.y),2):
			var x = int(peak.x)
			var y = j-peak.y
			var w = int(j*0.65)+rng.randi_range(1,5)
			var ridge = int(j*0.13+sin(j*0.15)*3)
			draw_rect(Rect2(x-w,y,2*w,3),Color("14192c"))
			draw_rect(Rect2(x-w+2,y,w+ridge,2),Color("414e64"))
			draw_rect(Rect2(x-w+2,y,w*0.43,2),Color("8d9cab" if j<25 else "627289"))
			draw_rect(Rect2(x+ridge,y,w*0.4,2),Color("28354a"))
	var rows = [
		".......#########.......",
		".....##bbbbbbbaa##.....",
		"....#bbwwwwbbabaad#....",
		"...#bwwwbbbbabbbaad#...",
		"..#bwwbbbbbbbaaabaad#..",
		"..#bwbbbbbbbbbaaaaad#..",
		"..#baaabbbbbbbbaaaad#..",
		"..#b####aabbbaa####d#..",
		"..#b#...##aba##...#d#..",
		"..#b#.e..#aba#..e.#d#..",
		"..#ba#...#aba#...#ad#..",
		"...#ba###ab#ba###ad#...",
		"...#bbbbaa###aaaabd#...",
		"....##abbbaaaaabd##....",
		".....#b#b#b#b#b#d#.....",
		".....#b#d#.#.#d#d#.....",
		".....#a#.......#a#.....",
		".....#a#.......#a#.....",
		".....#d#.......#d#.....",
		".....#d#.......#d#....."]
	var palette = {"#":"1c2031","w":"f6e8c8","b":"d8d2bb","a":"a4a59d","d":"61647a",".":"080a16","e":"7dfbff"}
	if variant:
		palette.merge({"b":"c17d51","a":"99503d","d":"6a3845","w":"ffcf77","e":"ff5728"},true)
		rows[1] = ".....##bbbbgbbaa##....."
		palette["g"] = "ffab31"
		rows[7] = "..#b#aaabbbgbbbaaa#d#.."
		rows[8] = "..#b####abbgbba####d#.."
		rows[9] = "..#b#ee.##bgb##.ee#d#.."
		rows[10] = "..#ba#ee.#aba#.ee#ad#.."
		for side in [-1,1]:
			for k in 36:
				var x = side*(29+k)
				var y = -60-roundi(k*k/34.0)
				var width = 16-int(k*0.4)
				draw_rect(Rect2(x,y,side*4,width),Color("da9356" if k%7 else "734035"))
	for j in rows.size():
		for i in rows[j].length():
			var c = rows[j][i]
			if c=="." and (i<6 or i>16):
				continue
			draw_rect(Rect2(i*4-46,j*4-80,4,4),Color(palette[c]))
	for side in [-1,1]:
		for j in 28:
			var x = side*(42+j%6*3)
			var y = -46+j
			draw_rect(Rect2(x,y,3,1),Color("232c4080"))
		for j in 6:
			draw_rect(Rect2(side*(27+j%2),-71+j*2,2,3),Color("524555"))
			draw_rect(Rect2(side*(31+j),-34+j,2,3),Color("4c5038"))
	for i in 4:
		draw_rect(Rect2(-14-i*3,i*4,28+i*6,3),Color("727e96"))
	for side in [-1,1]:
		for j in 13:
			var x = side*rng.randi_range(30,87)
			var y = rng.randi_range(-6,6)
			draw_rect(Rect2(x-7,y-6,14,7),Color("253248"))
			draw_rect(Rect2(x-5,y-8,10,4),Color("647589"))
