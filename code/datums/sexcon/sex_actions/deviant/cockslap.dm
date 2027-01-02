/datum/sex_action/cockslap
	passive_target_parts = SEX_PART_JAWS
	reserve_target = SEX_PART_JAWS
	name = "Cockslap them"
	check_same_tile = FALSE
	do_time = 2.5 SECONDS
	stamina_cost = 0
	category = SEX_CATEGORY_MISC
	user_sex_part = SEX_PART_COCK

/// Only massive pintles can cockslap. They don't need to be erect.
/datum/sex_action/cockslap/proc/has_massive_pintle(mob/living/carbon/human/user)
	var/obj/item/organ/penis/pintle = user.getorganslot(ORGAN_SLOT_PENIS)
	return pintle?.is_massive()

/datum/sex_action/cockslap/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!has_massive_pintle(user))
		return FALSE
	return ..()

/datum/sex_action/cockslap/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, list/feedback)
	if(!has_massive_pintle(user))
		return FALSE
	if(!(. = ..()))
		return FALSE
	if(!user.sexcon.Adjacent_Or_Closet(target))
		if(feedback)
			feedback["reason"] = "I need to be closer."
		return FALSE
	// Their face has to be bare: masks and helmets block it.
	if(!check_location_accessible(user, target, BODY_ZONE_PRECISE_MOUTH, FALSE, feedback))
		return FALSE
	// Can't swing it while someone is riding or sucking it.
	if(user.sexcon.is_pintle_occupied())
		if(feedback)
			feedback["reason"] = "I am already using that body part."
		return FALSE
	return TRUE

/datum/sex_action/cockslap/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] hefts [user.p_their()] massive cock and lines it up with [target]'s face!"), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/cockslap/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/force = action_controller.force
	var/do_subtle = action_controller.do_subtle_action
	playsound(target, pick('sound/foley/slap.ogg', 'sound/foley/smackspecial.ogg'), 50, TRUE, -2, ignore_walls = FALSE)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective(is_stealth = do_subtle)] slaps [target] across the face with [user.p_their()] massive cock."), vision_distance = (do_subtle ? 1 : DEFAULT_MESSAGE_RANGE), action_controller = action_controller)

	action_controller.perform_sex_action(user, 1, 0, TRUE)
	action_controller.perform_sex_action(target, 1 + (0.3 * force), 0.5 * force, FALSE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	if(force >= SEX_FORCE_HIGH && prob(30))
		to_chat(target, span_warning("My cheek stings from the heavy slap!"))

/datum/sex_action/cockslap/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	user.visible_message(span_warning("[user] stops cockslapping [target]."), vision_distance = (action_controller.do_subtle_action ? 1 : DEFAULT_MESSAGE_RANGE))

/datum/sex_action/cockslap/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
