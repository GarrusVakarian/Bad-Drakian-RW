/datum/sex_action/suck_nipples
	passive_target_parts = SEX_PART_BREASTS | SEX_PART_CHEST
	name = "Suck their nipples"
	check_same_tile = FALSE
	user_sex_part = SEX_PART_JAWS
	target_sex_part = SEX_PART_BREASTS

/datum/sex_action/suck_nipples/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] starts sucking [target]'s nipples..."))

/datum/sex_action/suck_nipples/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] sucks [target]'s nipples..."), action_controller = action_controller)
	action_controller.oralcourse_noise(user)

	action_controller.perform_sex_action(target, 1, 3, TRUE)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	if(!target.client?.prefs?.milkable)
		return
	var/obj/item/organ/breasts/breasts = target.getorganslot(ORGAN_SLOT_BREASTS)
	if(!istype(breasts) || !breasts.lactating || breasts.milk_stored <= 0)
		return
	var/milk_to_add = min(breasts.get_milk_release_limit(), breasts.milk_stored)
	if(breasts.roll_panel_milk_release())
		var/milk_reagent = target.get_breast_milk_reagent()
		user.reagents.add_reagent(milk_reagent, milk_to_add)
		if(milk_reagent == /datum/reagent/consumable/deliciousmilk)
			to_chat(user, span_notice("This milk tastes delicious..."))
		else
			to_chat(user, span_notice("I can taste milk."))
		breasts.milk_stored -= milk_to_add
		to_chat(target, span_notice("I can feel milk leak from my buds."))

/datum/sex_action/suck_nipples/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops sucking [target]'s nipples ..."))

/datum/sex_action/suck_nipples/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
