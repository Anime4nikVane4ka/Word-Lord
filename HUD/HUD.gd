extends CanvasLayer

onready var hp_container = $Control/HP_container
onready var projectile_container = $Control/Projectile_container
onready var pick_button = $Control/pick/pick
var hp_texture = preload("res://HUD/hud/heart_texture_2.0.png")
var projectile_texture = preload("res://boss/boss_bullet.png")

func _ready():
	pick_button.action = "player_fire"

func update_hp(hp: int):
	var current_hp = hp_container.get_child_count()
	if hp > current_hp:
		for i in range(hp - current_hp):
			var texture_rect = TextureRect.new()
			texture_rect.texture = hp_texture
			hp_container.add_child(texture_rect)
	elif hp < current_hp:
		for i in range(current_hp - hp):
			hp_container.remove_child(hp_container.get_child(0))
			
func update_projectile(count: int):
	var current_count = projectile_container.get_child_count()
	if count > current_count:
		for i in range(count - current_count):
			var texture_rect = TextureRect.new()
			texture_rect.texture = projectile_texture
			projectile_container.add_child(texture_rect)
	elif count < current_count:
		for i in range(current_count - count):
			projectile_container.remove_child(projectile_container.get_child(0))

func update_lvl(lvl, sentence):
	$Control/Label.text = str(lvl)
	$Control/first_sentence.text = sentence
