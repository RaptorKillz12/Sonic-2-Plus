extends CharacterBody2D

@export var flames: Array[Sprite2D]


@onready var target_position: Vector2 = global_position

signal target_reached


func _physics_process(delta: float) -> void:
	
	
	for i in flames:
		if velocity.x != 0.0:
			i.visible = !i.visible
		else:
			i.hide()
