class_name PlayerFall
extends State

## 下落段：空中保留左右修正；落地时根据是否按着方向回到 Run 或 Idle。
## 跳跃：土狼窗口内按跳回到 Jump（算第一次跳）；窗口关闭后只剩空中跳（Doublejump）。

func enter() -> void:
	player.sprite.modulate = Color(1.0, 0.78, 0.6)    # 橙色：下落
	player.sprite.scale = Vector2.ONE

func physics_update(_delta: float) -> void:
	var axis := player.get_move_axis()
	if axis != 0.0:
		player.velocity.x = axis * player.move_speed
		player.face_direction(axis)
	if player.is_on_floor():
		if axis != 0.0:
			machine.change_to(machine.get_node("Run"))
		else:
			machine.change_to(machine.get_node("Idle"))
		return
	# 土狼窗口已关闭且一次跳跃都没用过：视同走下悬崖时用掉了第一跳，
	# 仅保留一次空中跳（相当于此前的悬崖保护）。
	if player.coyote_time <= 0.0 and player.jumps_used == 0:
		player.jumps_used = 1
	if player.wants_jump():
		if player.coyote_time > 0.0:
			# 窗口内：走一次地面跳（Jump），之后仍可二段跳
			machine.change_to(machine.get_node("Jump"))
			return
		if player._can_jump():
			machine.change_to(machine.get_node("Doublejump"))
