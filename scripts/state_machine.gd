class_name StateMachine
extends Node

## 状态机本体，只负责三件事：
## 1. 初始化时给所有子状态注入反向引用（每个状态知道自己的 machine）；
## 2. 统一执行“退出旧状态 -> 进入新状态”（保证 enter/exit 成对出现）；
## 3. 把每物理帧的更新转发给当前状态。
## 每个状态自己决定“何时离开”，但不能自行执行切换——必须走 change_to。

@export var initial_state: State

var current: State
var actor: Node   # 状态机所服务的实体（本 demo 中即 Player）

signal change_sig(fromstate:State ,tostate:State)
func _ready() -> void:
	actor = get_parent()
	for child in get_children():
		if child is State:
			child.machine = self

## 由所属实体在所有节点就绪后调用（见 Player._ready）。
## 子节点的 _ready 先于父节点执行，若在这里启动初始状态，
## 状态的 enter() 里访问玩家的 @onready 成员会得到 null。
func start() -> void:
	current = initial_state
	current.enter()

func physics_update(delta: float) -> void:
	current.physics_update(delta)


func change_to(next: State) -> void:
	if next == current:
		return
	current.exit()
	change_sig.emit(current, next)
	current = next
	current.enter()
