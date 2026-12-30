# character.gd
# One script for every character. Everything that differs between them
# lives in res://jsonData/characters.json.
class_name Character
extends Area2D

signal patient_clicked(patient: Character)
signal arrived_at_destination(patient: Character)

enum State { IDLE, WALKING, TALKING }

const DATA_PATH := "res://jsonData/characters.json"
const DEFAULT_FPS := 12.0

# Which entry in characters.json to use. Set this BEFORE add_child().
@export var character_id: String = "paige"
@export var walk_speed: float = 380.0

# Shared by all characters, so the JSON and images are only loaded once
static var _all_data: Dictionary = {}
static var _frames_cache: Dictionary = {}

var data: Dictionary = {}
var display_name: String = ""
var illness: String = ""
var is_sick: bool = true
var current_state: State = State.IDLE
var current_animation: String = ""

var _layers: Array[AnimatedSprite2D] = []
var _rest_time: Dictionary = {}  # layer -> seconds until it plays again
var _target_x: float = 0.0
var _state_after_walk: State = State.IDLE

@onready var speech_bubble: Node2D = get_node_or_null("SpeechBubble")
@onready var bubble_label: Label = get_node_or_null("SpeechBubble/BubbleLabel")


# --- Shared data ---

static func get_all_data() -> Dictionary:
	if _all_data.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			_all_data = parsed
		else:
			push_error("Could not read " + DATA_PATH + " (missing file, or a typo in the JSON)")
	return _all_data


# Picks a character id at random, using each one's spawn_weight
static func pick_random_id() -> String:
	var all := get_all_data()
	var total := 0.0
	for id: String in all:
		total += all[id].get("spawn_weight", 1.0)

	var roll := randf() * total
	for id: String in all:
		roll -= all[id].get("spawn_weight", 1.0)
		if roll < 0.0:
			return id
	return "" if all.is_empty() else all.keys().back()


# --- Setup ---

func _ready() -> void:
	input_event.connect(_on_input_event)

	data = get_all_data().get(character_id, {})
	if data.is_empty():
		push_error("No character called '%s' in characters.json" % character_id)
		return

	display_name = data.get("display_name", character_id)
	var illnesses: Array = data.get("illnesses", [])
	if not illnesses.is_empty():
		illness = illnesses.pick_random()

	# Every AnimatedSprite2D child is a layer. Its node name must match the JSON.
	var layer_names: Array[String] = []
	for child in get_children():
		if child is AnimatedSprite2D:
			_layers.append(child)
			layer_names.append(String(child.name))
			child.sprite_frames = _get_layer_frames(String(child.name))
			child.animation_finished.connect(_play_next_clip.bind(child))

	for anim_name: String in data["animations"]:
		for layer_name: String in data["animations"][anim_name]:
			if not layer_names.has(layer_name):
				push_warning("%s: '%s' uses '%s', but there is no layer node with that name" % [character_id, anim_name, layer_name])

	set_state(State.IDLE)


# Builds one SpriteFrames for a layer, with one animation per sprite sheet (or folder)
func _get_layer_frames(layer_name: String) -> SpriteFrames:
	var cache_key := character_id + "/" + layer_name
	if _frames_cache.has(cache_key):
		return _frames_cache[cache_key]

	var frames := SpriteFrames.new()
	for anim_name: String in data["animations"]:
		for clip: Dictionary in _get_clips(anim_name, layer_name):
			var key := _clip_key(clip)
			if frames.has_animation(key):
				continue
			frames.add_animation(key)
			# Clips play once, then _play_next_clip() decides what happens next
			frames.set_animation_loop(key, false)
			for texture in (_load_sheet(clip) if clip.has("sheet") else _load_folder(key)):
				frames.add_frame(key, texture)

	_frames_cache[cache_key] = frames
	return frames


# The sheet or folder path doubles as the animation's name
func _clip_key(clip: Dictionary) -> String:
	return clip.get("sheet", clip.get("folder", ""))


# Cuts a sprite sheet into frames, left to right and then top to bottom
func _load_sheet(clip: Dictionary) -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	var full_path: String = "res://" + str(data["path"]).path_join(clip["sheet"])
	if not ResourceLoader.exists(full_path):
		push_warning("%s: no sprite sheet at %s" % [character_id, full_path])
		return textures

	var sheet: Texture2D = load(full_path)
	var columns := int(clip.get("columns", 1))
	var rows := int(clip.get("rows", 1))
	var frame_size := Vector2(sheet.get_width() / float(columns), sheet.get_height() / float(rows))
	if frame_size != frame_size.floor():
		push_warning("%s: %s doesn't divide evenly into %d columns and %d rows" % [character_id, full_path, columns, rows])

	# "frames" is only needed when the last row has empty cells
	for i in mini(int(clip.get("frames", columns * rows)), columns * rows):
		var frame_texture := AtlasTexture.new()
		frame_texture.atlas = sheet
		frame_texture.region = Rect2(Vector2(i % columns, i / columns) * frame_size, frame_size)
		textures.append(frame_texture)
	return textures


