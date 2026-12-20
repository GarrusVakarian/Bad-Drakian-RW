#define MIRACLE_HEALING_FILTER "miracle_heal_glow"
#define CORPSE_SCENT_RANGE 30
#define STARSEERS_CRY_RANGE 7
#define SOOTHING_BLOOM_RANGE 5

// Familiar bodies have no night-vision eye organ, so adjust their lighting plane directly.
/obj/effect/proc_holder/spell/self/familiar_nighteyes
	name = "Nighteyes"
	desc = "Cycle through four levels of darkness visibility."
	action_icon_state = "darkvision"
	recharge_time = 1 SECONDS
	antimagic_allowed = TRUE
	breaks_invisibility = FALSE

/obj/effect/proc_holder/spell/self/familiar_nighteyes/cast(list/targets, mob/living/user)
	if(!istype(user, /mob/living/simple_animal/pet/familiar))
		// revert_cast requires a real actor; never fall back to usr here.
		if(isliving(user))
			revert_cast(user)
		return FALSE
	switch(user.lighting_alpha)
		if(LIGHTING_PLANE_ALPHA_VISIBLE)
			user.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE
		if(LIGHTING_PLANE_ALPHA_MOSTLY_VISIBLE)
			user.lighting_alpha = LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE
		if(LIGHTING_PLANE_ALPHA_MOSTLY_INVISIBLE)
			user.lighting_alpha = LIGHTING_PLANE_ALPHA_INVISIBLE
		else
			user.lighting_alpha = LIGHTING_PLANE_ALPHA_VISIBLE
	user.update_sight()
	return TRUE

/obj/effect/proc_holder/spell/self/message_summoner
	name = "Message Summoner"
	recharge_time = 1 SECONDS

/obj/effect/proc_holder/spell/self/message_summoner/cast(list/targets, mob/living/carbon/human/species/familiar/user)
	. = ..()

	var/mob/living/summoner = user.familiar_summoner

	if(!summoner || !isliving(summoner) || !summoner.mind)
		to_chat(user, span_warning("You cannot sense your summoner's mind."))
		revert_cast(user)
		return FALSE

	var/raw_message = input(user, "You make a connection. What are you trying to say?") as text|null
	var/message = sanitize(raw_message)
	if(QDELETED(user))
		return FALSE
	if(!message)
		revert_cast(user)
		return FALSE
	if(QDELETED(summoner) || user.familiar_summoner != summoner || !summoner.mind)
		to_chat(user, span_warning("You cannot sense your summoner's mind."))
		revert_cast(user)
		return FALSE
	to_chat_immediate(summoner, "Arcane whispers fill the back of my head, resolving into [user.real_name]'s voice: <font color=#7246ff>[message]</font>")
	user.visible_message("[user.name] mutters an incantation and their mouth briefly flashes white.")
	user.whisper(raw_message)
	log_game("[key_name(user)] sent a message to [key_name(summoner)] with contents [message]")
	return TRUE

/obj/effect/proc_holder/spell/self/stillness_of_stone
	name = "Stillness of Stone"
	recharge_time = 1 SECONDS

/obj/effect/proc_holder/spell/self/stillness_of_stone/cast(list/targets, mob/living/carbon/human/species/familiar/pondstone_toad/user)
	. = ..()
	if(!user)
		revert_cast()
		return FALSE
	if(user.stoneform)
		user.revert_from_stoneform()
	else
		user.visible_message(
			span_notice("[user.name] becomes utterly still, their body taking on the appearance of a stone."),
			span_notice("You become utterly still, blending into your surroundings like a stone.")
		)
		user.enter_stoneform()
	return TRUE

/mob/living/simple_animal/pet/familiar/hollow_antlerling/Move()
	. = ..()
	if (prob(60) && isturf(src.loc))
		var/obj/item/glow_petal/petal = new /obj/item/glow_petal(src.loc)
		QDEL_IN(petal, rand(50, 60))

/obj/item/glow_petal
	name = "Faint Petals"
	icon = 'icons/roguetown/mob/familiars.dmi'
	icon_state = "leaf_trail"
	anchored = TRUE
	mouse_opacity = 0

	light_outer_range = 2
	light_power = 1
	light_color = rgb(255, 120, 255)
	light_on = TRUE

