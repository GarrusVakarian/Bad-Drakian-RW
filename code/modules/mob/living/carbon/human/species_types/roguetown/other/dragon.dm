/mob/living/carbon/human/species/dragon
	race = /datum/species/dragon

/mob/living/carbon/human/species/dragon/updatehealth()
	..()

	remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN)
	remove_movespeed_modifier(MOVESPEED_ID_DAMAGE_SLOWDOWN_FLYING)

/mob/living/carbon/human/species/dragon/male
	gender = MALE

/mob/living/carbon/human/species/dragon/female
	gender = FEMALE

/datum/species/dragon
	name = "dragon"
	id = "dragon"
	custom_rotation_icon = TRUE
	custom_base_icon = "dragon"
	/// Keep the finished sprite on this form, independent of future preference edits.
	var/icon/colored_sprite
	// The head sits below substantial transparent padding in this 96x96 sprite.
	credits_portrait_crop = list(25, 11, 72, 58)
	species_traits = list(NO_UNDERWEAR, NO_ORGAN_FEATURES, NO_BODYPART_FEATURES)
	inherent_traits = list(
		TRAIT_ORGASM_DENIER,
		TRAIT_LONGSTRIDER,
		TRAIT_IGNORESLOWDOWN,
		TRAIT_IGNOREDAMAGESLOWDOWN,
		TRAIT_CRITICAL_RESISTANCE,
		TRAIT_NOFALLDAMAGE1,
		TRAIT_STRENGTH_UNCAPPED,
		TRAIT_PIERCEIMMUNE,
		TRAIT_HARDDISMEMBER,
		TRAIT_NOSTINK,
		TRAIT_NASTY_EATER,
		TRAIT_ORGAN_EATER,
		TRAIT_BREADY,
		TRAIT_STEELHEARTED,
		TRAIT_BASHDOORS,
		TRAIT_GRABIMMUNE,
		TRAIT_STRONGKICK,
		TRAIT_STRONGBITE,
		TRAIT_GNARLYDIGITS,
		TRAIT_ZJUMP,
		TRAIT_NUDIST,
		TRAIT_EXTREME_TEMPERATURE_IMMUNE,
		TRAIT_UNLYCKERABLE, //Just stop
		TRAIT_DEATHBYSNUSNU,
		TRAIT_MASSIVE_PINTLE,
		TRAIT_RESILIENT_LOVER,
		TRAIT_NOFIRE,
		TRAIT_LAVA_IMMUNE
	)
	changesource_flags = MIRROR_BADMIN | WABBAJACK | MIRROR_MAGIC | MIRROR_PRIDE | RACE_SWAP | SLIME_EXTRACT
	inherent_biotypes = MOB_HUMANOID
	armor = 50
	no_equip = list(SLOT_SHIRT, SLOT_HEAD, SLOT_WEAR_MASK, SLOT_ARMOR, SLOT_GLOVES, SLOT_SHOES, SLOT_PANTS, SLOT_CLOAK, SLOT_BELT, SLOT_BACK_L, SLOT_BACK_R, SLOT_S_STORE)
	nojumpsuit = 1
	sexes = 1
	offset_features = list(OFFSET_HANDS = list(32,34), OFFSET_HANDS_F = list(32,34), OFFSET_HEAD = list(32,32), OFFSET_HEAD_F = list(32,32))
	soundpack_m = /datum/voicepack/werewolf/dragon
	soundpack_f = /datum/voicepack/werewolf/dragon
	enflamed_icon = "widefire"
	organs = list(
		ORGAN_SLOT_BRAIN = /obj/item/organ/brain,
		ORGAN_SLOT_HEART = /obj/item/organ/heart,
		ORGAN_SLOT_LUNGS = /obj/item/organ/lungs,
		ORGAN_SLOT_EYES = /obj/item/organ/eyes/night_vision/werewolf, // These apparently get overwritten. Unfortunate. They're re-added elsewhere in dragon code.
		ORGAN_SLOT_EARS = /obj/item/organ/ears,
		ORGAN_SLOT_TONGUE = /obj/item/organ/tongue,
		ORGAN_SLOT_LIVER = /obj/item/organ/liver,
		ORGAN_SLOT_STOMACH = /obj/item/organ/stomach,
		ORGAN_SLOT_APPENDIX = /obj/item/organ/appendix,
		ORGAN_SLOT_GUTS = /obj/item/organ/guts,
	)
	languages = list(
		/datum/language/common,
		/datum/language/draconic,
	)

/datum/species/dragon/proc/set_dragon_colors(list/colors)
	if(colors.Join() == default_dragon_colors().Join())
		colored_sprite = null
		return
	var/datum/dragon_palette/palette = new(colors)
	colored_sprite = palette.build_sprite()

