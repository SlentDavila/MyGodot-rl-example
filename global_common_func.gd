extends Node

# 1. 封装通用的移动向量获取（统一按键映射名称）
static func get_move_vector() -> Vector2:
	return Input.get_vector("move_left", "move_right", "move_up", "move_down")

static func get_shooting_vector() -> Vector2:
	return Input.get_vector("shoot_left","shoot_right","shoot_up","shoot_down")
