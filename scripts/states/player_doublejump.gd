class_name PlayerDoublejump
extends State

## 空中跳：与一段跳相同，上升中按住跳跃键可减轻重力，升得更高。

## 本次跳跃已享受减重力收益的时长（进入状态时清零）
var hold_time: float = 0.0

func enter() -> void:
	player.last_jump_time = -1_000_000
	player.coyote_time = 0
	player.jumps_used += 1
	player.velocity.y = player.jump_velocity * 0.9
	player.sprite.modulate = Color(0.224, 0.31, 0.96, 1.0)   
	player.sprite.scale = Vector2(0.85, 1.15)    
	hold_time = 0.0

func exit() -> void:
	player.sprite.scale = Vector2.ONE
	player.gravity_scale = 1.0

func physics_update(delta: float) -> void:
	var axis := player.get_move_axis()
	if axis != 0.0:
		player.velocity.x = axis * player.move_speed
		player.face_direction(axis)
	# 可变跳跃高度：上升中按住且未超过收益时长时，减轻重力
	if player.velocity.y < 0.0 and player.is_jump_held() and hold_time < player.jump_hold_duration:
		player.gravity_scale = player.jump_hold_gravity_scale
		hold_time += delta
	else:
		player.gravity_scale = 1.0
	if player.velocity.y >= 0.0:
		machine.change_to(machine.get_node("Fall"))
