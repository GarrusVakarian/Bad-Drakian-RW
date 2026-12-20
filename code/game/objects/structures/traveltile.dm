
/obj/structure/fluff/testportal
	name = "portal"
	icon_state = "shitportal"
	icon = 'icons/roguetown/misc/structure.dmi'
	density = FALSE
	anchored = TRUE
	layer = BELOW_MOB_LAYER
	max_integrity = 0
	var/aportalloc = "a"

/obj/structure/fluff/testportal/Initialize(mapload)
	name = aportalloc
	return ..()

/obj/structure/fluff/testportal/attack_hand(mob/user)
	var/fou
	for(var/obj/structure/fluff/testportal/T in shuffle(GLOB.testportals))
		if(T.aportalloc == aportalloc)
			if(T == src)
				continue
			to_chat(user, "<b>I teleport to [T].</b>")
			playsound(src, 'sound/misc/portal_enter.ogg', 100, TRUE)
			user.forceMove(T.loc)
			fou = TRUE
			break
	if(!fou)
		to_chat(user, "<b>There is no portal connected to this. Report it as a bugs.</b>")
	. = ..()


/obj/structure/fluff/traveltile
	name = "travel"
	icon_state = "travel"
	icon = 'icons/turf/roguefloor.dmi'
	density = FALSE
	anchored = TRUE
	layer = ABOVE_OPEN_TURF_LAYER
	max_integrity = 0
	var/aportalid = "REPLACETHIS"
	var/aportalgoesto = "REPLACETHIS"
	var/aallmig
	var/required_trait = null
	var/list/required_jobs = null
	var/travel_time = 5 SECONDS
	var/travel_message = "I begin to travel..."
	var/travel_deny_message = "It is a dead end."
	var/travel_access_hint = null
	var/watchable = TRUE
	var/craftblock = TRUE
	/// Optional PQ warning for the traveller; retrying the same portal acknowledges it.
	var/min_travel_pq = null

/obj/structure/fluff/traveltile/Initialize(mapload)
	GLOB.traveltiles += src
	. = ..()

/obj/structure/fluff/traveltile/Destroy()
	GLOB.traveltiles -= src
	. = ..()

/obj/structure/fluff/traveltile/proc/return_connected_turfs()
	if(!aportalgoesto)
		return list()

	var/list/travels = list()
	for(var/obj/structure/fluff/traveltile/travel in shuffle(GLOB.traveltiles))
		if(travel == src)
			continue
		if(travel.aportalid != aportalgoesto)
			continue
		travels |= get_turf(travel)
	return travels

/obj/structure/fluff/traveltile/attack_ghost(mob/dead/observer/user)
	if(!aportalgoesto)
		return
	var/fou
	for(var/obj/structure/fluff/traveltile/T in shuffle(GLOB.traveltiles))
		if(T.aportalid == aportalgoesto)
			if(T == src)
				continue
			user.forceMove(T.loc)
			fou = TRUE
			break
	if(!fou)
		to_chat(user, "<b>It is a dead end.</b>")

/atom/movable
	var/recent_travel = 0
//  var/last_client_interact = 0  // See mob_defines.dm.

/obj/structure/fluff/traveltile/attack_hand(mob/user)
	var/fou
	if(!aportalgoesto)
		return
	if(!isliving(user))
		return
	var/mob/living/L = user
	for(var/obj/structure/fluff/traveltile/T in shuffle(GLOB.traveltiles))
		if(T.aportalid == aportalgoesto)
			if(T == src)
				continue
			if(!try_living_travel(T, L))
				return
			fou = TRUE
			break
	if(!fou)
		to_chat(user, "<b>It is a dead end.</b>")
	. = ..()

/obj/structure/fluff/traveltile/Crossed(atom/movable/AM)
	// Let the carrier's Move finish bringing its buckled passengers onto this tile.
	set waitfor = FALSE
	. = ..()
	var/fou
	if(!aportalgoesto)
		return
	if(!isliving(AM))
		return
	var/mob/living/L = AM
	for(var/obj/structure/fluff/traveltile/T in shuffle(GLOB.traveltiles))
		if(T.aportalid == aportalgoesto)
			if(T == src)
				continue
			if(!try_living_travel(T, L))
				return
			fou = TRUE
			break
	if(!fou)
		to_chat(AM, "<b>It is a dead end.</b>")

