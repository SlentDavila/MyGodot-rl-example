extends CharacterBody2D

class_name Player
const BULLET_SCENE := preload("res://scene/bullet.tscn")
const BLINK_ENABLED_SHADER_PARAMETER := &"blink_enabled"
@onready var animation_fsm: AnimationFSM = $AnimationFSM

# 角色动画节点
@onready var body_sprite: AnimatedSprite2D = $BodySprite
@onready var body_collision: CollisionShape2D = $CollisionShape2D
# 螺旋强化状态额外显示的浮游炮特效
@onready var armed_effect_sprite: AnimatedSprite2D = $ArmedEffectSprite
# 开火频率timer
@onready var shooting_timer: Timer = $ShootingTimer
@onready var shoot_sfx_player: AudioStreamPlayer = $AudioContainer/ShootSfxPlayer
@onready var move_sfx_player: AudioStreamPlayer = $AudioContainer/MoveSfxPlayer
@onready var pickup_sfx_player: AudioStreamPlayer = $AudioContainer/PickupSfxPlayer
@onready var ai_controller_2d: AIController2D = $AIController2D
@onready var observe: Observe = $Observe
@onready var bgm_player: AudioStreamPlayer = $"../AudioContainer/BgmPlayer"

var sfx_type2node:Dictionary[GlobalConstants.PlayerSoundSFXType,AudioStreamPlayer]
# 普通射速
var rapid_fire_rate_multiplier :BuffMultiplierContainer = BuffMultiplierContainer.new(GlobalConstants.DEFAULT_FIRE_RATE_MULTIPIER)
# 当前玩家形态
var current_move_speed_multiplier :BuffMultiplierContainer = BuffMultiplierContainer.new(GlobalConstants.DEFAULT_MOVE_SPEED_MULTIPIER)
var current_form_mode :int = GlobalConstants.PlayerForm.PLAYER_FORM_MODE_NORMAL
var current_shoot_pattern :int = GlobalConstants.SHO0T_PATTERN.SHO0T_PATTERN_NORMAL
var is_shoot_input_override: bool = false
var player_start_position:Vector2 = Vector2.ZERO
# 拾取后移除旧buff，同类buff不叠加，不延续时长仅重置
var player_buff_dict:Dictionary[GlobalConstants.PickupType,TimeBasedBuff] = {}
var local_event_bus:LocalEventBus

# 玩家移动速度
@export var move_speed:float = 120

#  连续开火间隔
@export var fire_interval :float = 0.18
# 发射位置偏移
@export var bullet_spawn_distance :float = 18.0
@export var invincibility_duration :float = 1.0

var current_health :int = 0
var invincibility_time_left :float = 0.0
var is_dead :bool = false


func _ready() -> void:
	current_health = maxi(GlobalConstants.MAX_PLAYER_HEALTH,1)
	shooting_timer.wait_time = _get_effective_fire_interval()
	_set_hurt_blink_enabled(false)
	ai_controller_2d.init(self)
	sfx_type2node = {
		GlobalConstants.PlayerSoundSFXType.SHOOT:shoot_sfx_player,
		GlobalConstants.PlayerSoundSFXType.MOVE:move_sfx_player,
		GlobalConstants.PlayerSoundSFXType.PICKUP:pickup_sfx_player,
	}
	player_start_position = global_position
	if GlobalConstants.AUDIO_ON:
		bgm_player.play()

func regist(event_bus:LocalEventBus):
	local_event_bus = event_bus
	local_event_bus.buff_added.connect(_on_buff_added)
	local_event_bus.feedback_reward.connect(_on_feedback_reward)
	animation_fsm.init(self,local_event_bus)

func _physics_process(delta: float) -> void:
	_update_invincibility(delta)
	if is_dead:
		velocity = Vector2.ZERO
		set_sfx_active(GlobalConstants.PlayerSoundSFXType.MOVE,false)
		return
	var move_input :Vector2= Vector2.ZERO
	var shoot_input :Vector2= Vector2.ZERO
	if ai_controller_2d.heuristic == "human":
		move_input = GlobalCommonFunc.get_move_vector()
		shoot_input = GlobalCommonFunc.get_shooting_vector()
	else:
		move_input = ai_controller_2d.movement_action
		shoot_input= ai_controller_2d.shoot_action
	# 读取输入方向
	var is_moving := move_input != Vector2.ZERO
	velocity = move_input * _get_effective_move_speed()
	move_and_slide()
	# 中心奖励，防卡边缘
	var dist_to_center = (global_position.distance_to(Vector2(128.0,128.0))-16.0) / 120.0
	reward_change(GlobalConstants.REWARD_PER_FRAME if dist_to_center <= 0.7 else  0.0)
	if not is_shoot_input_override and shoot_input != Vector2.ZERO:
		_try_shoot(shoot_input)
	set_sfx_active(GlobalConstants.PlayerSoundSFXType.MOVE,is_moving)
	#if Input.is_action_just_pressed("debug_test2"):
		#observe.get_rl_observation()

