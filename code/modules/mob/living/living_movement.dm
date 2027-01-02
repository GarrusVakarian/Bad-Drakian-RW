/// A real carried passenger, including the one-tile gap during normal Move.
/mob/living/proc/get_mountable_mount()
	if(!ishuman(buckled) || !isturf(loc) || !isturf(buckled.loc))
		return null
	if(HAS_TRAIT(buckled, TRAIT_PONYGIRL_RIDEABLE) && (src in buckled.buckled_mobs) && z == buckled.z && get_dist(src, buckled) <= 1)
		return buckled
	return null

/mob/living/Moved()
	. = ..()
	// A dance swap also moves us away from the opening we were looking through.
	if(!active_partner_dance?.swapping || vertical_view_target)
		stop_looking()
	update_turf_movespeed(loc)
	update_pixel_shifting(TRUE)
//	if(m_intent == MOVE_INTENT_RUN)
//		consider_ambush()

/mob/living/setDir(newdir, ismousemovement)
	. = ..()
	if(ismousemovement)
		update_pixel_shifting()

/mob/living/proc/update_pixel_shifting(moved = FALSE)
	if(moved)
		unpixel_shift()

/mob/living/CanPass(atom/movable/mover, turf/target)
	if(!mover)
		return ..()
	if((mover.pass_flags & PASSMOB))
		return TRUE
	if(active_partner_dance?.swapping && (mover == active_partner_dance.leader || mover == active_partner_dance.partner))
		return TRUE
	if(istype(mover, /obj/projectile))
		var/obj/projectile/P = mover
		return !P.can_hit_target(src, P.permutated, src == P.original, TRUE)
	// Riders and their mount must pass each other even during a jump/throw.
	if(buckled == mover || (mover in buckled_mobs))
		return TRUE
	if(mover?.throwing)
		return (!density || !(mobility_flags & MOBILITY_STAND) || wallpressed || (mover.throwing.get_thrower() == src && !ismob(mover)))
	if(ismob(mover))
		if(isliving(mover))
			var/mob/living/M = mover
			if(M.wallpressed)
				return !wallpressed
	return (!density || wallpressed || !(mobility_flags & MOBILITY_STAND))

/mob/living/toggle_move_intent()
	. = ..()
	update_move_intent_slowdown()

/mob/living/toggle_rogmove_intent()
	. = ..()
	update_move_intent_slowdown()
	if(HAS_TRAIT(src, TRAIT_PONYGIRL_RIDEABLE))
		for(var/mob/living/rider in buckled_mobs)
			rider.refresh_movement_buttons()
/*
/mob/living/update_sneak_invis()
	if(m_intent = MOVE_INTENT_SNEAK)
*/
/mob/living/def_intent_change()
	. = ..()
	update_move_intent_slowdown()

/mob/living/update_config_movespeed()
	update_move_intent_slowdown()
	return ..()

/mob/living/proc/update_move_intent_slowdown()
	var/mod = 0
	switch(m_intent)
		if(MOVE_INTENT_WALK)
			mod = CONFIG_GET(number/movedelay/walk_delay)
		if(MOVE_INTENT_RUN)
			mod = CONFIG_GET(number/movedelay/run_delay)
		if(MOVE_INTENT_SNEAK)
			if(HAS_TRAIT(src, TRAIT_LIGHT_STEP))
				mod = CONFIG_GET(number/movedelay/walk_delay) * 1.3
			else
				mod = 6

		if(MOVE_INTENT_SNEAK)
			var/base_walk = CONFIG_GET(number/movedelay/walk_delay)
			var/default_delay = 6
			if(HAS_TRAIT(src, TRAIT_LIGHT_STEP))
				default_delay = base_walk * 1.3
			var/skill = get_skill_level(/datum/skill/misc/sneaking)
			var/skill_mod = 1.6 - (skill * 0.1)
			var/skill_delay = base_walk * skill_mod
			mod = min(default_delay, skill_delay)


	var/spdchange = (10 - STASPD) * MOVESPEED_DELAY_PER_SPEED_POINT
	var/speed_limit = HAS_TRAIT(src, TRAIT_UNCAPPED_SPEED) ? -2 : -0.5
	spdchange = clamp(spdchange, speed_limit, 1)  //if this is not clamped, maniacs will run at unfathomable speed
	mod = max(mod+spdchange, 0.1)
	//maximum speed is achieved at 15spd, everything else results in insanity
	add_movespeed_modifier(MOVESPEED_ID_MOB_WALK_RUN_CONFIG_SPEED, TRUE, 100, override = TRUE, multiplicative_slowdown = mod)

/mob/living/proc/update_turf_movespeed(turf/open/T)
	if(!isopenturf(T))
		remove_movespeed_modifier(MOVESPEED_ID_LIVING_TURF_SPEEDMOD)
		return
	if((movement_type & (FLYING|FLOATING)) || flying)
		remove_movespeed_modifier(MOVESPEED_ID_LIVING_TURF_SPEEDMOD)
		return
	if(SEND_SIGNAL(src, COMSIG_LIVING_UPDATE_TURF_MOVESPEED) & TURF_MOVESPEED_BLOCKED)
		return
	var/usedslow = 0
	if(!HAS_TRAIT(src, TRAIT_TRAM_MOVER))
		usedslow = T.get_slowdown(src)
	if(usedslow != 0)
		add_movespeed_modifier(MOVESPEED_ID_LIVING_TURF_SPEEDMOD, update=TRUE, priority=100, override=TRUE, multiplicative_slowdown=usedslow, movetypes=GROUND)
	else
		remove_movespeed_modifier(MOVESPEED_ID_LIVING_TURF_SPEEDMOD)

