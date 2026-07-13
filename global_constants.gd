extends RefCounted
class_name GlobalConstants

# ----------------- 1. 全局常量 -----------------
const MAX_PLAYER_HEALTH: int = 5
const DEFAULT_SPEED: float = 200.0
const GRAVITY: float = 980.0

const DEFAULT_MOVE_SPEED_MULTIPIER := 1.0
const DEFAULT_FIRE_RATE_MULTIPIER := 1.0
const SPRIAL_PHASE_STEP := PI/12
const WORLD_COLLISTION_MASK = 1
const MAP_WIDTH = 256
const AUDIO_ON = true
const IS_TRAIN = false

# ----------------- 2. 强化学习常量 -----------------
const REWARD_BULLET_HIT = 0.05
const REWARD_COMMON_KILL = 1.0
const REWARD_BOOMER_KILL = 3.0
const REWARD_ITEM_COMMON = 2.0
const REWARD_ITEM_VALUABLE = 20.0
const REWARD_HURT = -20
const REWARD_DEATH = -100
const REWARD_PER_FRAME = 0.016
const REWARD_PER_FRAME_CORNER = -0.01

# ----------------- 2. 全局枚举 -----------------
enum PlayerForm {
	PLAYER_FORM_MODE_NORMAL=0,   # 普通形态 (0)
	PLAYER_FORM_MODE_ARMED=1,    # 武装形态 (1)
}
enum SHO0T_PATTERN {
	SHO0T_PATTERN_NORMAL=0,
	SHO0T_PATTERN_SPIRAL=1,
}

enum PickupType {
	SPEED=1,
	RAPID,
	SPIRAL,
}

enum EnemyType{
	BASIC=1,
	SHELLED,
	FAST_SMALL,
	BOOMER,
}

enum EndingType{
	SUCCESS,
	FAILED,
}

enum PlayerSoundSFXType{
	PICKUP,
	MOVE,
	SHOOT,
}
