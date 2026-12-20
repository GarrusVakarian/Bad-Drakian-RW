/datum/customizer/organ/penis
	abstract_type = /datum/customizer/organ/penis
	name = "Penis"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = MALE

/datum/customizer/organ/penis/is_allowed(datum/preferences/prefs)
	return TRUE

/datum/customizer/organ/penis/get_available_choices(datum/preferences/prefs, datum/customizer_entry/entry)
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	if(!istype(penis_entry) || !penis_entry.penis_taur_mode)
		var/list/normal_choices = ..()
		normal_choices = normal_choices.Copy()
		if(prefs?.has_selected_insect_tail())
			normal_choices += /datum/customizer_choice/organ/penis/bee_tail
		return normal_choices
	// Taur mode has its own artwork-backed list, including for species whose normal choice is plain.
	var/datum/customizer/organ/penis/anthro/taur_customizer = CUSTOMIZER(/datum/customizer/organ/penis/anthro)
	var/list/choices = list()
	for(var/choice_type in taur_customizer.customizer_choices)
		// Covering is chosen separately; don't offer duplicate slit-labelled shapes.
		if(choice_type in list(/datum/customizer_choice/organ/penis/equine_slit, /datum/customizer_choice/organ/penis/equine_knotted_slit))
			continue
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(choice_type)
		var/supported = length(choice.sprite_accessories) > 0
		for(var/accessory_type in choice.sprite_accessories)
			var/datum/sprite_accessory/penis/accessory = SPRITE_ACCESSORY(accessory_type)
			if(!istype(accessory) || !accessory.has_taur_artwork())
				supported = FALSE
				break
		if(supported)
			choices += choice_type
	var/obj/item/bodypart/taur/taur_type = prefs?.taur_type
	if(ispath(taur_type, /obj/item/bodypart/taur) && initial(taur_type.supports_ovipositor))
		choices += /datum/customizer_choice/organ/penis/ovipositor_ant
	return choices

/datum/customizer/organ/penis/sanitize_choice(datum/preferences/prefs, datum/customizer_entry/entry)
	if(!istype(entry, /datum/customizer_entry/organ/penis))
		return
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	if(penis_entry.penis_taur_mode)
		// Migrate the label without changing the saved covering, artwork, or knot mechanics.
		switch(entry.customizer_choice_type)
			if(/datum/customizer_choice/organ/penis/equine_slit)
				entry.customizer_choice_type = /datum/customizer_choice/organ/penis/equine
			if(/datum/customizer_choice/organ/penis/equine_knotted_slit)
				entry.customizer_choice_type = /datum/customizer_choice/organ/penis/equine_knotted
	var/list/choices = get_available_choices(prefs, entry)
	if(!length(choices) || (entry.customizer_choice_type in choices))
		return
	entry.customizer_choice_type = choices[1]
	var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
	var/old_colors = entry.accessory_colors
	choice.set_accessory_type(prefs, choice.default_accessory, entry)
	// Shapes share two color keys; validate old colors against the new accessory before keeping them.
	var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(entry.accessory_type)
	if(length(color_string_to_list(old_colors)) == accessory.color_keys)
		entry.accessory_colors = old_colors

/proc/sheath_type_preference_label(sheath_type)
	switch(sheath_type)
		if(SHEATH_TYPE_NORMAL)
			return "Sheath"
		if(SHEATH_TYPE_SLIT)
			return "Slit"
	return "None"

/datum/customizer_choice/organ/penis
	/// Restrict sizes to the selected accessory artwork.
	var/min_penis_size = MIN_PENIS_SIZE
	var/allows_sheath_customization = TRUE
	var/allows_taur_mode = TRUE
	abstract_type = /datum/customizer_choice/organ/penis
	name = "Penis"
	organ_type = /obj/item/organ/penis
	organ_slot = ORGAN_SLOT_PENIS
	organ_dna_type = /datum/organ_dna/penis
	customizer_entry_type = /datum/customizer_entry/organ/penis

/datum/customizer_choice/organ/penis/make_default_customizer_entry(datum/preferences/prefs, customizer_type, changed_entry = TRUE)
	var/datum/customizer_entry/organ/penis/entry = ..()
	var/obj/item/organ/penis/organ_path = organ_type
	entry.sheath_type = initial(organ_path.sheath_type)
	entry.penis_size = clamp(entry.penis_size, min_penis_size, MAX_PENIS_SIZE)
	return entry