/obj/effect/proc_holder/spell/self/scent_of_the_grave
	name = "Scent of the Grave"
	recharge_time = 1 SECONDS

/obj/effect/proc_holder/spell/self/scent_of_the_grave/cast(list/targets, mob/living/carbon/human/species/familiar/gravemoss_serpent/user)
	. = ..()

	user.visible_message(
		span_notice("[user.name] lifts its head, tongue flickering as it tastes the air..."),
		span_notice("You raise your head, tasting the air for the scent of the dead.")
	)

	var/list/trackable_corpses = list()
	for (var/mob/living/corpse in GLOB.dead_mob_list)
		if(can_track_player_corpse(corpse, user))
			trackable_corpses += corpse

	if(!trackable_corpses.len)
		to_chat(user,span_notice("You detect no nearby corpses."))
		return FALSE

	var/mob/living/selected_corpse = input(user, "Select a corpse to track", "Nearby corpses") as null|anything in trackable_corpses
	if(!selected_corpse)
		return FALSE
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!can_track_player_corpse(selected_corpse, user))
		to_chat(user, span_notice("The scent dissipated."))
		return FALSE
	var/direction_text = dir2text(get_dir(user.loc, selected_corpse.loc))

	user.visible_message(
		span_warning("[user.name]'s eyes narrows."),
		span_notice("The scent of the grave draws you to the [direction_text].")
	)
	return TRUE

/// A mind's persistent key identifies player characters even after ghosting/disconnecting.
/obj/effect/proc_holder/spell/self/scent_of_the_grave/proc/can_track_player_corpse(mob/living/corpse, mob/living/user)
	if(QDELETED(corpse) || QDELETED(user) || corpse.stat != DEAD)
		return FALSE
	if(!corpse.mind || !corpse.mind.key)
		return FALSE
	return get_dist(corpse, user) < CORPSE_SCENT_RANGE

/obj/effect/proc_holder/spell/invoked/blink/glimmer_hare
	invocation_type = "none"
	invocations = null
	chargetime = 0
	releasedrain = 0
	chargedrain = 0
	xp_gain = FALSE

// Keep Blink's charge and grab checks while skipping the inherited mage incantation.
/obj/effect/proc_holder/spell/invoked/blink/glimmer_hare/arcane_speech_error(mob/living/user)
	return null

/obj/effect/proc_holder/spell/self/inscription_cache
	name = "Inscription Cache"
	recharge_time = 5 SECONDS

/obj/effect/proc_holder/spell/self/inscription_cache/cast(mob/living/carbon/human/species/familiar/rune_rat/user)
	. = ..()
	var/obj/item/held_item = user.get_active_held_item()
	if(!held_item)
		to_chat(user, span_notice("You must be holding something to store."))
		revert_cast()
		return FALSE
	if(!(istype(held_item, /obj/item/book) || istype(held_item, /obj/item/paper)))
		to_chat(user, span_notice("Only written materials can be stored."))
		revert_cast()
		return FALSE
	if(length(user.stored_books) >= user.storage_limit)
		to_chat(user, span_notice("Your cache is full. Recall something first."))
		revert_cast()
		return FALSE

	user.stored_books += held_item
	held_item.forceMove(user) // remove it from the world
	user.visible_message(span_notice("[user.name] vanishes [held_item.name] into a shimmer of runes."),span_notice("You vanish [held_item.name] into a shimmer of runes."))
	return TRUE

/obj/effect/proc_holder/spell/self/recall_cache
	name = "Recall cache"
	recharge_time = 5 SECONDS

/obj/effect/proc_holder/spell/self/recall_cache/cast(mob/living/carbon/human/species/familiar/rune_rat/user)
	. = ..()
	if(!length(user.stored_books))
		to_chat(user, "<span class='notice'>Your cache is empty.</span>")
		revert_cast()
		return FALSE

	var/obj/item/selected_item = input(user, "Select an item to retrieve:", "Recall Cache") as null|anything in user.stored_books
	if(selected_item)
		if(QDELETED(selected_item))
			to_chat(user, span_warning("That item is no longer available."))
			user.stored_books -= selected_item
			revert_cast()
			return FALSE
		selected_item.forceMove(user.loc)
		user.stored_books -= selected_item
		user.visible_message(span_notice("[selected_item.name] shimmers into existence beside [user.name]"),span_notice("[selected_item.name] shimmers into existence beside you."))
		return TRUE
	else
		revert_cast()
		return FALSE

