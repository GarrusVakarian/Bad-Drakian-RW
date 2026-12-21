/datum/sex_action/throat_sex
	handles_user_climax = TRUE
	name = "Fuck their throat"
	stamina_cost = 1.0
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_COCK
	target_sex_part = SEX_PART_JAWS
	knot_on_finish = TRUE

/datum/sex_action/throat_sex/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(knot_on_finish && isdullahan(target))
		var/datum/species/dullahan/dullahan = target.dna.species
		if(dullahan.headless)
			return FALSE
	return TRUE

/datum/sex_action/throat_sex/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	if(knot_on_finish && isdullahan(target))
		var/datum/species/dullahan/dullahan = target.dna.species
		if(dullahan.headless)
			return FALSE
	return TRUE

/datum/sex_action/throat_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] slides [user.p_their()] cock into [target]'s throat!"))
	playsound_erp(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_action/throat_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(!action_controller.do_knot_action)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] fucks [target]'s throat."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] knot-fucks [target]'s throat."), action_controller = action_controller)
	action_controller.intercourse_noise(target, TRUE)
	action_controller.oralcourse_noise(target)
	action_controller.do_thrust_animate(target)

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_jaw_crush(target)

	action_controller.perform_sex_action(user, 2, 0, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(span_love("[user] cums into [target]'s throat!"))
		var/burst_count = user.sexcon.get_load_bursts()
		var/extra_per_burst = user.sexcon.get_oral_intake_extra_volume(!!target.has_status_effect(/datum/status_effect/facial)) / burst_count
		for(var/i = 1; i <= burst_count; i++)
			user.sexcon.cum_into(oral = TRUE, splashed_user = target, knot_action = src, orifice = SEX_PART_JAWS, consume_charge = i == 1 ? TRUE : FALSE, oral_extra_volume = extra_per_burst, subtle_implantation = action_controller.do_subtle_action, driver = action_controller) // give facial status effect for the target, considering this was rough throat sex
			sleep(10)
			if(still_active && !still_active.Invoke())
				return
		user.lose_virginity(target)

	if(user.sexcon.considered_limp())
		action_controller.perform_sex_action(target, 0, 2, FALSE)
	else
		action_controller.perform_sex_action(target, 0, 7, FALSE)
		action_controller.perform_deepthroat_oxyloss(target, 2.6)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/throat_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [user.p_their()] cock out of [target]'s throat."))

/datum/sex_action/throat_sex/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE

/datum/sex_action/throat_sex/double
	name = "Fuck their throat with both cocks"
	uses_both_cocks = TRUE

/datum/sex_action/throat_sex/double/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!user.sexcon.double_penis_type())
		return FALSE
	return ..()

/datum/sex_action/throat_sex/double/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!user.sexcon.double_penis_type())
		return FALSE
	return ..()

/datum/sex_action/throat_sex/double/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] slides [user.p_their()] cocks into [target]'s throat!"))
	playsound(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, ignore_walls = FALSE)

/datum/sex_action/throat_sex/double/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(!action_controller.do_knot_action)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] double-fucks [target]'s throat."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] double-knots [target]'s throat."), action_controller = action_controller)
	action_controller.intercourse_noise(target, TRUE)
	action_controller.oralcourse_noise(target)
	action_controller.do_thrust_animate(target)

	action_controller.perform_sex_action(user, 2, 0, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(span_love("[user] cums into [target]'s throat!"))
		var/burst_count = user.sexcon.get_load_bursts()
		var/extra_per_burst = user.sexcon.get_oral_intake_extra_volume(!!target.has_status_effect(/datum/status_effect/facial)) / burst_count
		for(var/i = 1; i <= burst_count; i++)
			user.sexcon.cum_into(oral = TRUE, splashed_user = target, knot_action = src, orifice = SEX_PART_JAWS, consume_charge = i == 1 ? TRUE : FALSE, oral_extra_volume = extra_per_burst, subtle_implantation = action_controller.do_subtle_action, driver = action_controller) // give facial status effect for the target, considering this was rough throat sex
			sleep(10)
			if(still_active && !still_active.Invoke())
				return
		user.lose_virginity(target)

	if(user.sexcon.considered_limp())
		action_controller.perform_sex_action(target, 0, 2, FALSE)
	else
		action_controller.perform_sex_action(target, 0, 7, FALSE)
		action_controller.perform_deepthroat_oxyloss(target, 2.6)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/throat_sex/double/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [user.p_their()] cocks out of [target]'s throat."))
