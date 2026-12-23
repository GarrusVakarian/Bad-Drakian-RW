/datum/sex_action/armpit_nuzzle
	passive_target_parts = SEX_PART_CHEST
	name = "Nuzzle their armpit"
	user_sex_part = SEX_PART_JAWS
	target_sex_part = SEX_PART_CHEST

/datum/sex_action/armpit_nuzzle/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] moves [user.p_their()] head against [target]'s armpit..."))

/datum/sex_action/armpit_nuzzle/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	var/armpit_description = user.sexcon.get_armpit_description(target)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] nuzzles and huffs [target]'s [armpit_description]..."), action_controller = action_controller)

/datum/sex_action/armpit_nuzzle/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops nuzzling [target]'s armpit..."))
