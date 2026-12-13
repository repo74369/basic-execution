class_name WeaponData
extends Resource

enum WEAPON_SLOT {PRIMARY, SECONDARY, TERTIARY, SPECIAL}
enum FIRE_TYPE {FULL_AUTO, SEMI_AUTO, SINGLE_SHOT, BURST_FIRE}
enum WEAPON_TYPE {PROJECTILE, HITSCAN}

@export_category("Weapon Scene Path")
@export_file("*.tscn") var weapon_scene_path:String
@export_file("*.tscn") var pickup_scene_path:String

@export_category("Weapon Info")
@export var weapon_name: String
@export var weapon_slot: WEAPON_SLOT
@export var fire_type: FIRE_TYPE
@export var mag_size: int
@export var weapon_type: WEAPON_TYPE
## Fire rate in rounds per seconds
@export var fire_rate:float
## Reload time in seconds
@export var reload_time:float
## Applicable only for burst fire weapons
@export var burst_count:float = 3
@export var horizontal_bullet_spread:float
@export var vertical_bullet_spread:float
@export var hip_recoil_kick:Vector2
@export var aim_recoil_kick:Vector2
@export var ammo_type:AmmoType
@export var ui_icon:Texture2D

@export_category("Damage Info")
## Ignored if damage curve is set
@export var max_range:float
## Ignored if damage curve is set
@export var max_damage:float
@export var damage_curve: Curve
@export var damage_to_impulse_ratio:float = 0.1

@export_category("Bullet")
## Used for collosion detection for projectie weapons and just for visual for raycast weapons
@export var projectile_scene: PackedScene
## Applicable only for projectile weapons
@export var projectile_speed: float

@export_category("Hit Effects")
@export var default_hit_effect: HitEffects

@export_category("Explosion")
@export var explode_on_hit: bool
@export var explosion_radius: float
@export var explosion_damage: float
@export var explosion_force: float
@export var damage_falloff_rate:float = 0.01