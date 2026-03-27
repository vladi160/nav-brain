class_name PresetSessions
extends RefCounted

## Built-in stimulation session protocols.


static func get_all() -> Array[SessionData]:
	return [
		_deep_calm(),
		_focus_protocol(),
		_attention_reset(),
		_sleep_induction(),
		_hemispheric_balance(),
		_perceptual_exploration(),
	]


static func _deep_calm() -> SessionData:
	var session: SessionData = SessionData.new()
	session.id = "deep_calm"
	session.title = "Deep Calm"
	session.description = "Progressive theta-band entrainment through vection and peripheral drift. Gradually slows visual flow while deepening relaxation."
	session.category = "Relaxation"
	session.icon_name = "calm"
	session.accent_color = Color("6C63FF")

	# Phase 1: Slow inward tunnel with theta binaural
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.BINAURAL_BEAT,
		120.0, # 2 min
		0.8, # faster speed
		0.8, # moderate intensity
		180.0, # base freq
		6.0, # theta beat
		Globals.TransitionType.FADE_BLACK,
		3.0,
	))

	# Phase 2: Even slower tunnel, deeper theta
	var step2: SessionStep = SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.BINAURAL_BEAT,
		120.0,
		0.6,
		0.6,
		160.0,
		4.5,
		Globals.TransitionType.CROSSFADE,
		4.0,
	)
	session.steps.append(step2)

	# Phase 3: Motion aftereffect — brain recalibration moment
	var step3: SessionStep = SessionStep.create(
		Globals.EffectType.MOTION_AFTEREFFECT,
		Globals.AudioType.PINK_NOISE,
		30.0,
		0.0,
		0.5,
		0.0,
		0.0,
		Globals.TransitionType.CUT,
		0.0,
	)
	session.steps.append(step3)

	# Phase 4: Peripheral drift — gentle background induction
	var step4: SessionStep = SessionStep.create(
		Globals.EffectType.PERIPHERAL_DRIFT,
		Globals.AudioType.BINAURAL_BEAT,
		180.0,
		0.0,
		0.5,
		140.0,
		4.0,
		Globals.TransitionType.CROSSFADE,
		5.0,
	)
	session.steps.append(step4)

	return session


static func _focus_protocol() -> SessionData:
	var session: SessionData = SessionData.new()
	session.id = "focus_protocol"
	session.title = "Focus Protocol"
	session.description = "Alpha/beta entrainment with progressively faster tunnel flow and isochronal pulses. Sharpens attentional state."
	session.category = "Performance"
	session.icon_name = "focus"
	session.accent_color = Color("00D2FF")

	# Phase 1: Moderate tunnel + alpha binaural
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.BINAURAL_BEAT,
		90.0,
		0.8,
		1.0,
		220.0,
		10.0, # alpha
		Globals.TransitionType.FADE_BLACK,
		2.0,
	))

	# Phase 2: Faster tunnel + beta isochronal
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.ISOCHRONAL_TONE,
		90.0,
		1.4,
		1.1,
		300.0,
		18.0, # low beta
		Globals.TransitionType.CROSSFADE,
		3.0,
	))

	# Phase 3: Binocular rivalry — hemispheric activation
	session.steps.append(SessionStep.create(
		Globals.EffectType.BINOCULAR_RIVALRY,
		Globals.AudioType.BINAURAL_BEAT,
		60.0,
		0.0,
		0.9,
		250.0,
		14.0, # SMR
		Globals.TransitionType.CROSSFADE,
		3.0,
	))

	return session


static func _attention_reset() -> SessionData:
	var session: SessionData = SessionData.new()
	session.id = "attention_reset"
	session.title = "Attention Reset"
	session.description = "Fast vection reversal + waterfall silence cut. A perceptual shock sequence to reset attentional state in under 2 minutes."
	session.category = "Quick"
	session.icon_name = "brain"
	session.accent_color = Color("FF6B9D")

	# Phase 1: Fast inward tunnel
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.PINK_NOISE,
		45.0,
		2.0, # fast
		1.2,
		0.0,
		0.0,
		Globals.TransitionType.FADE_BLACK,
		1.0,
	))

	# Phase 2: Sudden REVERSE — perceptual shock
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.PINK_NOISE,
		15.0,
		-2.0, # reversed!
		1.3,
		0.0,
		0.0,
		Globals.TransitionType.CUT, # instant cut for shock
		0.0,
	))

	# Phase 3: Motion aftereffect + waterfall silence
	session.steps.append(SessionStep.create(
		Globals.EffectType.MOTION_AFTEREFFECT,
		Globals.AudioType.SILENCE,
		20.0,
		0.0,
		0.7,
		0.0,
		0.0,
		Globals.TransitionType.CUT,
		0.0,
	))

	return session


