extends Node3D
class_name WeaponBase

@export var weapon_data: WeaponData
@export var fire_point: Marker3D

@export var muzzle_flash_scene: PackedScene
@export var shell_scene: PackedScene

@export var weapon_animation_component: WeaponAnimationComponent

signal fired(hip_recoil_kick: Vector2, aim_recoil_kick: Vector2)
signal fire_finished
signal reloaded
signal ammo_changed(current_mag: int, mag_size: int)
signal dry_fired
signal equiped
signal unequiped

var current_mag: int
var can_fire: bool = false
var is_reload_active: bool = false

func _ready() -> void:
	current_mag = weapon_data.mag_size
	ammo_changed.emit(current_mag, weapon_data.mag_size)

func can_trigger() -> bool:
	if is_reload_active:
		return false
	return true

func can_reload() -> bool:
	if is_reload_active:
		return false
	return current_mag < weapon_data.mag_size

func _get_max_range() -> float:
	if weapon_data and weapon_data.damage_curve:
		return weapon_data.damage_curve.max_domain
	return weapon_data.max_range # Fallback if no curve is assigned

func _get_damage_at_distance(distance: float) -> float:
	if weapon_data and weapon_data.damage_curve:
		var clamped_dist := clampf(distance, weapon_data.damage_curve.min_domain, weapon_data.damage_curve.max_domain)
		return weapon_data.damage_curve.sample(clamped_dist)
	return weapon_data.base_damage

func _hit_scan_fire(aim_origin: Vector3,
					aim_direction: Vector3,
					exclude_rids: Array[RID],
					hit_mask: int) -> void:
	var max_range := _get_max_range()
	var target_pos: Vector3 = aim_origin + aim_direction * max_range
	var space_state := get_world_3d().direct_space_state
	var camera_ray_query := PhysicsRayQueryParameters3D.create(aim_origin, target_pos, hit_mask, exclude_rids)
	var camera_ray_result := space_state.intersect_ray(camera_ray_query)
	var actual_target_pos := target_pos
	var actual_origin := fire_point.global_position
	if camera_ray_result:
		actual_target_pos = camera_ray_result.position
	var actual_ray_query := PhysicsRayQueryParameters3D.create(actual_origin, actual_target_pos, hit_mask, exclude_rids)
	var bullet_ray_result := space_state.intersect_ray(actual_ray_query)
	if bullet_ray_result:
		var hit_object: Node = bullet_ray_result["collider"]
		var hit_normal: Vector3 = bullet_ray_result["normal"]
		var hit_position: Vector3 = bullet_ray_result["position"]
		_process_hit(hit_object, hit_normal, hit_position, actual_origin, weapon_data.explode_on_hit)

func _projectile_fire(aim_origin: Vector3,
					aim_direction: Vector3,
					exclude_rids: Array[RID],
					hit_mask: int) -> void:
	var max_range := _get_max_range()
	var projectile_scene: PackedScene = weapon_data.projectile_scene
	var projectile_speed: float = weapon_data.projectile_speed
	var projectile = projectile_scene.instantiate()
	if projectile is ProjectileBase:
		projectile.hit.connect(_on_projectile_hit)
		projectile.launch_projectile(
			aim_origin,
			aim_direction,
			projectile_speed,
			max_range,
			exclude_rids,
			hit_mask
		)

func _get_correct_hit_effects(default_hit_effect: HitEffects, surface_data: SurfaceData) -> HitEffects:
	if not surface_data or not surface_data.effect_overrides:
		return default_hit_effect
	return surface_data.effect_overrides.get(default_hit_effect, default_hit_effect)

func _process_hit(hit_object: Node3D, hit_normal: Vector3, hit_position: Vector3, bullet_origin: Vector3, explode_on_hit: bool = false) -> void:
	## Damage Dealing Logic
	if explode_on_hit:
		_process_explode(hit_position, hit_normal)
	else:
		var damage_component: DamagableComponent = hit_object.get_meta(DamagableComponent.META_KEY)
		var distance: float = bullet_origin.distance_to(hit_position)
		var damage: float = _get_damage_at_distance(distance)
		if damage_component:
			damage_component.take_damage(damage, hit_position - bullet_origin)
	
		## Apply impulse to rigid bodies
		var direction = (hit_position - bullet_origin).normalized()
		var magnitude = damage * weapon_data.damage_to_impulse_ratio
		PhysicsUtils.apply_impulse_to_body(hit_object, magnitude, direction, hit_position)

	## Hit Effects Logic
	if not weapon_data.default_hit_effect:
		return
	var surface_component: SurfaceComponent = hit_object.get_meta(SurfaceComponent.META_KEY)
	if surface_component:
		var surface_data: SurfaceData = surface_component.surface_data
		var hit_effect: HitEffects = _get_correct_hit_effects(weapon_data.default_hit_effect, surface_data)
		if hit_effect:
			# VFX
			_spawn_hit_vfx(hit_effect.hit_vfx, hit_position, hit_normal)
			# SFX
			_play_hit_sound_3d(hit_effect.hit_sound, hit_position)
			# Decal
			_spawn_decal(hit_effect.bullet_decal, hit_position, hit_normal)

