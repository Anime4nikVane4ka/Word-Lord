extends Node2D
signal victory()
var bullet_path = preload("res://enemy_ranged/projectile/Projectile.tscn")
var hp_texture = preload("res://boss/heart_boss_2.0.png")
var boss_colors = {2: Color(0.945313, 0.48526, 0.48526), 1: Color(0.9375, 0.234375, 0.234375)}
var active = false
var current_reload: float
var max_reload: float = 3.0
var attack = "none"
var attack_pool = ["fire", "aura", "side_fire"]
var hp = 3
var shots_fired: int = 0
var max_shots: int = 3
var shot_frame: int
var freq = 10
var aura_offset: Vector2
var side: String
var side_velocity = {"left": Vector2(1, 0), "top": Vector2(0, 1)}
var speed = 200.0
var side_node: Node2D
var player: KinematicBody2D
onready var aura = $aura
onready var damage_animation = $damage_animation
onready var hp_container = $CanvasLayer/HP_container

func _ready():
	self.connect("victory", get_parent(), "show_victory_screen")
	$AnimatedSprite.play("idle")
	$CanvasLayer.visible = false
	for i in range(hp - $CanvasLayer/HP_container.get_child_count()):
			var texture_rect = TextureRect.new()
			texture_rect.texture = hp_texture
			hp_container.add_child(texture_rect)
	damage_animation.frame = 0
	damage_animation.visible = false
	print($CanvasLayer.visible)
	
func _physics_process(delta):
	if not active:
		return
	match attack:
		"none": 
			if current_reload <= 0:
				attack = pick_random(attack_pool)
				current_reload = max_reload
			else:
				current_reload -= delta
		"fire":
			if shots_fired <= max_shots:
				if shot_frame == freq:
					shot_frame = 0
					shots_fired += 1
					fire(global_position, global_position.direction_to(player.global_position) + Vector2(0, pick_random([-0.15, 0, 0.15])))
				else:
					shot_frame += 1
			else:
				shots_fired = 0
				attack = "none"
		"aura":
			if player.is_on_floor():
				aura_offset.y = 0
			else:
				aura_offset.y = player.move_direction.y * (player.speed / 2)
			aura_offset.x = player.move_direction.x * (player.speed / 2)
			aura.start_attack(player.global_position - global_position + aura_offset, player)
			attack = "none"
		"side_fire":
			side = pick_random(["left", "top"])
			side_node = get_node(side)
			for i in range(side_node.get_child_count()):
				fire(side_node.get_child(i).global_position, side_velocity[side], speed)
			attack = "none"
	
func fire(position_: Vector2, velocity_vector_: Vector2, speed_ = 200.0):
	var bullet = bullet_path.instance()
	bullet.pos = position_
	bullet.velocity_vector = velocity_vector_
	bullet.speed = speed_
	bullet.boss_flag = true
	add_child(bullet)	
func take_damage():
	hp-=1
	damage_animation.visible = true
	damage_animation.play("take_damage")
	hp_container.remove_child(hp_container.get_child(0))
	if hp == 0:
		emit_signal("victory")
		active = false
		$AnimationPlayer.play("disappear")
		return
	max_reload -= 0.5
	freq -= 2
	max_shots += 2
	aura.scale = aura.scale + Vector2(0.2, 0.2)
	speed += 50.0	
	$AnimatedSprite.modulate = boss_colors[hp]
func activate():
	$CanvasLayer.visible = true
	player = get_parent().get_node("Player")
	active = true
	
	print($CanvasLayer.visible)

func damage_animation_finished():
	damage_animation.visible = false
	damage_animation.frame = 0
func pick_random(array): 
	return array[randi() % array.size()]