static func _sleep_induction() -> SessionData:
	var session: SessionData = SessionData.new()
	session.id = "sleep_induction"
	session.title = "Sleep Induction"
	session.description = "Progressive delta-band descent with dimming visuals and brown noise. Slow tunnel to peripheral drift to darkness."
	session.category = "Sleep"
	session.icon_name = "calm"
	session.accent_color = Color("8B5CF6")

	# Phase 1: Very slow tunnel + deep theta
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.BINAURAL_BEAT,
		180.0,
		0.15,
		0.5,
		120.0,
		5.0,
		Globals.TransitionType.FADE_BLACK,
		5.0,
	))

	# Phase 2: Peripheral drift — minimal stimulation
	session.steps.append(SessionStep.create(
		Globals.EffectType.PERIPHERAL_DRIFT,
		Globals.AudioType.BROWN_NOISE,
		240.0,
		0.0,
		0.3,
		0.0,
		0.0,
		Globals.TransitionType.CROSSFADE,
		8.0,
	))

	# Phase 3: Delta binaural with dimming static
	session.steps.append(SessionStep.create(
		Globals.EffectType.MOTION_AFTEREFFECT,
		Globals.AudioType.BINAURAL_BEAT,
		300.0,
		0.0,
		0.15,
		100.0,
		2.0, # delta
		Globals.TransitionType.CROSSFADE,
		10.0,
	))

	return session


static func _hemispheric_balance() -> SessionData:
	var session: SessionData = SessionData.new()
	session.id = "hemispheric_balance"
	session.title = "Hemispheric Balance"
	session.description = "Binocular rivalry sequences alternate hemispheric dominance while alpha entrainment promotes interhemispheric coherence."
	session.category = "Balance"
	session.icon_name = "eye"
	session.accent_color = Color("F59E0B")

	# Phase 1: Gentle tunnel warmup
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL,
		Globals.AudioType.BINAURAL_BEAT,
		60.0,
		0.5,
		0.7,
		200.0,
		10.0,
		Globals.TransitionType.FADE_BLACK,
		3.0,
	))

	# Phase 2: Binocular rivalry — primary phase
	session.steps.append(SessionStep.create(
		Globals.EffectType.BINOCULAR_RIVALRY,
		Globals.AudioType.BINAURAL_BEAT,
		180.0,
		0.0,
		0.85,
		200.0,
		10.0,
		Globals.TransitionType.CROSSFADE,
		4.0,
	))

	# Phase 3: Peripheral drift — integration
	session.steps.append(SessionStep.create(
		Globals.EffectType.PERIPHERAL_DRIFT,
		Globals.AudioType.BINAURAL_BEAT,
		120.0,
		0.0,
		0.6,
		180.0,
		8.0,
		Globals.TransitionType.CROSSFADE,
		5.0,
	))

	return session


static func _perceptual_exploration() -> SessionData:
	var session: SessionData = SessionData.new()
	session.id = "perceptual_exploration"
	session.title = "Perceptual Explorer"
	session.description = "Cycles through all effect types — vection, aftereffect, peripheral drift, rivalry. A sampler of every perceptual modality."
	session.category = "Explore"
	session.icon_name = "waves"
	session.accent_color = Color("4ADE80")

	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL, Globals.AudioType.BINAURAL_BEAT,
		60.0, 1.0, 1.0, 200.0, 10.0, Globals.TransitionType.FADE_BLACK, 2.0,
	))
	session.steps.append(SessionStep.create(
		Globals.EffectType.MOTION_AFTEREFFECT, Globals.AudioType.SILENCE,
		20.0, 0.0, 0.6, 0.0, 0.0, Globals.TransitionType.CUT, 0.0,
	))
	session.steps.append(SessionStep.create(
		Globals.EffectType.PERIPHERAL_DRIFT, Globals.AudioType.PINK_NOISE,
		60.0, 0.0, 0.8, 0.0, 0.0, Globals.TransitionType.CROSSFADE, 3.0,
	))
	session.steps.append(SessionStep.create(
		Globals.EffectType.BINOCULAR_RIVALRY, Globals.AudioType.ISOCHRONAL_TONE,
		60.0, 0.0, 0.9, 250.0, 12.0, Globals.TransitionType.CROSSFADE, 3.0,
	))
	session.steps.append(SessionStep.create(
		Globals.EffectType.VECTION_TUNNEL, Globals.AudioType.BINAURAL_BEAT,
		45.0, -1.5, 1.0, 200.0, 10.0, Globals.TransitionType.CROSSFADE, 2.0,
	))
	session.steps.append(SessionStep.create(
		Globals.EffectType.MOTION_AFTEREFFECT, Globals.AudioType.SILENCE,
		15.0, 0.0, 0.5, 0.0, 0.0, Globals.TransitionType.CUT, 0.0,
	))

	return session


