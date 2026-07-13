extends Node
class_name TimeBasedBuff

@onready var lifetime_timer:Timer = $LifeTimer
var config: PickupConfig
var player: Player
var local_event_bus:LocalEventBus

func _base_ready_init() -> bool:
	player = get_parent() as Player
	if not player:
		return false
	if config == null:
		return false
	var buff_duration := maxf(config.duration, 0.0)
	lifetime_timer.timeout.connect(_on_lifetime_timer_timeout)
	lifetime_timer.one_shot = true
	lifetime_timer.start(buff_duration)
	local_event_bus.player_dead.connect(_on_player_dead)
	local_event_bus.buff_added.emit(_get_buff_type(),self)
	return true

func _get_buff_type()->GlobalConstants.PickupType:
	return GlobalConstants.PickupType.SPEED

func _on_lifetime_timer_timeout() -> void:
	pass

func _on_player_dead() -> void:
	_on_lifetime_timer_timeout()

func buff_covered() -> void:
	if lifetime_timer.timeout.has_connections():
		lifetime_timer.timeout.disconnect(_on_lifetime_timer_timeout)
	lifetime_timer.stop()
	queue_free()

func on_reset()->void:
	if lifetime_timer.timeout.has_connections():
		lifetime_timer.timeout.disconnect(_on_lifetime_timer_timeout)
	lifetime_timer.stop()
	_on_lifetime_timer_timeout()
