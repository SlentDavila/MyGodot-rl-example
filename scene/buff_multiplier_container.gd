class_name BuffMultiplierContainer
extends RefCounted

var current_multiplier: float = 0.0

var _base_value: float = 0.0

var _multipliers: Dictionary = {}

func _init(default_value: float = 0.0) -> void:
	_base_value = default_value
	_recalculate()

func set_base_value(new_base_value:float) -> void:
	_base_value = new_base_value

func apply_multiplier_from_buff(buff_type: GlobalConstants.PickupType, new_multiplier: float) -> void:
	_multipliers[buff_type] = maxf(new_multiplier - _base_value,0.0)
	_recalculate()

func remove_multiplier_from_buff(buff_type: GlobalConstants.PickupType) -> void:
	_multipliers.erase(buff_type)
	_recalculate()

func _recalculate() -> void:
	current_multiplier = _multipliers.values().reduce(func(accum, number): return accum + number, _base_value)

func is_buffed()->bool:
	return not _multipliers.is_empty()
