extends Node

# ----------------------------------------------------
# 在这里集中定义你所有的全局广播事件（信号名 + 固定参数）
# ----------------------------------------------------

# 形态变更事件：参数为 (新形态枚举/整数)
signal player_form_changed(new_form: int)

signal player_shoot_pattern_changed(new_pattern: int)

# 玩家血量变化事件：参数为 (当前血量, 最大血量)
signal player_health_changed(current_hp: int, max_hp: int)

signal buff_added(buff_type:GlobalConstants.PickupType,buff_node:TimeBasedBuff)

signal feedback_reward(reward:float)

signal player_dead()
signal game_over()
