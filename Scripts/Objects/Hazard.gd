class_name Hazard
extends Area2D

var can_damage: bool = true
@export_enum("Normal", "Fire", "Elec", "Water") var damageType: int = 0
var playerHit: Array[Player2D] = []

func _ready() -> void:
	if !body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)

func _process(_delta: float) -> void:
	# do hit if player array isn't empty
	if (playerHit and can_damage):
		for i in playerHit:
			i.hit_player(global_position,damageType)


func _on_body_entered(body: Player2D) -> void:
	if (!playerHit.has(body)):
		playerHit.append(body)


func _on_body_exited(body: Player2D) -> void:
	if (playerHit.has(body)):
		playerHit.erase(body)
