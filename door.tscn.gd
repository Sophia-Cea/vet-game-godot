# door.gd
extends Area2D

@export var closed_texture: Texture2D
@export var open_texture: Texture2D

@onready var sprite: Sprite2D = $doorclosed
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var doorframe: Sprite2D = $"../doorway_right"

var is_patient_arriving: bool = false
var _door_timer: SceneTreeTimer

func _ready() -> void:
	if closed_texture:
		sprite.texture = closed_texture
	doorframe.hide()
	
	
func open_for_patient(duration: float = 5.0) -> void:
	is_patient_arriving = true
	var timer := get_tree().create_timer(duration)
	_door_timer = timer
	await timer.timeout
	if _door_timer == timer:
		is_patient_arriving = false

func _process(_delta: float) -> void:
	var is_hovering: bool = false
	var shape := collision_shape.shape as RectangleShape2D
	if shape:
		var local_mouse := collision_shape.to_local(get_global_mouse_position())
		var half_size := shape.size / 2.0
		is_hovering = absf(local_mouse.x) <= half_size.x and absf(local_mouse.y) <= half_size.y

	if is_hovering or is_patient_arriving:
		if open_texture and sprite.texture != open_texture:
			sprite.texture = open_texture
		doorframe.show()
	else:
		if closed_texture and sprite.texture != closed_texture:
			sprite.texture = closed_texture
		doorframe.hide()
			
