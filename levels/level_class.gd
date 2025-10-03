extends Node2D

class_name level

signal respawn()
signal new_lvl(lvl, question_text)
signal correct_answer_for_player()
const SUCCESS_SCREEN_TIME = 3.0
const BOSS_DAMAGE_TIME = 2.0
const subjects = ["I", "you", "he", "she", "we", "they"]
const verbs = {
	"work":  {"base":"work",  "third":"works",  "ing":"working", "past":"worked", "participle":"worked", 
				"object": ["at the company", "at the university", "in a team", "on this project"], "special":["Where", "Why"]},
	"play":  {"base":"play",  "third":"plays",  "ing":"playing", "past":"played", "participle":"played", 
				"object": ["football", "basketball", "piano", "guitar", "video games"], "special":["What sports game", "What video game", "What type of game"]},
	"study": {"base":"study", "third":"studies", "ing":"studying", "past":"studied", "participle":"studied", 
				"object": ["English", "Spanish", "math", "computer science", "history"], "special":["What language", "What subject", "What discipline"]},
	"eat":   {"base":"eat",   "third":"eats",   "ing":"eating", "past":"ate", "participle":"eaten", 
				"object": ["lunch", "breakfast", "dinner", "snacks", "fruits", "sweets"], "special":["What food", "Where", "In what restaurant"]},
	"go":    {"base":"go",    "third":"goes",   "ing":"going", "past":"went", "participle":"gone", 
				"object": ["to school", "to the cinema", "to work", "shopping"], "special":["At what place"]},
	"read":  {"base":"read",  "third":"reads",  "ing":"reading", "past":"read", "participle":"read", 
				"object": ["a book", "magazine", "a newspaper", "manga"], "special":["What book", "What poem", "What story"]},
	"write": {"base":"write", "third":"writes", "ing":"writing", "past":"wrote", "participle":"written", 
				"object": ["a letter", "a poem", "an email", "a story", "some notes"], "special":["What aticle", "What book"]},
	"run":   {"base":"run",   "third":"runs",   "ing":"running", "past":"ran", "participle":"run", 
				"object": ["in the park", "at the stadium", "in the marathon"], "special":["Where", "How fast"]},
	"tell":   {"base":"tell",   "third":"tells",   "ing":"telling", "past":"told", "participle":"told", 
				"object": ["the truth", "a story", "lies", "jokes"], "special":["What story", "What secret"]},
	"take":   {"base":"take",   "third":"takes",   "ing":"taking", "past":"took", "participle":"taken", 
				"object": ["a shower", "a nap", "a break", "notes"], "special":["What"]},
	"help":   {"base":"help",   "third":"helps",   "ing":"helping", "past":"helped", "participle":"helped", 
				"object": ["parents", "everyone", "our friends", "with a project"], "special":["Why", "For what"]},
	"watch":   {"base":"watch",   "third":"watches",   "ing":"watching", "past":"watched", "participle":"watched", 
				"object": ["a movie", "anime", "a game", "TV"], "special":["What movie", "What show"]}
}
const time_mark_dict = {"Present Simple":["every day", "every week", "every now and then", "every Monday", "sometimes"], 
					  "Present Continuous":["now", "right now", "at the moment", "at this moment", "currently"], 
					  "Present Perfect": ["yet", "already", "lately", "so far", "recently"], 
					  "Present Perfect Continuous":["for an hour", "for three hours", "the whole day", "all morning", "all night", "all evening"],
					  "Past Simple":["yesterday", "last week", "last month", "in 2020", "the day before yesterday", "the other day", "sometimes"], 
					  "Past Continuous":["yesterday at 5 p.m", "at that moment", "all last night", "all last week", "the whole day last Monday", "the whole morning last Saturday", "all day yesterday"], 
					  "Past Perfect": ["by 2010", "already", "by that day", "by that time", "by yesterday evening", "by morning", "yesterday by 5 p.m"], 
					  "Past Perfect Continuous":["for two hours before", "for an hour before", "since morning", "since yesterday"],
					  "Future Simple":["tomorrow","the day after tomorrow", "next week", "in 2026", "next mounth", "soon"], 
					  "Future Continuous":["tomorrow at 5 p.m", "the day after tomorrow at 10 a.m", "the whole day tomorrow", "for several hours", "this time next week", "during the day"], 
					  "Future Perfect": ["by tomorrow", "by next week", "already by that moment", "by evening", "until Friday", "till next mounth"], 
					  "Future Perfect Continuous":["for two hours by then", "for an hour by then", "for five years by that time", "the whole day by then", "for two hours by that time already"]}