/obj/effect/proc_holder/spell/self/smolder_shroud
	name = "Smolder Shroud"
	recharge_time = 5 MINUTES
	chargetime = 0

/obj/effect/proc_holder/spell/self/smolder_shroud/cast(list/targets, mob/user)
	. = ..()
	user.visible_message(
		span_warning("[user.name] exhales a thick, swirling shroud of smoke!"),
		span_warning("You exhale a thick, swirling shroud of smoke!")
	)
	var/datum/effect_system/smoke_spread/smoke = new /datum/effect_system/smoke_spread
	smoke.set_up(2, user)
	smoke.start()
	return TRUE

/obj/effect/proc_holder/spell/self/soothing_bloom
	name = "Soothing Bloom"
	recharge_time = 16 SECONDS

/obj/effect/proc_holder/spell/self/soothing_bloom/cast(list/targets, mob/living/carbon/human/species/familiar/vaporroot_wisp/user)
	. = ..()

	user.visible_message(span_notice("[user.name] releases a soothing vapor"),span_notice("You release a soothing vapor"))
	for (var/mob/living/nearby_mob in view(SOOTHING_BLOOM_RANGE, user))
		if(nearby_mob == user || isdead(nearby_mob))
			continue
		nearby_mob.apply_status_effect(/datum/status_effect/regen/soothing_bloom)
		to_chat(nearby_mob, span_notice("A cool mist settles on your skin, and you feel your wounds slowly close."))
	return TRUE

/datum/status_effect/regen/soothing_bloom
	id = "soothing_bloom"
	tick_interval = 40 //This should give it two ticks of 1 healing per person in the radius.
	alert_type = /atom/movable/screen/alert/status_effect/regen/soothing_bloom
	duration = 8 SECONDS
	var/healing_on_tick = 1
	var/outline_colour = "#129160"

/atom/movable/screen/alert/status_effect/regen/soothing_bloom
	name = "Soothing Bloom"
	desc = "You are gently regenerating health over time."

/datum/status_effect/regen/soothing_bloom/on_apply()
	var/filter = owner.get_filter(MIRACLE_HEALING_FILTER)
	if (!filter)
		owner.add_filter(MIRACLE_HEALING_FILTER, 2, list("type" = "outline", "color" = outline_colour, "alpha" = 60, "size" = 1))
	return TRUE

/datum/status_effect/regen/soothing_bloom/on_remove()
	var/filter = owner.get_filter(MIRACLE_HEALING_FILTER)
	if (filter)
		owner.remove_filter(MIRACLE_HEALING_FILTER)
	return TRUE

/datum/status_effect/regen/soothing_bloom/tick()
	var/obj/effect/temp_visual/heal/heal_effect = new /obj/effect/temp_visual/heal_rogue(get_turf(owner))
	heal_effect.color = "#129160"
	var/list/wound_count = owner.get_wounds()
	if(!owner.construct)
		if(owner.get_blood_volume() < BLOOD_VOLUME_NORMAL)
			owner.set_blood_volume(min(owner.get_blood_volume()+2, BLOOD_VOLUME_NORMAL)) //Reduced blood replenishment compared to cleric miracle.
		if(wound_count.len > 0)
			owner.heal_wounds(healing_on_tick)
			owner.update_damage_overlays()
		owner.adjustBruteLoss(-healing_on_tick, 0)
		owner.adjustFireLoss(-healing_on_tick, 0)
		owner.adjustOxyLoss(-healing_on_tick, 0)
		owner.adjustToxLoss(-healing_on_tick, 0)
		owner.adjustOrganLoss(ORGAN_SLOT_BRAIN, -healing_on_tick)
		owner.adjustCloneLoss(-healing_on_tick, 0)

/obj/effect/proc_holder/spell/self/starseers_cry
	name = "Starseer's Cry"
	desc = "Let out a piercing celestial call that disrupts all veils of shadow within sight."
	recharge_time = 30 SECONDS

