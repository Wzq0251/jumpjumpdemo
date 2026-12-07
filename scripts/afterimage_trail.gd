class_name AfterimageTrail
extends Node

## 残影拖尾：空中移动时按固定间隔复制 Player 当前贴图与外观，
## 残影挂到不跟随玩家的世界节点下，先冻结在生成位置，再逐渐淡出并销毁。

## 是否启用
@export var enabled: bool = true
## 生成间隔（秒）
@export var spawn_interval: float = 0.05
## 残影存活时长（秒）
@export var lifetime: float = 0.3
## 残影初始不透明度
@export var start_alpha: float = 0.4
## 速度低于该值时不生成，避免在上升顶点或近似悬停时堆积
@export var min_speed: float = 120.0

## 距离下一次生成还差的累计时间
var _accum: float = 0.0

@onready var player: Player = get_parent()

func _physics_process(delta: float) -> void:
	if not enabled or player.is_on_floor():
		_accum = 0.0
		return
	if player.velocity.length() < min_speed:
		return
	_accum += delta
	if _accum < spawn_interval:
		return
	_accum -= spawn_interval
	_spawn_ghost()

## 复制一份当前贴图并留在世界坐标中，随后淡出、回收
func _spawn_ghost() -> void:
	var src := player.sprite
	var ghost := Sprite2D.new()
	ghost.texture = src.texture
	ghost.flip_h = src.flip_h
	ghost.scale = src.scale
	ghost.modulate = src.modulate
	ghost.modulate.a = start_alpha
	ghost.z_index = -1
	# 挂到 Player 的父节点（世界，不跟随玩家），残影位置才会冻结
	player.get_parent().add_child(ghost)
	ghost.global_position = src.global_position
	var tween := ghost.create_tween()
	tween.tween_property(ghost, "modulate:a", 0.0, lifetime)
	tween.tween_callback(ghost.queue_free)
