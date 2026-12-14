/mob/living/carbon/human/species/werewolf
	race = /datum/species/werewolf
	footstep_type = FOOTSTEP_MOB_HEAVY
	var/datum/language_holder/stored_language
	var/list/stored_skills
	var/list/stored_experience
	var/tracking_daylight = FALSE
	/// The turf whose roof changes can affect this wolf's daylight exposure.
	var/turf/daylight_turf

/mob/living/carbon/human/species/werewolf/Destroy()
	stop_daylight_tracking()
	return ..()

/mob/living/carbon/human/species/werewolf/Moved()
	. = ..()
	update_daylight_exposure()

/mob/living/carbon/human/species/werewolf/proc/start_daylight_tracking()
	if(tracking_daylight)
		return
	tracking_daylight = TRUE
	RegisterSignal(src, list(COMSIG_MOB_DAWNED, COMSIG_MOB_DAYED, COMSIG_MOB_DUSKED, COMSIG_MOB_NIGHTED, COMSIG_LIVING_BECAME_ALIVE), PROC_REF(update_daylight_exposure))
	update_daylight_exposure()

/mob/living/carbon/human/species/werewolf/proc/stop_daylight_tracking()
	if(!tracking_daylight)
		return
	tracking_daylight = FALSE
	UnregisterSignal(src, list(COMSIG_MOB_DAWNED, COMSIG_MOB_DAYED, COMSIG_MOB_DUSKED, COMSIG_MOB_NIGHTED, COMSIG_LIVING_BECAME_ALIVE))
	if(daylight_turf)
		UnregisterSignal(daylight_turf, COMSIG_TURF_SKY_UPDATED)
		daylight_turf = null
	remove_status_effect(/datum/status_effect/debuff/werewolf_daylight)

/mob/living/carbon/human/species/werewolf/proc/update_daylight_exposure()
	SIGNAL_HANDLER
	if(!tracking_daylight)
		return
	var/turf/current_turf
	if(GLOB.tod == "day" && stat != DEAD && isturf(loc))
		current_turf = loc
	if(current_turf != daylight_turf)
		if(daylight_turf)
			UnregisterSignal(daylight_turf, COMSIG_TURF_SKY_UPDATED)
		daylight_turf = current_turf
		if(daylight_turf)
			RegisterSignal(daylight_turf, COMSIG_TURF_SKY_UPDATED, PROC_REF(update_daylight_exposure))
	if(daylight_turf?.can_see_sky())
		if(!has_status_effect(/datum/status_effect/debuff/werewolf_daylight))
			apply_status_effect(/datum/status_effect/debuff/werewolf_daylight)
	else
		remove_status_effect(/datum/status_effect/debuff/werewolf_daylight)

/mob/living/carbon/human/species/werewolf/updatehealth()
	..()

	remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)
	remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING)

/mob/living/carbon/human/species/werewolf/male
	gender = MALE

/mob/living/carbon/human/species/werewolf/female
	gender = FEMALE

/datum/species/werewolf
	name = "verewolf"
	id = "werewolf"
	restricted_quirks = list(/datum/quirk/assassintarget)
	species_traits = list(NO_UNDERWEAR, NO_ORGAN_FEATURES, NO_BODYPART_FEATURES)
	inherent_traits = list(
		TRAIT_LONGSTRIDER,
		TRAIT_NOPAIN, 
		TRAIT_NOPAINSTUN, 
		TRAIT_CRITICAL_RESISTANCE, 
		TRAIT_NOFALLDAMAGE1, 
		TRAIT_KNEESTINGER_IMMUNITY, 
		TRAIT_SHOCKIMMUNE,
		TRAIT_SILVER_WEAK,
		TRAIT_STRENGTH_UNCAPPED,
		TRAIT_LONGSTRIDER,
		TRAIT_SPELLCOCKBLOCK,
		TRAIT_PIERCEIMMUNE,
		TRAIT_HARDDISMEMBER,
		TRAIT_NOSTINK,
		TRAIT_NASTY_EATER,
		TRAIT_ORGAN_EATER,
		TRAIT_TOXIMMUNE,
		TRAIT_BREADY,
		TRAIT_STEELHEARTED,
		TRAIT_BASHDOORS,
		TRAIT_ZJUMP,
		TRAIT_NOSLEEP,
		TRAIT_GRABIMMUNE,
		TRAIT_STRONGBITE,
		TRAIT_MASSIVE_PINTLE,
		TRAIT_RESILIENT_LOVER,
		TRAIT_EXTREME_TEMPERATURE_IMMUNE,
		TRAIT_UNLYCKERABLE //Literal archenemy
	)
	changesource_flags = MIRROR_BADMIN | WABBAJACK | MIRROR_MAGIC | MIRROR_PRIDE | RACE_SWAP | SLIME_EXTRACT
	inherent_biotypes = MOB_HUMANOID
	armor = 30
	no_equip = list(SLOT_SHIRT, SLOT_HEAD, SLOT_WEAR_MASK, SLOT_ARMOR, SLOT_GLOVES, SLOT_SHOES, SLOT_PANTS, SLOT_CLOAK, SLOT_BELT, SLOT_BACK_R, SLOT_BACK_L, SLOT_S_STORE)
	nojumpsuit = 1
	sexes = 1
	offset_features = list(OFFSET_HANDS = list(0,2), OFFSET_HANDS_F = list(0,2))
	soundpack_m = /datum/voicepack/werewolf
	soundpack_f = /datum/voicepack/werewolf
	enflamed_icon = "widefire"
	organs = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain,
		ORGAN_SLOT_HEART = /obj/item/organ/heart,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes/night_vision/werewolf,
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue/wild_tongue,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach,
		ORGAN_SLOT_APPENDIX = /obj/item/organ/appendix,
		ORGAN_SLOT_GUTS = /obj/item/organ/guts,
		)
	languages = list(
		/datum/language/beast,
	)

	gibs_on_shapeshift = TRUE

