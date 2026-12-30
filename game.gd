# game.gd
extends Node2D

@onready var camera: Camera2D = $Camera2D
@onready var ui: Control = $CanvasLayer/Control

@export var slide_distance: float = 3840.0
@export var slide_distance_vertical: float = 2160.0
@export var slide_duration: float = 0.5

# Every room that exists on your grid, with the fireplace room at (0, 0)
var valid_rooms: Array[Vector2i] = [
	Vector2i(-1, 0), Vector2i(0, 0),
	Vector2i(-1, 1), Vector2i(0, 1), Vector2i(1, 1),
	Vector2i(0, 2), Vector2i(1, 2),
]

var current_room: Vector2i = Vector2i(0, 0)
var start_camera_pos: Vector2
var is_sliding: bool = false

func _ready() -> void:
	print("GAME READY")
	var room := get_node_or_null("mainroom")
	print("room: ", room)
	if room:
		var s: Script = room.get_script()
		print("script: ", s)
		if s:
			print("path: ", s.resource_path, " | can run: ", s.can_instantiate())

	start_camera_pos = camera.position

	ui.left_clicked.connect(_on_left_clicked)
	ui.right_clicked.connect(_on_right_clicked)
	ui.top_clicked.connect(_on_up_clicked)
	ui.bottom_clicked.connect(_on_down_clicked)

	update_arrows()

func _on_left_clicked() -> void:
	move_room(Vector2i.LEFT)

func _on_right_clicked() -> void:
	move_room(Vector2i.RIGHT)

func _on_up_clicked() -> void:
	move_room(Vector2i.UP)

func _on_down_clicked() -> void:
	move_room(Vector2i.DOWN)

func move_room(direction: Vector2i) -> void:
	var target_room: Vector2i = current_room + direction

	if is_sliding or not valid_rooms.has(target_room):
		return

	is_sliding = true
	current_room = target_room
	update_arrows()

	var target_pos := start_camera_pos + Vector2(
		current_room.x * slide_distance,
		current_room.y * slide_distance_vertical
	)

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "position", target_pos, slide_duration)

	await tween.finished
	is_sliding = false

func update_arrows() -> void:
	ui.update_arrows(
		valid_rooms.has(current_room + Vector2i.LEFT),
		valid_rooms.has(current_room + Vector2i.RIGHT),
		valid_rooms.has(current_room + Vector2i.UP),
		valid_rooms.has(current_room + Vector2i.DOWN)
	)
