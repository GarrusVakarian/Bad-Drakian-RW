// Encounter names, compositions and chants ported from Azure Peak #6154 and #6241.
/datum/runeritual/summoning
	name = "summoning ritual"
	abstract_type = /datum/runeritual/summoning
	category = "Summoning"
	blacklisted = TRUE

// Infernal — fire, blood, domination
#define INFERNAL_LAT_1 "Aperio portam ignis."
#define INFERNAL_ENG_1 "Break free! Come to me!"
#define INFERNAL_LAT_2 "Sanguis ardet, vincula franguntur."
#define INFERNAL_ENG_2 "Burn hotter! Strain against the veil!"
#define INFERNAL_LAT_3 "Voluntas mea lex est."
#define INFERNAL_ENG_3 "Submit! You are bound to me!"
#define INFERNAL_LAT_4 "Infernus obedit."
#define INFERNAL_ENG_4 "Hell itself bows! Obey!"
#define INFERNAL_CLIMAX "Incinerate! The inferno answers!"
#define INFERNAL_CTA "Burn! Evoca et Incende!"
#define INFERNAL_RES_1 "Ignis!"       // Fire — matches LAT_1 (open the gate of fire)
#define INFERNAL_RES_2 "Venite!"      // Come — matches ENG_1 (break free, come to me)
#define INFERNAL_RES_3 "Cruor!"       // Blood — matches LAT_2 (blood burns, chains break)
#define INFERNAL_RES_4 "Ardete!"      // Burn — matches ENG_2 (burn hotter)
#define INFERNAL_RES_5 "Audite!"      // Listen — matches LAT_3 (my will is law)
#define INFERNAL_RES_6 "Servite!"     // Submit — matches ENG_3 (submit, you are bound)
#define INFERNAL_RES_7 "Exurite!"     // Burn them — matches LAT_4 (hell obeys)
#define INFERNAL_RES_8 "Obedit!"      // Obey — matches ENG_4 (hell itself bows)

// Fae — nature, growth, wild fury
#define FAE_LAT_1 "Flores aperiuntur."
#define FAE_ENG_1 "Come! Playful fae!"
#define FAE_LAT_2 "Silva cantat, folia tremunt."
#define FAE_ENG_2 "Faster! Spin and flutter!"
#define FAE_LAT_3 "Natura ipsa furit."
#define FAE_ENG_3 "No more games! Show your fury!"
#define FAE_LAT_4 "Furor silvae descendit."
#define FAE_ENG_4 "Grow wild! Consume everything!"
#define FAE_CLIMAX "Fly! The wild answers!"
#define FAE_CTA "Bloom! Evoca et Cresce!"
#define FAE_RES_1 "Florete!"         // Bloom — matches LAT_1 (flowers open)
#define FAE_RES_2 "Volate!"          // Fly — matches ENG_1 (come, playful fae)
#define FAE_RES_3 "Cantate!"         // Sing — matches LAT_2 (forest sings)
#define FAE_RES_4 "Ludite!"          // Play — matches ENG_2 (spin and flutter)
#define FAE_RES_5 "Furiae!"          // Furies — matches LAT_3 (nature rages)
#define FAE_RES_6 "Prodite!"         // Come forth — matches ENG_3 (show your fury)
#define FAE_RES_7 "Crescite!"        // Grow — matches LAT_4 (fury descends)
#define FAE_RES_8 "Vorare!"          // Devour — matches ENG_4 (consume everything)

// Earthen — stone, tremors, upheaval
#define EARTHEN_LAT_1 "Terra audit vocem meam."
#define EARTHEN_ENG_1 "Stir! Rise from the deep!"
#define EARTHEN_LAT_2 "Fundamenta tremunt."
#define EARTHEN_ENG_2 "Crack open! Shatter the earth!"
#define EARTHEN_LAT_3 "Mons ipse obedit."
#define EARTHEN_ENG_3 "Erupt! Swallow the ground whole!"
#define EARTHEN_LAT_4 "Ruina totalis."
#define EARTHEN_ENG_4 "Ruin everything! Leave nothing standing!"
#define EARTHEN_CLIMAX "Quake! The earth answers!"
#define EARTHEN_CTA "Shatter! Evoca et Surge!"
#define EARTHEN_RES_1 "Terra!"        // Earth — matches LAT_1 (earth hears me)
#define EARTHEN_RES_2 "Surgite!"      // Rise — matches ENG_1 (rise from the deep)
#define EARTHEN_RES_3 "Tremite!"      // Tremble — matches LAT_2 (foundations tremble)
#define EARTHEN_RES_4 "Frangite!"     // Shatter — matches ENG_2 (shatter the earth)
#define EARTHEN_RES_5 "Mons!"         // Mountain — matches LAT_3 (the mountain obeys)
#define EARTHEN_RES_6 "Devorate!"     // Devour — matches ENG_3 (swallow the ground)
#define EARTHEN_RES_7 "Ruina!"        // Ruin — matches LAT_4 (total ruin)
#define EARTHEN_RES_8 "Contere!"      // Crush — matches ENG_4 (leave nothing standing)

