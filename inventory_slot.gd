# inventory_slot.gd
extends PanelContainer

@onready var icon: TextureRect = $Icon
@onready var quantity_label: Label = $QuantityLabel
@onready var backgroundEmpty: Sprite2D = $empty
@onready var backgroundFilled: Sprite2D = $filled

var item_name: String = ""
var is_draggable: bool = false

func setup(p_name: String, p_quantity: int, p_texture: Texture2D) -> void:
	item_name = p_name
	icon.texture = p_texture
	quantity_label.text = str(p_quantity)
