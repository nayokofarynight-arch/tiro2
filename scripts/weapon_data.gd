extends Resource
class_name WeaponData

@export_group("Visuals")
@export var name: String
@export var weapon_sprite: Texture2D
@export var weapon_offset: Vector2
@export var bullet_sprite: Texture2D
@export var bullet_size: Vector2 = Vector2(8, 8)
@export var bullet_offset: Vector2 = Vector2.ZERO
@export var sprite_scale: float = 1.0 # NOVA: Escala da arma
@export var y_flip_compensation: float = 1.0 # NOVA: Ajusta o Y quando o player vira
@export var color: String

@export_group("Combat")
@export var bullet_type: String
@export var bullet_script: GDScript
@export var bullet_speed: float = 800.0
@export var fire_rate: float = 0.2
@export var fire_mode: String = "semi"
@export var burst_count: int = 1
@export var charge_burst: int = 1
@export var can_charge: bool = false
@export var spread: float = 0.0
@export var pick_up_ammo: int = 50 # MUDADO: de initial_ammo para pick_up_ammo
@export var dual_wield: bool = false # NOVA: Permite segurar duas armas

@export_group("Inventory")
@export var initial_weapon: bool = false # NOVA: Começa no inventário?

@export_group("Arm Pose")
@export var arm_pose: ArmPoseData
