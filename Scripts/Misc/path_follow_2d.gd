class_name PathFollower
extends PathFollow2D

@export var speed: float = 8.0
@export var progressing: bool = true
@export var only_at_start: bool = false

func _ready() -> void:
	if only_at_start and Global.saved_checkpoint >= 0 or !visible:
		queue_free()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if progressing: progress += delta*speed