/datum/customizer_choice/organ/penis/validate_entry(datum/preferences/prefs, datum/customizer_entry/entry)
	..()
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	penis_entry.penis_size = sanitize_integer(penis_entry.penis_size, min_penis_size, MAX_PENIS_SIZE, DEFAULT_PENIS_SIZE)
	penis_entry.sheath_type = sanitize_integer(penis_entry.sheath_type, SHEATH_TYPE_NONE, SHEATH_TYPE_SLIT, SHEATH_TYPE_NONE)
	penis_entry.ovipositor = !!penis_entry.ovipositor
	penis_entry.egg_settings = sanitize_oviposition_settings(penis_entry.egg_settings)
	penis_entry.penis_taur_mode = !!penis_entry.penis_taur_mode
	if(!allows_taur_mode)
		penis_entry.penis_taur_mode = FALSE
	if(!allows_sheath_customization)
		penis_entry.sheath_type = SHEATH_TYPE_NONE

/datum/customizer_choice/organ/penis/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/penis/penis_dna = organ_dna
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	penis_dna.penis_size = clamp(penis_entry.penis_size, min_penis_size, MAX_PENIS_SIZE)
	penis_dna.functional = penis_entry.functional
	penis_dna.sheath_type = allows_sheath_customization ? penis_entry.sheath_type : SHEATH_TYPE_NONE
	penis_dna.egg_settings = penis_entry.ovipositor ? sanitize_oviposition_settings(penis_entry.egg_settings) : null
	penis_dna.penis_taur_mode = allows_taur_mode && penis_entry.penis_taur_mode

/datum/customizer_choice/organ/penis/generate_pref_choices(list/dat, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	dat += "<br>Penis size: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=penis_size''>[find_key_by_value(GLOB.named_penis_sizes, penis_entry.penis_size)]</a>"
	dat += "<br>Functional: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=functional''>[penis_entry.functional ? "YES" : "NO"]</a>"
	if(allows_sheath_customization)
		dat += "<br>Sheath: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=sheath_type''>[sheath_type_preference_label(penis_entry.sheath_type)]</a>"
	else
		dat += "<br>Sheath: None"
	if(allows_taur_mode)
		dat += "<br><span title='Uses taur genital sprites when available'>Penis Taur Mode: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=penis_taur_mode'>[penis_entry.penis_taur_mode ? "Enabled" : "Disabled"]</a></span>"

	if(!islist(penis_entry.egg_settings))
		penis_entry.egg_settings = default_oviposition_settings()
	oviposition_pref_choices(dat, prefs, penis_entry.egg_settings, customizer_type, penis_entry.ovipositor)

/datum/customizer_choice/organ/penis/handle_topic(mob/user, list/href_list, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/penis/penis_entry = entry
	if(!islist(penis_entry.egg_settings))
		penis_entry.egg_settings = default_oviposition_settings()
	switch(href_list["customizer_task"])
		if("penis_taur_mode")
			if(!allows_taur_mode)
				return
			penis_entry.penis_taur_mode = !penis_entry.penis_taur_mode
			var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
			customizer.sanitize_choice(prefs, entry)
		if("penis_size")
			var/list/available_sizes = list()
			for(var/size_name in GLOB.named_penis_sizes)
				var/size_value = GLOB.named_penis_sizes[size_name]
				if(size_value >= min_penis_size && size_value <= MAX_PENIS_SIZE)
					available_sizes[size_name] = size_value
			var/named_size = input(user, "Choose your penis size:", "Character Preference", find_key_by_value(available_sizes, penis_entry.penis_size)) as anything in available_sizes
			if(isnull(named_size))
				return
			var/new_size = available_sizes[named_size]
			penis_entry.penis_size = sanitize_integer(new_size, min_penis_size, MAX_PENIS_SIZE, DEFAULT_PENIS_SIZE)
		if("functional")
			penis_entry.functional = !penis_entry.functional
		if("sheath_type")
			if(!allows_sheath_customization)
				return
			switch(penis_entry.sheath_type)
				if(SHEATH_TYPE_NONE)
					penis_entry.sheath_type = SHEATH_TYPE_NORMAL
				if(SHEATH_TYPE_NORMAL)
					penis_entry.sheath_type = SHEATH_TYPE_SLIT
				else
					penis_entry.sheath_type = SHEATH_TYPE_NONE
		if("ovi_toggle")
			penis_entry.ovipositor = !penis_entry.ovipositor
		else
			oviposition_pref_topic(user, prefs, href_list["customizer_task"], penis_entry.egg_settings)

/datum/customizer_entry/organ/penis
	var/penis_taur_mode = FALSE
	var/penis_size = DEFAULT_PENIS_SIZE
	var/functional = TRUE
	var/sheath_type = SHEATH_TYPE_NONE
	var/ovipositor = FALSE
	var/list/egg_settings

/datum/customizer/organ/penis/human
	customizer_choices = list(/datum/customizer_choice/organ/penis/human)

/datum/customizer/organ/penis/anthro
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/knotted,
		/datum/customizer_choice/organ/penis/equine,
		/datum/customizer_choice/organ/penis/equine_knotted,
		/datum/customizer_choice/organ/penis/equine_slit,
		/datum/customizer_choice/organ/penis/equine_knotted_slit,
		/datum/customizer_choice/organ/penis/tapered_mammal,
		/datum/customizer_choice/organ/penis/tapered_double_mammal,
		/datum/customizer_choice/organ/penis/tapered,
		/datum/customizer_choice/organ/penis/tapered_knot,
		/datum/customizer_choice/organ/penis/tapered_knot_mammal,
		/datum/customizer_choice/organ/penis/tapered_double,
		/datum/customizer_choice/organ/penis/tapered_double_knot,
		/datum/customizer_choice/organ/penis/tapered_double_knot_mammal,
		/datum/customizer_choice/organ/penis/barbed,
		/datum/customizer_choice/organ/penis/barbed_knotted,
		/datum/customizer_choice/organ/penis/tentacle,
		)

/datum/customizer/organ/penis/lamia
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/tapered,
		/datum/customizer_choice/organ/penis/tapered_knot,
		/datum/customizer_choice/organ/penis/tapered_double,
		/datum/customizer_choice/organ/penis/tapered_double_knot,
		/datum/customizer_choice/organ/penis/tentacle,
		)

