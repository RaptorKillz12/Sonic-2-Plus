extends Area2D

@export var eggman: CutsceneEggman
@export var door: Shuttter

var activated: bool = false

func _on_body_entered(_body: Node2D) -> void:
	if activated: return
	eggman.target_animation = "Fear"
	await  get_tree().create_timer(0.5).timeout
	eggman.state = eggman.STATES.FLY
	eggman.play_animation("Fly")
	eggman.inputs = [1.0,0,0,0,0,0,0,0]
	await get_tree().create_timer(1.0).timeout
	door.force_open()


func _on_eggman_stop_point_body_entered(body: Node2D) -> void:
	if body == eggman:
		eggman.inputs = [0,0,0,0,0,0,0,0]
		eggman.velocity = Vector2.ZERO
		eggman.state = eggman.STATES.NORMAL
