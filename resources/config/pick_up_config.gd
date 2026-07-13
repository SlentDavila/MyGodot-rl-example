extends Resource
class_name PickupConfig

@export_group("基础信息")

@export var pickup_type :GlobalConstants.PickupType = GlobalConstants.PickupType.SPEED
@export var display_name :String = "移速道具"
@export_range(0.0,1000.0,0.1,"or_greater") var drop_weight:float = 1.0

@export_group("显示资源")
@export var icon_texture:Texture2D

@export_group("Buff 效果")
@export_range(0.0,120.0,0.1,"or_greater") var duration:float = 5.0
@export_range(0.1,5.0,0.05,"or_greater") var move_speed_mulitplier:float = 1.0
@export_range(0.1,5.0,0.05,"or_greater") var fire_rate_multiplier:float = 1.0

@export_group("形态与弹幕")
@export var player_form_mode :GlobalConstants.PlayerForm = GlobalConstants.PlayerForm.PLAYER_FORM_MODE_NORMAL
@export var shoot_pattern :GlobalConstants.SHO0T_PATTERN = GlobalConstants.SHO0T_PATTERN.SHO0T_PATTERN_NORMAL
@export var buff_scene :PackedScene
