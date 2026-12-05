class_name State
extends Node

## 所有状态的基类：只定义生命周期钩子，以及对所属实体的访问方式。
## 约定：状态只“提议”切换（调用 machine.change_to），
## 真正的 exit/enter 由 StateMachine 统一执行。

var machine: StateMachine

## 便捷访问：状态机所属的玩家实体
var player: Player:
	get:
		return machine.actor as Player

## 进入该状态时调用一次（做初始化，例如赋予起跳速度）
func enter() -> void:
	pass

## 离开该状态时调用一次（做清理，例如恢复贴图缩放）
func exit() -> void:
	pass

## 每物理帧调用一次（做行为：修改速度、判断是否该切换）
func physics_update(_delta: float) -> void:
	pass
