class_name PlayerInfo
extends Resource

@export_category("Player Stats")
@export var max_health: float = 100.0
@export var max_stamina: float = 100.0
@export var max_armor: float = 100.0
@export var max_walk_speed: float = 7.0
@export var max_run_speed: float = 10.0
@export var max_jump_force: float = 5.0
@export var max_crouch_speed: float = 5.0
@export var max_jump_count: int = 2
@export var acceleration: float = 30.0
@export var jump_speed: float = 5.0

signal recoil_weapon(weapon_kick:Vector2)
signal taking_damage(damage: float, multiplier: float, hit_direction: Vector3)
signal wall_jumped(side: float)
signal health_changed(health: float)
signal stamina_changed(stamina: float)
signal armor_changed(armor: float)
signal weapon_changed(weapon: WeaponBase)
signal ammo_changed(current_ammo: int, reserve_ammo: int)

# Status Variables
@export_category("Current Status (Should be set in code, use only for debug)")
@export var health: float
@export var stamina: float
@export var armor: float
var current_weapon: WeaponBase

# Input Variables
var input_dir: Vector2
var jump_pressed: bool
var jump_held: bool
var jump_released: bool
var crouch_pressed: bool
var crouch_held: bool
var sprint_pressed: bool
var sprint_held: bool
var aim_pressed: bool
var aim_held: bool
var fire_pressed: bool
var fire_held: bool
var reload_pressed: bool
var next_weapon_pressed: bool
var previous_weapon_pressed: bool
var prev_weapon_pressed: bool
var interaction_pressed: bool

# Physics Variables
var current_speed: float
var is_on_floor: bool
var is_on_ceiling: bool
var is_on_wall: bool
var is_in_air_state: bool
var wall_normal: Vector3
var floor_normal: Vector3

# Writable State Variables
var velocity: Vector3
var jump_count: int
var last_wall_run_normal: Vector3

# Player Action Variables
var is_sprinting: bool
var is_crouching: bool
var is_firing: bool
var is_reloading: bool
var is_aiming: bool
var weapon_recoil
var is_vaulting: bool
var is_climbing: bool
var is_sliding: bool
var is_dashing: bool
var is_wall_running: bool

# Storage Variables
@export var ammo_reserve: Dictionary[AmmoType, int] = {}

func reset_player_info():
	# Health
	health = max_health
	
	# Stamina
	stamina = max_stamina

	# Armor
	armor = max_armor
	
	# Input Variables
	input_dir = Vector2.ZERO
	jump_pressed = false
	jump_held = false
	jump_released = false
	crouch_pressed = false
	crouch_held = false
	sprint_pressed = false
	sprint_held = false
	aim_pressed = false
	aim_held = false
	fire_pressed = false
	fire_held = false
	reload_pressed = false
	next_weapon_pressed = false
	previous_weapon_pressed = false
	prev_weapon_pressed = false
	interaction_pressed = false
	
	# Physics Variables
	current_speed = 0.0
	is_on_floor = false
	is_on_ceiling = false
	is_on_wall = false
	is_in_air_state = false
	wall_normal = Vector3.ZERO
	floor_normal = Vector3.ZERO
	
	# Writable State Variables
	velocity = Vector3.ZERO
	jump_count = 0
	last_wall_run_normal = Vector3.ZERO
	
	# Player Action Variables
	is_sprinting = false
	is_crouching = false
	is_firing = false
	is_reloading = false
	is_aiming = false
	weapon_recoil = Vector2.ZERO
	is_vaulting = false
	is_climbing = false
	is_sliding = false
	is_dashing = false
	is_wall_running = false