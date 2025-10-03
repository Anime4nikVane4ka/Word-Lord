extends melee_enemy

const STUNNED_TIME = 5.0

var stunned_time: float

func _physics_process(delta):
	if stunned:
		if stunned_time > 0:
			animation.play("stunned")
			stunned_time -= delta
			return
		else:
			stunned = false
			animation.play("idle")

func get_hit():
	stunned_time = STUNNED_TIME
	stunned = true
	death_sound.play()