/obj/effect/proc_holder/spell/self/starseers_cry/cast(list/targets, mob/living/carbon/human/species/familiar/starfield_crow/user)
	. = ..()
	user.visible_message(span_danger("[user.name] lets out a soul-piercing cry, the stars shimmering in their eyes!"))

	for (var/mob/living/living_mob in range(STARSEERS_CRY_RANGE, user))
		if (living_mob == user)
			continue

		var/invis_active = living_mob.mob_timers[MT_INVISIBILITY] > world.time
		var/sneaking = living_mob.m_intent == MOVE_INTENT_SNEAK

		if (invis_active || sneaking)
			if (invis_active)
				living_mob.break_invisibility()
			else
				living_mob.update_sneak_invis(reset = TRUE)
			living_mob.visible_message(span_danger("[living_mob.name] is revealed by a cosmic pulse!"), span_notice("You feel your concealment burn away."))
			found_ping(get_turf(living_mob), user.client, "hidden")

	return TRUE

/obj/effect/proc_holder/spell/invoked/pyroclastic_puff
	name = "Pyroclastic Puff"
	invocation_type = "none"
	recharge_time = 1 SECONDS
	sound = list('sound/magic/whiteflame.ogg')

/obj/effect/proc_holder/spell/invoked/pyroclastic_puff/cast(list/targets, mob/user)
	. = ..()
	if (!targets || !targets.len)
		to_chat(user, span_warning("No valid target selected."))
		revert_cast()
		return FALSE
	if (isturf(targets[1]))
		var/turf/front_turf = get_step(user, user.dir)
		var/datum/effect_system/spark_spread/spark_spread_effect = new()
		user.fullscreen_redflash("whiteflash")
		flick("flintstrike", src)
		spark_spread_effect.set_up(1, 1, front_turf)
		spark_spread_effect.start()
		user.visible_message(span_notice("[user.name] exhales a flurry of glowing sparks!"), span_notice("You breathe out a tiny burst of emberlight."))
		return TRUE
	else
		var/atom/target_atom = targets[1]
		if (user.Adjacent(target_atom))
			user.fullscreen_redflash("whiteflash")
			flick("flintstrike", src)
			target_atom.spark_act()
			user.visible_message(span_notice("[user.name] exhales a directed spark toward [target_atom]!"), span_notice("You release a pinpoint ember toward [target_atom]."))
			return TRUE
		else
			to_chat(user, span_warning("You're too far to spark that."))
			revert_cast()
			return FALSE

/obj/effect/proc_holder/spell/self/verdant_sprout
	name = "Verdant Sprout"
	recharge_time = 1 MINUTES

/obj/effect/proc_holder/spell/self/verdant_sprout/cast(list/targets, mob/user)
	. = ..()
	var/turf/target_turf = get_step(user, user.dir)

	if(!isturf(target_turf))
		to_chat(user, span_warning("You cannot grow plants on this."))
		revert_cast()
		return FALSE

	// Turn dirt to grass
	if(istype(target_turf, /turf/open/floor/rogue/dirt))
		target_turf.ChangeTurf(/turf/open/floor/rogue/grass)
		user.visible_message(span_notice("Vines creep forward in front of [user.name], coaxing new grass from the soil."), span_notice("Vines creep forward in front of you, coaxing new grass from the soil."))
		return TRUE

	// Add bush to existing grass tile if empty
	if(istype(target_turf, /turf/open/floor/rogue/grass))
		var/has_structures = FALSE
		for(var/obj/structure/structure_obj in target_turf)
			has_structures = TRUE
			break

		if(!has_structures)
			new /obj/structure/flora/roguegrass/bush(target_turf)
			to_chat(user, span_notice("A small bush rises gently from the grass."))
			return TRUE
		else
			to_chat(user, span_warning("That spot is already occupied."))
			return FALSE

	to_chat(user, span_warning("Nothing happens."))
	return FALSE

/obj/effect/proc_holder/spell/self/phantasm_fade
	parent_type = /obj/effect/proc_holder/spell/self/fey_shroud
	name = "Phantasm Fade"
	fade_in_time = 1 SECONDS
	announce_fade = TRUE

/obj/effect/proc_holder/spell/self/phantom_flicker
	name= "Phantom Flicker"
	recharge_time = 2 MINUTES