// Leyline
#define LEYLINE_LAT_1 "Nexus patet."
#define LEYLINE_ENG_1 "Come forth! Show yourselves!"
#define LEYLINE_LAT_2 "Vis cruda fluit."
#define LEYLINE_ENG_2 "Hunt! The veil is thin!"
#define LEYLINE_CLIMAX "Hunt! The leyline answers!"
#define LEYLINE_CTA "Hunt! Evoca et Venare!"

// Void (T2 and T5 have different ENG_1 and CTA)
#define VOID_LAT_1 "Vacuum spectat."
#define VOID_ENG_1_T2 "See me! Know me! Acknowledge me!"
#define VOID_ENG_1_T5 "See me! Turn your gaze!"
#define VOID_LAT_2 "Nihil respondet."
#define VOID_ENG_2 "Answer me! I know you hear!"
#define VOID_LAT_3 "Ultra omnia voco."
#define VOID_ENG_3 "Beyond every plane! Past every boundary!"
#define VOID_LAT_4 "Draco vacui surgit."
#define VOID_ENG_4 "Rise from nothing! The dragon wakes!"
#define VOID_CLIMAX "Watch! The void answers!"
#define VOID_CTA_T2 "Gaze! Evoca et Cognosce!"
#define VOID_CTA_T5 "Consume! Evoca et Devora!"
#define VOID_RES_1 "Vacuitas!"        // Emptiness — matches LAT_1 (the void watches)
#define VOID_RES_2 "Specta!"          // See/Watch — matches ENG_1 (see me, turn your gaze)
#define VOID_RES_3 "Finis!"           // End — matches LAT_2 (nothing answers)
#define VOID_RES_4 "Tenebrae!"        // Darkness — matches ENG_2 (I know you hear)
#define VOID_RES_5 "Nihil!"           // Nothing — matches LAT_3 (I call beyond all)
#define VOID_RES_6 "Vorago!"          // Chasm — matches ENG_3 (past every boundary)
#define VOID_RES_7 "Devorate!"        // Devour — matches LAT_4 (void dragon rises)
#define VOID_RES_8 "Expergisce!"     // Awaken — matches ENG_4 (the dragon wakes)

/datum/runeritual/summoning/leyline_encounter
	name = "leyline encounter"
	abstract_type = /datum/runeritual/summoning/leyline_encounter
	category = "Summoning"
	blacklisted = TRUE
	required_atoms = list()
	var/alignment = "neutral"
	var/list/primary_mobs = list()
	var/list/secondary_mobs = list()
	var/base_primary_count = 3
	var/base_secondary_count = 0
	var/list/gone_wrong_mobs = list()
	var/gone_wrong_extra = 2
	var/required_chanters = 1
	var/list/chants = list("Evoca!")
	var/list/secondary_chants = list() // T3+ — other invokers respond (call and response)

// ----- Infernal -----

/datum/runeritual/summoning/leyline_encounter/infernal_t1
	name = "Lesser Ritual of Infernal Intrusion"
	desc = "Breach the veil and summon imps."
	blacklisted = FALSE
	tier = 1
	alignment = "infernal"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/imp)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/imp)
	chants = list(INFERNAL_LAT_1, INFERNAL_ENG_1, INFERNAL_CLIMAX, INFERNAL_CTA)

/datum/runeritual/summoning/leyline_encounter/infernal_t2
	name = "Ordinary Ritual of Infernal Incursion"
	desc = "Reach deeper into the infernal realm and summon hellhounds!"
	blacklisted = FALSE
	tier = 2
	alignment = "infernal"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/hellhound)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/imp)
	chants = list(INFERNAL_LAT_1, INFERNAL_ENG_1, INFERNAL_LAT_2, INFERNAL_ENG_2, INFERNAL_CLIMAX, INFERNAL_CTA)

