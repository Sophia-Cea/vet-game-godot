# door.gd
extends Area2D

@export var closed_texture: Texture2D
@export var open_texture: Texture2D

@onready var sprite: Sprite2D = $doorclosed
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var doorframe: Sprite2D = $dooropen

func _ready() -> void:
	if closed_texture:
		sprite.texture = closed_texture
	doorframe.hide()

func _process(_delta: float) -> void:
	var shape := collision_shape.shape as RectangleShape2D
	if not shape:
		return

	# Convert the mouse position into the CollisionShape2D's local space
	var local_mouse := collision_shape.to_local(get_global_mouse_position())
	var half_size := shape.size / 2.0

	var is_hovering : bool = abs(local_mouse.x) <= half_size.x and abs(local_mouse.y) <= half_size.y

	if is_hovering:
		if open_texture and sprite.texture != open_texture:
			sprite.texture = open_texture
			doorframe.show()
	else:
		if closed_texture and sprite.texture != closed_texture:
			sprite.texture = closed_texture
			doorframe.hide()
			
