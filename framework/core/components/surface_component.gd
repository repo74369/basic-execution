class_name SurfaceComponent
extends Node

const META_KEY := &"surface_data"

@export var surface_data: SurfaceData

func _ready() -> void:
	if surface_data:
		get_parent().set_meta(META_KEY, surface_data)