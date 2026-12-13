@tool
class_name WeaponAnimationComponent
extends Node

enum WeaponAnimationState {ACTIVE, EQUIPPING, UNEQUIPPING, RELOADING}
enum LocomotionState {IDLE, WALK, SPRINT}

signal equip_finished
signal unequip_finished
signal fire_finished
signal reload_finished

@export var anim_tree: AnimationTree
@export var blend_tree_state_name: StringName = &"BlendTree"
@export var fire_one_shot_name: StringName = &"FireOneShot"

@export_category("Exposed for manual testing, reset before play")
@export var locomotion_state: LocomotionState = LocomotionState.IDLE
@export var weapon_anim_state: WeaponAnimationState = WeaponAnimationState.ACTIVE
@export var is_crouching: bool = false
@export var is_aiming: bool = false
@export var _is_sliding: bool = false
@export var request_fire: bool = false:
	set(value):
		request_fire = value
		if value and is_node_ready() and anim_tree and anim_tree.active:
			play_fire()
			await fire_finished
			request_fire = false

var _fire_request_path: StringName

func _ready() -> void:
	assert(anim_tree != null, "WeaponAnimationComponent requires an AnimationTree.")
	_fire_request_path = StringName("parameters/%s/%s/request" % [blend_tree_state_name, fire_one_shot_name])

	var root_sm := anim_tree.tree_root as AnimationNodeStateMachine
	assert(root_sm != null and root_sm.has_node(blend_tree_state_name),
		"Missing state '%s' in root StateMachine." % blend_tree_state_name)

	var blend_tree := root_sm.get_node(blend_tree_state_name) as AnimationNodeBlendTree
	assert(blend_tree != null and blend_tree.has_node(fire_one_shot_name),
		"Missing OneShot node '%s' in BlendTree '%s'." % [fire_one_shot_name, blend_tree_state_name])

	anim_tree.animation_finished.connect(_on_animation_finished)

func _on_animation_finished(anim_name: String) -> void:
	match anim_name:
		"fire":
			fire_finished.emit()
		"equip":
			weapon_anim_state = WeaponAnimationState.ACTIVE
			equip_finished.emit()
		"unequip":
			if weapon_anim_state == WeaponAnimationState.EQUIPPING:
				weapon_anim_state = WeaponAnimationState.ACTIVE
				equip_finished.emit()
			else:
				weapon_anim_state = WeaponAnimationState.ACTIVE
				unequip_finished.emit()
		"reload":
			weapon_anim_state = WeaponAnimationState.ACTIVE
			reload_finished.emit()

func set_crouching(crouching: bool) -> void:
	is_crouching = crouching

func set_aiming(aiming: bool) -> void:
	is_aiming = aiming

func set_locomotion_state(_state: LocomotionState) -> void:
	locomotion_state = _state

func set_sliding(state: bool) -> void:
	_is_sliding = state

func play_reload() -> void:
	weapon_anim_state = WeaponAnimationState.RELOADING

func play_equip() -> void:
	weapon_anim_state = WeaponAnimationState.EQUIPPING
	anim_tree.advance(0.0)

func play_unequip() -> void:
	weapon_anim_state = WeaponAnimationState.UNEQUIPPING

func play_fire() -> void:
	anim_tree.set(_fire_request_path, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)

func reset_state() -> void:
	weapon_anim_state = WeaponAnimationState.ACTIVE
	anim_tree.set(_fire_request_path, AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
	var playback := anim_tree.get("parameters/playback") as AnimationNodeStateMachinePlayback
	if playback:
		playback.start(blend_tree_state_name)

func is_idle() -> bool: return locomotion_state == LocomotionState.IDLE
func is_walking() -> bool: return locomotion_state == LocomotionState.WALK
func is_sprinting() -> bool: return locomotion_state == LocomotionState.SPRINT
func is_active() -> bool: return weapon_anim_state == WeaponAnimationState.ACTIVE
func is_equipping() -> bool: return weapon_anim_state == WeaponAnimationState.EQUIPPING
func is_unequipping() -> bool: return weapon_anim_state == WeaponAnimationState.UNEQUIPPING
func is_reloading() -> bool: return weapon_anim_state == WeaponAnimationState.RELOADING
func is_sliding() -> bool: return _is_sliding
