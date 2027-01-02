/*
	Familiar list and buffs below.
	Sprites by Diltyrr (those aren't good gah)

	Quick AI pictures idea for each of them : https://imgbox.com/g/MvanomKazA
*/

/mob/living/simple_animal/pet/familiar
	name = "Generic Wizard familiar"
	desc = "The spirit of what makes a familiar (You shouldn't be seeing this.)"

	icon = 'icons/roguetown/mob/familiars.dmi'

	butcher_results = list(/obj/item/natural/stone = 1)

	pass_flags = PASSMOB //We don't want them to block players.
	base_intents = list(INTENT_HELP)
	melee_damage_lower = 1
	melee_damage_upper = 2

	dextrous = TRUE
	gender = MALE

	speak_chance = 1
	turns_per_move = 5
	mob_size = MOB_SIZE_SMALL
	density = FALSE
	see_in_dark = FAMILIAR_SEE_IN_DARK
	mob_biotypes = MOB_ORGANIC|MOB_BEAST
	minbodytemp = FAMILIAR_MIN_BODYTEMP
	maxbodytemp = FAMILIAR_MAX_BODYTEMP
	unsuitable_atmos_damage = 1
	response_help_continuous = "pets"
	response_help_simple = "pet"
	response_disarm_continuous = "gently pushes aside"
	response_disarm_simple = "gently push aside"
	response_harm_continuous = "kicks"
	response_harm_simple = "kick"
	faction = list("rogueanimal", "neutral")
	speed = 0.8
	breedchildren = 0 //Yeah no, I'm not falling for this one.
	dodgetime = 2 SECONDS
	held_items = list(null, null)
	pooptype = null
	footstep_type = FOOTSTEP_MOB_BAREFOOT
	var/obj/item/mouth = null

	var/buff_given = list()
	var/mob/living/carbon/familiar_summoner = null
	/// Planar essence available to Void Drakelings.
	var/familiar_plane
	var/inherent_spell = null
	var/summoning_emote = null

	var/flight_capable = FALSE

//As far as I am aware, you cannot pat out fire as a familiar at least not in time for it to not kill you, this seems fair.
/mob/living/simple_animal/pet/familiar/fire_act(added, maxstacks)
	. = ..()
	addtimer(CALLBACK(src, TYPE_PROC_REF(/mob/living, extinguish_mob)), 1 SECONDS)

/mob/living/simple_animal/pet/familiar/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NOFALLDAMAGE1, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_CHUNKYFINGERS, TRAIT_GENERIC)
	ADD_TRAIT(src, TRAIT_INFINITE_STAMINA, TRAIT_GENERIC)
	if(!initial(blood_volume))
		ADD_TRAIT(src, TRAIT_BLOODLOSS_IMMUNE, TRAIT_GENERIC)
	AddComponent(/datum/component/footstep, footstep_type)
	if(flight_capable)
		add_verb(src, list(/mob/living/simple_animal/pet/familiar/proc/fly_up,
		/mob/living/simple_animal/pet/familiar/proc/fly_down))

/mob/living/simple_animal/pet/familiar/set_blood_volume(amount)
	if(!initial(blood_volume))
		return 0
	return ..()

/mob/living/simple_animal/pet/familiar/proc/fly_up()
	set category = "Flight"
	set name = "Fly Up"
	try_flight_move(UP)

/mob/living/simple_animal/pet/familiar/proc/fly_down()
	set category = "Flight"
	set name = "Fly Down"
	try_flight_move(DOWN)

/mob/living/simple_animal/pet/familiar/proc/can_bite()
	for(var/obj/item/grabbing/grab in grabbedby) //Grabbed by the mouth
		if(grab.sublimb_grabbed == BODY_ZONE_PRECISE_MOUTH)
			return FALSE

	return TRUE

/mob/living/simple_animal/pet/familiar/examine(mob/user)
	. = ..()
	var/datum/familiar_prefs/fpref = src.client?.prefs.familiar_prefs
	if(fpref && (fpref.familiar_flavortext || fpref.familiar_headshot_link || fpref.familiar_ooc_notes))
		. += "<a href='?src=[REF(src)];task=view_fam_headshot;'>Examine closer</a>"

/datum/status_effect/buff/familiar
	duration = -1

/mob/living/simple_animal/pet/familiar/death()
	set_companion_enemy(null)
	detour = null
	following_stairs = null
	. = ..()
	emote("deathgasp")
	if(familiar_summoner)
		to_chat(familiar_summoner, span_warning("[src.name] has fallen, and your bond dims. Yet in the quiet beyond, a flicker of their essence remains."))

/mob/living/simple_animal/pet/familiar/Destroy()
	if(bond_faction)
		stop_companion()
	return ..()

// Only Find Familiar's non-player pets use this behavior. No polling for nearby enemies.
/mob/living/simple_animal/pet/familiar
	var/passive_companion = FALSE
	var/turf/guard_location
	var/mob/living/companion_enemy
	var/obj/effect/proc_holder/spell/invoked/minion_order/temporary_orders
	var/datum/mind/ordering_mind
	var/bond_faction
	var/next_companion_attack = 0
	var/next_detour = 0
	var/list/detour

