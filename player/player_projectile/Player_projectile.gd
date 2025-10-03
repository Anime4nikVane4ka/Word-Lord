extends KinematicBody2D

var pos: Vector2
var dir: bool
var speed: float = 300.0
var damage: int = 1
var velocity_vector = Vector2.RIGHT

func _ready():
	global_position = pos

func _physics_process(delta):
	move_and_slide(velocity_vector * speed)
	
func hit_object(object):
	if "Enemy" in object.name:
		object.get_hit()
	queue_free()