/datum/species/dragon/regenerate_icons(mob/living/carbon/human/H)
	var/static/list/dragon_base_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB)
	H.icon = colored_sprite || 'icons/roguetown/mob/monster/player_dragon.dmi'
	H.base_intents = dragon_base_intents
	var/list/mark_overlays = list()
	for(var/mutable_appearance/marking as anything in H.overlays)
		if(marking.icon == 'icons/roguetown/misc/baotha_marking.dmi')
			mark_overlays += marking
	H.cut_overlay(mark_overlays)
	H.update_damage_overlays()
	H.update_inv_armor_special()
	return TRUE

/datum/species/dragon/on_species_gain(mob/living/carbon/C, datum/species/old_species, datum/preferences/pref_load)
	C.dna?.body_markings?.Cut()
	. = ..()
	var/obj/item/organ/penis/penis = C.getorganslot(ORGAN_SLOT_PENIS)
	if(penis)
		penis.penis_size = MAX_PENIS_SIZE
	var/obj/item/organ/testicles/testicles = C.getorganslot(ORGAN_SLOT_TESTICLES)
	if(testicles)
		testicles.ball_size = MAX_TESTICLES_SIZE
	apply_villain_drain_preference(C, old_species, pref_load, GNOLL_DRAIN_STAT)
	C.remove_status_effect(/datum/status_effect/buff/adrenaline_rush)
	REMOVE_TRAIT(C, TRAIT_ADRENALINE_RUSH, INNATE_TRAIT)
	RegisterSignal(C, COMSIG_MOB_SAY, PROC_REF(handle_speech))
	C.ambushable = FALSE
	var/mob/living/carbon/human/H = C
	if(pref_load)
		var/datum/preferences/form_customization/dragon/form = pref_load.get_form_customization(/datum/preferences/form_customization/dragon)
		set_dragon_colors(form.dragon_colors)
	H.reset_dragon_sprite_scale()
	C.icon_state = get_custom_posture_icon(C.lying)
	C.base_pixel_x = -32
	C.base_pixel_y = -16
	H.set_mob_offsets("protected_dragon_offset", _x = -32, _y = -16)

/datum/species/dragon/on_species_loss(mob/living/carbon/C)
	var/mob/living/carbon/human/H = C
	H.remove_status_effect(/datum/status_effect/debuff/dragon_flight)
	if(!H.get_taur_tail())
		qdel(H.GetComponent(/datum/component/taur_mount))
	H.RemoveSpell(/obj/effect/proc_holder/spell/self/dragon_flight)
	H.RemoveSpell(/obj/effect/proc_holder/spell/self/dragon_tail_sweep)
	H.RemoveSpell(/obj/effect/proc_holder/spell/invoked/raze/gilded_dragon)
	H.RemoveSpell(/obj/effect/proc_holder/spell/targeted/woundlick/werewolf)
	. = ..()
	if(villain_drain_trait)
		REMOVE_TRAIT(C, villain_drain_trait, VILLAIN_DRAIN_TRAIT)
	UnregisterSignal(C, COMSIG_MOB_SAY)

/datum/species/dragon/update_damage_overlays(mob/living/carbon/human/H)
	clear_extremity_overlays(H, FALSE)
	clear_layer_overlay(H, DAMAGE_LAYER, TRUE)
	clear_layer_overlay(H, LEG_DAMAGE_LAYER, TRUE)
	clear_layer_overlay(H, ARM_DAMAGE_LAYER, TRUE)
	H.overlays_standing[DAMAGE_LAYER] = list()
	H.overlays_standing[LEG_DAMAGE_LAYER] = list()
	H.overlays_standing[ARM_DAMAGE_LAYER] = list()
	if(H.client)
		H.update_vision_cone()
	return TRUE

/datum/species/dragon/proc/clear_layer_overlay(mob/living/carbon/human/H, layer_index, set_empty = FALSE)
	var/I = H.overlays_standing[layer_index]
	if(I)
		H.cut_overlay(I)
	if(set_empty)
		H.overlays_standing[layer_index] = list()
	else
		H.overlays_standing[layer_index] = null

/datum/species/dragon/proc/clear_extremity_overlays(mob/living/carbon/human/H, update_vision = TRUE)
	// Dragons do not use humanoid hand/foot worn layers; clear them so bloodied extremity sprites never appear.
	clear_layer_overlay(H, SHOES_LAYER)
	clear_layer_overlay(H, SHOESLEEVE_LAYER)
	clear_layer_overlay(H, LEGSLEEVE_LAYER)
	clear_layer_overlay(H, GLOVES_LAYER)
	clear_layer_overlay(H, GLOVESLEEVE_LAYER)
	if(update_vision && H.client)
		H.update_vision_cone()

/datum/species/dragon/random_name(gender,unique,lastname)
	return "[pick(GLOB.wolf_prefixes)] [pick(GLOB.wolf_suffixes)]"
