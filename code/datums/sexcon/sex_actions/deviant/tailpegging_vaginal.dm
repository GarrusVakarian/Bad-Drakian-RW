/datum/sex_action/tailpegging_vaginal
	name = "Tail fuck their cunt"
	stamina_cost = 1.0
	category = SEX_CATEGORY_PENETRATE
	target_sex_part = SEX_PART_CUNT
	user_sex_part = SEX_PART_TAIL

/datum/sex_action/tailpegging_vaginal/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(can_apply_tiny_injury(user, target))
		user.visible_message(span_warning("[user] forces their tail into [target]'s tiny cunt!"), ignored_mobs = get_extreme_content_excluded_mobs(user))
		apply_tiny_start_injury(user, target, action_controller)
	else
		user.visible_message(span_warning("[user] slides their tail into [target]'s cunt!"))
	playsound_erp(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_action/tailpegging_vaginal/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] fucks [target]'s cunt with their tail."), action_controller = action_controller)
	action_controller.outercourse_noise(target)
	action_controller.do_thrust_animate(target)

	if(can_apply_tiny_injury(user, target))
		target.apply_panel_brute_damage(10, target.get_bodypart(BODY_ZONE_CHEST), apply_resilient_lover = FALSE)
		target.apply_panel_brute_damage(3, target.get_bodypart(BODY_ZONE_PRECISE_GROIN), apply_resilient_lover = FALSE)

	action_controller.perform_sex_action(target, 2.4, 7, TRUE)
	user.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

/datum/sex_action/tailpegging_vaginal/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls their tail out of [target]'s cunt."))

/datum/sex_action/tailpegging_vaginal/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
