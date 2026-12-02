class_name PhysicsUtils
extends RefCounted



static func accelerate_toward(current_velocity: Vector3, target_velocity: Vector3, accel_rate: float, delta: float) -> Vector3:
    var diff = target_velocity - current_velocity
    var diff_length = diff.length()
    if diff_length > 0:
        var accel = diff.normalized() * min(diff_length / delta, accel_rate)
        return accel
    return Vector3.ZERO

static func character_accelerate_toward(character:CharacterBody3D, target_velocity: Vector3, accel_rate: float, delta: float) -> void:
    var diff = target_velocity - character.velocity 
    var diff_length = diff.length()
    if diff_length > 0:
        var accel = diff.normalized() * min(diff_length / delta, accel_rate)
        character.velocity += accel * delta

static func apply_force_to_body(body:Node3D,magnitude:float,direction:Vector3,position:Vector3 = Vector3.ZERO)->void:
    if body is not PhysicsBody3D:
        print("Body is not a PhysicsBody3D")
        return
    var force = direction.normalized() * magnitude
    if position:
        body.apply_force(force,position)
    else:
        body.apply_central_force(force)

static func apply_impulse_to_body(body:Node3D,magnitude:float,direction:Vector3,position:Vector3 = Vector3.ZERO)->void:
    if body is not PhysicsBody3D:
        print("Body is not a PhysicsBody3D")
        return
    var impulse = direction.normalized() * magnitude
    if position:
        body.apply_impulse(impulse,position)
    else:
        body.apply_central_impulse(impulse)