# potionroom.gd
extends Node2D

@onready var brewing: Node2D = $brewing


func _ready() -> void:
	brewing.close_brewing.connect(close_brewing)
	close_brewing()

func open_brewing() -> void:
	brewing.process_mode = Node.PROCESS_MODE_INHERIT
	brewing.show()
	get_tree().call_group("main_ui", "hide")

func close_brewing() -> void:
	brewing.hide()
	brewing.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().call_group("main_ui", "show")

func _on_pot_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		open_brewing()
		
		
