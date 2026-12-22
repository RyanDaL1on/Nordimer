extends RefCounted

static func path(title):
	var category = "World"
	if title in ["Punch","Combat","Deer","Dual","Helmet","Idle","Injured","Sword","Walk","Armor"]:
		category = "Characters"
	elif title in ["Inventory","InventoryNames","Lab","LabView","Menu","Overwrite","Mend","Storage","BedShop","Cache"]:
		category = "Interface"
	elif title in ["FrostAltar","CryptHall","SkullGate","CryptExit","Stairs","Vault","VaultGate","VaultAltar"]:
		category = "Dungeons"
	elif title in ["Home","CottageRoof","Furnisher","Homestead","Interior","Perspective","Balance"] or title.begins_with("Room"):
		category = "Homes"
	elif title=="Skeletons":
		category = "Concepts"
	return "res://../Images/"+category+"/"+title+".png"
