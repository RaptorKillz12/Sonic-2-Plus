extends BossBase

@onready var jets: AnimatedSprite2D = $SilverSonic/Jet

var jet_sfx: AudioStream = preload("res://Audio/SFX/Ambiance/Jets.wav")

# Behavior controls
var phase: int = 0
var phase_timer: float = 0

signal OpenDoor
signal CloseDoor

func _on_boss_started() -> void:
	jets.show()
	velocity.y = 60.0
	vulnerable = false
	$Timers/JetTime.start()

func _ready() -> void:
	super()
	global_position.y -= 320

func _physics_process(delta: float) -> void:
	if !active: return
	# boss phase
	match(phase):
		0: # intro
			move_and_slide()
			if is_on_floor():
				velocity = Vector2.ZERO
				phase = 1
				jets.hide()
				$Timers/JetTime.stop()
				vulnerable = true
		

	super(delta)

func set_animation(_animation: StringName = "default", time: float = 0.0) -> void:
	if time: animation_timer.start(time)

func do_spine_attack()->void:
	$SilverSonic/Spines.play("attack")
	await get_tree().create_timer(3.0).timeout
	$SilverSonic/Spines.play("default")

func on_first_defeat() -> void:
	super()

func _mark_defeated() -> void:
	super()
	OpenDoor.emit()
	queue_free()

func _on_jet_time_timeout() -> void:
	SoundDriver.play_sound2(jet_sfx)