/datum/runeritual/summoning/leyline_encounter/infernal_t3
	name = "Greater Ritual of Infernal Invasion"
	desc = "Tear open the veil of the infernal realm, and summon infernal watchers!"
	blacklisted = FALSE
	tier = 3
	required_chanters = 2
	alignment = "infernal"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/watcher)
	secondary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/hellhound)
	base_primary_count = 2
	base_secondary_count = 2
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/imp)
	chants = list(INFERNAL_LAT_1, INFERNAL_ENG_1, INFERNAL_LAT_2, INFERNAL_ENG_2, INFERNAL_LAT_3, INFERNAL_ENG_3, INFERNAL_CLIMAX, INFERNAL_CTA)
	secondary_chants = list(INFERNAL_RES_1, INFERNAL_RES_2, INFERNAL_RES_3, INFERNAL_RES_4, INFERNAL_RES_5, INFERNAL_RES_6, INFERNAL_CLIMAX, INFERNAL_CTA)

/datum/runeritual/summoning/leyline_encounter/infernal_t4
	name = "Grand Ritual of Infernal Inversion"
	desc = "Inverse the veil that holds the plane apart, summoning an archfiend!"
	blacklisted = FALSE
	tier = 4
	required_chanters = 3
	alignment = "infernal"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/fiend)
	secondary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/watcher)
	base_primary_count = 1
	base_secondary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/infernal/hellhound)
	chants = list(INFERNAL_LAT_1, INFERNAL_ENG_1, INFERNAL_LAT_2, INFERNAL_ENG_2, INFERNAL_LAT_3, INFERNAL_ENG_3, INFERNAL_LAT_4, INFERNAL_ENG_4, INFERNAL_CLIMAX, INFERNAL_CTA)
	secondary_chants = list(INFERNAL_RES_1, INFERNAL_RES_2, INFERNAL_RES_3, INFERNAL_RES_4, INFERNAL_RES_5, INFERNAL_RES_6, INFERNAL_RES_7, INFERNAL_RES_8, INFERNAL_CLIMAX, INFERNAL_CTA)

// ----- Fae -----

/datum/runeritual/summoning/leyline_encounter/fae_t1
	name = "Lesser Ritual of Fae Frolic"
	desc = "Lure fae sprites through the veil."
	blacklisted = FALSE
	tier = 1
	alignment = "fae"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/sprite)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/sprite)
	chants = list(FAE_LAT_1, FAE_ENG_1, FAE_CLIMAX, FAE_CTA)

/datum/runeritual/summoning/leyline_encounter/fae_t2
	name = "Ordinary Ritual of Fae Fluttering"
	desc = "Flutter the arcyne leyline to lure playful glimmerwings through the veil."
	blacklisted = FALSE
	tier = 2
	alignment = "fae"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/glimmerwing)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/sprite)
	chants = list(FAE_LAT_1, FAE_ENG_1, FAE_LAT_2, FAE_ENG_2, FAE_CLIMAX, FAE_CTA)

/datum/runeritual/summoning/leyline_encounter/fae_t3
	name = "Greater Ritual of Fae Frenzy"
	desc = "Disrupts the veil to lure dryads through the veil to defeat you!"
	blacklisted = FALSE
	tier = 3
	required_chanters = 2
	alignment = "fae"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/dryad)
	secondary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/glimmerwing)
	base_primary_count = 2
	base_secondary_count = 2
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/sprite)
	chants = list(FAE_LAT_1, FAE_ENG_1, FAE_LAT_2, FAE_ENG_2, FAE_LAT_3, FAE_ENG_3, FAE_CLIMAX, FAE_CTA)
	secondary_chants = list(FAE_RES_1, FAE_RES_2, FAE_RES_3, FAE_RES_4, FAE_RES_5, FAE_RES_6, FAE_CLIMAX, FAE_CTA)

