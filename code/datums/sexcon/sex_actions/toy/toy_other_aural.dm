/datum/sex_action/toy_other_aural
	name = "Use toy on their ear"
	category = SEX_CATEGORY_PENETRATE
	// Reserve an ear without displacing an existing tie through knot_check_remove().
	reserve_target = SEX_PART_EARS
	var/pegging = FALSE

/datum/sex_action/toy_other_aural/pegging
	name = "Peg their ear"
	pegging = TRUE

/datum/sex_action/toy_other_aural/requires_aural_consent(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return TRUE

/datum/sex_action/toy_other_aural/get_panel_item(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return pegging ? get_dildo_on_belt(user) : get_dildo_in_either_hand(user)

/datum/sex_action/toy_other_aural/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return ..() && get_panel_item(user, target) && target.getorganslot(ORGAN_SLOT_EARS)

/datum/sex_action/toy_other_aural/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, list/feedback)
	if(!..() || !get_panel_item(user, target) || !target.getorganslot(ORGAN_SLOT_EARS))
		return FALSE
	if(target.sexcon.second_ear_knot)
		if(feedback)
			feedback["reason"] = "Their ears are already occupied."
		return FALSE
	return check_location_accessible(user, target, BODY_ZONE_PRECISE_EARS, TRUE, feedback)

/datum/sex_action/toy_other_aural/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(!both_allow_aural_interactions(user, target))
		return
	user.sexcon_action_message(span_warning("[user] shoves \the [action_controller.panel_item] into [target]'s ear!"), action_controller = action_controller)
	playsound_erp(target, pick('sound/misc/mat/insert (1).ogg', 'sound/misc/mat/insert (2).ogg'), 20, TRUE)

/datum/sex_action/toy_other_aural/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/obj/item/dildo/toy = action_controller.panel_item
	if(QDELETED(toy) || !both_allow_aural_interactions(user, target))
		return
	action_controller.apply_aural_force_effects(target)
	if(pegging)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] pegs [target]'s ear."), action_controller = action_controller)
		action_controller.intercourse_noise(target)
		action_controller.do_thrust_animate(target)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works \the [toy] in [target]'s ear."), action_controller = action_controller)
		action_controller.outercourse_noise(target)
	action_controller.perform_sex_action(target, 2.4, 9, FALSE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)
	toy.do_silver_check(target)

/datum/sex_action/toy_other_aural/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(both_allow_aural_interactions(user, target))
		user.sexcon_action_message(span_warning("[user] pulls the toy out of [target]'s ear."), action_controller = action_controller)

/datum/sex_action/toy_other_aural/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	return action_controller.finished_check()
