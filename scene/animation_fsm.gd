extends Node2D

class_name AnimationFSM

const DEAD_FSM_STATE :int = -1
# 可以在右侧检查器面板直接指定游戏的初始状态（比如 IdleState）
@export var initial_state: AnimationState
var local_event_bus:LocalEventBus

# 状态到节点名字
var node_name2state_map = {
	"dead":DEAD_FSM_STATE,
	"normal": GlobalConstants.PlayerForm.PLAYER_FORM_MODE_NORMAL,
	"armed": GlobalConstants.PlayerForm.PLAYER_FORM_MODE_ARMED,
}

var current_state: AnimationState
# 用字典把所有子状态节点存起来，方便通过名字快速查找
var states: Dictionary = {}

func init(player: Player,event_bus:LocalEventBus) -> void:
	local_event_bus = event_bus
	# 遍历 StateMachine 节点下的所有子节点
	for child in get_children():
		if child is AnimationState:
			if child.name not in node_name2state_map:
				push_error("动画节点节点未加入 node_name2state_map",child.name,node_name2state_map)
				return
			states[node_name2state_map[child.name]] = child
			child.player = player
			child.local_event_bus = event_bus
	
	# 初始化完成后，进入默认状态
	initial_state = states[GlobalConstants.PlayerForm.PLAYER_FORM_MODE_NORMAL]
	current_state = initial_state
	current_state.enter()
	local_event_bus.player_form_changed.connect(_on_form_changed)
	local_event_bus.player_dead.connect(_on_player_dead)

func _on_form_changed(new_form: int):
	change_state(new_form)

func _on_player_dead():
	if not GlobalConstants.IS_TRAIN:
		change_state(DEAD_FSM_STATE)

# 核心 2：将物理帧更新委托（Delegate）给当前激活的状态
func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)

# 核心 3：切换状态的方法
func change_state(new_state_int: int) -> void:
	var new_state = states.get(new_state_int)
	if not new_state:
		push_warning("animation state not found %s" % str(new_state))
		return
	if new_state == current_state:
		return
		
	# 退出旧状态
	if current_state:
		current_state.exit()
		
	# 进入新状态
	current_state = new_state
	current_state.enter()
	
