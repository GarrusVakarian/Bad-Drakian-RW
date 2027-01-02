/datum/component/taur_mount
	var/obj/item/natural/saddle/saddle
	var/mob/living/carbon/rider
	var/mob/living/carbon/underbelly_captive
	var/obj/item/rope/underbelly_restraint
	var/turf/underbelly_travel_destination
	var/walk_sound_cooldown = 0
	var/walk_verb_cooldown = 0

/mob/living/carbon/human/proc/can_carry_underbelly()
	return get_taur_tail() || istype(dna?.species, /datum/species/dragon)

/datum/component/taur_mount/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE
	var/mob/living/carbon/human/H = parent
	if(!H.can_carry_underbelly())
		return COMPONENT_INCOMPATIBLE

	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(on_taur_moved))
	RegisterSignal(parent, COMSIG_MOVABLE_UNBUCKLE, PROC_REF(on_taur_unbuckle))
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_taur_death))
	if(H.get_taur_tail())
		RegisterSignal(parent, COMSIG_CLICK_ALT, PROC_REF(on_alt_click))

/datum/component/taur_mount/Destroy()
	if(underbelly_captive)
		force_untie_underbelly()
	if(rider)
		dismount_saddle(rider)
	if(saddle && !QDELETED(saddle))
		var/atom/A = parent
		saddle.forceMove(get_turf(A))
		saddle = null
	if(ishuman(parent))
		var/mob/living/carbon/human/H = parent
		H.buckle_lying = FALSE
	return ..()

/datum/component/taur_mount/proc/on_taur_qdel(datum/source)
	if(underbelly_captive)
		force_untie_underbelly()
	if(rider)
		dismount_saddle(rider)
	if(saddle && !QDELETED(saddle))
		saddle.forceMove(get_turf(parent))
		saddle = null

/datum/component/taur_mount/proc/on_taur_death(datum/source, gibbed)
	if(rider)
		dismount_saddle(rider)
	if(underbelly_captive)
		force_untie_underbelly()

/datum/component/taur_mount/proc/on_taur_unbuckle(datum/source, mob/living/M, force = FALSE)
	if(M == rider)
		rider.reset_offsets("taur_saddle")
		rider.updating_glide_size = TRUE
		rider = null
		playsound(get_turf(parent), 'sound/foley/saddledismount.ogg', 80, TRUE)
	else if(M == underbelly_captive)
		force_untie_underbelly()

/datum/component/taur_mount/proc/fit_saddle(obj/item/natural/saddle/S, mob/user)
	var/mob/living/carbon/human/H = parent
	if(saddle)
		if(user)
			to_chat(user, span_warning("[H] already has a saddle fitted."))
		return FALSE
	if(H.has_buckled_mobs())
		if(user)
			to_chat(user, span_warning("Someone is already on [H]."))
		return FALSE
	if(user)
		user.visible_message(span_notice("[user] starts fitting [S] onto [H]..."), span_notice("I start fitting [S] onto [H]..."))
		if(!do_after(user, 40, target = H))
			return FALSE
		user.dropItemToGround(S)
	S.forceMove(H)
	saddle = S
	playsound(H.loc, 'sound/foley/saddledismount.ogg', 100, FALSE)
	if(user)
		user.visible_message(span_notice("[user] secures [S] onto [H]'s back."), span_notice("I secure [S] onto [H]'s back."))
	return TRUE

/datum/component/taur_mount/proc/remove_saddle(mob/user)
	var/mob/living/carbon/human/H = parent
	if(!saddle)
		return FALSE
	if(rider)
		if(user)
			to_chat(user, span_warning("I can't remove [H]'s saddle while [rider] is sitting on it!"))
		return FALSE
	if(user)
		user.visible_message(span_notice("[user] starts undoing [H]'s saddle."), span_notice("I start undoing [H]'s saddle."))
		if(!do_after(user, 30, target = H))
			return FALSE
	var/obj/item/natural/saddle/S = saddle
	saddle = null
	S.forceMove(get_turf(H))
	if(user)
		user.put_in_hands(S)
		user.visible_message(span_notice("[user] removes [H]'s saddle."), span_notice("I remove [H]'s saddle."))
	playsound(H.loc, 'sound/foley/saddledismount.ogg', 100, TRUE)
	return TRUE

/datum/component/taur_mount/proc/mount_saddle(mob/living/carbon/M)
	var/mob/living/carbon/human/H = parent
	if(!saddle)
		to_chat(M, span_warning("[H] doesn't have a saddle to sit on."))
		return FALSE
	if(rider)
		to_chat(M, span_warning("[rider] is already sitting on [H]'s saddle."))
		return FALSE
	if(M == H || M == underbelly_captive)
		return FALSE
	if(!H.buckle_mob(M, TRUE, TRUE, -1))
		return FALSE
	H.buckle_lying = -1
	qdel(H.GetComponent(/datum/component/riding/human))
	rider = M
	M.set_glide_size(H.glide_size)
	M.updating_glide_size = FALSE
	playsound(H.loc, 'sound/foley/saddledismount.ogg', 90, TRUE)
	M.visible_message(span_notice("[M] climbs into [H]'s saddle."), span_notice("I climb into [H]'s saddle."))
	update_taur_passengers()
	return TRUE

