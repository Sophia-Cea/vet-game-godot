# ui.gd
extends Control

signal left_clicked
signal right_clicked
signal top_clicked
signal bottom_clicked

@onready var btn_left: Control = $leftarrow
@onready var btn_right: Control = $rightarrow
@onready var btn_top: Control = $uparrow
@onready var btn_bottom: Control = $downarrow

func _ready() -> void:
	add_to_group("main_ui")

func update_arrows(can_left: bool, can_right: bool, can_up: bool, can_down: bool) -> void:
	btn_left.visible = can_left
	btn_right.visible = can_right
	btn_top.visible = can_up
	btn_bottom.visible = can_down

func _on_btn_left_pressed() -> void:
	left_clicked.emit()

func _on_btn_right_pressed() -> void:
	right_clicked.emit()

func _on_btn_top_pressed() -> void:
	top_clicked.emit()

func _on_btn_bottom_pressed() -> void:
	bottom_clicked.emit()