func _process_explode(explode_origin: Vector3, normal: Vector3 = Vector3.ZERO) -> void:
	## Cast a sphere to find all DamagableComponents within the radius and deal damage based on the distance from the center
	var space_state = get_world_3d().direct_space_state
	var shape_query_params = PhysicsShapeQueryParameters3D.new()
	var shape: SphereShape3D = SphereShape3D.new()
	shape_query_params.shape = shape
	shape.radius = weapon_data.explosion_radius
	shape_query_params.transform = Transform3D(Basis(), explode_origin)
	shape_query_params.collision_mask = weapon_data.hit_mask
	var collision_results = space_state.intersect_shape(shape_query_params)
	for collision in collision_results:
		var hit_object: Node = collision["collider"]
		var hit_position: Vector3 = collision["position"]
		var damagable_component: DamagableComponent = hit_object.get_meta(DamagableComponent.META_KEY)
		if damagable_component:
			var distance: float = position.distance_to(hit_position)
			var damage: float = weapon_data.explosion_damage - (distance * weapon_data.damage_falloff_rate)
			damagable_component.take_damage(damage, hit_position - position)
			## Apply Impulse
			var direction = (hit_position - explode_origin).normalized()
			var magnitude = damage * weapon_data.damage_to_impulse_ratio
			PhysicsUtils.apply_impulse_to_body(hit_object, magnitude, direction, hit_position)

func _play_hit_sound_3d(sound: AudioStream, position: Vector3):
	pass

func _play_hit_sound(sound: AudioStream):
	pass

func _spawn_hit_vfx(vfx_scene: PackedScene, position: Vector3, direction: Vector3) -> void:
	if not vfx_scene:
		return
	pass

func _spawn_decal(decal_scene: PackedScene, position: Vector3, normal: Vector3, alive_time: float = 10.0) -> void:
	if not decal_scene:
		return
	pass


func _on_projectile_hit(collider: Object, hit_position: Vector3, hit_normal: Vector3, travelled_distance: float, origin_position: Vector3) -> void:
	if collider is Node3D:
		_process_hit(collider, hit_normal, hit_position, origin_position, weapon_data.explode_on_hit)

func play_equip_animation() -> void:
	weapon_animation_component.play_equip()
	await weapon_animation_component.equip_finished
	equiped.emit()

func play_unequip_animation() -> void:
	weapon_animation_component.play_unequip()
	await weapon_animation_component.unequip_finished
	unequiped.emit()

func _dry_fire():
	pass

func fire(aim_origin: Vector3,
		aim_direction: Vector3,
		exclude_rids: Array[RID],
		hit_mask: int) -> void:
	if current_mag <= 0:
		_dry_fire()
		dry_fired.emit()
		return
	if weapon_data.weapon_type == weapon_data.WEAPON_TYPE.HITSCAN:
		_hit_scan_fire(aim_origin, aim_direction, exclude_rids, hit_mask)
	elif weapon_data.weapon_type == weapon_data.WEAPON_TYPE.PROJECTILE:
		_projectile_fire(aim_origin, aim_direction, exclude_rids, hit_mask)
	current_mag -= 1
	ammo_changed.emit(current_mag, weapon_data.mag_size)
	fired.emit(weapon_data.hip_recoil_kick, weapon_data.aim_recoil_kick)
	weapon_animation_component.play_fire()
	await weapon_animation_component.fire_finished
	fire_finished.emit()

func reload(reserve_amount: int) -> int:
	if not can_reload():
		return reserve_amount
	is_reload_active = true
	weapon_animation_component.play_reload()
	await weapon_animation_component.reload_finished
	var difference = weapon_data.mag_size - current_mag
	var refill = min(difference, reserve_amount)
	current_mag += refill
	ammo_changed.emit(current_mag, weapon_data.mag_size)
	is_reload_active = false
	reloaded.emit()
	return reserve_amount - refill

func cancel_actions() -> void:
	is_reload_active = false
	if weapon_animation_component:
		weapon_animation_component.reset_state()
