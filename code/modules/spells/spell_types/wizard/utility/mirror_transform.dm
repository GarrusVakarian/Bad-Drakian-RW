/obj/effect/proc_holder/spell/invoked/mirror_transform  // Changed from targeted to invoked
	name = "Mirror Transform"
	desc = "Temporarily grants you the ability to use mirrors to change your appearance."
	clothes_req = FALSE
	charge_type = "recharge"
	associated_skill = /datum/skill/magic/arcane
	cost = 1 // Trash spell
	xp_gain = TRUE
	// Fix invoked spell variables
	releasedrain = 35
	chargedrain = 1  // Fixed from chargeddrain to chargedrain
	chargetime = 10
	recharge_time = 150 SECONDS
	warnie = "spellwarning"
	no_early_release = TRUE
	movement_interrupt = FALSE
	spell_tier = 1
	invocations = list("Effingo")
	invocation_type = "whisper"
	hide_charge_effect = TRUE
	charging_slowdown = 3
	chargedloop = /datum/looping_sound/wind
	overlay_state = "mirror"

/obj/effect/proc_holder/spell/invoked/mirror_transform/cast(list/targets, mob/user)  // Changed to match invoked spell pattern
	if(!isliving(targets[1]))
		revert_cast(user)
		return FALSE
	var/mob/living/carbon/human/H = targets[1]
	if(!istype(H))
		revert_cast(user)
		return FALSE

	ADD_TRAIT(H, TRAIT_MIRROR_MAGIC, TRAIT_GENERIC)
	H.visible_message(span_notice("[H]'s reflection shimmers briefly."), span_notice("You feel a connection to mirrors forming..."))

	addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living/carbon/human, remove_mirror_magic)), 5 MINUTES, TIMER_UNIQUE | TIMER_OVERRIDE)
	return TRUE

/mob/living/carbon/human/proc/remove_mirror_magic()
	REMOVE_TRAIT(src, TRAIT_MIRROR_MAGIC, TRAIT_GENERIC)
	to_chat(src, span_warning("Your connection to mirrors fades away."))

/mob/living/carbon/human
	var/datum/instant_transform_session/appearance_editor

/// Only the racial ability opts into reshaping. Using a mirror as an Ooze is cosmetic.
/proc/perform_mirror_transform(mob/living/carbon/human/H, datum/instant_transform_session/session, atom/reflection_source, ooze_reshape = FALSE)
	if(QDELETED(H) || (!QDELETED(H.appearance_editor) && H.appearance_editor.is_valid(H)))
		return
	var/instant = !isnull(session)
	if(!instant)
		session = new(H, reflection_source)
	if(!QDELETED(session) && session.is_valid(H))
		H.appearance_editor = session
		open_mirror_appearance_editor(H, session, instant, ooze_reshape)
		if(!QDELETED(H) && H.appearance_editor == session)
			H.appearance_editor = null
	if(!instant)
		qdel(session)

