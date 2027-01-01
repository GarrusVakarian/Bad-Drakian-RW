/// Assoc list mapping /datum/charflaw typepaths to detached instances. Mainly for getting stuff like names from the typepath.
/// Initialized at runtime. Should remain stable if nobody's calling procs on New().
GLOBAL_LIST_INIT(charflaw_singletons, init_charflaw_singletons())

/// Associative list mapping the "menu name" of each vice in the list to its typepath. This list is all of the vices you can choose. 
/// Used primarily for adding a vice, but also for randomly picking a vice from the selectable space. Try pick_assoc().
GLOBAL_LIST_INIT(character_flaws, list(
	"Alcoholic"=/datum/charflaw/addiction/alcoholic,
	"Asundered Mind (+2 Q-Points)"=/datum/charflaw/mind_broken,
	"Bad Sight (+2 Q-Points)"=/datum/charflaw/badsight,
	"Blindness (+2 Q-Points)"=/datum/charflaw/noeyeall,
	"Clingy"=/datum/charflaw/clingy,
	"Colorblind (+2 Q-Points)"=/datum/charflaw/colorblind,
	"Compliant"=/datum/charflaw/compliant,
	"Corpulent"=/datum/charflaw/addiction/corpulent,
	"Critical Weakness (+2 Q-Points)"=/datum/charflaw/critweakness,
	"Cyclops (L) (+2 Q-Points)"=/datum/charflaw/noeyel,
	"Cyclops (R) (+2 Q-Points)"=/datum/charflaw/noeyer,
	"Devout Follower"=/datum/charflaw/addiction/godfearing,
	"Greedy"=/datum/charflaw/greedy,
	"Heavy Eyelids"=/datum/charflaw/heavy_eyelids,
	"Indebted"=/datum/charflaw/indebted,
	"Isolationist"=/datum/charflaw/isolationist,
	"Caffiend"=/datum/charflaw/addiction/caffiend,
	"Junkie"=/datum/charflaw/addiction/junkie,
	"Lawless"=/datum/charflaw/lawless,
	"Marked by Baotha" =/datum/charflaw/marked_by_baotha,
	"Leper (+1 Q-Points)"=/datum/charflaw/leprosy,
	"Loose Straps"=/datum/charflaw/loose_armor,
	"Masochist"=/datum/charflaw/addiction/masochist,
	"Missing Nose"=/datum/charflaw/missing_nose,
	"Mute (+2 Q-Points)"=/datum/charflaw/mute,
	"Narcoleptic (+2 Q-Points)"=/datum/charflaw/narcoleptic,
	"Nude Sleeper"=/datum/charflaw/nude_sleeper,
	"Nudist"=/datum/charflaw/nudist,
	"Nymphomaniac"=/datum/charflaw/addiction/lovefiend,
	"Pacifism"=/datum/charflaw/pacifism,
	"Paranoid"=/datum/charflaw/paranoid,
	"Random or No Flaw"=/datum/charflaw/randflaw,
	"Sadist"=/datum/charflaw/addiction/sadist,
	"Silver Weakness"=/datum/charflaw/silverweakness,
	"Sleepless (+2 Q-Points)"=/datum/charflaw/sleepless,
	"Smoker"=/datum/charflaw/addiction/smoker,
	"Unintelligible (+2 Q-Points)"=/datum/charflaw/unintelligible,
	"Wood Arm (L) (+2 Q-Points)"=/datum/charflaw/limbloss/arm_l,
	"Wood Arm (R) (+2 Q-Points)"=/datum/charflaw/limbloss/arm_r,
	"Wood Leg (L) (+2 Q-Points)"=/datum/charflaw/limbloss/leg_l,
	"Wood Leg (R) (+2 Q-Points)"=/datum/charflaw/limbloss/leg_r,
	"Hemophage (+2 Q-Points)"=/datum/charflaw/hemophage,
	"Feeble-bodied"=/datum/charflaw/weak,
	"Frail"=/datum/charflaw/frail,
	"Doddering"=/datum/charflaw/slow,
	"Nimrodded"=/datum/charflaw/dull,
	"Unlucky"=/datum/charflaw/unlucky,
	"Weak Heart (+2 Q-Points)"=/datum/charflaw/weak_heart,
	))

/// Racial drawbacks cannot also fund the equivalent selectable vice.
/proc/vice_conflicts_with_species(vice_type, datum/species/species)
	if(!istype(species))
		return FALSE
	if(ispath(vice_type, /datum/charflaw/weak_heart))
		return species.construct || (NOBLOOD in species.species_traits)
	return ispath(vice_type, /datum/charflaw/critweakness) && (TRAIT_CRITICAL_WEAKNESS in species.inherent_traits)

/datum/charflaw
	var/name
	var/desc
	var/ephemeral = FALSE // This flaw is currently disabled and will not process
	var/point_value = 1 // Quirk points granted by this vice. Insignificant vices set this to zero.

/datum/charflaw/proc/on_mob_creation(mob/user, live_refresh = FALSE)
	return

/datum/charflaw/proc/fits_prosthetic_preferences(datum/preferences/prefs)
	return TRUE

/datum/charflaw/proc/apply_post_equipment(mob/user)
	return

/datum/charflaw/proc/flaw_on_life(mob/user)
	return

// Called when a vice is removed from a character to clean up persistent effects
/datum/charflaw/proc/on_removal(mob/user)
	return

/datum/charflaw/proc/on_bath(mob/user)
	return

/// Removes our main flaw for good, letting it clean up its lasting effects first, such as Blindness taking its senses back.
/mob/living/carbon/human/proc/remove_charflaw()
	// Blindness can also occupy a secondary vice slot on BD.
	var/datum/charflaw/noeyeall/blindness = get_flaw(/datum/charflaw/noeyeall)
	if(blindness && blindness != charflaw)
		remove_transformation_vice(blindness)
	if(charflaw)
		remove_transformation_vice(charflaw)
		charflaw = null