/datum/component/taur_mount/proc/dismount_saddle(mob/living/carbon/M)
	var/mob/living/carbon/human/H = parent
	if(rider != M)
		return FALSE
	rider = null
	M.reset_offsets("taur_saddle")
	M.updating_glide_size = TRUE
	H.unbuckle_mob(M, force = TRUE)
	playsound(H.loc, 'sound/foley/saddledismount.ogg', 90, TRUE)
	return TRUE

/datum/component/taur_mount/proc/tie_underbelly(mob/living/carbon/C, obj/item/rope/R, mob/user)
	var/mob/living/carbon/human/H = parent
	if(!istype(C) || !istype(R))
		return FALSE
	if(C == H || C == rider)
		if(user)
			to_chat(user, span_warning("I can't tie [C] under [H]."))
		return FALSE
	if(underbelly_captive)
		if(user)
			to_chat(user, span_warning("[underbelly_captive] is already tied under [H]'s belly!"))
		return FALSE

	var/is_chain = istype(R, /obj/item/rope/chain)
	var/restraint_name = is_chain ? "chains" : "ropes"
	if(user)
		user.visible_message(
			span_danger("[user] starts tying [C]'s hands and feet under [H]'s belly with [R]!"),
			span_notice("I start tying [C]'s hands and feet under [H]'s belly with [R]...")
		)
		if(!do_after(user, 35, target = C))
			return FALSE

		if(QDELETED(src) || QDELETED(user) || QDELETED(H) || user.pulling != C || !user.is_holding(R) || !user.Adjacent(H))
			return FALSE

	if(QDELETED(H) || QDELETED(C) || QDELETED(R) || H.stat == DEAD || !H.can_carry_underbelly() || H.has_status_effect(/datum/status_effect/debuff/dragon_flight))
		return FALSE
	if(underbelly_captive || C.buckled || H.buckled || H.has_buckled_mobs())
		return FALSE
	if(C.loc != H.loc || !isturf(H.loc))
		if(user)
			to_chat(user, span_warning("[C] must be on the same tile as [H]."))
		return FALSE
	if(!H.buckle_mob(C, TRUE, TRUE, -1))
		return FALSE
	if(user && !user.temporarilyRemoveItemFromInventory(R))
		H.unbuckle_mob(C, force = TRUE)
		return FALSE

	// Replace the piggyback positioning. The normal riding component won't receive unbuckle.
	qdel(H.GetComponent(/datum/component/riding/human))
	C.reset_offsets("riding")
	R.forceMove(H)
	underbelly_restraint = R
	underbelly_captive = C
	RegisterSignal(R, list(COMSIG_QDELETING, COMSIG_MOVABLE_MOVED), PROC_REF(on_restraint_removed))

	// Restrain hands if not already restrained
	if(!C.handcuffed)
		C.handcuffed = R
		C.update_handcuffed()

	if(user?.pulling == C)
		user.stop_pulling()

	C.set_resting(TRUE, silent = TRUE)
	C.set_glide_size(H.glide_size)
	C.updating_glide_size = FALSE

	playsound(H.loc, R.cuffsound ? R.cuffsound : 'sound/foley/dropsound/cloth_drop.ogg', 80, TRUE)
	C.visible_message(
		span_danger("[user ? user : H] secures [C]'s hands and feet to [H]'s underbelly with [restraint_name]!"),
		span_userdanger("My hands and feet are tied securely beneath [H]'s underbelly!")
	)
	update_taur_passengers()
	return TRUE

/datum/component/taur_mount/proc/on_restraint_removed(obj/item/rope/R)
	SIGNAL_HANDLER
	if(R == underbelly_restraint && (QDELETED(R) || R.loc != parent))
		force_untie_underbelly()

/datum/component/taur_mount/proc/untie_underbelly(mob/user)
	var/mob/living/carbon/human/H = parent
	if(!underbelly_captive)
		return FALSE
	var/mob/living/carbon/C = underbelly_captive
	if(user)
		user.visible_message(span_notice("[user] starts untying [C] from under [H]'s belly..."), span_notice("I start untying [C] from under [H]'s belly..."))
		if(!do_after(user, 25, target = C))
			return FALSE
		if(QDELETED(src) || QDELETED(user) || user.incapacitated() || user.restrained() || underbelly_captive != C || !user.Adjacent(H))
			return FALSE
	return force_untie_underbelly(user)

