extends Area2D
onready var animation = $AnimatedSprite
var damage = 1

func _ready():
	animation.play("moving")
	get_node("AnimationPlayer").play("move")
func hit_player(player):
	player.take_damage_from_enemy(damage, global_position.direction_to(player.global_position))
