// Tugging the cage outward. At extreme force with a spiked device this can trigger a catastrophic avulsion injury.
// _try_spiked_catastrophe() is defined on the parent /datum/sex_action/chastityplay in cage_twist.dm;
// it handles anatomy branching (intersex / cock-only / vagina-only) and device stripping in one place
// so both cage_pull and cage_twist share identical consequences for the worst-case scenario.
/datum/sex_action/chastityplay/cage_pull
	passive_target_parts = SEX_PART_COCK
	reserve_user = PANEL_HAND
	name = "Tug on their cage"
	category = SEX_CATEGORY_HANDS
	target_sex_part = SEX_PART_COCK
	target_needs_chastity = TRUE

/datum/sex_action/chastityplay/cage_pull/on_start(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		user.visible_message(span_warning("[user] reaches carefully for the outer edge of [target]'s spiked [get_chastity_device_name(target)] and pulls — slow and deliberate."))
		return
	user.visible_message(span_warning("[user] hooks [user.p_their()] fingers under the edge of [target]'s [get_chastity_device_name(target)] and gives a slow, testing pull."))

/datum/sex_action/chastityplay/cage_pull/on_perform(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/callback/still_active, datum/sex_controller/action_controller)
	if(HAS_TRAIT(user, TRAIT_DEATHBYSNUSNU))
		action_controller.try_pelvis_crush(target)

	if(HAS_TRAIT(target, TRAIT_CHASTITY_SPIKED))
		play_chastity_impact_sound(target, 'sound/combat/hits/bladed/genstab (1).ogg', 45, 45)
		user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] wrenches [target]'s spiked [get_chastity_device_name(target)] outward, the inward spikes raking [target.p_their()] trapped flesh on every pull..."), action_controller = action_controller)
		action_controller.perform_sex_action(target, 0.25, 6.6, TRUE)
		action_controller.try_do_pain_scream(target, 6.6)
		target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)
		// At extreme force the repeated outward wrenching risks catastrophic avulsion injury.
		if(action_controller.force >= SEX_FORCE_EXTREME && prob(15))
			_try_spiked_catastrophe(user, target, "pull")
		return
	play_chastity_impact_sound(target, list('sound/combat/hits/onmetal/grille (1).ogg', 'sound/combat/hits/onmetal/grille (2).ogg'), 40, 40)
	user.sexcon_action_message(action_controller.spanify_force("[user] [action_controller.get_generic_force_adjective()] hauls back on [target]'s [get_chastity_device_name(target)], metal biting and dragging against everything it's pressing on..."), action_controller = action_controller)
	action_controller.perform_sex_action(target, 0.6, 4, TRUE)
	action_controller.try_do_pain_scream(target, 4)
	target.sexcon.handle_passive_ejaculation(user, subtle = action_controller.do_subtle_action)

/datum/sex_action/chastityplay/cage_pull/on_finish(mob/living/carbon/human/user, mob/living/carbon/human/target)
	user.visible_message(span_warning("[user] releases [target]'s [get_chastity_device_name(target)] and lets it drop back into place."))

/datum/sex_action/chastityplay/cage_pull/is_finished(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/sex_controller/action_controller)
	if(action_controller.finished_check(target))
		return TRUE
	return FALSE
