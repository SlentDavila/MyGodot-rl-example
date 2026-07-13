extends Resource
class_name EnemyConfig

@export_group("基础信息")

@export var enemy_type: GlobalConstants.EnemyType = GlobalConstants.EnemyType.BASIC
@export var display_name: String = "基础敌人"

@export_group("基础数值")
@export_range(1,999,1,"or_greater") var max_health: int = 3
@export_range(0,1000,1.0,"or_greater") var move_speed: float = 60.0
@export_range(1,256,0.5,"or_greater") var collision_radius: float = 8

@export_group("动画资源")
@export var enemy_frames: SpriteFrames
@export var move_animation_name: String = &"move"
@export var death_animation_name: String = &"death"
@export var explosion_animation_name: String = &"explode"

@export_group("死亡效果")
@export var explode_on_death: bool=false
@export_range(0,999,1,"or_greater") var explosion_damage: int = 0
@export_range(1,512,1,"or_greater") var explosion_radius: float = 0

@export_group("掉落")
@export_range(0,1,0.01,"or_greater") var pickup_drop_chance: float = 0.3
@export var pickup_drop_configs: Array[PickupConfig] = [
	preload("res://resources/config/pick_up_speed.tres"),
	preload("res://resources/config/pick_up_rapid.tres"),
	preload("res://resources/config/pick_up_spiral.tres"),
]