/mob/living/carbon/human/proc/remove_transformation_vice(datum/charflaw/vice)
	vice.on_removal(src)
	vices -= vice
	if(form_preference_vices?[vice.type] == vice)
		form_preference_vices -= vice.type
	qdel(vice)

/mob/proc/has_flaw(flaw)
	return

/mob/living/carbon/human/has_flaw(flaw)
	if(!flaw)
		return
	// Check new multiple vices system
	if(length(vices))
		for(var/datum/charflaw/vice in vices)
			if(istype(vice, flaw))
				return TRUE
	// Legacy single vice check
	if(istype(charflaw, flaw))
		return TRUE
	return FALSE

/mob/proc/get_flaw(flaw_type)
	return

/mob/living/carbon/human/get_flaw(flaw_type)
	if(!flaw_type)
		return
	// Check new multiple vices system
	if(length(vices))
		for(var/datum/charflaw/vice in vices)
			if(istype(vice, flaw_type))
				return vice
	// Legacy single vice check
	if(istype(charflaw, flaw_type))
		return charflaw
	return

/datum/charflaw/randflaw
	name = "Random or None"
	desc = "A 50% chance to be given a random flaw, or a 50% chance to have NO flaw."

/datum/charflaw/randflaw/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	if(prob(50))
		var/flawz = GLOB.character_flaws.Copy()
		var/charflaw = pick_n_take(flawz)
		charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/noflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/noflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		H.charflaw = new charflaw()
		H.charflaw.on_mob_creation(H)
	else
		H.charflaw = new /datum/charflaw/eznoflaw()
		H.charflaw.on_mob_creation(H)


/datum/charflaw/eznoflaw
	name = "No Flaw"
	desc = "I'm a normal person, how rare!"
	point_value = 0 // Not a flaw.

/datum/charflaw/noflaw
	name = "No Flaw (-3 TRI)"
	desc = "I'm a normal person, how rare! (Consumes 3 triumphs or gives a random flaw.)"
	point_value = 0 // Not a flaw.

/datum/charflaw/noflaw/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	if(H.get_triumphs() < NO_FLAW_TRIUMPH_COST)
		var/flawz = GLOB.character_flaws.Copy()
		var/charflaw = pick_n_take(flawz)
		charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/randflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/randflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		H.charflaw = new charflaw()
		H.charflaw.on_mob_creation(H)
	else
		H.adjust_triumphs(-NO_FLAW_TRIUMPH_COST)

/datum/charflaw/badsight
	name = "Bad Eyesight"
	desc = "I need spectacles to see normally from my years spent reading books."
	point_value = 2

/datum/charflaw/badsight/flaw_on_life(mob/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(H.wear_mask)
		if(isclothing(H.wear_mask))
			if(istype(H.wear_mask, /obj/item/clothing/mask/rogue/spectacles))
				var/obj/item/I = H.wear_mask
				if(!I.obj_broken)
					return
	H.blur_eyes(2)
	H.apply_status_effect(/datum/status_effect/debuff/badvision)

/datum/status_effect/debuff/badvision
	id = "badvision"
	alert_type = null
	effectedstats = list(STATKEY_PER = -20, STATKEY_SPD = -5)
	duration = 10 SECONDS

/datum/charflaw/badsight/on_mob_creation(mob/user)
	..()
	// we don't seem to have a mind when on_mob_creation fires, so set up a timer to check when we probably will
	if(ishuman(user))
		addtimer(CALLBACK(src, PROC_REF(apply_effects), user, user.mind), 10 SECONDS)

/datum/charflaw/badsight/proc/apply_effects(mob/living/carbon/human/user, datum/mind/initial_mind)
	if(QDELETED(user) || !user.mind || (initial_mind && user.mind != initial_mind) || !user.has_flaw(type))
		return
	user.adjust_skillrank(/datum/skill/misc/reading, 1, TRUE)
	if(!user.mind.special_items["Spectacles"])
		user.mind.special_items["Spectacles"] = /obj/item/clothing/mask/rogue/spectacles

/datum/charflaw/paranoid
	name = "Paranoid"
	desc = "I'm even more anxious than most people. I'm extra paranoid of other races and the sight of blood."
	var/last_check = 0

/datum/charflaw/paranoid/flaw_on_life(mob/user)
	if(world.time < last_check + 10 SECONDS)
		return
	if(!user)
		return
	last_check = world.time
	var/cnt = 0
	for(var/mob/living/carbon/human/L in hearers(7, user))
		if(L == src)
			continue
		if(L.stat)
			continue
		if(L.dna?.species)
			if(ishuman(user))
				var/mob/living/carbon/human/H = user
				if(L.dna.species.id != H.dna.species.id)
					cnt++
		if(cnt > 2)
			break
	if(cnt > 2)
		user.add_stress(/datum/stressevent/paracrowd)
	cnt = 0
	for(var/obj/effect/decal/cleanable/blood/B in view(7, user))
		cnt++
		if(cnt > 3)
			break
	if(cnt > 6)
		user.add_stress(/datum/stressevent/parablood)

/datum/charflaw/isolationist
	name = "Isolationist"
	desc = "I don't like being near people. They might be trying to do something to me..."
	var/last_check = 0

/datum/charflaw/isolationist/flaw_on_life(mob/user)
	. = ..()
	if(world.time < last_check + 10 SECONDS)
		return
	if(!user)
		return
	last_check = world.time
	var/cnt = 0
	for(var/mob/living/carbon/human/L in hearers(7, user))
		if(L == user)
			continue
		if(L.stat)
			continue
		if(L.dna.species)
			cnt++
		if(cnt > 3)
			break
	var/mob/living/carbon/P = user
	if(cnt > 3)
		P.add_stress(/datum/stressevent/crowd)

/datum/charflaw/clingy
	name = "Clingy"
	desc = "I like being around people, it's just so lively..."
	point_value = 0 // Most popular flaw and it's barely considered one. No points for being wholly inconsequential.
	var/last_check = 0

/datum/charflaw/clingy/flaw_on_life(mob/user)
	. = ..()
	if(world.time < last_check + 10 SECONDS)
		return
	if(!user)
		return
	last_check = world.time
	var/cnt = 0
	for(var/mob/living/carbon/human/L in hearers(7, user))
		if(L == user)
			continue
		if(L.stat)
			continue
		if(L.dna.species)
			cnt++
		if(cnt > 1)
			break
	var/mob/living/carbon/P = user
	if(cnt < 1)
		P.add_stress(/datum/stressevent/nopeople)

/datum/charflaw/noeyer
	name = "Cyclops (R)"
	desc = "I lost my right eye long ago."
	point_value = 2

	var/datum/wound/vice_eye_wound

/datum/charflaw/noeyer/on_mob_creation(mob/user, live_refresh = FALSE)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(!live_refresh && !H.wear_mask)
		H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/eyepatch(H), SLOT_WEAR_MASK)
	var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
	vice_eye_wound = head?.add_wound(/datum/wound/facial/eyes/right/permanent)
	H.update_fov_angles()

