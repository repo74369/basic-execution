class_name WeaponHUD
extends Control

@export var weapon_display:TextureRect
@export var current_ammo_display:Label
@export var max_ammo_display:Label
@export var weapon_name:Label

var current_ammo:int:
    set(value):
        current_ammo = value
        current_ammo_display.text = str(current_ammo)

var reserve_ammo:int:
    set(value):
        reserve_ammo = value
        max_ammo_display.text = str(reserve_ammo)

var current_weapon:WeaponBase:
    set(value):
        current_weapon = value
        if current_weapon:
            weapon_display.texture = current_weapon.weapon_data.ui_icon
            weapon_name.text = current_weapon.weapon_data.weapon_name.capitalize()
            current_ammo_display.text = str(current_weapon.current_mag)
            