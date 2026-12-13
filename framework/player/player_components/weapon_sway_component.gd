class_name WeaponSwayComponent
extends Node

## Child of Player Neck and Parent of WeaponHolder
@export var weapon_hinge:Node3D

@export_category("Max Values")
@export var max_hip_yaw_in_degrees:float = 2.0
@export var max_hip_pitch_in_degrees:float = 2.0
@export var max_hip_roll_in_degrees:float = 5.0
@export var max_hip_horizontal_movement:float = 0.05
@export var max_hip_veritcal_movement:float = 0.02
@export var max_ADS_yaw_in_degrees:float = 2.0
@export var max_ADS_pitch_in_degrees:float = 2.0
@export var max_ADS_roll_in_degrees:float = 5.0
@export var max_ADS_horizontal_movement:float = 0.05
@export var max_ADS_veritcal_movement:float = 0.02

@export_category("Tuning")
@export var sway_smoothness: float = 12.0
@export var rotational_sway_sensitivity_due_to_look:float = 0.5
@export var positional_sway_sensitivity_due_to_look:float = 0.5
@export var rotational_sway_sensitivity_due_to_movement:float = 0.5
@export var positional_sway_sensitivity_due_to_movement:float = 0.5


var player:FPSPlayer
var player_info:PlayerInfo

var sway_yaw:float = 0.0
var sway_pitch:float = 0.0
var sway_roll:float = 0.0
var sway_horizontal:float = 0.0
var sway_vertical:float = 0.0

var previous_yaw:float = 0.0
var previous_pitch:float = 0.0

func _ready() -> void:
	if owner is FPSPlayer:
		player = owner
		player_info = player.player_info
	elif get_parent() is FPSPlayer:
		player = get_parent()
		player_info = player.player_info
	else:
		push_error("Either Parent or Owner must be FPSPlayer")

	if player:
		previous_yaw = player.rotation.y
		previous_pitch = player.player_neck.rotation.x if player.player_neck else player.player_camera.rotation.x
	process_priority = 1

func _get_active_limits() -> Dictionary:
	var aiming := player_info.is_aiming
	return {
		"yaw": deg_to_rad(max_ADS_yaw_in_degrees if aiming else max_hip_yaw_in_degrees),
		"pitch": deg_to_rad(max_ADS_pitch_in_degrees if aiming else max_hip_pitch_in_degrees),
		"roll": deg_to_rad(max_ADS_roll_in_degrees if aiming else max_hip_roll_in_degrees),
		"horizontal": max_ADS_horizontal_movement if aiming else max_hip_horizontal_movement,
		"vertical": max_ADS_veritcal_movement if aiming else max_hip_veritcal_movement,
	}

func _sway_weapon_on_move(limits: Dictionary) -> void:
	# Transform velocity into the player's local space (X = strafe, Y = vertical)
	var local_vel := player.global_transform.basis.inverse() * player.velocity
	var horizontal_sway_direction := local_vel.x
	var vertical_sway_direction := local_vel.y

	# Positional sway due to movement
	sway_horizontal -= horizontal_sway_direction * limits.horizontal * positional_sway_sensitivity_due_to_movement
	sway_vertical += vertical_sway_direction * limits.vertical * positional_sway_sensitivity_due_to_movement

	# Rotational sway due to movement
	sway_yaw -= horizontal_sway_direction * limits.yaw * rotational_sway_sensitivity_due_to_movement
	sway_pitch += vertical_sway_direction * limits.pitch * rotational_sway_sensitivity_due_to_movement
	sway_roll += horizontal_sway_direction * limits.roll * rotational_sway_sensitivity_due_to_movement

func _sway_weapon_on_look(delta: float, limits: Dictionary) -> void:
	var current_look_yaw := player.rotation.y
	var current_look_pitch := player.player_neck.rotation.x if player.player_neck else player.player_camera.rotation.x
	var delta_yaw := angle_difference(previous_yaw, current_look_yaw)
	var delta_pitch := angle_difference(previous_pitch, current_look_pitch)

	previous_yaw = current_look_yaw
	previous_pitch = current_look_pitch

	# Convert to angular velocity (rad/s) for frame-rate independence
	var safe_delta := maxf(delta, 0.0001)
	var yaw_vel := delta_yaw / safe_delta
	var pitch_vel := delta_pitch / safe_delta

	# Rotational sway due to look
	sway_yaw -= yaw_vel * limits.yaw * rotational_sway_sensitivity_due_to_look
	sway_pitch += pitch_vel * limits.pitch * rotational_sway_sensitivity_due_to_look
	sway_roll += yaw_vel * limits.roll * rotational_sway_sensitivity_due_to_look

	# Positional sway due to look
	sway_horizontal += yaw_vel * limits.horizontal * positional_sway_sensitivity_due_to_look
	sway_vertical += pitch_vel * limits.vertical * positional_sway_sensitivity_due_to_look

func _process(delta: float) -> void:
	if not weapon_hinge or not player or not player_info:
		return

	sway_yaw = 0.0
	sway_pitch = 0.0
	sway_roll = 0.0
	sway_horizontal = 0.0
	sway_vertical = 0.0

	var limits := _get_active_limits()
	_sway_weapon_on_move(limits)
	_sway_weapon_on_look(delta, limits)
	_apply_sway(delta, limits)

func _apply_sway(delta: float, limits: Dictionary) -> void:
	sway_yaw = clampf(sway_yaw, -limits.yaw, limits.yaw)
	sway_pitch = clampf(sway_pitch, -limits.pitch, limits.pitch)
	sway_roll = clampf(sway_roll, -limits.roll, limits.roll)
	sway_horizontal = clampf(sway_horizontal, -limits.horizontal, limits.horizontal)
	sway_vertical = clampf(sway_vertical, -limits.vertical, limits.vertical)

	var weight := 1.0 - exp(-sway_smoothness * delta)
	var target_yaw := lerpf(weapon_hinge.rotation.y, sway_yaw, weight)
	var target_pitch := lerpf(weapon_hinge.rotation.x, sway_pitch, weight)
	var target_roll := lerpf(weapon_hinge.rotation.z, sway_roll, weight)
	var target_horizontal := lerpf(weapon_hinge.position.x, sway_horizontal, weight)
	var target_vertical := lerpf(weapon_hinge.position.y, sway_vertical, weight)

	weapon_hinge.rotation = Vector3(target_pitch, target_yaw, target_roll)
	weapon_hinge.position = Vector3(target_horizontal, target_vertical, 0.0)
