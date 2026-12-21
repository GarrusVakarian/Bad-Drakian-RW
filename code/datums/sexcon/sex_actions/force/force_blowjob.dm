/datum/sex_action/force_blowjob
	handles_user_climax = TRUE
	name = "Force them to suck"
	require_grab = TRUE
	stamina_cost = 1.0
	category = SEX_CATEGORY_PENETRATE
	user_sex_part = SEX_PART_COCK
	user_needs_functional = TRUE
	target_sex_part = SEX_PART_JAWS

/datum/sex_action/force_blowjob/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] forces [target]'s head down to swallow and suck on [user.p_their()] cock!"))
	playsound_erp(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_action/force_blowjob/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] forces [target] to suck [user.p_their()] cock."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)
	target.sexcon.do_thrust_animate(user)

	action_controller.perform_sex_action(user, 2, 4, TRUE)
	if(user.sexcon.check_active_ejaculation())
		user.visible_message(span_love("[user] cums into [target]'s throat!"))
		var/burst_count = user.sexcon.get_load_bursts()
		var/extra_per_burst = user.sexcon.get_oral_intake_extra_volume(!!target.has_status_effect(/datum/status_effect/facial)) / burst_count
		for(var/i = 1; i <= burst_count; i++)
			user.sexcon.cum_into(oral = TRUE, splashed_user = target, orifice = SEX_PART_JAWS, consume_charge = i == 1 ? TRUE : FALSE, oral_extra_volume = extra_per_burst, subtle_implantation = action_controller.do_subtle_action, driver = action_controller) // give facial status effect for the target, considering this was rough throat sex
			sleep(10)
			if(still_active && !still_active.Invoke())
				return

	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU) || (user.STASTR > 12))
		if(istype(user.rmb_intent, /datum/rmb_intent/strong))
			action_controller.try_jaw_crush(target)

	action_controller.perform_sex_action(target, 0, 7, FALSE)
	if(!user.sexcon.considered_limp())
		action_controller.perform_deepthroat_oxyloss(target, 1.3)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/force_blowjob/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [user.p_their()] cock out of [target]'s throat."))

/datum/sex_action/force_blowjob/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
