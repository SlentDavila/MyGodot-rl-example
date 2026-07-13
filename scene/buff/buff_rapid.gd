extends TimeBasedBuff

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not _base_ready_init():
		return
	player.rapid_fire_rate_multiplier.apply_multiplier_from_buff(config.pickup_type,config.fire_rate_multiplier)
	player.refresh_shooting_timer_wait_time()
	local_event_bus.feedback_reward.emit(GlobalConstants.REWARD_ITEM_COMMON)
		
func _on_lifetime_timer_timeout() -> void:
	player.rapid_fire_rate_multiplier.remove_multiplier_from_buff(config.pickup_type)
	player.refresh_shooting_timer_wait_time()
	queue_free()

func _get_buff_type()->GlobalConstants.PickupType:
	return GlobalConstants.PickupType.RAPID
