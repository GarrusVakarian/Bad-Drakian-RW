/datum/surgery/plastic_surgery
	name = "Plastic surgery"
	steps = list(
		/datum/surgery_step/incise,
		/datum/surgery_step/clamp,
		/datum/surgery_step/retract,
		/datum/surgery_step/reshape_face,
		/datum/surgery_step/cauterize,
	)
	possible_locs = list(BODY_ZONE_HEAD)

/// Reshape face
/datum/surgery_step/reshape_face
	name = "Reshape face"
	implements = list(
		TOOL_SCALPEL = 70,
		TOOL_IMPROVISED_SCALPEL = 50,
		TOOL_WIRECUTTER = 50,
		TOOL_SHARP = 35,
	)
	possible_locs = list(BODY_ZONE_HEAD)
	time = 6.4 SECONDS
	surgery_flags = SURGERY_BLOODY | SURGERY_INCISED | SURGERY_CLAMPED | SURGERY_RETRACTED
	surgery_flags_blocked = SURGERY_CONSTRUCT
	skill_min = SKILL_LEVEL_JOURNEYMAN
	skill_median = SKILL_LEVEL_EXPERT

/datum/surgery_step/reshape_face/preop(mob/user, mob/living/target, target_zone, obj/item/tool, datum/intent/intent)
	display_results(user, target, span_notice("I begin to alter [target]'s appearance..."),
		span_notice("[user] begins to alter [target]'s appearance."),
		span_notice("[user] begins to make an incision in [target]'s face."))
	return TRUE

/datum/surgery_step/reshape_face/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/intent/intent)
	var/obj/item/bodypart/bodypart = target.get_bodypart(check_zone(target_zone))
	if(bodypart?.has_wound(/datum/wound/facial/disfigurement))
		display_results(user, target, span_notice("I successfully restore [target]'s appearance."),
			span_notice("[user] successfully restores [target]'s appearance!"),
			span_notice("[user] finishes the operation on [target]'s face."))
		bodypart.remove_wound(/datum/wound/facial/disfigurement)
	else
		var/list/names = list("Custom...")
		names += target.dna.species.random_name(target.gender, TRUE)
		var/chosen_name = input(user, "Choose a new name to assign.", "Plastic Surgery") as null|anything in names
		if(chosen_name == "Custom...")
			chosen_name = input(user, "What name?", "Plastic surgery")
		chosen_name = reject_bad_name(chosen_name)
		if(!chosen_name || QDELETED(target))
			return
		var/oldname = target.real_name
		if(oldname != chosen_name && ishuman(target))
			var/mob/living/carbon/human/patient = target
			if(!patient.can_take_surgery_name(chosen_name))
				to_chat(user, span_warning("That name is already taken."))
				return
			var/posted_name = rename_bounty_records(oldname, chosen_name, preserve_notice = TRUE)
			// Only the original patient can reclaim a name printed on their posters.
			if(GLOB.chosen_names[chosen_name])
				GLOB.chosen_names -= chosen_name
			patient.set_spawn_name_reservation(chosen_name)
			if(posted_name)
				GLOB.chosen_names[oldname] = WEAKREF(patient)
		target.real_name = chosen_name
		display_results(user, target, span_notice("I alter [oldname]'s appearance completely, [target.p_they()] is now [target.real_name]."),
			span_notice("[user] alters [oldname]'s appearance completely, [target.p_they()] is now [target.real_name]!"),
			span_notice("[user] finishes the operation on [target]'s face."))
	return TRUE

/// A duplicate name would transfer someone else's warrants or overwrite their sentence.
/mob/living/carbon/human/proc/can_take_surgery_name(chosen_name)
	if(chosen_name != reserved_spawn_name && (chosen_name in GLOB.chosen_names))
		var/datum/weakref/owner = GLOB.chosen_names[chosen_name]
		if(owner?.resolve() != src)
			return FALSE
	if(GLOB.castifico_penance_records[chosen_name] || GLOB.castifico_completed_penance[chosen_name] || (chosen_name in GLOB.outlawed_players) || (chosen_name in GLOB.excommunicated_players))
		return FALSE
	for(var/mob/living/carbon/human/other in GLOB.human_list)
		if(other != src && other.real_name == chosen_name)
			return FALSE
	for(var/datum/bounty/warrant as anything in GLOB.head_bounties)
		if(!QDELETED(warrant) && warrant.matches_subject(chosen_name))
			return FALSE
	return TRUE

/datum/surgery_step/reshape_face/failure(mob/user, mob/living/target, target_zone, obj/item/tool, datum/intent/intent, success_prob)
	display_results(user, target, span_warning("I screw up, leaving [target]'s appearance disfigured!"),
		span_notice("[user] screws up, disfiguring [target]'s appearance!"),
		span_notice("[user] finishes the operation on [target]'s face."))
	var/obj/item/bodypart/bodypart = target.get_bodypart(check_zone(target_zone))
	bodypart?.add_wound(/datum/wound/facial/disfigurement)
	target.emote("scream")
	return FALSE
