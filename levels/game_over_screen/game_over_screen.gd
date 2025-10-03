extends CanvasLayer

var present_path = "res://levels/base_level/BaseLevel.tscn"
var past_path = "res://levels/past_level/PastLevel.tscn"
var future_path = "res://levels/future_level/FutureLevel.tscn"
var main_menu_path = "res://levels/main_menu/main_menu.tscn"
var level_scene_name: String
func _ready():
	$AnimationPlayer.play("appearing")
	$AudioStreamPlayer.play()
func retry():
	level_scene_name = get_parent().name
	match level_scene_name:
		"BaseLevel": get_tree().change_scene(present_path)
		"PastLevel": get_tree().change_scene(past_path)
		"FutureLevel": get_tree().change_scene(future_path)
func return_to_main_menu():
	get_tree().change_scene(main_menu_path)
