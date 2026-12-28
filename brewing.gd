# brewing.gd
extends Node2D

signal close_brewing

const SLOT_SCENE: PackedScene = preload("res://inventory_slot.tscn")
const INGREDIENT_LIMIT: int = 5

@onready var x_button: TextureButton = $xbutton
@onready var ingredients_grid: GridContainer = $ingredientMenuUi/IngredientsScroll/IngredientsGrid
@onready var potions_grid: GridContainer = $ingredientMenuUi/PotionsScroll/PotionsGrid
@onready var cauldron_drop_zone: Control = $CauldronDropZone
@onready var cauldron_ingredients_row: HBoxContainer = $scroll/CauldronIngredients
@onready var brew_button: TextureButton = $BrewButton

var current_ingredients: Array[String] = []
var matched_potion: String = ""

func _ready() -> void:
	GameData.inventory_changed.connect(refresh_inventory)
	cauldron_drop_zone.ingredient_dropped.connect(_on_ingredient_dropped)
	brew_button.hide()
	refresh_inventory()

func refresh_inventory() -> void:
	# Rebuild left panel (Ingredients - draggable)
	for child in ingredients_grid.get_children():
		child.queue_free()

	for item_name: String in GameData.ingredients_in_inventory:
		var qty: int = GameData.ingredients_in_inventory[item_name]
		if qty <= 0:
			continue
		var slot := SLOT_SCENE.instantiate()
		ingredients_grid.add_child(slot)
		slot.setup(item_name, qty, GameData.get_ingredient_texture(item_name), true)

	# Rebuild right panel (Potions - display only)
	for child in potions_grid.get_children():
		child.queue_free()

	for potion_name: String in GameData.potions_in_inventory:
		var qty: int = GameData.potions_in_inventory[potion_name]
		if qty <= 0:
			continue
		var slot := SLOT_SCENE.instantiate()
		potions_grid.add_child(slot)
		slot.setup(potion_name, qty, GameData.get_potion_texture(potion_name), false)

func _on_ingredient_dropped(ingredient_name: String, texture: Texture2D, drop_pos: Vector2) -> void:
	if current_ingredients.size() >= INGREDIENT_LIMIT:
		return

	# Deduct 1 from inventory as soon as it's added to the cauldron
	if not GameData.remove_ingredient(ingredient_name, 1):
		return

	current_ingredients.append(ingredient_name)
	_play_drop_animation(texture, drop_pos)
	_add_ingredient_to_scroll(texture)
	_check_recipe()

func _play_drop_animation(texture: Texture2D, start_global_pos: Vector2) -> void:
	var falling := Sprite2D.new()
	falling.texture = texture
	falling.scale = Vector2(0.5, 0.5)
	add_child(falling)
	falling.global_position = start_global_pos

	var target_y: float = cauldron_drop_zone.global_position.y + cauldron_drop_zone.size.y * 0.75
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(falling, "global_position:y", target_y, 0.35)
	tween.parallel().tween_property(falling, "modulate:a", 0.0, 0.35)
	tween.tween_callback(falling.queue_free)

func _add_ingredient_to_scroll(texture: Texture2D) -> void:
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(180, 180)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cauldron_ingredients_row.add_child(icon)

func _check_recipe() -> void:
	matched_potion = ""
	var potions_dict: Dictionary = GameData.potion_info.get("potions", {})

	for potion_name: String in potions_dict:
		var recipe: Array = potions_dict[potion_name].get("recipe", [])
		var sorted_recipe := recipe.duplicate()
		var sorted_current := current_ingredients.duplicate()
		sorted_recipe.sort()
		sorted_current.sort()
		if sorted_recipe == sorted_current:
			matched_potion = potion_name
			break

	brew_button.visible = matched_potion != ""

func _on_brew_button_pressed() -> void:
	if matched_potion == "":
		return

	GameData.add_potion(matched_potion, 1)
	_clear_cauldron()

func _clear_cauldron() -> void:
	current_ingredients.clear()
	matched_potion = ""
	brew_button.hide()
	for child in cauldron_ingredients_row.get_children():
		child.queue_free()

func _on_xbutton_pressed() -> void:
	# Refund any unbrewed ingredients still sitting in the cauldron
	for ingredient_name in current_ingredients:
		GameData.add_ingredient(ingredient_name, 1)
	_clear_cauldron()
	close_brewing.emit()
