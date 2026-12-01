/datum/sex_action/force_suck_nipples
	name = "Force them to suck nipples"
	require_grab = TRUE
	stamina_cost = 1.0
	user_sex_part = SEX_PART_BREASTS
	target_sex_part = SEX_PART_JAWS

/datum/sex_action/force_suck_nipples/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] forces [target]'s head down to swallow and suck on [user.p_their()] nipples!"))
	playsound_erp(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_action/force_suck_nipples/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.sexcon_action_message(user.sexcon.spanify_force("[user] [user.sexcon.get_generic_force_adjective()] forces [target] to suck [user.p_their()] nipples."))
	user.sexcon.oralcourse_noise(target)

	user.sexcon.perform_sex_action(user, 2, 4, TRUE)

	user.sexcon.perform_sex_action(target, 0, 7, FALSE)
	if(!user.sexcon.considered_limp())
		user.sexcon.perform_deepthroat_oxyloss(target, 0.6)
	target.sexcon.handle_passive_ejaculation()

	if(!user.client?.prefs?.milkable)
		return
	var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
	if(!istype(breasts) || !breasts.lactating || breasts.milk_stored <= 0)
		return
	var/milk_to_add = min(breasts.get_milk_release_limit(), breasts.milk_stored)
	if(breasts.roll_panel_milk_release())
		if(HAS_TRAIT(user, TRAIT_DELICIOUS_MILK))
			target.reagents.add_reagent(/datum/reagent/consumable/deliciousmilk, milk_to_add)
			to_chat(target, span_notice("This milk tastes delicious..."))
		else
			target.reagents.add_reagent(/datum/reagent/consumable/milk, milk_to_add)
			to_chat(target, span_notice("I can taste milk."))
		breasts.milk_stored -= milk_to_add
		to_chat(user, span_notice("I can feel milk leak from my buds."))

/datum/sex_action/force_suck_nipples/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [user.p_their()] nipples out of [target]'s mouth."))

/datum/sex_action/force_suck_nipples/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(user.sexcon.finished_check())
		return TRUE
	return FALSE
