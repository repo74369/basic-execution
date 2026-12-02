class_name DistructableComponent
extends Node

@export var target_root: Node3D ## Object to despawn (defaults to parent)
@export var damagable_component: DamagableComponent
@export var destroyed_scene: PackedScene
@export var vfx_scene: PackedScene

func _ready() -> void:
	if not target_root:
		target_root = get_parent() as Node3D
	if damagable_component:
		damagable_component.part_destroyed.connect(_on_died)

func _on_died() -> void:
	var world_parent := target_root.get_parent()
	if world_parent:
		if destroyed_scene:
			var broken := destroyed_scene.instantiate() as Node3D
			world_parent.add_child.call_deferred(broken)
			broken.global_transform = target_root.global_transform

		if vfx_scene:
			var vfx := vfx_scene.instantiate() as Node3D
			world_parent.add_child.call_deferred(vfx)
			vfx.global_position = target_root.global_position

	target_root.queue_free()

