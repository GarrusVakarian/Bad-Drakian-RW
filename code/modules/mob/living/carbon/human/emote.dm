/datum/emote/living/carbon/human
	mob_type_allowed_typecache = list(/mob/living/carbon/human)

/datum/emote/living/carbon/human/cry
	key = "cry"
	key_third_person = "cries"
	message = "cries."
	emote_type = EMOTE_AUDIBLE
	needs_emotion = TRUE

/mob/living/carbon/human/verb/emote_cry()
	set name = "Cry"
	set category = "Noises"

	emote("cry", intentional = TRUE)

/datum/emote/living/carbon/human/cry/can_run_emote(mob/living/user, status_check = TRUE , intentional)
	. = ..()
	if(. && iscarbon(user))
		var/mob/living/carbon/C = user
		if(C.silent || !C.can_speak())
			message = "makes a noise. Tears stream down their face."


/datum/emote/living/carbon/human/sexmoanlight
	key = "sexmoanlight"
	cross_z_audible = FALSE // Read only when typed. emote_erp's classes never cross a floor
	emote_type = EMOTE_AUDIBLE
	nomsg = TRUE
	needs_emotion = TRUE

/datum/emote/living/carbon/human/sexmoanlight/can_run_emote(mob/living/user, status_check = TRUE , intentional)
	. = ..()
	if(. && iscarbon(user))
		var/mob/living/carbon/C = user
		if(C.silent || !C.can_speak())
			message = "makes a noise."

/datum/emote/living/carbon/human/sexmoanhvy
	key = "sexmoanhvy"
	cross_z_audible = FALSE // Read only when typed. emote_erp's classes never cross a floor
	emote_type = EMOTE_AUDIBLE
	nomsg = TRUE
	needs_emotion = TRUE

/datum/emote/living/carbon/human/sexmoanhvy/can_run_emote(mob/living/user, status_check = TRUE , intentional)
	. = ..()
	if(. && iscarbon(user))
		var/mob/living/carbon/C = user
		if(C.silent || !C.can_speak())
			message = "makes a noise."

/datum/emote/living/carbon/human/eyebrow
	key = "eyebrow"
	message = "raises an eyebrow."
	emote_type = EMOTE_VISIBLE

/mob/living/carbon/human/verb/emote_eyebrow()
	set name = "Raise Eyebrow"
	set category = "Emotes"

	emote("eyebrow", intentional = TRUE)

/datum/emote/living/carbon/human/psst
	key = "psst"
	key_third_person = "pssts"
	emote_type = EMOTE_AUDIBLE
	nomsg = TRUE

/mob/living/carbon/human/verb/emote_psst()
	set name = "Psst"
	set category = "Noises"

	emote("psst", intentional = TRUE)

/datum/emote/living/carbon/human/grumble
	key = "grumble"
	key_third_person = "grumbles"
	message = "grumbles."
	message_muffled = "makes a grumbling noise."
	emote_type = EMOTE_AUDIBLE

/mob/living/carbon/human/verb/emote_grumble()
	set name = "Grumble"
	set category = "Noises"

	emote("grumble", intentional = TRUE)

/datum/emote/living/carbon/human/handshake
	key = "handshake"
	message = "shakes their own hands."
	message_param = "shakes hands with %t."
	restraint_check = TRUE
	emote_type = EMOTE_AUDIBLE
	requires_picker_target = TRUE

/mob/living/carbon/human/verb/emote_handshake()
	set name = "Handshake"
	set category = "Emotes"

	emote("handshake", intentional = TRUE, targetted = TRUE)

/datum/emote/living/carbon/human/pale
	key = "pale"
	message = "goes pale for a second."

/mob/living/carbon/human/verb/emote_pale()
	set name = "Pale"
	set category = "Emotes"

	emote("pale", intentional = TRUE)

/datum/emote/living/carbon/human/raise
	key = "raise"
	key_third_person = "raises"
	message = "raises a hand."
	restraint_check = TRUE

/mob/living/carbon/human/verb/emote_raise()
	set name = "Raise Hand"
	set category = "Emotes"

	emote("raise", intentional = TRUE)

/datum/emote/living/carbon/human/salute
	key = "salute"
	key_third_person = "salutes"
	message = "salutes."
	message_param = "salutes to %t."
	restraint_check = TRUE

/datum/emote/living/carbon/human/shrug
	key = "shrug"
	key_third_person = "shrugs"
	message = "shrugs."

/mob/living/carbon/human/verb/emote_shrug()
	set name = "Shrug"
	set category = "Emotes"

	emote("shrug", intentional = TRUE)

/datum/emote/living/carbon/human/wag
	key = "wag"

/mob/living/carbon/human/verb/emote_wag()
	set name = "Wag"
	set category = "Emotes"

	emote("wag")

