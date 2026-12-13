class_name WeaponManager
extends Node

@export var weapon_holder: Node3D
@export var player_camera: Camera3D
@export var player_info: PlayerInfo
@export var throw_force: float = 10.0
@export var use_unequip_animation: bool = true
@export_flags_3d_physics var collision_mask: int = 1

@export var weapon_inventory: Dictionary[WeaponData.WEAPON_SLOT, WeaponBase] = {
	WeaponData.WEAPON_SLOT.PRIMARY: null,
	WeaponData.WEAPON_SLOT.SECONDARY: null,
	WeaponData.WEAPON_SLOT.TERTIARY: null,
	WeaponData.WEAPON_SLOT.SPECIAL: null
}


var active_weapon_slot: WeaponData.WEAPON_SLOT:
	set(value):
		active_weapon_slot = value
		var active_weapon := get_active_weapon()
		if player_info:
			player_info.current_weapon = active_weapon
			player_info.weapon_changed.emit(active_weapon)
			if active_weapon and active_weapon.weapon_data:
				player_info.ammo_changed.emit(
					active_weapon.current_mag,
					player_info.ammo_reserve.get(active_weapon.weapon_data.ammo_type, 0)
				)

const META_KEY = 'weapon_manager'
var _parent: Node3D
var _auto_fire_timer: float = 0.0
var _single_shot_fire_lock: bool = false
var _equip_request_id: int = 0
var _target_slot: WeaponData.WEAPON_SLOT

func _ready() -> void:
	var active_weapon_set = false
	owner.set_meta(META_KEY, self)
	# In case the parent is not the owner
	get_parent().set_meta(META_KEY, self)
	_parent = get_parent() as Node3D
	if not player_info:
		if _parent is FPSPlayer:
			player_info = (_parent as FPSPlayer).player_info
		elif owner is FPSPlayer:
			player_info = (owner as FPSPlayer).player_info
	for weapon_slot in weapon_inventory:
		if weapon_inventory[weapon_slot]:
			if not active_weapon_set:
				active_weapon_slot = weapon_slot
				active_weapon_set = true
			weapon_inventory[weapon_slot].fired.connect(_on_weapon_fired)
	_target_slot = active_weapon_slot

func has_weapon(weapon_data: WeaponData):
	if weapon_inventory.get(weapon_data.weapon_slot).weapon_data == weapon_data:
		return true
	return false

func needs_ammo(weapon_data: WeaponData) -> bool:
	if not player_info or not weapon_data or not weapon_data.ammo_type:
		return false
	return player_info.ammo_reserve.get(weapon_data.ammo_type, 0) < weapon_data.ammo_type.max_reserve

func add_ammo(weapon_data: WeaponData, ammo_refill_count: int) -> int:
	if not player_info or not weapon_data or not weapon_data.ammo_type or ammo_refill_count <= 0:
		return 0
	var ammo_type := weapon_data.ammo_type
	var current_ammo: int = player_info.ammo_reserve.get(ammo_type, 0)
	var space_left := maxi(ammo_type.max_reserve - current_ammo, 0)
	var ammo_added := mini(ammo_refill_count, space_left)
	if ammo_added > 0:
		player_info.ammo_reserve[ammo_type] = current_ammo + ammo_added
		var active_weapon := get_active_weapon()
		if active_weapon and active_weapon.weapon_data and active_weapon.weapon_data.ammo_type == ammo_type:
			player_info.ammo_changed.emit(active_weapon.current_mag, player_info.ammo_reserve[ammo_type])
	return ammo_added

func get_active_weapon() -> WeaponBase:
	return weapon_inventory.get(active_weapon_slot, null)
	

func _cycle_weapon(direction: int) -> void:
	var slots := weapon_inventory.keys()
	if slots.is_empty():
		return

	var start_slot := _target_slot if weapon_inventory.has(_target_slot) else active_weapon_slot
	var current_idx := slots.find(start_slot)
	if current_idx == -1:
		current_idx = 0

	for i in range(1, slots.size()):
		var target_idx := posmod(current_idx + i * direction, slots.size())
		var candidate_slot: WeaponData.WEAPON_SLOT = slots[target_idx]
		if weapon_inventory[candidate_slot] != null:
			_equip_weapon_at_slot(candidate_slot)
			return

func _equip_weapon_at_slot(slot: WeaponData.WEAPON_SLOT) -> void:
	if not weapon_inventory[slot] or _target_slot == slot:
		return

	_equip_request_id += 1
	var request_id := _equip_request_id
	_target_slot = slot
	_single_shot_fire_lock = false
	if player_info:
		player_info.is_aiming = false

	var current_weapon := weapon_inventory.get(active_weapon_slot) as WeaponBase
	if current_weapon:
		current_weapon.cancel_actions()
		if use_unequip_animation:
			current_weapon.play_unequip_animation()
			await current_weapon.unequiped
			if request_id != _equip_request_id:
				return # Newer switch requested while unequipping
		current_weapon.hide()

	active_weapon_slot = slot
	var next_weapon := weapon_inventory[slot]
	next_weapon.cancel_actions()
	next_weapon.play_equip_animation()
	next_weapon.show()


func _equip_next_weapon() -> void:
	_cycle_weapon(1)

func _equip_previous_weapon() -> void:
	_cycle_weapon(-1)

func _on_weapon_fired(hip_recoil_kick: Vector2, aim_recoil_kick: Vector2) -> void:
	if not player_info:
		return
	player_info.recoil_weapon.emit(hip_recoil_kick if not player_info.is_aiming else aim_recoil_kick)
	player_info.ammo_changed.emit(get_active_weapon().current_mag, player_info.ammo_reserve.get(get_active_weapon().weapon_data.ammo_type,0))

