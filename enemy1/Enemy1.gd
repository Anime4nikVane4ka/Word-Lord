extends melee_enemy

#onready var animation = $AnimatedSprite
#onready var death_sound = $AudioStreamPlayer
#onready var frames = animation.frames
#
#var gravity = Vector2.DOWN
#var damage: int = 1
#var speed: float = 100.0
#var current_position: float = 0.0 # положение персонажа относительно пути патрулирования
#var path_length: float
#var is_patrolling_back = false
#var is_dead = false
#var flip_flag = false
#var patrol_path: Curve2D
#
#func _ready():
#	if has_node("Node/Path2D"): # Node нужен для того, чтобы Path2D потерял глобальные координаты
#		var path = get_node("Node/Path2D")
#		patrol_path = path.curve
#		path_length = patrol_path.get_baked_length()
#		if patrol_path.get_point_position(0).x < patrol_path.get_point_position(1).x:
#			flip_flag = true
#			animation.flip_h = true # Если при запуске идет слева нараво, зеркалим спрайт
#	animation.play("idle")
#
#func _process(delta):
#	if is_dead:
#		return
#	var move_direction = gravity
#	move_and_slide(move_direction * speed, Vector2.UP)
#	_patrol(delta)
#
#func _patrol(delta):
#	if not patrol_path:
#		return
#	animation.play("running")	
#	var offset = 0.0
#	if not is_patrolling_back:
#		offset = current_position + (speed * delta)
#		if current_position >= path_length:
#			is_patrolling_back = true
#			animation.flip_h = not flip_flag
#	else:
#		offset = current_position - (speed * delta)
#		if current_position <= 0:
#			is_patrolling_back = false
#			animation.flip_h = flip_flag
#	current_position = offset
#	var point = patrol_path.interpolate_baked(offset)
#	global_position.x = point.x
#
#func get_hit():
#	animation.frames = null
#	$CollisionShape2D.set_deferred("disabled", true) #отложено выключаем коллизию, то есть в следующем такте
#	$Attack_area/CollisionShape2D.set_deferred("disabled", true)
#	is_dead = true
#	death_sound.play()
#
#func respawn():
#	if is_dead:
#		animation.frames = frames
#		$CollisionShape2D.set_deferred("disabled", false) #отложено включаем коллизию, то есть в следующем такте
#		$Attack_area/CollisionShape2D.set_deferred("disabled", false)
#		is_dead = false
#
#func attack(player: KinematicBody2D):
#	player.take_damage_from_enemy(damage, global_position.direction_to(player.global_position))
