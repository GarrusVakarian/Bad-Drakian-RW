/datum/sex_action/suck_nipples
	name = "Suck their nipples"
	check_same_tile = FALSE
	user_sex_part = SEX_PART_JAWS
	target_sex_part = SEX_PART_BREASTS

/datum/sex_action/suck_nipples/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] starts sucking [target]'s nipples..."))

/datum/sex_action/suck_nipples/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.sexcon_action_message(user.sexcon.spanify_force("[user] [user.sexcon.get_generic_force_adjective()] sucks [target]'s nipples..."))
	user.sexcon.oralcourse_noise(user)

	user.sexcon.perform_sex_action(target, 1, 3, TRUE)
	target.sexcon.handle_passive_ejaculation()

	if(!target.client?.prefs?.milkable)
		return
	var/obj/item/organ/breasts/breasts = target.getorganslot(ORGAN_SLOT_BREASTS)
	if(!istype(breasts) || !breasts.lactating || breasts.milk_stored <= 0)
		return
	var/milk_to_add = min(breasts.get_milk_release_limit(), breasts.milk_stored)
	if(breasts.roll_panel_milk_release())
		if(HAS_TRAIT(target, TRAIT_DELICIOUS_MILK))
			user.reagents.add_reagent(/datum/reagent/consumable/deliciousmilk, milk_to_add)
			to_chat(user, span_notice("This milk tastes delicious..."))
		else
			user.reagents.add_reagent(/datum/reagent/consumable/milk, milk_to_add)
			to_chat(user, span_notice("I can taste milk."))
		breasts.milk_stored -= milk_to_add
		to_chat(target, span_notice("I can feel milk leak from my buds."))

/datum/sex_action/suck_nipples/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] stops sucking [target]'s nipples ..."))

/datum/sex_action/suck_nipples/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user.sexcon.finished_check())
		return TRUE
	return FALSE
