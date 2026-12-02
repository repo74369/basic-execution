class_name DamagableComponent
extends Node 

signal part_destroyed(impulse_direction:Vector3)

@export var health_component:HealthComponent

@export_category("Health Parameters")
## Damagable Component has their own health, this can be used in case for damagable objects or 
## for dismemberment systems where each limb can have it's own damagable component and health.
@export var use_health_params:bool
@export var component_max_health:float
@export var damage_multiplier:float

var _component_health:float

const META_KEY := &"damageable"

func _ready() -> void:
	get_parent().set_meta(META_KEY, self)
	_component_health = component_max_health

func take_damage(amount: float, hit_direction: Vector3) -> void:
	_component_health -= amount * damage_multiplier
	if health_component:
		health_component.take_damage(amount * damage_multiplier)
	if _component_health <= 0:
		part_destroyed.emit(hit_direction)
		
