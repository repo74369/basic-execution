class_name WeaponManager
extends Node

@export var weapon_inventory:Dictionary[WeaponData.WEAPON_SLOT,WeaponBase] = {
    WeaponData.WEAPON_SLOT.PRIMARY:null,
    WeaponData.WEAPON_SLOT.SECONDARY:null,
    WeaponData.WEAPON_SLOT.TERTIARY:null,
    WeaponData.WEAPON_SLOT.SPECIAL:null
}
@export var ammo_reserve:Dictionary[AmmoType,int] = {}

var active_weapon_slot:WeaponData.WEAPON_SLOT


const META_KEY = 'weapon_manager'


func _ready() -> void:
    owner.set_meta(META_KEY,self)
    # In case the parent is not the owner
    get_parent().set_meta(META_KEY,self)
    for weapon_slot in weapon_inventory:
        if weapon_inventory[weapon_slot]:
            active_weapon_slot = weapon_slot
            break

func has_weapon(weapon_data:WeaponData):
    if weapon_inventory.get(weapon_data.weapon_slot).weapon_data == weapon_data:
        return true
    return false

func needs_ammo(weapon_data:WeaponData):
    if ammo_reserve.get(weapon_data) < weapon_data.ammo_type.max_reserve:
        return true
    return false

func add_ammo(weapon_data:WeaponData,ammo_refill_count:int):
    var current_ammo = ammo_reserve.get(weapon_data)
    if current_ammo:
        # Always check if needs ammo, else ammo_to_add can end up negative
        var ammo_to_add = weapon_data.ammo_type.max_reserve - current_ammo if needs_ammo(weapon_data) else 0
        ammo_reserve.set(weapon_data,clampi(current_ammo+ammo_to_add,0,weapon_data.ammo_type.max_reserve))
        return ammo_to_add
    else:
        ammo_reserve.set(weapon_data,clampi(ammo_refill_count,0,weapon_data.ammo_type.max_reserve))
        return ammo_refill_count if ammo_refill_count < weapon_data.ammo_type.max_reserve else weapon_data.ammo_type.max_reserve

func get_active_weapon():
    if not active_weapon_slot:
        push_error("No active weapon set")
        return null
    return weapon_inventory[active_weapon_slot]
    

func _equip_weapon_at_slot(slot:WeaponData.WEAPON_SLOT):
    if weapon_inventory[slot]:
        pass

func _equip_next_weapon():
    pass

func _equip_previous_weapon():
    pass



func equip_or_swap(weapon_data:WeaponData):
    pass
