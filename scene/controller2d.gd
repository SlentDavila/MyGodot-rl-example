extends AIController2D

# Stores the action sampled for the agent's policy, running in python
var movement_action:= Vector2(0.0, 0.0)
var shoot_action := Vector2(0.0, 0.0)
var n_steps_without_positive_reward = 0


func init(player):
	_player=player

func get_obs() -> Dictionary:
	var obs = []
	obs.append_array(_player.get_player_stats_obs())
	return {
		"obs":obs
	}

func get_reward() -> float:	
	return reward
	
func get_action_space() -> Dictionary:
	return {
		"movement_action_x" : {
			"size": 3,
			"action_type": "discrete"
		}, 
		"movement_action_y" : {
			"size": 3,
			"action_type": "discrete"
		}, 
		"shoot_action_x" : {
			"size": 3,
			"action_type": "discrete"
		},
		"shoot_action_y" : {
			"size": 3,
			"action_type": "discrete"
		},
	}

func set_action(action) -> void:
	var move_vec_x=0.0
	var move_vec_y=0.0
	match int(action.movement_action_x):
		0:
			move_vec_x = -1.0
		1:
			move_vec_x = 0.0
		2:
			move_vec_x = 1.0
	match int(action.movement_action_y):
		0:
			move_vec_y = -1.0
		1:
			move_vec_y = 0.0
		2:
			move_vec_y = 1.0
	movement_action = Vector2(move_vec_x, move_vec_y)
	
	var shoot_vec_x=0.0
	var shoot_vec_y=0.0
	match int(action.shoot_action_x):
		0:
			shoot_vec_x = -1.0
		1:
			shoot_vec_x = 0.0
		2:
			shoot_vec_x = 1.0
	match int(action.shoot_action_y):
		0:
			shoot_vec_y = -1.0
		1:
			shoot_vec_y = 0.0
		2:
			shoot_vec_y = 1.0
	shoot_action = Vector2(shoot_vec_x, shoot_vec_y)
