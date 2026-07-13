extends Node
class_name LocalEventBus
signal player_form_changed(new_form: int)

signal player_shoot_pattern_changed(new_pattern: int)

# 玩家血量变化事件：参数为 (当前血量, 最大血量)
signal player_health_changed(current_hp: int, max_hp: int)

signal buff_added(buff_type:GlobalConstants.PickupType,buff_node:TimeBasedBuff)

signal feedback_reward(reward:float)

signal player_dead()
signal game_over()