/datum/customizer/organ/penis/canine
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/knotted,
		/datum/customizer_choice/organ/penis/tapered_knot_mammal,
		)

/datum/customizer/organ/penis/feline
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/barbed,
		/datum/customizer_choice/organ/penis/barbed_knotted,
		)

/datum/customizer/organ/penis/lizard
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/tapered,
		/datum/customizer_choice/organ/penis/tapered_knot,
		/datum/customizer_choice/organ/penis/tapered_double,
		/datum/customizer_choice/organ/penis/tapered_double_knot,
		)

/datum/customizer/organ/penis/equine
	customizer_choices = list(
		/datum/customizer_choice/organ/penis/human_anthro,
		/datum/customizer_choice/organ/penis/equine,
		/datum/customizer_choice/organ/penis/equine_knotted,
		/datum/customizer_choice/organ/penis/equine_slit,
		/datum/customizer_choice/organ/penis/equine_knotted_slit,
		)

/datum/customizer_choice/organ/penis/human
	name = "Plain Penis"
	organ_type = /obj/item/organ/penis
	sprite_accessories = list(/datum/sprite_accessory/penis/human)
	allows_accessory_color_customization = FALSE

/datum/customizer_choice/organ/penis/human_anthro
	name = "Plain Penis"
	organ_type = /obj/item/organ/penis
	sprite_accessories = list(/datum/sprite_accessory/penis/human)
	allows_accessory_color_customization = TRUE

/datum/customizer_choice/organ/penis/knotted
	name = "Knotted Penis"
	organ_type = /obj/item/organ/penis/knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/knotted,
		)

/datum/customizer_choice/organ/penis/equine
	name = "Equine Penis"
	organ_type = /obj/item/organ/penis/equine
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared,
		)

/datum/customizer_choice/organ/penis/equine_knotted
	name = "Equine Knotted Penis"
	organ_type = /obj/item/organ/penis/equine_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared_knotted,
		)

/datum/customizer_choice/organ/penis/equine_slit
	name = "Equine Penis (Slit)"
	organ_type = /obj/item/organ/penis/equine_slit
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared,
		)

/datum/customizer_choice/organ/penis/equine_knotted_slit
	name = "Equine Knotted Penis (Slit)"
	organ_type = /obj/item/organ/penis/equine_knotted_slit
	sprite_accessories = list(
		/datum/sprite_accessory/penis/flared_knotted,
		)

/datum/customizer_choice/organ/penis/tapered_mammal
	name = "Tapered Penis (Mammal)"
	organ_type = /obj/item/organ/penis/tapered_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/tapered_mammal,
		)

/datum/customizer_choice/organ/penis/tapered
	name = "Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered
	sprite_accessories = list(
		/datum/sprite_accessory/penis/tapered,
		)

/datum/customizer_choice/organ/penis/tapered_knot
	name = "Knotted Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/taperedknot,
		)

