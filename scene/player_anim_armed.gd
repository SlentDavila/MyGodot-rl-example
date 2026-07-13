extends AnimationState

func enter():
	if not player.armed_effect_sprite.visible:
		player.armed_effect_sprite.visible = true
	if player.armed_effect_sprite.is_playing():
		return
	if player.armed_effect_sprite.sprite_frames == null:
		return
	if player.armed_effect_sprite.sprite_frames.has_animation(&"default"):
		player.armed_effect_sprite.play(&"default")

func exit():
	if player.armed_effect_sprite.visible:
		player.armed_effect_sprite.visible = false
	if player.armed_effect_sprite.is_playing():
		player.armed_effect_sprite.stop()

func physics_update(_delta: float):
	_update_facing()
	_update_animation()

func _get_animation_prefix() -> StringName:
	return ARMED_ANIMATION_PREFIX

func _update_facing() -> void:
	var move_input :Vector2= GlobalCommonFunc.get_move_vector()
	var shoot_input :Vector2= GlobalCommonFunc.get_shooting_vector()
	if move_input != Vector2.ZERO:
		facing_suffix = _vector_to_facing_suffix(move_input)
		return
	if shoot_input != Vector2.ZERO:
		facing_suffix = _vector_to_facing_suffix(shoot_input)
	elif move_input != Vector2.ZERO:
		facing_suffix = _vector_to_facing_suffix(move_input)

func _update_animation():
	var animation_name := StringName("%s_%s" % [_get_animation_prefix(),facing_suffix])
	if not player.body_sprite.sprite_frames.has_animation(animation_name):
		push_warning("Missing player animation: %s" % animation_name)
		return
	if player.body_sprite.animation != animation_name:
		player.body_sprite.play(animation_name)

# 刷新动画的基类方法
func refresh_animation():
	pass
