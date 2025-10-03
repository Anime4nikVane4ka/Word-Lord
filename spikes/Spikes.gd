extends Area2D
export var flip = false
var damage = 1

func _ready():
	if flip:
		self.set_rotation_degrees(180.0)
func hit_player(player):	
	player.take_damage_from_enemy(damage, global_position.direction_to(player.global_position))
