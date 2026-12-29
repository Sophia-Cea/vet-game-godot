# brewing.gd
extends Node2D

signal close_brewing

const SLOT_SCENE: PackedScene = preload("res://inventory_slot.tscn")
const INGREDIENT_LIMIT: int = 3

@onready var x_button: TextureButton = $xbutton
@onready var brew_button: TextureButton = $BrewButton
@onready var ingredients_grid: GridContainer = $Inventory/IngredientsGrid

@onready var inventoryOpen: Sprite2D = $ingredientMenuUi/FarLeftBox/InventoryOpen
@onready var inventoryClosed: Area2D = $ingredientMenuUi/FarLeftBox/InventoryClosed
@onready var recipesClosed: Area2D = $ingredientMenuUi/FarLeftBox/RecipesClosed
@onready var recipesOpen: Sprite2D = $ingredientMenuUi/FarLeftBox/RecipesOpen
@onready var inventory: ScrollContainer = $Inventory

var isIngredientsOpen: bool = true
var isRecipesOpen: bool = false

var current_ingredients: Array[String] = []
var matched_potion: String = ""

func _ready() -> void:
	GameData.inventory_changed.connect(refresh_inventory)
	brew_button.hide()
	refresh_inventory()
	
	
func _process(delta: float) -> void:
	pass

func switch_tab_recipes() -> void:
	inventoryOpen.hide()
	inventoryClosed.show()
	recipesClosed.hide()
	recipesOpen.show()
	inventory.hide()
	
func switch_tab_inventory() -> void:
	inventoryOpen.show()
	inventoryClosed.hide()
	recipesClosed.show()
	recipesOpen.hide()
	inventory.show()
	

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
		slot.setup(item_name, qty, GameData.get_ingredient_texture(item_name))

#
#func _on_ingredient_dropped(ingredient_name: String, texture: Texture2D, drop_pos: Vector2) -> void:
	#if current_ingredients.size() >= INGREDIENT_LIMIT:
		#return
#
	## Deduct 1 from inventory as soon as it's added to the cauldron
	#if not GameData.remove_ingredient(ingredient_name, 1):
		#return
#
	#current_ingredients.append(ingredient_name)
	#_play_drop_animation(texture, drop_pos)
	#_add_ingredient_to_scroll(texture)
	#_check_recipe()
#
#func _play_drop_animation(texture: Texture2D, start_global_pos: Vector2) -> void:
	#var falling := Sprite2D.new()
	#falling.texture = texture
	#falling.scale = Vector2(0.5, 0.5)
	#add_child(falling)
	#falling.global_position = start_global_pos
#
	#var tween := create_tween()
	#tween.set_trans(Tween.TRANS_QUAD)
	#tween.set_ease(Tween.EASE_IN)
	#tween.parallel().tween_property(falling, "modulate:a", 0.0, 0.35)
	#tween.tween_callback(falling.queue_free)

#func _add_ingredient_to_scroll(texture: Texture2D) -> void:
	#var icon := TextureRect.new()
	#icon.texture = texture
	#icon.custom_minimum_size = Vector2(180, 180)
	#icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	#icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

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

func _on_xbutton_pressed() -> void:
	# Refund any unbrewed ingredients still sitting in the cauldron
	for ingredient_name in current_ingredients:
		GameData.add_ingredient(ingredient_name, 1)
	_clear_cauldron()
	close_brewing.emit()

func _on_recipes_closed_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if isRecipesOpen:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and isIngredientsOpen:
		isIngredientsOpen = false
		isRecipesOpen = true
		switch_tab_recipes()


func _on_inventory_closed_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if isIngredientsOpen:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and isRecipesOpen:
		isIngredientsOpen = true
		isRecipesOpen = false
		switch_tab_inventory()
