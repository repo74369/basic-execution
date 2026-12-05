class_name InteractionEffect
extends Resource

@export var free_owner_on_use:bool = false

func can_apply(interactor:Node3D,trigger_type:InteractableComponent.TRIGGER_TYPE):
    pass

func apply_effect(target:Node3D,trigger_type:InteractableComponent.TRIGGER_TYPE):
    pass