extends Node

const RECIPE_FOLDER = "res://item_resources/crafting/recipies/"
var longAssString = "" # starts empty, generate on play in editor

func _ready():
	
	if !OS.has_feature("standalone"):
		initializeRecipies() # parses all files to create recipe dictionary
		# only runs in editor
		# need to run game twice to properly instantiate new recipies

func initializeRecipies():
	var dir = DirAccess.open(RECIPE_FOLDER)
	if dir:
		var file_names: Array[String] = []
		dir.list_dir_begin()

		var file_name = dir.get_next()
		while file_name != "": # search through each file in crafting recipies
			#var r :CraftingRecipe = load( folder + file_name )
			#longAssString += "load(\"" + folder + file_name + "\"),"
			file_names.append(file_name)
			file_name = dir.get_next()
		file_names.sort() # makes Recipies.gd consistent
		for recipe_file in file_names:
			longAssString += "\tload(RECIPE_FOLDER + \"" + recipe_file + "\"),\n"
	else:
		print("An error occurred when trying to access the path.")
	
	createScript()
	
func getRecipe(id:int) -> CraftingRecipe:
	return Recipies.recipies[id]

func createScript():
	var text = "extends Node\n\nconst RECIPE_FOLDER = \"" + RECIPE_FOLDER + "\"\n\nvar recipies :Array[CraftingRecipe]= [ # sorted recipe list\n"+longAssString+"]"
	
	text += "\n\n"
	text += "func _ready():\n"
	text += "\tvar i:int=0\n"
	text += "\tfor r in recipies:\n"
	text += "\t\tr.internalID = i\n"
	text += "\t\tfor item in r.ingredients:\n"
	text += "\t\t\tItemData.data[item.ingredient].materialIn.append( i )\n"
	text += "\t\ti += 1\n"
	
	var file = FileAccess.open("res://autoload/Recipies.gd",FileAccess.WRITE)
	file.store_string(text)