var selected_positions_indexes: Array
var words_placement_node_name: String
var tense: String
var sentence_type: String
var options: Array
var question_text: String
var correct_word: String
var player_death_flag = false
var showing_game_over_screen = false
var player_death_time: float = 2.0
var success_screen_time = SUCCESS_SCREEN_TIME
var showing_success_screen = false
var showing_boss_start_screen = false
var special_question = false
var lvl: int = 0
var boss_stage = false
var boss_is_taking_damage = false
var boss_damage_time = BOSS_DAMAGE_TIME
var camera_limits = {}

var game_over_screen_path = preload("res://levels/game_over_screen/game_over_screen.tscn")
var death_screen: CanvasLayer
var success_screen_path = preload("res://levels/success_screen/Success_screen.tscn")
var success_screen: CanvasLayer
var boss_screen_path = preload("res://boss/boss_screen/boss_screen.tscn")
var boss_screen = CanvasLayer
var victory_screen_path = preload("res://boss/victory_screen/victory_screen.tscn")
var victory_screen = CanvasLayer

onready var player = $Player
onready var player_camera = $Player/Camera2D
onready var boss = $Boss

# --- Главная функция генератора ---
func generate_question():
	pass

func _ready() -> void:
	self.connect("correct_answer_for_player", player, "correct_answer")
	self.connect("new_lvl", $HUD, "update_lvl")
	randomize()
	for enemy in $enemies.get_children():
		self.connect("respawn", enemy, "respawn") # присоединяем сигнал respawn ко всем врагам
	for position_set in $All_words_placements.get_children():
		var positions = position_set.get_children()
		for i in range(positions.size() - 1):
			positions[i].button = $HUD/Control/pick/pick # присваиваем всем позициям на уровне ссылку на кнопку подбора
	for i in range($boss_words_placement.get_child_count()-1):
		var boss_position = $boss_words_placement.get_child(i)
		boss_position.button = $HUD/Control/pick/pick
#	boss_battle_begins()
#	return
	new_cycle()
	
func new_cycle():
	var words_placement_number = randi() % $All_words_placements.get_child_count() # случайно выбираем набор позиций
	words_placement_number = 0
	set_camera_limits(words_placement_number)
	words_placement_node_name = "All_words_placements/words_placement" + str(words_placement_number) # привязываем имя узла к выбранному набору позиций
	var spawn_point = get_node(words_placement_node_name + "/spawn_point")
	player.positions_coordinates.clear()
	for i in range(get_node(words_placement_node_name).get_child_count()-1):
		player.positions_coordinates.append(get_node(words_placement_node_name + "/word_pos" + str(i)).global_position)
	player.global_position = spawn_point.global_position
	generate_question()
	emit_signal("new_lvl", lvl, question_text)
	print(question_text)
	get_words(options.size())
	print(correct_word)
	emit_signal("respawn")

func get_words(positions_quantity):	
	var counter = 0
	var current_position: Area2D
	var child_count = get_node(words_placement_node_name).get_child_count() - 1
	while selected_positions_indexes.size() < positions_quantity: # случайно выбираем позиции
		var n = randi() % child_count
		if not n in selected_positions_indexes:
			selected_positions_indexes.append(n)
			current_position = get_node(words_placement_node_name + "/word_pos" + str(n))
			current_position.set_text(options[counter], n, correct_word)
			current_position.connect("correct", self, "correct_answer")
			current_position.connect("wrong", player, "wrong_answer")
			counter += 1
	print(options, selected_positions_indexes)
	
