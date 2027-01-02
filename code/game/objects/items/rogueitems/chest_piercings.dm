// Azure Peak #5367. Original piercing artwork CC BY-SA 3.0.
// https://github.com/Azure-Peak/Azure-Peak/pull/5367

/datum/customizer/bodypart_feature/chest_piercings
	name = "Chest Piercings"
	customizer_choices = list(/datum/customizer_choice/bodypart_feature/chest_piercings)
	allows_disabling = TRUE
	default_disabled = TRUE

/datum/customizer_choice/bodypart_feature/chest_piercings
	name = "Chest Piercings"
	feature_type = /datum/bodypart_feature/chest_piercings
	allows_accessory_color_customization = FALSE
	sprite_accessories = list(
		/datum/sprite_accessory/chest_piercings/rings,
		/datum/sprite_accessory/chest_piercings/rings/gold,
		/datum/sprite_accessory/chest_piercings/rings/silver,
		/datum/sprite_accessory/chest_piercings/rings/emerald,
		/datum/sprite_accessory/chest_piercings/beads,
		/datum/sprite_accessory/chest_piercings/beads/gold,
		/datum/sprite_accessory/chest_piercings/beads/silver,
		/datum/sprite_accessory/chest_piercings/beads/emerald,
	)

/datum/customizer_choice/bodypart_feature/chest_piercings/apply_customizer_to_character(mob/living/carbon/human/human, datum/preferences/prefs, datum/customizer_entry/entry)
	var/datum/sprite_accessory/chest_piercings/style = SPRITE_ACCESSORY(entry.accessory_type)
	var/obj/item/bodypart/chest/chest = human.get_bodypart(BODY_ZONE_CHEST)
	if(!style || !chest || chest.chest_piercings || !style.get_icon_state(null, chest, human))
		return
	var/is_preview = istype(human, /mob/living/carbon/human/dummy)
	if(human.started_with_piercings && !is_preview)
		return
	var/obj/item/chest_piercings/jewelry = new style.item_type(chest)
	if(!jewelry.attach_to_chest(chest))
		qdel(jewelry)
	else if(!is_preview)
		human.started_with_piercings = TRUE

/datum/bodypart_feature/chest_piercings
	name = "Chest Piercings"
	body_zone = BODY_ZONE_CHEST
	feature_slot = "chest_piercings"

/datum/bodypart_feature/chest_piercings/get_icon_cache_key(obj/item/bodypart/bodypart)
	var/datum/sprite_accessory/chest_piercings/style = SPRITE_ACCESSORY(accessory_type)
	if(!style?.is_visible(null, bodypart, bodypart.owner))
		return null
	var/state = style.get_icon_state(null, bodypart, bodypart.owner)
	return state ? "[accessory_type]-[state]" : null

/datum/sprite_accessory/chest_piercings
	abstract_type = /datum/sprite_accessory/chest_piercings
	color_disabled = TRUE
	layer = CHEST_PIERCINGS_LAYER
	var/obj/item/chest_piercings/item_type