/datum/runeritual/summoning/leyline_encounter/fae_t4
	name = "Grand Ritual of Fae Fury"
	desc = "Rend the balance of the fae realm asunder with uncontrolled arcyne energy, attracting the wrath of a sylph and their followers!"
	blacklisted = FALSE
	tier = 4
	required_chanters = 3
	alignment = "fae"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/sylph)
	secondary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/dryad)
	base_primary_count = 1
	base_secondary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/fae/glimmerwing)
	chants = list(FAE_LAT_1, FAE_ENG_1, FAE_LAT_2, FAE_ENG_2, FAE_LAT_3, FAE_ENG_3, FAE_LAT_4, FAE_ENG_4, FAE_CLIMAX, FAE_CTA)
	secondary_chants = list(FAE_RES_1, FAE_RES_2, FAE_RES_3, FAE_RES_4, FAE_RES_5, FAE_RES_6, FAE_RES_7, FAE_RES_8, FAE_CLIMAX, FAE_CTA)

// ----- Earthen -----

/datum/runeritual/summoning/leyline_encounter/earthen_t1
	name = "Lesser Ritual of Earthen Emergence"
	desc = "Imbue energy into the earthen realm, summoning elemental crawlers."
	blacklisted = FALSE
	tier = 1
	alignment = "elemental"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/crawler)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/crawler)
	chants = list(EARTHEN_LAT_1, EARTHEN_ENG_1, EARTHEN_CLIMAX, EARTHEN_CTA)

/datum/runeritual/summoning/leyline_encounter/earthen_t2
	name = "Ordinary Ritual of Earthen Eruption"
	desc = "Pour forth arcyne energy into the earthen realm, summoning wardens."
	blacklisted = FALSE
	tier = 2
	alignment = "elemental"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/warden)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/crawler)
	chants = list(EARTHEN_LAT_1, EARTHEN_ENG_1, EARTHEN_LAT_2, EARTHEN_ENG_2, EARTHEN_CLIMAX, EARTHEN_CTA)

/datum/runeritual/summoning/leyline_encounter/earthen_t3
	name = "Greater Ritual of Earthen Earthquake"
	desc = "Shatters the veil with a surge of arcyne energy, summoning behemoths from the earthen realm!"
	blacklisted = FALSE
	tier = 3
	required_chanters = 2
	alignment = "elemental"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/behemoth)
	secondary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/warden)
	base_primary_count = 2
	base_secondary_count = 2
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/crawler)
	chants = list(EARTHEN_LAT_1, EARTHEN_ENG_1, EARTHEN_LAT_2, EARTHEN_ENG_2, EARTHEN_LAT_3, EARTHEN_ENG_3, EARTHEN_CLIMAX, EARTHEN_CTA)
	secondary_chants = list(EARTHEN_RES_1, EARTHEN_RES_2, EARTHEN_RES_3, EARTHEN_RES_4, EARTHEN_RES_5, EARTHEN_RES_6, EARTHEN_CLIMAX, EARTHEN_CTA)

/datum/runeritual/summoning/leyline_encounter/earthen_t4
	name = "Grand Ritual of Earthen Engulfment"
	desc = "Rend the veil asunder and summon a colossus and its followers!"
	blacklisted = FALSE
	tier = 4
	required_chanters = 3
	alignment = "elemental"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/colossus)
	secondary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/behemoth)
	base_primary_count = 1
	base_secondary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/elemental/warden)
	chants = list(EARTHEN_LAT_1, EARTHEN_ENG_1, EARTHEN_LAT_2, EARTHEN_ENG_2, EARTHEN_LAT_3, EARTHEN_ENG_3, EARTHEN_LAT_4, EARTHEN_ENG_4, EARTHEN_CLIMAX, EARTHEN_CTA)
	secondary_chants = list(EARTHEN_RES_1, EARTHEN_RES_2, EARTHEN_RES_3, EARTHEN_RES_4, EARTHEN_RES_5, EARTHEN_RES_6, EARTHEN_RES_7, EARTHEN_RES_8, EARTHEN_CLIMAX, EARTHEN_CTA)

// ----- Leyline (Fixed T2) -----

/datum/runeritual/summoning/leyline_encounter/leyline_t2
	name = "Ordinary Ritual of Lycan Luring"
	desc = "Channel raw leyline energy to lure the lycans that dwell within"
	blacklisted = FALSE
	tier = 2
	alignment = "leyline"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/leylinelycan)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/leylinelycan)
	chants = list(LEYLINE_LAT_1, LEYLINE_ENG_1, LEYLINE_LAT_2, LEYLINE_ENG_2, LEYLINE_CLIMAX, LEYLINE_CTA)

// ----- Void (Fixed T2) — spawns mob form directly, no dormant obelisk phase -----

