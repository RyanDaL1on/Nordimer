extends RefCounted

static var cache := {}
const COLORS = {
	"k":"0d0c16","h":"1c1c2b","j":"343341","t":"505363","l":"798491","u":"b5c5cd",
	"w":"f4e4bd","p":"ceb892","v":"877663","n":"442930","b":"764333","a":"ac7042",
	"g":"e0b465","d":"511527","r":"982539","o":"ed5430","s":"bb7052","f":"f3b77f",
	"e":"89eed3","m":"31463e","z":"665081"
}
# Each stamp starts at a signed horizontal offset from the spine and a row from the crown.
const FRAMES = {
"front":[-5,0,[
"...kkkkk...",
"..ktjjhhk..",
".kjhhtjjhk.",
".khjhhfhhk.",
".khfhfffhk.",
".khssfsshk.",
".ksfkfkfsk.",
".khfffsfhk.",
".kkffbbfkk.",
"...ksssk..."]],
"quarter":[-5,0,[
"...kkkkk..",
"..ktjjhhk.",
".kjthhhhhk",
".khjjhhfhk",
".khhhfffsk",
".khhfssssk",
".khsfkffkf",
".kbhfffsfk",
"..khsfbbfk",
"....ksssk."]],
"side":[-5,0,[
"...kkkkk..",
"..kjjjhhk.",
".kjthhhhhk",
".khjhhhfhk",
".khhhhfffk",
".khhshsssk",
".khhbfskfk",
".khhhfffff",
"..khhsffk.",
"....ksssk."]],
"away":[-5,0,[
"...kkkkk..",
"..kjjjhhk.",
".kjthhhhhk",
".khhhhhhhk",
".khhhhhhhk",
".khhhhhhsk",
".khhhhhhfk",
".khhhhhssk",
"..khkhhhk.",
"...k.khkk."]],
"back":[-5,0,[
"...kkkkk..",
"..kjjjhhk.",
".kjthhhhhk",
".khhhhhhhk",
".khhhhhhhk",
".khhhhhhhk",
".khhhhhhkk",
".khhhhhhhk",
"..khkhkhk.",
"...k.kk.k."]],
"cloak":[-10,9,[
".....kdddddddk",
"....krrdddddddk",
"....krdddddddhk",
"....krdddhdddhk",
"....kdddhhdddhk",
"....kdddhhdddhk",
"...krddhhhdddhhk",
"...kdddhhhhddhhk",
"...kddhhhhhddhhk",
"..krddhhhhhhdhhhk",
"..kddhhhhhhhddhhk",
".krddhhhhhhhhhddhk",
".kddhhhhhkhhhhhhdk",
"kddhhhhkk.khhhhhhk",
"kdhhhkk....khhhkhhk",
"khhkk.......khk.kkk",
"kk...........k"]],
"body":[-9,8,[
"...kddkkkkkkddk...",
"..kroorrrrrrrrdk..",
".klgkrrrroddddglk.",
"kluukkdrdddkkjtluk",
"kltkabbggbbbakttjk",
"kjhkbbbaaaabbkhhjk",
".knkbbbaaggbbknnk.",
".kbkbaaggbbbbknbk.",
".kakaggbbbaabkbbk.",
".khkgbbbbaabbkhhk.",
".kjknnnnggnnnkjjk.",
".kfkbbbaggabbkfsk.",
".kakbbbjhhbbbkakk.",
"..kjbbjkhhkjbbjk..",
"..ktjjkk..kkjjtk..",
"..kkk........kkk.."]],
"legs":[-7,18,[
"...kjjjhjjjk..",
"..kjjjhhjjjk..",
"..kjjjkkhjjjk.",
"..kjjhk.khjjk.",
"..kjhhk.khjjk.",
"..kbbbk..kbbbk",
"..knnnk..knnnk",
"..kbnnk..knnbk",
"..kbnnk..knnbk",
"..khnnk..knnhk",
".kjhhhk..khhhjk",
"kjjjhhk..khhjjk",
"kkkkkkk..kkkkkk"]],
"hound":[-13,1,[
".....kk.......kk",
".....kjk.....kjk",
".....ktjk...kjjk",
".....ktjjkkkjthk",
".....khjjtjjjjhk",
"....khhjjjjjjjhk",
"....khhhkkkkjjkk",
"...khhhhjgookhhkkkkkk",
"....khhjjhhhhjjjjjjkk",
"...khhjjhhhhhhhhhkkk",
"..khhhhhhhkkwkwkwkk",
"...khnnnhhhkdddkhk",
"...kbbggbbbbkkkkk",
"...kjhnnnnggk",
"..ktjjhhhhhjhk",
"..kjjhhjjhhhjk",
"..khhhjjhhhhjk",
"..kbbnhjjhhhjhk",
"...khhhjhhnnhhk",
"....kjhhbgabnhk",
"k...khhnnnnnkk",
"jk..kjhhhhhhjk",
"khkkjhhhhkhhjk",
".khjjhhkk.khhjk",
"..kkhhk...khhjk",
"...khjk....khhk",
"...khjk....khjk",
"...khhhk...khhhk",
"...khhjjk..khhjjk",
"...kkkkkk..kkkkkk"]],
"spear":[-11,0,[
".k",
".u",
"kul",
"kul",
"kul",
"kul",
"kul",
"klk",
"klk",
"kgk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kjak",
"khhk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kbk",
"kkk"]],
"Gothic-Watchman":[-9,0,[
".......kkk",
".....kkltjkk",
"....kultttjjk",
"....kltttttjk",
"...kgaaaaaaaak",
"....ktpwwwwwk",
"....kjpkkwwkk",
"....kjpkkpwkk",
"....kjvwpkpwk",
".....kkpkkpk",
"....kkkvppvkk",
"...kullljjjjlk",
"..klltttggtttlk",
"..kttjjjbbjjjtk",
"...kpklttttklpk",
"..kwvkjjjjjkpk",
"..kpvklttttkpk",
"..kvkkjjjjjkvk",
".kpwkbbggbbkwk",
".kvvkjjjjjjjkk",
"..kkktjjjjttk",
"....kjjhhkjjjk",
"....kkpkk.kkpkk",
".....kpvk..kpvk",
"....kpwk...kwpk",
"....kvpk....kpk",
"....kppk....kpk",
"....kppk....kpk",
"....kjjk....kjjk",
"...kjjjjk...kjjjk",
"...kkkkkk...kkkkk"]],
"shield":[-5,11,[
"..kkgggkk..",
".kgmmmmmgk.",
".kgmmtmmgk.",
".kgmtltmgk.",
".kgmmtmmgk.",
".kgmmmmmgk.",
"..kgmmmgk..",
"...kgmgk...",
"....kgk...."]],
"blade":[-15,1,[
"k",
"ku",
"kuk",
"kluk",
".kluk",
".kluk",
"..kluk",
"..kluk",
"...kluk",
"...kluk",
"....kluk",
"....kluk",
".....kluk",
".....kluk.g",
"......klug",
".......gg",
"......gb",
".....g.b",
"........b"]],
}

