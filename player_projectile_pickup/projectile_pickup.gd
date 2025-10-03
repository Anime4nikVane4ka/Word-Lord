extends Area2D
onready var animation = $AnimationPlayer
onready var timer = $Label
export var max_cooldown = 5.0
var on_cooldown = false
var current_cooldown = 0.0
var seconds_passed
var time_accum = 0.0

func _ready():
	animation.play("idle")
	
func _process(delta):
	if on_cooldown:
		current_cooldown -= delta		
		time_accum -= delta
		if time_accum <= -1.0:
			seconds_passed -= 1
			timer.text = str(seconds_passed)
			time_accum = 0.0
		if current_cooldown <= 0:
			$Sprite.visible = true
			$CollisionShape2D.set_deferred("disabled", false)
			on_cooldown = false
			timer.text = ""
	
func add_projectiles(player):
	player.change_projectile_number(3)
	$Sprite.visible = false
	$CollisionShape2D.set_deferred("disabled", true)
	current_cooldown = max_cooldown
	seconds_passed = int(max_cooldown)
	timer.text = str(seconds_passed)
	on_cooldown = true
