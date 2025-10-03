extends KinematicBody2D

var pos: Vector2
var dir: bool
var speed: float = 200.0
var damage: int = 1
var velocity_vector = Vector2.RIGHT
var boss_flag = false

func _ready():
	$boss_sprite.visible = false
	if boss_flag:
		$boss_sprite.visible = true
	global_position = pos
	if dir:
		speed *= -1
func _physics_process(delta):
	move_and_slide(velocity_vector * speed)
func hit_object(object):
	if "Player" in object.name:
		object.take_damage_from_enemy(damage, global_position.direction_to(object.global_position))
		queue_free()
	if not boss_flag:
		queue_free()