/mob/living/simple_animal/pet/familiar/proc/start_companion(mob/living/carbon/user)
	familiar_summoner = user
	bond_faction = "[user.real_name]_faction"
	faction |= bond_faction
	RegisterSignal(user, COMSIG_MOVABLE_USED_STAIRS, PROC_REF(on_leader_stairs))
	RegisterSignal(user, COMSIG_QDELETING, PROC_REF(on_summoner_lost))
	RegisterSignal(user, COMSIG_LIVING_COMPANION_HIT, PROC_REF(defend_companion))
	RegisterSignal(src, COMSIG_LIVING_COMPANION_HIT, PROC_REF(defend_companion))
	var/obj/effect/proc_holder/spell/invoked/minion_order/existing = user.mind?.get_spell(/obj/effect/proc_holder/spell/invoked/minion_order, specific = TRUE)
	if(user.mind && (!existing || existing.familiar_only))
		temporary_orders = existing || new /obj/effect/proc_holder/spell/invoked/minion_order
		temporary_orders.familiar_only = TRUE
		ordering_mind = user.mind
		temporary_orders.companion_count++
		if(!existing)
			ordering_mind.AddSpell(temporary_orders)
	a_intent = new /datum/intent/simple/bite(src)
	used_intent = a_intent

/mob/living/simple_animal/pet/familiar/proc/on_summoner_lost()
	SIGNAL_HANDLER
	stop_companion()

/mob/living/simple_animal/pet/familiar/proc/stop_companion()
	if(familiar_summoner)
		UnregisterSignal(familiar_summoner, list(COMSIG_MOVABLE_USED_STAIRS, COMSIG_QDELETING, COMSIG_LIVING_COMPANION_HIT))
	UnregisterSignal(src, COMSIG_LIVING_COMPANION_HIT)
	if(!QDELETED(temporary_orders) && temporary_orders.familiar_only)
		temporary_orders.companion_count--
		if(!temporary_orders.companion_count)
			if(!QDELETED(ordering_mind))
				ordering_mind.spell_list -= temporary_orders
			qdel(temporary_orders)
	temporary_orders = null
	ordering_mind = null
	detour = null
	following_stairs = null
	guard_location = null
	set_companion_enemy(null)
	familiar_summoner = null
	faction -= bond_faction
	bond_faction = null
	passive_companion = TRUE

/mob/living/simple_animal/pet/familiar/stair_follow_delay()
	return 3

/mob/living/simple_animal/pet/familiar/is_following_leader(mob/living/leader)
	return !mind && leader == familiar_summoner && !guard_location && !companion_enemy && !incapacitated() && (mobility_flags & MOBILITY_MOVE)

/mob/living/simple_animal/pet/familiar/is_watched_target(datum/thing)
	return companion_enemy == thing || ..()

/// A carried or restrained familiar may not run movement AI again to drop a deleted target.
/mob/living/simple_animal/pet/familiar/proc/set_companion_enemy(mob/living/new_enemy)
	if(companion_enemy == new_enemy)
		return
	if(companion_enemy && companion_enemy != owner && !(companion_enemy in enemies) && !QDELETED(companion_enemy))
		UnregisterSignal(companion_enemy, COMSIG_QDELETING)
	companion_enemy = new_enemy
	if(companion_enemy && companion_enemy != owner && !(companion_enemy in enemies))
		RegisterSignal(companion_enemy, COMSIG_QDELETING, PROC_REF(on_enemy_destroyed))

/mob/living/simple_animal/pet/familiar/on_enemy_destroyed(datum/source)
	. = ..()
	if(companion_enemy == source)
		companion_enemy = null
		detour = null

/mob/living/simple_animal/pet/familiar/proc/can_fight_companion_enemy(mob/living/enemy)
	if(client || mind || stat || passive_companion || QDELETED(familiar_summoner) || QDELETED(enemy) || enemy == src || enemy == familiar_summoner || enemy.stat != CONSCIOUS || enemy.incapacitated())
		return FALSE
	if(!isturf(enemy.loc) || enemy.z != z || get_dist(src, enemy) > 12 || enemy.invisibility > see_invisible)
		return FALSE
	if((bond_faction in enemy.faction) || ("[familiar_summoner.real_name]_faction" in enemy.faction) || get_familiar_summoner(enemy) == familiar_summoner)
		return FALSE
	if(issimple(enemy))
		var/mob/living/simple_animal/animal = enemy
		if(animal.owner == familiar_summoner)
			return FALSE
	return is_in_sight(src, enemy)

/mob/living/simple_animal/pet/familiar/proc/defend_companion(datum/source, mob/living/attacker)
	SIGNAL_HANDLER
	if(!isliving(attacker) || client || mind || stat || !isturf(loc) || following_stairs || companion_enemy)
		return
	if(can_fight_companion_enemy(attacker))
		detour = null
		set_companion_enemy(attacker)

