class_name InteractableController
extends Node

@export var interaction_ray:RayCast3D
@export var interaction_area:Area3D
@export var use_owner_as_parent:bool = true

signal focused(interactable:Node3D,name:String)
signal unfocused(interactable:Node3D,name:String)
signal interacted(interactable:Node3D,name:String)

var parent:Node3D
var _focused:bool = false

func _ready() -> void:
    if not interaction_ray and not interaction_area:
        push_error("Atleast one interaction detector is requierd for controller to work properly")
    if  interaction_area:
        interaction_area.body_entered.connect(_on_interaction_body_entered)
    if use_owner_as_parent:
        parent = owner
    else:
        parent = get_parent()

func _on_interaction_body_entered(body:Node3D):
    var interactable_component:InteractableComponent = null
    if body is InteractableComponent:
        interactable_component = body
    elif body.has_meta(InteractableComponent.META_KEY):
        interactable_component = body.get_meta(InteractableComponent.META_KEY) as InteractableComponent
    if interactable_component and interactable_component.trigger_mode != InteractableComponent.TRIGGER_MODE.INTERACT:
        interactable_component.interact(parent,InteractableComponent.TRIGGER_TYPE.TOUCH)

func _physics_process(delta: float) -> void:
    var interactable_component:InteractableComponent
    if interaction_ray and interaction_ray.is_colliding():
        var collider = interaction_ray.get_collider()
        if collider is InteractableComponent:
            interactable_component = collider
        elif collider.has_meta(InteractableComponent.META_KEY):
            interactable_component = collider.get_meta(InteractableComponent.META_KEY)
        if interactable_component and interactable_component.trigger_mode != InteractableComponent.TRIGGER_MODE.TOUCH:
            if not _focused:
                _focused = true
                focused.emit(interactable_component,interactable_component.interactable_name)
            if Input.is_action_just_pressed("interact"):
                interactable_component.interact(parent,InteractableComponent.TRIGGER_TYPE.INTERACT)
                interacted.emit(interactable_component,interactable_component.interactable_name)
    else:
        if _focused:
            _focused = false
            unfocused.emit(interactable_component,interactable_component.interactable_name)
