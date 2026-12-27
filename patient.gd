# patient.gd
extends Area2D

signal patient_clicked(patient: Area2D)
signal arrived_at_destination(patient: Area2D)

enum State { IDLE, WALKING, TALKING }

@export var animal_name: String = "cat"
@export var illness: String = ""
@export var walk_speed: float = 380.0
@export var faces_left_by_default: bool = true

# Random delay range (in seconds) between idle quirks
@export var min_idle_wait: float = 2.0
@export var max_idle_wait: float = 6.0

@export var bubble_lines: Array[String] = [
	"Dear god help me",
	"It hurts.",
	"Owwie ;n;",
	"I want my mommy.",
	"The plague!!!",
	"Meow"
]

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var idle_timer: Timer = $IdleTimer
@onready var speech_bubble: Node2D = get_node_or_null("SpeechBubble")
@onready var bubble_label: Label = get_node_or_null("SpeechBubble/BubbleLabel")

var current_state: State = State.IDLE
var idle_quirks: Array[String] = []
var is_playing_quirk: bool = false
var last_quirk: String = ""

var target_x: float = 0.0
var state_after_walk: State = State.IDLE

func _ready() -> void:
	idle_timer.one_shot = true
	idle_timer.timeout.connect(_on_idle_timer_timeout)
	animated_sprite.animation_finished.connect(_on_animation_finished)
	input_event.connect(_on_input_event)

	_refresh_idle_quirks()
	set_state(current_state)

func _process(delta: float) -> void:
	if current_state == State.WALKING:
		position.x = move_toward(position.x, target_x, walk_speed * delta)
		if is_equal_approx(position.x, target_x):
			set_state(state_after_walk)
			arrived_at_destination.emit(self)

func setup_patient(p_name: String, p_illness: String, frames: SpriteFrames) -> void:
	animal_name = p_name
	illness = p_illness
	if frames:
		animated_sprite.sprite_frames = frames
		_refresh_idle_quirks()
	set_state(State.IDLE)

func walk_to(destination_x: float, arrive_state: State = State.IDLE) -> void:
	target_x = destination_x
	state_after_walk = arrive_state

	var moving_left: bool = destination_x < position.x
	animated_sprite.flip_h = (moving_left != faces_left_by_default)

	set_state(State.WALKING)

func set_state(new_state: State) -> void:
	current_state = new_state
	is_playing_quirk = false
	idle_timer.stop()

	if speech_bubble:
		speech_bubble.visible = (new_state == State.TALKING)

	match new_state:
		State.IDLE:
			_play_if_exists("idle")
			_schedule_next_idle_quirk()
		State.WALKING:
			_play_if_exists("walk")
		State.TALKING:
			if bubble_label and not bubble_lines.is_empty():
				bubble_label.text = bubble_lines.pick_random()
			_play_if_exists("talk")

func _refresh_idle_quirks() -> void:
	idle_quirks.clear()
	if not animated_sprite or not animated_sprite.sprite_frames:
		return

	for anim_name: String in animated_sprite.sprite_frames.get_animation_names():
		if anim_name.begins_with("idle_"):
			idle_quirks.append(anim_name)

func _schedule_next_idle_quirk() -> void:
	if current_state != State.IDLE or idle_quirks.is_empty():
		return
	var delay: float = randf_range(min_idle_wait, max_idle_wait)
	idle_timer.start(delay)

func _on_idle_timer_timeout() -> void:
	if current_state != State.IDLE or is_playing_quirk or idle_quirks.is_empty():
		return

	# Avoid repeating the exact same quirk twice in a row when multiple exist
	var choices: Array[String] = idle_quirks.duplicate()
	if choices.size() > 1 and last_quirk != "":
		choices.erase(last_quirk)

	var chosen_quirk: String = choices.pick_random()
	last_quirk = chosen_quirk
	is_playing_quirk = true
	animated_sprite.play(chosen_quirk)

func _on_animation_finished() -> void:
	if current_state == State.IDLE and is_playing_quirk:
		is_playing_quirk = false
		_play_if_exists("idle")
		_schedule_next_idle_quirk()

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if current_state == State.WALKING:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		patient_clicked.emit(self)

func _play_if_exists(anim_name: String) -> void:
	if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation(anim_name):
		animated_sprite.play(anim_name)
