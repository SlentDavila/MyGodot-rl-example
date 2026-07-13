extends Node

class_name AnimationState

const ANIMATION_SUFFIX_UP := &"up"
const ANIMATION_SUFFIX_DOWN := &"down"
const ANIMATION_SUFFIX_LEFT := &"left"
const ANIMATION_SUFFIX_RIGHT := &"right"
const NORMAL_ANIMATION_PREFIX := &"normal"
const ARMED_ANIMATION_PREFIX := &"armed"

# 当前朝向后缀
var facing_suffix:StringName = &"right"

var player: Player
var local_event_bus:LocalEventBus

func enter():
	pass

func exit():
	pass

func physics_update(_delta: float):
	pass

# 刷新动画的基类方法
func refresh_animation():
	pass

func _vector_to_facing_suffix(direction: Vector2) -> StringName:
	if abs(direction.x) >= abs(direction.y):
		return ANIMATION_SUFFIX_RIGHT if direction.x >0.0 else ANIMATION_SUFFIX_LEFT
	return ANIMATION_SUFFIX_DOWN if direction.y > 0.0 else ANIMATION_SUFFIX_UP
