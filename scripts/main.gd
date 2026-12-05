extends Node2D

@onready var state_machine: StateMachine = $Player/StateMachine
@onready var state_label: Label = $HUD/StateLabel
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	state_machine.change_sig.connect(_on_state_changed)
 
func _on_state_changed(from_state: State, to_state: State) -> void:
	state_label.text = "State: " + String(to_state.name)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