/datum/runeritual/summoning/leyline_encounter/void_t2
	name = "Ordinary Ritual of Void Vexation"
	desc = "Peer into the void and provoke what lurks beyond. KNOWLEDGE KNOWLEDGE KNOWLEDGE."
	blacklisted = FALSE
	tier = 2
	alignment = "void"
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/voidstoneobelisk)
	base_primary_count = 3
	gone_wrong_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/voidstoneobelisk)
	chants = list(VOID_LAT_1, VOID_ENG_1_T2, VOID_LAT_2, VOID_ENG_2, VOID_CLIMAX, VOID_CTA_T2)

// ----- Void Dragon (T5, requires Powerful leyline + day 5 + 5 runed artifacts) -----
// Uses a T4 circle (grand warded matrix) — the T4 ritual list has no tier filter,
// so this T5 ritual appears on T4 runes. Day-gated to day 5 via get_max_leyline_tier().
// Only powerful leylines (Bog) have max_tier = 5, so it can only be performed there.

/datum/runeritual/summoning/leyline_encounter/void_dragon
	name = "Supreme Ritual of Void Dragon Calling"
	desc = "Tear open the deepest layer of the veil, reaching beyond all planes. There is only one thing that dwells there. Requires a confluence of power from all three realms."
	blacklisted = FALSE
	tier = 5
	required_chanters = 3
	alignment = "void"
	required_atoms = list(/obj/item/magic/artifact = 5, /obj/item/magic/infernal/flame = 1, /obj/item/magic/fae/essence = 1, /obj/item/magic/elemental/relic = 1, /obj/item/magic/voidstone = 3, /obj/item/magic/leyline = 3)
	primary_mobs = list(/mob/living/simple_animal/hostile/retaliate/rogue/voiddragon)
	base_primary_count = 1
	gone_wrong_extra = 0
	chants = list(VOID_LAT_1, VOID_ENG_1_T5, VOID_LAT_2, VOID_ENG_2, VOID_LAT_3, VOID_ENG_3, VOID_LAT_4, VOID_ENG_4, VOID_CLIMAX, VOID_CTA_T5)
	secondary_chants = list(VOID_RES_1, VOID_RES_2, VOID_RES_3, VOID_RES_4, VOID_RES_5, VOID_RES_6, VOID_RES_7, VOID_RES_8, VOID_CLIMAX, VOID_CTA_T5)

#undef INFERNAL_LAT_1
#undef INFERNAL_ENG_1
#undef INFERNAL_LAT_2
#undef INFERNAL_ENG_2
#undef INFERNAL_LAT_3
#undef INFERNAL_ENG_3
#undef INFERNAL_LAT_4
#undef INFERNAL_ENG_4
#undef INFERNAL_CLIMAX
#undef INFERNAL_CTA
#undef INFERNAL_RES_1
#undef INFERNAL_RES_2
#undef INFERNAL_RES_3
#undef INFERNAL_RES_4
#undef INFERNAL_RES_5
#undef INFERNAL_RES_6
#undef INFERNAL_RES_7
#undef INFERNAL_RES_8
#undef FAE_LAT_1
#undef FAE_ENG_1
#undef FAE_LAT_2
#undef FAE_ENG_2
#undef FAE_LAT_3
#undef FAE_ENG_3
#undef FAE_LAT_4
#undef FAE_ENG_4
#undef FAE_CLIMAX
#undef FAE_CTA
#undef FAE_RES_1
#undef FAE_RES_2
#undef FAE_RES_3
#undef FAE_RES_4
#undef FAE_RES_5
#undef FAE_RES_6
#undef FAE_RES_7
#undef FAE_RES_8
#undef EARTHEN_LAT_1
#undef EARTHEN_ENG_1
#undef EARTHEN_LAT_2
#undef EARTHEN_ENG_2
#undef EARTHEN_LAT_3
#undef EARTHEN_ENG_3
#undef EARTHEN_LAT_4
#undef EARTHEN_ENG_4
#undef EARTHEN_CLIMAX
#undef EARTHEN_CTA
#undef EARTHEN_RES_1
#undef EARTHEN_RES_2
#undef EARTHEN_RES_3
#undef EARTHEN_RES_4
#undef EARTHEN_RES_5
#undef EARTHEN_RES_6
#undef EARTHEN_RES_7
#undef EARTHEN_RES_8
#undef LEYLINE_LAT_1
#undef LEYLINE_ENG_1
#undef LEYLINE_LAT_2
#undef LEYLINE_ENG_2
#undef LEYLINE_CLIMAX
#undef LEYLINE_CTA
#undef VOID_LAT_1
#undef VOID_ENG_1_T2
#undef VOID_ENG_1_T5
#undef VOID_LAT_2
#undef VOID_ENG_2
#undef VOID_LAT_3
#undef VOID_ENG_3
#undef VOID_LAT_4
#undef VOID_ENG_4
#undef VOID_CLIMAX
#undef VOID_CTA_T2
#undef VOID_CTA_T5
#undef VOID_RES_1
#undef VOID_RES_2
#undef VOID_RES_3
#undef VOID_RES_4
#undef VOID_RES_5
#undef VOID_RES_6
#undef VOID_RES_7
#undef VOID_RES_8