/obj/structure/fluff/traveltile/proc/try_living_travel(obj/structure/fluff/traveltile/T, mob/living/L)
	if(ishuman(L.buckled) || !can_go(L))
		return FALSE
	if(!has_travel_pq(L))
		return FALSE
	if(has_retained_knot(L))
		return FALSE
	if(L.pulledby)
		return FALSE
	to_chat(L, "<b>[travel_message]</b>")
	if(do_after(L, travel_time, needhand = FALSE, target = src))
		if(QDELETED(src) || QDELETED(T) || QDELETED(L) || T.aportalid != aportalgoesto || ishuman(L.buckled) || !has_access(L))
			return FALSE
		if(has_retained_knot(L))
			return FALSE
		if(L.pulledby)
			to_chat(L, span_warning("I can't go, something's holding onto me."))
			return FALSE
		if(!has_travel_pq(L))
			return FALSE
		return perform_travel(T, L)
	return FALSE

/mob/living
	/// Portal references mapped to the account that received its warning.
	var/list/travel_pq_warned_portals

/obj/structure/fluff/traveltile/proc/has_travel_pq(mob/living/L)
#ifdef USES_PQ
	if(!isnull(min_travel_pq))
		if(!L.ckey || get_playerquality(L.ckey) < min_travel_pq)
			var/portal_ref = REF(src)
			if(L.ckey && L.travel_pq_warned_portals?[portal_ref] == L.ckey)
				return TRUE
			to_chat(L, span_boldwarning("The northwest portal is the safe route for new adventurers, use that instead! Or try again to ignore this warning."))
			L.playsound_local(L, 'sound/misc/looc_smol.ogg', 30, TRUE, pressure_affected = FALSE)
			if(L.ckey)
				LAZYINITLIST(L.travel_pq_warned_portals)
				L.travel_pq_warned_portals[portal_ref] = L.ckey
			return FALSE
#endif
	return TRUE

/obj/structure/fluff/traveltile/proc/get_passage_riders(mob/living/carrier)
	if(!ishuman(carrier) || !carrier.has_buckled_mobs())
		return
	var/list/riders
	for(var/mob/living/rider in carrier.buckled_mobs)
		if(!QDELETED(rider) && rider.buckled == carrier && rider.loc == carrier.loc)
			LAZYSET(riders, rider, rider.recent_travel)
	return riders

/obj/structure/fluff/traveltile/proc/has_retained_knot(mob/living/L)
	var/list/travellers = list(L, L.pulling)
	var/list/riders = get_passage_riders(L)
	if(riders)
		travellers |= riders
	for(var/mob/living/carbon/human/H in travellers)
		var/datum/sex_controller/second_knot = H.sexcon?.second_ear_knot || H.sexcon?.second_outgoing_knot
		if((H.sexcon?.knot_requires_manual_release() && H.sexcon.knot_movement_consent_valid()) || (second_knot?.knot_requires_manual_release() && second_knot.knot_movement_consent_valid()))
			to_chat(L, span_warning("I need to release the knot before travelling."))
			return TRUE
	return FALSE

