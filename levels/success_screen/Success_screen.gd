extends CanvasLayer
var sentence_text: String
func _ready():
	$AudioStreamPlayer.play()
	$Sentence.set_bbcode("[center]" + sentence_text + "[/center]")

