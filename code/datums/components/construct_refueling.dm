/datum/component/construct_refueling
	var/energy_fraction
	var/fuel_sound = 'sound/items/flint.ogg'

/datum/component/construct_refueling/Initialize(fraction = 0.35, sound = 'sound/items/flint.ogg')
	if(!isitem(parent))
		return COMPONENT_INCOMPATIBLE

	energy_fraction = fraction
	fuel_sound = sound

	RegisterSignal(parent, COMSIG_ITEM_ATTACK, PROC_REF(on_attack))

/datum/component/construct_refueling/proc/on_attack(datum/source, mob/living/target, mob/living/user)
	SIGNAL_HANDLER
	if(!istype(user.used_intent, /datum/intent/use/feed_construct))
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
		if(!do_mob(user, target, 3 SECONDS))
			return

		if(!can_refuel(source, target, user) || !try_add_energy(target))
			return

		user.visible_message(span_notice("[user] presses [source] against [target]."), span_notice("I press [source] against [target]."))
		to_chat(target, span_notice("I absorb [source], feeling my energy return."))

	playsound(get_turf(target), fuel_sound, rand(30,60), TRUE)
	qdel(source)

/datum/component/construct_refueling/proc/can_refuel(obj/item/source, mob/living/target, mob/living/user)
	return !QDELETED(src) && !QDELETED(source) && !QDELETED(target) && !QDELETED(user) && target.construct && target.stat != DEAD && user.stat == CONSCIOUS && user.is_holding(source) && (target == user || user.Adjacent(target))

/datum/component/construct_refueling/proc/try_add_energy(mob/living/target)
	var/energy_before = target.energy
	target.energy_add(target.max_energy * energy_fraction, award_athletics_xp = FALSE)
	return target.energy > energy_before
