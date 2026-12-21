# game.gd
extends Node2D

@onready var camera: Camera2D = $Camera2D
@onready var ui: Control = $CanvasLayer/Control

# Distance to slide per click (match your viewport/room width, e.g., 1152 or 1920)
@export var slide_distance: float = 3840.0
@export var slide_distance_vertical = 2160.0
@export var slide_duration: float = 0.5

var is_sliding: bool = false
var is_sliding_vertical: bool = false

func _ready() -> void:
	ui.left_clicked.connect(_on_left_clicked)
	ui.right_clicked.connect(_on_right_clicked)
	ui.top_clicked.connect(_on_up_clicked)
	ui.bottom_clicked.connect(_on_down_clicked)

func _on_left_clicked() -> void:
	slide_camera(-slide_distance)

func _on_right_clicked() -> void:
	slide_camera(slide_distance)
	
func _on_up_clicked() -> void:
	slide_camera_vertical(-slide_distance_vertical)
	
func _on_down_clicked() -> void:
	slide_camera_vertical(slide_distance_vertical)

func slide_camera(amount: float) -> void:
	if is_sliding or is_sliding_vertical:
		return

	is_sliding = true
	var target_x: float = camera.position.x + amount

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "position:x", target_x, slide_duration)

	await tween.finished
	is_sliding = false
	
	
	
func slide_camera_vertical(amount: float) -> void:
	if is_sliding_vertical or is_sliding:
		return

	is_sliding_vertical = true
	var target_y: float = camera.position.y + amount

	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(camera, "position:y", target_y, slide_duration)

	await tween.finished
	is_sliding_vertical = false