/datum/component/taur_mount/proc/force_untie_underbelly(mob/user = null)
	var/mob/living/carbon/human/H = parent
	if(!underbelly_captive)
		return FALSE
	var/mob/living/carbon/C = underbelly_captive

	underbelly_captive = null
	if(underbelly_restraint)
		var/obj/item/rope/R = underbelly_restraint
		underbelly_restraint = null
		UnregisterSignal(R, list(COMSIG_QDELETING, COMSIG_MOVABLE_MOVED))
		if(C.handcuffed == R)
			C.handcuffed = null
			C.update_handcuffed()
		if(C.legcuffed == R)
			C.set_legcuffed(null)
		if(!QDELETED(R) && R.loc == H)
			R.forceMove(get_turf(H))
			if(user)
				user.put_in_hands(R)

	H.remove_movespeed_modifier(MOVESPEED_ID_HUMAN_CARRYING)
	C.reset_offsets("taur_underbelly")
	INVOKE_ASYNC(C, TYPE_PROC_REF(/mob/living, set_resting), FALSE, TRUE)
	C.updating_glide_size = TRUE
	if(C in H.buckled_mobs)
		H.unbuckle_mob(C, force = TRUE)

	if(user)
		user.visible_message(span_notice("[user] unties [C] from under [H]'s belly."), span_notice("I untie [C] from under [H]'s belly."))
	return TRUE

/datum/component/taur_mount/proc/update_taur_passengers()
	var/mob/living/carbon/human/H = parent
	if(rider && (rider in H.buckled_mobs))
		rider.setDir(H.dir)
		rider.layer = H.layer + 0.1
		rider.set_mob_offsets("taur_saddle", _x = 0, _y = 10)
	if(underbelly_captive && (underbelly_captive in H.buckled_mobs))
		if(!underbelly_captive.resting)
			INVOKE_ASYNC(underbelly_captive, TYPE_PROC_REF(/mob/living, set_resting), TRUE, TRUE)
		underbelly_captive.setDir(H.dir)
		underbelly_captive.layer = H.layer - 0.1
		underbelly_captive.set_mob_offsets("taur_underbelly", _x = 0, _y = -10)

// The carrier moves first. Only check for separation once its buckled riders have followed.
/mob/living/carbon/human/travel_z_with_riders(turf/destination)
	if(!has_buckled_mobs())
		return ..()
	var/datum/component/taur_mount/mount = GetComponent(/datum/component/taur_mount)
	if(!mount?.underbelly_captive)
		return ..()

	var/turf/previous_destination = mount.underbelly_travel_destination
	mount.underbelly_travel_destination = destination
	. = ..()
	if(QDELETED(mount))
		return
	mount.underbelly_travel_destination = previous_destination
	if(mount.underbelly_captive && mount.underbelly_captive.loc != loc)
		mount.force_untie_underbelly()

/datum/component/taur_mount/proc/on_taur_moved(datum/source, atom/old_loc, direction, forced)
	var/mob/living/carbon/human/H = parent
	if(forced && underbelly_captive && underbelly_captive.loc != H.loc)
		if(!underbelly_travel_destination || H.loc != underbelly_travel_destination || underbelly_captive.loc != old_loc)
			force_untie_underbelly()
			return
	update_taur_passengers()

	if(rider && (rider in H.buckled_mobs))
		rider.set_glide_size(H.glide_size)
	if(underbelly_captive && (underbelly_captive in H.buckled_mobs))
		if(!underbelly_restraint || underbelly_restraint.loc != H)
			force_untie_underbelly()
			return
		underbelly_captive.set_glide_size(H.glide_size)

		// Walking sounds and auto-verbs
		if(world.time >= walk_sound_cooldown)
			walk_sound_cooldown = world.time + 2 SECONDS
			if(istype(underbelly_restraint, /obj/item/rope/chain))
				playsound(H.loc, 'sound/misc/chains.ogg', 55, TRUE)
			else
				playsound(H.loc, 'sound/foley/dropsound/cloth_drop.ogg', 35, TRUE)

		if(world.time >= walk_verb_cooldown)
			walk_verb_cooldown = world.time + 25 SECONDS
			if(prob(20))
				if(istype(underbelly_restraint, /obj/item/rope/chain))
					H.visible_message(
						span_notice("The chains binding [underbelly_captive] beneath [H]'s underbelly clink and rattle as [H] walks."),
						span_notice("The chains under my belly clink with each step.")
					)
				else
					H.visible_message(
						span_notice("The ropes binding [underbelly_captive] beneath [H]'s underbelly creak taut as [H] walks."),
						span_notice("The ropes under my belly creak with each step.")
					)

/datum/component/taur_mount/proc/on_alt_click(datum/source, mob/user)
	SIGNAL_HANDLER
	if(!iscarbon(user))
		return
	var/mob/living/carbon/human/H = parent
	if(!user.Adjacent(H))
		return
	if(underbelly_captive)
		return
	if(saddle)
		if(rider == user)
			dismount_saddle(user)
			return TRUE
		else if(!rider && user != H)
			mount_saddle(user)
			return TRUE
		else if(!rider && user == H)
			INVOKE_ASYNC(src, PROC_REF(remove_saddle), user)
			return TRUE