func _process(delta):
	if player_death_flag:
		if player_death_time > 0:
			player_death_time -= delta
		elif not showing_game_over_screen:
			showing_game_over_screen = true
			show_game_over_screen()
		return
		
	if showing_success_screen:
		if success_screen_time > 0:
			success_screen_time -= delta
		else:
			stop_showing_success_screen()
			
	if showing_boss_start_screen:
		if success_screen_time > 0:
			success_screen_time -= delta
		else:
			stop_showing_boss_start_screen()
			
	if boss_is_taking_damage:
		if boss_damage_time > 0:
			boss_damage_time -= delta
		else:
			boss.take_damage()
			new_boss_cycle()
			boss_is_taking_damage = false
			boss_damage_time = BOSS_DAMAGE_TIME
			
	if Input.is_action_just_pressed("restart_level"):
		get_tree().reload_current_scene()

func correct_answer():
	clear_all(selected_positions_indexes)
	if not boss_stage:
		show_success_screen()
		emit_signal("correct_answer_for_player")
	else:
		boss_is_taking_damage = true	
	
func clear_all(indexes: Array):
	var current_position:Area2D
	for i in indexes:
		current_position = get_node(words_placement_node_name + "/word_pos" + str(i))
		current_position.clear_text()
		current_position.disconnect("correct", self, "correct_answer")
		current_position.disconnect("wrong", player, "wrong_answer")
	selected_positions_indexes.clear()
	
func player_is_dead():
	player_death_flag = true
	
func show_game_over_screen():
	$Background_music.stop()
	death_screen = game_over_screen_path.instance()
	add_child(death_screen)
	
func show_victory_screen():
	$Background_music.stop()
	victory_screen = victory_screen_path.instance()
	add_child(victory_screen)
	
func show_success_screen():
	success_screen = success_screen_path.instance()
	var final_sentence: String
	if sentence_type in ["positive", "negative"] or tense == "Reported Speech":
		final_sentence = question_text.replace("____", correct_word)
	else:
		final_sentence = make_full_sentence(correct_word, question_text)
	print(final_sentence)
	success_screen.sentence_text = final_sentence
	player.get_node("CollisionShape2D").disabled = true
	add_child(success_screen)
	showing_success_screen = true
	
func make_full_sentence(correct_word, question_text):
	var split = correct_word.split(" ____ ")
	var split_sentence = question_text.split(" ")
	print(split)
	print(split_sentence)
	var word_counter = 0
	for i in range(split_sentence.size()):
		if split_sentence[i] == "____":
			split_sentence[i] = split[word_counter]
			word_counter += 1
	return " ".join(split_sentence)
	
func stop_showing_success_screen():	
	success_screen.queue_free()
	success_screen_time = SUCCESS_SCREEN_TIME
	showing_success_screen = false
	lvl += 1
	if lvl == 5:
		show_boss_start_screen()
	else:
		player.get_node("CollisionShape2D").disabled = false
		new_cycle()
	
func show_boss_start_screen():
	print("hey")
	$Background_music.stop()
	boss_screen = boss_screen_path.instance()
	add_child(boss_screen)
	showing_boss_start_screen = true
	success_screen_time = SUCCESS_SCREEN_TIME
	
func stop_showing_boss_start_screen():
	boss_screen.queue_free()
	showing_boss_start_screen = false
	player.get_node("CollisionShape2D").disabled = false
	boss_battle_begins()
	
func boss_battle_begins():
	$Boss_theme.play()
	boss.activate()
	boss_stage = true
	player.double_jump_available = true
	player.hide_arrows([0, 1, 2, 3])
	set_camera_limits($All_words_placements.get_child_count())
	words_placement_node_name = "boss_words_placement"
	var spawn_point = get_node(words_placement_node_name + "/spawn_point")
	player.global_position = spawn_point.global_position
	new_boss_cycle()

func new_boss_cycle():
	generate_question()
	emit_signal("new_lvl", "", question_text)
	get_words(options.size())
	
func make_special_question(v, subj, time_mark):
	question_text = "%s ____ %s ____ %s?" % [pick_random(v["special"]), subj, time_mark]
	correct_word = correct_word.to_lower()
	for i in options.size():
		options[i] = options[i].to_lower()
	
# Возвращает случайное значение из массива
func pick_random(array): 
	return array[randi() % array.size()]

func set_camera_limits(level_number):
	player_camera.limit_left = camera_limits["left"][level_number]
	player_camera.limit_top = camera_limits["top"][level_number]
	player_camera.limit_right = camera_limits["right"][level_number]
	player_camera.limit_bottom = camera_limits["bottom"][level_number]
	
