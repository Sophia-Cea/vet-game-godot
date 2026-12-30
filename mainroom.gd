# mainroom.gd
extends Sprite2D

const PATIENT_SCENE: PackedScene = preload("res://basic_character.tscn")

@export var fallback_frames: SpriteFrames

@export var max_patients: int = 3
@export var spawn_check_interval: float = 1.0  # Check once per second
@export var spawn_chance: float = 0.2          # 20% chance per check

# 4K coordinates for the waiting room
@export var spawn_pos: Vector2 = Vector2(3750.0, 1680.0)
@export var min_stop_x: float = 400.0
@export var max_stop_x: float = 2800.0

@onready var patients_container: Node2D = $Patients
@onready var door: Area2D = $door
@onready var spawn_timer: Timer = $PatientSpawnTimer

var species_table: Array[Dictionary] = [
	{
		"name": "paige",
		"weight": 10,
		"frames_path": "res://images/Characters/Paige1/spritesheet.tres",
		"illnesses": ["Cough", "Stomachache"]
	},
	# Uncomment and update paths as you create .tres files for more animals:
	#{
		#"name": "cat",
		#"weight": 20,
		#"frames_path": "res://images/Characters/Cat/spritesheet.tres",
		#"illnesses": ["Cough", "Fever"]
	#},
]

func _ready() -> void:
	print("MAINROOM READY")
	spawn_timer.wait_time = spawn_check_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	spawn_timer.start()

	spawn_patient()

func _on_spawn_timer_timeout() -> void:
	if patients_container.get_child_count() >= max_patients:
		return

	if randf() <= spawn_chance:
		spawn_patient()

func spawn_patient() -> void:
	var patient: Character = PATIENT_SCENE.instantiate()
	patient.character_id = Character.pick_random_id()
	patient.position = spawn_pos
	patient.walk_speed = randf_range(290.0, 500.0)
	patients_container.add_child(patient)
	patient.patient_clicked.connect(_on_patient_clicked)

	door.open_for_patient(5.0)
	patient.walk_to(randf_range(min_stop_x, max_stop_x), Character.State.TALKING)
	
	
	
func _pick_weighted_species() -> Dictionary:
	var total_weight: int = 0
	for entry in species_table:
		total_weight += entry["weight"]

	var roll: int = randi_range(1, total_weight)
	var running: int = 0
	for entry in species_table:
		running += entry["weight"]
		if roll <= running:
			return entry
	return species_table[0]

func _on_patient_clicked(patient: Area2D) -> void:
	print("Clicked patient: ", patient.display_name, " | Illness: ", patient.illness)