/proc/open_mirror_appearance_editor(mob/living/carbon/human/H, datum/instant_transform_session/session, guarded, ooze_reshape = FALSE)
	if(ooze_reshape && (!isooze(H) || guarded || session.needs_reflection))
		return
	var/should_update = FALSE
	var/force_bodypart_update = FALSE
	var/static/list/organ_categories = list(
		"antennae" = ORGAN_SLOT_ANTENNAS, "back feature" = ORGAN_SLOT_BACK_FEATURE,
		"breasts" = ORGAN_SLOT_BREASTS, "ears" = ORGAN_SLOT_EARS, "frills" = ORGAN_SLOT_FRILLS,
		"head feature" = ORGAN_SLOT_HEAD_FEATURE, "horns" = ORGAN_SLOT_HORNS,
		"neck feature" = ORGAN_SLOT_NECK_FEATURE, "penis" = ORGAN_SLOT_PENIS,
		"snout" = ORGAN_SLOT_SNOUT, "tail" = ORGAN_SLOT_TAIL, "tail feature" = ORGAN_SLOT_TAIL_FEATURE,
		"testicles" = ORGAN_SLOT_TESTICLES, "vagina" = ORGAN_SLOT_VAGINA, "wings" = ORGAN_SLOT_WINGS,
	)
	var/list/choices = list("reset appearance", "descriptors", "mutant color", "mutant color 2", "mutant color 3")
	var/obj/item/bodypart/chest = H.get_bodypart(BODY_ZONE_CHEST)
	if(chest)
		choices += "pits"
	if(session.expected_head)
		choices += list("accessory", "crest", "dye gradient", "dye gradient color", "eye color",
			"face detail", "facial hair color", "facial hairstyle", "hair color", "hairstyle",
			"natural gradient", "natural gradient color")
	var/obj/item/bodypart/taur/taur = session.expected_taur
	if(chest && !taur)
		choices += "pubes"
	if(H.dna.species.use_skintones)
		choices += "skin color"
	if(taur?.has_taur_color)
		choices += "taur color"
		if(taur.taur_markings_state)
			choices += "taur markings color"
		if(taur.taur_tertiary_state)
			choices += "taur accent color"
	var/static/list/anatomy_choices = list(
		"penis", "penis size", "penis color", "penis color 2",
		"testicles", "testicle size", "testicles color",
		"vagina", "vagina color", "breasts", "breast size", "breasts color",
	)
	if(guarded)
		choices = anatomy_choices + "hairstyle"
	else
		for(var/category in organ_categories)
			var/slot = organ_categories[category]
			// Back features currently have no selectable sprites. Allow removal only.
			if(H.getorganslot(slot) || (ooze_reshape && slot != ORGAN_SLOT_BACK_FEATURE && ooze_feature_types(slot)))
				choices += category
		if(ooze_reshape)
			choices |= anatomy_choices
		choices = sort_list(choices)
	var/list/labels = list()
	for(var/key in choices)
		labels[capitalize(key)] = key
	var/label = input(H, "Change what?", "Appearance") as null|anything in labels
	var/chosen = label ? labels[label] : null
	if(QDELETED(session) || !session.is_valid(H))
		return

	if(!(chosen in choices))
		return

	// Reuse Instant Transform's watched slots, palette handling and size limits.
	if(ooze_reshape && (chosen in anatomy_choices))
		guarded = TRUE
	if(!guarded && organ_categories[chosen])
		var/slot = organ_categories[chosen]
		var/list/feature = ooze_reshape ? ooze_feature_types(slot) : null
		if(slot == ORGAN_SLOT_TAIL && istype(H.getorganslot(slot), /obj/item/organ/tail/manticore))
			feature = null
		edit_mirror_organ_appearance(H, session, slot, label, feature)
		return

	if(guarded)
		var/static/list/organ_slots = list(
			"penis" = ORGAN_SLOT_PENIS,
			"penis size" = ORGAN_SLOT_PENIS,
			"penis color" = ORGAN_SLOT_PENIS,
			"penis color 2" = ORGAN_SLOT_PENIS,
			"testicles" = ORGAN_SLOT_TESTICLES,
			"testicle size" = ORGAN_SLOT_TESTICLES,
			"testicles color" = ORGAN_SLOT_TESTICLES,
			"vagina" = ORGAN_SLOT_VAGINA,
			"vagina color" = ORGAN_SLOT_VAGINA,
			"breasts" = ORGAN_SLOT_BREASTS,
			"breast size" = ORGAN_SLOT_BREASTS,
			"breasts color" = ORGAN_SLOT_BREASTS,
		)
		var/slot = organ_slots[chosen]
		if(slot)
			session.watch_organ(slot)
		var/static/list/color_channels = list("penis color" = 1, "penis color 2" = 2, "testicles color" = 1, "vagina color" = 1, "breasts color" = 1)
		if(color_channels[chosen])
			instant_transform_organ_color(H, session, chosen, color_channels[chosen])
			return

	switch(chosen)
		if("reset appearance")
			var/datum/preferences/prefs = H.client.prefs
			if(!can_reset_mirror_appearance(H, prefs))
				to_chat(H, span_warning("Load this character's original slot to reset its appearance."))
				return
			var/list/installed_organs = H.internal_organs.Copy()
			var/list/attached_limbs = H.bodyparts.Copy()
			var/prompt = ooze_reshape ? "Restore your original anatomy, colors, styling and descriptors?" : "Restore saved colors, styling and descriptors on your current body?"
			var/confirm = alert(H, prompt, "Reset Appearance", "Yes", "No")
			if(confirm != "Yes" || QDELETED(session) || !session.is_valid(H) || !can_reset_mirror_appearance(H, prefs))
				return
			if(length(installed_organs) != length(H.internal_organs) || length(installed_organs - H.internal_organs))
				return
			if(length(attached_limbs) != length(H.bodyparts) || length(attached_limbs - H.bodyparts))
				return
			if(ooze_reshape)
				reset_ooze_anatomy(H, organ_categories)
			reset_mirror_appearance(H, prefs)
			to_chat(H, span_notice("Your appearance has been reset to match your character preferences."))
			should_update = TRUE

		if("taur color", "taur markings color", "taur accent color")
			var/static/list/color_vars = list("taur color" = "taur_color",
				"taur markings color" = "taur_markings", "taur accent color" = "taur_tertiary")
			var/color_var = color_vars[chosen]
			var/new_color = color_pick_sanitized(H, "Choose your [chosen]", "Taur Colors", taur.vars[color_var])
			if(!new_color || QDELETED(session) || !session.is_valid(H))
				return
			taur.vars[color_var] = new_color
			should_update = TRUE

		if("hairstyle")
			var/obj/item/bodypart/original_head = guarded ? H.get_bodypart(BODY_ZONE_HEAD) : null
			var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
			var/list/valid_hairstyles = list()
			for(var/hair_type in hair_choice.sprite_accessories)
				var/datum/sprite_accessory/hair/head/hair = new hair_type()
				valid_hairstyles[hair.name] = hair_type

			var/new_style = input(H, "Choose your hairstyle", "Hair Styling") as null|anything in valid_hairstyles
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(guarded && head != original_head)
					return
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(guarded && current_hair)
						// Retain the existing hair feature and its entire palette.
						current_hair.accessory_type = valid_hairstyles[new_style]
						should_update = TRUE
						force_bodypart_update = TRUE
					else if(current_hair)
						var/datum/customizer_entry/hair/hair_entry = new()
						hair_entry.hair_color = current_hair.hair_color

						if(istype(current_hair, /datum/bodypart_feature/hair/head))
							hair_entry.natural_gradient = current_hair.natural_gradient
							hair_entry.natural_color = current_hair.natural_color
							if(hasvar(current_hair, "hair_dye_gradient"))
								hair_entry.dye_gradient = current_hair.hair_dye_gradient
							if(hasvar(current_hair, "hair_dye_color"))
								hair_entry.dye_color = current_hair.hair_dye_color

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(valid_hairstyles[new_style], hair_entry.hair_color, H)

						hair_choice.customize_feature(new_hair, H, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("hair color")
			var/new_hair_color = color_pick_sanitized(H, "Choose your hair color", "Hair Color", format_hex_color(H.hair_color))
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_hair_color)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)

					var/datum/customizer_entry/hair/hair_entry = new()
					hair_entry.hair_color = sanitize_hexcolor(new_hair_color, 6, TRUE)

					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						var/datum/bodypart_feature/hair/head/new_hair = new()

						new_hair.set_accessory_type(current_hair.accessory_type, null, H)

						hair_choice.customize_feature(new_hair, H, null, hair_entry)

						H.hair_color = hair_entry.hair_color
						H.dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)

						should_update = TRUE

		if("facial hair color")
			var/new_facial_hair_color = color_pick_sanitized(H, "Choose your facial hair color", "Facial Hair Color", format_hex_color(H.facial_hair_color))
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_facial_hair_color)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/facial/humanoid/facial_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/facial/humanoid)

					var/datum/customizer_entry/hair/facial/facial_entry = new()

					var/datum/bodypart_feature/hair/facial/current_facial = null
					for(var/datum/bodypart_feature/hair/facial/facial_feature in head.bodypart_features)
						current_facial = facial_feature
						break

					if(current_facial)
						facial_entry.hair_color = sanitize_hexcolor(new_facial_hair_color, 6, TRUE)
						facial_entry.accessory_type = current_facial.accessory_type

						var/datum/bodypart_feature/hair/facial/new_facial = new()
						new_facial.set_accessory_type(current_facial.accessory_type, null, H)
						facial_choice.customize_feature(new_facial, H, null, facial_entry)

						H.facial_hair_color = facial_entry.hair_color
						H.dna.update_ui_block(DNA_FACIAL_HAIR_COLOR_BLOCK)
						head.remove_bodypart_feature(current_facial)
						head.add_bodypart_feature(new_facial)
						should_update = TRUE

		if("eye color")
			session.watch_organ(ORGAN_SLOT_EYES)
			var/new_eye_color = color_pick_sanitized(H, "Choose your eye color", "Eye Color", H.eye_color)
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_eye_color)
				new_eye_color = sanitize_hexcolor(new_eye_color, 6, TRUE)
				var/obj/item/organ/eyes/eyes = H.getorganslot(ORGAN_SLOT_EYES)
				if(eyes)
					eyes.eye_color = new_eye_color
				H.eye_color = new_eye_color
				H.dna.features["eye_color"] = new_eye_color
				H.dna.update_ui_block(DNA_EYE_COLOR_BLOCK)
				should_update = TRUE

		if("skin color")
			var/new_color = color_pick_sanitized(H, "Choose your skin color", "Skin Color", H.skin_tone)
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_color)
				H.skin_tone = new_color
				should_update = TRUE

		if("mutant color")
			var/new_color = color_pick_sanitized(H, "Choose your mutant color", "Mutant Color", H.dna.features["mcolor"] || "#FFFFFF")
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_color)
				H.dna.features["mcolor"] = new_color
				should_update = TRUE

		if("mutant color 2")
			var/new_color = color_pick_sanitized(H, "Choose your mutant color 2", "Mutant Color 2", H.dna.features["mcolor2"] || "#FFFFFF")
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_color)
				H.dna.features["mcolor2"] = new_color
				should_update = TRUE

		if("mutant color 3")
			var/new_color = color_pick_sanitized(H, "Choose your mutant color 3", "Mutant Color 3", H.dna.features["mcolor3"] || "#FFFFFF")
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_color)
				H.dna.features["mcolor3"] = new_color
				should_update = TRUE

		if("natural gradient")
			var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
			var/list/valid_gradients = list()
			for(var/gradient_type in GLOB.hair_gradients)
				valid_gradients[gradient_type] = gradient_type

			var/new_style = input(H, "Choose your natural gradient", "Hair Gradient") as null|anything in valid_gradients
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						var/datum/customizer_entry/hair/hair_entry = new()
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = valid_gradients[new_style]
						hair_entry.natural_color = current_hair.natural_color
						hair_entry.dye_gradient = current_hair.hair_dye_gradient
						hair_entry.dye_color = current_hair.hair_dye_color
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, H)
						hair_choice.customize_feature(new_hair, H, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("natural gradient color")
			var/new_gradient_color = color_pick_sanitized(H, "Choose your natural gradient color", "Natural Gradient Color", format_hex_color(H.hair_color))
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_gradient_color)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)

					var/datum/customizer_entry/hair/hair_entry = new()

					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = current_hair.natural_gradient
						hair_entry.natural_color = sanitize_hexcolor(new_gradient_color, 6, TRUE)
						hair_entry.dye_gradient = current_hair.hair_dye_gradient
						hair_entry.dye_color = current_hair.hair_dye_color
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, H)
						hair_choice.customize_feature(new_hair, H, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("dye gradient")
			var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)
			var/list/valid_gradients = list()
			for(var/gradient_type in GLOB.hair_gradients)
				valid_gradients[gradient_type] = gradient_type

			var/new_style = input(H, "Choose your dye gradient", "Hair Gradient") as null|anything in valid_gradients
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						var/datum/customizer_entry/hair/hair_entry = new()
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = current_hair.natural_gradient
						hair_entry.natural_color = current_hair.natural_color
						hair_entry.dye_gradient = valid_gradients[new_style]
						hair_entry.dye_color = current_hair.hair_dye_color
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, H)
						hair_choice.customize_feature(new_hair, H, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("dye gradient color")
			var/new_gradient_color = color_pick_sanitized(H, "Choose your dye gradient color", "Dye Gradient Color", format_hex_color(H.hair_color))
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_gradient_color)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/customizer_choice/bodypart_feature/hair/head/humanoid/hair_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/head/humanoid)

					var/datum/customizer_entry/hair/hair_entry = new()

					var/datum/bodypart_feature/hair/head/current_hair = null
					for(var/datum/bodypart_feature/hair/head/hair_feature in head.bodypart_features)
						current_hair = hair_feature
						break

					if(current_hair)
						hair_entry.hair_color = current_hair.hair_color
						hair_entry.natural_gradient = current_hair.natural_gradient
						hair_entry.natural_color = current_hair.natural_color
						hair_entry.dye_gradient = current_hair.hair_dye_gradient
						hair_entry.dye_color = sanitize_hexcolor(new_gradient_color, 6, TRUE)
						hair_entry.accessory_type = current_hair.accessory_type

						var/datum/bodypart_feature/hair/head/new_hair = new()
						new_hair.set_accessory_type(current_hair.accessory_type, null, H)
						hair_choice.customize_feature(new_hair, H, null, hair_entry)

						head.remove_bodypart_feature(current_hair)
						head.add_bodypart_feature(new_hair)
						should_update = TRUE

		if("facial hairstyle")
			var/datum/customizer_choice/bodypart_feature/hair/facial/humanoid/facial_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/hair/facial/humanoid)
			var/list/valid_facial_hairstyles = list()
			for(var/facial_type in facial_choice.sprite_accessories)
				var/datum/sprite_accessory/hair/facial/facial = new facial_type()
				valid_facial_hairstyles[facial.name] = facial_type

			var/new_style = input(H, "Choose your facial hairstyle", "Hair Styling") as null|anything in valid_facial_hairstyles
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					var/datum/bodypart_feature/hair/facial/current_facial = null
					for(var/datum/bodypart_feature/hair/facial/facial_feature in head.bodypart_features)
						current_facial = facial_feature
						break

					if(current_facial)
						// Create a new facial hair entry with the SAME color as the current facial hair
						var/datum/customizer_entry/hair/facial/facial_entry = new()
						facial_entry.hair_color = current_facial.hair_color

						// Create the new facial hair with the new style but preserve color
						var/datum/bodypart_feature/hair/facial/new_facial = new()
						new_facial.set_accessory_type(valid_facial_hairstyles[new_style], facial_entry.hair_color, H)

						// Apply all the color data from the entry
						facial_choice.customize_feature(new_facial, H, null, facial_entry)

						head.remove_bodypart_feature(current_facial)
						head.add_bodypart_feature(new_facial)
						should_update = TRUE

		if("accessory")
			var/datum/customizer_choice/bodypart_feature/accessory/accessory_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/accessory)
			var/list/valid_accessories = list("none")
			for(var/accessory_type in accessory_choice.sprite_accessories)
				var/datum/sprite_accessory/accessory/acc = new accessory_type()
				valid_accessories[acc.name] = accessory_type

			var/new_style = input(H, "Choose your accessory", "Accessory Styling") as null|anything in valid_accessories
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					// Remove existing accessory if any
					for(var/datum/bodypart_feature/accessory/old_acc in head.bodypart_features)
						head.remove_bodypart_feature(old_acc)
						break

					// Add new accessory if not "none"
					if(new_style != "none")
						var/datum/bodypart_feature/accessory/accessory_feature = new()
						accessory_feature.set_accessory_type(valid_accessories[new_style], H.hair_color, H)
						head.add_bodypart_feature(accessory_feature)
					should_update = TRUE

		if("face detail")
			var/datum/customizer_choice/bodypart_feature/face_detail/face_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/face_detail)
			var/list/valid_details = list("none")
			for(var/detail_type in face_choice.sprite_accessories)
				var/datum/sprite_accessory/face_detail/detail = new detail_type()
				valid_details[detail.name] = detail_type

			var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
			if(!head)
				return
			var/new_detail = input(H, "Choose your face detail", "Face Detail") as null|anything in valid_details
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_detail)
				// Remove existing face detail if any
				for(var/datum/bodypart_feature/face_detail/old_detail in head.bodypart_features)
					head.remove_bodypart_feature(old_detail)
					break

				// Add new face detail if not "none"
				if(new_detail != "none")
					var/datum/bodypart_feature/face_detail/detail_feature = new()
					detail_feature.set_accessory_type(valid_details[new_detail], H.hair_color, H)
					head.add_bodypart_feature(detail_feature)
				should_update = TRUE

		if("pubes")
			var/list/valid_pubes = list("none")
			for(var/pubes_type in subtypesof(/datum/sprite_accessory/pubes))
				if(is_abstract(pubes_type))
					continue
				var/datum/sprite_accessory/pubes/pube_accessory = SPRITE_ACCESSORY(pubes_type)
				if(!pube_accessory)
					continue
				valid_pubes[pube_accessory.name] = pubes_type

			var/new_pubes = input(H, "Style your pubic hair", "Pube Styling") as null|anything in valid_pubes
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_pubes)
				if(chest == H.get_bodypart(BODY_ZONE_CHEST))
					var/datum/bodypart_feature/pubes/current_pubes
					for(var/datum/bodypart_feature/pubes/pubes_feature in chest.bodypart_features)
						current_pubes = pubes_feature
						break

					if(new_pubes == "none")
						if(current_pubes)
							chest.remove_bodypart_feature(current_pubes)
							should_update = TRUE
							force_bodypart_update = TRUE
					else if(current_pubes)
						current_pubes.set_accessory_type(valid_pubes[new_pubes], current_pubes.accessory_colors, H)
						should_update = TRUE
						force_bodypart_update = TRUE
					else
						var/default_material = BODY_HAIR_MATERIAL_HAIR
						var/datum/species/current_species = H.dna.species
						for(var/customizer_type as anything in current_species.customizers)
							if(!ispath(customizer_type, /datum/customizer/bodypart_feature/pubes))
								continue
							var/datum/customizer/bodypart_feature/pubes/pubes_customizer = CUSTOMIZER(customizer_type)
							if(pubes_customizer)
								default_material = pubes_customizer.default_material
							break
						var/datum/bodypart_feature/pubes/pubes_feature = new()
						pubes_feature.set_material(default_material)
						pubes_feature.set_accessory_type(valid_pubes[new_pubes], null, H)
						chest.add_bodypart_feature(pubes_feature)
						should_update = TRUE
						force_bodypart_update = TRUE

		if("pits")
			var/list/valid_pits = list("none")
			for(var/pits_type in subtypesof(/datum/sprite_accessory/pits))
				if(is_abstract(pits_type))
					continue
				var/datum/sprite_accessory/pits/pits_accessory = SPRITE_ACCESSORY(pits_type)
				if(!pits_accessory)
					continue
				valid_pits[pits_accessory.name] = pits_type

			var/new_pits = input(H, "Style your armpit hair", "Pithair Styling") as null|anything in valid_pits
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_pits)
				if(chest == H.get_bodypart(BODY_ZONE_CHEST))
					var/datum/bodypart_feature/pits/current_pits
					for(var/datum/bodypart_feature/pits/pits_feature in chest.bodypart_features)
						current_pits = pits_feature
						break

					if(new_pits == "none")
						if(current_pits)
							chest.remove_bodypart_feature(current_pits)
							should_update = TRUE
							force_bodypart_update = TRUE
					else if(current_pits)
						current_pits.set_accessory_type(valid_pits[new_pits], current_pits.accessory_colors, H)
						should_update = TRUE
						force_bodypart_update = TRUE
					else
						var/default_material = BODY_HAIR_MATERIAL_HAIR
						var/datum/species/current_species = H.dna.species
						for(var/customizer_type as anything in current_species.customizers)
							if(!ispath(customizer_type, /datum/customizer/bodypart_feature/pits))
								continue
							var/datum/customizer/bodypart_feature/pits/pits_customizer = CUSTOMIZER(customizer_type)
							if(pits_customizer)
								default_material = pits_customizer.default_material
							break
						var/datum/bodypart_feature/pits/pits_feature = new()
						pits_feature.set_material(default_material)
						pits_feature.set_accessory_type(valid_pits[new_pits], null, H)
						chest.add_bodypart_feature(pits_feature)
						should_update = TRUE
						force_bodypart_update = TRUE

		if("penis")
			var/list/valid_penis_types = list("none")
			for(var/choice_path in subtypesof(/datum/customizer_choice/organ/penis))
				var/datum/customizer_choice/organ/penis/choice = new choice_path()
				if(!choice?.organ_type)
					continue
				if(valid_penis_types[choice.name])
					continue
				var/accessory_type = null
				if(length(choice.sprite_accessories))
					accessory_type = choice.sprite_accessories[1]
				valid_penis_types[choice.name] = list(
					"organ_type" = choice.organ_type,
					"accessory_type" = accessory_type,
				)

			var/new_style = input(H, "Choose your penis type", "Penis Customization") as null|anything in valid_penis_types
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/penis/penis = H.getorganslot(ORGAN_SLOT_PENIS)
					if(penis)
						penis.Remove(H)
						qdel(penis)
						should_update = TRUE
				else
					var/list/selection = valid_penis_types[new_style]
					var/new_organ_type = selection?["organ_type"] || /obj/item/organ/penis
					var/new_accessory_type = selection?["accessory_type"]

					var/obj/item/organ/penis/old_penis = H.getorganslot(ORGAN_SLOT_PENIS)
					var/new_size = isnull(old_penis) ? DEFAULT_PENIS_SIZE : old_penis.penis_size
					var/new_functional = isnull(old_penis) ? TRUE : old_penis.functional
					var/new_colors = old_penis?.accessory_colors
					var/list/egg_settings = guarded ? old_penis?.egg_settings : null
					var/eggs_stored = old_penis?.eggs_stored
					var/next_egg_time = old_penis?.next_egg_time

					var/regrowing = ooze_reshape && !old_penis
					if(old_penis)
						old_penis.Remove(H)
						qdel(old_penis)

					var/obj/item/organ/penis/penis = new new_organ_type()
					if(regrowing)
						imprint_ooze_regrowth(H, penis)
					else
						penis.penis_size = new_size
						penis.functional = new_functional
					if(egg_settings)
						penis.eggs_stored = eggs_stored
						penis.set_egg_settings(egg_settings)
						penis.next_egg_time = next_egg_time
					if(new_accessory_type)
						penis.accessory_type = new_accessory_type
						var/datum/sprite_accessory/penis/style = SPRITE_ACCESSORY(new_accessory_type)
						if(penis.penis_taur_mode && !style.has_taur_artwork())
							penis.penis_taur_mode = FALSE
					if(new_colors)
						penis.accessory_colors = new_colors
					else if(!guarded)
						// Use build_colors_for_accessory to properly set colors from character
						penis.build_colors_for_accessory(null)
					penis.Insert(H, TRUE, FALSE)
					if(guarded)
						// Default palette resolution needs the installed organ's owner.
						penis.set_accessory_type(penis.accessory_type, new_colors)
					should_update = TRUE

		if("testicles")
			var/list/valid_testicle_types = list("none")
			for(var/testicle_path in subtypesof(/datum/sprite_accessory/testicles))
				var/datum/sprite_accessory/testicles/testicles = new testicle_path()
				valid_testicle_types[testicles.name] = testicle_path

			var/new_style = input(H, "Choose your testicles type", "Testicles Customization") as null|anything in valid_testicle_types
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/testicles/testicles = H.getorganslot(ORGAN_SLOT_TESTICLES)
					if(testicles)
						testicles.Remove(H)
						qdel(testicles)
						should_update = TRUE
				else
					var/obj/item/organ/testicles/testicles = H.getorganslot(ORGAN_SLOT_TESTICLES)
					if(!testicles || (ooze_reshape && istype(testicles, /obj/item/organ/testicles/internal)))
						var/obj/item/organ/testicles/external = new()
						if(testicles)
							external.ball_size = testicles.ball_size
							external.virility = testicles.virility
							external.load_color = testicles.load_color
						else if(ooze_reshape)
							imprint_ooze_regrowth(H, external)
						external.Insert(H, TRUE, FALSE)
						testicles = external
					if(guarded)
						testicles.set_accessory_type(valid_testicle_types[new_style], testicles.accessory_colors)
					else
						testicles.accessory_type = valid_testicle_types[new_style]
						// Use build_colors_for_accessory to properly set colors from character
						testicles.build_colors_for_accessory(null)
					should_update = TRUE

		if("breasts")
			var/list/valid_breast_types = list("none")
			for(var/breast_path in subtypesof(/datum/sprite_accessory/breasts))
				if(is_abstract(breast_path))
					continue
				var/datum/sprite_accessory/breasts/breasts = SPRITE_ACCESSORY(breast_path)
				valid_breast_types[breasts.name] = breast_path

			var/new_style = input(H, "Choose your breast type", "Breast Customization") as null|anything in valid_breast_types
			if(QDELETED(session) || !session.is_valid(H))
				return

			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/breasts/breasts = H.getorganslot(ORGAN_SLOT_BREASTS)
					if(breasts)
						breasts.Remove(H)
						qdel(breasts)
						should_update = TRUE
				else
					var/obj/item/organ/breasts/breasts = H.getorganslot(ORGAN_SLOT_BREASTS)
					if(!breasts)
						breasts = new()
						if(ooze_reshape)
							imprint_ooze_regrowth(H, breasts)
						breasts.Insert(H, TRUE, FALSE)

					if(guarded)
						breasts.set_accessory_type(valid_breast_types[new_style], breasts.accessory_colors)
					else
						breasts.accessory_type = valid_breast_types[new_style]
						// Use build_colors_for_accessory to properly set colors from character
						breasts.build_colors_for_accessory(null)
					var/datum/sprite_accessory/breasts/style = SPRITE_ACCESSORY(breasts.accessory_type)
					if(breasts.breast_size > MAX_STANDARD_BREASTS_SIZE && breasts.breast_size > style.max_size)
						breasts.set_breast_size(style.max_size)
					should_update = TRUE

		if("vagina")
			var/list/valid_vagina_types = list("none")
			for(var/vagina_path in subtypesof(/datum/sprite_accessory/vagina))
				var/datum/sprite_accessory/vagina/vagina = new vagina_path()
				valid_vagina_types[vagina.name] = vagina_path

			var/new_style = input(H, "Choose your vagina type", "Vagina Customization") as null|anything in valid_vagina_types
			if(QDELETED(session) || !session.is_valid(H))
				return

			if(new_style)
				if(new_style == "none")
					var/obj/item/organ/vagina/vagina = H.getorganslot(ORGAN_SLOT_VAGINA)
					if(vagina)
						vagina.Remove(H)
						qdel(vagina)
						should_update = TRUE
				else
					var/obj/item/organ/vagina/vagina = H.getorganslot(ORGAN_SLOT_VAGINA)
					if(!vagina)
						vagina = new()
						if(ooze_reshape)
							imprint_ooze_regrowth(H, vagina)
						vagina.Insert(H, TRUE, FALSE)
					if(guarded)
						vagina.set_accessory_type(valid_vagina_types[new_style], vagina.accessory_colors)
					else
						vagina.accessory_type = valid_vagina_types[new_style]
						// Use build_colors_for_accessory to properly set colors from character
						vagina.build_colors_for_accessory(null)
					should_update = TRUE

		if("breast size")
			var/obj/item/organ/breasts/breasts = H.getorganslot(ORGAN_SLOT_BREASTS)
			if(!breasts)
				return
			var/accessory_type = breasts.accessory_type
			var/list/sizes = get_breast_size_options(accessory_type)
			var/new_size = input(H, "Choose your breast size", "Breast Size", find_key_by_value(sizes, breasts.breast_size)) as null|anything in sizes
			if(QDELETED(session) || !session.is_valid(H))
				return
			if((new_size in sizes) && H.getorganslot(ORGAN_SLOT_BREASTS) == breasts && breasts.accessory_type == accessory_type)
				breasts.set_breast_size(sizes[new_size])
				should_update = TRUE

		if("penis size")
			var/new_size = input(H, "Choose your penis size", "Penis Size") as null|anything in GLOB.named_penis_sizes
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_size)
				var/obj/item/organ/penis/penis = H.getorganslot(ORGAN_SLOT_PENIS)
				if(penis)
					penis.penis_size = GLOB.named_penis_sizes[new_size]
					should_update = TRUE

		if("testicle size")
			var/list/testicle_sizes = list("small", "average", "large")
			var/new_size = input(H, "Choose your testicle size", "Testicle Size") as null|anything in testicle_sizes
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_size)
				var/obj/item/organ/testicles/testicles = H.getorganslot(ORGAN_SLOT_TESTICLES)
				if(testicles)
					var/size_num
					switch(new_size)
						if("small")
							size_num = 1
						if("average")
							size_num = 2
						if("large")
							size_num = 3

					testicles.ball_size = size_num
					should_update = TRUE

		if("crest")
			var/datum/customizer_choice/bodypart_feature/crest/crest_choice = CUSTOMIZER_CHOICE(/datum/customizer_choice/bodypart_feature/crest)
			var/list/valid_crests = list("none")
			for(var/crest_type in crest_choice.sprite_accessories)
				var/datum/sprite_accessory/crests/crest = new crest_type()
				valid_crests[crest.name] = crest_type

			var/new_style = input(H, "Choose your crest", "Crest Styling") as null|anything in valid_crests
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(new_style)
				var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
				if(head && head.bodypart_features)
					// Remove existing crest if any
					for(var/datum/bodypart_feature/crest/old_crest in head.bodypart_features)
						head.remove_bodypart_feature(old_crest)
						break

					// Add new crest if not "none"
					if(new_style != "none")
						var/datum/bodypart_feature/crest/crest_feature = new()
						crest_feature.set_accessory_type(valid_crests[new_style], H.hair_color, H)
						head.add_bodypart_feature(crest_feature)
					should_update = TRUE

		if("descriptors")
			// Build list of descriptor categories
			var/list/descriptor_categories = list()
			for(var/choice_type in H.dna.species.descriptor_choices)
				if(is_abstract(choice_type))
					continue
				var/datum/descriptor_choice/choice = DESCRIPTOR_CHOICE(choice_type)
				descriptor_categories[choice.name] = choice_type
			
			var/chosen_category = input(H, "Which descriptor category?", "Descriptor Category") as null|anything in descriptor_categories
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(!chosen_category)
				return
			
			var/datum/descriptor_choice/chosen_choice = DESCRIPTOR_CHOICE(descriptor_categories[chosen_category])
			if(!chosen_choice)
				return
			
			// Build list of available descriptors in this category
			var/list/descriptor_options = list()
			for(var/desc_type in chosen_choice.descriptors)
				var/datum/mob_descriptor/desc = MOB_DESCRIPTOR(desc_type)
				descriptor_options[desc.name] = desc_type
			
			var/chosen_descriptor_name = input(H, "Choose your [chosen_category]", "[chosen_category] Selection") as null|anything in descriptor_options
			if(QDELETED(session) || !session.is_valid(H))
				return
			if(!chosen_descriptor_name)
				return
			
			var/new_descriptor_type = descriptor_options[chosen_descriptor_name]
			
			set_mirror_descriptor(H, new_descriptor_type)
			to_chat(H, span_notice("Your [chosen_category] has been changed to [chosen_descriptor_name]."))


	if(should_update)
		H.rebuild_obscured_flags()
		H.update_body(force_bodypart_update || !guarded)
		if((guarded || (ooze_reshape && chosen == "reset appearance")) && H.sexcon)
			H.sexcon.update_erect_state()