/datum/charflaw/noeyer/on_removal(mob/living/carbon/human/user)
	var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
	if(vice_eye_wound && (vice_eye_wound in head?.wounds))
		head.remove_wound(vice_eye_wound)
		user.update_fov_angles()

/datum/charflaw/noeyel
	name = "Cyclops (L)"
	desc = "I lost my left eye long ago."
	point_value = 2

	var/datum/wound/vice_eye_wound

/datum/charflaw/noeyel/on_mob_creation(mob/user, live_refresh = FALSE)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(!live_refresh && !H.wear_mask)
		H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/eyepatch/left(H), SLOT_WEAR_MASK)
	var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
	vice_eye_wound = head?.add_wound(/datum/wound/facial/eyes/left/permanent)
	H.update_fov_angles()

/datum/charflaw/noeyel/on_removal(mob/living/carbon/human/user)
	var/obj/item/bodypart/head/head = user.get_bodypart(BODY_ZONE_HEAD)
	if(vice_eye_wound && (vice_eye_wound in head?.wounds))
		head.remove_wound(vice_eye_wound)
		user.update_fov_angles()

/datum/charflaw/noeyeall
	name = "Blindness"
	desc = "Either through tragedy or an unlucky hand dealt at birth, I am completely blind. <br>\
	<small>I sense my immediate surroundings and hear echoes of movement and speech. I can feel things by examining them and learn familiar faces and voices. Stairs are dangerous without a walking stick or guide.<br>\
	Shift-click yourself and expand Mechanics for instructions.</small>"
	point_value = 2
	/// The blind senses this flaw gave, so they can be taken away again if the flaw is removed.
	var/datum/weakref/given_senses

/datum/charflaw/noeyeall/on_mob_creation(mob/user)
	..()
	// Preview dummies get every flaw applied, and have no use for a processing component and timers.
	if(!ishuman(user) || istype(user, /mob/living/carbon/human/dummy))
		return
	var/mob/living/carbon/human/blind_human = user
	ADD_TRAIT(blind_human, TRAIT_BLIND_NITE_VISION, "[type]")
	blind_human.refresh_blind_typing_indicators()
	// Pref Refresh rebuilds the vice. Replacing its component would clear the shared darkness overlay and traits.
	var/datum/component/blind_senses/existing_senses = blind_human.GetComponent(/datum/component/blind_senses)
	if(existing_senses)
		given_senses = WEAKREF(existing_senses)
		return
	given_senses = WEAKREF(blind_human.AddComponent(/datum/component/blind_senses))
	// Neither the player nor the mind is attached yet when flaws apply
	addtimer(CALLBACK(src, PROC_REF(finish_setup), blind_human), 5 SECONDS)

/**
 * Once the class is picked, stashes a wooden staff and a blindfold, and gives the player a short reminder of how they get around.
 *
 * Both go in the stash rather than on the body, since some classes already start with a staff or a mask of their own.
 */
/datum/charflaw/noeyeall/proc/finish_setup(mob/living/carbon/human/blind_human)
	if(QDELETED(blind_human) || !given_senses?.resolve())
		return
	if(blind_human.advsetup)
		addtimer(CALLBACK(src, PROC_REF(finish_setup), blind_human), 5 SECONDS)
		return
	blind_human.mind?.special_items["Wooden Staff"] = /obj/item/rogueweapon/woodstaff
	blind_human.mind?.special_items["Blindfold"] = /obj/item/clothing/glasses/blindfold
	to_chat(blind_human, span_info("I am blind. A wooden staff and blindfold await me in my stash. Shift-click yourself and expand Mechanics to learn how to navigate."))

/// Takes away the blind senses this flaw gave, so the mob can see again.
/datum/charflaw/noeyeall/on_removal(mob/user)
	REMOVE_TRAIT(user, TRAIT_BLIND_NITE_VISION, "[type]")
	user.refresh_blind_typing_indicators()
	var/datum/component/blind_senses/senses = given_senses?.resolve()
	if(senses)
		qdel(senses)
	given_senses = null
	return ..()

/datum/charflaw/colorblind
	name = "Colorblind"
	desc = "I was cursed with flawed eyesight from birth, and can't discern things others can. Incompatible with Night-eyed virtue."
	point_value = 2

	var/datum/client_colour/vice_colour

