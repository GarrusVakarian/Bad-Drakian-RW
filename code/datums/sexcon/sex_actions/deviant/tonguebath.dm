/datum/sex_action/tonguebath
	passive_target_parts = SEX_PART_GROIN
	name = "Bathe with tongue"
	user_sex_part = SEX_PART_JAWS
	target_sex_part = SEX_PART_GROIN

/datum/sex_action/tonguebath/can_perform(mob/living/user, mob/living/target)
	if(!(. = ..()))
		return FALSE
	return TRUE

/datum/sex_action/tonguebath/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] sticks [user.p_their()] tongue out, getting close to [target]..."))

/datum/sex_action/tonguebath/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] bathes [target]'s body with [user.p_their()] tongue..."), action_controller = action_controller)
	action_controller.make_sucking_noise()

	action_controller.perform_sex_action(target, 0.5, 0, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	var/datum/status_effect/facial/facial = target.has_status_effect(/datum/status_effect/facial)
	var/datum/status_effect/facial/creampie = target.has_status_effect(/datum/status_effect/facial/internal)
	var/datum/status_effect/facial/external/external = target.has_status_effect(/datum/status_effect/facial/external)
	if(user.zone_selected == BODY_ZONE_PRECISE_GROIN && creampie)
		user.sexcon_action_message(action_controller.spanify_force("[user] cleans up the [target]'s crotch with [user.p_their()] tongue..."), action_controller = action_controller)
		playsound_erp(user, pick('sound/misc/mat/mouthend (1).ogg','sound/misc/mat/mouthend (2).ogg'), 100, FALSE, extrarange = 0)
		creampie.clean_up(null, CLEAN_WEAK)
		if(user.reagents)
			user.reagents.add_reagent(/datum/reagent/erpjuice/cum, 3)
	if(user.zone_selected == BODY_ZONE_HEAD && facial)
		user.sexcon_action_message(action_controller.spanify_force("[user] cleans the [target]'s stained face with [user.p_their()] tongue..."), action_controller = action_controller)
		playsound_erp(user, pick('sound/misc/mat/mouthend (1).ogg','sound/misc/mat/mouthend (2).ogg'), 100, FALSE, extrarange = 0)
		facial.clean_up(null, CLEAN_WEAK)
		if(user.reagents)
			user.reagents.add_reagent(/datum/reagent/erpjuice/cum, 3)
	if(user.zone_selected == BODY_ZONE_CHEST && external)
		user.sexcon_action_message(action_controller.spanify_force("[user] licks [target]'s body clean with [user.p_their()] tongue..."), action_controller = action_controller)
		playsound_erp(user, pick('sound/misc/mat/mouthend (1).ogg','sound/misc/mat/mouthend (2).ogg'), 100, FALSE, extrarange = 0)
		external.clean_up(null, CLEAN_WEAK)
		if(user.reagents)
			user.reagents.add_reagent(/datum/reagent/erpjuice/cum, 3)

/datum/sex_action/tonguebath/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops bathing [target]'s body ..."))

/datum/sex_action/tonguebath/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