/proc/instant_transform_organ_color(mob/living/carbon/human/human, datum/instant_transform_session/session, choice, channel)
	var/obj/item/organ/organ = session.expected_organ
	if(!organ)
		to_chat(human, span_warning("There is nothing to recolor there."))
		return
	var/datum/sprite_accessory/accessory = SPRITE_ACCESSORY(organ.accessory_type)
	if(!accessory || accessory.color_disabled || channel > accessory.color_keys)
		return
	var/current_palette = accessory.validate_color_keys_for_owner(human, organ.accessory_colors)
	var/list/colors = color_string_to_list(current_palette)
	var/new_color = color_pick_sanitized(human, "Choose your [choice]", capitalize(choice), colors[channel])
	if(!new_color || QDELETED(session) || !session.is_valid(human))
		return
	colors[channel] = sanitize_hexcolor(new_color, 6, TRUE)
	organ.set_accessory_type(organ.accessory_type, color_list_to_string(colors))
	human.update_body(TRUE)

/// Limit style changes to artwork supported by the existing organ and body form.
/proc/mirror_style_fits(obj/item/organ/organ, datum/customizer_choice/organ/choice, datum/sprite_accessory/style)
	if(!style || !istype(choice) || choice.organ_type != organ.type || choice.organ_slot != organ.slot)
		return FALSE
	if(istype(organ, /obj/item/organ/breasts))
		var/obj/item/organ/breasts/breasts = organ
		var/datum/sprite_accessory/breasts/breast_style = style
		return istype(breast_style) && (breasts.is_pecs() == ispath(style.type, /datum/sprite_accessory/breasts/pecs)) && breasts.breast_size <= max(breast_style.max_size, MAX_STANDARD_BREASTS_SIZE)
	if(istype(organ, /obj/item/organ/penis))
		var/obj/item/organ/penis/penis = organ
		var/datum/customizer_choice/organ/penis/penis_choice = choice
		var/datum/sprite_accessory/penis/penis_style = style
		return istype(penis_choice) && istype(penis_style) && penis.penis_size >= penis_choice.min_penis_size && (!penis.penis_taur_mode || penis_style.has_taur_artwork())
	return TRUE