/datum/charflaw/colorblind/on_mob_creation(mob/user)
	..()
	if(!user.get_client_color(/datum/client_colour/monochrome))
		vice_colour = user.add_client_colour(/datum/client_colour/monochrome)

/datum/charflaw/colorblind/on_removal(mob/user)
	if(vice_colour && user.get_client_color(/datum/client_colour/monochrome) == vice_colour)
		user.remove_client_colour(/datum/client_colour/monochrome)

/datum/charflaw/compliant
	name = "Compliant"
	desc = "No matter how hard I try, I can't put up a fight against others. <br>\
	<small>I will fail every attempt to resist out of a grab, and others will always be able to break free of mine. Thieves will be able to rob me without issue.</small>"

/datum/charflaw/compliant/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_COMPLIANT, TRAIT_GENERIC)
		H.compliance = 1
		H.apply_status_effect(/datum/status_effect/compliance)

/datum/charflaw/compliant/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_COMPLIANT, TRAIT_GENERIC)
		H.compliance = 0
		H.remove_status_effect(/datum/status_effect/compliance)

/datum/charflaw/nudist
	name = "Nudist"
	desc = "I refuse to wear clothes. They are a hindrance to my freedom. I can tolerate certain accessories."

/datum/charflaw/nudist/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_NUDIST, TRAIT_GENERIC)

/datum/charflaw/nudist/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_NUDIST, TRAIT_GENERIC)

/datum/charflaw/inhumen_anatomy
	name = "Inhumen Anatomy"
	desc = "My anatomy is inhumen, preventing me from wearing hats and shoes."

/datum/charflaw/inhumen_anatomy/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_INHUMEN_ANATOMY, TRAIT_GENERIC)

/datum/charflaw/inhumen_anatomy/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_INHUMEN_ANATOMY, TRAIT_GENERIC)

/datum/charflaw/missing_nose
	name = "Missing Nose"
	desc = "I struggle to breathe. My stamina regeneration is halved."

/datum/charflaw/missing_nose/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_MISSING_NOSE, TRAIT_GENERIC)

/datum/charflaw/missing_nose/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_MISSING_NOSE, TRAIT_GENERIC)

/datum/charflaw/disfigured
	name = "Disfigured"
	desc = "No one can recognize me. My face has been permanently altered."

/datum/charflaw/disfigured/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_DISFIGURED, TRAIT_GENERIC)

/datum/charflaw/disfigured/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_DISFIGURED, TRAIT_GENERIC)

/datum/charflaw/pacifism
	name = "Pacifist"
	desc = "I cannot harm another living being."

/datum/charflaw/pacifism/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_PACIFISM, TRAIT_GENERIC)

/datum/charflaw/pacifism/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_PACIFISM, TRAIT_GENERIC)

/datum/charflaw/nude_sleeper
	name = "Nude Sleeper"
	desc = "I can't fall asleep unless I'm nude and in bed. I cannot sleep while wearing equipment. (Unremovable clothing and certain accessories are allowed.)"

/datum/charflaw/nude_sleeper/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_NUDE_SLEEPER, TRAIT_GENERIC)

/datum/charflaw/nude_sleeper/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_NUDE_SLEEPER, TRAIT_GENERIC)

/datum/charflaw/loose_armor
	name = "Loose Straps"
	desc = "My armor never seems to fit quite right. It has a nasty habit of exploding off my body when under inordinate stress."

/datum/charflaw/loose_armor/on_mob_creation(mob/user)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	ADD_TRAIT(H, TRAIT_LOOSE_STRAPS, TRAIT_GENERIC)

/datum/charflaw/loose_armor/on_removal(mob/user)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	REMOVE_TRAIT(H, TRAIT_LOOSE_STRAPS, TRAIT_GENERIC)

/datum/charflaw/unintelligible
	name = "Unintelligible"
	desc = "I cannot speak the common tongue!"
	point_value = 2

	var/list/removed_common_sources
	var/removed_reading_ranks = 0

/datum/charflaw/unintelligible/on_mob_creation(mob/user)
	var/mob/living/carbon/human/recipient = user
	addtimer(CALLBACK(src, PROC_REF(unintelligible_apply), recipient), 5 SECONDS)

/datum/charflaw/unintelligible/proc/unintelligible_apply(mob/living/carbon/human/user)
	if(user.advsetup)
		addtimer(CALLBACK(src, PROC_REF(unintelligible_apply), user), 5 SECONDS)
		return
	var/datum/language_holder/holder = user.get_language_holder()
	var/list/common_sources = holder?.languages?[/datum/language/common]
	removed_common_sources = common_sources?.Copy()
	user.remove_language(/datum/language/common, source = LANGUAGE_SOURCE_ALL)
	var/reading_rank = user.get_skill_level(/datum/skill/misc/reading)
	user.adjust_skillrank(/datum/skill/misc/reading, -6, TRUE)
	removed_reading_ranks = reading_rank - user.get_skill_level(/datum/skill/misc/reading)

/datum/charflaw/unintelligible/on_removal(mob/living/carbon/human/user)
	for(var/source in removed_common_sources)
		user.grant_language(/datum/language/common, source = source)
	if(removed_reading_ranks)
		user.adjust_skillrank(/datum/skill/misc/reading, removed_reading_ranks, TRUE)

/datum/charflaw/greedy
	name = "Greedy"
	desc = "I need more and more mammons, whether carried or saved in the bank! I've also become good at knowing how much things are worth."
	var/last_checked_mammons = 0
	var/required_mammons = 0
	var/next_mammon_increase = 0
	var/last_passed_check = 0
	var/first_tick = FALSE
	var/extra_increment_value = 0

/datum/charflaw/greedy/on_mob_creation(mob/user)
	next_mammon_increase = world.time + rand(25 MINUTES, 35 MINUTES)
	last_passed_check = world.time
	ADD_TRAIT(user, TRAIT_SEEPRICES_SHITTY, REF(src))

