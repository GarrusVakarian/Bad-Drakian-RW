/obj/item/net
	name = "net"
	desc = "A weighed net used to entrap foes. Can be thrown to ensnare a target's legs and slow them down. Victims can struggle out of it and it will fall off after a short time."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "net"
	slot_flags = ITEM_SLOT_HIP|ITEM_SLOT_WRISTS
	force = 10
	throwforce = 5
	w_class = WEIGHT_CLASS_SMALL
	icon_state = "net"
	slipouttime = 2 SECONDS //ideally you're using this to catch a dodger, not in the middle of combat
	legcuff_slowdown = 3
	gender = NEUTER
	throw_speed = 2
	inv_storage_delay = 2 SECONDS
	var/knockdown = 0

/obj/item/net/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_ITEM_DROPPED, PROC_REF(on_drop))
	RegisterSignal(src, COMSIG_MOVABLE_POST_THROW, PROC_REF(on_net_throw))

/obj/item/net/proc/on_net_throw(datum/source, datum/thrownthing/flight)
	SIGNAL_HANDLER
	var/atom/target = flight.initial_target?.resolve()
	var/atom/thrower = flight.get_thrower()
	if(!isliving(target) || !flight.dist_x || flight.target_turf?.z != z || thrower?.z != z)
		return
	flight.through_target = TRUE
	// Spread dist_y minor steps over dist_x + dist_y cardinal moves.
	flight.diagonal_error = (flight.dist_x - flight.dist_y) / 2

/obj/item/net/proc/on_drop()
	remove_effect()

/obj/item/net/proc/remove_effect()
	if(iscarbon(loc))
		var/mob/living/carbon/M = loc
		if(M.legcuffed == src)
			M.set_legcuffed(null)
			forceMove(M.loc)

/obj/item/net/throw_at(atom/target, range, speed, mob/thrower, spin=1, diagonals_first = 0, datum/callback/callback)
	playsound(src.loc,'sound/combat/bolathrow.ogg', 75, TRUE)
	return ..()

/obj/item/net/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(throwingdatum?.through_target && !isliving(hit_atom))
		var/mob/thrower = throwingdatum.get_thrower()
		if(thrower)
			to_chat(thrower, span_warning("My net misses!"))
	if(..() || !iscarbon(hit_atom))
		return
	ensnare(hit_atom, throwingdatum?.get_thrower())
	// Nets always fall off after 10 seconds resist or not, so that the advantage it brings you is limited
	// Being hit by a net and instalossing isn't fun for anyone because removing can be interrupted
	addtimer(CALLBACK(src, PROC_REF(auto_release)), 10 SECONDS, TIMER_OVERRIDE|TIMER_UNIQUE)

/obj/item/net/proc/auto_release()
	if(iscarbon(loc))
		var/mob/living/carbon/C = loc
		if(C.legcuffed == src)
			C.visible_message(span_warning("[C] slips free of \the [src]!"), span_notice("I slip free of \the [src]!"), blind_cue = "I hear someone slip free of a net!")
	remove_effect()

/obj/item/net/proc/ensnare(mob/living/carbon/C, mob/user)
	if(!C.legcuffed && C.get_num_legs(FALSE) >= 2)
		visible_message("<span class='danger'>\The [src] ensnares [C]!</span>", blind_cue = "I hear a net wrap around someone!")
		forceMove(C)
		C.set_legcuffed(src, user)
		SSblackbox.record_feedback("tally", "handcuffs", 1, type)
		to_chat(C, "<span class='danger'>\The [src] entraps you!</span>")
		C.Knockdown(knockdown)
		C.apply_status_effect(/datum/status_effect/debuff/netted)
		playsound(src, 'sound/combat/bolasnap.ogg', 50, TRUE)

// Failsafe in case the item somehow ends up being destroyed
/obj/item/net/Destroy()
	remove_effect()
	return ..()
