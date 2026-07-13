extends AnimationState

const ANIMATION_DEAD_NAME = &"dead"

func enter():
	if not player.body_sprite.sprite_frames.has_animation(ANIMATION_DEAD_NAME):
		push_error("Missing player animation: %s" % ANIMATION_DEAD_NAME)
		return
	player.body_sprite.animation_finished.connect(_on_dead_animation_finished)
	if player.body_sprite.animation != ANIMATION_DEAD_NAME:
		player.body_sprite.play(ANIMATION_DEAD_NAME)

func _on_dead_animation_finished()->void:
	if player.body_sprite.animation!=ANIMATION_DEAD_NAME:
		return
	local_event_bus.game_over.emit()

func exit():
	pass

# 刷新动画的基类方法
func refresh_animation():
	pass