/datum/runeritual/summoning/leyline_encounter/proc/perform(mob/living/user, obj/effect/decal/cleanable/roguerune/arcyne/summoning/circle)
	if(QDELETED(user) || QDELETED(circle) || !user.Adjacent(circle) || !can_chant(user))
		return FALSE
	var/datum/mind/caster_mind = user.mind
	var/client/caster_client = user.client
	var/turf/center = get_turf(circle)
	var/obj/structure/leyline_crystal/site = find_ritual_leyline(center)
	if(!check_site(user, site, caster_mind))
		return FALSE
	if(isnull(collect_ingredients(center, circle.runesize)))
		to_chat(user, span_warning("Lay the required offerings around the circle first."))
		return FALSE

	var/list/chorus = list()
	if(required_chanters > 1)
		for(var/mob/living/chanter in range(3, center))
			if(chanter != user && can_chant(chanter))
				chorus += chanter
	if(length(chorus) + 1 < required_chanters)
		to_chat(user, span_warning("This ritual requires [required_chanters] arcyne chanters at the circle."))
		return FALSE

	user.visible_message(span_danger("[user] begins chanting at [circle]."), span_notice("I begin to chant, drawing on the leyline."))
	playsound(center, 'sound/magic/teleport_diss.ogg', 75, TRUE, 7)
	var/response_offset = length(chants) - length(secondary_chants)
	for(var/i in 1 to length(chants))
		user.say(chants[i], language = /datum/language/common, ignore_spam = TRUE, forced = "arcyne ritual")
		if(i > response_offset)
			for(var/mob/living/chanter as anything in chorus)
				chanter.say(secondary_chants[i - response_offset], language = /datum/language/common, ignore_spam = TRUE, forced = "arcyne ritual")
		if(!do_after(user, 2 SECONDS, needhand = FALSE, target = circle) || QDELETED(user) || QDELETED(circle) || QDELETED(site) || get_turf(circle) != center || !user.Adjacent(circle) || !can_chant(user) || user.mind != caster_mind || (caster_client && user.client != caster_client))
			to_chat(user, span_warning("The ritual is interrupted!"))
			return FALSE
		for(var/mob/living/chanter as anything in chorus.Copy())
			if(!can_chant(chanter) || chanter.z != center.z || get_dist(chanter, center) > 3)
				chorus -= chanter
		if(length(chorus) + 1 < required_chanters)
			to_chat(user, span_warning("Too few voices remain to finish the chant."))
			return FALSE

	if(!check_site(user, site, caster_mind))
		return FALSE
	var/list/offerings = collect_ingredients(center, circle.runesize)
	if(isnull(offerings))
		to_chat(user, span_warning("The offerings are no longer in place."))
		return FALSE

	var/primary_count = base_primary_count
	var/secondary_count = base_secondary_count
	if(site.alignment == "void" && tier < 5)
		primary_count++
	if(site.alignment != alignment)
		if(primary_count > 1)
			primary_count--
		else if(secondary_count)
			secondary_count--
	// Scale the aligned group as a whole. Tier four adds followers, never another boss.
	if(tier < 5)
		var/group_size = primary_count + secondary_count
		var/bonus = round(group_size / 2)
		if(group_size % 2 && prob(50))
			bonus++
		if(secondary_count)
			var/primary_bonus = tier == 4 ? 0 : round(primary_count / 2)
			primary_count += primary_bonus
			secondary_count += bonus - primary_bonus
		else
			primary_count += bonus

	var/extra_count = gone_wrong_extra && prob(33) ? gone_wrong_extra : 0
	var/list/spawn_turfs = get_encounter_turfs(center)
	if(length(spawn_turfs) < primary_count + secondary_count)
		to_chat(user, span_warning("There is too little room around the circle for the creatures to cross."))
		return FALSE
	shuffle_inplace(spawn_turfs)
	extra_count = min(extra_count, length(spawn_turfs) - primary_count - secondary_count)

	// Claim charges and offerings together after all checks and before spawning anything.
	site.use_charge()
	caster_mind.leyline_charges_spent++
	for(var/obj/item/ingredient as anything in offerings)
		qdel(ingredient)
	user.visible_message(span_boldwarning("The veil tears open and creatures surge forth!"))
	if(extra_count)
		user.visible_message(span_boldwarning("The ritual spirals out of control. More creatures pour through the breach!"))
	playsound(center, 'sound/magic/teleport_diss.ogg', 100, TRUE, 7)

	spawn_encounter_group(primary_mobs, primary_count, spawn_turfs)
	spawn_encounter_group(secondary_mobs, secondary_count, spawn_turfs)
	spawn_encounter_group(gone_wrong_mobs, extra_count, spawn_turfs)
	return TRUE

