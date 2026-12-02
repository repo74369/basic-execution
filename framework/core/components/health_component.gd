class_name HealthComponent
extends Node

@export var max_health:float

signal health_changed(current_health:float)
signal health_depleted()

var _health:float

func _initialize(amount:float) -> void:
    _health = amount

func _ready() -> void:
    if not _health:
        _health = max_health

func take_damage(amount:float) -> void:
    _health -= amount
    health_changed.emit(_health)
    if _health <= 0:
        health_depleted.emit()

func heal(amount:float) -> void:
    _health += amount
    if _health > max_health:
        _health = max_health
    health_changed.emit(_health)

func get_health() -> float:
    return _health

func set_health(amount:float) -> void:
    _health = amount