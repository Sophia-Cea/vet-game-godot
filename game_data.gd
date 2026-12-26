# game_data.gd
extends Node

signal inventory_changed

var potion_info: Dictionary = {}

# Using Dictionaries ("Item Name": quantity) makes lookups and updates much cleaner
var ingredients_in_inventory: Dictionary = {
	"Honeycomb": 5,
	"Blue Ball": 2,
	"Bones": 2,
	"Mushroom Red": 2,
	"Mushroom Green": 2,
	"Sapling": 5,
}

var potions_in_inventory: Dictionary = {
	"potionOfRed": 1,
	"potionOfBlue": 1,
}

func _ready() -> void:
	load_potion_info()

func load_potion_info() -> void:
	var path := "res://jsonData/potionInfo.json"
	if not FileAccess.file_exists(path):
		push_error("Missing file: " + path)
		return

	var file := FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		potion_info = parsed
	else:
		push_error("Failed to parse potionInfo.json")

func add_ingredient(item_name: String, amount: int = 1) -> void:
	ingredients_in_inventory[item_name] = ingredients_in_inventory.get(item_name, 0) + amount
	inventory_changed.emit()

func remove_ingredient(item_name: String, amount: int = 1) -> bool:
	var current: int = ingredients_in_inventory.get(item_name, 0)
	if current < amount:
		return false
	current -= amount
	if current <= 0:
		ingredients_in_inventory.erase(item_name)
	else:
		ingredients_in_inventory[item_name] = current
	inventory_changed.emit()
	return true

func add_potion(potion_name: String, amount: int = 1) -> void:
	potions_in_inventory[potion_name] = potions_in_inventory.get(potion_name, 0) + amount
	inventory_changed.emit()

func get_ingredient_texture(item_name: String) -> Texture2D:
	var ing_dict: Dictionary = potion_info.get("potion ingredients", {})
	var base_path: String = ing_dict.get("path", "")
	var item_data: Dictionary = ing_dict.get(item_name, {})
	var full_path := "res://" + base_path + str(item_data.get("path", ""))
	if ResourceLoader.exists(full_path):
		return load(full_path) as Texture2D
	push_warning("Ingredient texture not found: " + full_path)
	return null

func get_potion_texture(potion_name: String) -> Texture2D:
	var potions_dict: Dictionary = potion_info.get("potions", {})
	var item_data: Dictionary = potions_dict.get(potion_name, {})
	var full_path := "res://images/potionRoom/potionBottles/" + str(item_data.get("image", ""))
	if ResourceLoader.exists(full_path):
		return load(full_path) as Texture2D
	push_warning("Potion texture not found: " + full_path)
	return null
