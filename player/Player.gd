extends KinematicBody2D

signal hp_changed(hp)
signal projectile_changed(number)
signal player_is_dead()

const JUMP_STRENGTH = -2.9
const INVULNERABLE_TIME = 2.0
const PUSH_DISTANCE = 75.0
const PUSH_SPEED = 300.0 
const PUSH_TIME = 1.0
const GRAVITY = Vector2(0, 1.25) # (0, 1)

export var skin: String = "1"

onready var sfx_jump = $sfx_jump
onready var sfx_taking_damage = $sfx_taking_damage
onready var ray_down = $RayCastDown
onready var ray_stairs = $RayCastStairs
onready var animated_sprite = $AnimatedSprite
onready var animation_player = $AnimationPlayer
onready var wrong = $RichTextLabel

var move_direction: Vector2
var speed: float = 220.0
var jump_velocity: float = 0.0
var hp: int = 3
var invulnerable_time: float = 0.0
var push_point = null
var push_time: float
var is_dead = false
var double_jump_available = false
var second_jump_used = false
var showing_wrong_answer = false
var wrong_answer_timer = 3.0
var positions_coordinates = []
var radius = 100.0
var projectile_path = preload("res://player/player_projectile/Player_projectile.tscn")
var projectile = KinematicBody2D
var projectile_counter = 0
var max_projectiles = 6

func _ready():
	wrong.visible = false
	self.connect("player_is_dead", get_parent(), "player_is_dead")
	self.connect("hp_changed", get_parent().get_node("HUD"), "update_hp")
	self.connect("projectile_changed", get_parent().get_node("HUD"), "update_projectile")
	call_deferred("change_hp", 0) # для отображения начального здоровья персонажа
	play_animation("idle" + skin)

func _physics_process(delta: float):
	if is_dead:
		move_and_slide(GRAVITY * speed)
		play_animation("death" + skin)
		return
	
	if invulnerable_time >= 0:
		invulnerable_time -= delta
		animation_player.play("invulnerable")
	else:
		animation_player.seek(0, true) # выставляем нулевой фрейм анимации
		animation_player.stop() # выключаем анимацию
			
	if push_point and global_position.distance_to(push_point) >= 5 and push_time > 0: # distance_to возвращает расстояние между двумя векторами
		move_and_slide(global_position.direction_to(push_point) * PUSH_SPEED, Vector2.UP) # direction_to возращает вектор, указывайющий в push_point
		play_animation("idle" + skin)
		push_time -= delta
		return
	elif push_point:
		push_point = null
		
	move_direction = GRAVITY
	if Input.is_action_pressed("move_left"):
		move_direction.x = -1
		animated_sprite.flip_h = true
	elif Input.is_action_pressed("move_right"):
		move_direction.x = 1
		animated_sprite.flip_h = false
		
	if is_on_floor() and second_jump_used:
		second_jump_used = false
	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or ray_stairs.is_colliding():
			jump_velocity = JUMP_STRENGTH
			sfx_jump.play()
		elif double_jump_available and not second_jump_used:
			print()
			jump_velocity = JUMP_STRENGTH
			sfx_jump.play()
			second_jump_used = true
	
	if jump_velocity < 1.0:
		jump_velocity += GRAVITY.y * delta * 4
		move_direction.y = jump_velocity
		
	if move_direction.y > 0 and ray_down.is_colliding():
		hit_enemy(ray_down.get_collider())
		
	if Input.is_action_just_pressed("player_fire") and projectile_counter > 0:
		change_projectile_number(-1)
		projectile = projectile_path.instance()
		if animated_sprite.is_flipped_h():
			projectile.velocity_vector *= -1
		projectile.pos = global_position + Vector2(0, -30)
		get_parent().add_child(projectile)
		
	play_move_animation(move_direction)
	move_and_slide(move_direction * speed, Vector2.UP) # вектор (0, -1) нужен, чтобы задать, где верх (небо) относительно персонажа 	
	
func play_move_animation(move_direction: Vector2):
	if move_direction == GRAVITY and is_on_floor():
		play_animation("idle" + skin)
	elif move_direction.x != 0 and is_on_floor():
		play_animation("running" + skin)
	elif move_direction.y < 0:
		play_animation("jumping" + skin)
	elif move_direction.y > 0:
		play_animation("falling" + skin)

func play_animation(animation: String):
	animated_sprite.play(animation)
	
func _process(delta):
	if showing_wrong_answer:
		if wrong_answer_timer > 0:
			wrong_answer_timer -= delta
		else:
			showing_wrong_answer = false
			wrong.visible = false
			wrong_answer_timer = 3.0
			
	for i in range(positions_coordinates.size()):
		var dir = positions_coordinates[i] - global_position
		var angle = dir.angle()
		var offset = Vector2.RIGHT.rotated(angle) * radius
		var arrow = get_node("arrows/arrow" + str(i))
		arrow.global_position = global_position + offset
		arrow.rotation = angle
	
func hit_enemy(enemy: KinematicBody2D):
	if enemy.has_method("get_hit"):
		enemy.get_hit()
	jump_velocity += JUMP_STRENGTH / 1.5 - 1.0

func take_damage_from_enemy(damage: int, attack_direction: Vector2):
	if not invulnerable_time > 0.0:
		invulnerable_time = INVULNERABLE_TIME
		change_hp(-damage)		
		push_point = global_position + Vector2(attack_direction.x * PUSH_DISTANCE, -1 * PUSH_DISTANCE / 2)
		push_time = PUSH_TIME

func change_hp(diff: int):
	hp += diff
	if diff < 0:
		sfx_taking_damage.play()
	emit_signal("hp_changed", hp)
	if hp == 0:
		is_dead = true
		emit_signal("player_is_dead")
		
func change_projectile_number(diff: int):
	if projectile_counter + diff >= max_projectiles:
		projectile_counter = max_projectiles
	else:
		projectile_counter += diff
	emit_signal("projectile_changed", projectile_counter)
		
func wrong_answer(index: int):
	hide_arrows([index])
	change_hp(-1)
	showing_wrong_answer = true
#	wrong.visible = true
	
func correct_answer():
	for i in $arrows.get_children():
		i.visible = true
		
func hide_arrows(arrows: Array):
	for i in arrows:
		get_node("arrows/arrow" + str(i)).visible = false
	
func respawn():
	get_tree().reload_current_scene()