/datum/charflaw/greedy/on_removal(mob/user)
	REMOVE_TRAIT(user, TRAIT_SEEPRICES_SHITTY, REF(src))

/datum/charflaw/greedy/flaw_on_life(mob/user)
	if(!first_tick)
		determine_starting_mammons(user)
		first_tick = TRUE
		return
	if(world.time >= next_mammon_increase)
		mammon_increase(user)
	mammon_check(user)

/// Count personal wealth consistently so deposits and withdrawals do not change satisfaction.
/datum/charflaw/greedy/proc/get_total_mammons(mob/living/carbon/human/user)
	if(!user)
		return 0
	return get_mammons_in_atom(user) + SStreasury.get_balance(user)

/datum/charflaw/greedy/proc/determine_starting_mammons(mob/living/carbon/human/user)
	var/starting_mammons = get_total_mammons(user)
	required_mammons = round(starting_mammons * 0.7)
	extra_increment_value = round(starting_mammons * 0.15)

/datum/charflaw/greedy/proc/mammon_increase(mob/living/carbon/human/user)
	if(last_passed_check + (50 MINUTES) < world.time) //If we spend a REALLY long time without being able to satisfy, then pity downgrade
		required_mammons -= rand(10, 20)
		to_chat(user, span_blue("Maybe a little less mammons is enough..."))
	else
		required_mammons += rand(25, 35) + extra_increment_value
	required_mammons = min(required_mammons, 250) //Cap at 250 coins maximum
	next_mammon_increase = world.time + rand(35 MINUTES, 40 MINUTES)
	var/current_mammons = get_total_mammons(user)
	if(current_mammons >= required_mammons)
		to_chat(user, span_blue("I'm quite happy with the amount of mammons I have..."))
	else
		to_chat(user, span_boldwarning("I need more mammons, what I have is not enough..."))

	last_checked_mammons = current_mammons

/datum/charflaw/greedy/proc/mammon_check(mob/living/carbon/human/user)
	var/new_mammon_amount = get_total_mammons(user)
	var/ascending = (new_mammon_amount > last_checked_mammons)

	var/do_update_msg = TRUE
	if(new_mammon_amount >= required_mammons)
		// Feel better
		if(user.has_stress_event(/datum/stressevent/vice/greedy))
			to_chat(user, span_blue("[new_mammon_amount] mammons... That's more like it.."))
		user.remove_stress(/datum/stressevent/vice/greedy)
		user.remove_status_effect(/datum/status_effect/debuff/addiction/greedy)
		last_passed_check = world.time
		do_update_msg = FALSE
	else
		// Feel bad
		user.add_stress(/datum/stressevent/vice/greedy)
		user.apply_status_effect(/datum/status_effect/debuff/addiction/greedy)

	if(new_mammon_amount == last_checked_mammons)
		do_update_msg = FALSE

	if(do_update_msg)
		if(ascending)
			to_chat(user, span_warning("Only [new_mammon_amount] mammons.. I need more..."))
		else
			to_chat(user, span_boldwarning("No! My precious mammons..."))

	last_checked_mammons = new_mammon_amount

/datum/status_effect/debuff/addiction/greedy
	id = "addiction_greedy"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/addiction/greedy
	effectedstats = list(STATKEY_WIL = -1, STATKEY_LCK = -1)

/atom/movable/screen/alert/status_effect/debuff/addiction/greedy
	name = "Greed"
	desc = "My coins and savings aren't enough. Why even lyve?"
	icon_state = "greedy"

/proc/sanitize_sleep_talk_phrase(phrase)
	if(!istext(phrase))
		return ""
	phrase = replacetext(phrase, "\n", " ")
	phrase = replacetext(phrase, ascii2text(13), " ")
	phrase = replacetext(phrase, "\t", " ")
	return trim(copytext_char(phrase, 1, 161))

/datum/charflaw/heavy_eyelids
	name = "Heavy Eyelids"
	desc = "I tire faster on my feet. When I'm worn out, I yawn and my eyes start to droop. Tea or coffee holds off my tiredness for a while. When I'm exhausted, closing my eyes lets me fall asleep immediately, wherever I am."
	var/next_energy_drain = 0
	var/next_drowsiness_cue = 0
	var/stimulated_until = 0
	var/sleep_talk_phrase = ""
	var/mob/living/blinking_user
	var/blink_timer

/datum/charflaw/heavy_eyelids/proc/blink(mob/living/user)
	blinking_user = user
	user.set_eyelids(TRUE, keep_awake = TRUE, temporary_blink = TRUE)
	blink_timer = addtimer(CALLBACK(src, PROC_REF(finish_blink)), 1 SECONDS, TIMER_STOPPABLE | TIMER_CLIENT_TIME)

/datum/charflaw/heavy_eyelids/proc/cancel_blink()
	if(blink_timer)
		deltimer(blink_timer)
	blink_timer = null
	blinking_user = null

/datum/charflaw/heavy_eyelids/proc/finish_blink()
	var/mob/living/user = blinking_user
	cancel_blink()
	if(!QDELETED(user))
		user.set_eyelids(FALSE, temporary_blink = TRUE)

/datum/charflaw/heavy_eyelids/on_removal(mob/user)
	finish_blink()
	return ..()

/datum/charflaw/heavy_eyelids/Destroy()
	finish_blink()
	return ..()

/datum/charflaw/heavy_eyelids/proc/refresh_stimulation(mob/living/user)
	if(world.time >= stimulated_until)
		to_chat(user, span_notice("The brew energizes me, pushing back the fatigue."))
	stimulated_until = world.time + 3 MINUTES

