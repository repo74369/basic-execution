class_name WeaponInteractionEffect
extends InteractionEffect

@export var weapon_data:WeaponData
@export var ammo_refill_count:int= 15

func can_apply(interactor: Node3D, trigger_type: InteractableComponent.TRIGGER_TYPE) -> bool:
    var wm := interactor.get_meta(WeaponManager.META_KEY) as WeaponManager
    if not wm:
        return false
    if trigger_type == InteractableComponent.TRIGGER_TYPE.TOUCH:
        # Only auto-pickup ammo if the player already owns this weapon and needs ammo
        return wm.has_weapon(weapon_data) and wm.needs_ammo(weapon_data)
    else:
        # INTERACT: allow picking up/swapping the weapon
        return true
func apply(interactor: Node3D, trigger_type: InteractableComponent.TRIGGER_TYPE) -> void:
    free_owner_on_use = true
    var wm := interactor.get_meta(WeaponManager.META_KEY) as WeaponManager
    if not wm:
        return
    if trigger_type == InteractableComponent.TRIGGER_TYPE.TOUCH:
        wm.add_ammo(weapon_data, ammo_refill_count)
    else:
        wm.equip_or_swap(weapon_data)