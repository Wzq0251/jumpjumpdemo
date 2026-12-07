class_name Player
extends CharacterBody2D

## 玩家实体（物理与数据层）。
## 与“状态”无关的职责都放在这里：重力、碰撞移动、出界复位、输入读取。
## “怎么动、何时切换状态”全部交给 StateMachine 下的各状态节点。

const RESPAWN_POINT := Vector2(300.0, 600.0)
@export var max_jump:int = 2
var jumps_used:int = 0
## 土狼时间：走出平台边缘后仍允许做第一次跳跃的宽限窗口（秒）
@export var coyote_duration: float = 0.15
## 剩余窗口时长；> 0 表示窗口开启，<= 0 表示已关闭
var coyote_time: float = 0.0
## 跳跃缓冲时间
@export var jump_buffer_duration: float = 0.1
## 记录上一次按下jump跳跃键的时间戳,负数为当前无跳跃事件待响应
var last_jump_time:int = -1_000_000
## 可变跳跃高度：上升中按住跳跃键时的重力缩放（< 1 表示重力减小、升得更高）
@export var jump_hold_gravity_scale: float = 0.5
## 可变跳跃高度：按住跳跃键获得减重力收益的最长时间（秒）
@export var jump_hold_duration: float = 0.25
## 当前生效的重力缩放：由上升状态逐帧设置，其余时刻保持 1.0
var gravity_scale: float = 1.0
@export var move_speed := 300.0       # 水平移动速度（像素/秒）
@export var jump_velocity := -600.0   # 起跳初速度（负数向上）

@onready var sprite: Sprite2D = $Sprite2D
@onready var state_machine: StateMachine = $StateMachine

func _ready() -> void:
	# StateMachine 的 _ready 会先于 Player._ready 执行（子节点优先），
	# 所以在玩家自己的 _ready 里启动状态机，确保 sprite 等成员已就绪。
	state_machine.start()

func _physics_process(delta: float) -> void:
	# 记录上一次跳跃按下的时间
	if wants_jump():
		last_jump_time = Time.get_ticks_msec()
	# 0. 维护土狼窗口：站在地上时顶满，腾空后开始倒计时
	if is_on_floor():
		coyote_time = coyote_duration
	else:
		coyote_time = maxf(coyote_time - delta, 0.0)
	# 1. 当前状态决定如何修改 velocity（移动、起跳、空中控制……）
	state_machine.physics_update(delta)
	# 2. 与状态无关的公共物理：重力（缩放系数由上升状态逐帧给出）
	if not is_on_floor():
		velocity += get_gravity() * gravity_scale * delta
	move_and_slide()
	# 3. 掉出屏幕后复位到出生点
	if global_position.y > 800.0:
		_respawn()

## 读取 A/D 的输入方向（-1 左，0 无，1 右）
func get_move_axis() -> float:
	return Input.get_axis("move_left", "move_right")

## 本帧是否刚按下跳跃键（W）
func wants_jump() -> bool:
	return Input.is_action_just_pressed("jump")

## 当前是否按住跳跃键（W）；用于可变跳跃高度
func is_jump_held() -> bool:
	return Input.is_action_pressed("jump")

## 根据移动方向翻转贴图朝向
func face_direction(axis: float) -> void:
	if absf(axis) > 0.01:
		sprite.flip_h = axis < 0.0

func _respawn() -> void:
	global_position = RESPAWN_POINT
	velocity = Vector2.ZERO
	coyote_time = 0.0
	last_jump_time = -1_000_000
	gravity_scale = 1.0
	state_machine.change_to(state_machine.get_node("Idle"))

## 判断当前状态下是否能起跳，若使用的次数小于最大跳跃次数则可以跳起
func _can_jump() -> bool:
	return jumps_used < max_jump

## 判断是否可以起跳
func _has_buffered_jump() -> bool:
	return Time.get_ticks_msec() - last_jump_time <= int(jump_buffer_duration * 1000.0)
