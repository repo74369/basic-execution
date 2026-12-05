class_name InteractableComponent
extends Area3D

enum TRIGGER_MODE{TOUCH,INTERACT,BOTH}
enum TRIGGER_TYPE { INTERACT, TOUCH }

@export var interactable_name:String
@export var interaction_effects:Array[InteractionEffect]
@export var trigger_mode:TRIGGER_MODE
@export var deplete_on_used:bool = false
@export var free_owner_on_use:bool = false

signal interacted(interactor:Node3D,name:String)

const META_KEY = "interactable"

var _used:bool = false

func _ready() -> void:
    monitorable = true
    monitoring = false
    owner.set_meta(META_KEY,self)

func can_interact(interactor:Node3D,trigger_type:TRIGGER_TYPE):
    if deplete_on_used and _used:
        return false
    if trigger_mode == TRIGGER_MODE.TOUCH and trigger_type == TRIGGER_TYPE.INTERACT:
        return false
    if trigger_mode == TRIGGER_MODE.INTERACT and trigger_type == TRIGGER_TYPE.TOUCH:
        return false

    if interaction_effects:
        for effect in interaction_effects:
            if not effect.can_apply(interactor,trigger_type):
                return false
    return true


func interact(interactor:Node3D, trigger_type:TRIGGER_TYPE):
    if not can_interact(interactor,trigger_type):
        return
    for effect in interaction_effects:
        effect.apply_effect(interactor,trigger_type)
        # If any effect says free owner, quer the owner for free after applying all effects
        if effect.free_owner_on_use:
            free_owner_on_use = true
    interacted.emit(interactor,interactable_name)    
    _used = true
    if free_owner_on_use and owner:
        owner.queue_free()