/proc/get_mirror_organ_styles(mob/living/carbon/human/H, obj/item/organ/organ)
	var/list/styles = list()
	var/list/customizer_types = H.dna.species.customizers
	var/obj/item/organ/penis/penis = organ
	if(istype(penis) && penis.penis_taur_mode)
		customizer_types = list(/datum/customizer/organ/penis/anthro)
	for(var/customizer_type in customizer_types)
		var/datum/customizer/customizer = CUSTOMIZER(customizer_type)
		if(!customizer || customizer.get_shared_organ_slot() != organ.slot)
			continue
		for(var/choice_type in customizer.customizer_choices)
			var/datum/customizer_choice/organ/choice = CUSTOMIZER_CHOICE(choice_type)
			if(!istype(choice) || choice.organ_type != organ.type)
				continue
			for(var/style_type in choice.sprite_accessories)
				var/datum/sprite_accessory/style = SPRITE_ACCESSORY(style_type)
				if(mirror_style_fits(organ, choice, style))
					styles[style.name] = style_type
	return styles

/// Each optional feature pairs the organ to grow with its available sprite family.
/proc/ooze_feature_types(slot)
	var/static/list/features = list(
		ORGAN_SLOT_ANTENNAS = list(/obj/item/organ/antennas, /datum/sprite_accessory/antenna),
		ORGAN_SLOT_BACK_FEATURE = list(/obj/item/organ/back_feature, /datum/sprite_accessory/back_feature),
		ORGAN_SLOT_EARS = list(/obj/item/organ/ears, /datum/sprite_accessory/ears),
		ORGAN_SLOT_FRILLS = list(/obj/item/organ/frills, /datum/sprite_accessory/frills),
		ORGAN_SLOT_HEAD_FEATURE = list(/obj/item/organ/head_feature, /datum/sprite_accessory/head_feature),
		ORGAN_SLOT_HORNS = list(/obj/item/organ/horns, /datum/sprite_accessory/horns),
		ORGAN_SLOT_NECK_FEATURE = list(/obj/item/organ/neck_feature, /datum/sprite_accessory/neck_feature),
		ORGAN_SLOT_SNOUT = list(/obj/item/organ/snout, /datum/sprite_accessory/snout),
		ORGAN_SLOT_TAIL = list(/obj/item/organ/tail/anthro, /datum/sprite_accessory/tail),
		ORGAN_SLOT_TAIL_FEATURE = list(/obj/item/organ/tail_feature, /datum/sprite_accessory/tail_feature),
	)
	return features[slot]

