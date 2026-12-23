extends RefCounted

# Keep item names in the existing save arrays. Each container tracks only
# additional copies beyond the single item represented by its occupied slot.
const GOODS = ["Coin","Ruby","Chalice","Crown","Elixir","Bread slice","Raw deer meat","Roast venison"]
var extra = [{},{},{},{},{}]

func stackable(item):
	return item in GOODS or preload("res://activities.gd").GOODS.has(item)

func normalize(items,bag):
	for i in range(4 if bag==0 else 0,items.size()):
		var name = items[i]
		if stackable(name) and items.find(name,4 if bag==0 else 0)<i:
			extra[bag][name] = extra[bag].get(name,0)+1
			items[i] = ""

func count(items,index,bag=0):
	return 0 if items[index]=="" else 1+extra[bag].get(items[index],0)

func take(items,index):
	var name = items[index]
	if extra[0].get(name,0)>0:
		extra[0][name] -= 1
	else:
		items[index] = ""

func accepts(items,name):
	return items.find("",6)>=0 or (stackable(name) and items.find(name,4)>=0)

func add(items,name):
	if not accepts(items,name):
		return false
	if stackable(name) and items.find(name,4)>=0:
		extra[0][name] = extra[0].get(name,0)+1
	else:
		items[items.find("",6)] = name
	return true

func exchange(items,inputs,output,amount=1):
	var before = items.duplicate()
	var counts = extra[0].duplicate()
	for index in inputs:
		take(items,index)
	for n in amount:
		if not add(items,output):
			items.assign(before)
			extra[0] = counts
			return false
	return true

func move(a,i,from_bag,b,j,to_bag):
	var left = a[i]
	var right = b[j]
	if from_bag!=to_bag:
		var left_extra = extra[from_bag].get(left,0)
		var right_extra = extra[to_bag].get(right,0)
		extra[from_bag].erase(left)
		extra[to_bag].erase(right)
		if left_extra:
			extra[to_bag][left] = extra[to_bag].get(left,0)+left_extra
		if right_extra:
			extra[from_bag][right] = extra[from_bag].get(right,0)+right_extra
		if left==right and stackable(left):
			extra[to_bag][left] = left_extra+right_extra+1
			extra[from_bag].erase(left)
			a[i] = ""
			return
	a[i] = right
	b[j] = left
	normalize(a,from_bag)
	if from_bag!=to_bag:
		normalize(b,to_bag)
