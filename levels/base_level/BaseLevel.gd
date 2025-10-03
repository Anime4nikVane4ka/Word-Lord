extends level

var special_verbs = {"visit": {"base": "visit", "third":"visits", "ing":"visiting", "participle":"visited", "special_object":["Paris", "London", "Moscow", "Rome"]},
					 "start": {"base": "start","third":"starts", "ing":"starting", "participle":"started", "special_object":["a band", "a new course", "working out", "a new job"]},
					 "buy": {"base": "buy", "third":"buys", "ing":"buying", "participle":"bought", "special_object":["a car", "a house", "a video game", "a cool jacket"]}
}
# --- Главная функция генератора ---
func generate_question():
	tense = pick_random(["Present Simple", "Present Continuous", "Present Perfect", "Present Perfect Continuous", "Reported Speech" ])
	sentence_type = pick_random(["positive", "question", "negative"])  # Положительное, вопросительное или отрицательное
	var subj = pick_random(subjects)
	var verb_key = pick_random(verbs.keys())
	var v = verbs[verb_key]
	var obj = pick_random(v["object"]) 
	var special_case = false
	if randf() <= 0.3:
		special_case = true
	match tense:
		"Present Simple": 
			if special_case:
				build_present_simple(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Present Continuous": 
			if special_case:
				build_present_continuous(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Present Perfect":
			if special_case:
				build_present_perfect(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Present Perfect Continuous": 
			create_default_sentence(sentence_type, subj, v, obj)
		"Reported Speech" :
			var reporter = pick_random(["he","she","they", "I"])
			build_reported(reporter, v, obj)

func create_default_sentence(s_type: String, subj: String, v: Dictionary, obj: String):
	var time_mark = pick_random(time_mark_dict[tense])
	if s_type == "question":
		special_question = false
		if randf() <= 0.3:
			special_question = true
		match tense:
			"Present Simple":
				correct_word  = form_question_present_simple(subj, v)
				options = [correct_word, form_fake_question_present_simple(subj, v), form_question_present_perfect(subj, v), form_question_present_continuous(subj, v)]
			"Present Continuous":
				correct_word  = form_question_present_continuous(subj, v)
				options = [correct_word, form_fake_question_present_continuous(subj, v), form_question_present_simple(subj, v), form_question_present_perfect_continuous(subj, v)]
			"Present Perfect":
				correct_word  = form_question_present_perfect(subj, v)
				options = [correct_word, form_fake_question_present_perfect(subj, v), form_question_present_perfect_continuous(subj, v), form_question_present_continuous(subj, v)]
			"Present Perfect Continuous":
				correct_word  = form_question_present_perfect_continuous(subj, v)
				options = [correct_word, form_fake_question_present_perfect_continuous(subj, v), form_question_present_perfect(subj, v), form_question_present_continuous(subj, v)]
		if not special_question:
			question_text = "____ %s ____ %s %s?" % [subj, obj, time_mark]
		else:
			make_special_question(v, subj, time_mark)		
	elif s_type == "negative":
		match tense:
			"Present Simple":
				correct_word  = form_negative_present_simple(subj, v)
				options = [correct_word, form_fake_negative_present_simple(subj, v), form_negative_present_continuous(subj, v), form_negative_present_perfect(subj, v)]
			"Present Continuous":
				correct_word  = form_negative_present_continuous(subj, v)
				options = [correct_word, form_fake_negative_present_continuous(subj, v), form_negative_present_simple(subj, v), form_negative_present_perfect_continuous(subj, v)]
			"Present Perfect":
				correct_word  = form_negative_present_perfect(subj, v)
				options = [correct_word, form_fake_negative_present_perfect(subj, v), form_negative_present_perfect_continuous(subj, v), form_negative_present_continuous(subj, v)]
			"Present Perfect Continuous":
				correct_word  = form_negative_present_perfect_continuous(subj, v)
				options = [correct_word, form_fake_negative_present_perfect_continuous(subj, v), form_negative_present_perfect(subj, v), form_negative_present_continuous(subj, v)]
		question_text = "%s ____ %s %s." % [subj.capitalize(), obj, time_mark]
	else:
		match tense:
			"Present Simple":
				correct_word  = conjugate_present_simple(subj, v)
				options = [correct_word, conjugate_fake_present_simple(subj, v), conjugate_present_perfect(subj, v), v["participle"]]
			"Present Continuous":
				correct_word  = conjugate_present_continuous(subj, v)
				options = [correct_word, conjugate_fake_present_continuous(subj, v), conjugate_present_perfect_continuous(subj, v), v["ing"]]
			"Present Perfect":
				correct_word  = conjugate_present_perfect(subj, v)
				options = [correct_word, conjugate_fake_present_perfect(subj, v), conjugate_present_continuous(subj, v), v["participle"]]
			"Present Perfect Continuous":
				correct_word  = conjugate_present_perfect_continuous(subj, v)
				options = [correct_word, conjugate_fake_present_perfect_continuous(subj, v), conjugate_present_perfect(subj, v), conjugate_present_continuous(subj, v)]
		question_text = "%s ____ %s %s." % [subj.capitalize(), obj, time_mark]
#--------------------------------------------------------------------
func build_present_simple(subj:String, v:Dictionary, obj:String, s_type:String):
	var special_time_mark = pick_random(["usually", "always", "often",])
	if s_type == "question":
		correct_word  = form_question_present_simple(subj, v)
		options = [correct_word, form_fake_question_present_simple(subj, v), form_question_present_perfect(subj, v), form_question_present_continuous(subj, v)]
		question_text = "____ %s %s ____ %s?" % [subj, special_time_mark, obj,]#
	else:
		question_text = "%s %s ____  %s." % [subj.capitalize(), special_time_mark, obj]
		correct_word  = conjugate_present_simple(subj, v)
		options = [correct_word, conjugate_present_continuous(subj, v), conjugate_present_perfect(subj, v), v["participle"]]
#--------------------------------------------------------------------
func build_present_continuous(subj:String, v:Dictionary, obj:String, s_type:String):
	var special_verb = special_verbs[pick_random(special_verbs.keys())]
	v = verbs["go"]
	if s_type == "question":
		correct_word  = form_question_present_continuous(subj, v)
		options = [correct_word, form_fake_question_present_continuous(subj, v), form_question_present_simple(subj, v), form_question_present_perfect(subj, v)]
		question_text = "____ %s ____ to %s %s?" % [subj, special_verb["base"], pick_random(special_verb["special_object"])]
	elif s_type == "negative":
		question_text = "%s ____ to %s %s." % [subj.capitalize(), special_verb["base"], pick_random(special_verb["special_object"])]
		correct_word  = form_negative_present_continuous(subj, v)
		options = [correct_word, form_fake_negative_present_continuous(subj, v), form_negative_present_simple(subj, v), form_negative_present_perfect(subj, v)]#
	else:
		question_text = "%s ____ to %s %s." % [subj.capitalize(), special_verb["base"], pick_random(special_verb["special_object"])]
		correct_word  = conjugate_present_continuous(subj, v)
		options = [correct_word, conjugate_fake_present_continuous(subj, v), conjugate_present_perfect_continuous(subj, v), v["ing"]]
#--------------------------------------------------------------------
func build_present_perfect(subj:String, v:Dictionary, obj:String, s_type:String):
	v = special_verbs[pick_random(special_verbs.keys())]
	obj = pick_random(v["special_object"])	
	if s_type == "question":
		correct_word  = form_question_present_perfect(subj, v)
		options = [correct_word, form_fake_question_present_perfect(subj, v), form_question_present_simple(subj, v), form_question_present_continuous(subj, v)]
		question_text = "____ %s ____ %s?" % [subj, obj]#
	elif s_type == "negative":
		question_text = "%s ____ %s." % [subj.capitalize(), obj]
		correct_word  = form_negative_present_perfect(subj, v)
		options = [correct_word, form_fake_negative_present_perfect(subj, v), form_negative_present_simple(subj, v), form_negative_present_continuous(subj, v)]#
	else:
		question_text = "%s ____ %s." % [subj.capitalize(), obj]
		correct_word  = conjugate_present_perfect(subj, v)
		options = [correct_word, conjugate_fake_present_perfect(subj, v), conjugate_present_simple(subj, v), v["participle"]]
#--------------------------------------------------------------------
func build_reported(reporter:String, v:Dictionary, obj:String):
	var time = pick_random(["Present", "Past"])
	var repverb
	if time == "Present":
		repverb = pick_random(["say", "think"])
		if reporter in ["he", "she"]:
			repverb += "s"
	else:
		repverb = pick_random(["said", "thought"])
	# случайно выбираем, какое present время мы переводим
	var direct = pick_random(["Present Simple", "Present Continuous", "Present Perfect", "Present Perfect Continuous"])
	var time_mark = pick_random(time_mark_dict[direct])
	question_text = "%s %s that %s ____ %s %s." % [reporter.capitalize(), repverb, reporter, obj, time_mark]
	# правильный ответ — согласованная форма
	if time == "Past":
		match direct:
			"Present Simple":             correct_word = conjugate_past_simple(v)
			"Present Continuous":         correct_word = conjugate_past_continuous(reporter, v)
			"Present Perfect":            correct_word = conjugate_past_perfect(v)
			"Present Perfect Continuous": correct_word = conjugate_past_perfect_continuous(v)
		options = [
			conjugate_past_simple(v),
			conjugate_past_continuous(reporter, v),
			conjugate_past_perfect(v),
			conjugate_past_perfect_continuous(v)]
	else:
		match direct:
			"Present Simple":             correct_word = conjugate_present_simple(reporter, v)
			"Present Continuous":         correct_word = conjugate_present_continuous(reporter, v)
			"Present Perfect":            correct_word = conjugate_present_perfect(reporter, v)
			"Present Perfect Continuous": correct_word = conjugate_present_perfect_continuous(reporter, v)
		options = [
			conjugate_present_simple(reporter, v),
			conjugate_present_continuous(reporter, v),
			conjugate_present_perfect(reporter, v),
			conjugate_present_perfect_continuous(reporter, v),]
	# убираем дубли
	options.erase(correct_word)
	options.push_front(correct_word)
# -------------------------------------------------------------
# Формирование вопросов и отрицаний
# -------------------------------------------------------------
func form_question_present_simple(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "Does ____ " + v["base"]
	else:
		return "Do ____ " + v["base"]		
func form_fake_question_present_simple(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return pick_random(["Do ____ " + v["base"], "Does ____ " + v["third"]])
	else:
		return pick_random(["Does ____ " + v["base"], "Do ____ " + v["third"]])
func form_negative_present_simple(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "does not " + v["base"]
	else:
		return "do not " + v["base"]		
func form_fake_negative_present_simple(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return pick_random(["do not " + v["base"], "does not " + v["third"]])
	else:
		return pick_random(["does not " + v["base"], "do not " + v["third"]])
# -------------------------------------------------------------
func form_question_present_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "Is ____ " + v["ing"]
	elif subj in ["you", "we", "they"]:
		return "Are ____ " + v["ing"]
	else:
		return "Am ____ " + v["ing"]		
func form_fake_question_present_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "Are ____ " + v["ing"]
	elif subj in ["you", "we", "they"]:
		return "Is ____ " + v["ing"]
	else:
		return "Do ____ " + v["ing"]
func form_negative_present_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "is not " + v["ing"]
	elif subj in ["you", "we", "they"]:
		return "are not " + v["ing"]
	else:
		return "am not " + v["ing"]		
func form_fake_negative_present_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "are not " + v["ing"]
	elif subj in ["you", "we", "they"]:
		return "is not " + v["ing"]
	else:
		return "do not " + v["ing"]
# -------------------------------------------------------------
func form_question_present_perfect(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "Has ____ " + v["participle"]
	else:
		return "Have ____ " + v["participle"]		
func form_fake_question_present_perfect(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "Have ____ " + v["participle"]
	else:
		return "Has ____ " + v["participle"]
func form_negative_present_perfect(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "has not " + v["participle"]
	else:
		return "have not " + v["participle"]		
func form_fake_negative_present_perfect(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "have not " + v["participle"]
	else:
		return "has not " + v["participle"]
# -------------------------------------------------------------
func form_question_present_perfect_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "Has ____ been " + v["ing"]
	else:
		return "Have ____ been " + v["ing"]		
func form_fake_question_present_perfect_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "Have ____ been " + v["ing"]
	else:
		return "Has ____ been " + v["ing"]		
func form_negative_present_perfect_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "has not been " + v["ing"]
	else:
		return "have not been " + v["ing"]		
func form_fake_negative_present_perfect_continuous(subj:String, v:Dictionary):
	if subj in ["he", "she", "it"]:
		return "have not been " + v["ing"]
	else:
		return "has not been " + v["ing"]
# -------------------------------------------------------------
func set_camera_limits(level_number):
	camera_limits = {"left":[-2300, 96, 2496, 4580, 5846], "top":[0, -672, 0, -126, -536], "right":[-480, 1920, 4032, 5632, 6998], "bottom":[960, 1120, 480, 1256, 1102]}
	.set_camera_limits(level_number)