/proc/clear_ooze_feature(mob/living/carbon/human/H, obj/item/organ/organ)
	if(!organ)
		return
	if(organ.slot == ORGAN_SLOT_EARS)
		organ.set_accessory_type(null, null)
		return
	organ.Remove(H, TRUE)
	qdel(organ)

/// Regrowth should not silently discard the character's saved functional settings.
/proc/imprint_ooze_regrowth(mob/living/carbon/human/H, obj/item/organ/organ)
	var/datum/organ_dna/saved = H.dna.organ_dna[organ.slot]
	if(saved?.can_create_organ())
		saved.imprint_organ(organ)

/// Use the original organ DNA, never regenerate the whole body or reset live organ state.
/proc/reset_ooze_anatomy(mob/living/carbon/human/H, list/categories)
	for(var/category in categories)
		var/slot = categories[category]
		if(!ooze_feature_types(slot) && !(slot in list(ORGAN_SLOT_PENIS, ORGAN_SLOT_TESTICLES, ORGAN_SLOT_BREASTS, ORGAN_SLOT_VAGINA)))
			continue
		var/obj/item/organ/current = H.getorganslot(slot)
		var/datum/organ_dna/saved = H.dna.organ_dna[slot]
		if(istype(current, /obj/item/organ/tail/manticore) || ispath(saved?.organ_type, /obj/item/organ/tail/manticore))
			continue
		if(!saved?.can_create_organ())
			clear_ooze_feature(H, current)
			continue
		if(!current || (current.type != saved.organ_type && slot != ORGAN_SLOT_EARS))
			var/obj/item/organ/restored = saved.create_organ()
			if(current && restored.egg_settings && current.egg_settings)
				restored.eggs_stored = min(current.eggs_stored, restored.egg_settings["clutch"])
				restored.next_egg_time = current.next_egg_time
			restored.Insert(H, TRUE, FALSE)
			continue
		current.set_accessory_type(saved.accessory_type, saved.accessory_colors)
		switch(slot)
			if(ORGAN_SLOT_PENIS)
				var/obj/item/organ/penis/pintle = current
				var/datum/organ_dna/penis/original = saved
				pintle.penis_size = original.penis_size
				pintle.sheath_type = original.sheath_type
				pintle.penis_taur_mode = original.penis_taur_mode
			if(ORGAN_SLOT_BREASTS)
				var/obj/item/organ/breasts/chest = current
				var/datum/organ_dna/breasts/original = saved
				chest.set_breast_size(original.breast_size)
			if(ORGAN_SLOT_TESTICLES)
				var/obj/item/organ/testicles/testicles = current
				var/datum/organ_dna/testicles/original = saved
				testicles.ball_size = original.ball_size

