extends CharacterBody2D

@export var speed = 500
@export var jump_strength = 1000
@export var maximum_jump = 2
@export var double_jump_strength = 550
@export var gravity = 50

@export var res_one = Vector2()
@export var res_tow = Vector2()
@export var res_three = Vector2()
@export var res_four = Vector2()
@export var res_five = Vector2()

var _jump_made = 0
var jump_ar = false
var respwon_point = Vector2()
var _harts = 3
var Teemer = true
var m_RL = true
var ms = 0
var s = 0
var m = 0

func _ready():
	respwon_point = global_position
	$End/ControlPT/GameTT/Timer.stop()
	$Black2.visible = true
	m_RL = false
	$Pused.start()

func _physics_process(_delta: float) -> void:
	moving()
	update_walk_sound()
	animation_rom()
	hearts_animition()
	respownPP()

	if _harts == 0:
		get_tree().reload_current_scene()

	if Teemer:
		TimerPPP()

func moving():
	if m_RL:
		var horizontal_direction = (
			Input.get_action_strength("ui_right")
			- Input.get_action_strength("ui_left")
		)
		velocity.x = horizontal_direction * speed

	velocity.y += gravity

	var is_double_jump = Input.is_action_just_pressed("ui_up") and not is_on_floor()
	var is_jump_cancelled = Input.is_action_just_released("ui_up") and velocity.y < 0.0
	var is_idling = is_on_floor() and is_zero_approx(velocity.x)
	var is_running = is_on_floor() and not is_zero_approx(velocity.x)
	var jump_started := false

	if m_RL:
		if Input.is_action_just_pressed("ui_up") and jump_ar:
			_jump_made += 1
			velocity.y = -jump_strength
			jump_started = true
		elif is_double_jump:
			_jump_made += 1
			if _jump_made <= maximum_jump:
				velocity.y = -double_jump_strength
				jump_started = true
		elif is_jump_cancelled:
			velocity.y = 0.0
		elif is_idling or is_running:
			_jump_made = 0

	move_and_slide()
	if jump_started and $JumpSound.stream != null:
		$JumpSound.stop()
		$JumpSound.play()

func update_walk_sound() -> void:
	# Start the existing looping footstep recording only while the player is
	# actually moving on the ground. Stop it immediately when jumping or idle.
	var should_play_walk := m_RL and is_on_floor() and absf(velocity.x) > 10.0
	if should_play_walk:
		if $WalkSound.stream != null and not $WalkSound.playing:
			$WalkSound.play(0.0)
	elif $WalkSound.playing:
		$WalkSound.stop()

func animation_rom():
	if is_on_floor() and velocity.x == 0:
		$AnimationPlayer.play("idle")
	if is_on_floor() and velocity.x != 0:
		$AnimationPlayer.play("walk")
	if not is_on_floor():
		$AnimationPlayer.play("jump")

	if velocity.x > 0:
		$Sprite2D.flip_h = false
	if velocity.x < 0:
		$Sprite2D.flip_h = true

	if $Sprite2D.flip_h == false:
		$earth/CollisionShape2D.position.x = -10
	if $Sprite2D.flip_h == true:
		$earth/CollisionShape2D.position.x = 8

func _on_earth_body_entered(body):
	if body.is_in_group("til"):
		jump_ar = true

func _on_earth_body_exited(body):
	if body.is_in_group("til"):
		jump_ar = false

func respownPP():
	if global_position.x > 60 * 2.4 and res_one > respwon_point:
		respwon_point = res_one * 2.4

	if global_position.x > 440 * 2.4 and res_tow > respwon_point:
		respwon_point = res_tow * 2.4

	if global_position.x > 969 * 2.4 and res_three > respwon_point:
		respwon_point = res_three * 2.4

	if global_position.x > 1480 * 2.4 and res_four > respwon_point:
		respwon_point = res_four * 2.4

	if global_position.x > 1900 * 2.4 and res_five > respwon_point:
		respwon_point = res_five * 2.4

func hearts_animition():
	if _harts == 3:
		$harts_anim.play("full")
	if _harts == 2:
		$harts_anim.play("fusa")
	if _harts == 1:
		$harts_anim.play("sasa")
	if _harts == 0:
		$harts_anim.play("empty")

func _on_Area2D_body_entered(body):
	if body.is_in_group("killer"):
		global_position = respwon_point
		$Camera2D.reset_smoothing()
		_harts -= 1
		$End/ControlPT/GameTT/Timer.stop()
		$Black2.visible = true
		m_RL = false
		$Pused.start()
		velocity = Vector2.ZERO

	if body.is_in_group("ven"):
		m_RL = false
		$PointLight2D.visible = false
		$End.visible = true
		Teemer = false

	if body.is_in_group("guug"):
		get_tree().change_scene_to_file("res://scenes/ui/game_over.tscn")

func TimerPPP():
	if ms > 9:
		s += 1
		ms = 0

	if s > 59:
		m += 1
		s = 0

	$End/ControlPT/GameTT/Label.text = str(m, ":", s, ".", ms)

	if m > 59:
		get_tree().reload_current_scene()

func _on_Timer_timeout():
	ms += 1

func _on_Button_pressed():
	get_tree().quit()

func _on_Pused_timeout():
	$End/ControlPT/GameTT/Timer.start()
	$Black2.visible = false
	m_RL = true
	$Pused.stop()

func _on_PlayAgin_pressed():
	get_tree().change_scene_to_file("res://scenes/levels/main_world.tscn")