/obj/effect/proc_holder/spell/self/phantom_flicker/cast(list/targets, mob/living/carbon/human/species/familiar/ripplefox/user)
	. = ..()

	var/mob/living/carbon/human/species/familiar/ripplefox/illusory_familiar = new user.type(user.loc)
	user.visible_message(span_notice("[user.name] blurs and darts away in two directions at once!"))

	illusory_familiar.familiar_summoner = user
	illusory_familiar.fully_replace_character_name(null, user.name)

	// Schedule deletion safely with global context
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(delete_illusory_fam), illusory_familiar, user), 200)

	return TRUE

/proc/delete_illusory_fam(mob/living/carbon/human/species/familiar/ripplefox/illusory_familiar, mob/user)
	if(illusory_familiar && !QDELETED(illusory_familiar))
		user.visible_message(span_notice("[illusory_familiar.name] flickers and vanishes into nothingness."))
		qdel(illusory_familiar)

/mob/living/carbon/human/species/familiar/mist_lynx/proc/can_mark_trail(turf/spot)
	if(!isopenturf(spot) || spot.density || istransparentturf(spot) || spot.teleport_restricted || spot.is_transition_turf())
		return FALSE
	var/area/place = get_area(spot)
	return place && !place.noteleport

/obj/effect/proc_holder/spell/self/lurking_step
	name = "Lurking Step"
	desc = "Name your current location so you can return with Veilbound Shift. You can keep three trails. Marking a fourth replaces the oldest."
	recharge_time = 10 SECONDS

/obj/effect/proc_holder/spell/self/lurking_step/cast(list/targets, mob/living/carbon/human/species/familiar/mist_lynx/user)
	..()
	if(!istype(user) || !user.can_mark_trail(user.loc))
		to_chat(user, span_warning("I cannot mark a trail here."))
		revert_cast(user)
		return FALSE
	var/turf/spot = user.loc
	var/client/player = user.client
	var/spot_name = input(user, "Name this location for future return:", "Mark Trail") as text|null
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	if(!spot_name || !player || user.client != player || user.loc != spot || !user.can_mark_trail(spot) || !check_cast_requirements(TRUE, user, FALSE))
		revert_cast(user)
		return FALSE
	for(var/list/trail in user.saved_trails)
		if(trail["name"] == spot_name)
			to_chat(user, span_warning("You already have a trail named '[spot_name]'. Choose a different name."))
			revert_cast(user)
			return FALSE
		if(trail["loc"] == spot)
			to_chat(user, span_warning("You already have a trail marked at this location."))
			revert_cast(user)
			return FALSE
	if(length(user.saved_trails) >= 3)
		user.saved_trails.Cut(1, 2)
	user.saved_trails += list(list("name" = spot_name, "loc" = spot))
	to_chat(user, span_notice("You still yourself. The place is etched into your hidden path."))
	return TRUE

/obj/effect/proc_holder/spell/self/veilbound_shift
	name = "Veilbound Shift"
	desc = "Click to choose a trail marked with Lurking Step. After four seconds, you vanish into the mist and reappear there."
	recharge_time = 1 MINUTES
	var/shifting = FALSE

/obj/effect/proc_holder/spell/self/veilbound_shift/can_cast(mob/user = usr)
	return !shifting && ..()

/obj/effect/proc_holder/spell/self/veilbound_shift/cast(list/targets, mob/living/carbon/human/species/familiar/mist_lynx/user)
	if(shifting)
		return FALSE
	..()
	shifting = TRUE
	var/success = follow_trail(user, user.mind, user.client)
	if(QDELETED(src) || QDELETED(user))
		return FALSE
	shifting = FALSE
	if(!success)
		revert_cast(user)
		return FALSE
	charge_counter = 0
	return TRUE

