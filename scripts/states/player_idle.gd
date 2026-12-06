class_name PlayerIdle
extends State

## 待机：站在地面上，水平速度清零。
## 离开条件：按下 W -> Jump；按下 A/D -> Run；脚下悬空 -> Fall。

func enter() -> void:
	player.jumps_used = 0
	player.velocity.x = 0.0
	player.sprite.modulate = Color(0.72, 0.88, 1.0)   # 淡蓝：待机
	player.sprite.scale = Vector2.ONE

func physics_update(_delta: float) -> void:
	if not player.is_on_floor():
		machine.change_to(machine.get_node("Fall"))
		return
	if player._has_buffered_jump():
		machine.change_to(machine.get_node("Jump"))
	elif player.get_move_axis() != 0.0:
		machine.change_to(machine.get_node("Run"))
