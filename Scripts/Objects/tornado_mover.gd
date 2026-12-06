class_name TornadoMover
extends Node2D

#Handle the following logic for the Tornado in Sky Chase Zone and Wing Fortress.
@export_group("Movement Properties")
@export var target_position: Node2D
@export var move_speed: float

@export_group("Player Management")
@export var grab_player_at_start: bool = false
@export var allow_player_steering: bool = true
@export var free_player_on_jump: bool = true

var player: Player2D = null
@onready var tornado: Tornado2D = get_node("Tornado")
@onready var parent: Node = get_parent()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if grab_player_at_start and Global.saved_checkpoint < 0:
		player = Global.players[0]
	
	tornado.player_touched.connect(player_touched)
	tornado.plane_damaged.connect(tornado_damage)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_instance_valid(tornado):
		if tornado.global_position.y > Global.hardBorderBottom:
			tornado.queue_free()
			player = null
			queue_free()
	else:
		player = null
		queue_free()

	if allow_player_steering and player:
		global_position.x = player.global_position.x - 32
		var camera: Camera2D = player.camera
		if Global.stage_cleared:
			global_position.x = move_toward(global_position.x,camera.limit_left+160,delta*128)
			player.position.x = global_position.x+32

		if player.movement.y < 0:
			global_position.y += delta*64
		elif player.movement.y > 0:
			global_position.y -= delta*32
	
		if player.currentState != player.STATES.SPINDASH:
			global_position.y += player.inputs[1]*(delta*64)
			global_position.y = round(global_position.y)
			
			if player.ground and player.inputs[1] != 0 and tornado.standing_players.has(player):
				player.position.y = global_position.y - 11
				player.verticalSensorMiddle.force_raycast_update()
				## Shitty hackish way of doing it
				for i in 8:
					if!player.verticalSensorMiddle.is_colliding():
						player.global_position.y += 1
						player.verticalSensorMiddle.force_raycast_update()
		global_position.y = clamp(global_position.y,camera.limit_top + 40,camera.limit_bottom - 64)
	elif player:
		player.position.x = global_position.x + 32
		global_position.x += move_speed*delta
	else:
		global_position.x += move_speed*delta

func tornado_damage() -> void:
	allow_player_steering = false
	player = null
	

func player_touched(new_player: Player2D) -> void:
	if !player: player = new_player