/datum/charflaw/heavy_eyelids/proc/try_sleep(mob/living/carbon/human/user)
	if(user.stat != CONSCIOUS || user.IsSleeping() || HAS_TRAIT(user, TRAIT_NOSLEEP))
		return
	if(user.max_energy <= 0 || user.energy > user.max_energy * 0.30)
		return
	if(user.Sleeping(30 SECONDS))
		to_chat(user, span_notice("I let my heavy eyelids close and drift off to sleep."))
		teleport_to_dream(user, 10000, 2)

/datum/charflaw/heavy_eyelids/flaw_on_life(mob/living/carbon/human/user)
	if(world.time < stimulated_until)
		return
	if(!user.client || user.stat != CONSCIOUS || user.IsSleeping() || HAS_TRAIT(user, TRAIT_NOSLEEP))
		return
	if(user.max_energy <= 0 || HAS_TRAIT(user, TRAIT_INFINITE_ENERGY) || HAS_TRAIT(user, TRAIT_INFINITE_STAMINA))
		return

	if(world.time >= next_energy_drain)
		next_energy_drain = world.time + 5 SECONDS
		if((user.mobility_flags & MOBILITY_STAND) && !user.is_wallpressed() && !user.buckled)
			var/energy_above_reserve = user.energy - user.max_energy * 0.25
			if(energy_above_reserve > 0)
				user.energy_add(-min(user.max_energy * 0.005, energy_above_reserve), award_athletics_xp = FALSE)

	if(world.time < next_drowsiness_cue || user.cmode || user.eyesclosed)
		return
	var/energy_fraction = user.energy / user.max_energy
	if(energy_fraction > 0.75)
		return

	if(energy_fraction <= 0.30 && !HAS_TRAIT(user, TRAIT_BLIND))
		if(world.time < user.time_of_last_move + 3 SECONDS)
			return
		to_chat(user, span_notice("My eyelids slip shut for a heartbeat. I blink myself awake."))
		blink(user)
	else if(energy_fraction <= 0.50)
		to_chat(user, span_notice(pick("I could do with a seat and a moment to catch my breath.", "I stifle a yawn. My eyelids feel heavier by the moment.")))
		if(prob(50))
			user.emote("yawn", forced = TRUE)
	else
		to_chat(user, span_notice(pick("A yawn catches in my throat.", "I'm starting to feel the weight of the day.")))
	next_drowsiness_cue = world.time + rand(60 SECONDS, 100 SECONDS)

/datum/charflaw/narcoleptic
	name = "Narcoleptic"
	desc = "I get drowsy during the day and tend to fall asleep suddenly, but I can sleep easier if I want to, and moon dust can help me stay awake."
	point_value = 2
	var/last_unconsciousness = 0
	var/next_sleep = 0
	var/concious_timer = (10 MINUTES)
	var/do_sleep = FALSE
	var/pain_pity_charges = 3
	var/drugged_up = FALSE

/datum/charflaw/narcoleptic/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_FASTSLEEP, REF(src))
	reset_timer()

/datum/charflaw/narcoleptic/on_removal(mob/user)
	REMOVE_TRAIT(user, TRAIT_FASTSLEEP, REF(src))

/datum/charflaw/narcoleptic/proc/reset_timer()
	do_sleep = FALSE
	last_unconsciousness = world.time
	concious_timer = rand(7 MINUTES, 15 MINUTES)
	pain_pity_charges = rand(2,4)

/datum/charflaw/narcoleptic/flaw_on_life(mob/living/carbon/human/user)
	if(user.stat != CONSCIOUS)
		reset_timer()
		return
	if(do_sleep)
		if(next_sleep <= world.time)
			var/pain = user.get_complex_pain()
			if(pain >= 40 && pain_pity_charges > 0)
				pain_pity_charges--
				concious_timer = rand(1 MINUTES, 2 MINUTES)
				to_chat(user, span_warning("The pain keeps me awake..."))
			else
				if(prob(40) || drugged_up)
					drugged_up = FALSE
					concious_timer = rand(4 MINUTES, 6 MINUTES)
					to_chat(user, span_info("The feeling has passed."))
				else
					concious_timer = rand(7 MINUTES, 15 MINUTES)
					to_chat(user, span_boldwarning("I can't keep my eyes open any longer..."))
					user.Sleeping(rand(30 SECONDS, 50 SECONDS))
					user.visible_message(span_warning("[user] suddenly collapses!"))
			do_sleep = FALSE
			last_unconsciousness = world.time
	else
		// Been conscious for ~10 minutes (whatever is the conscious timer)
		if(last_unconsciousness + concious_timer < world.time)
			drugged_up = FALSE
			to_chat(user, span_blue("I'm getting drowsy..."))
			user.emote("yawn", forced = TRUE)
			next_sleep = world.time + rand(7 SECONDS, 11 SECONDS)
			do_sleep = TRUE

/proc/narcolepsy_drug_up(mob/living/living)
	var/datum/charflaw/narcoleptic/narco = living.get_flaw(/datum/charflaw/narcoleptic)
	if(!narco)
		return
	narco.drugged_up = TRUE

/proc/get_mammons_in_atom(atom/movable/movable)
	var/static/list/coins_types = typecacheof(/obj/item/roguecoin)
	var/mammons = 0
	if(coins_types[movable.type])
		var/obj/item/roguecoin/coin = movable
		mammons += coin.quantity * coin.sellprice
	for(var/atom/movable/content in movable.contents)
		mammons += get_mammons_in_atom(content)
	return mammons

/datum/charflaw/sleepless
	name = "Insomnia"
	desc = "I do not sleep. I cannot sleep. I've tried everything."
	point_value = 2

/datum/charflaw/sleepless/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_NOSLEEP, type)

/datum/charflaw/sleepless/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_NOSLEEP, type)

