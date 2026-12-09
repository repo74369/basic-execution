class_name PlayerInputComponent
extends Node

## Centralizes player input polling and resolves hold vs. toggle actions
## from Settings.setting_data into PlayerInfo once per physics frame.

var player_character: FPSPlayer
var player_info: PlayerInfo


func _ready() -> void:
	# Run before MovementController and WeaponManager so PlayerInfo is fresh each physics frame.
	process_physics_priority = -10

	var parent := get_parent() as FPSPlayer
	if not parent:
		push_error("PlayerInputComponent parent must be an FPSPlayer")
		return
	player_character = parent
	player_info = parent.player_info


func _physics_process(_delta: float) -> void:
	if not player_info:
		return
	_update_inputs()


func _update_inputs() -> void:
	var toggle_crouch := false
	var toggle_sprint := false
	var toggle_ads := false
	if Settings and Settings.setting_data:
		toggle_crouch = Settings.setting_data.toggle_crouch
		toggle_sprint = Settings.setting_data.toggle_sprint
		toggle_ads = Settings.setting_data.toggle_ads

	# Raw Input Variables
	player_info.input_dir = Input.get_vector(&"move_left", &"move_right", &"move_down", &"move_up").normalized()
	player_info.jump_pressed = Input.is_action_just_pressed(&"jump")
	player_info.jump_held = Input.is_action_pressed(&"jump")
	player_info.jump_released = Input.is_action_just_released(&"jump")

	player_info.crouch_pressed = Input.is_action_just_pressed(&"crouch")
	player_info.crouch_held = Input.is_action_pressed(&"crouch")

	player_info.sprint_pressed = Input.is_action_just_pressed(&"sprint")
	player_info.sprint_held = Input.is_action_pressed(&"sprint")

	player_info.aim_pressed = Input.is_action_just_pressed(&"aim")
	player_info.aim_held = Input.is_action_pressed(&"aim")

	player_info.fire_pressed = Input.is_action_just_pressed(&"fire")
	player_info.fire_held = Input.is_action_pressed(&"fire")
	player_info.reload_pressed = InputMap.has_action(&"reload") and Input.is_action_just_pressed(&"reload")
	player_info.next_weapon_pressed = Input.is_action_just_pressed(&"next_weapon")
	player_info.previous_weapon_pressed = Input.is_action_just_pressed(&"previous_weapon")

	# Resolved Player Action Variables
	player_info.is_crouching = _resolve_toggle_or_hold(player_info.crouch_pressed, player_info.crouch_held, player_info.is_crouching, toggle_crouch)

	player_info.is_sprinting = _resolve_toggle_or_hold(player_info.sprint_pressed, player_info.sprint_held, player_info.is_sprinting, toggle_sprint)
	if toggle_sprint and player_info.input_dir.length_squared() < 0.01:
		player_info.is_sprinting = false

	player_info.is_aiming = _resolve_toggle_or_hold(player_info.aim_pressed, player_info.aim_held, player_info.is_aiming, toggle_ads)
	if player_info.is_reloading:
		player_info.is_aiming = false


func _resolve_toggle_or_hold(just_pressed: bool, held: bool, current_state: bool, is_toggle: bool) -> bool:
	if is_toggle:
		return not current_state if just_pressed else current_state
	return held
