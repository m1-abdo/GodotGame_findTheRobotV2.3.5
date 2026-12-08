extends StaticBody2D

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/enemies/cannon_projectile.tscn")
const PROJECTILE_SPEED: float = 600.0
# The Shooter marker is at the cannon's mouth edge. Move the projectile just
# beyond the cannon's collision shape, in viewport/world pixels.
const MUZZLE_OFFSET: float = 14.0

func firing() -> void:
	var current_scene := get_tree().current_scene
	if current_scene == null:
		return

	var projectile_layer := current_scene.get_node_or_null("ProjectileLayer") as Node2D
	if projectile_layer == null:
		push_error("Cannon: ProjectileLayer is missing from the main scene.")
		return

	var projectile := PROJECTILE_SCENE.instantiate() as CharacterBody2D
	if projectile == null:
		push_error("Cannon: could not instantiate cannon projectile.")
		return

	# All cannons in this level point left. Using the cannon's global rotation
	# keeps the direction correct if a cannon is rotated in the editor later.
	var shoot_direction: Vector2 = Vector2.LEFT.rotated(global_rotation).normalized()
	var muzzle_position: Vector2 = ($Shooter as Node2D).global_position
	muzzle_position += shoot_direction * MUZZLE_OFFSET

	projectile_layer.add_child(projectile)
	projectile.global_position = muzzle_position
	projectile.global_rotation = shoot_direction.angle()
	projectile.call("configure_flight", shoot_direction, PROJECTILE_SPEED)
	projectile.add_collision_exception_with(self)

	$ShootSound.play()

func _on_Timer_timeout() -> void:
	firing()
