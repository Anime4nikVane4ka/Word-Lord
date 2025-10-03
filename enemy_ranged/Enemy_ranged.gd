extends KinematicBody2D

onready var animation = $AnimatedSprite
onready var death_sound = $AudioStreamPlayer
onready var frames = animation.frames
var bullet_path = preload("res://enemy_ranged/projectile/Projectile.tscn")

export var slower_reload = false # 2.0 или 4.0
export var shooting_direction = true # true - смотрит влево, false - смотрит вправо

var speed_scale:float = 1.0
var start_time: float = 1.0
var reload_time = 2.0
var current_reload_time: float = 0.0
var is_dead = false

func _ready():
	if slower_reload:
		reload_time = 4.0
		speed_scale = 0.5
		start_time = 2.0
	animation.speed_scale = speed_scale
	if not shooting_direction:
		animation.flip_h = true
	animation.play("attacking")

func _physics_process(delta):
	if is_dead:
		return
	move_and_slide(Vector2(0, 200))
	if start_time > 0:
		start_time -= delta
		return
	if not is_dead:
		if current_reload_time > 0:
			current_reload_time -= delta
		else:
			fire()
			current_reload_time = reload_time

func fire():
	var bullet = bullet_path.instance()
	if shooting_direction:
		bullet.pos = $bullet_position_left.global_position
	else:
		bullet.pos = $bullet_position_right.global_position
	bullet.dir = shooting_direction
	add_child(bullet)

func get_hit():
	animation.frames = null
	$CollisionShape2D.set_deferred("disabled", true) #отложено выключаем коллизию
	is_dead = true
	death_sound.play()
	
func respawn():
	if is_dead:
		print(self.name)
		animation.frames = frames
		current_reload_time = 1.0
		$CollisionShape2D.set_deferred("disabled", false) #отложено включаем коллизию
		is_dead = false
