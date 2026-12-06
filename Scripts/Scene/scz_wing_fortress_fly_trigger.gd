extends VisibleOnScreenNotifier2D

@export var wing_fortress: Node2D
var active: bool = false

func _process(delta: float) -> void:
	if active: wing_fortress.global_position += Vector2(128,-88)*delta

func _on_screen_entered() -> void:
	active = true
