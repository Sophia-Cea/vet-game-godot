# ui.gd
extends Control

signal left_clicked
signal right_clicked
signal bottom_clicked
signal top_clicked


func _on_btn_left_pressed() -> void:
	left_clicked.emit()

func _on_btn_right_pressed() -> void:
	right_clicked.emit()


func _on_downarrow_pressed() -> void:
	bottom_clicked.emit()

func _on_up_button_pressed() -> void:
	top_clicked.emit()