/turf/open
	var/mob_overlay

/turf/open/proc/get_mob_overlay()
	return mob_overlay

/mob/living/proc/update_charging_movespeed(datum/intent/I)
	if(I)
		add_movespeed_modifier(MOVESPEED_ID_CHARGING, update=TRUE, priority=100, override=TRUE, multiplicative_slowdown=I.charging_slowdown, movetypes=GROUND)
	else
		remove_movespeed_modifier(MOVESPEED_ID_CHARGING)

/mob/living/proc/update_pull_movespeed()
	if(pulling)
		if(pulling != src)
			if(isliving(pulling))
				var/mob/living/L = pulling
				if((!slowed_by_drag || (L.mobility_flags & MOBILITY_STAND) || L.buckled || grab_state >= GRAB_AGGRESSIVE) && !(isseelie(src)))
					remove_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING)
					return
				add_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING, multiplicative_slowdown = PULL_PRONE_SLOWDOWN)
				return
			if(isobj(pulling))
				var/obj/structure/S = pulling
				if(!slowed_by_drag || !S.drag_slowdown)
					remove_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING)
					return
				add_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING, multiplicative_slowdown = S.drag_slowdown)
				return

	remove_movespeed_modifier(MOVESPEED_ID_BULKY_DRAGGING)

/mob/living/proc/held_for_climb()
	for(var/obj/item/grabbing/grip in grabbedby)
		var/mob/living/holder = grip.grabbee
		if(holder != src && !QDELETED(holder) && (grip in holder.held_items))
			return TRUE
	return FALSE

/// Use the existing action lock and keep mounted steering checks throughout the climb.
/mob/living/proc/wait_for_climb(delay, atom/target, datum/callback/pilot_check, mob/living/rider, start_sound, start_message, self_message, sound_from_target = FALSE)
	if(doing || mid_climb || climb_interrupted || rider?.doing)
		return FALSE
	if(held_for_climb())
		to_chat(src, span_warning("I can't climb while I'm being held!"))
		for(var/mob/living/passenger in buckled_mobs)
			to_chat(passenger, span_warning("I can't climb while my mount is being held!"))
		return FALSE
	for(var/mob/living/passenger in buckled_mobs)
		if(passenger.held_for_climb())
			to_chat(passenger, span_warning("I can't climb while I'm being held!"))
			to_chat(src, span_warning("I can't climb while my rider is being held!"))
			return FALSE
	mid_climb = TRUE
	if(start_sound)
		playsound(sound_from_target ? target : src, start_sound, 100, !sound_from_target)
	if(start_message)
		var/mob/living/speaker = rider ? rider : src
		speaker.visible_message(start_message, self_message)
	var/datum/callback/check = CALLBACK(src, PROC_REF(climb_check), pilot_check)
	if(target == src && !rider)
		. = do_mob(src, src, delay, extra_checks = check)
	else
		. = do_after(rider ? rider : src, delay, needhand = !rider, target = target, extra_checks = check)
	. = . && !QDELETED(src) && climb_check(pilot_check)
	mid_climb = FALSE
	climb_interrupted = FALSE

/mob/living/proc/climb_check(datum/callback/pilot_check)
	return mid_climb && (!pilot_check || pilot_check.Invoke())

/// Mounted climbs keep the action state on the mount, even when the rider controls it.
/mob/living/proc/interrupt_climb()
	if(!mid_climb)
		var/mob/living/mount = buckled
		if(istype(mount) && mount.mid_climb && (src in mount.buckled_mobs))
			mount.interrupt_climb()
		return
	mid_climb = FALSE
	climb_interrupted = TRUE
	playsound(src, 'sound/combat/swingdelay_disrupted.ogg', 100, TRUE)
	visible_message(span_warning("[src]'s grip is broken!"), span_warning("My grip is broken!"))

/mob/living/setMovetype(newval)
	var/landed = (movement_type & FLYING) && !(newval & FLYING)
	. = ..()
	if(landed)
		check_ground_traps()

/// Use airborne entry rules during a climb without clearing innate flight or other movement flags.
/mob/living/proc/move_during_climb(turf/destination, prevent_fall)
	if(!prevent_fall || is_flying())
		return forceMove(destination)

	movement_type |= FLYING
	. = forceMove(destination)
	if(!QDELETED(src))
		setMovetype(movement_type & ~FLYING)
		if(isopenspace(loc) && HAS_TRAIT(src, TRAIT_WOODWALKER))
			update_turf_movespeed(loc)

/mob/living/can_zFall(turf/T, levels)
	// A passenger shares the mount's fall; do not start a separate fall while
	// the mount is jumping or holding onto a wall.
	if(ishuman(buckled) && HAS_TRAIT(buckled, TRAIT_PONYGIRL_RIDEABLE) && loc == buckled.loc && (src in buckled.buckled_mobs))
		return FALSE
	if(HAS_TRAIT(src, TRAIT_WOODWALKER) && !HAS_TRAIT(src, TRAIT_DEADITE)) //Zombies just fall through leaves, we're not doing that. Stop.
		for(var/leaf in T.contents)
			if(istype(leaf, /obj/structure/flora/newleaf))
				return FALSE
	return ..()

/mob/living/canZMove(dir, turf/target)
	return can_zTravel(target, dir) && (movement_type & FLYING)
