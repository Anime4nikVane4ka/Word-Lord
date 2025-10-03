extends KinematicBody2D
onready var sprite1 = $Sprite1_bronze
onready var sprite2 = $Sprite2_iron
onready var sprite3 = $Sprite3_gold
export var texture = 1

func _ready():
	match texture:
		1: 
			sprite2.visible = false
			sprite3.visible = false
		2:
			sprite1.visible = false
			sprite3.visible = false
		3:
			sprite1.visible = false
			sprite2.visible = false
	get_node("AnimationPlayer").play("move")