/mob/living/simple_animal/pet/familiar/proc/give_companion_order(order_type, turf/destination, mob/living/enemy)
	if(client || mind || stat || !familiar_summoner)
		return FALSE
	switch(order_type)
		if("toggle_stance")
			passive_companion = !passive_companion
		if("follow")
			guard_location = null
		if("goto")
			guard_location = destination
		if("attack")
			if(!can_fight_companion_enemy(enemy))
				return FALSE
		else
			return FALSE
	detour = null
	following_stairs = null
	set_companion_enemy(order_type == "attack" ? enemy : null)
	return TRUE

/mob/living/simple_animal/pet/familiar/handle_automated_movement()
	set waitfor = FALSE
	if(!bond_faction)
		return ..()
	if(client || mind || stat || pulledby || buckled || binded || doing || following_stairs || !isturf(loc) || !(mobility_flags & MOBILITY_MOVE) || incapacitated() || QDELETED(familiar_summoner))
		return
	var/atom/destination = guard_location || familiar_summoner
	if(companion_enemy)
		if(!can_fight_companion_enemy(companion_enemy))
			set_companion_enemy(null)
			detour = null
		else if(Adjacent(companion_enemy))
			if(!swinging && world.time >= next_companion_attack && !HAS_TRAIT(src, TRAIT_PACIFISM))
				next_companion_attack = world.time + 2 SECONDS
				companion_enemy.attack_animal(src)
			return
		else
			destination = companion_enemy
	if(destination.z != z || (!companion_enemy && !guard_location && get_dist(src, destination) <= 2) || loc == destination)
		return
	if(length(detour))
		var/turf/next = detour[1]
		if(next && next.z == z && get_dist(src, next) == 1 && next.can_traverse_safely(src) && step(src, get_dir(src, next)))
			detour?.Cut(1, 2)
			return
		detour = null
	var/direction = get_dir(src, destination)
	var/turf/direct = get_step(src, direction)
	if(direct && direct.can_traverse_safely(src) && step(src, direction))
		return
	// Only pathfind when blocked, and back off on unreachable destinations.
	if(world.time < next_detour || get_dist(src, destination) > 24)
		return
	next_detour = world.time + 3 SECONDS
	var/list/path = get_path_to(src, get_turf(destination), TYPE_PROC_REF(/turf, Heuristic_cardinal), 24, 24, guard_location == destination ? 0 : 1, allow_multiz = FALSE)
	if(length(path) > 1 && destination == (companion_enemy || guard_location || familiar_summoner))
		detour = path.Copy(2, min(length(path) + 1, 6))

/mob/living/simple_animal/pet/familiar/pondstone_toad
	familiar_plane = "elemental"
	name = "Pondstone Toad"
	desc = "This damp, heavy toad pulses with unseen strength. Its skin is cool and lined with mineral veins."
	animal_species = "Pondstone Toad"
	summoning_emote = "A deep thrum echoes beneath your feet, and a mossy toad pushes itself free from the earth, humming low."
	icon_state = "pondstone"
	icon_living = "pondstone"
	icon_dead = "pondstone_dead"
	buff_given = /datum/status_effect/buff/familiar/settled_weight
	inherent_spell = list(/obj/effect/proc_holder/spell/self/stillness_of_stone)
	STASTR = 11
	STAPER = 7
	STAINT = 9
	STACON = 11
	STASPD = 5
	STALUC = 9
	speak = list("Hrrrm.", "Grrup.", "Blorp.")
	speak_emote = list("croaks low", "grumbles")
	emote_hear = list("croaks lowly.", "lets out a bubbling sound.")
	emote_see = list("shudders like stone.", "thumps softly in place.")

