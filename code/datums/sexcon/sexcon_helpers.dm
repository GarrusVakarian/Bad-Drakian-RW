/mob/living
	var/can_do_sex = TRUE
	var/virginity = FALSE
	var/anal_virginity = FALSE
	var/mpreg = FALSE
	var/mpreg_chance = IMPREG_PROB_DEFAULT

/**:
 * target/src is whomever the drag ends on. Inherited proc, needs to be a human.
 * user is the person who initiated the drag.
 * dragged is the object the drag was initiated on. Dragged may be anything.
 **/
/mob/living/carbon/human/MiddleMouseDrop_T(atom/movable/dragged, mob/living/user)
	var/mob/living/carbon/human/target = src

	if(user.mmb_intent)
		return ..()
	if(!istype(dragged))
		return
	// Need to drag yourself to the target.
	if(dragged != user)
		return
	if(!user.can_do_sex())
		to_chat(user, "<span class='warning'>I can't do this.</span>")
		return
	if(!user?.client?.prefs.sexable)
		to_chat(user, "<span class='warning'>I don't want to touch [target]. (Your ERP preference, in the options)</span>")
		return
	if(!target?.client?.prefs)
		to_chat(user, span_warning("[target] is simply not there. I can't do this."))
		log_combat(user, target, "tried ERP menu against d/ced")
		return
	if(!target.client.prefs.sexable)
		target.notify_erp_panel_opt_out(user)
		to_chat(target, "<span class='warning'>[user] failed to touch you. (Your ERP preference, in the options)</span>")
		log_combat(user, target, "tried unwanted ERP menu against")
		return
	user.sexcon.start(target)

/mob/living/carbon/human
	var/tmp/erp_panel_picker_open = FALSE

/mob/living/carbon/human/verb/open_erp_panel()
	set name = "Open ERP panel"
	set category = "IC"

	open_erp_panel_picker()

/// Open the same target picker from the IC verb or a keybind.
/mob/living/carbon/human/proc/open_erp_panel_picker()
	if(erp_panel_picker_open)
		return
	if(!can_open_erp_panel())
		to_chat(src, span_warning("I can't open the ERP panel right now. Check that ERP panel interactions are enabled in Content Toggles."))
		return
	var/list/targets = get_erp_panel_targets()
	if(!length(targets))
		to_chat(src, span_warning("There are no available targets nearby."))
		return
	var/client/picker_client = client
	erp_panel_picker_open = TRUE
	var/selection = input(src, "Choose a nearby character.", "ERP Panel") as null|anything in targets
	if(QDELETED(src))
		return
	erp_panel_picker_open = FALSE
	if(isnull(selection))
		return
	var/mob/living/carbon/human/target = targets[selection]
	// Input yields. Repeat visibility, reach and consent checks before opening anything.
	if(client != picker_client || !can_open_erp_panel() || !is_erp_panel_target(target, view(1, src)))
		to_chat(src, span_warning("That character is no longer available."))
		return
	sexcon.start(target)

/// Match only the dedicated Ctrl+Shift+left-click gesture.
/proc/is_erp_panel_click(list/modifiers)
	return modifiers["left"] && modifiers["ctrl"] && modifiers["shift"] && !modifiers["middle"] && !modifiers["right"]

/mob/living/carbon/human/proc/open_erp_panel_on_target(mob/living/carbon/human/target)
	if(!can_open_erp_panel())
		to_chat(src, span_warning("I can't open the ERP panel right now. Check that ERP panel interactions are enabled in Content Toggles."))
		return
	if(!can_reach_erp_panel_target(target, view(1, src)) || !target.client?.prefs)
		to_chat(src, span_warning("That character is unavailable or out of reach."))
		return
	if(!target.erp_panel_enabled())
		target.notify_erp_panel_opt_out(src)
		return
	sexcon.start(target)

/mob/living/carbon/human/proc/notify_erp_panel_opt_out(mob/living/user)
	to_chat(user, "<span class='warning'>[src] doesn't want to be touched. (Their ERP preference, in the options)</span>")

/mob/living/carbon/human/proc/erp_panel_enabled()
	return !!client?.prefs?.sexable

