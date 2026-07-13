extends TimeBasedBuff

@export var bullet_spawn_distance :float = 18.0
@onready var shooting_timer: Timer = $ShootingTimer

var form_fire_rate_multiplier :BuffMultiplierContainer = BuffMultiplierContainer.new(GlobalConstants.DEFAULT_FIRE_RATE_MULTIPIER)
# 螺旋弹幕的相位
var spiral_phase :float = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not _base_ready_init():
		return
	player.change_form(GlobalConstants.PlayerForm.PLAYER_FORM_MODE_ARMED)
	player.change_shoot_pattern(GlobalConstants.SHO0T_PATTERN.SHO0T_PATTERN_SPIRAL)
	form_fire_rate_multiplier.set_base_value(config.fire_rate_multiplier)
	player.set_override_shoot_input(true)
	shooting_timer.wait_time = _get_effective_fire_interval()
	shooting_timer.one_shot = true
	shooting_timer.stop()
	local_event_bus.feedback_reward.emit(GlobalConstants.REWARD_ITEM_VALUABLE)
		
func _on_lifetime_timer_timeout() -> void:
	player.change_shoot_pattern(GlobalConstants.SHO0T_PATTERN.SHO0T_PATTERN_NORMAL)
	player.change_form(GlobalConstants.PlayerForm.PLAYER_FORM_MODE_NORMAL)
	player.refresh_shooting_timer_wait_time()
	player.set_override_shoot_input(false)
	queue_free()

func _physics_process(_delta: float) -> void:
	_try_auto_spiral_shoot()

func _get_effective_fire_interval() -> float:
	return maxf(player.fire_interval / config.fire_rate_multiplier,0.01)

func _fire_bullet(base_direction:Vector2) -> bool:
	var has_spawned_forward_bullet = player.spawn_bullet(base_direction)
	var has_spawned_backward_bullet = player.spawn_bullet(base_direction.rotated(PI))
	spiral_phase = wrapf(spiral_phase + GlobalConstants.SPRIAL_PHASE_STEP, 0.0, TAU)
	return has_spawned_forward_bullet or has_spawned_backward_bullet

func _try_auto_spiral_shoot() -> void:
	if not shooting_timer.is_stopped():
		return
	var spiral_direction := Vector2.RIGHT.rotated(spiral_phase)
	if _fire_bullet(spiral_direction):
		player.play_sfx(GlobalConstants.PlayerSoundSFXType.SHOOT)
	shooting_timer.start(_get_effective_fire_interval())

func _get_buff_type()->GlobalConstants.PickupType:
	return GlobalConstants.PickupType.SPIRAL
