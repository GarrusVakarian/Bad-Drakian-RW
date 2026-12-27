/datum/sex_action/force_suck_nipples
	passive_user_parts = SEX_PART_BREASTS | SEX_PART_CHEST
	name = "Force them to suck nipples"
	require_grab = TRUE
	stamina_cost = 1.0
	user_sex_part = SEX_PART_BREASTS
	target_sex_part = SEX_PART_JAWS

/datum/sex_action/force_suck_nipples/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] forces [target]'s head down to swallow and suck on [user.p_their()] nipples!"))
	playsound_erp(target, list('sound/misc/mat/insert (1).ogg','sound/misc/mat/insert (2).ogg'), 20, TRUE, extrarange = 0, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_action/force_suck_nipples/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] forces [target] to suck [user.p_their()] nipples."), action_controller = action_controller)
	action_controller.oralcourse_noise(target)

	action_controller.perform_sex_action(user, 2, 4, TRUE)

	action_controller.perform_sex_action(target, 0, 7, FALSE)
	if(!user.sexcon.considered_limp())
		action_controller.perform_deepthroat_oxyloss(target, 0.6)
	target.sexcon.handle_passive_ejaculation(subtle = action_controller.do_subtle_action)

	if(!user.client?.prefs?.milkable)
		return
	var/obj/item/organ/breasts/breasts = user.getorganslot(ORGAN_SLOT_BREASTS)
	if(!istype(breasts) || !breasts.lactating || breasts.milk_stored <= 0)
		return
	var/milk_to_add = min(breasts.get_milk_release_limit(), breasts.milk_stored)
	if(breasts.roll_panel_milk_release())
		var/milk_reagent = user.get_breast_milk_reagent()
		target.reagents.add_reagent(milk_reagent, milk_to_add)
		if(milk_reagent == /datum/reagent/consumable/deliciousmilk)
			to_chat(target, span_notice("This milk tastes delicious..."))
		else
			to_chat(target, span_notice("I can taste milk."))
		breasts.milk_stored -= milk_to_add
		to_chat(user, span_notice("I can feel milk leak from my buds."))

/datum/sex_action/force_suck_nipples/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] pulls [user.p_their()] nipples out of [target]'s mouth."))

/datum/sex_action/force_suck_nipples/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check())
		return TRUE
	return FALSE