/datum/status_effect/buff/familiar/settled_weight
	id = "settled_weight"
	effectedstats = list(STATKEY_STR = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/settled_weight

/atom/movable/screen/alert/status_effect/buff/familiar/settled_weight
	name = "Settled Weight"
	desc = "You feel just a touch more grounded. Pushing back has become a little easier."


/mob/living/simple_animal/pet/familiar/mist_lynx
	familiar_plane = "fae"
	name = "Mist Lynx"
	desc = "A ghostlike lynx, its eyes gleaming like twin moons. It never seems to blink, even when you're not looking."
	animal_species = "Mist Lynx"
	summoning_emote = "Mist coils into feline shape, resolving into a lynx with pale fur and unblinking silver eyes."
	icon_state = "mist"
	icon_living = "mist"
	icon_dead = "mist_dead"
	alpha = 150
	buff_given = /datum/status_effect/buff/familiar/silver_glance
	inherent_spell = list(/obj/effect/proc_holder/spell/self/lurking_step, /obj/effect/proc_holder/spell/self/veilbound_shift)
	pass_flags = PASSGRILLE | PASSMOB
	STASTR = 6
	STAPER = 11
	STAINT = 9
	STACON = 7
	STAWIL = 9
	STASPD = 13
	STALUC = 9
	speak = list("...") // mostly silent
	speak_emote = list("purrs softly", "whispers")
	emote_hear = list("lets out a soft yowl.", "whispers almost silently.")
	emote_see = list("pads in a circle.", "vanishes briefly, then reappears.")

/datum/status_effect/buff/familiar/silver_glance
	id = "silver_glance"
	effectedstats = list(STATKEY_PER = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/silver_glance

/atom/movable/screen/alert/status_effect/buff/familiar/silver_glance
	name = "Silver Glance"
	desc = "There's a flicker at the edge of your vision. You notice what others pass by."

/mob/living/simple_animal/pet/familiar/rune_rat
	familiar_plane = "fae"
	name = "Rune Rat"
	desc = "This rat leaves fading runes in the air as it twitches. The smell of old paper clings to its fur."
	animal_species = "Rune Rat"
	summoning_emote = "A faint spark dances through the air. A rat with a softly glowing tail scampers into existence."
	icon_state = "runerat"
	icon_living = "runerat"
	icon_dead = "runerat_dead"
	buff_given = /datum/status_effect/buff/familiar/threaded_thoughts
	inherent_spell = list(/obj/effect/proc_holder/spell/self/inscription_cache, /obj/effect/proc_holder/spell/self/recall_cache)
	STASTR = 5
	STAPER = 9
	STAINT = 11
	STACON = 7
	STAWIL = 8
	STASPD = 11
	speak = list("Skrii!", "Tik-tik.", "Chrr.")
	speak_emote = list("squeaks", "chatters")
	emote_hear = list("squeaks thoughtfully.", "sniffs the air.")
	emote_see = list("twitches its tail in patterns.", "skitters in a loop.")

/datum/status_effect/buff/familiar/threaded_thoughts
	id = "threaded_thoughts"
	effectedstats = list(STATKEY_INT = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/threaded_thoughts

/atom/movable/screen/alert/status_effect/buff/familiar/threaded_thoughts
	name = "Threaded Thoughts"
	desc = "Your thoughts gather more easily, like threads pulled into a tidy weave."

/mob/living/simple_animal/pet/familiar/vaporroot_wisp
	familiar_plane = "fae"
	name = "Vaporroot Wisp"
	blood_volume = 0
	desc = "This vaporroot wisp shimmers and shifts like smoke but feels solid enough to lean on."
	animal_species = "Vaporroot"
	summoning_emote = "A swirl of silvery mist gathers, coalescing into a small wisp of vaporroot."
	icon_state = "vaporroot"
	icon_living = "vaporroot"
	icon_dead = "vaporroot_dead"
	alpha = 150
	buff_given = /datum/status_effect/buff/familiar/quiet_resilience
	inherent_spell = list(/obj/effect/proc_holder/spell/self/soothing_bloom)
	pass_flags = PASSTABLE | PASSGRILLE | PASSMOB
	movement_type = FLYING
	flight_capable = TRUE
	STASTR = 4
	STACON = 11
	STAWIL = 9
	STASPD = 8
	speak = list("Fffff...", "Whuuuh.")
	speak_emote = list("whispers", "murmurs")
	emote_hear = list("hums softly.", "emits a calming mist.")
	emote_see = list("swirls in place.", "dissolves briefly.")

/datum/status_effect/buff/familiar/quiet_resilience
	id = "quiet_resilience"
	effectedstats = list(STATKEY_WIL = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/quiet_resilience

/atom/movable/screen/alert/status_effect/buff/familiar/quiet_resilience
	name = "Quiet Resilience"
	desc = "A calm strength hums beneath your skin. You breathe a little deeper."

/mob/living/simple_animal/pet/familiar/ashcoiler
	familiar_plane = "infernal"
	name = "Ashcoiler"
	desc = "This long-bodied snake coils slowly, like a heated rope. Its breath carries a faint scent of burnt herbs."
	summoning_emote = "Dust rises and circles before coiling into a gray-scaled creature that radiates dry, residual warmth."
	animal_species = "Ashcoiler"
	icon_state = "ashcoiler"
	icon_living = "ashcoiler"
	icon_dead = "ashcoiler_dead"
	butcher_results = list(/obj/item/ash = 1)
	buff_given = /datum/status_effect/buff/familiar/desert_bred_tenacity
	inherent_spell = list(/obj/effect/proc_holder/spell/self/smolder_shroud)
	STASTR = 7
	STAPER = 8
	STAINT = 9
	STACON = 9
	STAWIL = 11
	STASPD = 8
	STALUC = 8
	speak = list("Ssshh...", "Hhsss.", "Ffff.")
	speak_emote = list("hisses", "rasps")
	emote_hear = list("hisses faintly.", "breathes a puff of ash.")
	emote_see = list("slowly coils and uncoils.", "shifts weight in rhythm.")

/datum/status_effect/buff/familiar/desert_bred_tenacity
	id = "desert_bred_tenacity"
	effectedstats = list(STATKEY_WIL = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/desert_bred_tenacity

/atom/movable/screen/alert/status_effect/buff/familiar/desert_bred_tenacity
	name = "Desert-Bred Tenacity"
	desc = "You feel steady and patient, like something that has survived years without rain."

/mob/living/simple_animal/pet/familiar/glimmer_hare
	familiar_plane = "fae"
	name = "Glimmer Hare"
	desc = "A quick, nervy creature. Light bends strangely around its translucent body."
	summoning_emote = "The air glints, and a translucent hare twitches into existence."
	animal_species = "Glimmer Hare"
	icon_state = "glimmer"
	icon_living = "glimmer"
	icon_dead = "glimmer_dead"
	buff_given = /datum/status_effect/buff/familiar/lightstep
	inherent_spell = list(/obj/effect/proc_holder/spell/invoked/blink/glimmer_hare)
	STASTR = 4
	STAPER = 9
	STACON = 6
	STAWIL = 9
	STASPD = 9
	STALUC = 11
	alpha = 150
	speak = list("Tik!", "Tch!", "Hah!")
	speak_emote = list("chatters quickly", "chirps")
	emote_hear = list("thumps the ground.", "scatters some dust.")
	emote_see = list("dashes suddenly, then stops.", "vibrates subtly.")

/datum/status_effect/buff/familiar/lightstep
	id = "lightstep"
	effectedstats = list(STATKEY_SPD = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/lightstep

/atom/movable/screen/alert/status_effect/buff/familiar/lightstep
	name = "Lightstep"
	desc = "You move with just a touch more ease."

/mob/living/simple_animal/pet/familiar/hollow_antlerling
	familiar_plane = "fae"
	name = "Hollow Antlerling"
	desc = "A dog-sized deer with gleaming hollow antlers that emit flute-like sounds."
	summoning_emote = "A musical chime sounds. A tiny deer with antlers like bone flutes steps gently into view."
	animal_species = "Hollow Antlerling"
	icon_state = "antlerling"
	icon_living = "antlerling"
	icon_dead = "antlerling_dead"
	buff_given = /datum/status_effect/buff/familiar/soft_favor
	inherent_spell = list(/obj/effect/proc_holder/spell/self/verdant_veil)
	STASTR = 6
	STACON = 8
	STAWIL = 9
	STASPD = 9
	STALUC = 11
	speak = list("Hrrn.", "Mnnn.", "Chuff.")
	speak_emote = list("chimes softly", "calls out")
	emote_hear = list("lets out a musical chime.")
	emote_see = list("flickers like a mirage.", "steps just out of reach of falling dust.")

/datum/status_effect/buff/familiar/soft_favor
	id = "soft_favor"
	effectedstats = list(STATKEY_SPD = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/soft_favor

/atom/movable/screen/alert/status_effect/buff/familiar/soft_favor
	name = "Soft Favor"
	desc = "Fortune seems to tilt in your direction."

/mob/living/simple_animal/pet/familiar/gravemoss_serpent
	familiar_plane = "elemental"
	name = "Gravemoss Serpent"
	desc = "Its scales are flecked with lichen and grave-dust. Wherever it passes, roots twitch faintly in the soil."
	summoning_emote = "The ground heaves faintly as a long, moss-veiled serpent uncoils from it."
	animal_species = "Gravemoss Serpent"
	icon_state = "gravemoss"
	icon_living = "gravemoss"
	icon_dead = "gravemoss_dead"
	butcher_results = list(/obj/item/natural/dirtclod = 1)
	buff_given = /datum/status_effect/buff/familiar/burdened_coil
	inherent_spell = list(/obj/effect/proc_holder/spell/self/scent_of_the_grave)
	STASTR = 11
	STAPER = 8
	STAINT = 9
	STAWIL = 11
	STASPD = 6
	STALUC = 8
	speak = list("Grhh...", "Sssrrrh.", "Urrh.")
	speak_emote = list("hisses low", "mutters")
	emote_hear = list("rumbles from deep within.", "hisses like wind in roots.")
	emote_see = list("sinks halfway into the earth.", "gazes steadily.")

/datum/status_effect/buff/familiar/burdened_coil
	id = "burdened_coil"
	effectedstats = list(STATKEY_STR = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/burdened_coil

/atom/movable/screen/alert/status_effect/buff/familiar/burdened_coil
	name = "Burdened Coil"
	desc = "You feel grounded and steady, as if strength coils beneath your skin."

/mob/living/simple_animal/pet/familiar/starfield_crow
	familiar_plane = "fae"
	name = "Starfield Zad"
	desc = "Its glossy feathers shimmer with shifting constellations, eyes gleaming with uncanny awareness even in the darkest shadows."
	summoning_emote = "A rift in the air reveals a fragment of the starry void, from which a sleek zad with feathers like the night sky takes flight."
	animal_species = "Starfield Crow"
	icon_state = "crow_flying"
	icon_living = "crow_flying"
	icon_dead = "crow_dead"
	butcher_results = list(/obj/item/roguegem/amethyst = 1)//Worth effectively nothing. Calm down.
	buff_given = /datum/status_effect/buff/familiar/starseam
	inherent_spell = list(/obj/effect/proc_holder/spell/self/starseers_cry)
	pass_flags = PASSTABLE | PASSMOB
	movement_type = FLYING
	flight_capable = TRUE
	STASTR = 4
	STAPER = 11
	STACON = 6
	STAWIL = 8
	STALUC = 11
	speak = list("Kraa.", "Caw.", "Krrrk.")
	speak_emote = list("caws quietly", "croaks")
	emote_hear = list("lets out a knowing caw.", "chirps like stars ticking.")
	emote_see = list("flickers through constellations.", "tilts its head and vanishes for a second.")

/datum/status_effect/buff/familiar/starseam
	id = "starseam"
	effectedstats = list(STATKEY_PER = 1, STATKEY_LCK = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/starseam

/atom/movable/screen/alert/status_effect/buff/familiar/starseam
	name = "Starseam"
	desc = "You feel nudged by distant patterns. The world flows more legibly."

/mob/living/simple_animal/pet/familiar/emberdrake
	familiar_plane = "infernal"
	name = "Emberdrake"
	desc = "Tiny and warm to the touch, this drake's wingbeats stir old memories. Runes flicker behind it like afterimages."
	summoning_emote = "A hush falls as glowing ash collects into a fluttering emberdrake."
	animal_species = "Emberdrake"
	icon_state = "emberdrake"
	icon_living = "emberdrake"
	icon_dead = "emberdrake_dead"
	butcher_results = list(/obj/item/ash = 1)
	buff_given = /datum/status_effect/buff/familiar/steady_spark
	inherent_spell = list(/obj/effect/proc_holder/spell/invoked/pyroclastic_puff)
	STASTR = 9
	STAPER = 8
	STAINT = 11
	STACON = 11
	STAWIL = 9
	STASPD = 8
	STALUC = 8
	speak = list("Ffff.", "Rrrhh.", "Chhhh.")
	speak_emote = list("crackles", "speaks warmly")
	emote_hear = list("rumbles like a hearth.", "flickers with flame.")
	emote_see = list("glows briefly brighter.", "leaves a brief heat haze.")

/datum/status_effect/buff/familiar/steady_spark
	id = "steady_spark"
	effectedstats = list(STATKEY_INT = 1, STATKEY_CON = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/steady_spark

/atom/movable/screen/alert/status_effect/buff/familiar/steady_spark
	name = "Steady Spark"
	desc = "Your thoughts don't burn, they smolder. Clear, slow, and lasting."

/mob/living/simple_animal/pet/familiar/ripplefox
	familiar_plane = "fae"
	name = "Ripplefox"
	desc = "They flickers when not directly observed. Leaves no tracks. You're not always sure they're still nearby."
	summoning_emote = "A ripple in the air becomes a sleek fox, their fur twitching between shades of color as they pads forth."
	animal_species = "Ripplefox"
	icon_state = "ripple"
	icon_living = "ripple"
	icon_dead = "ripple_dead"
	buff_given = /datum/status_effect/buff/familiar/subtle_slip
	inherent_spell = list(/obj/effect/proc_holder/spell/self/phantom_flicker)
	STASTR = 5
	STACON = 8
	STAWIL = 9
	STASPD = 11
	STALUC = 11
	speak = list("Yip!", "Hrrnk.", "Tchk-tchk.")
	speak_emote = list("whispers fast", "speaks quickly")
	emote_hear = list("lets out a playful yip.", "laughs like water in motion.")
	emote_see = list("blurs like a ripple.", "isn't where it was a second ago.")

/datum/status_effect/buff/familiar/subtle_slip
	id = "subtle_slip"
	effectedstats = list(STATKEY_SPD = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/subtle_slip

/atom/movable/screen/alert/status_effect/buff/familiar/subtle_slip
	name = "Subtle Slip"
	desc = "Things seem a bit looser around you, a gap, a chance, a beat ahead."

/mob/living/simple_animal/pet/familiar/whisper_stoat
	familiar_plane = "fae"
	name = "Whisper Stoat"
	desc = "Its gaze is too knowing. It tilts its head as if listening to something inside your skull."
	summoning_emote = "A thought twists into form, a tiny stoat slinks into view."
	animal_species = "Whisper Stoat"
	icon_state = "whisper"
	icon_living = "whisper"
	icon_dead = "whisper_dead"
	buff_given = /datum/status_effect/buff/familiar/noticed_thought
	inherent_spell = list(/obj/effect/proc_holder/spell/self/phantasm_fade)
	STASTR = 5
	STAPER = 11
	STAINT = 11
	STACON = 7
	STAWIL = 8
	STASPD = 11
	STALUC = 9
	speak = list("Tchhh.", "Hmm.", "Skkk.")
	speak_emote = list("mutters", "speaks softly")
	emote_hear = list("murmurs in your direction.", "makes a sound you forget instantly.")
	emote_see = list("wraps around a shadow.", "slips behind a thought.")

/datum/status_effect/buff/familiar/noticed_thought
	id = "noticed_thought"
	effectedstats = list(STATKEY_PER = 1, STATKEY_INT = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/noticed_thought

/atom/movable/screen/alert/status_effect/buff/familiar/noticed_thought
	name = "Noticed Thought"
	desc = "Everything makes just a bit more sense. You catch patterns more quickly."

/mob/living/simple_animal/pet/familiar/thornback_turtle
	familiar_plane = "elemental"
	name = "Thornback Turtle"
	desc = "It barely moves, but seems unshakable. Vines twist gently around its limbs."
	summoning_emote = "The ground gives a slow rumble. A turtle with a bark-like shell emerges from the soil."
	animal_species = "Thornback Turtle"
	icon_state = "thornback"
	icon_living = "thornback"
	icon_dead = "thornback_dead"
	buff_given = /datum/status_effect/buff/familiar/worn_stone
	inherent_spell = list(/obj/effect/proc_holder/spell/self/verdant_sprout)
	STASPD = 5
	STAPER = 7
	STAINT = 9
	STACON = 11
	STAWIL = 12
	STALUC = 8
	speak = list("Hrmm.", "Grunk.", "Mmm.")
	speak_emote = list("rumbles", "speaks slowly")
	emote_hear = list("grunts like shifting boulders.", "sighs like old wood.")
	emote_see = list("retracts slightly into its shell.", "blinks slowly.")

/datum/status_effect/buff/familiar/worn_stone
	id = "worn_stone"
	effectedstats = list(STATKEY_STR = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/worn_stone

/atom/movable/screen/alert/status_effect/buff/familiar/worn_stone
	name = "Worn Stone"
	desc = "Nothing feels urgent. You can take your time... and take a hit."

/mob/living/simple_animal/pet/familiar/cerberus
	familiar_plane = "infernal"
	name = "Cerberus"
	desc = "A three-headed dog with a fearsome presence and an aura of infernal power."
	animal_species = "Cerberus"
	summoning_emote = "A pit of flame opens in the ground, a three-headed dog leaping forth from the inferno."
	icon_state = "cerberus"
	icon_living = "cerberus"
	icon_dead = "cerberus_dead"
	buff_given = /datum/status_effect/buff/familiar/infernal_rage
	STASTR = 11
	STAPER = 8
	STAINT = 8
	STACON = 11
	STAWIL = 9
	STASPD = 8
	STALUC = 8
	speak = list("Grr.", "Rrr.", "WOOF!")
	speak_emote = list("growls", "barks")
	emote_hear = list("lets out a low growl.", "barks loudly.")
	emote_see = list("gnashes at the air.", "snarls menacingly.")

/datum/status_effect/buff/familiar/infernal_rage
	id = "infernal_rage"
	effectedstats = list(STATKEY_STR = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/infernal_rage

/atom/movable/screen/alert/status_effect/buff/familiar/infernal_rage
	name = "Infernal Rage"
	desc = "Your muscles burn, your heart races. If this energy is not spent, it could consume you."

/mob/living/simple_animal/pet/familiar/imp
	familiar_plane = "infernal"
	name = "Imp"
	desc = "A small, mischievous demon with a mystical air."
	animal_species = "Imp"
	summoning_emote = "A mass of purple energy shimmers before you, a small imp launching itself from it."
	icon_state = "imp"
	icon_living = "imp"
	icon_dead = "imp_dead"
	buff_given = /datum/status_effect/buff/familiar/devils_luck
	pass_flags = PASSTABLE | PASSMOB
	movement_type = FLYING
	flight_capable = TRUE
	STASTR = 8
	STAPER = 8
	STAINT = 11
	STACON = 8
	STAWIL = 8
	STASPD = 9
	STALUC = 11
	speak = list("Kehehe.", "Hehe.", "Kekeke.")
	speak_emote = list("shrieks", "cackles")
	emote_hear = list("yips horribly.", "cackles maddeningly.")
	emote_see = list("looms in place ominously, wings swooping.", "grins menacingly.")

/datum/status_effect/buff/familiar/devils_luck
	id = "devils_luck"
	effectedstats = list(STATKEY_LCK = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/devils_luck

/atom/movable/screen/alert/status_effect/buff/familiar/devils_luck
	name = "Devil's Luck"
	desc = "An uncanny fortune follows you, though you feel it may come at a horrible cost."

/mob/living/simple_animal/pet/familiar/bigdog
	name = "Greater Hound"
	desc = "A large, loyal canine companion. It's said these large dogs are the spirits of the hunt."
	animal_species = "Greater Hound"
	summoning_emote = "The wind howls and your heart drums in your ears like a stampede. You turn around, and a large hound seems to have appeared before you."
	icon_state = "bigdog"
	icon_living = "bigdog"
	icon_dead = "bigdog_dead"
	buff_given = /datum/status_effect/buff/familiar/infernal_rage
	STASTR = 9
	STAPER = 8
	STAINT = 8
	STACON = 11
	STAWIL = 8
	STASPD = 11
	STALUC = 8
	speak = list("Hrrr.", "Arf.", "Grrr.")
	speak_emote = list("growls", "barks")
	emote_hear = list("yaps, a heavy wisdom in its tone.", "howls.")
	emote_see = list("digs idly at the ground.", "sniffs the air.")

/datum/status_effect/buff/familiar/will_of_the_hunt
	id = "will_of_the_hunt"
	effectedstats = list(STATKEY_SPD = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/will_of_the_hunt

/atom/movable/screen/alert/status_effect/buff/familiar/will_of_the_hunt
	name = "Will of the Hunt"
	desc = "A primal instinct guides your actions, you feel you must run. You must chase."

/mob/living/simple_animal/pet/familiar/magicat
	name = "Penumbral Stalker"
	blood_volume = 0
	desc = "A shadowy feline that moves with an eerie grace. Its eyes gleam with an unsettling wisdom."
	animal_species = "Penumbral Stalker"
	summoning_emote = "The darkest edges of your vision slip before you, merging into a void that takes the form of a housecat."
	icon = 'icons/mob/pets.dmi'
	icon_state = "cat"
	icon_living = "cat"
	icon_dead = "cat_dead"
	buff_given = /datum/status_effect/buff/familiar/dark_knowledge
	STASTR = 8
	STAPER = 9
	STAINT = 11
	STACON = 8
	STAWIL = 8
	STASPD = 11
	STALUC = 8
	speak = list("Mrrp.", "Miao.", "Hsss.")
	speak_emote = list("hisses", "purrs")
	emote_hear = list("Yowls into the air, an unnatural silence following soon after.", "purrs softly.")
	emote_see = list("pads silently across the ground.", "purrs, the vibrations shaking the cat's form.")

/datum/status_effect/buff/familiar/dark_knowledge
	id = "dark_knowledge"
	effectedstats = list(STATKEY_INT = 1)
	alert_type = /atom/movable/screen/alert/status_effect/buff/familiar/dark_knowledge

/atom/movable/screen/alert/status_effect/buff/familiar/dark_knowledge
	name = "Dark Knowledge"
	desc = "The darkest corners of your mind seem to have been dredged up to the surface of your consciousness. How could you have forgotten all of this?"


/mob/living/simple_animal/pet/familiar/sprite
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Sprite"
	desc = "A playful fae that flies and brews potions."
	animal_species = "Sprite"
	familiar_plane = "fae"
	icon = 'icons/roguetown/mob/ochre_familiars.dmi'
	icon_state = "sprite"
	icon_living = "sprite"
	icon_dead = "sprite"
	movement_type = FLYING
	flight_capable = TRUE

/mob/living/simple_animal/pet/familiar/hellhound
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Hellhound"
	desc = "A hound whose infernal flames offer warmth."
	animal_species = "Hellhound"
	familiar_plane = "infernal"
	icon = 'icons/roguetown/mob/ochre_familiars.dmi'
	icon_state = "hellhound"
	icon_living = "hellhound"
	icon_dead = "hellhound"

/mob/living/simple_animal/pet/familiar/warden
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Warden"
	blood_volume = 0
	desc = "A sturdy elemental that can reshape its body."
	animal_species = "Warden"
	familiar_plane = "elemental"
	icon = 'icons/roguetown/mob/ochre_familiars.dmi'
	icon_state = "warden"
	icon_living = "warden"
	icon_dead = "warden"

/mob/living/simple_animal/pet/familiar/void_drakeling
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Void Drakeling"
	desc = "A small creature of the Void that feeds on planar essence."
	animal_species = "Void Drakeling"
	familiar_plane = "void"
	icon = 'icons/roguetown/mob/ochre_familiars.dmi'
	icon_state = "drakeling"
	icon_living = "drakeling"
	icon_dead = "drakeling"

/mob/living/simple_animal/pet/familiar/brass_thrum
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Brass Thrum"
	blood_volume = 0
	desc = "A brass automaton with a rhythmic hum."
	animal_species = "Brass Thrum"
	familiar_plane = "elemental"
	icon = 'icons/mob/drone.dmi'
	icon_state = "drone_clock"
	icon_living = "drone_clock"
	icon_dead = "drone_clock"

/mob/living/simple_animal/pet/familiar/gemspire_beetle
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Gemspire Beetle"
	blood_volume = 0
	desc = "A beetle with crystal spires and a clockwork body."
	animal_species = "Gemspire Beetle"
	familiar_plane = "elemental"
	icon = 'icons/mob/drone.dmi'
	icon_state = "drone_gem"
	icon_living = "drone_gem"
	icon_dead = "drone_gem"

/mob/living/simple_animal/pet/familiar/infernal_armour
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Infernal Armour"
	blood_volume = 0
	desc = "An empty suit of armour held together by infernal fire."
	animal_species = "Infernal Armour"
	familiar_plane = "infernal"
	icon = 'icons/roguetown/mob/ochre_familiars.dmi'
	icon_state = "infernal_armour"
	icon_living = "infernal_armour"
	icon_dead = "infernal_armour"

/mob/living/simple_animal/pet/familiar/infernal_blade
	buff_given = null
	summoning_emote = "A planar familiar takes shape!"
	name = "Infernal Blade"
	blood_volume = 0
	desc = "A blade that sings with infernal power."
	animal_species = "Infernal Blade"
	familiar_plane = "infernal"
	icon = 'icons/roguetown/mob/ochre_familiars.dmi'
	icon_state = "infernal_blade"
	icon_living = "infernal_blade"
	icon_dead = "infernal_blade"
