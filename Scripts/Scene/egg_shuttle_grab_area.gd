extends Area2D

## Sound to play when the bar is grabbed
@export var grabSound: AudioStream = preload("res://Audio/SFX/Player/s2br_Grab.wav")
var players: Array[Player2D] = [] # Tracks the players that are active within the gimmick

func _ready() -> void:
	$Grab.stream = grabSound

func _physics_process(delta: float) -> void:
	# Iterate through every player to see if they should be mounted to the bar
	for i: Player2D in players:
		# ignore if player is dead
		if i.currentState == i.STATES.DIE:
			break
		
		# Drop all the speed values to 0 to prevent issues.
		i.groundSpeed = 0
		i.movement.x = 0
		# this gimmick needs to be used in conjunction with the wind current,
		# vertical movement is handled by the current so we just slow it down here
		i.movement.y = i.movement.y*0.25
		i.cam_update()
	
	for i: Player2D in players:
		if i.currentState == i.STATES.ANIMATION:
			i.global_position.x = global_position.x


func _on_body_entered(player: Player2D) -> void:
	players.append(player)
	$Grab.play()
	# use offset vertical bar cling if the sprite is flipped
	player.set_state(player.STATES.ANIMATION, player.currentHitbox.HORIZONTAL)
	player.sprite.flip_h = true
	player.velocity = Vector2.ZERO
	player.animator.play("clingVerticalBar")