/mob/living/carbon/human/proc/erp_panel_extreme_enabled()
	return !!client?.prefs?.extreme_erp

/proc/both_allow_aural_interactions(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return user?.client?.prefs?.aural_interactions && target?.client?.prefs?.aural_interactions && user.erp_panel_enabled() && target.erp_panel_enabled()

/// Rope restraints allow panel actions. Restraining armor still blocks them.
/mob/living/carbon/human/proc/erp_panel_incapacitated()
	var/ignore_cuffs = istype(handcuffed, /obj/item/rope) && !wear_armor?.breakouttime
	return incapacitated(ignore_restraints = ignore_cuffs)

/mob/living/carbon/human/proc/can_open_erp_panel()
	return !QDELETED(src) && erp_panel_enabled() && sexcon && !QDELETED(sexcon) && stat == CONSCIOUS && !IsSleeping() && can_do_sex()

/mob/living/carbon/human/proc/is_erp_panel_target(mob/living/carbon/human/target, list/visible_targets)
	return can_reach_erp_panel_target(target, visible_targets) && target.erp_panel_enabled()

/mob/living/carbon/human/proc/can_reach_erp_panel_target(mob/living/carbon/human/target, list/visible_targets)
	if(!istype(target) || QDELETED(target) || !target.sexcon || QDELETED(target.sexcon))
		return FALSE
	if(!isturf(loc) || !isturf(target.loc) || z != target.z)
		return FALSE
	if(target != src && is_blind(src))
		return FALSE
	return target.alpha > 0 && (target in visible_targets) && Adjacent(target) && target.can_do_sex()

/mob/living/carbon/human/proc/get_erp_panel_targets()
	var/list/targets = list()
	if(!can_open_erp_panel())
		return targets
	var/list/visible_targets = view(1, src)
	for(var/mob/living/carbon/human/target in visible_targets)
		if(!is_erp_panel_target(target, visible_targets))
			continue
		// Numbered labels keep identical names distinct without exposing real names or ckeys.
		var/label = "[length(targets) + 1]. [target == src ? "Yourself" : target.get_visible_name()]"
		targets[label] = target
	return targets

/mob/living/proc/can_do_sex()
	return TRUE

/// Shared helper to describe pits, load bearing code (worst proc in the codebase)
/datum/sex_controller/proc/get_armpit_description(mob/living/carbon/human/described)
	var/datum/bodypart_feature/pits/pit_hair = described?.get_bodypart_feature_of_slot(BODYPART_FEATURE_PITS)
	switch(pit_hair?.accessory_type)
		if(/datum/sprite_accessory/pits/trim)
			return pick("trimmed armpit", "stubbly armpit", "prickly armpit")
		if(/datum/sprite_accessory/pits/moderate)
			return pick("fluffy pit", "wispy-haired armpit", "downy armpit")
		if(/datum/sprite_accessory/pits/hairy)
			return pick("hairy pit", "unshaved pit", "bushy armpit")
		if(/datum/sprite_accessory/pits/extreme)
			return pick("jungle-bushed pit", "unkempt pit", "overgrown armpit")
	return "armpit"

/datum/sex_controller/proc/make_sucking_noise()
	if (!user || QDELETED(user) || !istype(user))
		return
	if(user.gender == FEMALE)
		playsound_erp(user, pick('sound/misc/mat/girlmouth (1).ogg','sound/misc/mat/girlmouth (2).ogg'), 25, TRUE, extrarange = 0)
	else
		playsound_erp(user, pick('sound/misc/mat/guymouth (1).ogg','sound/misc/mat/guymouth (2).ogg','sound/misc/mat/guymouth (3).ogg','sound/misc/mat/guymouth (4).ogg','sound/misc/mat/guymouth (5).ogg'), 35, TRUE, extrarange = 0)

/datum/sex_controller/proc/generic_sex_noise()
	if (!user || QDELETED(user) || !istype(user))
		return
	playsound_erp(user, 'sound/misc/mat/fingering.ogg', 30, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_controller/proc/intercourse_noise(atom/movable/target)
	if(!user || QDELETED(user) || !istype(user))
		return
	switch(force)
		if(SEX_FORCE_LOW)
			playsound_erp(target, pick('sound/misc/mat/intercourse/gentle (1).ogg','sound/misc/mat/intercourse/gentle (2).ogg','sound/misc/mat/intercourse/gentle (3).ogg'), 50, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		if(SEX_FORCE_MID)
			playsound_erp(target, pick('sound/misc/mat/intercourse/plap layer (1).ogg','sound/misc/mat/intercourse/plap layer (2).ogg','sound/misc/mat/intercourse/plap layer (3).ogg','sound/misc/mat/intercourse/plap layer (4).ogg'), 10, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			playsound_erp(target, pick('sound/misc/mat/intercourse/firm (1).ogg','sound/misc/mat/intercourse/firm (2).ogg','sound/misc/mat/intercourse/firm (3).ogg'), 50, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		if(SEX_FORCE_HIGH)
			playsound_erp(target, pick('sound/misc/mat/intercourse/plap layer (1).ogg','sound/misc/mat/intercourse/plap layer (2).ogg','sound/misc/mat/intercourse/plap layer (3).ogg','sound/misc/mat/intercourse/plap layer (4).ogg'), 30, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			var/datum/sex_action/action = SEX_ACTION(current_action)
			if(do_knot_action && action?.knot_on_finish)
				playsound_erp(target, pick('sound/misc/mat/intercourse/knotfuck (1).ogg','sound/misc/mat/intercourse/knotfuck (2).ogg','sound/misc/mat/intercourse/knotfuck (3).ogg','sound/misc/mat/intercourse/knotfuck (4).ogg'), 60, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			else
				playsound_erp(target, pick('sound/misc/mat/intercourse/rough (1).ogg','sound/misc/mat/intercourse/rough (2).ogg','sound/misc/mat/intercourse/rough (3).ogg'), 60, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		if(SEX_FORCE_EXTREME, SEX_FORCE_LUDICROUS)
			playsound_erp(target, pick('sound/misc/mat/intercourse/plap layer (1).ogg','sound/misc/mat/intercourse/plap layer (2).ogg','sound/misc/mat/intercourse/plap layer (3).ogg','sound/misc/mat/intercourse/plap layer (4).ogg'), 60, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			var/datum/sex_action/action = SEX_ACTION(current_action)
			if(do_knot_action && action?.knot_on_finish)
				playsound_erp(target, pick('sound/misc/mat/intercourse/knotfuck (1).ogg','sound/misc/mat/intercourse/knotfuck (2).ogg','sound/misc/mat/intercourse/knotfuck (3).ogg','sound/misc/mat/intercourse/knotfuck (4).ogg'), 60, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			else
				playsound_erp(target, pick('sound/misc/mat/intercourse/brutal (1).ogg','sound/misc/mat/intercourse/brutal (2).ogg','sound/misc/mat/intercourse/brutal (3).ogg'), 60, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		else
			playsound_erp(target, 'sound/misc/mat/segso.ogg', 50, TRUE, -2)

/datum/sex_controller/proc/outercourse_noise(atom/movable/target, wetness_layer = FALSE)
	if(!user || QDELETED(user) || !istype(user))
		return
	switch(force)
		if(SEX_FORCE_LOW)
			playsound_erp(target, pick('sound/misc/mat/outercourse/gentle (1).ogg','sound/misc/mat/outercourse/gentle (2).ogg','sound/misc/mat/outercourse/gentle (3).ogg'), 10, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		if(SEX_FORCE_MID)
			if(wetness_layer)
				playsound_erp(target, pick('sound/misc/mat/outercourse/wetness (1).ogg','sound/misc/mat/outercourse/wetness (2).ogg','sound/misc/mat/outercourse/wetness (3).ogg'), 10, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			playsound_erp(target, pick('sound/misc/mat/outercourse/firm (1).ogg','sound/misc/mat/outercourse/firm (2).ogg','sound/misc/mat/outercourse/firm (3).ogg'), 30, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		if(SEX_FORCE_HIGH)
			if(wetness_layer)
				playsound_erp(target, pick('sound/misc/mat/outercourse/wetness (1).ogg','sound/misc/mat/outercourse/wetness (2).ogg','sound/misc/mat/outercourse/wetness (3).ogg'), 20, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			playsound_erp(target, pick('sound/misc/mat/outercourse/rough (1).ogg','sound/misc/mat/outercourse/rough (2).ogg','sound/misc/mat/outercourse/rough (3).ogg'), 50, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		if(SEX_FORCE_EXTREME, SEX_FORCE_LUDICROUS)
			if(wetness_layer)
				playsound_erp(target, pick('sound/misc/mat/outercourse/wetness (1).ogg','sound/misc/mat/outercourse/wetness (2).ogg','sound/misc/mat/outercourse/wetness (3).ogg'), 30, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			playsound_erp(target, pick('sound/misc/mat/intercourse/plap layer (1).ogg','sound/misc/mat/intercourse/plap layer (2).ogg','sound/misc/mat/intercourse/plap layer (3).ogg','sound/misc/mat/intercourse/plap layer (4).ogg'), 30, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
			playsound_erp(target, pick('sound/misc/mat/outercourse/brutal (1).ogg','sound/misc/mat/outercourse/brutal (2).ogg'), 60, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
		else
			playsound_erp(target, 'sound/misc/mat/segso.ogg', 50, TRUE, -2)

/datum/sex_controller/proc/oralcourse_noise(atom/movable/target)
	if(!user || QDELETED(user) || !istype(user))
		return
	playsound_erp(target, pick('sound/misc/mat/oral (1).ogg','sound/misc/mat/oral (2).ogg','sound/misc/mat/oral (3).ogg','sound/misc/mat/oral (4).ogg','sound/misc/mat/oral (5).ogg','sound/misc/mat/oral (6).ogg','sound/misc/mat/oral (7).ogg'), 40, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)
	var/volume_layer = 1
	switch(force)
		if(SEX_FORCE_LOW)
			return
		if(SEX_FORCE_HIGH)
			volume_layer = 2
		if(SEX_FORCE_EXTREME, SEX_FORCE_LUDICROUS)
			volume_layer = 3
	volume_layer *= speed // speed is always between 1-6 (SEX_SPEED_MIN-SEX_SPEED_MAX)
	playsound_erp(target, pick('sound/misc/mat/saliva (1).ogg','sound/misc/mat/saliva (2).ogg','sound/misc/mat/saliva (3).ogg'), volume_layer, TRUE, -2, travel = SOUND_TRAVEL_LEAKING)

/datum/sex_controller/proc/try_do_pain_scream(mob/living/carbon/human/action_target, pain_amt) // for spiked chastity and other high-pain actions, try to make the target scream in pain. Chance increases with pain amount and action force.
	if(!action_target || QDELETED(action_target))
		return
	if(action_target.stat != CONSCIOUS)
		return
	if(do_subtle_action)
		return
	if(action_target.sexcon.last_moan + MOAN_COOLDOWN >= world.time)
		return

	var/scream_chance = min(max((pain_amt * 5) + (force * 5), 15), 75)
	if(!prob(scream_chance))
		return

	action_target.sexcon.last_moan = world.time
	// Male masochists moan in pleasure rather than screaming in pure agony.
	// Masochism is a charflaw addiction, not a trait — use has_flaw() instead of HAS_TRAIT().
	if(action_target.has_flaw(/datum/charflaw/addiction/masochist) && action_target.gender == MALE)
		playsound_erp(get_turf(action_target), pick('modular/sound/masomoans/masomoan1.ogg', 'modular/sound/masomoans/masomoan2.ogg', 'modular/sound/masomoans/masomoan3.ogg', 'modular/sound/masomoans/masomoan4.ogg', 'modular/sound/masomoans/masomoan5.ogg', 'modular/sound/masomoans/masomoan6.ogg'), 70, TRUE, 0, travel = SOUND_TRAVEL_LEAKING) // extrarange 0 is SOUND_RANGE. It stands in for a scream, so it carries like one
		return
	action_target.emote_erp("scream", travel = SOUND_TRAVEL_LEAKING)
	
/mob/living/carbon/human/proc/try_impregnate(mob/living/carbon/human/wife, orifice = SEX_PART_CUNT)
	var/obj/item/organ/testicles/testes = getorganslot(ORGAN_SLOT_TESTICLES)
	if(!testes || !wife || !is_virile())
		return
	if(orifice & SEX_PART_TAIL_MAW)
		var/obj/item/organ/tail/manticore/tail = get_manticore_tail(wife)
		if(tail)
			tail.impregnation_probability = roll_organ_impregnation(tail, tail.fertility, tail.impregnation_probability)
		return
	var/obj/item/organ/vagina/vag = wife.getorganslot(ORGAN_SLOT_VAGINA)
	if(!vag && !HAS_TRAIT(wife, TRAIT_BAOTHA_FERTILITY_BOON))
		if(!HAS_TRAIT(wife, TRAIT_OVERLY_FERTILE))
			return
	if(vag)
		vag.impregnation_probability = roll_organ_impregnation(vag, wife.is_fertile(SEX_PART_CUNT), vag.impregnation_probability)
	else
		var/prob_for_impreg = wife.mpreg_chance
		if(wife.sexcon.knotted_status)
			prob_for_impreg =  min(prob_for_impreg * 2, IMPREG_PROB_MAX)
		if(prob(prob_for_impreg))
			if(wife.mpreg)
				to_chat(wife, span_love("I feel a surge of warmth inside me again..."))
				return
			to_chat(wife, span_love("I feel a strange surge of warmth inside me... Am I pregnant?"))
			wife.mpreg = TRUE
			record_round_statistic(STATS_IMPREGNATIONS)
			wife.start_impregnation_production()
		else
			wife.mpreg_chance = min(prob_for_impreg + IMPREG_PROB_INCREMENT, IMPREG_PROB_MAX)

/// Both reproductive organs use the same math
/mob/living/carbon/human/proc/roll_organ_impregnation(obj/item/organ/reproductive_organ, fertile, current_probability)
	if(!fertile || !ishuman(reproductive_organ?.owner))
		return current_probability
	var/mob/living/carbon/human/receiver = reproductive_organ.owner
	var/chance = current_probability
	if(receiver.sexcon.knotted_status)
		chance = min(chance * 2, IMPREG_PROB_MAX)
	if(HAS_TRAIT(receiver, TRAIT_BAOTHA_FERTILITY_BOON))
		chance = min(chance * 2, IMPREG_PROB_MAX)
	else if(HAS_TRAIT(receiver, TRAIT_OVERLY_FERTILE))
		chance = min(chance * 2, IMPREG_PROB_MAX)
	if(prob(chance))
		if(reproductive_organ.be_impregnated(src))
			record_round_statistic(STATS_IMPREGNATIONS)
			receiver.start_impregnation_production()
		return IMPREG_PROB_DEFAULT
	return min(chance + IMPREG_PROB_INCREMENT, IMPREG_PROB_MAX)

/// A new pregnancy can activate either organ independently, including a tailmaw pregnancy.
/mob/living/carbon/human/proc/start_impregnation_production()
	var/obj/item/organ/vagina/womb = getorganslot(ORGAN_SLOT_VAGINA)
	if(womb?.egg_settings && womb.egg_settings["awaiting_impregnation"])
		womb.egg_settings["awaiting_impregnation"] = FALSE
		womb.next_egg_time = 0
		womb.process_egg_production()
		to_chat(src, span_love("I feel something stirring within my womb... I can feel eggs beginning to form."))

	var/obj/item/organ/breasts/breasts = has_breasts()
	if(!breasts?.lactates_on_impregnation)
		return
	breasts.lactates_on_impregnation = FALSE
	breasts.lactating = TRUE
	breasts.milk_stored = breasts.get_milk_capacity()
	to_chat(src, span_love("My breasts feel tender and heavy..."))

/mob/living/carbon/human/proc/get_highest_grab_state_on(mob/living/carbon/human/victim)
	var/grabstate = null
	if(r_grab && r_grab.grabbed == victim)
		if(grabstate == null || r_grab.grab_state > grabstate)
			grabstate = r_grab.grab_state
	if(l_grab && l_grab.grabbed == victim)
		if(grabstate == null || l_grab.grab_state > grabstate)
			grabstate = l_grab.grab_state
	return grabstate

//Used only for the rub ears action currently, changes messaging/arousal if target has nonhuman ears
/mob/living/carbon/human/proc/has_nonhuman_ears()
	if(HAS_TRAIT(src, TRAIT_KEENEARS))
		return TRUE

	var/obj/item/organ/ears/ears = getorganslot(ORGAN_SLOT_EARS)
	if(!ears)
		return FALSE

	if(!ears.accessory_type)
		return iself(src) || ishalfelf(src) || isdarkelf(src) || iswoodelf(src) || isgoblinp(src) || istabaxi(src) || iskobold(src) || isvulp(src) || islupian(src)

	if(!ispath(ears.accessory_type, /datum/sprite_accessory/ears))
		return FALSE

	return TRUE

/mob/living/carbon/human/proc/get_chest_word()
	var/obj/item/organ/breasts/chest = getorganslot(ORGAN_SLOT_BREASTS)
	if(chest?.is_pecs())
		return "pecs"
	return "breasts"

/datum/sex_controller/proc/Adjacent_Or_Closet(atom/neighbor)
	if(istype(user.loc, /obj/structure/closet) || istype(user.loc, /obj/structure/handcart) || istype(neighbor.loc, /obj/structure/closet) || istype(neighbor.loc, /obj/structure/handcart)) // within container
		return user.loc == neighbor.loc
	return user.Adjacent(neighbor)

/proc/add_cum_floor(turfu, do_big_puddle = FALSE, load_color)
	if(!turfu || !isturf(turfu))
		return
	var/obj/effect/decal/cleanable/coom/puddle = new /obj/effect/decal/cleanable/coom(turfu, load_color)
	if(do_big_puddle)
		var/obj/effect/decal/cleanable/coom/puddle_big = new /obj/effect/decal/cleanable/coom(turfu, load_color)
		if(puddle_big && puddle) // inherit pixel offset from first puddle
			puddle_big.pixel_x = puddle.pixel_x
			puddle_big.pixel_y = puddle.pixel_y

/// Collect floor spills into open liquid containers on this tile. Returns the amount collected.
/proc/collect_floor_fluid(turf/location, reagent_type, amount, load_color)
	if(!isturf(location) || amount <= 0)
		return 0
	var/remaining = amount
	var/list/fluid_data = load_color ? list("load_color" = load_color) : null
	for(var/obj/item/reagent_containers/container in location)
		if(!container.is_open_container())
			continue
		var/to_collect = min(remaining, container.reagents.maximum_volume - container.reagents.total_volume)
		if(to_collect <= 0 || !container.reagents.add_reagent(reagent_type, to_collect, fluid_data))
			continue
		remaining -= to_collect
		if(remaining <= 0)
			break
	return amount - remaining

/// Only uncollected fluid leaves a floor decal.
/proc/spill_floor_fluid(turf/location, reagent_type, amount, do_big_puddle = FALSE, load_color)
	if(!isturf(location) || amount <= 0)
		return 0
	var/collected = collect_floor_fluid(location, reagent_type, amount, load_color)
	if(collected < amount)
		add_cum_floor(location, do_big_puddle, load_color)
	return collected

/// Check donor consent when someone else causes milk to drip.
/mob/living/carbon/human/proc/drip_panel_milk(mob/living/carbon/human/actor, message_range = DEFAULT_MESSAGE_RANGE)
	if(!actor || (actor != src && !client?.prefs?.milkable))
		return
	var/obj/item/organ/breasts/breasts = getorganslot(ORGAN_SLOT_BREASTS)
	if(!istype(breasts) || !breasts.lactating || breasts.milk_stored <= 0)
		return
	var/turf/location = get_turf(src)
	if(!location || !breasts.roll_panel_milk_release())
		return
	var/milk_to_release = min(breasts.get_milk_release_limit(), breasts.milk_stored)
	breasts.milk_stored -= milk_to_release
	spill_floor_fluid(location, get_breast_milk_reagent(), milk_to_release)
	visible_message(span_notice("Milk drips from [src]'s [get_chest_word()]."), span_notice("I can feel milk drip from my [get_chest_word()]."), vision_distance = message_range)