func reward_change(value:float)->void:
	ai_controller_2d.reward += value
	#print("reward变化 ", ai_controller_2d.reward)

func _on_feedback_reward(reward:float)->void:
	reward_change(reward)

func play_sfx(sound_type:GlobalConstants.PlayerSoundSFXType)-> void:
	if not GlobalConstants.AUDIO_ON:
		return
	if sound_type not in sfx_type2node:
		push_error("play_sfx未设置音频节点到字典 %d",sound_type)
		return
	var sfx_player :AudioStreamPlayer = sfx_type2node[sound_type]
	if sfx_player == null or sfx_player.stream == null:
		return
	sfx_player.stop()
	sfx_player.play()

func set_sfx_active(sound_type:GlobalConstants.PlayerSoundSFXType,active:bool)->void:
	if not GlobalConstants.AUDIO_ON:
		return
	if sound_type not in sfx_type2node:
		push_error("set_sfx_active 未设置音频节点到字典 %d",sound_type)
		return
	var sfx_player :AudioStreamPlayer = sfx_type2node[sound_type]
	if sfx_player == null or sfx_player.stream == null:
		return
	if active:
		if not sfx_player.playing:
			sfx_player.play()
		return
	if sfx_player.playing:
		sfx_player.stop()

func _on_buff_added(buff_type:GlobalConstants.PickupType,new_buff_node:TimeBasedBuff) ->void:
	if buff_type in player_buff_dict:
		var buff_node = player_buff_dict[buff_type]
		if is_instance_valid(buff_node):
			buff_node.buff_covered()
	player_buff_dict[buff_type] = new_buff_node

func get_player_stats_obs()->Array[float]:
	var obs_arr:Array[float]= []
	obs_arr.append(global_position.x / GlobalConstants.MAP_WIDTH)
	obs_arr.append(global_position.y / GlobalConstants.MAP_WIDTH)
	obs_arr.append(float(current_health)/GlobalConstants.MAX_PLAYER_HEALTH)
	obs_arr.append(1.0 if current_move_speed_multiplier.is_buffed() else 0.0)
	obs_arr.append(1.0 if rapid_fire_rate_multiplier.is_buffed() else 0.0)
	obs_arr.append(1.0 if is_shoot_input_override else 0.0)
	obs_arr.append_array(observe.get_rl_observation())
	return obs_arr

func _clear_buff()->void:
	for buff_node in player_buff_dict.values():
		if is_instance_valid(buff_node):
			buff_node.on_reset()

func stop_runtime_audio()->void:
	set_sfx_active(GlobalConstants.PlayerSoundSFXType.MOVE,false)
	set_sfx_active(GlobalConstants.PlayerSoundSFXType.SHOOT,false)
	set_sfx_active(GlobalConstants.PlayerSoundSFXType.PICKUP,false)

func apply_damage(amount:int)->bool:
	if is_dead:
		return false
	if amount <0:
		return false
	if invincibility_time_left > 0.0:
		return false
	
	current_health = maxi(current_health - amount,0.0)
	local_event_bus.player_health_changed.emit(current_health, GlobalConstants.MAX_PLAYER_HEALTH)
	reward_change(GlobalConstants.REWARD_HURT)
	if current_health <= 0:
		_die()
		return true
	_start_invincibility()
	return true

func get_current_health() -> int:
	return current_health

func _update_invincibility(delta:float) -> void:
	if invincibility_time_left < 0.0:
		return
	invincibility_time_left = maxf(invincibility_time_left - delta,0.0)
	if invincibility_time_left > 0.0:
		return
	_set_hurt_blink_enabled(false)

func _start_invincibility() -> void:
	invincibility_time_left = maxf(invincibility_duration,0.0)
	_set_hurt_blink_enabled(true)

