/datum/sex_action/anal_ride_sex
	handles_target_climax = TRUE
	name = "Ride them anally"
	stamina_cost = 1.0
	aggro_grab_instead_same_tile = FALSE
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_ANUS
	target_sex_part = SEX_PART_COCK
	knot_on_finish = TRUE

/datum/sex_action/anal_ride_sex/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] gets on top of [target] and begins riding [target.p_them()] with [user.p_their()] butt!"))
	playsound_erp(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_action/anal_ride_sex/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.lose_anal_virginity(target)
	if(!action_controller.do_knot_action_as_bottom)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] rides [target]."), action_controller = action_controller)
	else
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] knot-rides [target]."), action_controller = action_controller)
	action_controller.intercourse_noise(user)
	action_controller.do_thrust_animate(target)

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_pelvis_crush(target)

	target.sexcon.perform_sex_action(target, 2, 0, TRUE, involved_penis = target.getorganslot(ORGAN_SLOT_PENIS), driver = action_controller)
	if(target.sexcon.check_active_ejaculation())
		target.visible_message(span_love("[target] cums into [user]'s butt!"))
		for(var/i = 1; i <= target.sexcon.get_load_bursts(); i++)
			target.sexcon.cum_into(splashed_user = user, knot_action = src, knot_swap_roles = TRUE, knot_btm = user, orifice = SEX_PART_ANUS, consume_charge = i == 1 ? TRUE : FALSE, driver = action_controller)
			if(HAS_TRAIT(user, TRAIT_BAOTHA_FERTILITY_BOON) && !user.getorganslot(ORGAN_SLOT_VAGINA))
				target.try_impregnate(user)
			else if(HAS_TRAIT(user, TRAIT_OVERLY_FERTILE) && !user.getorganslot(ORGAN_SLOT_VAGINA))
				target.try_impregnate(user)
			sleep(10)
			if(still_active && !still_active.Invoke())
				return
		target.lose_virginity(user)

	if(target.sexcon.considered_limp())
		target.sexcon.perform_sex_action(user, 1.2, 4, FALSE, involved_penis = target.getorganslot(ORGAN_SLOT_PENIS), driver = action_controller)
	else
		target.sexcon.perform_sex_action(user, 2.4, 9, FALSE, involved_penis = target.getorganslot(ORGAN_SLOT_PENIS), driver = action_controller)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/anal_ride_sex/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] gets off [target]."))

/datum/sex_action/anal_ride_sex/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
