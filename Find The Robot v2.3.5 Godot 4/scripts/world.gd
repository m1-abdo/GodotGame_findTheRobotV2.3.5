extends Node2D

func _ready():
	
	$play/backGround.visible = true
func _physics_process(_delta):
	
	if Input.is_action_pressed("Control") and Input.is_action_pressed("Q") :
		get_tree().quit()