/datum/runeritual/summoning/leyline_encounter/proc/can_chant(mob/living/chanter)
	return !QDELETED(chanter) && chanter.stat == CONSCIOUS && isarcyne(chanter) && chanter.can_speak()

/datum/runeritual/summoning/leyline_encounter/proc/check_site(mob/living/user, obj/structure/leyline_crystal/site, datum/mind/caster_mind)
	if(!site)
		to_chat(user, span_warning("There is no leyline nearby. Draw the circle within seven tiles of a crystal."))
		return FALSE
	if(tier > site.max_tier)
		to_chat(user, span_warning("This leyline is too weak for that ritual."))
		return FALSE
	if(tier > get_max_leyline_tier())
		to_chat(user, span_warning("The veil is not yet thin enough. Try again later in the week."))
		return FALSE
	if(site.remaining_uses() <= 0)
		to_chat(user, span_warning("This leyline has been exhausted for todae."))
		return FALSE
	if(!get_leyline_charges(caster_mind))
		to_chat(user, span_warning("I have exhausted my leyline attunement. I must wait for another dae."))
		return FALSE
	return TRUE

/datum/runeritual/summoning/leyline_encounter/proc/collect_ingredients(turf/center, radius)
	var/list/offerings = list()
	for(var/ingredient_type in required_atoms)
		var/remaining = required_atoms[ingredient_type]
		for(var/obj/item/ingredient in range(radius, center))
			if(!ispath(ingredient.type, ingredient_type) || !isturf(ingredient.loc) || (ingredient in offerings))
				continue
			offerings += ingredient
			remaining--
			if(!remaining)
				break
		if(remaining)
			return null
	return offerings

/// Find reachable floors without letting visibility or darkness determine where creatures can cross.
/datum/runeritual/summoning/leyline_encounter/proc/get_encounter_turfs(turf/center)
	var/list/spawn_turfs = list()
	var/list/visited = list(center)
	var/list/frontier = list(center)
	for(var/distance in 1 to 3)
		var/list/next_frontier = list()
		for(var/turf/origin as anything in frontier)
			for(var/direction in GLOB.cardinals)
				var/turf/step_turf = get_step(origin, direction)
				if(!istype(step_turf, /turf/open/floor) || (step_turf in visited))
					continue
				visited += step_turf
				if(step_turf.is_blocked_turf())
					continue
				next_frontier += step_turf
		spawn_turfs += next_frontier
		frontier = next_frontier
		if(!length(frontier))
			break
	return spawn_turfs

/datum/runeritual/summoning/leyline_encounter/proc/spawn_encounter_group(list/mob_types, count, list/spawn_turfs)
	for(var/i in 1 to count)
		var/turf/ground = pop(spawn_turfs)
		var/mob_type = pick(mob_types)
		var/mob/living/simple_animal/hostile/retaliate/rogue/creature = new mob_type(ground)
		creature.from_leyline_encounter = TRUE

/mob/living/simple_animal/hostile/retaliate/rogue
	/// Uses the encounter's tiered material drops instead of the creature's ordinary loot.
	var/from_leyline_encounter = FALSE

/mob/living/simple_animal/hostile/retaliate/rogue/proc/drop_leyline_material(turf/drop_location, material_type, amount)
	if(!from_leyline_encounter)
		return FALSE
	for(var/i in 1 to amount)
		new material_type(drop_location)
	return TRUE
