# inventory_slot.gd
extends PanelContainer

@onready var icon: TextureRect = $Icon
@onready var quantity_label: Label = $QuantityLabel

var item_name: String = ""
var item_texture: Texture2D
var is_draggable: bool = false

func setup(p_name: String, p_quantity: int, p_texture: Texture2D, p_draggable: bool) -> void:
	item_name = p_name
	item_texture = p_texture
	is_draggable = p_draggable
	icon.texture = p_texture
	quantity_label.text = str(p_quantity)

func _get_drag_data(_at_position: Vector2) -> Variant:
	if not is_draggable or item_texture == null:
		return null

	# Center a floating preview texture under the mouse/finger
	var preview_root := Control.new()
	var preview_icon := TextureRect.new()
	preview_icon.texture = item_texture
	preview_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_icon.size = Vector2(220, 220)
	preview_icon.position = -preview_icon.size / 2.0
	preview_root.add_child(preview_icon)
	set_drag_preview(preview_root)

	return {
		"type": "ingredient",
		"name": item_name,
		"texture": item_texture,
	}
