extends Area2D
signal wrong(index)
signal correct()

var text: String
var correct_text: String
var index: int
var button: TouchScreenButton

func _ready():
	self.connect("body_entered", self, "player_entered")
	self.connect("body_exited", self, "player_exited")

func player_entered(player):
	button.action = ""
	button.connect("pressed", self, "pick_word")

func player_exited(player):
	button.action = "player_fire"
	button.disconnect("pressed", self, "pick_word")

func pick_word():
	if text == correct_text:
		emit_signal("correct")
	else:
		$word_pos_text.bbcode_text = ""
		$word_pos_collision.disabled = true
		emit_signal("wrong", index)
		
func set_text(text_: String, index_: int, correct_text_: String):
	text = text_
	index = index_
	correct_text = correct_text_
	$word_pos_text.bbcode_text = "[center][wave amp=35 freq=8]" + text + "[/wave][/center]"
	$word_pos_collision.disabled = false
	
func clear_text():
	text = ""
	$word_pos_text.bbcode_text = ""