/datum/charflaw/mute
	name = "Mute"
	desc = "I was born without the ability to speak."
	point_value = 2

/datum/charflaw/mute/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_PERMAMUTE, TRAIT_GENERIC)

/datum/charflaw/mute/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_PERMAMUTE, TRAIT_GENERIC)

/datum/charflaw/critweakness
	name = "Critical Weakness"
	desc = "My body is as fragile as an eggshell. A critical strike is like to end me then and there."
	point_value = 2

/datum/charflaw/critweakness/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_CRITICAL_WEAKNESS, TRAIT_GENERIC)

/datum/charflaw/critweakness/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_CRITICAL_WEAKNESS, TRAIT_GENERIC)

/datum/charflaw/silverweakness
	name = "Silver Weakness"
	desc = "I'm sensitive to silver — it burns and injures me more than it should."

/datum/charflaw/silverweakness/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_SILVER_WEAK, TRAIT_GENERIC)

/datum/charflaw/silverweakness/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_SILVER_WEAK, TRAIT_GENERIC)

/datum/charflaw/leprosy
	name = "Leper"
	desc = "Leprosy leaves me covered in lesions and unable to run. I feel no pain, and injuries do not slow me down. My presence disturbs even the most stalwart men."
	point_value = 1

/datum/charflaw/leprosy/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "I am afflicted. I am outcast and weak. I am a pox on this world.")
	ADD_TRAIT(user, TRAIT_LEPROSY, TRAIT_GENERIC)
	ADD_TRAIT(user, TRAIT_NOPAIN, TRAIT_GENERIC)
	ADD_TRAIT(user, TRAIT_NORUN, TRAIT_GENERIC)
	ADD_TRAIT(user, TRAIT_IGNOREDAMAGESLOWDOWN, TRAIT_GENERIC)
	ADD_TRAIT(user, TRAIT_UNSEEMLY, TRAIT_GENERIC)
	H.change_stat(STATKEY_STR, -1)
	H.change_stat(STATKEY_INT, -1)
	H.change_stat(STATKEY_PER, -2)
	H.change_stat(STATKEY_CON, 2)
	H.change_stat(STATKEY_WIL, 2)
	H.change_stat(STATKEY_SPD, -3)

/datum/charflaw/mind_broken
	name = "Asundered Mind"
	desc = "My mind is asundered, whether it was by my own means or an unfortunate accident. Nothing seems real to me..."
	point_value = 2

/datum/charflaw/mind_broken/apply_post_equipment(mob/living/carbon/human/insane_fool)
	insane_fool.hallucination = INFINITY
	ADD_TRAIT(insane_fool, TRAIT_PSYCHOSIS, REF(src))

/datum/charflaw/mind_broken/on_removal(mob/living/carbon/human/user)
	REMOVE_TRAIT(user, TRAIT_PSYCHOSIS, REF(src))
	if(user.hallucination == INFINITY && !HAS_TRAIT(user, TRAIT_PSYCHOSIS))
		user.hallucination = 0

/datum/charflaw/marked_by_baotha
	name = "Marked by Baotha"
	desc = "Whether through intentionally seeking out heretical ritualists or against my will, I have been marked by Baotha. I am branded visibly on my groin and am able to be impregnated regardless of physical states that would usually prevent this. I will need to sate my new urges often to avoid stress..."

/datum/charflaw/marked_by_baotha/on_mob_creation(mob/user)

	var/mutable_appearance/marking_overlay = mutable_appearance('icons/roguetown/misc/baotha_marking.dmi', "marking_[user.gender == "male" ? "m" : "f"]", -BODY_LAYER)
	var/hide_mark = FALSE
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		hide_mark = H.dna?.species?.id == "dragon"
		if(isdwarf(H) || isgoblinp(H) || iskobold(H) || iscritter(H))
			if(H.gender == MALE)
				marking_overlay.pixel_y -= 5
			else
				marking_overlay.pixel_y -= 3
	if(!hide_mark)
		user.add_overlay(marking_overlay)

	// A bodyless spawn(40) sat here. DM binds the next single statement as the spawn body,
	// so the boon has always landed 4 seconds after the marking, not with it.
	addtimer(CALLBACK(src, PROC_REF(grant_fertility_boon), user), 40)

	var/obj/item/organ/vagina/vagina = user.getorganslot(ORGAN_SLOT_VAGINA)
	if(vagina && !vagina.fertility)
		vagina.fertility = TRUE
	var/obj/item/organ/tail/manticore/tail = get_manticore_tail(user)
	if(tail)
		tail.fertility = TRUE

	if(ishuman(user))
		var/mob/living/carbon/human/H = user

		// Add the adjusted Nymphomaniac addiction flaw
		if(!HAS_TRAIT(H, TRAIT_DEPRAVED))
			var/datum/charflaw/addiction/baothamarked/L = new
			H.vices += L
			L.on_mob_creation(H)

/datum/charflaw/marked_by_baotha/proc/grant_fertility_boon(mob/user)
	if(QDELETED(user))
		return
	ADD_TRAIT(user, TRAIT_BAOTHA_FERTILITY_BOON, TRAIT_GENERIC)

/datum/charflaw/hemophage
	name = "Hemophage"
	desc = "Only blood satisfies my hunger and thirst."
	point_value = 2

/datum/charflaw/hemophage/on_mob_creation(mob/living/carbon/human/vamp_wannabe)
	ADD_TRAIT(vamp_wannabe, TRAIT_HEMOPHAGE, REF(src))
	ADD_TRAIT(vamp_wannabe, TRAIT_VAMPBITE, REF(src))

/datum/charflaw/hemophage/on_removal(mob/user)
	REMOVE_TRAIT(user, TRAIT_HEMOPHAGE, REF(src))
	REMOVE_TRAIT(user, TRAIT_VAMPBITE, REF(src))