/datum/emote/living/carbon/human/wag/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/human/H = user
	if(!H.dna.species.is_wagging_tail(H))
		H.visible_message(span_biginfo("<span style='color:#[H.voice_color];text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'><b>[H]</b></span><span style='color: #c9c1ba;text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'> wags [H.p_their()] tail.</span>"), runechat_message = "wags [H.p_their()] tail")
		H.dna.species.start_wagging_tail(H)
	else
		H.visible_message(span_biginfo("<span style='color:#[H.voice_color];text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'><b>[H]</b></span></span><span style='color: #c9c1ba;text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'> stops wagging [H.p_their()] tail.</span>"), runechat_message = "stops wagging [H.p_their()] tail")
		H.dna.species.stop_wagging_tail(H)

/datum/emote/living/carbon/human/wag/can_run_emote(mob/user, status_check = TRUE , intentional)
	if(!..())
		return FALSE
	var/mob/living/carbon/human/H = user
	return H.dna && H.dna.species && H.dna.species.can_wag_tail(user)

/datum/emote/living/carbon/human/wag/select_message_type(mob/user, intentional)
	. = ..()
	var/mob/living/carbon/human/H = user
	if(H.dna.species.is_wagging_tail(H))
		. = null

/mob/living/carbon/human/proc/update_wing_verbs()
	if(!client)
		return
	var/static/list/wing_verbs = list(
		/mob/living/carbon/human/proc/emote_wing,
		/mob/living/carbon/human/proc/emote_flap,
		/mob/living/carbon/human/proc/emote_aflap,
	)
	var/spread = /mob/living/carbon/human/proc/emote_fwing
	if(getorganslot(ORGAN_SLOT_WINGS))
		if(!(/mob/living/carbon/human/proc/emote_wing in verbs))
			add_verb(src, wing_verbs)
	else if(/mob/living/carbon/human/proc/emote_wing in verbs)
		remove_verb(src, wing_verbs)
	if(can_hold_wings_open())
		if(!(spread in verbs))
			add_verb(src, spread)
	else if(spread in verbs)
		remove_verb(src, spread)

/mob/living/carbon/human/proc/emote_wing()
	set name = "Wing"
	set category = "Emotes"

	if(getorganslot(ORGAN_SLOT_WINGS))
		emote("wing", intentional = TRUE)

/mob/living/carbon/human/proc/emote_flap()
	set name = "Flap"
	set category = "Emotes"

	if(getorganslot(ORGAN_SLOT_WINGS))
		emote("flap", intentional = TRUE)

/mob/living/carbon/human/proc/emote_aflap()
	set name = "Angry Flap"
	set category = "Emotes"

	if(getorganslot(ORGAN_SLOT_WINGS))
		emote("aflap", intentional = TRUE)

/mob/living/carbon/human/proc/emote_fwing()
	set name = "Spread Wings"
	set category = "Emotes"

	emote("fwing", intentional = TRUE)

/datum/emote/living/carbon/human/wing
	key = "wing"
	key_third_person = "wings"
	message = "flaps their wings."

/datum/emote/living/carbon/human/wing/can_run_emote(mob/user, status_check = TRUE, intentional)
	if(!..())
		return FALSE
	if(!ishuman(user))
		return FALSE
	// Allow even if they can't toggle (they'll just flap)
	return TRUE

/datum/emote/living/carbon/human/wing/run_emote(mob/user, params, type_override, intentional)
	if(!can_run_emote(user, intentional = intentional))
		return FALSE
	var/mob/living/carbon/human/H = user
	var/datum/species/S = H.dna?.species
	if(!S)
		return ..()
	if(H.wings_held_open)
		H.set_wings_held_open(FALSE)
		message = "folds their wings closed."
		return ..()
	if(S.can_toggle_wings(H))
		var/now_open = S.toggle_wings(H)
		if(now_open)
			message = "spreads their wings wide."
		else
			message = "folds their wings closed."
		return ..()

	if(!H.wings_force_open)
		H.wings_force_open = TRUE
		message = "spreads their wings wide."
	else
		H.wings_force_open = FALSE
		message = "folds their wings closed."
	H.update_body_parts(TRUE)
	return ..()

/mob/living/carbon/human/var/tmp/wings_force_open

/datum/emote/living/carbon/human/fwing
	key = "fwing"
	message = "spreads their wings wide."
	use_params_for_runechat = TRUE

/datum/emote/living/carbon/human/fwing/can_run_emote(mob/user, status_check = TRUE, intentional)
	if(!..() || !ishuman(user))
		return FALSE
	var/mob/living/carbon/human/H = user
	return H.can_hold_wings_open()

/datum/emote/living/carbon/human/fwing/run_emote(mob/user, params, type_override, intentional)
	if(!can_run_emote(user, intentional = intentional))
		return FALSE
	var/mob/living/carbon/human/H = user
	H.set_wings_held_open(!H.wings_held_open)
	message = H.wings_held_open ? "spreads their wings wide." : "folds their wings closed."
	return ..()

