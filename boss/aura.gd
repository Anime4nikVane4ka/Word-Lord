extends Area2D

var this_attack = false
var aura_time: float = 0
var player: KinematicBody2D
onready var aura_collision = $CollisionShape2D
onready var animation = $AnimatedSprite

func _ready():
	aura_collision.disabled = true
	animation.visible = false	
func start_attack(aura_position_: Vector2, player_: KinematicBody2D):
	this_attack = true
	self.position = aura_position_
	player = player_
	animation.visible = true
	animation.play("inactive")
func _physics_process(delta):
	if not this_attack:
		return
	elif aura_time <= 2:
		if aura_time >= 1:
			aura_collision.disabled = false
			animation.play("active")
		aura_time += delta
	else:
		aura_time = 0
		this_attack = false
		aura_collision.disabled = true
		animation.visible = false
	if self.overlaps_body(player):
		player.take_damage_from_enemy(1, self.global_position.direction_to(player.global_position))
