/datum/component/construct_refueling
	var/energy_fraction
	var/feed_on_click
	var/fuel_sound = 'sound/items/flint.ogg'

/datum/component/construct_refueling/Initialize(fraction = 0.35, sound = 'sound/items/flint.ogg', feed_on_click = FALSE)
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE

	energy_fraction = fraction
	src.feed_on_click = feed_on_click
	fuel_sound = sound

	RegisterSignal(parent, COMSIG_ITEM_ATTACK, PROC_REF(on_attack))

/datum/component/construct_refueling/proc/on_attack(datum/source, mob/living/target, mob/living/user)
	SIGNAL_HANDLER
	if(feed_on_click)
		if(user.cmode || !target.construct)
			return
	else if(!istype(user.used_intent, /datum/intent/use/feed_construct))
		return

	INVOKE_ASYNC(src, PROC_REF(refuel_construct), source, target, user)
	return COMPONENT_ITEM_NO_ATTACK

/datum/component/construct_refueling/proc/refuel_construct(obj/item/source, mob/living/target, mob/living/user)
	if(!can_refuel(source, target, user))
		if(!QDELETED(user) && !QDELETED(target))
			to_chat(user, span_warning("I cannot refuel [target] right now."))
		return
	if(target.energy >= target.max_energy)
		to_chat(user, span_notice((target == user ? "I am already fully charged." : "[target] is already fully charged.")))
		return
	if(target == user)
		if(!try_add_energy(user))
			return
		user.visible_message(span_notice("[user] puts [source] against [user.p_their()] frame and absorbs it."), span_notice("I absorb [source], feeling my energy return."))
	else
		user.visible_message(span_notice("[user] attempts to press [source] to [target]."), span_notice("I attempt to press [source] to [target]."))
		if(!do_mob(user, target, 3 SECONDS, extra_checks = CALLBACK(src, PROC_REF(can_refuel), source, target, user)))
			return

		if(!can_refuel(source, target, user) || !try_add_energy(target))
			return

		user.visible_message(span_notice("[user] presses [source] against [target]."), span_notice("I press [source] against [target]."))
		to_chat(target, span_notice("I absorb [source], feeling my energy return."))

	playsound(get_turf(target), fuel_sound, rand(30,60), TRUE)
	qdel(source)

/datum/component/construct_refueling/proc/can_refuel(obj/item/source, mob/living/target, mob/living/user)
	if(QDELETED(src) || QDELETED(source) || QDELETED(target) || QDELETED(user) || !target.construct || target.stat == DEAD || user.stat != CONSCIOUS || user.cmode || !user.is_holding(source))
		return FALSE
	return target == user || (user.Adjacent(target) && (target in view(1, user)))

/datum/component/construct_refueling/proc/try_add_energy(mob/living/target)
	var/energy_before = target.energy
	target.energy_add(target.max_energy * energy_fraction, award_athletics_xp = FALSE)
	return target.energy > energy_before


/mob/living/proc/can_recharge_construct_core()
	return energy < max_energy && !HAS_TRAIT(src, TRAIT_INFINITE_ENERGY) && !HAS_TRAIT(src, TRAIT_INFINITE_STAMINA)

/mob/living/proc/can_repair_construct_frame()
	if(!(status_flags & GODMODE))
		if(getOxyLoss() > 0 || getToxLoss() > 0 || getOrganLoss(ORGAN_SLOT_BRAIN) > 0 || getCloneLoss() > 0)
			return TRUE
		if(!iscarbon(src))
			if(getBruteLoss() > 0 || getFireLoss() > 0)
				return TRUE
		else if(!is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed) && !(HAS_TRAIT(src, TRAIT_SILVER_WEAK) && !has_status_effect(STATUS_EFFECT_ANTIMAGIC) && is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder)))
			var/mob/living/carbon/frame = src
			for(var/obj/item/bodypart/part as anything in frame.bodyparts)
				if(part.status == BODYPART_ORGANIC && (part.brute_dam > 0 || part.burn_dam > 0))
					return TRUE
	for(var/datum/wound/wound as anything in get_wounds())
		if(wound.whp > 0 && !istype(wound, /datum/wound/jammed) && !istype(wound, /datum/wound/integrity))
			return TRUE
	return FALSE

/obj/item/proc/feed_construct_mineral(mob/living/target, mob/living/user)
	if(!can_feed_construct_mineral(target, user))
		return
	if(GetComponent(/datum/component/quest_object))
		to_chat(user, span_warning("[src] is marked for a quest and should not be absorbed."))
		return
	var/is_gem = istype(src, /obj/item/roguegem)
	if(is_gem && (istype(src, /obj/item/roguegem/oyster) || istype(src, /obj/item/roguegem/chitin) || istype(src, /obj/item/roguegem/houndgem)))
		to_chat(user, span_warning("[src] cannot charge a Construct's core."))
		return
	if(!(is_gem ? target.can_recharge_construct_core() : target.can_repair_construct_frame()))
		to_chat(user, span_notice("[target]'s frame has no need of [src] right now."))
		return
	var/is_ingot = istype(src, /obj/item/ingot)
	var/feed_time = target != user ? 3 SECONDS : (is_gem || is_ingot ? 12 SECONDS : 0)
	if(feed_time)
		to_chat(user, span_notice("I begin pressing [src] into [target]'s frame."))
		if(!do_after(user, feed_time, target = target) || !can_feed_construct_mineral(target, user) || GetComponent(/datum/component/quest_object))
			return
		if(!(is_gem ? target.can_recharge_construct_core() : target.can_repair_construct_frame()))
			return

	var/strength = 0
	var/body_factor = 0
	if(!is_gem)
		var/mineral_value = max(0, get_real_price())
		strength = is_ingot ? 9 + 1.5 * mineral_value : 5 + 1.25 * mineral_value
		body_factor = is_ingot ? 0.2 : 0.15
	if(!target.apply_status_effect(/datum/status_effect/buff/rockmuncher, strength, body_factor, is_gem ? 500 : 0))
		return
	target.visible_message(span_notice("[src] merges with [target]'s frame."), span_notice("I absorb [src] into my frame."))
	playsound(get_turf(target), 'sound/items/flint.ogg', 40, TRUE)
	qdel(src)

/obj/item/proc/can_feed_construct_mineral(mob/living/target, mob/living/user)
	if(QDELETED(src) || QDELETED(target) || QDELETED(user) || !target.construct || target.stat == DEAD || user.incapacitated() || user.cmode || !user.is_holding(src))
		return FALSE
	if(target != user && (!user.Adjacent(target) || !(target in view(1, user))))
		return FALSE
	if(target.has_status_effect(/datum/status_effect/buff/rockmuncher))
		to_chat(user, span_notice("[target]'s frame is still absorbing the last mineral."))
		return FALSE
	return TRUE