/mob/living/carbon/human
	/// Cosmetic wing pose that persists through movement until toggled or damaged.
	var/tmp/wings_held_open = FALSE
	var/tmp/held_wing_damage = 0

/mob/living/carbon/human/proc/can_hold_wings_open()
	var/obj/item/organ/wings/W = getorganslot(ORGAN_SLOT_WINGS)
	if(!W)
		return FALSE
	var/datum/sprite_accessory/wings/accessory = SPRITE_ACCESSORY(W.accessory_type)
	return istype(accessory) && accessory.can_open

/mob/living/carbon/human/proc/get_wing_pose_damage()
	return getBruteLoss() + getFireLoss() + getToxLoss() + getOxyLoss() + getCloneLoss()

/mob/living/carbon/human/proc/set_wings_held_open(open)
	if(open && !can_hold_wings_open())
		return FALSE
	wings_held_open = open
	wings_force_open = open
	held_wing_damage = open ? get_wing_pose_damage() : 0
	var/obj/item/organ/wings/W = getorganslot(ORGAN_SLOT_WINGS)
	if(W)
		W.is_open = open
	update_body_parts(TRUE)
	return TRUE

/mob/living/carbon/human/proc/OpenWings()
	var/obj/item/organ/wings/W = getorganslot(ORGAN_SLOT_WINGS)
	if(W && W.can_open && !W.is_open)
		W.is_open = TRUE
		update_body_parts(TRUE)

/mob/living/carbon/human/proc/CloseWings()
	if(wings_held_open)
		set_wings_held_open(FALSE)
		return
	var/obj/item/organ/wings/W = getorganslot(ORGAN_SLOT_WINGS)
	if(W && W.can_open && W.is_open)
		W.is_open = FALSE
		update_body_parts(TRUE)

// FEEL EMOTE VERB
/mob/living/carbon/human/verb/emote_feel()
	set name = "Feel (Desire/Dread)"
	set category = "Emotes"

	var/list/options = list("Desire", "Dread")
	var/choice = input(src, "What feeling do you want to express?", "Feel") as null|anything in options
	if(!choice) return

	var/list/degrees = list("mild", "moderate", "strong")
	var/degree = input(src, "Select degree:", "Degree") as null|anything in degrees
	if(!degree) return

	if(choice == "Desire")
		var/desire = input(src, "What is the desire?", "Desire") as null|text
		if(isnull(desire)) return
		var/message = "You [degree == "mild" ? "slightly" : degree == "moderate" ? "moderately" : "strongly"] want to help [src.real_name] fulfil their wish to [desire]"
		if(!length(message) || copytext(message, length(message)) != ".")
			message += "."
		for(var/mob/living/carbon/human/H in viewers(src, null))
			if(HAS_TRAIT(H, TRAIT_EMPATH))
				to_chat(H, "<span style='color: white; font-style: italic; text-shadow: 0 0 6px #fff, 0 0 12px #fff;'>[message]</span>")
		to_chat(src, "You desire [desire].")
		return

	if(choice == "Dread")
		var/dread = input(src, "What are you dreading?", "Dread") as null|text
		if(isnull(dread)) return
		var/message = "You feel [degree]ly negatively preoccupied with the prospect of [dread]."
		if(!length(message) || copytext(message, length(message)) != ".")
			message += "."
		for(var/mob/living/carbon/human/H in viewers(src, null))
			if(HAS_TRAIT(H, TRAIT_EMPATH))
				to_chat(H, "<span style='color: #ff4444; font-weight: bold;'>[message]</span>")
		to_chat(src, "You become preoccupied with [dread].")
		return

/datum/emote/living/carbon/human/wingsfly
	key = "wingsfly"

/datum/emote/living/carbon/human/wingsfly/run_emote(mob/user, params, type_override, intentional)
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/human/H = user
	if(H.has_status_effect(/datum/status_effect/debuff/harpy_flight))
		H.visible_message(
			span_biginfo("<span style='color:#[H.voice_color];text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'><b>[H]</b></span></span><span style='color: #c9c1ba;text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'> spreads [H.p_their()] wings, preparing to fly!</span>"),
			runechat_message = "spreads [H.p_their()] wings!"
		)
	else
		H.visible_message(
			span_biginfo("<span style='color:#[H.voice_color];text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'><b>[H]</b></span></span><span style='color: #c9c1ba;text-shadow:-1px -1px 0 #000,1px -1px 0 #000,-1px 1px 0 #000,1px 1px 0 #000;'> flaps [H.p_their()] wings no more, as [H.p_they()] is back on the ground!</span>"),
			runechat_message = "stops flapping [H.p_their()] wings!"
		)