func _load_folder(folder: String) -> Array[Texture2D]:
	var full_path: String = "res://" + str(data["path"]).path_join(folder)
	var file_names: Array = Array(ResourceLoader.list_directory(full_path))
	# Natural sort, so frame 10 comes after frame 9 and not after frame 1
	file_names.sort_custom(func(a: String, b: String) -> bool: return a.naturalnocasecmp_to(b) < 0)

	var textures: Array[Texture2D] = []
	for file_name: String in file_names:
		if file_name.get_extension().to_lower() in ["png", "webp", "jpg", "svg"]:
			textures.append(load(full_path.path_join(file_name)))
	if textures.is_empty():
		push_warning("%s: no images found in %s" % [character_id, full_path])
	return textures


# A layer in the JSON can be one clip { } or a list of clips [ { }, { } ]
func _get_clips(anim_name: String, layer_name: String) -> Array:
	var entry: Variant = data["animations"].get(anim_name, {}).get(layer_name, [])
	return entry if entry is Array else [entry]


# --- Animation ---

func play_animation(anim_name: String) -> void:
	if not data.get("animations", {}).has(anim_name):
		push_warning("%s has no animation called '%s'" % [character_id, anim_name])
		return
	current_animation = anim_name
	for layer in _layers:
		_play_next_clip(layer)


# Picks one of the layer's clips, then plays it now or after a random wait
func _play_next_clip(layer: AnimatedSprite2D) -> void:
	_rest_time.erase(layer)
	layer.stop()

	var clips := _get_clips(current_animation, String(layer.name)).filter(
		func(c: Dictionary) -> bool: return layer.sprite_frames.get_frame_count(_clip_key(c)) > 0
	)
	# A layer this animation doesn't use is hidden
	layer.visible = not clips.is_empty()
	if clips.is_empty():
		return

	var clip: Dictionary = clips.pick_random()
	layer.sprite_frames.set_animation_speed(_clip_key(clip), clip.get("fps", DEFAULT_FPS))
	layer.animation = _clip_key(clip)
	layer.frame = 0

	var wait: Array = clip.get("wait", [0.0, 0.0])
	var delay := randf_range(wait[0], wait[1])
	if delay > 0.0:
		_rest_time[layer] = delay  # holds on frame 1 until then
	else:
		layer.play()


func _process(delta: float) -> void:
	for layer: AnimatedSprite2D in _rest_time.keys():
		_rest_time[layer] -= delta
		if _rest_time[layer] <= 0.0:
			_rest_time.erase(layer)
			layer.play()

	if current_state == State.WALKING:
		position.x = move_toward(position.x, _target_x, walk_speed * delta)
		if is_equal_approx(position.x, _target_x):
			set_state(_state_after_walk)
			arrived_at_destination.emit(self)


# --- Behaviour ---

func set_state(new_state: State) -> void:
	current_state = new_state
	if speech_bubble:
		speech_bubble.visible = (new_state == State.TALKING)

	match new_state:
		State.IDLE:
			play_animation("Default Idle")
		State.WALKING:
			play_animation("Sick Walk" if is_sick else "Healthy Walk")
		State.TALKING:
			if bubble_label:
				bubble_label.text = get_line("sick" if is_sick else "cured")
			play_animation("Talk" if data.get("animations", {}).has("Talk") else "Default Idle")


func walk_to(destination_x: float, arrive_state: State = State.IDLE) -> void:
	_target_x = destination_x
	_state_after_walk = arrive_state
	var moving_left := destination_x < position.x
	for layer in _layers:
		layer.flip_h = (moving_left != data.get("faces_left", true))
	set_state(State.WALKING)


func get_line(mood: String) -> String:
	var lines: Array = data.get("dialog", {}).get(mood, [])
	return "" if lines.is_empty() else lines.pick_random()


# Rolls each drop once. Returns e.g. { "Honeycomb": 2 }
func roll_drops() -> Dictionary:
	var result: Dictionary = {}
	for drop: Dictionary in data.get("drops", []):
		if randf() < drop.get("chance", 1.0):
			var amount := randi_range(int(drop.get("min", 1)), int(drop.get("max", drop.get("min", 1))))
			result[drop["item"]] = result.get(drop["item"], 0) + amount
	return result


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if current_state == State.WALKING:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		patient_clicked.emit(self)