#  НАСТОЯЩИЕ ВРЕМЕНА
func conjugate_present_simple(subj:String, v:Dictionary) -> String:
	if subj in ["he", "she", "it"]:
		return v["third"]
	else:
		return v["base"]
		
func conjugate_fake_present_simple(subj:String, v:Dictionary) -> String:
	if subj in ["he", "she", "it"]:
		return v["base"]
	else:
		return v["third"]

func conjugate_present_continuous(subj:String, v:Dictionary) -> String:
	var be = "am"
	if subj in ["he", "she", "it"]:
		be = "is"
	elif subj in ["you", "we", "they"]:
		be = "are"
	return be + " " + v["ing"]
	
func conjugate_fake_present_continuous(subj:String, v:Dictionary) -> String:
	var be = "is"
	if subj in ["he", "she", "it"]:
		be = "are"
	return be + " " + v["ing"]

func conjugate_present_perfect(subj:String, v:Dictionary) -> String:
	var have = "have"
	if subj in ["he", "she", "it"]:
		have = "has"
	return have + " " + v["participle"]
	
func conjugate_fake_present_perfect(subj:String, v:Dictionary) -> String:
	var have = "has"
	if subj in ["he", "she", "it"]:
		have = "have"
	return have + " " + v["participle"]

func conjugate_present_perfect_continuous(subj:String, v:Dictionary) -> String:
	var have = "have"
	if subj in ["he", "she", "it"]:
		have = "has"
	return have + " been " + v["ing"]
	
func conjugate_fake_present_perfect_continuous(subj:String, v:Dictionary) -> String:
	var have = "has"
	if subj in ["he", "she", "it"]:
		have = "have"
	return have + " been " + v["ing"]
# -------------------------------------------------------------

#  ПРОШЕДШИЕ ВРЕМЕНА
func conjugate_past_simple(v:Dictionary) -> String:
	return v["past"]    
	
func conjugate_past_continuous(subj:String, v:Dictionary) -> String:
	var past_be: String
	if subj in ["I","he","she","it"]:
		past_be = "was"
	else:
		past_be = "were"
	return past_be + " " + v["ing"]
	
func conjugate_fake_past_continuous(subj:String, v:Dictionary) -> String:
	var past_be: String
	if subj in ["I","he","she","it"]:
		past_be = "were"
	else:
		past_be = "was"
	return past_be + " " + v["ing"]

func conjugate_past_perfect(v:Dictionary) -> String:
	return "had " + v["participle"]
	
func conjugate_fake_past_perfect(v:Dictionary) -> String:
	return "has " + v["participle"]

func conjugate_past_perfect_continuous(v:Dictionary) -> String:
	return "had been " + v["ing"]
	
func conjugate_fake_past_perfect_continuous(v:Dictionary) -> String:
	return "has been " + v["ing"]
# -------------------------------------------------------------

#  БУДУЩИЕ ВРЕМЕНА
func conjugate_future_simple(v:Dictionary) -> String:
	return "will " + v["base"]
	
func conjugate_fake_future_simple(v:Dictionary) -> String:
	return "will " + v["third"]

func conjugate_future_continuous(v:Dictionary) -> String:
	return "will be " + v["ing"]
	
func conjugate_fake_future_continuous(v:Dictionary) -> String:
	return "will " + v["ing"]

func conjugate_future_perfect(v:Dictionary) -> String:
	return "will have " + v["participle"]
	
func conjugate_fake_future_perfect(v:Dictionary) -> String:
	return "will had " + v["participle"]

func conjugate_future_perfect_continuous(v:Dictionary) -> String:
	return "will have been " + v["ing"]
	
func conjugate_fake_future_perfect_continuous(v:Dictionary) -> String:
	return "will had been " + v["ing"]	
# -------------------------------------------------------------

#  БУДУЩЕЕ В ПРОШЛОМ
func conjugate_future_in_the_past_simple(v:Dictionary) -> String:
	return "would " + v["base"]

func conjugate_future_in_the_past_continuous(v:Dictionary) -> String:
	return "would be " + v["ing"]

func conjugate_future_in_the_past_perfect(v:Dictionary) -> String:
	return "would have " + v["participle"]

func conjugate_future_in_the_past_perfect_continuous(v:Dictionary) -> String:
	return "would have been " + v["ing"]
