// Egg forming organs. A penis with egg settings is an ovipositor that implants its clutch into
// a partner on climax; a vagina with egg settings is an egg-laying womb. Both slowly form eggs
// from the owner's nutrition and can lay them through the Lay Eggs verb.

/obj/item/organ
	/// Egg settings from default_oviposition_settings(), null when this organ does not form eggs.
	var/list/egg_settings
	/// Eggs formed and waiting to be laid or implanted.
	var/eggs_stored = 0
	/// world.time the next egg finishes forming.
	var/next_egg_time = 0

/obj/item/organ/proc/set_egg_settings(list/new_settings)
	egg_settings = islist(new_settings) ? sanitize_oviposition_settings(new_settings) : null
	if(!egg_settings)
		eggs_stored = 0
		return
	eggs_stored = min(eggs_stored, egg_settings["clutch"])

/obj/item/organ/proc/get_oviposition_location_name()
	return name

/obj/item/organ/proc/process_egg_production()
	if(!egg_settings || !owner || owner.stat == DEAD)
		return
	if(ishuman(owner))
		var/mob/living/carbon/human/human_owner = owner
		human_owner.grant_egg_verbs()
	if(world.time < next_egg_time)
		return
	var/was_forming = next_egg_time > 0
	var/formation_time = HAS_TRAIT(owner, TRAIT_QUICK_EGG_PRODUCTION) ? OVI_EGG_FORM_TIME / OVI_QUICK_EGG_FORM_MULTIPLIER : OVI_EGG_FORM_TIME
	next_egg_time = world.time + formation_time
	if(!was_forming)
		return
	var/clutch = egg_settings["clutch"]
	if(eggs_stored >= clutch)
		return
	if(owner.nutrition < NUTRITION_LEVEL_STARVING + OVI_EGG_NUTRITION_COST)
		if(prob(25))
			to_chat(owner, span_warning("My [get_oviposition_location_name()] aches faintly. I need to eat before I can form more eggs."))
		return
	owner.adjust_nutrition(-OVI_EGG_NUTRITION_COST)
	eggs_stored++
	if(eggs_stored >= clutch)
		to_chat(owner, span_love("My [get_oviposition_location_name()] feels heavy and full. A clutch is ready."))

/// Lays stored eggs onto the owner's turf, optionally limited. Returns how many were laid.
/obj/item/organ/proc/lay_stored_eggs(limit = INFINITY)
	if(!owner || eggs_stored <= 0)
		return 0
	var/count = min(eggs_stored, max(0, limit))
	if(!count)
		return 0
	var/list/appearances = list()
	for(var/i in 1 to count)
		appearances += list(get_oviposition_egg_appearance(egg_settings, owner))
	eggs_stored -= count
	return spawn_oviposition_eggs(owner, appearances)

/obj/item/organ/penis/on_life()
	. = ..()
	process_egg_production()

/obj/item/organ/penis/get_oviposition_location_name()
	return "ovipositor"

/// Implants up to the given limit and the host's remaining capacity. Returns how many were implanted.
/obj/item/organ/penis/proc/implant_eggs(mob/living/carbon/human/host, limit, subtle = FALSE)
	if(!egg_settings || !owner || eggs_stored <= 0 || limit <= 0 || !istype(host) || host == owner)
		return 0
	if(!host.accepts_oviposition())
		return 0
	if(host.implanted_egg_count() >= OVI_HOST_MAX_EGGS)
		to_chat(owner, span_warning("[host] is already too full of eggs to take any more."))
		return 0
	var/count = host.receive_implanted_eggs(min(eggs_stored, limit), get_oviposition_egg_appearance(egg_settings, owner, host))
	if(!count)
		return 0
	eggs_stored -= count
	var/egg_text = count == 1 ? "an egg" : "[count] eggs"
	owner.oviposition_visible_message(span_love("[owner] pumps [egg_text] deep into [host]!"), span_love("I pump [egg_text] deep into [host]!"), vision_distance = subtle ? 1 : DEFAULT_MESSAGE_RANGE)
	to_chat(host, span_love("I feel [egg_text] settle heavily inside me."))
	return count

/obj/item/organ/vagina/on_life()
	. = ..()
	process_egg_production()

/obj/item/organ/vagina/get_oviposition_location_name()
	return "womb"

/mob/living/carbon/human/proc/refill_egg_clutches()
	var/refilled = FALSE
	for(var/slot in list(ORGAN_SLOT_PENIS, ORGAN_SLOT_VAGINA))
		var/obj/item/organ/egg_organ = getorganslot(slot)
		if(!egg_organ?.egg_settings)
			continue
		var/clutch = egg_organ.egg_settings["clutch"]
		if(egg_organ.eggs_stored < clutch)
			egg_organ.eggs_stored = clutch
			refilled = TRUE
	if(refilled)
		to_chat(src, span_notice("My eggs are replenished."))

/// Called from cum_into() once per climax. Ovipositors implant into whoever took the load.
/datum/sex_controller/proc/modular_try_oviposit(mob/living/carbon/human/receiver, orifice, subtle = FALSE)
	if(!orifice || !istype(receiver) || receiver == user)
		return
	var/obj/item/organ/penis/ovipositor = user.getorganslot(ORGAN_SLOT_PENIS)
	if(!ovipositor?.egg_settings || ovipositor.eggs_stored <= 0)
		return
	ovipositor.implant_eggs(receiver, user.climax_egg_count, subtle)

/// Called from ejaculate() when climaxing without a partner. Lays up to the chosen total.
/datum/sex_controller/proc/modular_lay_eggs_on_climax()
	if(!user.automatic_egg_laying)
		return
	var/laid = 0
	for(var/slot in list(ORGAN_SLOT_PENIS, ORGAN_SLOT_VAGINA))
		var/obj/item/organ/egg_organ = user.getorganslot(slot)
		if(egg_organ?.egg_settings)
			laid += egg_organ.lay_stored_eggs(user.climax_egg_count - laid)
	if(laid)
		var/egg_text = laid == 1 ? "an egg" : "[laid] eggs"
		user.oviposition_visible_message(span_love("[user] lays [egg_text]!"), span_love("I lay [egg_text]!"))

/mob/living/carbon/human/proc/accepts_oviposition()
	return !!client?.prefs?.allows_egg_implantation()

/mob/proc/can_view_oviposition()
	return !!client?.prefs?.oviposition_content

/// Filter bystanders while keeping the usual visibility rules and personal action feedback.
/mob/proc/oviposition_visible_message(message, self_message, vision_distance = DEFAULT_MESSAGE_RANGE)
	var/list/excluded = list()
	for(var/mob/viewer in get_local_message_hearers(vision_distance))
		if(viewer != src && viewer.client && !viewer.can_view_oviposition())
			excluded += viewer
	visible_message(message, self_message, vision_distance = vision_distance, ignored_mobs = excluded)