/obj/effect/proc_holder/spell/self/veilbound_shift/proc/follow_trail(mob/living/carbon/human/species/familiar/mist_lynx/user, datum/mind/caster, client/player)
	if(!istype(user) || !player)
		return FALSE
	if(!length(user.saved_trails))
		to_chat(user, span_warning("You have no marked paths to return to. Use Lurking Step first."))
		return FALSE
	var/list/trails = list()
	for(var/list/entry in user.saved_trails)
		trails[entry["name"]] = entry
	var/choice = input(user, "Choose a hidden trail to return to:", "Veilbound Shift") as null|anything in trails
	if(!choice || !can_shift(user, caster, player))
		return FALSE
	var/list/trail = trails[choice]
	if(!trail || !valid_trail(user, trail))
		return FALSE
	user.visible_message(span_emote("[user.name] blurs at the edges, dissolving like mist."))
	var/speed = user.do_after_coefficent()
	if(speed <= 0 || !move_after(user, (4 SECONDS) / speed, needhand = FALSE, target = user))
		if(!QDELETED(user))
			to_chat(user, span_warning("I lose the trail as the mist clears."))
		return FALSE
	if(!can_shift(user, caster, player) || !valid_trail(user, trail))
		return FALSE
	var/turf/destination = trail["loc"]
	if(!do_teleport(user, destination, channel = TELEPORT_CHANNEL_MAGIC) || user.loc != destination)
		to_chat(user, span_warning("Something bars my passage through the mist."))
		return FALSE
	user.visible_message(span_emote("A ripple in the air resolves into fur and paw. [user.name] pads silently into view."))
	return TRUE

/obj/effect/proc_holder/spell/self/veilbound_shift/proc/can_shift(mob/living/user, datum/mind/caster, client/player)
	if(QDELETED(src) || QDELETED(user) || QDELETED(caster) || !player || user.client != player || caster.current != user || user.mind != caster)
		return FALSE
	if(!isturf(user.loc) || user.buckled)
		to_chat(user, span_warning("I need to be free to follow the trail."))
		return FALSE
	return check_cast_requirements(TRUE, user, FALSE)

/obj/effect/proc_holder/spell/self/veilbound_shift/proc/valid_trail(mob/living/carbon/human/species/familiar/mist_lynx/user, list/trail)
	var/turf/spot = trail["loc"]
	if(!(trail in user.saved_trails) || !isturf(spot))
		to_chat(user, span_warning("The path has faded..."))
		return FALSE
	if(user.loc == spot)
		to_chat(user, span_warning("I am already at the end of this trail."))
		return FALSE
	var/area/origin = get_area(user)
	if(!user.can_mark_trail(spot) || origin?.noteleport)
		to_chat(user, span_warning("Something bars my passage through the mist."))
		return FALSE
	return TRUE

/// Reveal a target only if this familiar spell still owns the invisibility expiry.
/mob/living/proc/finish_familiar_invisibility(expires_at, announce_fade = FALSE)
	if(mob_timers[MT_INVISIBILITY] != expires_at)
		return
	if(stat == DEAD)
		animate(src, alpha = initial(alpha), time = 0)
	else
		update_sneak_invis(TRUE)
		if(announce_fade)
			visible_message(span_warning("[name] fades back into view."), span_notice("You become visible again."))

/obj/effect/proc_holder/spell/self/verdant_veil
	name = "Verdant Veil"
	desc = "Veil nearby creatures from sight for five seconds. Antimagic can block the effect."
	recharge_time = 30 SECONDS

/obj/effect/proc_holder/spell/self/verdant_veil/cast(list/targets, mob/living/carbon/human/species/familiar/hollow_antlerling/user)
	. = ..()
	to_chat(user, span_notice("You exhale a shimmering cloud of forest illusion..."))
	user.visible_message(span_warning("[user.name] releases a swirl of glowing leaves!"), span_notice("You feel the forest's stillness wrap around you."))

	var/expires_at = world.time + 5 SECONDS
	for (var/mob/living/nearby_mob in range(1, user))
		if (nearby_mob == user || isobserver(nearby_mob) || nearby_mob.mob_timers[MT_INVISIBILITY] >= expires_at)
			continue

		if (nearby_mob.anti_magic_check(TRUE, TRUE))
			continue

		nearby_mob.visible_message(span_warning("[nearby_mob] starts to fade into thin air!"), span_notice("You start to become invisible!"))
		animate(nearby_mob, alpha = 0, time = 1 SECONDS, easing = EASE_IN)

		nearby_mob.set_invisibility_expiry(expires_at)
		nearby_mob.update_sneak_invis()
		addtimer(CALLBACK(nearby_mob, TYPE_PROC_REF(/mob/living, finish_familiar_invisibility), expires_at), 5 SECONDS)

	return TRUE



#undef MIRACLE_HEALING_FILTER
#undef CORPSE_SCENT_RANGE
#undef STARSEERS_CRY_RANGE
#undef SOOTHING_BLOOM_RANGE
