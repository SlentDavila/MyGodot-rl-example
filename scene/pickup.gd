extends Area2D
class_name Pickup

const BLINK_ENABLED_SHADER_PARAMETER := &"blink"

@export var config: PickupConfig

@export_range(0.0,10.0,0.1,"or_greater") var blink_before_expire:float = 1.2

@onready var sprite:Sprite2D = $Sprite2D
@onready var lifetime_timer:Timer = $LifeTimer

var is_expiring :bool = false
var local_event_bus:LocalEventBus

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	lifetime_timer.timeout.connect(_on_lifetime_timer_timeout)
	lifetime_timer.one_shot = true
	if lifetime_timer.wait_time >0.0:
		lifetime_timer.start()
	_set_blink_enabled(true)
	_apply_config_to_visual()

func _process(_delta: float) -> void:
	if is_expiring:
		return
	if lifetime_timer.is_stopped():
		return
	if lifetime_timer.time_left > blink_before_expire:
		return
	is_expiring = true
	_set_blink_enabled(true)

func _apply_config_to_visual() -> void:
	if config == null:
		push_warning("pickup config is missing")
		return
	sprite.texture = config.icon_texture

func _on_body_entered(body: Node2D) -> void:
	if config == null:
		return
	var player := body as Player
	if player == null:
		return
	var buff_instance = config.buff_scene.instantiate()
	buff_instance.config = config
	buff_instance.local_event_bus = local_event_bus
	body.add_child(buff_instance)
	player.play_sfx(GlobalConstants.PlayerSoundSFXType.PICKUP)
	queue_free()

func _on_lifetime_timer_timeout() -> void:
	queue_free()

func _set_blink_enabled(enabled:bool) -> void:
	var sprite_material := sprite.material as ShaderMaterial
	if sprite_material !=null:
		sprite_material.set_shader_parameter(BLINK_ENABLED_SHADER_PARAMETER,enabled)