/obj/structure/fluff/traveltile/proc/perform_travel(obj/structure/fluff/traveltile/T, mob/living/L)
	var/turf/destination = get_turf(T)
	if(!destination)
		return FALSE
	var/list/riders = get_passage_riders(L)
	if(watchable && !L.restrained(ignore_grab = TRUE)) // heavy-handedly prevents using prisoners to metagame camp locations. pulledby would stop this but prisoners can also be kicked/thrown into the tile repeatedly
		for(var/mob/living/carbon/human/H in hearers(6,src))
			if(H == L || (riders && (H in riders)))
				continue
			if(!H.IsUnconscious() && H.stat == CONSCIOUS && !HAS_TRAIT(H, TRAIT_PARALYSIS) && !HAS_TRAIT(H, required_trait) && !HAS_TRAIT(H, TRAIT_BLIND))
				to_chat(H, "<b>I watch [L.name? L : "someone"] go through a well-hidden entrance.</b>")
				if(!(H.m_intent == MOVE_INTENT_SNEAK))
					to_chat(L, "<b>[H.name ? H : "Someone"] watches me pass through the entrance.</b>")
				ADD_TRAIT(H, required_trait, TRAIT_GENERIC)

	var/atom/movable/pullingg = L.pulling
	if(riders && (pullingg in riders))
		pullingg = null

	// handle unknotting
	if(ishuman(L))
		var/mob/living/carbon/human/knot_haver = L
		if(knot_haver.sexcon.knotted_status)
			knot_haver.sexcon.knot_remove_all()

	var/travel_timestamp = max(world.time, 1)
	L.recent_travel = travel_timestamp
	// Mark passengers before either move can trigger the destination's Crossed().
	for(var/mob/living/rider in riders)
		rider.recent_travel = travel_timestamp
	if(pullingg)
		if(ishuman(pullingg)) // also check if pulled mob is knotted
			var/mob/living/carbon/human/H = pullingg
			if(H.sexcon.knotted_status)
				H.sexcon.knot_remove_all()
		pullingg.recent_travel = travel_timestamp
		pullingg.forceMove(destination)

	if(riders)
		L.travel_z_with_riders(destination)
		for(var/mob/living/rider in riders)
			if(!QDELETED(rider) && rider.loc != destination && rider.recent_travel == travel_timestamp)
				rider.recent_travel = riders[rider]
	else
		L.forceMove(destination)

	if(!QDELETED(pullingg) && L.loc == destination)
		L.start_pulling(pullingg, supress_message = TRUE)

	return L.loc == destination

/obj/structure/fluff/traveltile/proc/has_access(atom/movable/AM)
	var/has_job = FALSE
	var/has_trait = FALSE
	if(!required_jobs && !required_trait)
		return TRUE
	if(required_jobs && ishuman(AM))
		var/mob/living/carbon/human/H = AM
		if(H.job in required_jobs)
			has_job = TRUE
	if(required_trait && isliving(AM))
		if(HAS_TRAIT(AM, required_trait))
			has_trait = TRUE
	return (has_job || has_trait)

/obj/structure/fluff/traveltile/proc/can_go(atom/movable/AM)
	if(AM.recent_travel)
		if(world.time < AM.recent_travel + 15 SECONDS)
			return FALSE
	if(!has_access(AM))
		to_chat(AM, "<b>[travel_deny_message]</b>")
		return FALSE
	if(isliving(AM))
		var/mob/living/L = AM
		if(world.time > L.last_client_interact + 0.3 SECONDS)
			return FALSE
	return TRUE
/obj/structure/fluff/traveltile/examine(mob/user)
	. = ..()
	if(travel_access_hint && has_access(user))
		. += span_info(travel_access_hint)

/obj/structure/fluff/traveltile/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Shift-right-click to peer through to the other side.")

/obj/structure/fluff/traveltile/ShiftRightClick(mob/user)
	if(!isliving(user))
		return FALSE
	var/mob/living/L = user
	if(!L.client)
		return TRUE
	if(L.client.perspective != MOB_PERSPECTIVE)
		L.stop_looking()
		return TRUE
	if(!L.can_look_up())
		return TRUE
	if(!can_go(L))
		return TRUE
	var/list/destinations = return_connected_turfs()
	if(!length(destinations))
		to_chat(L, "<b>It is a dead end.</b>")
		return TRUE
	var/turf/destination = destinations[1]
	if(L.m_intent != MOVE_INTENT_SNEAK)
		L.visible_message(span_info("[L] peers through [src]."))
	var/ttime = 10
	if(L.STAPER > 5)
		ttime = 10 - (L.STAPER - 5)
		if(ttime < 0)
			ttime = 0
	if(!do_after(L, ttime, target = src))
		return TRUE
	L.reset_perspective(destination)
	L.update_cone_show()
	return TRUE

