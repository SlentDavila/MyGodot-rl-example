@tool
extends Node2D
class_name RaySensor

@export_flags_2d_physics var collision_mask := 1:
	get:
		return collision_mask
	set(value):
		collision_mask = value
		_update()

@export var collide_with_areas := false:
	get:
		return collide_with_areas
	set(value):
		collide_with_areas = value
		_update()

@export var collide_with_bodies := true:
	get:
		return collide_with_bodies
	set(value):
		collide_with_bodies = value
		_update()

@export var n_rays := 16.0:
	get:
		return n_rays
	set(value):
		n_rays = value
		_update()

@export_range(5, 3000, 5.0) var ray_length := 200:
	get:
		return ray_length
	set(value):
		ray_length = value
		_update()
@export_range(5, 360, 5.0) var cone_width := 360.0:
	get:
		return cone_width
	set(value):
		cone_width = value
		_update()

@export var debug_draw := false:
	get:
		return debug_draw
	set(value):
		debug_draw = value
		_update()

var _angles = []
var rays := []


func _update():
	if Engine.is_editor_hint():
		if is_node_ready():
			_spawn_nodes()

func _ready() -> void:
	if Engine.is_editor_hint():
		if get_child_count() == 0:
			_spawn_nodes()
	else:
		_spawn_nodes()


func _spawn_nodes():
	for ray in get_children():
		ray.queue_free()
	rays = []

	_angles = []
	var step = cone_width / (n_rays)
	var start = step / 2 - cone_width / 2

	for i in n_rays:
		var angle = start + i * step
		var ray = RayCast2D.new()
		ray.set_target_position(
			Vector2(ray_length * cos(deg_to_rad(angle)), ray_length * sin(deg_to_rad(angle)))
		)
		if debug_draw:
			ray.enabled = true
		else:
			ray.enabled = false
		ray.collide_with_areas = collide_with_areas
		ray.collide_with_bodies = collide_with_bodies
		ray.collision_mask = collision_mask
		add_child(ray)
		ray.set_owner(get_tree().edited_scene_root)
		ray.set_name("node_" + str(i))
		rays.append(ray)

		_angles.append(start + i * step)
