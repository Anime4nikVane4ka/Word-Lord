extends Panel
func present_click():
	get_tree().change_scene("res://levels/base_level/BaseLevel.tscn")
func past_click():
	get_tree().change_scene("res://levels/past_level/PastLevel.tscn")
func future_click():
	get_tree().change_scene("res://levels/future_level/FutureLevel.tscn")