/datum/charflaw/weak
	name = "Feeble-bodied"
	desc = "Limp-wristed and ineffectual, I am not as physically strong as most. <br>\
	<small>-4 to Strength.</small>"

/datum/charflaw/weak/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are weaker than most")
	H.change_stat(STATKEY_STR, -4, REF(src))

/datum/charflaw/weak/on_removal(mob/living/user)
	user.change_stat(STATKEY_STR, 0, REF(src))

/datum/charflaw/frail
	name = "Frail"
	desc = "Prone to bruising as well as coughs and sneezes, I am more easily injured than most. <br>\
	<small>-4 to Constitution.</small>"

/datum/charflaw/frail/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are more vulnerable than most")
	H.change_stat(STATKEY_CON, -4, REF(src))

/datum/charflaw/frail/on_removal(mob/living/user)
	user.change_stat(STATKEY_CON, 0, REF(src))

/datum/charflaw/slow
	name = "Doddering"
	desc = "Slow and Steady, you say to yourself. Perhaps a torn ankle, or perhaps it is simply your nature. You are slower than most. <br>\
	<small>-4 to Speed.</small>"

/datum/charflaw/slow/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are slower than most")
	H.change_stat(STATKEY_SPD, -4)

/datum/charflaw/dull
	name = "Nimrodded"
	desc = "Everyone keeps saying fancy words around you but you've never been able to figure out why... You are less intellectual than most. <br>\
	<small>- 4 to Intellect.</small>"

/datum/charflaw/dull/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are duller than most")
	H.change_stat(STATKEY_INT, -4, REF(src))

/datum/charflaw/dull/on_removal(mob/living/user)
	user.change_stat(STATKEY_INT, 0, REF(src))

/datum/charflaw/unlucky
	name = "Unlucky"
	desc = "Perhaps it is the glass mirror you cracked, or the black cat that follows you, or a curse of the gods. You just feel... off. <br>\
	<small>-4 to Luck.</small>"

/datum/charflaw/unlucky/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are unluckier than most")
	H.change_stat(STATKEY_LCK, -4, REF(src))

/datum/charflaw/unlucky/on_removal(mob/living/user)
	user.change_stat(STATKEY_LCK, 0, REF(src))

// bank_accounts here are integer balances keyed by mob (not
// /datum/fund), so the debt is deducted directly, bypassing give_money_account's fine path on
// purpose (personal debt to an NPC creditor, not a Crown fine: no fine caps, and the money
// leaves the realm instead of minting back into the Crown's Purse). Bounty goes through the
// descriptor-based add_bounty_noface().
/datum/charflaw/indebted
	name = "Indebted"
	desc = "Whether by divorce, gambling debts, or wages due, I must pay a sum from my nervelock every dae. Not doing this will bring about great stress and potentially a bounty."
	var/minimum = 30
	var/relative = 0.2
	var/interval = 30 MINUTES
	var/next_alimony
	var/is_active = FALSE
	var/bounty_added = FALSE

/datum/charflaw/indebted/apply_post_equipment(mob/living/carbon/human/alimony)
	addtimer(CALLBACK(src, PROC_REF(setup_self), alimony), 5 SECONDS)

/datum/charflaw/indebted/proc/setup_self(mob/living/carbon/human/user)
	if(!user?.mind)
		return
	if(!SStreasury.has_account(user))
		SStreasury.create_bank_account(user, minimum)
	is_active = TRUE
	next_alimony = world.time + interval

/datum/charflaw/indebted/flaw_on_life(mob/user)
	. = ..()
	if(!is_active)
		return
	if(world.time <= next_alimony)
		return
	// Undeath cancels mortal obligations. A vampiric servant has no nervelock account to speak of
	// and the repeated fine attempts spam error notes every life tick.
	if(user?.mind?.has_antag_datum(/datum/antagonist/vampire))
		is_active = FALSE
		return
	calculate_childsupport(user)

/datum/charflaw/indebted/proc/calculate_childsupport(mob/deadbeat)
	// Always reschedule first, regardless of outcome, so a broke debtor doesn't re-enter every
	// life tick and spam.
	next_alimony = world.time + interval
	if(!SStreasury.has_account(deadbeat))
		return
	var/bankamt = SStreasury.get_balance(deadbeat)
	var/alimony = minimum
	if(bankamt > minimum)
		if((bankamt * relative) > minimum)
			alimony = round(bankamt * relative)
		SStreasury.bank_accounts[deadbeat] -= alimony
		send_ooc_note("<b>NERVELOCK:</b> [alimony]m was taken in debts owed.", name = deadbeat.real_name)
	else
		if(bankamt > 0)
			SStreasury.bank_accounts[deadbeat] = 0
			send_ooc_note("<b>NERVELOCK:</b> [bankamt]m was taken in defaulted debts.", name = deadbeat.real_name)
		deadbeat.add_stress(/datum/stressevent/debt)
		if(!bounty_added)
			if(ishuman(deadbeat))
				var/mob/living/carbon/human/H = deadbeat
				var/list/d_list = H.get_mob_descriptors()
				var/height = build_coalesce_description_nofluff(d_list, H, list(MOB_DESCRIPTOR_SLOT_HEIGHT), "%DESC1%")
				var/body = build_coalesce_description_nofluff(d_list, H, list(MOB_DESCRIPTOR_SLOT_BODY), "%DESC1%")
				var/voice = build_coalesce_description_nofluff(d_list, H, list(MOB_DESCRIPTOR_SLOT_VOICE), "%DESC1%")
				add_bounty_noface(H.real_name, H.dna.species, H.gender, height, body, voice, rand(100, 200), FALSE, "Failure to pay outstanding debts.", "The Justiciary of [SSmapping.map_adjustment.realm_name]")
			bounty_added = TRUE