static func texture(key):
	if not cache.has(key):
		var image := Image.create_empty(64,64,false,Image.FORMAT_RGBA8)
		var stamp = FRAMES[key]
		var rows = stamp[2]
		for y in rows.size():
			for x in rows[y].length():
				var c = rows[y][x]
				if c!=".":
					image.fill_rect(Rect2i((16+stamp[0]+x)*2,(stamp[1]+y)*2,2,2),Color(COLORS[c]))
		cache[key] = ImageTexture.create_from_image(image)
	return cache[key]

static func layer(canvas,key,offset=Vector2.ZERO,tint=Color.WHITE):
	canvas.draw_texture_rect(texture(key),Rect2(Vector2(-16,-17)+offset,Vector2(32,32)),false,tint)

static func stride(canvas,key,step,bob,tint,dir=Vector2.RIGHT):
	var tex = texture(key)
	var split = 46 if key!="legs" else 38
	canvas.draw_texture_rect_region(tex,Rect2(-16,-17+bob,32,split*0.5),Rect2(0,0,64,split),tint)
	for side in [-1,1]:
		var dx = step*side*dir.x
		var dy = step*side*dir.y-absf(step)*0.45
		var x = 0 if side<0 else 32
		var y = split*0.5-17
		# Move the boots through the stride while keeping the hip seam anchored.
		for row in range(split,64):
			var weight = float(row-split)/(63-split)
			var shift = dx*weight
			var height = (15-y+dy-bob)/(64-split)
			canvas.draw_texture_rect_region(tex,Rect2(x*0.5-16+shift,y+bob+(row-split)*height,16,height),Rect2(x,row,32,1),tint)