func equip_or_swap(weapon_data: WeaponData):
	# Instantiate new weapon
	var weapon = load(weapon_data.weapon_scene_path).instantiate()
	if not weapon or weapon is not WeaponBase:
		return
	if not weapon_holder:
		push_error("weapon pickup will not work without a valid weapon holder")
	weapon_holder.add_child(weapon)
	if not weapon_inventory[weapon_data.weapon_slot]:
		weapon_inventory[weapon_data.weapon_slot] = weapon
	else:
		_throw_weapon(weapon_data.weapon_slot)
		weapon_inventory[weapon_data.weapon_slot] = weapon
	if not weapon_inventory[active_weapon_slot]:
		_equip_weapon_at_slot(weapon_data.weapon_slot)
	weapon.fired.connect(_on_weapon_fired)

func _throw_weapon(slot: WeaponData.WEAPON_SLOT):
	var weapon = weapon_inventory[slot]
	if weapon:
		# Spawn the weapon pickup scene and drop it in the world
		var weapon_pickup = load(weapon.weapon_data.pickup_scene_path).instantiate()
		if weapon_pickup:
			get_tree().current_scene.add_child(weapon_pickup)
			var forward_direction := -_parent.global_transform.basis.z
			if weapon_holder:
				forward_direction = - weapon_holder.global_transform.basis.z
			if weapon_pickup is RigidBody3D:
				weapon_pickup.apply_impulse(forward_direction * throw_force)
			elif weapon_pickup is Node3D:
				var default_drop_distance: float = 1.0
				weapon_pickup.global_position = weapon_pickup.global_position + forward_direction * default_drop_distance
		# Free existing weapon and set slot to null				
		weapon.queue_free()
		weapon_inventory[slot] = null

func throw_current_weapon():
	if weapon_inventory[active_weapon_slot] == null:
		return
	_throw_weapon(active_weapon_slot)
	for slot in weapon_inventory.keys():
		if slot != active_weapon_slot and weapon_inventory[slot] != null:
			_equip_weapon_at_slot(slot)
			break

func _fire():
	if player_camera:
		weapon_inventory[active_weapon_slot].fire(player_camera.global_position,
																- player_camera.global_transform.basis.z,
																[_parent.get_rid()],
																collision_mask)
	else:
		weapon_inventory[active_weapon_slot].fire(weapon_holder.global_position,
																- weapon_holder.global_transform.basis.z,
																[_parent.get_rid()],
																collision_mask)

func _sync_weapon_animation(weapon: WeaponBase) -> void:
	if not player_info or not weapon or not weapon.weapon_animation_component:
		return
	var anim := weapon.weapon_animation_component
	anim.set_crouching(player_info.is_crouching)
	anim.set_aiming(player_info.is_aiming)
	anim.set_sliding(player_info.is_sliding)
	anim.set_locomotion_state(_resolve_locomotion_state())

func _resolve_locomotion_state() -> WeaponAnimationComponent.LocomotionState:
	if not player_info.is_on_floor or player_info.velocity.length() <= 0.1:
		return WeaponAnimationComponent.LocomotionState.IDLE
	if player_info.is_sprinting:
		return WeaponAnimationComponent.LocomotionState.SPRINT
	return WeaponAnimationComponent.LocomotionState.WALK

func _physics_process(delta: float) -> void:
	if player_info:
		if player_info.next_weapon_pressed:
			_equip_next_weapon()
		if player_info.previous_weapon_pressed:
			_equip_previous_weapon()

	var active_weapon: WeaponBase = get_active_weapon()
	_sync_weapon_animation(active_weapon)
	if not active_weapon:
		if player_info:
			player_info.is_reloading = false
		return

	if not player_info:
		return

	player_info.is_reloading = active_weapon.is_reload_active
	var is_reserve_ammo_available:bool = player_info.ammo_reserve.get(active_weapon.weapon_data.ammo_type,0) > 0
	if player_info.reload_pressed and active_weapon.can_reload() and is_reserve_ammo_available:
		player_info.is_reloading = true
		player_info.is_aiming = false
		player_info.ammo_reserve[active_weapon.weapon_data.ammo_type] = await active_weapon.reload(player_info.ammo_reserve[active_weapon.weapon_data.ammo_type])
		player_info.ammo_changed.emit(active_weapon.current_mag, player_info.ammo_reserve[active_weapon.weapon_data.ammo_type])

	# Full Auto fire logic
	if player_info.fire_held and \
		active_weapon.weapon_data.fire_type == WeaponData.FIRE_TYPE.FULL_AUTO:
		if _auto_fire_timer >= 1.0 / active_weapon.weapon_data.fire_rate:
			_auto_fire_timer = 0.0
			_fire()
	_auto_fire_timer += delta
	# make sure _auto_fire_timer does not go out of bounds
	if _auto_fire_timer > 1.0 / active_weapon.weapon_data.fire_rate:
		_auto_fire_timer = 1.0 / active_weapon.weapon_data.fire_rate

	# Tap fire logic
	if player_info.fire_pressed:
		_handle_tap_fire(active_weapon)


func _handle_tap_fire(active_weapon: WeaponBase) -> void:
	match active_weapon.weapon_data.fire_type:
		WeaponData.FIRE_TYPE.SEMI_AUTO:
			_fire()
		WeaponData.FIRE_TYPE.BURST_FIRE:
			for burst_i in range(active_weapon.weapon_data.burst_count):
				_fire()
		WeaponData.FIRE_TYPE.SINGLE_SHOT:
			if not _single_shot_fire_lock:
				_fire()
				_single_shot_fire_lock = true
				await active_weapon.fire_finished
				_single_shot_fire_lock = false
