/datum/sex_action/double_penetration_sex
	handles_user_climax = TRUE
	name = "Fuck both their holes"
	uses_both_cocks = TRUE
	stamina_cost = 1.0
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_COCK
	user_needs_functional = TRUE
	target_sex_part = SEX_PART_CUNT|SEX_PART_ANUS
	knot_on_finish = TRUE

/datum/sex_action/double_penetration_sex/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!user.sexcon.double_penis_type())
		return FALSE
	return ..()

/datum/sex_action/double_penetration_sex/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!user.sexcon.double_penis_type())
		return FALSE
	return ..()

/datum/sex_action/double_penetration_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] slides [user.p_their()] cocks into [target]'s holes!"))
	playsound_erp(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_action/double_penetration_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	target.lose_anal_virginity(user)
	if(!action_controller.do_knot_action)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] fucks [target]'s holes together."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] knot-fucks [target]'s holes together."), action_controller = action_controller)
	action_controller.intercourse_noise(target, TRUE)
	action_controller.do_thrust_animate(target)

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_pelvis_crush(target)
			if(HAS_TRAIT(target, TRAIT_POPPABLE))
				action_controller.try_belly_pop(target)

	action_controller.perform_sex_action(user, 3, 0, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(span_love("[user] cums into [target]'s holes at the same time!"))
		for(var/i = 1; i <= user.sexcon.get_load_bursts(); i++)
			user.sexcon.cum_into(splashed_user = target, knot_action = src, orifice = SEX_PART_CUNT|SEX_PART_ANUS, consume_charge = i == 1 ? TRUE : FALSE, driver = action_controller)
			user.try_impregnate(target)
			sleep(10)
			if(still_active && !still_active.Invoke())
				return
		user.lose_virginity(target)
		target.lose_virginity(user)

	if(user.sexcon.considered_limp())
		action_controller.perform_sex_action(target, 1.4, 4, FALSE)
	else
		action_controller.perform_sex_action(target, 2.7, !action_controller.do_knot_action ? 9 : 14, FALSE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/double_penetration_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [user.p_their()] twin cocks out of [target]'s holes."))

/datum/sex_action/double_penetration_sex/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