func _set_hurt_blink_enabled(enabled:bool) -> void:
	var sprite_material = body_sprite.material as ShaderMaterial
	if sprite_material != null:
		sprite_material.set_shader_parameter(BLINK_ENABLED_SHADER_PARAMETER,enabled)

func _die()->void:
	if GlobalConstants.IS_TRAIN:
		reward_change(GlobalConstants.REWARD_DEATH)
		local_event_bus.player_dead.emit()
		local_event_bus.game_over.emit()
	else:
		is_dead = true
		velocity = Vector2.ZERO
		invincibility_time_left = 0.0
		_set_hurt_blink_enabled(false)
		shooting_timer.stop()
		set_sfx_active(GlobalConstants.PlayerSoundSFXType.MOVE,false)

		set_physics_process(false)
		body_collision.set_deferred("disabled", true)
		process_mode = Node.PROCESS_MODE_ALWAYS
		get_tree().paused = true
		local_event_bus.player_dead.emit()

func reset()->void:
	#重置血量，清除buff，重置位置
	current_health = GlobalConstants.MAX_PLAYER_HEALTH
	local_event_bus.player_health_changed.emit(current_health,GlobalConstants.MAX_PLAYER_HEALTH)
	global_position = player_start_position
	_clear_buff()
	ai_controller_2d.reset()
	
func change_form(new_form: GlobalConstants.PlayerForm):
	current_form_mode = new_form
	local_event_bus.player_form_changed.emit(current_form_mode)

func change_shoot_pattern(new_pattern: GlobalConstants.SHO0T_PATTERN):
	current_shoot_pattern = new_pattern
	local_event_bus.player_shoot_pattern_changed.emit(new_pattern)

func set_override_shoot_input(is_override:bool) -> void:
	is_shoot_input_override = is_override

func _try_shoot(shoot_input:Vector2) -> void:
	if not shooting_timer.is_stopped():
		return
	var shoot_direction := shoot_input.normalized()
	if _fire_bullet(shoot_direction):
		play_sfx(GlobalConstants.PlayerSoundSFXType.SHOOT)
	shooting_timer.start(_get_effective_fire_interval())
	#var has_spawned_bullet = _fire_bullet(shoot_direction)
	#if has_spawned_bullet:
		#shooting_timer.start(_get_effective_fire_interval())

func refresh_shooting_timer_wait_time() -> void:
	var new_interval := _get_effective_fire_interval()
	shooting_timer.wait_time = new_interval
	if is_dead:
		return
	if shooting_timer.is_stopped():
		return
	if shooting_timer.time_left <= new_interval:
		return
	shooting_timer.start(new_interval)

			
func _fire_bullet(base_direction:Vector2) -> bool:
	return spawn_bullet(base_direction)

func spawn_bullet(shoot_direction:Vector2) -> bool:
	if not _can_spawn_bullet(shoot_direction):
		return false
	var bullet := BULLET_SCENE.instantiate() as Bullet
	if bullet == null:
		return false
		
	bullet.top_level = true
	bullet.setup(shoot_direction)
	
	# 子弹挂到主场景
	var spawn_parent := get_tree().current_scene
	if spawn_parent == null:
		return false
	
	spawn_parent.add_child(bullet)
	bullet.global_position = global_position + shoot_direction * bullet_spawn_distance
	return true

func _can_spawn_bullet(shoot_direction:Vector2) -> bool:
	var spawn_position = global_position + shoot_direction * bullet_spawn_distance
	var space_state = get_world_2d().direct_space_state
	if space_state == null:
		return true
	var query := PhysicsRayQueryParameters2D.create(
		global_position,
		spawn_position,
		GlobalConstants.WORLD_COLLISTION_MASK,
	)
	query.collide_with_bodies = true
	query.collide_with_areas = false
	query.exclude = [get_rid()]
	
	var hit_result :Dictionary=space_state.intersect_ray(query)
	return hit_result.is_empty()

func _get_effective_fire_interval() -> float:
	return maxf(fire_interval / _get_effective_fire_rate_multiplier(),0.01)

func _get_effective_fire_rate_multiplier() -> float:
	return maxf(rapid_fire_rate_multiplier.current_multiplier,0.01)

func _has_active_form_override() -> bool:
	return current_form_mode != GlobalConstants.PlayerForm.PLAYER_FORM_MODE_NORMAL

func _get_effective_move_speed() -> float:
	return move_speed * current_move_speed_multiplier.current_multiplier