/datum/sprite_accessory/chest_piercings/get_icon_state(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	var/datum/species/species = owner?.dna?.species
	if(!species || bodypart?.skeletonized || (NO_ORGAN_FEATURES in species.species_traits) || (NO_BODYPART_FEATURES in species.species_traits))
		return null
	var/obj/item/organ/breasts/chest_shape = owner.getorganslot(ORGAN_SLOT_BREASTS)
	if(!chest_shape)
		return null
	var/fit = get_chest_piercing_fit(chest_shape.accessory_type, chest_shape.breast_size)
	if(!fit)
		return null
	return "[icon_state]-[fit][chest_shape.is_jiggling && fit != "flat" ? "-jiggle" : ""]"

// Pecs use one sprite across sizes. Flat uses the underlying torso.
/proc/get_chest_piercing_fit(accessory_type, size)
	if(!is_valid_breast_size(size) || size > MAX_STANDARD_BREASTS_SIZE)
		return null
	if(ispath(accessory_type, /datum/sprite_accessory/breasts/pecs))
		return "pecs"
	if(accessory_type == /datum/sprite_accessory/breasts/pair && size <= 5)
		return size ? size : "flat"
	return null

/datum/sprite_accessory/chest_piercings/is_visible(obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	if(!ishuman(owner))
		return FALSE
	var/mob/living/carbon/human/wearer = owner
	return wearer.has_exposed_piercing_chest(visibility_only = TRUE)

/datum/sprite_accessory/chest_piercings/adjust_appearance_list(list/appearance_list, obj/item/organ/organ, obj/item/bodypart/bodypart, mob/living/carbon/owner)
	generic_gender_feature_adjust(appearance_list, organ, bodypart, owner, OFFSET_BREASTS, OFFSET_BREASTS_F)

/datum/sprite_accessory/chest_piercings/rings
	name = "Rings"
	icon = 'icons/mob/sprite_accessory/chest_piercings/rings.dmi'
	icon_state = "rings"
	item_type = /obj/item/chest_piercings/rings

/datum/sprite_accessory/chest_piercings/rings/gold
	name = "Gold Rings"
	icon_state = "rings-g"
	item_type = /obj/item/chest_piercings/rings/gold

/datum/sprite_accessory/chest_piercings/rings/silver
	name = "Silver Rings"
	icon_state = "rings-s"
	item_type = /obj/item/chest_piercings/rings/silver

/datum/sprite_accessory/chest_piercings/rings/emerald
	name = "Emerald Rings"
	icon_state = "rings-e"
	item_type = /obj/item/chest_piercings/rings/emerald

/datum/sprite_accessory/chest_piercings/beads
	name = "Beads"
	icon = 'icons/mob/sprite_accessory/chest_piercings/beads.dmi'
	icon_state = "beads"
	item_type = /obj/item/chest_piercings/beads

/datum/sprite_accessory/chest_piercings/beads/gold
	name = "Gold Beads"
	icon_state = "beads-g"
	item_type = /obj/item/chest_piercings/beads/gold

/datum/sprite_accessory/chest_piercings/beads/silver
	name = "Silver Beads"
	icon_state = "beads-s"
	item_type = /obj/item/chest_piercings/beads/silver

/datum/sprite_accessory/chest_piercings/beads/emerald
	name = "Emerald Beads"
	icon_state = "beads-e"
	item_type = /obj/item/chest_piercings/beads/emerald

/obj/item/chest_piercings
	name = "chest piercings"
	desc = "Decorative chest jewelry. Click a character with it in hand to put it on. To remove your own, select the chest and middle-click yourself with an empty hand and no middle-click intent or spell selected."
	w_class = WEIGHT_CLASS_TINY
	item_flags = NOBLUDGEON
	var/sprite_accessory_type
	var/datum/bodypart_feature/chest_piercings/fitted_feature

/obj/item/chest_piercings/rings
	name = "ring piercings"
	icon = 'icons/mob/sprite_accessory/chest_piercings/rings.dmi'
	icon_state = "rings"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/rings

/obj/item/chest_piercings/rings/gold
	name = "gold ring piercings"
	icon_state = "rings-g"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/rings/gold

/obj/item/chest_piercings/rings/silver
	name = "silver ring piercings"
	icon_state = "rings-s"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/rings/silver

/obj/item/chest_piercings/rings/emerald
	name = "emerald ring piercings"
	icon_state = "rings-e"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/rings/emerald

/obj/item/chest_piercings/beads
	name = "bead piercings"
	icon = 'icons/mob/sprite_accessory/chest_piercings/beads.dmi'
	icon_state = "beads"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/beads

/obj/item/chest_piercings/beads/gold
	name = "gold bead piercings"
	icon_state = "beads-g"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/beads/gold

/obj/item/chest_piercings/beads/silver
	name = "silver bead piercings"
	icon_state = "beads-s"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/beads/silver

/obj/item/chest_piercings/beads/emerald
	name = "emerald bead piercings"
	icon_state = "beads-e"
	sprite_accessory_type = /datum/sprite_accessory/chest_piercings/beads/emerald

/obj/item/chest_piercings/proc/attach_to_chest(obj/item/bodypart/chest/chest)
	if(QDELETED(src) || QDELETED(chest) || loc != chest || chest.chest_piercings || fitted_feature)
		return FALSE
	var/datum/bodypart_feature/chest_piercings/feature = new
	feature.accessory_type = sprite_accessory_type
	if(!chest.add_bodypart_feature(feature))
		qdel(feature)
		return FALSE
	fitted_feature = feature
	chest.chest_piercings = src
	return TRUE

/obj/item/chest_piercings/proc/detach_from_chest(obj/item/bodypart/chest/chest)
	if(!fitted_feature || !istype(chest) || chest.chest_piercings != src)
		return
	chest.chest_piercings = null
	chest.remove_bodypart_feature(fitted_feature)
	QDEL_NULL(fitted_feature)

/obj/item/chest_piercings/Moved(atom/oldloc, direction, forced)
	. = ..()
	if(oldloc != loc)
		detach_from_chest(oldloc)

/obj/item/chest_piercings/Destroy()
	detach_from_chest(loc)
	return ..()

/obj/item/bodypart/chest
	var/obj/item/chest_piercings/chest_piercings

/obj/item/bodypart/chest/proc/drop_chest_piercings()
	if(!chest_piercings)
		return
	var/turf/drop_turf = owner ? get_turf(owner) : get_turf(src)
	if(!drop_turf || istype(owner, /mob/living/carbon/human/dummy))
		qdel(chest_piercings)
	else
		chest_piercings.forceMove(drop_turf)

/obj/item/bodypart/chest/remove_all_bodypart_features()
	drop_chest_piercings()
	return ..()

/mob/living/carbon/human
	/// Preference reapplication can redraw a living character without granting another starter item.
	var/started_with_piercings = FALSE
	var/chest_piercing_offer_pending = FALSE

/mob/living/carbon/human/proc/has_exposed_piercing_chest(visibility_only = FALSE)
	if(underwear_covers_breasts() || !is_human_part_visible(src, HIDEBOOB|HIDEJUMPSUIT))
		return FALSE
	// Use the garment's current coverage. Opening a garment can leave its surgery mask unchanged.
	for(var/obj/item/garment as anything in get_equipped_items(include_pockets = FALSE, include_beltslots = FALSE))
		if(!garment.surgery_cover || !(garment.body_parts_covered & CHEST))
			continue
		// Magical wards protect the chest without obscuring it. Check any clothing underneath.
		if(visibility_only && (istype(garment, /obj/item/clothing/ring/fate_weaver) \
			|| istype(garment, /obj/item/clothing/suit/roguetown/dragonhide) \
			|| istype(garment, /obj/item/clothing/suit/roguetown/arcyne_barrier)))
			continue
		return FALSE
	return TRUE

/mob/living/carbon/human/proc/can_access_chest_piercings()
	return !cmode && has_exposed_piercing_chest()

/obj/item/chest_piercings/proc/can_fit(mob/living/user, mob/living/carbon/human/target, obj/item/bodypart/chest/chest)
	if(QDELETED(src) || QDELETED(user) || QDELETED(target) || QDELETED(chest))
		return FALSE
	if(user.get_active_held_item() != src || !user.canUnEquip(src) || !user.Adjacent(target) || user.incapacitated() || user.cmode)
		return FALSE
	if(target != user && (!target.client || target.incapacitated()))
		return FALSE
	if(chest != target.get_bodypart(BODY_ZONE_CHEST) || chest.chest_piercings || !target.can_access_chest_piercings())
		return FALSE
	var/datum/sprite_accessory/chest_piercings/style = SPRITE_ACCESSORY(sprite_accessory_type)
	return !!style?.get_icon_state(null, chest, target)

/obj/item/chest_piercings/attack(mob/living/target, mob/living/user)
	if(!ishuman(target))
		return TRUE
	var/mob/living/carbon/human/wearer = target
	var/obj/item/bodypart/chest/chest = wearer.get_bodypart(BODY_ZONE_CHEST)
	if(!can_fit(user, wearer, chest))
		to_chat(user, span_warning("I can't fit [src] there. The chest must be uncovered, unpierced, and compatible."))
		return TRUE
	var/client/accepting_client = wearer.client
	if(wearer != user)
		if(wearer.chest_piercing_offer_pending)
			return TRUE
		wearer.chest_piercing_offer_pending = TRUE
		var/choice = tgui_alert(wearer, "Let [user] put on [src]?", "Chest Piercings", list("Yes", "No"), timeout = 15 SECONDS, force_tgui = TRUE)
		if(QDELETED(wearer))
			return TRUE
		wearer.chest_piercing_offer_pending = FALSE
		if(choice != "Yes")
			return TRUE
		if(wearer.client != accepting_client || !can_fit(user, wearer, chest))
			return TRUE
	user.visible_message(span_notice("[user] begins fitting [src]."))
	if(!do_after(user, 5 SECONDS, needhand = TRUE, target = wearer) || !can_fit(user, wearer, chest) || wearer.client != accepting_client)
		return TRUE
	if(user.transferItemToLoc(src, chest) && !attach_to_chest(chest))
		user.put_in_hands(src)
	return TRUE

/mob/living/carbon/human/proc/remove_own_chest_piercings()
	var/obj/item/bodypart/chest/chest = get_bodypart(BODY_ZONE_CHEST)
	var/obj/item/chest_piercings/jewelry = chest?.chest_piercings
	if(QDELETED(jewelry))
		return FALSE
	if(!can_access_chest_piercings() || incapacitated())
		to_chat(src, span_warning("I can't remove my piercings right now."))
		return TRUE
	visible_message(span_notice("[src] begins to remove [jewelry]."))
	if(do_after(src, 2.5 SECONDS, needhand = TRUE, target = src) && !QDELETED(jewelry) && jewelry.loc == chest && chest == get_bodypart(BODY_ZONE_CHEST) && chest.chest_piercings == jewelry && !get_active_held_item() && get_num_arms(FALSE) && !incapacitated() && can_access_chest_piercings())
		jewelry.forceMove(drop_location())
		put_in_hands(jewelry)
	return TRUE
