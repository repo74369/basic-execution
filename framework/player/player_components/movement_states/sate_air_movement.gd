class_name AirMovementState
extends MovementState

@export var air_control: float = 2
@export var air_control_speed: float = 5
@export_range(0,1,0.1) var horizontal_force_influence = 1.0
@export var custom_double_jump_speed: float = 10.0
@export_range(1.0,20.0,0.1) var double_jump_look_influence:float = 10.0

var _air_time: float = 0

func _can_enter(player_info: PlayerInfo) -> bool:
	return not player_info.is_on_floor

func _can_exit(_player_info: PlayerInfo) -> bool:
	return true

func _on_enter(player_info: PlayerInfo) -> void:
	_air_time = 0
	player_info.is_in_air_state = true
	if player_character:
		player_character.floor_snap_length = 0

func _on_exit(player_info: PlayerInfo) -> void:
	player_info.jump_count = 0
	player_info.is_in_air_state = false
	player_character.floor_snap_length = player_character.max_step_height

func _physics_update(delta: float, player_info: PlayerInfo) -> void:
	_air_time += delta

	# Fast fall: pull down faster and cut upward float when sprint + crouch are active
	if player_info.is_sprinting and player_info.is_crouching:
		if player_info.velocity.y > 0.0:
			player_info.velocity.y = 0.0
		var extra_gravity = player_character.custom_gravity * (player_character.fast_fall_multiplier - 1.0)
		player_info.velocity.y += extra_gravity * delta

	var cam_basis = player_character.global_transform.basis
	var dir = (cam_basis.x * player_info.input_dir.x - cam_basis.z * player_info.input_dir.y)
	var input_dir = dir.normalized()
	# dir.y = player.velocity.y
	var target_velocity = player_info.velocity # Get initial velocity so that momentum is preserved
	var current_speed_in_input_dir = target_velocity.dot(input_dir)
	var speed_to_add = air_control_speed - current_speed_in_input_dir
	if speed_to_add > 0:
		var accel = min(air_control * delta * air_control_speed, speed_to_add)
		target_velocity += input_dir * accel

	target_velocity.y = player_info.velocity.y # preserve back player y velocity
	player_info.velocity = target_velocity

	if player_info.jump_pressed and player_info.jump_count < player_info.max_jump_count:
		player_info.jump_count += 1
		var jump_speed = player_info.jump_speed
		if custom_double_jump_speed != 0:
			jump_speed = custom_double_jump_speed
		var forward = -player_character.transform.basis.z.normalized()
		# Jump preserving speed on the direction player is facing based on the influence
		var horizontal_velocity = forward * horizontal_force_influence * double_jump_look_influence
		var final_jump_velocity = horizontal_velocity + Vector3(0, jump_speed, 0)
		player_info.velocity += final_jump_velocity
	super._physics_update(delta, player_info)
