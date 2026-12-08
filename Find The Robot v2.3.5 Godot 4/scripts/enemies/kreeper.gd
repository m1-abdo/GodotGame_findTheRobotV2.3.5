extends CharacterBody2D

var speed: float = 200.0
var up_dir: Vector2 = Vector2.UP
var grav: float = 10.0
var dir_e: int = -1

func _ready() -> void:
	$AnimationPlayer.play("move")

func _physics_process(_delta: float) -> void:
	if is_on_wall():
		speed *= dir_e
		$Sprite2D.flip_h = not $Sprite2D.flip_h

	if not is_on_floor():
		velocity.y += grav

	velocity.x = speed
	up_direction = up_dir
	move_and_slide()
