class_name PlayerJump
extends State

## 上升段：进入瞬间赋予向上速度。
## 空中允许左右修正方向；当竖直速度转为向下（vy >= 0）时交给 Fall。

func enter() -> void:
	player.last_jump_time = -1_000_000
	player.coyote_time = 0
	player.jumps_used += 1 
	player.velocity.y = player.jump_velocity
	player.sprite.modulate = Color(1.0, 0.95, 0.55)   # 黄色：上升
	player.sprite.scale = Vector2(0.85, 1.15)        # 起跳拉伸（纯视觉）

func exit() -> void:
	player.sprite.scale = Vector2.ONE

func physics_update(_delta: float) -> void:
	var axis := player.get_move_axis()
	if axis != 0.0:
		player.velocity.x = axis * player.move_speed
		player.face_direction(axis)
	if player._has_buffered_jump() and player._can_jump():
		machine.change_to(machine.get_node("Doublejump"))
		return
	if player.velocity.y >= 0.0:
		machine.change_to(machine.get_node("Fall"))
	
