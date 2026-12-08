extends CharacterBody2D

const SAFE_MUZZLE_TRAVEL: float = 60.0
const MAX_LIFETIME: float = 6.0

var _direction: Vector2 = Vector2.LEFT
var _speed: float = 600.0
var _age: float = 0.0
var _travelled_distance: float = 0.0

@onready var _hit_check: Area2D = $HitCheck

func configure_flight(direction: Vector2, speed: float) -> void:
	_direction = direction.normalized()
	_speed = maxf(speed, 0.0)

func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= MAX_LIFETIME:
		queue_free()
		return

	if _speed > 0.0 and not _direction.is_zero_approx():
		var movement: Vector2 = _direction * _speed * delta
		# The projectile layer is unscaled. Mask 0 makes movement deterministic;
		# HitCheck handles world impacts separately without blocking at the muzzle.
		move_and_collide(movement)
		_travelled_distance += movement.length()

	for body in _hit_check.get_overlapping_bodies():
		if not is_instance_valid(body) or body == self:
			continue
		if body.is_in_group("fgh") or body.is_in_group("player"):
			continue
		if body.is_in_group("til") and _travelled_distance < SAFE_MUZZLE_TRAVEL:
			continue
		queue_free()
		return
