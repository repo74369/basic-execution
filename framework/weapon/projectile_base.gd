class_name ProjectileBase
extends Node3D

signal hit(collider:Object, hit_position:Vector3, hit_normal:Vector3, travelled_distance:float, origin_position:Vector3)

@export var shape_cast_3d:ShapeCast3D
@export var effected_by_gravity:bool = false
@export var custom_gravity:float = -9.8
@export var mass:float = 1.0

var velocity:Vector3
var max_range:float = 150.0
var _distance_travelled:float = 0.0
var origin_position:Vector3

func _ready() -> void:
	origin_position = global_position

func launch_projectile(
	start_position:Vector3,
	direction:Vector3,
	speed:float,
	p_max_range:float,
	exclude_rids:Array[RID],
	hit_mask:int = 1
):
	global_position = start_position
	velocity = direction.normalized() * speed
	max_range = p_max_range
	for rid in exclude_rids:
		shape_cast_3d.add_exception_rid(rid)
	shape_cast_3d.collide_with_areas = true
	shape_cast_3d.collide_with_bodies = true
	shape_cast_3d.collision_mask = hit_mask
	_distance_travelled = 0.0
	origin_position = start_position

func _physics_process(delta: float) -> void:
	var accel := Vector3(0.0, custom_gravity, 0.0) if effected_by_gravity else Vector3.ZERO

	# 1. Displacement: s = u*t + 0.5*g*t^2
	var step := velocity * delta + 0.5 * accel * delta * delta

	# 2. Velocity: v = u + g*t
	velocity += accel * delta

	var step_length := step.length()
	if is_zero_approx(step_length):
		return

	# Look towards the movement direction
	look_at(global_position + step, Vector3.UP)
	# Sweep ShapeCase3D First (target_positon is in local space)
	shape_cast_3d.target_position = shape_cast_3d.to_local(shape_cast_3d.global_position+step)
	shape_cast_3d.force_shapecast_update()
	if shape_cast_3d.is_colliding():
		var hit_normal := shape_cast_3d.get_collision_normal(0)
		var collider := shape_cast_3d.get_collider(0)
		var hit_position := shape_cast_3d.get_collision_point(0)

		# Check if collision happened at spawn
		if hit_normal.is_zero_approx():
			hit_position = global_position
			hit_normal = -velocity.normalized()

		_distance_travelled += global_position.distance_to(hit_position)
		hit.emit(collider, hit_position, hit_normal, _distance_travelled, origin_position)

	global_position += step
	_distance_travelled += step_length
	if _distance_travelled >= max_range:
		queue_free()

	