/datum/customizer_choice/organ/penis/tapered_knot_mammal
	name = "Knotted Tapered Penis (Mammal)"
	organ_type = /obj/item/organ/penis/tapered_knotted_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/taperedknot_mammal,
		)

/datum/customizer_choice/organ/penis/tapered_double
	name = "Hemi Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered_double
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemi,
		)

/datum/customizer_choice/organ/penis/tapered_double_mammal
	name = "Hemi Tapered Penis (Mammal)"
	organ_type = /obj/item/organ/penis/tapered_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemi_mammal,
		)

/datum/customizer_choice/organ/penis/tapered_double_knot
	name = "Knotted Hemi Tapered Penis"
	organ_type = /obj/item/organ/penis/tapered_double_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemiknot,
		)

/datum/customizer_choice/organ/penis/tapered_double_knot_mammal
	name = "Knotted Hemi Tapered Penis (mammal)"
	organ_type = /obj/item/organ/penis/tapered_double_knotted_mammal
	sprite_accessories = list(
		/datum/sprite_accessory/penis/hemiknot,
		)

/datum/customizer_choice/organ/penis/barbed
	name = "Barbed Penis"
	organ_type = /obj/item/organ/penis/barbed
	sprite_accessories = list(
		/datum/sprite_accessory/penis/barbknot,
		)

/datum/customizer_choice/organ/penis/barbed_knotted
	name = "Barbed Knotted Penis"
	organ_type = /obj/item/organ/penis/barbed_knotted
	sprite_accessories = list(
		/datum/sprite_accessory/penis/barbknot,
		)

/datum/customizer_choice/organ/penis/tentacle
	name = "Tentacle Penis"
	organ_type = /obj/item/organ/penis/tentacle
	sprite_accessories = list(
		/datum/sprite_accessory/penis/tentacle,
		)

/datum/customizer_choice/organ/penis/bee_tail
	min_penis_size = SMALL_PENIS_SIZE
	name = "Ovipositor"
	organ_type = /obj/item/organ/penis/bee_tail
	sprite_accessories = list(/datum/sprite_accessory/penis/bee_tail)
	allows_sheath_customization = FALSE
	allows_taur_mode = FALSE

/datum/customizer_choice/organ/penis/ovipositor_ant
	min_penis_size = SMALL_PENIS_SIZE
	name = "Ovipositor"
	organ_type = /obj/item/organ/penis/ovipositor_ant
	sprite_accessories = list(/datum/sprite_accessory/penis/ovipositor_ant)
	allows_sheath_customization = FALSE

/datum/customizer/organ/testicles
	abstract_type = /datum/customizer/organ/testicles
	name = "Testicles"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = MALE

/datum/customizer/organ/testicles/is_allowed(datum/preferences/prefs)
	return TRUE

/datum/customizer_choice/organ/testicles
	abstract_type = /datum/customizer_choice/organ/testicles
	name = "Testicles"
	organ_type = /obj/item/organ/testicles
	organ_dna_type = /datum/organ_dna/testicles
	customizer_entry_type = /datum/customizer_entry/organ/testicles
	organ_slot = ORGAN_SLOT_TESTICLES
	var/can_customize_size = TRUE
	var/size_label = "Ball size"

/datum/customizer_choice/organ/testicles/validate_entry(datum/preferences/prefs, datum/customizer_entry/entry)
	..()
	var/datum/customizer_entry/organ/testicles/testicles_entry = entry
	testicles_entry.ball_size = sanitize_integer(testicles_entry.ball_size, MIN_TESTICLES_SIZE, MAX_TESTICLES_SIZE, DEFAULT_TESTICLES_SIZE)
	if(!(testicles_entry.load_color in GLOB.testicle_load_colors))
		testicles_entry.load_color = "Default"

/datum/customizer_choice/organ/testicles/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/testicles/testicles_dna = organ_dna
	var/datum/customizer_entry/organ/testicles/testicles_entry = entry
	if(can_customize_size)
		testicles_dna.ball_size = testicles_entry.ball_size
	testicles_dna.virility = testicles_entry.virility
	testicles_dna.load_color = testicles_entry.load_color

