class_name PlayerHUD
extends Control

var player:FPSPlayer
var player_info:PlayerInfo

@export var health_bar:ProgressBar
@export var stamina_bar:ProgressBar
@export var armor_bar:ProgressBar
@export var weapon_hud:WeaponHUD

func _ready() -> void:
	if owner is FPSPlayer:
		player = owner
		player_info = player.player_info
		player_info.weapon_changed.connect(_on_weapon_changed)
		player_info.ammo_changed.connect(_on_ammo_changed)
	elif get_parent() is FPSPlayer:
		player = get_parent()
		player_info = player.player_info
		player_info.weapon_changed.connect(_on_weapon_changed)
		player_info.ammo_changed.connect(_on_ammo_changed)
	else:
		push_error("owner or parent must be FPSPlayer")

	if health_bar:
		health_bar.max_value = player_info.max_health
		health_bar.value = player_info.health
		player_info.health_changed.connect(_on_health_changed)
		
	if stamina_bar:
		stamina_bar.max_value = player_info.max_stamina
		stamina_bar.value = player_info.stamina
		player_info.stamina_changed.connect(_on_stamina_changed)
	if armor_bar:
		armor_bar.max_value = player_info.max_armor
		armor_bar.value = player_info.armor
		player_info.armor_changed.connect(_on_armor_changed)
	
	if weapon_hud:
		weapon_hud.current_weapon = player_info.current_weapon
		weapon_hud.reserve_ammo = player_info.ammo_reserve.get(player_info.current_weapon.weapon_data.ammo_type, 0)

	# Set mouse filter to ignore mouse events
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_health_changed(health: float) -> void:
	health_bar.value = health
	
func _on_stamina_changed(stamina: float) -> void:
	stamina_bar.value = stamina
	
func _on_armor_changed(armor: float) -> void:
	armor_bar.value = armor
	
func _on_weapon_changed(weapon: WeaponBase) -> void:
	weapon_hud.current_weapon = weapon
	weapon_hud.current_ammo = weapon.current_mag
	weapon_hud.reserve_ammo = player_info.ammo_reserve.get(weapon.weapon_data.ammo_type, 0)

func _on_ammo_changed(current_ammo: int, reserve_ammo: int) -> void:
	if weapon_hud:
		weapon_hud.current_ammo = current_ammo
		weapon_hud.reserve_ammo = reserve_ammo
		
