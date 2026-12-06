class_name PlayerRun
extends State

## 奔跑：按住 A/D 时以固定速度水平移动。
## 离开条件：松开方向 -> Idle；按 W -> Jump；冲出平台边缘 -> Fall。

func enter() -> void:
	player.jumps_used = 0
	player.sprite.modulate = Color(0.75, 1.0, 0.75)   # 淡绿：奔跑
	player.sprite.scale = Vector2.ONE

func physics_update(_delta: float) -> void:
	if not player.is_on_floor():
		machine.change_to(machine.get_node("Fall"))
		return
	if player._has_buffered_jump():
		machine.change_to(machine.get_node("Jump"))
		return
	var axis := player.get_move_axis()
	if axis == 0.0:
		machine.change_to(machine.get_node("Idle"))
		return
	player.velocity.x = axis * player.move_speed
	player.face_direction(axis)