/datum/customizer_choice/organ/testicles/generate_pref_choices(list/dat, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/testicles/testicles_entry = entry
	if(can_customize_size)
		dat += "<br>[size_label]: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=ball_size''>[find_key_by_value(GLOB.named_ball_sizes, testicles_entry.ball_size)]</a>"
	dat += "<br>Virile: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=virile''>[testicles_entry.virility ? "Virile" : "Sterile"]</a>"
	dat += "<br>Load Color: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=load_color'>[testicles_entry.load_color]</a>"

/datum/customizer_choice/organ/testicles/handle_topic(mob/user, list/href_list, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/testicles/testicles_entry = entry
	switch(href_list["customizer_task"])
		if("ball_size")
			var/named_size = input(user, "Choose your [LOWER_TEXT(size_label)]:", "Character Preference", find_key_by_value(GLOB.named_ball_sizes, testicles_entry.ball_size)) as anything in GLOB.named_ball_sizes
			if(isnull(named_size))
				return
			var/new_size = GLOB.named_ball_sizes[named_size]
			testicles_entry.ball_size = sanitize_integer(new_size, MIN_TESTICLES_SIZE, MAX_TESTICLES_SIZE, DEFAULT_TESTICLES_SIZE)
		if("virile")
			testicles_entry.virility = !testicles_entry.virility
		if("load_color")
			var/editing_slot = prefs.default_slot
			var/old_choice = entry.customizer_choice_type
			var/old_color = testicles_entry.load_color
			var/choice = tgui_input_list(user, "Choose your load color.", "Load Color", GLOB.testicle_load_colors, old_color)
			if(!(choice in GLOB.testicle_load_colors) || !user || user.client != prefs.parent || prefs.default_slot != editing_slot || prefs.get_customizer_entry_for_customizer_type(customizer_type) != entry || entry.customizer_choice_type != old_choice || testicles_entry.load_color != old_color)
				return
			testicles_entry.load_color = choice

/datum/customizer/organ/testicles/external
	customizer_choices = list(/datum/customizer_choice/organ/testicles/external)

/datum/customizer/organ/testicles/human
	customizer_choices = list(/datum/customizer_choice/organ/testicles/human)

/datum/customizer/organ/testicles/internal
	customizer_choices = list(/datum/customizer_choice/organ/testicles/internal)

/datum/customizer/organ/testicles/anthro
	customizer_choices = list(
		/datum/customizer_choice/organ/testicles/external,
		/datum/customizer_choice/organ/testicles/internal,
	)

/datum/customizer_choice/organ/testicles/external
	name = "Testicles"
	sprite_accessories = list(/datum/sprite_accessory/testicles/pair)

/datum/customizer_choice/organ/testicles/human
	name = "Testicles"
	sprite_accessories = list(/datum/sprite_accessory/testicles/pair)
	allows_accessory_color_customization = FALSE

/datum/customizer_choice/organ/testicles/internal
	name = "Internal testicles"
	size_label = "Size"
	organ_type = /obj/item/organ/testicles/internal
	sprite_accessories = null

/datum/customizer_entry/organ/testicles
	var/ball_size = DEFAULT_TESTICLES_SIZE
	var/virility = TRUE
	var/load_color = "Default"

/datum/customizer/organ/breasts
	abstract_type = /datum/customizer/organ/breasts
	name = "Breasts"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = FEMALE

/datum/customizer/organ/breasts/is_allowed(datum/preferences/prefs)
	return TRUE

/datum/customizer_choice/organ/breasts
	abstract_type = /datum/customizer_choice/organ/breasts
	name = "Breasts"
	customizer_entry_type = /datum/customizer_entry/organ/breasts
	organ_type = /obj/item/organ/breasts
	organ_slot = ORGAN_SLOT_BREASTS
	organ_dna_type = /datum/organ_dna/breasts

/datum/customizer_choice/organ/breasts/validate_entry(datum/preferences/prefs, datum/customizer_entry/entry)
	..()
	var/datum/customizer_entry/organ/breasts/breasts_entry = entry
	if(!is_valid_breast_size(breasts_entry.breast_size))
		breasts_entry.breast_size = DEFAULT_BREASTS_SIZE
	// Keep legacy values even when a style previously had missing sprites.
	if(breasts_entry.breast_size > MAX_STANDARD_BREASTS_SIZE)
		var/datum/sprite_accessory/breasts/style = SPRITE_ACCESSORY(breasts_entry.accessory_type)
		if(style && style.max_size < breasts_entry.breast_size)
			breasts_entry.breast_size = style.max_size
	breasts_entry.lactating = sanitize_integer(breasts_entry.lactating, LACTATION_DISABLED, LACTATION_AFTER_IMPREGNATION, LACTATION_DISABLED)

/datum/customizer_choice/organ/breasts/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/breasts/breasts_dna = organ_dna
	var/datum/customizer_entry/organ/breasts/breasts_entry = entry
	breasts_dna.breast_size = breasts_entry.breast_size
	breasts_dna.lactation_mode = breasts_entry.lactating

/datum/customizer_choice/organ/breasts/generate_pref_choices(list/dat, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/breasts/breasts_entry = entry
	var/lactation_label = "Disabled"
	switch(breasts_entry.lactating)
		if(LACTATION_ENABLED)
			lactation_label = "Enabled"
		if(LACTATION_AFTER_IMPREGNATION)
			lactation_label = "After Impregnation"
	dat += "<br>Breast size: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=breast_size'>[find_key_by_value(GLOB.named_breast_sizes, breasts_entry.breast_size)]</a>"
	dat += "<br>Lactation: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=lactating''>[lactation_label]</a>"
	if(!get_chest_piercing_fit(entry.accessory_type, breasts_entry.breast_size))
		return
	var/datum/customizer_entry/piercings = prefs.get_customizer_entry_for_customizer_type(/datum/customizer/bodypart_feature/chest_piercings)
	if(!piercings)
		return
	dat += "<br><a href='?_src_=prefs;task=change_customizer;customizer=[piercings.customizer_type];customizer_task=toggle_missing' [piercings.disabled ? "" : "class='linkOn'"]>Piercings</a>"
	if(!piercings.disabled)
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(piercings.customizer_choice_type)
		dat += choice.show_pref_choices(prefs, piercings, piercings.customizer_type)

/datum/customizer_choice/organ/breasts/handle_topic(mob/user, list/href_list, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/breasts/breasts_entry = entry
	switch(href_list["customizer_task"])
		if("breast_size")
			var/accessory_type = breasts_entry.accessory_type
			var/list/sizes = get_breast_size_options(accessory_type)
			var/named_size = input(user, "Choose your breast size:", "Character Preference", find_key_by_value(sizes, breasts_entry.breast_size)) as null|anything in sizes
			if((named_size in sizes) && breasts_entry.accessory_type == accessory_type)
				breasts_entry.breast_size = sizes[named_size]
		if("choose_acc", "rotate")
			validate_entry(prefs, entry)
		if("lactating")
			switch(breasts_entry.lactating)
				if(LACTATION_DISABLED)
					breasts_entry.lactating = LACTATION_ENABLED
				if(LACTATION_ENABLED)
					breasts_entry.lactating = LACTATION_AFTER_IMPREGNATION
				else
					breasts_entry.lactating = LACTATION_DISABLED

/datum/customizer_entry/organ/breasts
	var/breast_size = DEFAULT_BREASTS_SIZE
	/// Optional color for the second layer of Hyper styles with a skin-matched base.
	var/hyper_nipple_color
	/// LACTATION_* mode. Keeps this name because savefiles store it by name.
	var/lactating = LACTATION_DISABLED

/datum/customizer/organ/breasts/human
	customizer_choices = list(/datum/customizer_choice/organ/breasts/human)

/datum/customizer_choice/organ/breasts/human
	sprite_accessories = list(
		/datum/sprite_accessory/breasts/pair,
		/datum/sprite_accessory/breasts/hyper/pair,
		/datum/sprite_accessory/breasts/pecs,
		/datum/sprite_accessory/breasts/pecs/nippleless,
	)
	allows_accessory_color_customization = FALSE

/datum/customizer_choice/organ/breasts/human/validate_entry(datum/preferences/prefs, datum/customizer_entry/organ/breasts/entry)
	..()
	entry.hyper_nipple_color = istext(entry.hyper_nipple_color) && length(entry.hyper_nipple_color) ? sanitize_hexcolor(entry.hyper_nipple_color, 6, TRUE) : null

/datum/customizer_choice/organ/breasts/human/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/organ/breasts/entry, datum/preferences/prefs)
	..()
	if(ispath(entry.accessory_type, /datum/sprite_accessory/breasts/hyper) && entry.hyper_nipple_color)
		var/list/colors = color_string_to_list(organ_dna.accessory_colors)
		colors[2] = entry.hyper_nipple_color
		organ_dna.accessory_colors = color_list_to_string(colors)

/datum/customizer_choice/organ/breasts/human/generate_pref_choices(list/dat, datum/preferences/prefs, datum/customizer_entry/organ/breasts/entry, customizer_type)
	..()
	if(!ispath(entry.accessory_type, /datum/sprite_accessory/breasts/hyper))
		return
	var/list/color_sources = color_key_source_list_from_prefs(prefs)
	var/color = sanitize_hexcolor(entry.hyper_nipple_color || color_sources[KEY_CHEST_COLOR], 6, TRUE, "#FFFFFF")
	var/color_link = "?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task="
	dat += "<br>Nipples: <a href='[color_link]hyper_nipple_color'><span class='color_holder_box' style='background-color:[color]'></span></a>"
	if(entry.hyper_nipple_color)
		dat += " <a href='[color_link]reset_hyper_nipple_color'>Default</a>"

/datum/customizer_choice/organ/breasts/human/handle_topic(mob/user, list/href_list, datum/preferences/prefs, datum/customizer_entry/organ/breasts/entry, customizer_type)
	switch(href_list["customizer_task"])
		if("hyper_nipple_color")
			var/style = entry.accessory_type
			if(!ispath(style, /datum/sprite_accessory/breasts/hyper))
				return
			var/list/color_sources = color_key_source_list_from_prefs(prefs)
			var/current_color = sanitize_hexcolor(entry.hyper_nipple_color || color_sources[KEY_CHEST_COLOR], 6, TRUE, "#FFFFFF")
			var/new_color = color_pick_sanitized(user, "Choose your nipple color:", "Character Preference", current_color)
			if(new_color && !QDELETED(entry) && entry.accessory_type == style && (entry in prefs.customizer_entries))
				entry.hyper_nipple_color = sanitize_hexcolor(new_color, 6, TRUE)
		if("reset_hyper_nipple_color")
			if(ispath(entry.accessory_type, /datum/sprite_accessory/breasts/hyper))
				entry.hyper_nipple_color = null
		else
			return ..()

/datum/customizer/organ/breasts/animal
	customizer_choices = list(/datum/customizer_choice/organ/breasts/animal)

/datum/customizer_choice/organ/breasts/animal
	sprite_accessories = list(
		/datum/sprite_accessory/breasts/pair,
		/datum/sprite_accessory/breasts/quad,
		/datum/sprite_accessory/breasts/sextuple,
		/datum/sprite_accessory/breasts/hyper/pair,
		/datum/sprite_accessory/breasts/hyper/quad,
		/datum/sprite_accessory/breasts/hyper/sextuple,
		/datum/sprite_accessory/breasts/pecs,
		/datum/sprite_accessory/breasts/pecs/nippleless,
		)

/datum/customizer/organ/breasts/ooze
	customizer_choices = list(/datum/customizer_choice/organ/breasts/animal/ooze)

/datum/customizer_choice/organ/breasts/animal/ooze
	allows_accessory_color_customization = FALSE

/datum/customizer/organ/vagina
	abstract_type = /datum/customizer/organ/vagina
	name = "Vagina"
	allows_disabling = TRUE
	default_disabled = TRUE
	gender_enabled = FEMALE

/datum/customizer/organ/vagina/is_allowed(datum/preferences/prefs)
	return TRUE

/datum/customizer/organ/vagina/sanitize_choice(datum/preferences/prefs, datum/customizer_entry/entry)
	// Move older Oviduct selections into the original appearance picker without resetting them.
	if(entry.customizer_choice_type == /datum/customizer_choice/organ/vagina/bee_tail)
		entry.customizer_choice_type = default_choice

/datum/customizer_choice/organ/vagina
	abstract_type = /datum/customizer_choice/organ/vagina
	name = "Vagina"
	customizer_entry_type = /datum/customizer_entry/organ/vagina
	organ_type = /obj/item/organ/vagina
	organ_slot = ORGAN_SLOT_VAGINA
	organ_dna_type = /datum/organ_dna/vagina

/datum/customizer_entry/organ/vagina
	var/vagina_taur_enabled = TRUE
	var/fertility = TRUE
	var/egg_layer = EGG_LAYER_DISABLED
	var/list/egg_settings

/datum/customizer_choice/organ/vagina/validate_entry(datum/preferences/prefs, datum/customizer_entry/entry)
	..()
	var/datum/customizer_entry/organ/vagina/vagina_entry = entry
	vagina_entry.egg_layer = sanitize_integer(vagina_entry.egg_layer, EGG_LAYER_DISABLED, EGG_LAYER_AFTER_IMPREGNATION, EGG_LAYER_DISABLED)
	vagina_entry.egg_settings = sanitize_oviposition_settings(vagina_entry.egg_settings)
	vagina_entry.vagina_taur_enabled = !!vagina_entry.vagina_taur_enabled

/datum/customizer_choice/organ/vagina/imprint_organ_dna(datum/organ_dna/organ_dna, datum/customizer_entry/entry, datum/preferences/prefs)
	..()
	var/datum/organ_dna/vagina/vagina_dna = organ_dna
	var/datum/customizer_entry/organ/vagina/vagina_entry = entry
	vagina_dna.fertility = vagina_entry.fertility
	vagina_dna.egg_settings = vagina_entry.egg_layer ? sanitize_oviposition_settings(vagina_entry.egg_settings) : null
	if(vagina_entry.egg_layer == EGG_LAYER_AFTER_IMPREGNATION)
		vagina_dna.egg_settings["awaiting_impregnation"] = TRUE
	vagina_dna.vagina_taur_enabled = vagina_entry.vagina_taur_enabled

/datum/customizer_choice/organ/vagina/generate_pref_choices(list/dat, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/vagina/vagina_entry = entry
	dat += "<br>Fertile: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=fertile''>[vagina_entry.fertility ? "Fertile" : "Sterile"]</a>"
	if(!islist(vagina_entry.egg_settings))
		vagina_entry.egg_settings = default_oviposition_settings()
	oviposition_pref_choices(dat, prefs, vagina_entry.egg_settings, customizer_type, vagina_entry.egg_layer, is_womb = TRUE)
	dat += "<br><span title='Show vagina sprites on taur bodies'>Taur Vagina: <a href='?_src_=prefs;task=change_customizer;customizer=[customizer_type];customizer_task=vagina_taur_enabled'>[vagina_entry.vagina_taur_enabled ? "Enabled" : "Disabled"]</a></span>"

/datum/customizer_choice/organ/vagina/handle_topic(mob/user, list/href_list, datum/preferences/prefs, datum/customizer_entry/entry, customizer_type)
	..()
	var/datum/customizer_entry/organ/vagina/vagina_entry = entry
	if(!islist(vagina_entry.egg_settings))
		vagina_entry.egg_settings = default_oviposition_settings()
	switch(href_list["customizer_task"])
		if("fertile")
			vagina_entry.fertility = !vagina_entry.fertility
		if("vagina_taur_enabled")
			vagina_entry.vagina_taur_enabled = !vagina_entry.vagina_taur_enabled
		if("ovi_toggle")
			switch(vagina_entry.egg_layer)
				if(EGG_LAYER_DISABLED)
					vagina_entry.egg_layer = EGG_LAYER_ENABLED
				if(EGG_LAYER_ENABLED)
					vagina_entry.egg_layer = EGG_LAYER_AFTER_IMPREGNATION
				else
					vagina_entry.egg_layer = EGG_LAYER_DISABLED
		else
			oviposition_pref_topic(user, prefs, href_list["customizer_task"], vagina_entry.egg_settings)


/datum/customizer/organ/vagina/human
	customizer_choices = list(/datum/customizer_choice/organ/vagina/human)

/datum/customizer_choice/organ/vagina/human
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		/datum/sprite_accessory/vagina/bee_tail,
		)
	allows_accessory_color_customization = FALSE

/datum/customizer/organ/vagina/human_anthro
	customizer_choices = list(/datum/customizer_choice/organ/vagina/human_anthro)

/datum/customizer_choice/organ/vagina/human_anthro
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		/datum/sprite_accessory/vagina/bee_tail,
		)
	allows_accessory_color_customization = TRUE

/datum/customizer/organ/vagina/animal
	customizer_choices = list(/datum/customizer_choice/organ/vagina/animal)

/datum/customizer_choice/organ/vagina/animal
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		/datum/sprite_accessory/vagina/spade,
		/datum/sprite_accessory/vagina/furred,
		/datum/sprite_accessory/vagina/bee_tail,
		)

/datum/customizer/organ/vagina/anthro
	customizer_choices = list(/datum/customizer_choice/organ/vagina/anthro)

/datum/customizer_choice/organ/vagina/anthro
	sprite_accessories = list(
		/datum/sprite_accessory/vagina/human,
		/datum/sprite_accessory/vagina/gaping,
		/datum/sprite_accessory/vagina/hairy,
		/datum/sprite_accessory/vagina/trimmed,
		/datum/sprite_accessory/vagina/spade,
		/datum/sprite_accessory/vagina/furred,
		/datum/sprite_accessory/vagina/cloaca,
		/datum/sprite_accessory/vagina/bee_tail,
		)

/datum/customizer_choice/organ/vagina/bee_tail
	name = "Oviduct"
	organ_type = /obj/item/organ/vagina
	sprite_accessories = list(/datum/sprite_accessory/vagina/bee_tail)
	allows_accessory_color_customization = TRUE
