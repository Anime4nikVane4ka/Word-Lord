extends Area2D
onready var animation = $AnimationPlayer
onready var sound = $AudioStreamPlayer

func _ready():
	animation.play("idle")
func heal(player):
	sound.play()
	player.change_hp(1)
	$Sprite.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	
