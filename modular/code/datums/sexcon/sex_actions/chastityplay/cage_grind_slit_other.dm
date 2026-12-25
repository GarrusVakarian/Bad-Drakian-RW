/datum/sex_action/chastityplay/cage_grind_slit_other
	passive_target_parts = SEX_PART_SLIT_SHEATH
	name = "Grind your cage on their genital slit"
	user_sex_part = SEX_PART_COCK
	user_needs_chastity = TRUE
	target_sex_part = SEX_PART_SLIT_SHEATH
	target_needs_functional = TRUE

/datum/sex_action/chastityplay/cage_grind_slit_other/shows_on_menu(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	var/obj/item/organ/penis/penis = target.getorganslot(ORGAN_SLOT_PENIS)
	if(penis.sheath_type != SHEATH_TYPE_SLIT)
		return FALSE
	return TRUE

/datum/sex_action/chastityplay/cage_grind_slit_other/can_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!(. = ..()))
		return FALSE
	var/obj/item/organ/penis/penis = target.getorganslot(ORGAN_SLOT_PENIS)
	if(penis.sheath_type != SHEATH_TYPE_SLIT)
		return FALSE
	return TRUE

/datum/sex_action/chastityplay/cage_grind_slit_other/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] rolls forward until [user.p_their()] [get_chastity_device_name(user)] meets the flush seam of [target]'s genital slit."))

/datum/sex_action/chastityplay/cage_grind_slit_other/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] works [user.p_their()] [get_chastity_device_name(user)] against [target]'s slit in a slow, relentless grind..."), action_controller = action_controller)
	action_controller.outercourse_noise(target, TRUE)
	action_controller.perform_sex_action(user, 1.2, 1, TRUE)
	action_controller.perform_sex_action(target, 1.6, 0, TRUE)
	user.sexcon.handle_passive_ejaculation(target, subtle = action_controller.do_subtle_action)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/cage_grind_slit_other/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] rocks back, breaking contact between [user.p_their()] [get_chastity_device_name(user)] and [target]'s slit."))

/datum/sex_action/chastityplay/cage_grind_slit_other/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
