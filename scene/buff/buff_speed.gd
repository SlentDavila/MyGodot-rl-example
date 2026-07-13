extends TimeBasedBuff

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not _base_ready_init():
		return
	player.current_move_speed_multiplier.apply_multiplier_from_buff(config.pickup_type,config.move_speed_mulitplier)
	local_event_bus.feedback_reward.emit(GlobalConstants.REWARD_ITEM_COMMON)
		
func _on_lifetime_timer_timeout() -> void:
	player.current_move_speed_multiplier.remove_multiplier_from_buff(config.pickup_type)
	queue_free()

func _get_buff_type()->GlobalConstants.PickupType:
	return GlobalConstants.PickupType.SPEED