/obj/structure/fluff/traveltile/dungeoneer
	required_trait = TRAIT_DUNGEONMASTER_LABOR_CAMP
/obj/structure/fluff/traveltile/bandit
	required_trait = TRAIT_BANDITCAMP
/obj/structure/fluff/traveltile/vampire
	required_trait = TRAIT_VAMPMANSION
/obj/structure/fluff/traveltile/wretch
	required_trait = TRAIT_ZURCH //I'd tie this to trait_outlaw but unfortunately the heresiarch virtue exists so we're making a new trait instead.

/obj/structure/fluff/traveltile/wretch/perform_travel(obj/structure/fluff/traveltile/T, mob/living/L)
	var/atom/destination = T.loc
	var/turf/entrance = get_turf(src)
	var/has_defiled_keyholder = HAS_TRAIT_FROM(L, TRAIT_ZURCH, TRAIT_VIRTUE)
	// The numbered wretchin portals and the trade passage lead into the Grotto.
	var/entering_grotto = findtext(T.aportalid, "wretchin") == 1 || T.aportalid == "wretchtradein"
	. = ..()
	if(has_defiled_keyholder && entering_grotto && L.loc == destination)
		var/entry = "[key_name(L)] entered the Wretch Grotto with Defiled Keyholder via [aportalid] at [COORD(entrance)]."
		var/jump_link = entrance ? " [ADMIN_JMP(entrance)]" : ""
		log_admin_private(entry, " [ADMIN_FLW(L)][jump_link]")

/obj/structure/fluff/traveltile/inq
	required_trait = TRAIT_INQUISITION
/obj/structure/fluff/traveltile/lich
	desc = "forboding, warping magick. Where could it possibly lead? Somewhere terrible, you must assume..."
	color = "#fcff5e"
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "shitportal"
	required_trait = TRAIT_LICHLAIR

/obj/structure/fluff/traveltile/dungeon
	name = "gate"
	desc = "This gate's enveloping darkness is so oppressive you dread to step through it."
	icon = 'icons/roguetown/misc/portal.dmi'
	icon_state = "portal"
	density = FALSE
	anchored = TRUE
	max_integrity = 0
	bound_width = 96
	appearance_flags = NONE
	opacity = FALSE

/obj/structure/fluff/traveltile/magicportal
	desc = "flickering, warping magick"
	name = "mysterious portal"
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "shitportal"

/obj/structure/fluff/traveltile/magicportal/unstable
	desc = "flickering, warping magick. Where could it possibly lead?"
	name = "unstable portal"
	color = "#ff0d00"

/obj/structure/fluff/traveltile/rockhillentrance
	desc = "Awake from this dream. The road to Rockhill awaits."
	name = "To Rockhill"
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "underworldportal"

/obj/structure/fluff/traveltile/eventarea

/obj/structure/fluff/traveltile/bathhouse_passage// this is IN the bathhouse
	name = "suspicious passage"
	desc = "A crevice in the wall. It looks like it leads somewhere."
	required_trait = TRAIT_AGENT_BATHHOUSE
	required_jobs = list("Bathmaster", "Bathhouse Attendant")
	travel_time = 15 SECONDS // If there's an active chase you basically cannot use it to escape quickly
	travel_message = "I begin to squeeze through the passage..."
	travel_deny_message = "You're not supple enough to use this passage."
	watchable = FALSE
	travel_access_hint = "A tight passage that leads between the bathhouse and the northern coast, with many twists and turns - only a bathhouse staff member can fit through it. It takes a while to travel through, and is a popular route for smuggling goods in and out of town."
	aportalid = "smuggler_bathhouse"
	aportalgoesto = "smuggler_cove"
	craftblock = FALSE // maybe dont block crafting in half of the bathouse?

/obj/structure/fluff/traveltile/bathhouse_passage/cave // this is ON THE COAST in the ne
	aportalid = "smuggler_cove"
	aportalgoesto = "smuggler_bathhouse"
	craftblock = TRUE
