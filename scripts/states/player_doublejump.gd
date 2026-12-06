class_name PlayerDoublejump
extends State

func enter() -> void:
	player.last_jump_time = -1_000_000
	player.coyote_time = 0
	player.jumps_used += 1
	player.velocity.y = player.jump_velocity
	player.sprite.modulate = Color(0.224, 0.31, 0.96, 1.0)   
	player.sprite.scale = Vector2(0.85, 1.15)    

func exit() -> void:
	player.sprite.scale = Vector2.ONE
	
func physics_update(_delta: float) -> void:
	var axis := player.get_move_axis()
	if axis != 0.0:
		player.velocity.x = axis * player.move_speed
		player.face_direction(axis)
	if player.velocity.y >= 0.0:
		machine.change_to(machine.get_node("Fall"))
