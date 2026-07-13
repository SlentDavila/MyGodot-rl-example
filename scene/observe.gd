extends Node2D
class_name Observe
@export var detect_radius: float = 100.0    # 最大感知半径，用于归一化
@onready var enemy_area: Area2D = $EnemyArea
@onready var item_area: Area2D = $ItemArea
@onready var wall_raycasts: RaySensor = $RaySensor

# RL 观察数组长度必须锁死，此处设定最大感知上限
const MAX_ENEMIES = 12 
const MAX_ITEMS = 3

func get_rl_observation() -> Array[float]:
	var obs: Array[float] = []
	
	# ==========================================
	# 1. 墙壁射线检测 (仅输出距离)
	# 因为射线本身的位置/角度是固定的，数组索引天然代表了方向，无需独热
	# ==========================================
	for ray in wall_raycasts.rays:
		# 强制射线在当前物理帧更新（视你的调用时机而定，可加可不加）
		ray.force_raycast_update() 
		if ray.is_colliding():
			var dist = global_position.distance_to(ray.get_collision_point())
			obs.append(clampf(dist / detect_radius, 0.0, 1.0))
		else:
			obs.append(1.0) # 未碰到墙，归一化距离为最大值 1.0
	# ==========================================
	# 2. 敌人 Area2D 检测 (距离 + 4种敌人独热)
	# ==========================================
	var enemies = enemy_area.get_overlapping_bodies()
	enemies.sort_custom(func(a, b): 
		return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position)
	)
	for i in range(MAX_ENEMIES):
		if i < enemies.size():
			var enemy = enemies[i] as Enemy
			var dist_norm = clampf(global_position.distance_to(enemy.global_position) / detect_radius, 0.0, 1.0)
			
			# 【新增】计算从玩家指向敌人的归一化向量
			var dir = global_position.direction_to(enemy.global_position)
			
			var type = enemy.config.enemy_type
			
			# 数组结构升级: [距离, 相对方向X, 相对方向Y, Type1, Type2, Type3, Type4]
			var e_obs: Array[float] = [dist_norm, dir.x, dir.y, 0.0, 0.0, 0.0, 0.0]
			if type >= 1 and type <= 4:
				# 注意索引偏移：现在前三个位置被 dist, dir_x, dir_y 占了
				e_obs[type + 2] = 1.0 
			obs.append_array(e_obs)
		else:
			# Padding: 没敌人时，距离最远，方向(0,0)代表无方向
			obs.append_array([1.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	# ==========================================
	# 3. 道具 Area2D 检测 (距离 + 方向向量 + 3种道具独热)
	# ==========================================
	var items = item_area.get_overlapping_areas()
	items.sort_custom(func(a, b): 
		return global_position.distance_squared_to(a.global_position) < global_position.distance_squared_to(b.global_position)
	)
	for i in range(MAX_ITEMS):
		if i < items.size():
			var item = items[i] as Pickup
			var dist_norm = clampf(global_position.distance_to(item.global_position) / detect_radius, 0.0, 1.0)
			
			# 【新增】计算方向向量
			var dir = global_position.direction_to(item.global_position)
			var type = item.config.pickup_type
			
			# 数组结构升级: [距离, 相对方向X, 相对方向Y, Item1, Item2, Item3]
			var i_obs: Array[float] = [dist_norm, dir.x, dir.y, 0.0, 0.0, 0.0]
			if type >= 1 and type <= 3:
				i_obs[type + 2] = 1.0
			obs.append_array(i_obs)
		else:
			obs.append_array([1.0, 0.0, 0.0, 0.0, 0.0, 0.0])
	return obs