/proc/edit_mirror_organ_appearance(mob/living/carbon/human/H, datum/instant_transform_session/session, slot, title, list/feature)
	session.watch_organ(slot)
	var/obj/item/organ/organ = session.expected_organ
	if(!organ && !feature)
		return
	var/original_style = organ?.accessory_type
	var/datum/sprite_accessory/style = SPRITE_ACCESSORY(original_style)
	var/list/styles
	if(feature)
		styles = list("none")
		var/datum/customizer_choice/organ/tail/maw = CUSTOMIZER_CHOICE(/datum/customizer_choice/organ/tail/manticore)
		for(var/path in subtypesof(feature[2]))
			if(is_abstract(path) || (slot == ORGAN_SLOT_TAIL && (path in maw.sprite_accessories)))
				continue
			var/datum/sprite_accessory/option = SPRITE_ACCESSORY(path)
			if(option?.name)
				styles[option.name] = path
	else
		styles = get_mirror_organ_styles(H, organ)
	var/list/choices = list()
	if(length(styles))
		choices += "Style"
	var/max_colors = 0
	if(style && !style.color_disabled)
		max_colors = style.color_keys + !!style.optional_color_icon
	for(var/channel in 1 to max_colors)
		choices += "Color [channel]"
	if(!length(choices))
		to_chat(H, span_notice("There are no compatible appearance options for this feature."))
		return
	var/choice = "Style"
	if(organ)
		choice = input(H, "Change what?", title) as null|anything in choices
	if(!choice || QDELETED(session) || !session.is_valid(H) || organ?.accessory_type != original_style)
		return
	if(choice == "Style")
		var/selection = input(H, "Choose a style.", title) as null|anything in styles
		if(!selection || QDELETED(session) || !session.is_valid(H) || organ?.accessory_type != original_style)
			return
		if(feature && selection == "none")
			clear_ooze_feature(H, organ)
		else
			if(!organ)
				var/organ_type = feature[1]
				organ = new organ_type()
				organ.Insert(H, TRUE, FALSE)
			organ.set_accessory_type(styles[selection], organ.accessory_colors)
	else
		var/channel = choices.Find(choice) - ("Style" in choices)
		var/list/colors = color_string_to_list(style.validate_color_keys_for_owner(H, organ.accessory_colors))
		if(style.optional_color_icon && channel == max_colors && channel == length(colors) + 1)
			colors += "#FFFFFF"
		if(channel < 1 || channel > length(colors))
			return
		var/new_color = color_pick_sanitized(H, "Choose a color.", title, colors[channel])
		if(!new_color || QDELETED(session) || !session.is_valid(H) || organ?.accessory_type != original_style)
			return
		colors[channel] = sanitize_hexcolor(new_color, 6, TRUE)
		organ.set_accessory_type(original_style, color_list_to_string(colors))
	H.update_body(TRUE)