/datum/species/werewolf/send_voice(mob/living/carbon/human/H)
	playsound(get_turf(H), pick('sound/vo/mobs/wwolf/wolftalk1.ogg','sound/vo/mobs/wwolf/wolftalk2.ogg'), 50, TRUE, -1)

/datum/species/werewolf/regenerate_icons(mob/living/carbon/human/H)
	H.icon = 'icons/roguetown/mob/monster/werewolf.dmi'
	H.base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB)
	H.icon_state = H.gender == MALE ? "wwolf_m" : "wwolf_f"

	H.remove_overlay(BODY_FRONT_LAYER, update_vision = FALSE)
	var/datum/sex_controller/sexcon = H.sexcon
	if(sexcon && !sexcon.hide_pintle_visuals && !sexcon.has_chastity_penis() && H.getorganslot(ORGAN_SLOT_PENIS))
		if(sexcon.manual_arousal == SEX_MANUAL_AROUSAL_PARTIAL || sexcon.manual_arousal == SEX_MANUAL_AROUSAL_FULL || (sexcon.manual_arousal == SEX_MANUAL_AROUSAL_DEFAULT && sexcon.arousal >= 10))
			H.overlays_standing[BODY_FRONT_LAYER] = mutable_appearance(H.icon, "werewolf_dick", layer = -BODY_LAYER)
			H.apply_overlay(BODY_FRONT_LAYER, update_vision = FALSE)

	H.update_damage_overlays()
	return TRUE

/datum/species/werewolf/on_species_gain(mob/living/carbon/C, datum/species/old_species, datum/preferences/pref_load)
	. = ..()
	apply_villain_drain_preference(C, old_species, pref_load, GNOLL_DRAIN_ENERGY)
	RegisterSignal(C, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	RegisterSignal(C, COMSIG_MOVABLE_BARK, PROC_REF(cancel_default_bark))

/datum/species/werewolf/on_species_loss(mob/living/carbon/C)
	var/mob/living/carbon/human/species/werewolf/wolf = C
	if(istype(wolf))
		wolf.stop_daylight_tracking()
	C.remove_overlay(BODY_FRONT_LAYER, update_vision = FALSE)
	. = ..()
	UnregisterSignal(C, COMSIG_MOB_SAY)
	UnregisterSignal(C, COMSIG_MOVABLE_BARK)
	if(villain_drain_trait)
		REMOVE_TRAIT(C, villain_drain_trait, VILLAIN_DRAIN_TRAIT)

/datum/species/werewolf/proc/cancel_default_bark(mob/living/carbon/human/source, list/hearers, distance, volume, pitch)
	SIGNAL_HANDLER
	return source.saved_bark_species != src

/datum/species/werewolf/update_damage_overlays(mob/living/carbon/human/H)
	H.remove_overlay(DAMAGE_LAYER)
	var/list/hands = list()
	var/mutable_appearance/inhand_overlay = mutable_appearance(H.icon, "wwolf-dam", layer=-DAMAGE_LAYER)
	var/burnhead = 0
	var/brutehead = 0
	var/burnch = 0
	var/brutech = 0
	var/obj/item/bodypart/affecting = H.get_bodypart(BODY_ZONE_HEAD)
	if(affecting)
		burnhead = (affecting.burn_dam / affecting.max_damage)
		brutehead = (affecting.brute_dam / affecting.max_damage)
	affecting = H.get_bodypart(BODY_ZONE_CHEST)
	if(affecting)
		burnch = (affecting.burn_dam / affecting.max_damage)
		brutech = (affecting.brute_dam / affecting.max_damage)
	var/usedloss = 0
	if(burnhead > usedloss)
		usedloss = burnhead
	if(brutehead > usedloss)
		usedloss = brutehead
	if(burnch > usedloss)
		usedloss = burnch
	if(brutech > usedloss)
		usedloss = brutech
	inhand_overlay.alpha = 255 * usedloss
	testing("damalpha [inhand_overlay.alpha]")
	hands += inhand_overlay
	H.overlays_standing[DAMAGE_LAYER] = hands
	H.apply_overlay(DAMAGE_LAYER)
	return TRUE

/datum/species/werewolf/random_name(gender,unique,lastname)
	return "VEREWOLF"
