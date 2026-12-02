class_name SurfaceData
extends Resource

@export_category("Bullet Hit Interaction")
@export var effect_overrides:Dictionary[HitEffects,HitEffects]

@export_category("Other Physics Interaction")
@export var collision_sound:AudioStream
@export var collision_vfx:PackedScene