extends level

func generate_question():
	tense = pick_random(["Past Simple", "Past Continuous", "Past Perfect", "Past Perfect Continuous"])
	if randf() <= 0.1:
		tense = "Reported Speech"
	sentence_type = pick_random(["positive", "question", "negative"])
	var subj = pick_random(subjects)
	var verb_key = pick_random(verbs.keys())
	var v = verbs[verb_key]
	var obj = pick_random(v["object"])
	var special_case = false
	if randf() <= 0.3:
		special_case = true
	match tense:
		"Past Simple":
			if special_case:
				build_past_simple(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Past Continuous":
			if special_case:
				build_past_continuous(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Past Perfect":
			if special_case:
				build_past_perfect(subj, v, obj, sentence_type)
			else:
				create_default_sentence(sentence_type, subj, v, obj)
		"Past Perfect Continuous":
			create_default_sentence(sentence_type, subj, v, obj)
		"Reported Speech":
			var reporter = pick_random(["he","she","they", "I"])
			build_reported(reporter, v, obj)
						
func create_default_sentence(s_type: String, subj: String, v: Dictionary, obj: String):
	var time_mark = pick_random(time_mark_dict[tense])
	if s_type == "question":
		special_question = false
		if randf() <= 0.3:
			special_question = true
		match tense:
			"Past Simple":
				correct_word  = form_question_past_simple(subj, v)
				options = [correct_word, form_fake_question_past_simple(subj, v), form_question_past_continuous(subj, v), form_question_past_perfect(subj, v)]
			"Past Continuous":
				correct_word  = form_question_past_continuous(subj, v)# Was/Were
				options = [correct_word, form_fake_question_past_continuous(subj, v), form_question_past_simple(subj, v), form_question_past_perfect_continuous(subj, v)]
			"Past Perfect":
				correct_word  = form_question_past_perfect(subj, v)
				options = [correct_word, form_fake_question_past_perfect(subj, v), form_question_past_perfect_continuous(subj, v), "Had ____ " + v["third"]]
			"Past Perfect Continuous":
				correct_word  = form_question_past_perfect_continuous(subj, v)
				options = [correct_word, form_fake_question_past_perfect_continuous(subj, v), form_question_past_perfect(subj, v), form_question_past_continuous(subj, v)]
		if not special_question:
			question_text = "____ %s ____ %s %s?" % [subj, obj, time_mark]
		else:
			make_special_question(v, subj, time_mark)		
	elif s_type == "negative":
		match tense:
			"Past Simple":
				correct_word  = form_negative_past_simple(subj, v)
				options = [correct_word, form_fake_negative_past_simple(subj, v), form_negative_past_continuous(subj, v), form_negative_past_perfect(subj, v)]
			"Past Continuous":
				correct_word  = form_negative_past_continuous(subj, v)
				options = [correct_word, form_fake_negative_past_continuous(subj, v), form_negative_past_simple(subj, v), form_negative_past_perfect_continuous(subj, v)]
			"Past Perfect":
				correct_word  = form_negative_past_perfect(subj, v)
				options = [correct_word, form_fake_negative_past_perfect(subj, v), form_negative_past_perfect_continuous(subj, v), "had not " + v["third"]]
			"Past Perfect Continuous":
				correct_word  = form_negative_past_perfect_continuous(subj, v)
				options = [correct_word, form_fake_negative_past_perfect_continuous(subj, v), form_negative_past_continuous(subj, v), form_negative_past_perfect(subj, v)]
		question_text = "%s ____ %s %s." % [subj.capitalize(), obj, time_mark]
	else:
		match tense:
			"Past Simple":
				correct_word  = conjugate_past_simple(v)
				options = [correct_word, conjugate_past_continuous(subj, v), conjugate_past_perfect(v), "did " + v["base"]]
			"Past Continuous":
				correct_word  = conjugate_past_continuous(subj, v)
				options = [correct_word, conjugate_fake_past_continuous(subj, v), conjugate_past_perfect_continuous(v), v["ing"]]
			"Past Perfect":
				correct_word  = conjugate_past_perfect(v)
				options = [correct_word, conjugate_fake_past_perfect(v), conjugate_past_continuous(subj, v), v["participle"]]
			"Past Perfect Continuous":
				correct_word  = conjugate_past_perfect_continuous(v)
				options = [correct_word, conjugate_fake_past_perfect_continuous(v), conjugate_past_perfect(v), conjugate_past_continuous(subj, v)]
		question_text = "%s ____ %s %s." % [subj.capitalize(), obj, time_mark]
# -------------------------------------------------------------
func build_past_simple(subj:String, v:Dictionary, obj:String, s_type:String):
	var special_time_mark = pick_random(["usually", "always", "often"])
	if s_type == "question":
		correct_word  = form_question_past_simple(subj, v)
		options = [correct_word, form_fake_question_past_simple(subj, v), form_question_past_perfect(subj, v), form_question_past_continuous(subj, v)]
		question_text = "____ %s %s ____ %s?" % [subj, special_time_mark, obj,]
	else:
		question_text = "%s %s ____  %s." % [subj.capitalize(), special_time_mark, obj]
		correct_word  = conjugate_past_simple(v)
		options = [correct_word, conjugate_past_continuous(subj, v), conjugate_past_perfect(v), "did " + v["base"]]
#--------------------------------------------------------------------
func build_past_continuous(subj:String, v:Dictionary, obj:String, s_type:String):
	var second_subj_array = subjects
	second_subj_array.erase(subj)
	var second_subj = pick_random(second_subj_array)
	var second_verb = verbs[pick_random(verbs.keys())]
	var second_obj = pick_random(second_verb["object"])

	if s_type == "question":
		correct_word  = form_question_past_continuous(subj, v)# Was/Were
		options = [correct_word, form_fake_question_past_continuous(subj, v), form_question_past_simple(subj, v), form_question_past_perfect_continuous(subj, v)]
		question_text = "____ %s ____ %s %s %s %s %s?" % [subj, obj, pick_random(["while", "at the same time as"]), second_subj, conjugate_past_continuous(second_subj, second_verb), second_obj]
	elif s_type == "negative":
		question_text = "%s ____ %s %s %s %s %s." % [subj.capitalize(), obj, pick_random(["while", "at the same time as"]), second_subj, conjugate_past_continuous(second_subj, second_verb), second_obj]
		correct_word  = form_negative_past_continuous(subj, v)
		options = [correct_word, form_fake_negative_past_continuous(subj, v), form_negative_past_simple(subj, v), form_negative_past_perfect_continuous(subj, v)]
	else:
		question_text = "%s ____ %s %s %s %s %s." % [subj.capitalize(), obj, pick_random(["while", "and", "at the same time as"]), second_subj, conjugate_past_continuous(second_subj, second_verb), second_obj]
		correct_word  = conjugate_past_continuous(subj, v)
		options = [correct_word, conjugate_fake_past_continuous(subj, v), conjugate_past_perfect_continuous(v), v["ing"]]
#--------------------------------------------------------------------
func build_past_perfect(subj:String, v:Dictionary, obj:String, s_type:String):
	v = verbs[pick_random(["play", "eat", "go", "read", "write"])]
	obj = pick_random(v["object"])
	var second_subj_array = subjects
	second_subj_array.erase(subj)
	var second_subj = pick_random(second_subj_array)
	var second_verb = pick_random(["arrived", "came", "left", "finished homework", "went for a walk", "called", "returned"])

	if s_type == "question":
		correct_word  = form_question_past_perfect(subj, v)
		options       = [correct_word, form_fake_question_past_perfect(subj, v), form_question_past_perfect_continuous(subj, v), "Had ____ " + v["third"]]
		question_text = "____ %s ____ %s %s %s %s?" % [subj, obj, pick_random(["before", "by the time"]), second_subj, second_verb]
	elif s_type == "negative":
		question_text = "%s ____ %s %s %s %s." % [subj.capitalize(), obj, pick_random(["before", "by the time"]), second_subj, second_verb]
		correct_word  = form_negative_past_perfect(subj, v)
		options = [correct_word, form_fake_negative_past_perfect(subj, v), form_negative_past_perfect_continuous(subj, v), "had not " + v["third"]]
	else:
		question_text = "%s ____ %s %s %s %s." % [subj.capitalize(), obj, pick_random(["before", "by the time"]), second_subj, second_verb]
		correct_word  = conjugate_past_perfect(v)
		options = [correct_word, conjugate_fake_past_perfect(v), conjugate_past_continuous(subj, v), v["participle"]]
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
	var time_mark = pick_random(time_mark_dict["Past Simple"])
	question_text = "%s %s that %s ____ %s %s." % [reporter.capitalize(), repverb, reporter, obj, time_mark]
	# правильный ответ — согласованная форма
	if time == "Past":
		correct_word = conjugate_past_perfect(v)
		options = [correct_word, conjugate_past_simple(v), conjugate_present_perfect(reporter, v), conjugate_past_perfect_continuous(v)]
	else:
		correct_word = conjugate_past_simple(v)
		options = [correct_word, conjugate_past_perfect(v), conjugate_present_perfect(reporter, v), conjugate_past_perfect_continuous(v)]
# -------------------------------------------------------------
func form_question_past_simple(subj:String, v:Dictionary):
	return "Did ____ " + v["base"]		
func form_fake_question_past_simple(subj:String, v:Dictionary):
	return "Did ____ " + v["past"]
func form_negative_past_simple(subj:String, v:Dictionary):
	return "did not " + v["base"]		
func form_fake_negative_past_simple(subj:String, v:Dictionary):
	return "did not " + v["past"]
# -------------------------------------------------------------
func form_question_past_continuous(subj:String, v:Dictionary):
	if subj in ["I", "he", "she", "it"]:
		return "Was ____ " + v["ing"]
	else:
		return "Were ____ " + v["ing"]		
func form_fake_question_past_continuous(subj:String, v:Dictionary):
	if subj in ["I", "he", "she", "it"]:
		return "Were ____ " + v["ing"]
	else:
		return "Was ____ " + v["ing"]
func form_negative_past_continuous(subj:String, v:Dictionary):
	if subj in ["I", "he", "she", "it"]:
		return "was not " + v["ing"]
	else:
		return "were not " + v["ing"]		
func form_fake_negative_past_continuous(subj:String, v:Dictionary):
	if subj in ["I", "he", "she", "it"]:
		return "were not " + v["ing"]
	else:
		return "was not " + v["ing"]
# -------------------------------------------------------------
func form_question_past_perfect(subj:String, v:Dictionary):
	return "Had ____ " + v["participle"]		
func form_fake_question_past_perfect(subj:String, v:Dictionary):
	return "Has ____ " + v["participle"]
func form_negative_past_perfect(subj:String, v:Dictionary):
	return "had not " + v["participle"]		
func form_fake_negative_past_perfect(subj:String, v:Dictionary):
	return "has not " + v["participle"]
# -------------------------------------------------------------
func form_question_past_perfect_continuous(subj:String, v:Dictionary):
	return "Had ____ been " + v["ing"]	
func form_fake_question_past_perfect_continuous(subj:String, v:Dictionary):
	return "Had ____ " + v["ing"]
func form_negative_past_perfect_continuous(subj:String, v:Dictionary):
	return "had not been " + v["ing"]	
func form_fake_negative_past_perfect_continuous(subj:String, v:Dictionary):
	return "had not " + v["ing"]
# -------------------------------------------------------------
func set_camera_limits(level_number):
	camera_limits = {"left":[-4064, -2848, 736, 2620, 4240], "top":[-768, -700, -256, -52, -168], "right":[-480, 4608, 2432, 4016, 5864], "bottom":[1152, 1152, 544, 464, 512]}
	.set_camera_limits(level_number)

