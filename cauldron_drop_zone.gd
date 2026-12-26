# cauldron_drop_zone.gd
extends Control

signal ingredient_dropped(ingredient_name: String, texture: Texture2D, global_drop_pos: Vector2)

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.get("type") == "ingredient"

func _drop_data(at_position: Vector2, data: Variant) -> void:
	var drop_global_pos: Vector2 = global_position + at_position
	ingredient_dropped.emit(data["name"], data["texture"], drop_global_pos)
