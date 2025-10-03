extends level

var facts = {"rise": {"base": "rise", "third":"rises", "ing":"rising", "participle":"risen", "special_object":["sun"], "time_limit":[4, 8]}, 
			 "leave": {"base": "leave", "third":"leaves", "ing":"leaving", "participle":"left", "special_object":["train", "bus", "plane", "ship"], "time_limit":[0, 23]},
			 "start": {"base": "start", "third":"starts", "ing":"starting", "participle":"started", "special_object":["meeting", "conference", "lesson", "excursion", "summit", "seminar"], "time_limit":[8, 17]},
			 "open": {"base": "open", "third":"opens", "ing":"opening", "participle":"opened", "special_object":["shop", "store", "library", "cafe", "gym"], "time_limit":[6, 12]},
}
func generate_question():
	tense = pick_random(["Future Simple", "Future Continuous", "Future Perfect", "Future Perfect Continuous", "Reported Speech"])
	sentence_type = pick_random(["positive", "question", "negative"])
	tense = "Reported Speech"
	sentence_type = ["positive", "question", "negative"][2]
	var subj = pick_random(subjects)
	var verb_key = pick_random(verbs.keys())
	var v = verbs[verb_key]
	var obj = pick_random(v["object"])
	var special_case = false
	if randf() <= 0.3:
		special_case = true

	match tense:
		"Future Simple": 
			if special_case:
				build_future_simple(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Future Continuous": 
			if special_case:
				build_future_continuous(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Future Perfect":
			if special_case:
				build_future_perfect(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Future Perfect Continuous": 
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
			"Future Simple":
				correct_word  = form_question_future_simple(subj, v)
				options = [correct_word, form_fake_question_future_simple(subj, v), form_question_future_perfect(subj, v), "Will ____ " + v["participle"]]
			"Future Continuous":
				correct_word  = form_question_future_continuous(subj, v)
				options = [correct_word, form_fake_question_future_continuous(subj, v), form_question_future_perfect_continuous(subj, v), form_question_future_simple(subj, v)]
			"Future Perfect":
				correct_word  = form_question_future_perfect(subj, v)
				options = [correct_word, form_fake_question_future_perfect(subj, v), form_question_future_simple(subj, v), form_question_future_perfect_continuous(subj, v)]
			"Future Perfect Continuous":
				correct_word  = form_question_future_perfect_continuous(subj, v)
				options = [correct_word, form_fake_question_future_perfect_continuous(subj, v), form_question_future_perfect(subj, v), form_question_future_continuous(subj, v)]
		if not special_question:
			question_text = "____ %s ____ %s %s?" % [subj, obj, time_mark]
		else:
			make_special_question(v, subj, time_mark)
	elif s_type == "negative":
		match tense:
			"Future Simple":
				correct_word  = form_negative_future_simple(subj, v)
				options = [correct_word, form_fake_negative_future_simple(subj, v), form_negative_future_perfect(subj, v), form_negative_future_continuous(subj, v)]
			"Future Continuous":
				correct_word  = form_negative_future_continuous(subj, v)
				options = [correct_word, form_fake_negative_future_continuous(subj, v), form_negative_future_perfect_continuous(subj, v), form_negative_future_simple(subj, v)]
			"Future Perfect":
				correct_word  = form_negative_future_perfect(subj, v)
				options = [correct_word, form_fake_negative_future_perfect(subj, v), form_negative_future_simple(subj, v), form_negative_future_perfect_continuous(subj, v)]
			"Future Perfect Continuous":
				correct_word  = form_negative_future_perfect_continuous(subj, v)
				options = [correct_word, form_fake_negative_future_perfect_continuous(subj, v), form_negative_future_perfect(subj, v), form_negative_future_continuous(subj, v)]
		question_text = "%s ____ %s %s." % [subj.capitalize(), obj, time_mark]
	else:
		match tense:
			"Future Simple":
				correct_word  = conjugate_future_simple(v)
				options = [correct_word, conjugate_fake_future_simple(v), conjugate_future_perfect(v), v["base"]]
			"Future Continuous":
				correct_word  = conjugate_future_continuous(v)
				options = [correct_word, conjugate_fake_future_continuous(v), conjugate_future_perfect_continuous(v), v["ing"]]
			"Future Perfect":
				correct_word  = conjugate_future_perfect(v)
				options = [correct_word, conjugate_fake_future_perfect(v), conjugate_future_continuous(v), v["participle"]]
			"Future Perfect Continuous":
				correct_word  = conjugate_future_perfect_continuous(v)
				options = [correct_word, conjugate_fake_future_perfect_continuous(v), conjugate_future_perfect(v), conjugate_future_continuous(v)]
		question_text = "%s ____ %s %s." % [subj.capitalize(), obj, time_mark]
# -------------------------------------------------------------
func build_future_simple(subj:String, v:Dictionary, obj:String, s_type:String) -> void:
	v = facts[pick_random(facts.keys())]
	var hour = RandomNumberGenerator.new().randi_range(v["time_limit"][0], v["time_limit"][1])
	print(hour)
	var time = str(hour) + ":" + str(randi() % 6) + str(randi() % 10)
	question_text = "The %s ____ at %s." % [pick_random(v["special_object"]), time]
	correct_word  = conjugate_future_simple(v)
	options = [correct_word, conjugate_future_continuous(v), conjugate_future_perfect(v), conjugate_fake_future_simple(v)]
#--------------------------------------------------------------------
func build_future_continuous(subj:String, v:Dictionary, obj:String, s_type:String) -> void:
	var second_subj_array = subjects
	second_subj_array.erase(subj)
	var second_subj = pick_random(second_subj_array)
	var second_verb = verbs[pick_random(verbs.keys())]
	var second_obj = pick_random(second_verb["object"])
	if s_type == "question":
		correct_word  = form_question_future_continuous(subj, v)# Was/Were
		options = [correct_word, form_fake_question_future_continuous(subj, v), form_question_future_simple(subj, v), form_question_future_perfect_continuous(subj, v)]
		question_text = "____ %s ____ %s %s %s %s %s?" % [subj, obj, pick_random(["while", "at the same time as"]), second_subj, conjugate_future_continuous(second_verb), second_obj]
	elif s_type == "negative":
		question_text = "%s ____ %s %s %s %s %s." % [subj.capitalize(), obj, pick_random(["while", "at the same time as"]), second_subj, conjugate_future_continuous(second_verb), second_obj]
		correct_word  = form_negative_future_continuous(subj, v)
		options = [correct_word, form_fake_negative_future_continuous(subj, v), form_negative_future_simple(subj, v), form_negative_future_perfect_continuous(subj, v)]
	else:
		question_text = "%s ____ %s %s %s %s %s." % [subj.capitalize(), obj, pick_random(["while", "and", "at the same time as"]), second_subj, conjugate_future_continuous(second_verb), second_obj]
		correct_word  = conjugate_future_continuous(v)
		options = [correct_word, conjugate_fake_future_continuous(v), conjugate_future_perfect_continuous(v), v["ing"]]
#--------------------------------------------------------------------
func build_future_perfect(subj:String, v:Dictionary, obj:String, s_type:String) -> void:
	v = verbs[pick_random(["play", "eat", "go", "read", "write"])]
	obj = pick_random(v["object"])
	var second_subj_array = subjects
	second_subj_array.erase(subj)
	var second_subj = pick_random(second_subj_array)
	var second_verb = pick_random(["arrive", "come", "leave", "finish homework", "go for a walk", "call", "return", "get home"])
	if second_subj in ["he", "she"]:
		second_verb = pick_random(["arris", "comes", "leaves", "finishes homework", "goes for a walk", "calls", "returns", "gets home"])
	if s_type == "question":
		correct_word  = form_question_future_perfect(subj, v)
		options       = [correct_word, form_fake_question_future_perfect(subj, v), form_question_future_perfect_continuous(subj, v), "Will has____ " + v["third"]]
		question_text = "____ %s ____ %s %s %s %s?" % [subj, obj, pick_random(["before", "by the time", "when"]), second_subj, second_verb]
	elif s_type == "negative":
		question_text = "%s ____ %s %s %s %s." % [subj.capitalize(), obj, pick_random(["before", "by the time", "when"]), second_subj, second_verb]
		correct_word  = form_negative_future_perfect(subj, v)
		options = [correct_word, form_fake_negative_future_perfect(subj, v), form_negative_future_perfect_continuous(subj, v), "Will has not ____ " + v["third"]]
	else:
		question_text = "%s ____ %s %s %s %s." % [subj.capitalize(), obj, pick_random(["before", "by the time", "when"]), second_subj, second_verb]
		correct_word  = conjugate_future_perfect(v)
		options = [correct_word, conjugate_fake_future_perfect(v), conjugate_future_continuous(v), v["participle"]]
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
	var direct = pick_random(["Future Simple", "Future Continuous", "Future Perfect", "Future Perfect Continuous"])
	var time_mark = pick_random(time_mark_dict[direct])
	question_text = "%s %s that %s ____ %s %s." % [reporter.capitalize(), repverb, reporter, obj, time_mark]
	# правильный ответ — согласованная форма
	if time == "Past":
		match direct:
			"Future Simple":             correct_word = conjugate_future_in_the_past_simple(v)
			"Future Continuous":         correct_word = conjugate_future_in_the_past_continuous(v)
			"Future Perfect":            correct_word = conjugate_future_in_the_past_perfect(v)
			"Future Perfect Continuous": correct_word = conjugate_future_in_the_past_perfect_continuous(v)
		options = [
			conjugate_future_in_the_past_simple(v),
			conjugate_future_in_the_past_continuous(v),
			conjugate_future_in_the_past_perfect(v),
			conjugate_future_in_the_past_perfect_continuous(v)]
	else:
		match direct:
			"Future Simple":             correct_word = conjugate_future_simple(v)
			"Future Continuous":         correct_word = conjugate_future_continuous(v)
			"Future Perfect":            correct_word = conjugate_future_perfect(v)
			"Future Perfect Continuous": correct_word = conjugate_future_perfect_continuous(v)
		options = [
			conjugate_future_simple(v),
			conjugate_future_continuous(v),
			conjugate_future_perfect(v),
			conjugate_future_perfect_continuous(v)]
	# убираем дубли
	options.erase(correct_word)
	options.push_front(correct_word)
#--------------------------------------------------------------------
func form_question_future_simple(subj:String, v:Dictionary):
	return "Will ____ " + v["base"]		
func form_fake_question_future_simple(subj:String, v:Dictionary):
	return "Will ____ " + v["third"]
func form_negative_future_simple(subj:String, v:Dictionary):
	return "will not " + v["base"]		
func form_fake_negative_future_simple(subj:String, v:Dictionary):
	return "will not " + v["third"]
# -------------------------------------------------------------
func form_question_future_continuous(subj:String, v:Dictionary):
	return "Will ____ be " + v["ing"]		
func form_fake_question_future_continuous(subj:String, v:Dictionary):
	return "Will ____ " + v["ing"]
func form_negative_future_continuous(subj:String, v:Dictionary):
	return "will not be " + v["ing"]		
func form_fake_negative_future_continuous(subj:String, v:Dictionary):
	return "will not " + v["ing"]
# -------------------------------------------------------------
func form_question_future_perfect(subj:String, v:Dictionary):
	return "Will ____ have " + v["participle"]		
func form_fake_question_future_perfect(subj:String, v:Dictionary):
	return "Will ____ has " + v["participle"]
func form_negative_future_perfect(subj:String, v:Dictionary):
	return "will not have " + v["participle"]		
func form_fake_negative_future_perfect(subj:String, v:Dictionary):
	return "will not has " + v["participle"]
# -------------------------------------------------------------
func form_question_future_perfect_continuous(subj:String, v:Dictionary):
	return "Will ____ have been " + v["ing"]	
func form_fake_question_future_perfect_continuous(subj:String, v:Dictionary):
	return "Will ____ has been " + v["ing"]
func form_negative_future_perfect_continuous(subj:String, v:Dictionary):
	return "will not have been " + v["ing"]	
func form_fake_negative_future_perfect_continuous(subj:String, v:Dictionary):
	return "will not has been " + v["ing"]
# -------------------------------------------------------------
func set_camera_limits(level_number):
	camera_limits = {"left":[-4064, -210, 1568, 3290, 4750], "top":[-768, -940, 0, -568, -226], "right":[-480, 1256, 3008, 4564, 5532], "bottom":[1056, 886, 1088, 840, 724]}
	.set_camera_limits(level_number)
