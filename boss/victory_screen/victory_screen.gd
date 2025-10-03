extends CanvasLayer

var main_menu_path = "res://levels/main_menu/main_menu.tscn"
func _ready():
	$AnimationPlayer.play("appearing")
	$AudioStreamPlayer.play()
func return_to_main_menu():
	get_tree().change_scene(main_menu_path)
