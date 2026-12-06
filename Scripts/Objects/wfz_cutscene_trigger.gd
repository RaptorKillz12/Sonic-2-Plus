extends Area2D

@export var egg_shuttle: Sprite2D

var player: Player2D = null

func _on_body_entered(body: Node2D) -> void:
	if !player:
		player = body as Player2D
		_play_cutscene()

func _play_cutscene() -> void:
	pass
