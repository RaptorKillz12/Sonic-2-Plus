extends EnemyBase

var Projectile: PackedScene = preload("res://Entities/Enemies/Projectiles/ScratchProjectile.tscn")
@export var bulletSound: AudioStream = preload("res://Audio/SFX/Objects/s2br_Projectile.wav")

var awake: bool = false
var state_timer: float = 0.0
var origin: = Vector2.ZERO
var direction: int = -1
var is_shooting: bool = false
var shots_queued: int = 0

var players: Array[Player2D] = []

@onready var sprite: AnimatedSprite2D = $CluckerSprite
@onready var hitbox: Area2D = $DamageArea

func _ready() -> void:
	super()
	direction = -sign(scale.x)
	global_position.y += 16
	origin = global_position
	hitbox.monitoring = false
	sprite.hide()

func _physics_process(delta: float) -> void:
	if awake:
		run_active_state(delta)

func run_active_state(delta: float) -> void:
	state_timer -= delta
	if !is_shooting and state_timer <= 0:
		#Prioritize shooting
		if shots_queued > 0:
			is_shooting = true
			sprite.play("Shoot")
			shootBullet()
			return
		var diff: Vector2 = GlobalFunctions.get_orientation_to_player(global_position)
		var dir_test: int = sign(diff.x)
		if dir_test != direction and dir_test != 0:
			is_shooting = true
			sprite.play("Turn")
			state_timer = 1.0
			shots_queued = 3

func shootBullet() -> void:
	# Shoot stabdard bullet
	SoundDriver.play_sound(bulletSound)
	var bullet: Node2D = Projectile.instantiate()
	get_parent().add_child(bullet)
	# set position with offset
	bullet.global_position = global_position + Vector2(16*direction,8)
	bullet.scale.x = 1
	bullet.velocity.x = (direction * 200)

func _on_clucker_sprite_animation_finished() -> void:
	is_shooting = false
	if sprite.animation == "Turn":
		direction = 0-direction
		scale.x = 0-scale.x
		sprite.play("default")
	if sprite.animation == "Shoot":
		shots_queued -= 1
		if shots_queued == 0:
			$ReloadTimer.start(1.0)
	sprite.play("default")
	if players.is_empty():
		await disappear()

func _on_reload_timer_timeout() -> void:
	shots_queued = 3

func disappear() -> void:
	shots_queued = 0
	var tween: Tween = create_tween()
	tween.tween_property(self,"global_position:y",origin.y,0.25)
	await get_tree().create_timer(0.25).timeout
	if players.is_empty():
		sprite.hide()
		hitbox.monitoring = false
		awake = false
	else:
		await appear()

func appear() -> void:
	sprite.show()
	var tween: Tween = create_tween()
	tween.tween_property(self,"global_position:y",origin.y-16,0.25)
	await get_tree().create_timer(0.25).timeout
	hitbox.monitoring = true
	awake = true
	is_shooting = false
	state_timer = 0.5
	shots_queued = 3


func _on_player_sensor_body_entered(body: Node2D) -> void:
	if body is Player2D:
		if players.is_empty():
			players.append(body)
			await appear()


func _on_player_sensor_body_exited(body: Node2D) -> void:
	if body is Player2D:
		players.erase(body)