/proc/can_reset_mirror_appearance(mob/living/carbon/human/H, datum/preferences/prefs)
	return prefs && H.client?.prefs == prefs && H.roleplay_ad_form == GALLERY_FORM_CHARACTER && H.roleplay_ad_owner == H.client.ckey && H.roleplay_ad_slot == prefs.default_slot && H.dna.species.type == prefs.pref_species?.type

/proc/reset_mirror_appearance(mob/living/carbon/human/H, datum/preferences/prefs)
	H.skin_tone = prefs.skin_tone
	H.hair_color = prefs.hair_color
	H.facial_hair_color = prefs.facial_hair_color
	H.eye_color = prefs.eye_color
	H.dna.features["mcolor"] = prefs.features["mcolor"]
	H.dna.features["mcolor2"] = prefs.features["mcolor2"]
	H.dna.features["mcolor3"] = prefs.features["mcolor3"]
	H.dna.features["eye_color"] = prefs.eye_color
	H.dna.update_ui_block(DNA_HAIR_COLOR_BLOCK)
	H.dna.update_ui_block(DNA_FACIAL_HAIR_COLOR_BLOCK)
	H.dna.update_ui_block(DNA_EYE_COLOR_BLOCK)
	var/obj/item/organ/eyes/eyes = H.getorganslot(ORGAN_SLOT_EYES)
	if(eyes)
		eyes.eye_color = prefs.eye_color

	var/list/active_entries = prefs.get_active_customizer_entries()
	for(var/datum/customizer_entry/entry as anything in (prefs.customizer_entries - active_entries) + active_entries)
		var/datum/customizer_choice/choice = CUSTOMIZER_CHOICE(entry.customizer_choice_type)
		if(istype(choice, /datum/customizer_choice/organ) && (entry in active_entries))
			var/datum/customizer_choice/organ/organ_choice = choice
			var/obj/item/organ/organ = H.getorganslot(organ_choice.organ_slot)
			var/datum/sprite_accessory/style = SPRITE_ACCESSORY(entry.accessory_type)
			if(organ && mirror_style_fits(organ, organ_choice, style))
				var/colors = organ_choice.allows_accessory_color_customization ? entry.accessory_colors : null
				organ.set_accessory_type(entry.accessory_type, colors)
		else if(istype(choice, /datum/customizer_choice/bodypart_feature))
			// These choices edit overlays on existing body parts. Other customizer subclasses can change gameplay.
			var/datum/customizer_choice/bodypart_feature/feature_choice = choice
			var/datum/bodypart_feature/feature_type = feature_choice.feature_type
			if(!ispath(feature_type, /datum/bodypart_feature/hair) && !ispath(feature_type, /datum/bodypart_feature/crest) && !ispath(feature_type, /datum/bodypart_feature/face_detail) && !ispath(feature_type, /datum/bodypart_feature/accessory) && !ispath(feature_type, /datum/bodypart_feature/pubes) && !ispath(feature_type, /datum/bodypart_feature/pits))
				continue
			var/obj/item/bodypart/part = H.get_bodypart(initial(feature_type.body_zone))
			if(!part)
				continue
			if(entry in active_entries)
				feature_choice.apply_customizer_to_character(H, prefs, entry)
			else if(entry.disabled)
				var/datum/bodypart_feature/feature = locate(feature_type) in part.bodypart_features
				if(feature)
					part.remove_bodypart_feature(feature)

	var/obj/item/bodypart/taur/taur = H.get_taur_tail()
	if(taur?.has_taur_color && taur.type == prefs.taur_type)
		taur.taur_color = "#[prefs.taur_color]"
		taur.taur_markings = "#[prefs.taur_markings]"
		taur.taur_tertiary = "#[prefs.taur_tertiary]"
	for(var/choice_type in H.dna.species.descriptor_choices)
		var/datum/descriptor_entry/entry = prefs.get_descriptor_entry_for_choice(choice_type)
		if(entry?.descriptor_type)
			set_mirror_descriptor(H, entry.descriptor_type)

/proc/set_mirror_descriptor(mob/living/carbon/human/H, descriptor_type)
	var/datum/mob_descriptor/new_descriptor = MOB_DESCRIPTOR(descriptor_type)
	if(!new_descriptor || (descriptor_type in H.mob_descriptors))
		return
	for(var/old_type in H.mob_descriptors)
		var/datum/mob_descriptor/old_descriptor = MOB_DESCRIPTOR(old_type)
		if(old_descriptor?.slot == new_descriptor.slot)
			H.remove_mob_descriptor(old_type)
			break
	H.add_mob_descriptor(descriptor_type)
