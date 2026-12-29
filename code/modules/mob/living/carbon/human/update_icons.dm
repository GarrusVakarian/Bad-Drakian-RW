	///////////////////////
	//UPDATE_ICONS SYSTEM//
	///////////////////////
/* Keep these comments up-to-date if you -insist- on hurting my code-baby ;_;
This system allows you to update individual mob-overlays, without regenerating them all each time.
When we generate overlays we generate the standing version and then rotate the mob as necessary..

As of the time of writing there are 20 layers within this list. Please try to keep this from increasing. //22 and counting, good job guys
	var/overlays_standing[20]		//For the standing stance

Most of the time we only wish to update one overlay:
	e.g. - we dropped the fireaxe out of our left hand and need to remove its icon from our mob
	e.g.2 - our hair colour has changed, so we need to update our hair icons on our mob
In these cases, instead of updating every overlay using the old behaviour (regenerate_icons), we instead call
the appropriate update_X proc.
	e.g. - update_l_hand()
	e.g.2 - update_hair()

Note: Recent changes by aranclanos+carn:
	update_icons() no longer needs to be called.
	the system is easier to use. update_icons() should not be called unless you absolutely -know- you need it.
	IN ALL OTHER CASES it's better to just call the specific update_X procs.

Note: The defines for layer numbers is now kept exclusvely in __DEFINES/misc.dm instead of being defined there,
	then redefined and undefiend everywhere else. If you need to change the layering of sprites (or add a new layer)
	that's where you should start.

All of this means that this code is more maintainable, faster and still fairly easy to use.

There are several things that need to be remembered:
>	Whenever we do something that should cause an overlay to update (which doesn't use standard procs
	( i.e. you do something like l_hand = /obj/item/something new(src), rather than using the helper procs)
	You will need to call the relevant update_inv_* proc

	All of these are named after the variable they update from. They are defined at the mob/ level like
	update_clothing was, so you won't cause undefined proc runtimes with usr.update_inv_wear_id() if the usr is a
	slime etc. Instead, it'll just return without doing any work. So no harm in calling it for slimes and such.


>	There are also these special cases:
		update_damage_overlays()	//handles damage overlays for brute/burn damage
		update_body()				//Handles updating your mob's body layer and mutant bodyparts
									as well as sprite-accessories that didn't really fit elsewhere (underwear, undershirts, socks, lips, eyes)
									//NOTE: update_mutantrace() is now merged into this!
		update_hair()				//Handles updating your hair overlay (used to be update_face, but mouth and
									eyes were merged into update_body())


*/

/mob/living/carbon/proc/get_limbloss_index(limbr, limbl)
	var/jazz = 1
	for(var/obj/item/bodypart/affecting as anything in bodyparts)
		if(affecting.body_part == limbr)
			jazz += 1
		if(affecting.body_part == limbl)
			jazz += 2
	return jazz

/// Always copy upper-body art. Limb and damage appearances can be shared by other characters.
/mob/living/carbon/human/proc/raised_critter_layer(image/source_layer)
	var/mutable_appearance/raised = new(source_layer)
	raised.pixel_y += CRITTER_TAUR_LIFT
	return raised

/mob/living/carbon/human/apply_overlay(cache_index, update_vision = TRUE)
	if(overlays_standing[cache_index] && istype(dna?.species, /datum/species/anthromorphsmall) && bodyparts_by_zone[BODY_ZONE_TAUR])
		switch(cache_index)
			if(BODY_LAYER, DAMAGE_LAYER, ARM_DAMAGE_LAYER, \
				SHIRT_LAYER, SHIRTSLEEVE_LAYER, ARMOR_LAYER, ARMORSLEEVE_LAYER, UNDER_ARMOR_CACHE_INDEX, \
				TABARD_LAYER, CLOAK_LAYER, CLOAK_BEHIND_LAYER, UNDER_CLOAK_LAYER, \
				HEAD_LAYER, MASK_LAYER, MOUTH_LAYER, NECK_LAYER, RING_LAYER, \
				GLOVES_LAYER, GLOVESLEEVE_LAYER, WRISTS_LAYER, WRISTSLEEVE_LAYER, \
				HANDCUFF_LAYER, \
				BELT_LAYER, BELT_BEHIND_LAYER, BACK_LAYER, BACK_BEHIND_LAYER)
				var/obj/item/bodypart/taur/taur = bodyparts_by_zone[BODY_ZONE_TAUR]
				var/original = overlays_standing[cache_index]
				if(islist(original))
					var/list/raised = list()
					for(var/image/part as anything in original)
						// Barding, tassets, saddlebags and saddles follow the lower body.
						raised += (part.icon == taur.taur_clothing_icon ? part : raised_critter_layer(part))
					overlays_standing[cache_index] = raised
				else
					var/image/single = original
					if(single.icon != taur.taur_clothing_icon)
						overlays_standing[cache_index] = raised_critter_layer(single)
	return ..()

/// Choose clothing variants per wearer without mutating shared species settings.
/mob/living/carbon/proc/get_custom_clothing_id()
	var/datum/species/species = dna?.species
	if(!istype(species) || !species.custom_clothes)
		return null
	if(istype(species, /datum/species/arachnid) && !bodyparts_by_zone[BODY_ZONE_TAUR])
		return null
	return species.clothes_id

/mob/living/carbon/human/update_body(redraw = FALSE)
	var/obj/item/bodypart/head/HD = get_bodypart(BODY_ZONE_HEAD)
	var/new_cache_key = "[HD ? HD.skeletonized : "nohead"]|[HAS_TRAIT(src, TRAIT_HUSK)]|[lip_style]|[lip_color]|[gender]|[dna?.species?.hairyness]|[hair_color]"
	if(body_overlay_cache_key != new_cache_key)
		dna?.species?.handle_body(src)
		body_overlay_cache_key = new_cache_key
	..(redraw) // always do update_body_parts when we call this

#define SUNDER_FILTER "sunder_filter"

/mob/living/carbon/human/update_fire()
	var/datum/status_effect/fire_handler/fire_stacks/sunder/sunder_status = has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder)
	var/datum/status_effect/fire_handler/fire_stacks/sunder/blessed/blessed_sunder = has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
	defer_overlay_vision_updates()
	if(sunder_status?.on_fire || blessed_sunder?.on_fire)
		var/filter = get_filter(SUNDER_FILTER)
		if(!filter)
			add_filter(SUNDER_FILTER, 2, list("type" = "outline", "color" = "#ffffff", "alpha" = 60, "size" = 1))
		if(!sunder_light_obj)
			sunder_light_obj = mob_light("#f5edda", 5, 5)
		remove_overlay(SUNDER_LAYER)
		var/mutable_appearance/new_fire_overlay = mutable_appearance('icons/mob/OnFire.dmi', "sunder_burning", -SUNDER_LAYER)
		new_fire_overlay.appearance_flags = RESET_COLOR
		overlays_standing[SUNDER_LAYER] = new_fire_overlay
		apply_overlay(SUNDER_LAYER)
		resume_overlay_vision_updates()
		return
	else
		remove_filter(SUNDER_FILTER)
		remove_overlay(SUNDER_LAYER)
		QDEL_NULL(sunder_light_obj)
		resume_overlay_vision_updates()

	if(fire_stacks < 10)
		return ..("Generic_mob_burning")
	else
		var/burning = dna.species.enflamed_icon
		if(isarachnid(src) && !bodyparts_by_zone[BODY_ZONE_TAUR])
			burning = "Standing"
		if(!burning)
			return ..("widefire")
		return ..(burning)

#undef SUNDER_FILTER

/mob/living/carbon/human/update_damage_overlays()
	START_PROCESSING(SSdamoverlays,src)

/// Preserve wound and bandage visibility on the exposed chest artwork.
/mob/living/carbon/human/proc/get_chest_damage_layer()
	if(!dna?.species || (NO_ORGAN_FEATURES in dna.species.species_traits))
		return DAMAGE_LAYER
	var/obj/item/organ/breasts/breasts = getorganslot(ORGAN_SLOT_BREASTS)
	if(!breasts?.is_visible() || !breasts.accessory_type)
		return DAMAGE_LAYER
	var/datum/sprite_accessory/breasts/accessory = SPRITE_ACCESSORY(breasts.accessory_type)
	if(istype(accessory) && accessory.is_visible(breasts, null, src))
		return EXPOSED_CHEST_LAYER - 0.1
	return DAMAGE_LAYER

/// Generates a cache key for current damage overlay state
/mob/living/carbon/human/proc/generate_damage_overlay_key(chest_damage_layer)
	var/key = "[gender]|[dna?.species?.type]|[chest_damage_layer]|"

	if(gender == FEMALE || dna?.species?.use_f)
		key += wear_armor?.flags_inv & HIDEBOOB ? "1" : "0"
		key += wear_shirt?.flags_inv & HIDEBOOB ? "1" : "0"
		key += cloak?.flags_inv & HIDEBOOB ? "1" : "0"
	else
		key += "000"
	key += "|"

	// Bodypart states
	for(var/obj/item/bodypart/BP as anything in bodyparts)
		key += "[BP.body_zone][BP.brutestate][BP.burnstate]"
		key += BP.skeletonized ? "S" : "N"
		key += BP.bleeding > 0 ? "B" : "N"
		key += "[length(BP.embedded_objects)]"
		key += BP.bandage ? "b[BP.bandage.color]" : "n"

		// Wound overlays - only add if present
		if(BP.wounds && length(BP.wounds))
			for(var/datum/wound/wound in BP.wounds)
				if(wound.mob_overlay)
					key += wound.mob_overlay
		key += "|"

	return key

/mob/living/carbon/human/proc/update_damage_overlays_real()
	if(dna?.species?.update_damage_overlays(src))
		return

	// Check if damage overlay state has changed - skip rebuild if unchanged
	var/chest_damage_layer = get_chest_damage_layer()
	var/new_cache_key = generate_damage_overlay_key(chest_damage_layer)
	if(damage_overlay_cache_key == new_cache_key)
		return
	damage_overlay_cache_key = new_cache_key

	defer_overlay_vision_updates()
	remove_overlay(DAMAGE_LAYER)
	remove_overlay(LEG_DAMAGE_LAYER)
	remove_overlay(ARM_DAMAGE_LAYER)

	var/limb_icon = dna.species.dam_icon
	var/hidechest = FALSE
	var/list/limb_overlaysa = list()
	var/list/limb_overlaysb = list()
	var/list/limb_overlaysc = list()
	var/is_female = gender == FEMALE
	var/use_female_icon = (is_female && !dna.species.use_m) || dna.species.use_f

	if(use_female_icon)
		limb_icon = dna.species.dam_icon_f
		if(gender == MALE || dna.species.use_m)
			hidechest = TRUE
		else if(!hidechest)
			if((wear_armor?.flags_inv & HIDEBOOB) || (wear_shirt?.flags_inv & HIDEBOOB) || (cloak?.flags_inv & HIDEBOOB))
				hidechest = TRUE

	var/list/offset_features = dna.species.offset_features

	var/needs_hair_update = FALSE
	for(var/obj/item/bodypart/BP as anything in bodyparts)
		var/list/damage_overlays = list()
		var/list/legdam_overlays = list()
		var/list/armdam_overlays = list()

		if(BP.body_zone == BODY_ZONE_HEAD)
			needs_hair_update = TRUE

		var/bleed_checker = FALSE
		var/draw_flesh_damage = !BP.skeletonized && !BP.is_repairable_prosthetic()
		var/body_zone = BP.body_zone
		var/aux_zone = BP.aux_zone
		var/damage_layer = body_zone == BODY_ZONE_CHEST ? chest_damage_layer : DAMAGE_LAYER

		var/used_offset = use_female_icon ? BP.offset_f : BP.offset
		var/offset_x = 0
		var/offset_y = 0
		if(used_offset in offset_features)
			var/list/offset_data = offset_features[used_offset]
			offset_x = offset_data[1]
			offset_y = offset_data[2]

		if(draw_flesh_damage)
			if(BP.brutestate)
				damage_overlays += get_cached_damage_overlay(limb_icon, "[body_zone]_[BP.brutestate]0", damage_layer, offset_x, offset_y)
				legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[body_zone]_[BP.brutestate]0", LEG_DAMAGE_LAYER, offset_x, offset_y)
				armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[body_zone]_[BP.brutestate]0", ARM_DAMAGE_LAYER, offset_x, offset_y)
			if(BP.burnstate)
				damage_overlays += get_cached_damage_overlay(limb_icon, "[body_zone]_0[BP.burnstate]", damage_layer, offset_x, offset_y)
				legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[body_zone]_0[BP.burnstate]", LEG_DAMAGE_LAYER, offset_x, offset_y)
				armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[body_zone]_0[BP.burnstate]", ARM_DAMAGE_LAYER, offset_x, offset_y)
			if(BP.bandage)
				// Check if bleeding to determine bandage appearance
				if(BP.bleeding || length(BP.embedded_objects))
					bleed_checker = TRUE
					var/bandage_color = BP.bandage.color
					damage_overlays += get_cached_damage_overlay(limb_icon, "[body_zone]_b", damage_layer, offset_x, offset_y, bandage_color)
					legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[body_zone]_b", LEG_DAMAGE_LAYER, offset_x, offset_y, bandage_color)
					armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[body_zone]_b", ARM_DAMAGE_LAYER, offset_x, offset_y, bandage_color)

			if(BP.wounds && length(BP.wounds))
				for(var/datum/wound/wound in BP.wounds)
					if(wound.mob_overlay)
						var/wound_overlay = wound.mob_overlay
						damage_overlays += get_cached_damage_overlay(limb_icon, "[body_zone]_[wound_overlay]", damage_layer, offset_x, offset_y)
						legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[body_zone]_[wound_overlay]", LEG_DAMAGE_LAYER, offset_x, offset_y)
						armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[body_zone]_[wound_overlay]", ARM_DAMAGE_LAYER, offset_x, offset_y)

		if(!bleed_checker && BP.bandage)
			var/bandage_color = BP.bandage.color
			damage_overlays += get_cached_damage_overlay(limb_icon, "[body_zone]_b", damage_layer, offset_x, offset_y, bandage_color)
			legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[body_zone]_b", LEG_DAMAGE_LAYER, offset_x, offset_y, bandage_color)
			armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[body_zone]_b", ARM_DAMAGE_LAYER, offset_x, offset_y, bandage_color)

		if(aux_zone && !((body_zone == BODY_ZONE_CHEST) && hidechest))
			if(draw_flesh_damage)
				if(BP.brutestate)
					damage_overlays += get_cached_damage_overlay(limb_icon, "[aux_zone]_[BP.brutestate]0", DAMAGE_LAYER, offset_x, offset_y)
					legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[aux_zone]_[BP.brutestate]0", LEG_DAMAGE_LAYER, offset_x, offset_y)
					armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[aux_zone]_[BP.brutestate]0", ARM_DAMAGE_LAYER, offset_x, offset_y)
				if(BP.burnstate)
					damage_overlays += get_cached_damage_overlay(limb_icon, "[aux_zone]_0[BP.burnstate]", DAMAGE_LAYER, offset_x, offset_y)
					legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[aux_zone]_0[BP.burnstate]", LEG_DAMAGE_LAYER, offset_x, offset_y)
					armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[aux_zone]_0[BP.burnstate]", ARM_DAMAGE_LAYER, offset_x, offset_y)
				if(bleed_checker && BP.bandage)
					var/bandage_color = BP.bandage.color
					damage_overlays += get_cached_damage_overlay(limb_icon, "[aux_zone]_b", DAMAGE_LAYER, offset_x, offset_y, bandage_color)
					legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[aux_zone]_b", LEG_DAMAGE_LAYER, offset_x, offset_y, bandage_color)
					armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[aux_zone]_b", ARM_DAMAGE_LAYER, offset_x, offset_y, bandage_color)

				if(BP.wounds && length(BP.wounds))
					for(var/datum/wound/wound in BP.wounds)
						if(wound.mob_overlay)
							var/wound_overlay = wound.mob_overlay
							damage_overlays += get_cached_damage_overlay(limb_icon, "[aux_zone]_[wound_overlay]", DAMAGE_LAYER, offset_x, offset_y)
							legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[aux_zone]_[wound_overlay]", LEG_DAMAGE_LAYER, offset_x, offset_y)
							armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[aux_zone]_[wound_overlay]", ARM_DAMAGE_LAYER, offset_x, offset_y)
			if(!bleed_checker && BP.bandage)
				var/bandage_color = BP.bandage.color
				damage_overlays += get_cached_damage_overlay(limb_icon, "[aux_zone]_b", DAMAGE_LAYER, offset_x, offset_y, bandage_color)
				legdam_overlays += get_cached_damage_overlay(limb_icon, "legdam_[aux_zone]_b", LEG_DAMAGE_LAYER, offset_x, offset_y, bandage_color)
				armdam_overlays += get_cached_damage_overlay(limb_icon, "armdam_[aux_zone]_b", ARM_DAMAGE_LAYER, offset_x, offset_y, bandage_color)


		limb_overlaysa += damage_overlays
		limb_overlaysb += legdam_overlays
		limb_overlaysc += armdam_overlays

	overlays_standing[DAMAGE_LAYER] = limb_overlaysa
	overlays_standing[LEG_DAMAGE_LAYER] = limb_overlaysb
	overlays_standing[ARM_DAMAGE_LAYER] = limb_overlaysc

	apply_overlay(DAMAGE_LAYER)
	apply_overlay(LEG_DAMAGE_LAYER)
	apply_overlay(ARM_DAMAGE_LAYER)
	resume_overlay_vision_updates()

	if(needs_hair_update)
		queue_icon_update(PENDING_UPDATE_HAIR)

/* --------------------------------------- */
//For legacy support.
/mob/living/carbon/human/regenerate_icons()
	if(!dna?.species)
		return // Huh??
	if(!..())
		icon_render_key = null //invalidate bodyparts cache
		if(dna?.species?.regenerate_icons(src))
			standardized_sprite?.queue_refresh()
			return
		update_body()
		update_hair()
//		update_inv_w_uniform()
		update_inv_wear_id()
		update_inv_wrists() // Also updates gloves.
//		update_inv_glasses()
//		update_inv_ears()
		update_inv_shoes()
//		update_inv_s_store()
		update_inv_wear_mask()
		update_inv_head()
		update_inv_belt()
		update_inv_back()
//		update_inv_wear_suit()
		update_inv_armor()
		update_inv_pockets()
		update_inv_neck()
		update_inv_cloak()
		update_inv_pants()
		update_inv_shirt()
		update_inv_mouth()
		update_transform()
		//damage overlays
		update_damage_overlays()
		standardized_sprite?.queue_refresh()

/mob/proc/regenerate_clothes()
	return
/mob/living/carbon/human/regenerate_clothes()
	update_inv_wear_id()
	update_inv_wrists() // Also updates gloves.
	update_inv_shoes()
	update_inv_wear_mask()
	update_inv_head()
	update_inv_belt()
	update_inv_back()
	update_inv_armor()
	update_inv_pockets()
	update_inv_neck()
	update_inv_cloak()
	update_inv_pants()
	update_inv_shirt()
	update_inv_mouth()

/* --------------------------------------- */
//vvvvvv UPDATE_INV PROCS vvvvvv

/mob/living/carbon/human/update_inv_w_uniform()
	return
/*
	remove_overlay(PANTS_LAYER)

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_PANTS]
		inv.update_icon()

	if(istype(wear_pants, /obj/item/clothing/under))
		var/obj/item/clothing/under/U = wear_pants
		U.screen_loc = rogueui_pants
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)
				client.screen += wear_pants
		update_observer_view(wear_pants,1)

		if(wear_armor && (wear_armor.flags_inv & HIDEJUMPSUIT))
			return


		var/target_overlay = U.icon_state
		if(U.adjusted == ALT_STYLE)
			target_overlay = "[target_overlay]_d"
		else if(U.adjusted == DIGITIGRADE_STYLE)
			target_overlay = "[target_overlay]_l"


		var/mutable_appearance/uniform_overlay

		if(dna && dna.species.sexes)
			if(gender == FEMALE && U.fitted != NO_FEMALE_UNIFORM)
				uniform_overlay = U.build_worn_icon(default_layer = PANTS_LAYER, default_icon_file = 'icons/mob/clothing/under/default.dmi', isinhands = FALSE, femaleuniform = U.fitted, override_state = target_overlay)

		if(!uniform_overlay)
			uniform_overlay = U.build_worn_icon(default_layer = PANTS_LAYER, default_icon_file = 'icons/mob/clothing/under/default.dmi', isinhands = FALSE, override_state = target_overlay)

		if(gender == MALE)
			if(OFFSET_UNIFORM in dna.species.offset_features)
				uniform_overlay.pixel_x += dna.species.offset_features[OFFSET_UNIFORM][1]
				uniform_overlay.pixel_y += dna.species.offset_features[OFFSET_UNIFORM][2]

		overlays_standing[PANTS_LAYER] = uniform_overlay

	apply_overlay(PANTS_LAYER)
*/



/mob/living/carbon/human/update_inv_neck()
	remove_overlay(NECK_LAYER)

	if(client && hud_used && hud_used.inv_slots[SLOT_NECK])
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_NECK]
		inv.update_icon()

	if(wear_neck)
		var/mutable_appearance/neck_overlay
		var/obj/item/clothing/neck/roguetown/neckwear = wear_neck

		if((istype(neckwear) && neckwear.is_coif_raised()) || !(SLOT_NECK in check_obscured_slots()))
			neck_overlay = wear_neck.build_worn_icon(default_layer = NECK_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/neck.dmi')
			if(gender == MALE)
				if(OFFSET_NECK in dna.species.offset_features)
					neck_overlay.pixel_x += dna.species.offset_features[OFFSET_NECK][1]
					neck_overlay.pixel_y += dna.species.offset_features[OFFSET_NECK][2]
			else
				if(OFFSET_NECK_F in dna.species.offset_features)
					neck_overlay.pixel_x += dna.species.offset_features[OFFSET_NECK_F][1]
					neck_overlay.pixel_y += dna.species.offset_features[OFFSET_NECK_F][2]
			overlays_standing[NECK_LAYER] = neck_overlay

		update_hud_neck(wear_neck)
	rebuild_obscured_flags()
	update_hair()
	// Human neck overlays do not line up with these custom bodies.
	if(dna.species.custom_base_icon || istype(dna.species, /datum/species/werewolf) || istype(dna.species, /datum/species/familiar))
		return

	apply_overlay(NECK_LAYER)

/mob/living/carbon/human/update_inv_wear_id()
	remove_overlay(RING_LAYER)

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_RING]
		inv.update_icon()

	var/mutable_appearance/id_overlay

	if(wear_ring)
		wear_ring.screen_loc = rogueui_ringr
		if(client && hud_used && hud_used.hud_shown)
			client.screen += wear_ring
		update_observer_view(wear_ring)
		if(dna && dna.species.sexes)
			if((gender == FEMALE && !dna.species.use_m) || dna.species.use_f)
				id_overlay = wear_ring.build_worn_icon(default_layer = RING_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE)
			else
				id_overlay = wear_ring.build_worn_icon(default_layer = RING_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE)
		if(gender == MALE)
			if(OFFSET_ID in dna.species.offset_features)
				id_overlay.pixel_x += dna.species.offset_features[OFFSET_ID][1]
				id_overlay.pixel_y += dna.species.offset_features[OFFSET_ID][2]
		else
			if(OFFSET_ID_F in dna.species.offset_features)
				id_overlay.pixel_x += dna.species.offset_features[OFFSET_ID_F][1]
				id_overlay.pixel_y += dna.species.offset_features[OFFSET_ID_F][2]
		overlays_standing[RING_LAYER] = id_overlay

	apply_overlay(RING_LAYER)


/mob/living/carbon/human/update_inv_gloves()
	queue_icon_update(PENDING_UPDATE_INV_GLOVES)

/mob/living/carbon/human/update_inv_gloves_real()
	remove_overlay(GLOVES_LAYER)
	remove_overlay(GLOVESLEEVE_LAYER)

	if(client && hud_used && hud_used.inv_slots[SLOT_GLOVES])
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_GLOVES]
		inv.update_icon()

	var/static/list/species_without_bloody_hands_overlay = list("dragon", "gnoll", "werewolf")
	if(!gloves && bloody_hands && !(dna?.species?.id in species_without_bloody_hands_overlay))
		var/mutable_appearance/bloody_overlay = mutable_appearance('icons/effects/blood.dmi', "bloodyhands", -GLOVES_LAYER)
		if(get_num_arms(FALSE) < 2)
			if(has_left_hand(FALSE))
				bloody_overlay.icon_state = "bloodyhands_left"
			else if(has_right_hand(FALSE))
				bloody_overlay.icon_state = "bloodyhands_right"

		if(dna && dna.species.sexes)
			if(gender == FEMALE)
				bloody_overlay.icon_state += "_f"

		overlays_standing[GLOVESLEEVE_LAYER] = bloody_overlay

	if(gloves)
		gloves.screen_loc = rogueui_gloves
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)
				client.screen += gloves
		update_observer_view(gloves,1)
		if(dna && dna.species.sexes)
			var/racecustom
			var/mutable_appearance/gloves_overlay
			racecustom = get_custom_clothing_id()
			var/armsindex = get_limbloss_index(ARM_RIGHT, ARM_LEFT)
			if((gender == FEMALE && !dna.species.use_m) || dna.species.use_f)
				gloves_overlay = gloves.build_worn_icon(default_layer = GLOVES_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, sleeveindex = armsindex)
			else
				gloves_overlay = gloves.build_worn_icon(default_layer = GLOVES_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, sleeveindex = armsindex, customi = racecustom)

			if(gender == MALE)
				if(OFFSET_GLOVES in dna.species.offset_features)
					gloves_overlay.pixel_x += dna.species.offset_features[OFFSET_GLOVES][1]
					gloves_overlay.pixel_y += dna.species.offset_features[OFFSET_GLOVES][2]
			else
				if(OFFSET_GLOVES_F in dna.species.offset_features)
					gloves_overlay.pixel_x += dna.species.offset_features[OFFSET_GLOVES_F][1]
					gloves_overlay.pixel_y += dna.species.offset_features[OFFSET_GLOVES_F][2]
			overlays_standing[GLOVES_LAYER] = gloves_overlay

			//add sleeve overlays, then offset
			var/list/sleeves = list()
			if(gloves.sleeved && armsindex > 0 && !should_hide_sleeves_for_layer(GLOVESLEEVE_LAYER))
				sleeves = get_sleeves_layer(gloves,armsindex,GLOVESLEEVE_LAYER)

			if(sleeves)
				for(var/mutable_appearance/S as anything in sleeves)
					if(gender == MALE)
						if(OFFSET_GLOVES in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_GLOVES][1]
							S.pixel_y += dna.species.offset_features[OFFSET_GLOVES][2]
					else
						if(OFFSET_GLOVES_F in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_GLOVES_F][1]
							S.pixel_y += dna.species.offset_features[OFFSET_GLOVES_F][2]
				overlays_standing[GLOVESLEEVE_LAYER] = sleeves
	rebuild_obscured_flags()
	apply_overlay(GLOVES_LAYER)
	apply_overlay(GLOVESLEEVE_LAYER)

/mob/living/carbon/human/update_inv_wrists()
	remove_overlay(WRISTS_LAYER)
	remove_overlay(WRISTSLEEVE_LAYER)

	if(client && hud_used && hud_used.inv_slots[SLOT_WRISTS])
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_WRISTS]
		inv.update_icon()

	if(wear_wrists)
		wear_wrists.screen_loc = rogueui_wrists
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)
				client.screen += wear_wrists
		update_observer_view(wear_wrists,1)
		var/hide_wrists = FALSE
		if(istype(wear_wrists, /obj/item/clothing/wrists/roguetown))
			var/obj/item/clothing/wrists/roguetown/hide_check = wear_wrists
			hide_wrists = hide_check.hide_worn
		if(dna && dna.species.sexes && !hide_wrists)
			var/racecustom
			racecustom = get_custom_clothing_id()
			var/armsindex = get_limbloss_index(ARM_RIGHT, ARM_LEFT)
			var/mutable_appearance/wrists_overlay
			if((gender == FEMALE && !dna.species.use_m) || dna.species.use_f)
				wrists_overlay = wear_wrists.build_worn_icon(default_layer = WRISTS_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, sleeveindex = armsindex)
			else
				wrists_overlay = wear_wrists.build_worn_icon(default_layer = WRISTS_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, sleeveindex = armsindex, customi = racecustom)

			if(gender == MALE)
				if(OFFSET_WRISTS in dna.species.offset_features)
					wrists_overlay.pixel_x += dna.species.offset_features[OFFSET_WRISTS][1]
					wrists_overlay.pixel_y += dna.species.offset_features[OFFSET_WRISTS][2]
			else
				if(OFFSET_WRISTS_F in dna.species.offset_features)
					wrists_overlay.pixel_x += dna.species.offset_features[OFFSET_WRISTS_F][1]
					wrists_overlay.pixel_y += dna.species.offset_features[OFFSET_WRISTS_F][2]
			overlays_standing[WRISTS_LAYER] = wrists_overlay

			//add sleeve overlays, then offset
			var/list/sleeves = list()
			var/wristsleevelayer = (wear_wrists.alternate_worn_layer == OVER_ARMOR_LAYER) ? OVER_GLOVES_LAYER : WRISTSLEEVE_LAYER
			if(wear_wrists.sleeved && armsindex > 0 && !should_hide_sleeves_for_layer(wristsleevelayer))
				sleeves = get_sleeves_layer(wear_wrists,armsindex,wristsleevelayer)

			if(sleeves)
				for(var/mutable_appearance/S as anything in sleeves)
					if(gender == MALE)
						if(OFFSET_WRISTS in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_WRISTS][1]
							S.pixel_y += dna.species.offset_features[OFFSET_WRISTS][2]
					else
						if(OFFSET_WRISTS_F in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_WRISTS_F][1]
							S.pixel_y += dna.species.offset_features[OFFSET_WRISTS_F][2]
				overlays_standing[WRISTSLEEVE_LAYER] = sleeves

	rebuild_obscured_flags()
	update_inv_gloves()
	apply_overlay(WRISTS_LAYER)
	apply_overlay(WRISTSLEEVE_LAYER)

/mob/living/carbon/human/update_inv_glasses()
	/*
	remove_overlay(GLASSES_LAYER)

	if(!get_bodypart(BODY_ZONE_HEAD)) //decapitated
		return

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_GLASSES]
		inv.update_icon()

	if(glasses)
		glasses.screen_loc = ui_glasses		//...draw the item in the inventory screen
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)			//if the inventory is open ...
				client.screen += glasses				//Either way, add the item to the HUD
		update_observer_view(glasses,1)
		if(!(head && (head.flags_inv & HIDEEYES)) && !(wear_mask && (wear_mask.flags_inv & HIDEEYES)))
			overlays_standing[GLASSES_LAYER] = glasses.build_worn_icon(default_layer = GLASSES_LAYER, default_icon_file = 'icons/mob/clothing/eyes.dmi')

		var/mutable_appearance/glasses_overlay = overlays_standing[GLASSES_LAYER]
		if(glasses_overlay)
			if(OFFSET_GLASSES in dna.species.offset_features)
				glasses_overlay.pixel_x += dna.species.offset_features[OFFSET_GLASSES][1]
				glasses_overlay.pixel_y += dna.species.offset_features[OFFSET_GLASSES][2]
			overlays_standing[GLASSES_LAYER] = glasses_overlay
	apply_overlay(GLASSES_LAYER)*/
	return


/mob/living/carbon/human/update_inv_ears()
	/*
	remove_overlay(MASK_LAYER)

	if(!get_bodypart(BODY_ZONE_HEAD)) //decapitated
		return

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_WEAR_MASK]
		inv.update_icon()

	if(ears)
		ears.screen_loc = ui_ears	//move the item to the appropriate screen loc
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)			//if the inventory is open
				client.screen += ears					//add it to the client's screen
		update_observer_view(ears,1)
		overlays_standing[MASK_LAYER] = ears.build_worn_icon(default_layer = MASK_LAYER, default_icon_file = 'icons/mob/clothing/ears.dmi')
		var/mutable_appearance/ears_overlay = overlays_standing[MASK_LAYER]
		if(OFFSET_EARS in dna.species.offset_features)
			ears_overlay.pixel_x += dna.species.offset_features[OFFSET_EARS][1]
			ears_overlay.pixel_y += dna.species.offset_features[OFFSET_EARS][2]
		overlays_standing[MASK_LAYER] = ears_overlay
	apply_overlay(MASK_LAYER)*/
	return


/// Draw order only. Footwear always stays in the SHOES_LAYER cache slot.
/mob/living/carbon/human/var/tmp/shoe_layer = SHOES_LAYER

/mob/living/carbon/human/update_inv_shoes()
	queue_icon_update(PENDING_UPDATE_INV_SHOES)

/mob/living/carbon/human/update_inv_shoes_real()
	remove_overlay(SHOES_LAYER)
	remove_overlay(SHOESLEEVE_LAYER)
	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_SHOES]
		inv.update_icon()

	var/obj/item/bodypart/taur/taur = get_taur_tail()
	var/icon/c_mask = taur?.clip_mask_legs || taur?.clip_mask

	if(shoes)
		shoes.screen_loc = rogueui_shoes					//move the item to the appropriate screen loc
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)			//if the inventory is open
				client.screen += shoes					//add it to client's screen
		update_observer_view(shoes,1)
	var/obj/item/clothing/decoration = get_talon_decoration()
	var/obj/item/clothing/shoes/visible_footwear = istype(decoration, /obj/item/clothing/shoes) ? decoration : null
	if(shoes && dna && !(DIGITIGRADE in dna.species.species_traits))
		visible_footwear = shoes
	if(visible_footwear && dna && dna.species.sexes)
		var/footindex = get_limbloss_index(LEG_RIGHT, LEG_LEFT)
		var/racecustom
		var/mutable_appearance/shoes_overlay
		racecustom = get_custom_clothing_id()
		if((gender == FEMALE && !dna.species.use_m) || dna.species.use_f)
			shoes_overlay = visible_footwear.build_worn_icon(default_layer = shoe_layer, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, sleeveindex = footindex, boobed_overlay = has_boobed_overlay(), clip_mask = c_mask)
		else
			shoes_overlay = visible_footwear.build_worn_icon(default_layer = shoe_layer, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, customi = racecustom, sleeveindex = footindex, clip_mask = c_mask)

		if(OFFSET_SHOES in dna.species.offset_features)
			shoes_overlay.pixel_x += dna.species.offset_features[OFFSET_SHOES][1]
			shoes_overlay.pixel_y += dna.species.offset_features[OFFSET_SHOES][2]
		var/datum/status_effect/tied_laces/laces
		if(visible_footwear == shoes)
			laces = has_status_effect(/datum/status_effect/tied_laces)
		if(laces)
			overlays_standing[SHOES_LAYER] = list(shoes_overlay, laces.get_overlay(shoe_layer))
		else
			overlays_standing[SHOES_LAYER] = shoes_overlay

		//add sleeve overlays, then offset
		var/list/sleeves = list()
		if(visible_footwear.sleeved && footindex > 0 && !should_hide_sleeves_for_layer(SHOESLEEVE_LAYER))
			sleeves = get_sleeves_layer(visible_footwear,footindex,SHOESLEEVE_LAYER)
		if(sleeves)
			for(var/mutable_appearance/S as anything in sleeves)
				if(OFFSET_SHOES in dna.species.offset_features)
					S.pixel_x += dna.species.offset_features[OFFSET_SHOES][1]
					S.pixel_y += dna.species.offset_features[OFFSET_SHOES][2]

			overlays_standing[SHOESLEEVE_LAYER] = sleeves
	else if(istype(decoration, /obj/item/clothing/neck/roguetown) && dna?.species?.sexes)
		overlays_standing[SHOES_LAYER] = build_talon_amulet_overlays(decoration)

	rebuild_obscured_flags()
	apply_overlay(SHOES_LAYER)
	apply_overlay(SHOESLEEVE_LAYER)

/mob/living/carbon/human/proc/update_talon_amulet_for_arm_change()
	var/obj/item/clothing/neck/roguetown/psicross/amulet = get_talon_decoration()
	if(istype(amulet) && amulet.uses_talon_wrist_sprite())
		update_inv_shoes()

/// Cache the decoration with the footwear overlays so removing it also clears its visible sprite.
/mob/living/carbon/human/proc/build_talon_amulet_overlays(obj/item/clothing/neck/roguetown/amulet)
	var/obj/item/clothing/neck/roguetown/psicross/cross = amulet
	var/on_wrist = istype(cross) && cross.uses_talon_wrist_sprite()
	if(istype(cross))
		cross.set_wrist_sprite(on_wrist)

	var/mutable_appearance/jewelry
	var/list/sleeves
	var/offset
	if(on_wrist)
		var/arms = get_limbloss_index(ARM_RIGHT, ARM_LEFT)
		if(arms == 1) // The limb index starts at one even when no limbs remain.
			return null
		var/female_sprite = ((gender == FEMALE && !dna.species.use_m) || dna.species.use_f) && icon_exists(amulet.mob_overlay_icon, "[amulet.icon_state]_f")
		var/wrist_state
		if(arms < 4)
			var/side = arms == 2 ? "r" : "l"
			wrist_state = "[side]_[amulet.icon_state]"
			if(female_sprite && icon_exists(amulet.mob_overlay_icon, "[wrist_state]_f"))
				wrist_state += "_f"
			if(!icon_exists(amulet.mob_overlay_icon, wrist_state))
				return null
		jewelry = amulet.build_worn_icon(default_layer = WRISTS_LAYER, override_state = wrist_state, female = female_sprite, sleeveindex = arms)
		jewelry.layer = -WRISTS_LAYER
		if(amulet.sleeved && !should_hide_sleeves_for_layer(WRISTSLEEVE_LAYER))
			sleeves = get_sleeves_layer(amulet, arms, WRISTSLEEVE_LAYER)
		offset = gender == MALE ? OFFSET_WRISTS : OFFSET_WRISTS_F
	else
		jewelry = amulet.build_worn_icon(default_layer = NECK_LAYER)
		offset = gender == MALE ? OFFSET_NECK : OFFSET_NECK_F

	var/list/appearance_parts = list(jewelry)
	if(length(sleeves))
		appearance_parts += sleeves
	var/list/position = dna.species.offset_features[offset]
	if(position)
		for(var/mutable_appearance/part as anything in appearance_parts)
			part.pixel_x += position[1]
			part.pixel_y += position[2]
	return appearance_parts

/mob/living/carbon/human/update_inv_s_store()
/*
	remove_overlay(BELT_LAYER)

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_S_STORE]
		inv.update_icon()

	if(s_store)
		s_store.screen_loc = ui_sstore1
		if(client && hud_used && hud_used.hud_shown)
			client.screen += s_store
		update_observer_view(s_store)
		var/t_state = s_store.item_state
		if(!t_state)
			t_state = s_store.icon_state
		overlays_standing[BELT_LAYER]	= mutable_appearance('icons/mob/clothing/belt_mirror.dmi', t_state, -BELT_LAYER)
		var/mutable_appearance/s_store_overlay = overlays_standing[BELT_LAYER]
		if(OFFSET_S_STORE in dna.species.offset_features)
			s_store_overlay.pixel_x += dna.species.offset_features[OFFSET_S_STORE][1]
			s_store_overlay.pixel_y += dna.species.offset_features[OFFSET_S_STORE][2]
		overlays_standing[BELT_LAYER] = s_store_overlay
	apply_overlay(BELT_LAYER)*/
	return

//HAIR OVERLAY
// NOTE Q2 2026 - REMOVE AND REPLACE WITH UPDATE_BODY EVENTUALLY
/mob/living/carbon/human/update_hair()
	rebuild_obscured_flags()
	update_body()

/mob/living/carbon/human/update_inv_head(hide_nonstandard = FALSE)
	update_inv_head_real(hide_nonstandard)

/mob/living/carbon/human/update_inv_head_real(hide_nonstandard = FALSE)
	defer_overlay_vision_updates()
	remove_overlay(HEAD_LAYER)

	if(!get_bodypart(BODY_ZONE_HEAD)) //Decapitated
		resume_overlay_vision_updates()
		return

	if(client && hud_used && hud_used.inv_slots[SLOT_HEAD])
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_HEAD]
		inv.update_icon()

	if(head)
		update_hud_head(head)
		overlays_standing[HEAD_LAYER] = head.build_worn_icon(default_layer = HEAD_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/head.dmi', female = FALSE)
		var/mutable_appearance/head_overlay = overlays_standing[HEAD_LAYER]
		if(head_overlay)
			var/hat_center_x = head_overlay.pixel_x
			var/hat_center_y = head_overlay.pixel_y
			var/list/head_offsets_by_dir = dna.species.offset_features[OFFSET_HEAD_BY_DIR]
			var/list/head_offset = head_offsets_by_dir ? head_offsets_by_dir[dir2text(dir)] : null
			if(head_offset)
				head_overlay.pixel_x += head_offset[1]
				head_overlay.pixel_y += head_offset[2]
			else if(gender == MALE)
				if(OFFSET_HEAD in dna.species.offset_features)
					head_overlay.pixel_x += dna.species.offset_features[OFFSET_HEAD][1]
					head_overlay.pixel_y += dna.species.offset_features[OFFSET_HEAD][2]
			else
				if(OFFSET_HEAD_F in dna.species.offset_features)
					head_overlay.pixel_x += dna.species.offset_features[OFFSET_HEAD_F][1]
					head_overlay.pixel_y += dna.species.offset_features[OFFSET_HEAD_F][2]
			overlays_standing[HEAD_LAYER] = head_overlay
			var/obj/item/clothing/head/worn_hat = head
			if(istype(worn_hat))
				var/list/layered_icons = worn_hat.build_layered_stored_icons(HEAD_LAYER, 'icons/roguetown/clothing/onmob/head.dmi')
				if(length(layered_icons))
					for(var/mutable_appearance/layered_icon as anything in layered_icons)
						layered_icon.pixel_x += head_overlay.pixel_x - hat_center_x
						layered_icon.pixel_y += head_overlay.pixel_y - hat_center_y
					overlays_standing[HEAD_LAYER] = list(head_overlay) + layered_icons
		apply_overlay(HEAD_LAYER)

	rebuild_obscured_flags()
	update_hair() //hoodies
	resume_overlay_vision_updates()

/mob/living/carbon/human/update_inv_belt(hide_experimental = FALSE)
	queue_icon_update(PENDING_UPDATE_INV_BELT)

/mob/living/carbon/human/update_inv_belt_real(hide_experimental = FALSE, datum/controller/subsystem/processing/iconupdates/metrics)
	var/stage_start
	if(metrics)
		stage_start = TICK_USAGE_REAL
	remove_overlay(BELT_LAYER)
	remove_overlay(BELT_BEHIND_LAYER)

	var/list/standing_front = list()
	var/list/standing_behind = list()

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_BELT]
		inv.update_icon()
		inv = hud_used.inv_slots[SLOT_BELT_R]
		inv.update_icon()
		inv = hud_used.inv_slots[SLOT_BELT_L]
		inv.update_icon()

	if(metrics)
		metrics.belt_setup_ms = TICK_USAGE_TO_MS(stage_start)
		stage_start = TICK_USAGE_REAL
	if(beltr)
		beltr.screen_loc = ui_worn_position(beltr, rogueui_beltr)
		if(client && hud_used && hud_used.hud_shown)
			client.screen += beltr
		update_observer_view(beltr)
		if(!(cloak && (cloak.flags_inv & HIDEBELT)))
			var/mutable_appearance/onbelt_overlay
			var/mutable_appearance/onbelt_behind
			if(beltr.experimental_onhip && !hide_experimental)
				var/list/prop
				if(beltr.force_reupdate_inhand)
					prop = beltr?.onprop?["onbelt"]
					if(!prop)
						prop = beltr.getonmobprop("onbelt")
						LAZYSET(beltr.onprop, "onbelt", prop)
				else
					prop = beltr.getonmobprop("onbelt")
				if(prop)
					onbelt_overlay = mutable_appearance(beltr.getmoboverlay("onbelt",prop,mirrored=FALSE), layer=-BELT_LAYER)
					onbelt_behind = mutable_appearance(beltr.getmoboverlay("onbelt",prop,behind=TRUE,mirrored=FALSE), layer=-BELT_BEHIND_LAYER)
					onbelt_overlay = center_image(onbelt_overlay, beltr.inhand_x_dimension, beltr.inhand_y_dimension)
					onbelt_behind = center_image(onbelt_behind, beltr.inhand_x_dimension, beltr.inhand_y_dimension)
					if(beltr.icon_y_offset)
						onbelt_behind.pixel_y += beltr.icon_y_offset
						onbelt_overlay.pixel_y += beltr.icon_y_offset
					if(beltr.icon_x_offset)
						onbelt_overlay.pixel_x += beltr.icon_x_offset
						onbelt_behind.pixel_x += beltr.icon_x_offset
					if(ishuman(src))
						var/mob/living/carbon/human/H = src
						if(H.dna && H.dna.species)
							if(gender == MALE)
								if(OFFSET_BELT in H.dna.species.offset_features)
									onbelt_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BELT][1]
									onbelt_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BELT][2]
									onbelt_behind.pixel_x += H.dna.species.offset_features[OFFSET_BELT][1]
									onbelt_behind.pixel_y += H.dna.species.offset_features[OFFSET_BELT][2]
							else
								if(OFFSET_BELT_F in H.dna.species.offset_features)
									onbelt_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BELT_F][1]
									onbelt_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BELT_F][2]
									onbelt_behind.pixel_x += H.dna.species.offset_features[OFFSET_BELT_F][1]
									onbelt_behind.pixel_y += H.dna.species.offset_features[OFFSET_BELT_F][2]
					standing_front += onbelt_overlay
					standing_behind += onbelt_behind
			else
				onbelt_overlay = beltr.build_worn_icon(default_layer = BELT_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/belt_r.dmi')
				if(onbelt_overlay)
					if(gender == MALE)
						if(OFFSET_BELT in dna.species.offset_features)
							onbelt_overlay.pixel_x += dna.species.offset_features[OFFSET_BELT][1]
							onbelt_overlay.pixel_y += dna.species.offset_features[OFFSET_BELT][2]
					else
						if(OFFSET_BELT_F in dna.species.offset_features)
							onbelt_overlay.pixel_x += dna.species.offset_features[OFFSET_BELT_F][1]
							onbelt_overlay.pixel_y += dna.species.offset_features[OFFSET_BELT_F][2]
				standing_front += onbelt_overlay

	if(metrics)
		metrics.hip_right_ms = TICK_USAGE_TO_MS(stage_start)
		stage_start = TICK_USAGE_REAL
	if(beltl)
		beltl.screen_loc = ui_worn_position(beltl, rogueui_beltl)
		if(client && hud_used && hud_used.hud_shown)
			client.screen += beltl
		update_observer_view(beltl)
		if(!(cloak && (cloak.flags_inv & HIDEBELT)))
			var/mutable_appearance/onbelt_overlay
			var/mutable_appearance/onbelt_behind
			if(beltl.experimental_onhip && !hide_experimental)
				var/list/prop
				if(beltl.force_reupdate_inhand)
					prop = beltl.onprop?["onbelt"]
					if(!prop)
						prop = beltl.getonmobprop("onbelt")
						LAZYSET(beltl.onprop, "onbelt", prop)
				else
					prop = beltl.getonmobprop("onbelt")
				if(prop)
					onbelt_overlay = mutable_appearance(beltl.getmoboverlay("onbelt",prop,mirrored=TRUE), layer=-BELT_LAYER)
					onbelt_behind = mutable_appearance(beltl.getmoboverlay("onbelt",prop,behind=TRUE,mirrored=TRUE), layer=-BELT_BEHIND_LAYER)
					onbelt_overlay = center_image(onbelt_overlay, beltl.inhand_x_dimension, beltl.inhand_y_dimension)
					onbelt_behind = center_image(onbelt_behind, beltl.inhand_x_dimension, beltl.inhand_y_dimension)
					if(beltl.icon_y_offset)
						onbelt_behind.pixel_y += beltl.icon_y_offset
						onbelt_overlay.pixel_y += beltl.icon_y_offset
					if(beltl.icon_x_offset)
						onbelt_overlay.pixel_x += beltl.icon_x_offset
						onbelt_behind.pixel_x += beltl.icon_x_offset
					if(ishuman(src))
						var/mob/living/carbon/human/H = src
						if(H.dna && H.dna.species)
							if(gender == MALE)
								if(OFFSET_BELT in H.dna.species.offset_features)
									onbelt_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BELT][1]
									onbelt_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BELT][2]
									onbelt_behind.pixel_x += H.dna.species.offset_features[OFFSET_BELT][1]
									onbelt_behind.pixel_y += H.dna.species.offset_features[OFFSET_BELT][2]
							else
								if(OFFSET_BELT_F in H.dna.species.offset_features)
									onbelt_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BELT_F][1]
									onbelt_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BELT_F][2]
									onbelt_behind.pixel_x += H.dna.species.offset_features[OFFSET_BELT_F][1]
									onbelt_behind.pixel_y += H.dna.species.offset_features[OFFSET_BELT_F][2]
					standing_front += onbelt_overlay
					standing_behind += onbelt_behind
			else
				onbelt_overlay = beltl.build_worn_icon(default_layer = BELT_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/belt_l.dmi')
				if(onbelt_overlay)
					if(gender == MALE)
						if(OFFSET_BELT in dna.species.offset_features)
							onbelt_overlay.pixel_x += dna.species.offset_features[OFFSET_BELT][1]
							onbelt_overlay.pixel_y += dna.species.offset_features[OFFSET_BELT][2]
					else
						if(OFFSET_BELT_F in dna.species.offset_features)
							onbelt_overlay.pixel_x += dna.species.offset_features[OFFSET_BELT_F][1]
							onbelt_overlay.pixel_y += dna.species.offset_features[OFFSET_BELT_F][2]
				standing_front += onbelt_overlay

	if(metrics)
		metrics.hip_left_ms = TICK_USAGE_TO_MS(stage_start)
		stage_start = TICK_USAGE_REAL
	if(belt)
		belt.screen_loc = rogueui_belt
		if(client && hud_used && hud_used.hud_shown)
			client.screen += belt
		update_observer_view(belt)
		if(!(cloak && (cloak.flags_inv & HIDEBELT)))
			if(dna && dna.species.sexes)
				var/racecustom
				var/mutable_appearance/mbeltoverlay
				racecustom = get_custom_clothing_id()
				if((gender == FEMALE && !dna.species.use_m) || dna.species.use_f)
					mbeltoverlay = belt.build_worn_icon(default_layer = BELT_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/belts.dmi', female = TRUE, customi = racecustom, boobed_overlay = has_boobed_overlay())
				else
					mbeltoverlay = belt.build_worn_icon(default_layer = BELT_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/belts.dmi', female = FALSE, customi = racecustom)
				if(mbeltoverlay && !racecustom)
					if(gender == MALE)
						if(OFFSET_BELT in dna.species.offset_features)
							mbeltoverlay.pixel_x += dna.species.offset_features[OFFSET_BELT][1]
							mbeltoverlay.pixel_y += dna.species.offset_features[OFFSET_BELT][2]
					else
						if(OFFSET_BELT_F in dna.species.offset_features)
							mbeltoverlay.pixel_x += dna.species.offset_features[OFFSET_BELT_F][1]
							mbeltoverlay.pixel_y += dna.species.offset_features[OFFSET_BELT_F][2]
					if(has_hiked_hem())
						mbeltoverlay.pixel_y += 2 //the belt sits on the underwear rows; ride above them while the hem is held up
				standing_front += mbeltoverlay
				if(istype(belt, /obj/item/storage/belt/rogue)) // check if belt has dildo attached
					var/obj/item/storage/belt/rogue/belt_with_dildo = belt
					if(istype(belt_with_dildo.attached_toy, /obj/item/dildo)) // draw dildo in correct position
						var/mutable_appearance/mbeltoverlaydildo = mutable_appearance('modular/icons/obj/lewd/dildo.dmi', "dildo_belt_[belt_with_dildo.attached_toy.dildo_size]", layer = -ABOVE_BODY_FRONT_LAYER)
						mbeltoverlaydildo.color = belt_with_dildo.attached_toy.color // get material color
						mbeltoverlaydildo.pixel_x = mbeltoverlay.pixel_x
						mbeltoverlaydildo.pixel_y = mbeltoverlay.pixel_y
						standing_front += mbeltoverlaydildo

	if(metrics)
		metrics.belt_item_ms = TICK_USAGE_TO_MS(stage_start)
		stage_start = TICK_USAGE_REAL
	var/obj/item/bodypart/taur/equine/horse = get_taur_tail()
	if(istype(horse))
		horse.occlude_north_clothing(standing_front)
		horse.occlude_north_clothing(standing_behind)

	var/mutable_appearance/chastity_overlay = chastity_attached_toy_overlay()
	if(chastity_overlay)
		standing_front += chastity_overlay

	overlays_standing[BELT_LAYER] = standing_front
	overlays_standing[BELT_BEHIND_LAYER] = standing_behind

	rebuild_obscured_flags()
	apply_overlay(BELT_LAYER)
	apply_overlay(BELT_BEHIND_LAYER)
	if(metrics)
		metrics.belt_finish_ms = TICK_USAGE_TO_MS(stage_start)

/mob/living/carbon/human/update_inv_wear_suit()
	rebuild_obscured_flags()
	update_body()
	return
/*
	remove_overlay(ARMOR_LAYER)

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_ARMOR]
		inv.update_icon()

	if(istype(wear_armor, /obj/item/clothing/suit))
		wear_armor.screen_loc = rogueui_armor
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)
				client.screen += wear_armor
		update_observer_view(wear_armor,1)
		overlays_standing[ARMOR_LAYER] = wear_armor.build_worn_icon(default_layer = ARMOR_LAYER, default_icon_file = 'icons/mob/clothing/suit.dmi')
		var/mutable_appearance/suit_overlay = overlays_standing[ARMOR_LAYER]
		if(OFFSET_SUIT in dna.species.offset_features)
			suit_overlay.pixel_x += dna.species.offset_features[OFFSET_SUIT][1]
			suit_overlay.pixel_y += dna.species.offset_features[OFFSET_SUIT][2]
		overlays_standing[ARMOR_LAYER] = suit_overlay
	update_hair()

	apply_overlay(ARMOR_LAYER)
*/

/mob/living/carbon/human/update_inv_pockets()
	return/*
	if(client && hud_used)
		var/atom/movable/screen/inventory/inv

		inv = hud_used.inv_slots[SLOT_L_STORE]
		inv.update_icon()

		inv = hud_used.inv_slots[SLOT_R_STORE]
		inv.update_icon()

		if(l_store)
			l_store.screen_loc = ui_storage1
			if(hud_used.hud_shown)
				client.screen += l_store
			update_observer_view(l_store)

		if(r_store)
			r_store.screen_loc = ui_storage2
			if(hud_used.hud_shown)
				client.screen += r_store
			update_observer_view(r_store)*/


/mob/living/carbon/human/build_worn_mask_overlay()
	var/mutable_appearance/mask_overlay = ..()
	if(!mask_overlay)
		return
	var/list/mask_offset = dna.species.offset_features[gender == MALE ? OFFSET_FACEMASK : OFFSET_FACEMASK_F]
	if(mask_offset)
		mask_overlay.pixel_x += mask_offset[1]
		mask_overlay.pixel_y += mask_offset[2]
	return mask_overlay

/mob/living/carbon/human/update_inv_wear_mask()
	defer_overlay_vision_updates()
	..()
	rebuild_obscured_flags() // Also clear flags when taking the mask off.
	resume_overlay_vision_updates()
	update_body()

/mob/living/carbon/human/update_inv_back(hide_experimental = FALSE)
	queue_icon_update(PENDING_UPDATE_INV_BACK)

/mob/living/carbon/human/update_inv_back_real(hide_experimental = FALSE)
	remove_overlay(BACK_LAYER)
	remove_overlay(BACK_BEHIND_LAYER)
	remove_overlay(UNDER_CLOAK_LAYER)
	var/list/overcloaks = list()
	var/list/undercloaks = list()
	var/list/backbehind = list()
	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_BACK_R]
		inv?.update_icon()
		inv = hud_used.inv_slots[SLOT_BACK_L]
		inv?.update_icon()
	if(backr)
		if(backr.alternate_worn_layer == CLOAK_BEHIND_LAYER)
			update_inv_cloak()
		else
			var/mutable_appearance/back_overlay
			var/mutable_appearance/behindback_overlay
			update_hud_backr(backr)
			if(backr.experimental_onback && !hide_experimental)
				var/list/prop
				if(backr.force_reupdate_inhand)
					prop = backr.onprop?["onback"]
					if(!prop)
						prop = backr.getonmobprop("onback")
						LAZYSET(backr.onprop, "onback", prop)
				else
					prop = backr.getonmobprop("onback")
				if(prop)
					back_overlay = mutable_appearance(backr.getmoboverlay("onback",prop,mirrored=FALSE), layer=-BACK_LAYER)
					behindback_overlay = mutable_appearance(backr.getmoboverlay("onback",prop,behind=TRUE,mirrored=FALSE), layer=-BACK_BEHIND_LAYER)
					back_overlay = center_image(back_overlay, backr.inhand_x_dimension, backr.inhand_y_dimension)
					behindback_overlay = center_image(behindback_overlay, backr.inhand_x_dimension, backr.inhand_y_dimension)
					if(ishuman(src))
						var/mob/living/carbon/human/H = src
						if(H.dna && H.dna.species)
							if(gender == MALE)
								if(OFFSET_BACK in H.dna.species.offset_features)
									back_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK][1]
									back_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK][2]
									behindback_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK][1]
									behindback_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK][2]
							else
								if(OFFSET_BACK_F in H.dna.species.offset_features)
									back_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK_F][1]
									back_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK_F][2]
									behindback_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK_F][1]
									behindback_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK_F][2]
					overcloaks += back_overlay
					backbehind += behindback_overlay
			else
				back_overlay = backr.build_worn_icon(default_layer = BACK_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/back_r.dmi')
				if(gender == MALE)
					if(OFFSET_BACK in dna.species.offset_features)
						back_overlay.pixel_x += dna.species.offset_features[OFFSET_BACK][1]
						back_overlay.pixel_y += dna.species.offset_features[OFFSET_BACK][2]
				else
					if(OFFSET_BACK_F in dna.species.offset_features)
						back_overlay.pixel_x += dna.species.offset_features[OFFSET_BACK_F][1]
						back_overlay.pixel_y += dna.species.offset_features[OFFSET_BACK_F][2]
				if(backr.alternate_worn_layer == UNDER_CLOAK_LAYER)
					undercloaks += back_overlay
				else
					overcloaks += back_overlay

	if(backl)
		if(backl.alternate_worn_layer == CLOAK_BEHIND_LAYER)
			update_inv_cloak()
		else
			update_hud_backl(backl)
			var/mutable_appearance/back_overlay
			var/mutable_appearance/behindback_overlay
			if(backl.experimental_onback && !hide_experimental)
				var/list/prop
				if(backl.force_reupdate_inhand)
					prop = backl.onprop?["onback"]
					if(!prop)
						prop = backl.getonmobprop("onback")
						LAZYSET(backl.onprop, "onback", backl.getonmobprop("onback"))
				else
					prop = backl.getonmobprop("onback")
				if(prop)
					back_overlay = mutable_appearance(backl.getmoboverlay("onback",prop,mirrored=TRUE), layer=-BACK_LAYER)
					behindback_overlay = mutable_appearance(backl.getmoboverlay("onback",prop,behind=TRUE,mirrored=TRUE), layer=-BACK_BEHIND_LAYER)
					back_overlay = center_image(back_overlay, backl.inhand_x_dimension, backl.inhand_y_dimension)
					behindback_overlay = center_image(behindback_overlay, backl.inhand_x_dimension, backl.inhand_y_dimension)
					if(ishuman(src))
						var/mob/living/carbon/human/H = src
						if(H.dna && H.dna.species)
							if(gender == MALE)
								if(OFFSET_BACK in H.dna.species.offset_features)
									back_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK][1]
									back_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK][2]
									behindback_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK][1]
									behindback_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK][2]
							else
								if(OFFSET_BACK_F in H.dna.species.offset_features)
									back_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK_F][1]
									back_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK_F][2]
									behindback_overlay.pixel_x += H.dna.species.offset_features[OFFSET_BACK_F][1]
									behindback_overlay.pixel_y += H.dna.species.offset_features[OFFSET_BACK_F][2]
					overcloaks += back_overlay
					backbehind += behindback_overlay
			else
				back_overlay = backl.build_worn_icon(default_layer = BACK_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/back_l.dmi')
				if(gender == MALE)
					if(OFFSET_BACK in dna.species.offset_features)
						back_overlay.pixel_x += dna.species.offset_features[OFFSET_BACK][1]
						back_overlay.pixel_y += dna.species.offset_features[OFFSET_BACK][2]
				else
					if(OFFSET_BACK_F in dna.species.offset_features)
						back_overlay.pixel_x += dna.species.offset_features[OFFSET_BACK_F][1]
						back_overlay.pixel_y += dna.species.offset_features[OFFSET_BACK_F][2]
				if(backl.alternate_worn_layer == UNDER_CLOAK_LAYER)
					undercloaks += back_overlay
				else
					overcloaks += back_overlay

	if(overcloaks.len)
		overlays_standing[BACK_LAYER] = overcloaks
	if(backbehind.len)
		overlays_standing[BACK_BEHIND_LAYER] = backbehind
	if(undercloaks.len)
		overlays_standing[UNDER_CLOAK_LAYER] = undercloaks

	var/obj/item/bodypart/taur/taur_back = get_taur_tail()
	if(taur_back?.taur_clothing_category && (istype(backr, /obj/item/storage) || istype(backl, /obj/item/storage)))
		var/mutable_appearance/saddlebag_ov = mutable_appearance(taur_back.taur_clothing_icon, "saddlebag_[taur_back.taur_clothing_category]", -BACK_LAYER)
		saddlebag_ov.pixel_x = taur_back.offset_x
		overcloaks += saddlebag_ov
		overlays_standing[BACK_LAYER] = overcloaks

	if((taur_back?.taur_clothing_category in list("s", "h")) && (istype(backr, /obj/item/natural/saddle) || istype(backl, /obj/item/natural/saddle)))
		// Keep the saddle below hair and saddlebags, but above worn clothing.
		var/mutable_appearance/saddle_ov = mutable_appearance(taur_back.taur_clothing_icon, "saddle_[taur_back.taur_clothing_category]", -(HAIR_LAYER + 0.1))
		saddle_ov.pixel_x = taur_back.offset_x
		overcloaks += saddle_ov
		overlays_standing[BACK_LAYER] = overcloaks

	rebuild_obscured_flags()
	apply_overlay(BACK_LAYER)
	apply_overlay(BACK_BEHIND_LAYER)
	apply_overlay(UNDER_CLOAK_LAYER)

/mob/living/carbon/human/update_inv_cloak()
	queue_icon_update(PENDING_UPDATE_INV_CLOAK)

/mob/living/carbon/human/update_inv_cloak_real(datum/cloak_render_times/times)
	var/stage_start
	if(times)
		stage_start = TICK_USAGE_REAL
	remove_overlay(CLOAK_LAYER)
	remove_overlay(CLOAK_BEHIND_LAYER)
	remove_overlay(TABARD_LAYER)
	remove_overlay(UNDER_ARMOR_CACHE_INDEX)
	if(times)
		times.removal = TICK_USAGE_TO_MS(stage_start)
		stage_start = TICK_USAGE_REAL

	var/obj/item/bodypart/taur/taur = get_taur_tail()
	var/icon/c_mask = taur?.clip_mask
	var/obj/item/clothing/cloak/worn_cloak = istype(cloak, /obj/item/clothing/cloak) ? cloak : null
	var/draped_over_taur = taur && worn_cloak?.wear_over_taur
	var/icon/worn_cloak_mask = draped_over_taur ? null : c_mask
	var/obj/item/bodypart/taur/equine/horse
	if(istype(taur, /obj/item/bodypart/taur/equine))
		horse = taur

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_CLOAK]
		inv.update_icon()

	var/list/cloaklays = list()

	if(cloak)
		cloak.screen_loc = rogueui_cloak					//move the item to the appropriate screen loc
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)			//if the inventory is open
				client.screen += cloak					//add it to client's screen
		update_observer_view(cloak,1)
		if(times)
			times.setup = TICK_USAGE_TO_MS(stage_start)
			stage_start = TICK_USAGE_REAL
		if(dna && dna.species.sexes)
			var/racecustom
			var/mutable_appearance/cloak_overlay
			racecustom = get_custom_clothing_id()
			if(gender == FEMALE && !dna.species.use_m)
				cloak_overlay = cloak.build_worn_icon(default_layer = CLOAK_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, boobed_overlay = has_boobed_overlay(), clip_mask = worn_cloak_mask)
			else
				if(dna.species.use_f)
					cloak_overlay = cloak.build_worn_icon(default_layer = CLOAK_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, boobed_overlay = has_boobed_overlay(), clip_mask = worn_cloak_mask)
				else
					cloak_overlay = cloak.build_worn_icon(default_layer = CLOAK_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, customi = racecustom, clip_mask = worn_cloak_mask)

			if(gender == MALE)
				if(OFFSET_CLOAK in dna.species.offset_features)
					cloak_overlay.pixel_x += dna.species.offset_features[OFFSET_CLOAK][1]
					cloak_overlay.pixel_y += dna.species.offset_features[OFFSET_CLOAK][2]
			else
				if(OFFSET_CLOAK_F in dna.species.offset_features)
					cloak_overlay.pixel_x += dna.species.offset_features[OFFSET_CLOAK_F][1]
					cloak_overlay.pixel_y += dna.species.offset_features[OFFSET_CLOAK_F][2]
			if(horse && !draped_over_taur)
				var/list/humanoid_cloak = list(cloak_overlay)
				horse.occlude_north_clothing(humanoid_cloak)
				cloak_overlay = humanoid_cloak[1]
			if(cloak.alternate_worn_layer == TABARD_LAYER)
				var/mutable_appearance/taur_tabard_ov = taur?.get_barding_overlay(cloak, TABARD_LAYER)
				if(taur_tabard_ov)
					overlays_standing[TABARD_LAYER] = list(cloak_overlay, taur_tabard_ov)
				else
					overlays_standing[TABARD_LAYER] = cloak_overlay
			if(cloak.alternate_worn_layer == UNDER_ARMOR_LAYER)
				// Keep the wide cloth below both the shirt padding and armor.
				var/mutable_appearance/tucked_barding = taur?.get_barding_overlay(cloak, SHIRT_LAYER + 0.1)
				overlays_standing[UNDER_ARMOR_CACHE_INDEX] = tucked_barding ? list(cloak_overlay, tucked_barding) : cloak_overlay
			if(cloak.alternate_worn_layer == CLOAK_BEHIND_LAYER)
				overlays_standing[CLOAK_BEHIND_LAYER] = cloak_overlay
			if(!cloak.alternate_worn_layer)
				cloaklays += cloak_overlay
			if(draped_over_taur && cloak.alternate_worn_layer != TABARD_LAYER)
				var/mutable_appearance/draped_cloth = taur.get_barding_overlay(cloak, TABARD_LAYER)
				if(draped_cloth)
					overlays_standing[TABARD_LAYER] = draped_cloth

			if(times)
				times.garment = TICK_USAGE_TO_MS(stage_start)
				stage_start = TICK_USAGE_REAL
			//add sleeve overlays, then offset
			var/list/cloaksleeves = list()
			if(cloak.sleeved)
				var/sleeve_layer = (taur && cloak.alternate_worn_layer == UNDER_ARMOR_LAYER) ? UNDER_ARMOR_LAYER : CLOAK_LAYER
				cloaksleeves = get_sleeves_layer(cloak, 0, sleeve_layer)

			if(length(cloaksleeves))
				for(var/mutable_appearance/S as anything in cloaksleeves)
					if(gender == MALE)
						if(OFFSET_SHIRT in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_CLOAK][1]
							S.pixel_y += dna.species.offset_features[OFFSET_CLOAK][2]
					else
						if(OFFSET_SHIRT_F in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_CLOAK_F][1]
							S.pixel_y += dna.species.offset_features[OFFSET_CLOAK_F][2]
				if(horse && !draped_over_taur)
					horse.occlude_north_clothing(cloaksleeves)
				cloaklays += cloaksleeves
			if(times)
				times.sleeves = TICK_USAGE_TO_MS(stage_start)
	else if(times)
		times.setup = TICK_USAGE_TO_MS(stage_start)
	if(backr && backr.alternate_worn_layer == CLOAK_BEHIND_LAYER)
		if(times)
			stage_start = TICK_USAGE_REAL
		update_hud_backr(backr)
		if(dna && dna.species.sexes)
			var/racecustom
			var/mutable_appearance/cloak_overlay
			racecustom = get_custom_clothing_id()
			if(gender == FEMALE && !dna.species.use_m)
				cloak_overlay = backr.build_worn_icon(default_layer = CLOAK_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, boobed_overlay = has_boobed_overlay(), clip_mask = c_mask)
			else
				if(dna.species.use_f)
					cloak_overlay = backr.build_worn_icon(default_layer = CLOAK_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, boobed_overlay = has_boobed_overlay(), clip_mask = c_mask)
				else
					cloak_overlay = backr.build_worn_icon(default_layer = CLOAK_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, customi = racecustom, clip_mask = c_mask)

			if(gender == MALE)
				if(OFFSET_CLOAK in dna.species.offset_features)
					cloak_overlay.pixel_x += dna.species.offset_features[OFFSET_CLOAK][1]
					cloak_overlay.pixel_y += dna.species.offset_features[OFFSET_CLOAK][2]
			else
				if(OFFSET_CLOAK_F in dna.species.offset_features)
					cloak_overlay.pixel_x += dna.species.offset_features[OFFSET_CLOAK_F][1]
					cloak_overlay.pixel_y += dna.species.offset_features[OFFSET_CLOAK_F][2]
			if(backr.alternate_worn_layer == TABARD_LAYER)
				overlays_standing[TABARD_LAYER] = cloak_overlay
			if(backr.alternate_worn_layer == CLOAK_BEHIND_LAYER)
				overlays_standing[CLOAK_BEHIND_LAYER] = cloak_overlay
			if(!backr.alternate_worn_layer)
				cloaklays += cloak_overlay

			//add sleeve overlays, then offset
			var/list/cloaksleeves = list()
			if(backr.sleeved)
				cloaksleeves = get_sleeves_layer(backr,0,CLOAK_LAYER)

			if(length(cloaksleeves))
				for(var/mutable_appearance/S as anything in cloaksleeves)
					if(gender == MALE)
						if(OFFSET_SHIRT in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_CLOAK][1]
							S.pixel_y += dna.species.offset_features[OFFSET_CLOAK][2]
					else
						if(OFFSET_SHIRT_F in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_CLOAK_F][1]
							S.pixel_y += dna.species.offset_features[OFFSET_CLOAK_F][2]
				if(horse)
					horse.occlude_north_clothing(cloaksleeves)
				cloaklays += cloaksleeves
		if(times)
			times.back_item = TICK_USAGE_TO_MS(stage_start)

	if(times)
		stage_start = TICK_USAGE_REAL
	overlays_standing[CLOAK_LAYER] = cloaklays
	rebuild_obscured_flags()
	update_inv_armor() //fixboob
	if(times)
		times.visibility = TICK_USAGE_TO_MS(stage_start)
		stage_start = TICK_USAGE_REAL
	apply_overlay(TABARD_LAYER)
	apply_overlay(CLOAK_BEHIND_LAYER)
	apply_overlay(UNDER_ARMOR_CACHE_INDEX)
	apply_overlay(CLOAK_LAYER)
	if(times)
		times.application = TICK_USAGE_TO_MS(stage_start)

/mob/living/carbon/human/update_inv_shirt()
	queue_icon_update(PENDING_UPDATE_INV_SHIRT)

/mob/living/carbon/human/update_inv_shirt_real(datum/clothing_render_times/times, defer_body = FALSE)
	var/stage_start
	if(times)
		stage_start = TICK_USAGE_REAL
	remove_overlay(SHIRT_LAYER)
	remove_overlay(SHIRTSLEEVE_LAYER)
	if(times)
		times.overlays = TICK_USAGE_TO_MS(stage_start)

	var/obj/item/bodypart/taur/taur = get_taur_tail()
	var/draped_over_taur = taur?.clip_mask && taur.can_drape_garments && wear_shirt?.taur_garment_draped
	var/icon/c_mask = draped_over_taur ? null : (taur?.clip_mask)
	var/obj/item/bodypart/taur/equine/horse
	if(istype(taur, /obj/item/bodypart/taur/equine))
		horse = taur

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_SHIRT]
		inv.update_icon()

	if(wear_shirt)
		wear_shirt.screen_loc = rogueui_shirt					//move the item to the appropriate screen loc
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)			//if the inventory is open
				client.screen += wear_shirt					//add it to client's screen
		update_observer_view(wear_shirt,1)
		if(dna && dna.species.sexes)
			if(times)
				stage_start = TICK_USAGE_REAL
			var/mutable_appearance/shirt_overlay
			var/armsindex = get_limbloss_index(ARM_RIGHT, ARM_LEFT)
			var/racecustom
			racecustom = get_custom_clothing_id()
			if(dna.species.use_f || (gender == FEMALE && !dna.species.use_m))
				shirt_overlay = wear_shirt.build_worn_icon(default_layer = SHIRT_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, sleeveindex = armsindex, boobed_overlay = has_boobed_overlay(), clip_mask = c_mask)
			else
				shirt_overlay = wear_shirt.build_worn_icon(default_layer = SHIRT_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, customi = racecustom, sleeveindex = armsindex, clip_mask = c_mask)

			if(gender == MALE)
				if(OFFSET_SHIRT in dna.species.offset_features)
					shirt_overlay.pixel_x += dna.species.offset_features[OFFSET_SHIRT][1]
					shirt_overlay.pixel_y += dna.species.offset_features[OFFSET_SHIRT][2]
			else
				if(OFFSET_SHIRT_F in dna.species.offset_features)
					shirt_overlay.pixel_x += dna.species.offset_features[OFFSET_SHIRT_F][1]
					shirt_overlay.pixel_y += dna.species.offset_features[OFFSET_SHIRT_F][2]
			if(horse && !draped_over_taur)
				var/list/human_clothing = list(shirt_overlay)
				horse.occlude_north_clothing(human_clothing)
				shirt_overlay = human_clothing[1]
			// Taur barding overlay for shirt slot
			if(taur?.taur_clothing_category)
				var/mutable_appearance/taur_ov = taur.get_barding_overlay(wear_shirt, SHIRT_LAYER)
				if(taur_ov)
					var/list/all_shirt = list(shirt_overlay, taur_ov)
					// Colorable tasset overlays for heavy armor
					if(wear_shirt.armor_class == ARMOR_CLASS_HEAVY && taur.has_barding_tassets)
						var/mutable_appearance/tasset1_ov = mutable_appearance(taur.taur_clothing_icon, taur.get_tasset_state(1), -SHIRT_LAYER)
						tasset1_ov.pixel_x = taur.offset_x
						tasset1_ov.appearance_flags = RESET_COLOR
						if(taur.tasset1_color)
							tasset1_ov.color = taur.tasset1_color
						all_shirt += tasset1_ov
						var/mutable_appearance/tasset2_ov = mutable_appearance(taur.taur_clothing_icon, taur.get_tasset_state(2), -SHIRT_LAYER)
						tasset2_ov.pixel_x = taur.offset_x
						tasset2_ov.appearance_flags = RESET_COLOR
						if(taur.tasset2_color)
							tasset2_ov.color = taur.tasset2_color
						all_shirt += tasset2_ov
					overlays_standing[SHIRT_LAYER] = all_shirt
				else
					overlays_standing[SHIRT_LAYER] = shirt_overlay
			else
				overlays_standing[SHIRT_LAYER] = shirt_overlay

			if(times)
				times.garment = TICK_USAGE_TO_MS(stage_start)
				stage_start = TICK_USAGE_REAL
			//add sleeve overlays, then offset
			var/list/sleeves = list()
			if(wear_shirt.sleeved && armsindex > 0 && !should_hide_sleeves_for_layer(SHIRTSLEEVE_LAYER))
				sleeves = get_sleeves_layer(wear_shirt,armsindex,SHIRTSLEEVE_LAYER)

			if(sleeves)
				for(var/mutable_appearance/S as anything in sleeves)
					if(gender == MALE)
						if(OFFSET_SHIRT in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_SHIRT][1]
							S.pixel_y += dna.species.offset_features[OFFSET_SHIRT][2]
					else
						if(OFFSET_SHIRT_F in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_SHIRT_F][1]
							S.pixel_y += dna.species.offset_features[OFFSET_SHIRT_F][2]
				horse?.occlude_north_clothing(sleeves)
				overlays_standing[SHIRTSLEEVE_LAYER] = sleeves

			if(times)
				times.sleeves = TICK_USAGE_TO_MS(stage_start)

	if(times)
		stage_start = TICK_USAGE_REAL
	rebuild_obscured_flags()
	if(times)
		times.visibility = TICK_USAGE_TO_MS(stage_start)
	if(!defer_body)
		if(times)
			stage_start = TICK_USAGE_REAL
		update_body()
		if(times)
			times.body = TICK_USAGE_TO_MS(stage_start)
	// Note: wrists will update gloves in its own update

	if(times)
		stage_start = TICK_USAGE_REAL
	apply_overlay(SHIRT_LAYER)
	apply_overlay(SHIRTSLEEVE_LAYER)
	if(times)
		times.overlays += TICK_USAGE_TO_MS(stage_start)

/mob/living/carbon/human/update_inv_armor()
	queue_icon_update(PENDING_UPDATE_INV_ARMOR)

/mob/living/carbon/human/update_inv_armor_real(datum/clothing_render_times/times, shirt_pending = FALSE, defer_body = FALSE)
	var/stage_start
	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_ARMOR]
		inv?.update_icon()

	// Snowflake check to stop species with custom body sprites of losing their armor when it's handled by the skin armor they wear.
	if(dna.species.custom_base_icon)
		return
	if(times)
		stage_start = TICK_USAGE_REAL
	remove_overlay(ARMOR_LAYER)
	remove_overlay(ARMORSLEEVE_LAYER)
	if(times)
		times.overlays = TICK_USAGE_TO_MS(stage_start)

	var/obj/item/bodypart/taur/taur = get_taur_tail()
	var/draped_over_taur = taur?.clip_mask && taur.can_drape_garments && wear_armor?.taur_garment_draped
	var/icon/c_mask = draped_over_taur ? null : (taur?.clip_mask)
	var/obj/item/bodypart/taur/equine/horse
	if(istype(taur, /obj/item/bodypart/taur/equine))
		horse = taur

	if(wear_armor)
		wear_armor.screen_loc = rogueui_armor					//move the item to the appropriate screen loc
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)			//if the inventory is open
				client.screen += wear_armor					//add it to client's screen
		update_observer_view(wear_armor,1)
		if(dna && dna.species.sexes)
			if(times)
				stage_start = TICK_USAGE_REAL
			var/racecustom
			var/armsindex = get_limbloss_index(ARM_RIGHT, ARM_LEFT)
			var/mutable_appearance/armor_overlay
			racecustom = get_custom_clothing_id()
			var/desired_gender_render = gender
			if(dna.species.use_f)
				desired_gender_render = FEMALE
			if(dna.species.use_m)
				desired_gender_render = MALE
			if(desired_gender_render == FEMALE)
				armor_overlay = wear_armor.build_worn_icon(default_layer = ARMOR_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, sleeveindex = armsindex, boobed_overlay = has_boobed_overlay(), clip_mask = c_mask)
			else
				armor_overlay = wear_armor.build_worn_icon(default_layer = ARMOR_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, customi = racecustom, sleeveindex = armsindex, clip_mask = c_mask)

			if(gender == MALE)
				if(OFFSET_ARMOR in dna.species.offset_features)
					armor_overlay.pixel_x += dna.species.offset_features[OFFSET_ARMOR][1]
					armor_overlay.pixel_y += dna.species.offset_features[OFFSET_ARMOR][2]
			else
				if(OFFSET_ARMOR_F in dna.species.offset_features)
					armor_overlay.pixel_x += dna.species.offset_features[OFFSET_ARMOR_F][1]
					armor_overlay.pixel_y += dna.species.offset_features[OFFSET_ARMOR_F][2]
			if(horse && !draped_over_taur)
				var/list/human_clothing = list(armor_overlay)
				horse.occlude_north_clothing(human_clothing)
				armor_overlay = human_clothing[1]
			// Taur barding overlay for armor slot
			if(taur?.taur_clothing_category)
				var/mutable_appearance/taur_ov = taur.get_barding_overlay(wear_armor, ARMOR_LAYER)
				if(taur_ov)
					var/list/all_armor = list(armor_overlay, taur_ov)
					// Colorable tasset overlays for heavy armor
					if(wear_armor.armor_class == ARMOR_CLASS_HEAVY && taur.has_barding_tassets)
						var/mutable_appearance/tasset1_ov = mutable_appearance(taur.taur_clothing_icon, taur.get_tasset_state(1), -ARMOR_LAYER)
						tasset1_ov.pixel_x = taur.offset_x
						tasset1_ov.appearance_flags = RESET_COLOR
						if(taur.tasset1_color)
							tasset1_ov.color = taur.tasset1_color
						all_armor += tasset1_ov
						var/mutable_appearance/tasset2_ov = mutable_appearance(taur.taur_clothing_icon, taur.get_tasset_state(2), -ARMOR_LAYER)
						tasset2_ov.pixel_x = taur.offset_x
						tasset2_ov.appearance_flags = RESET_COLOR
						if(taur.tasset2_color)
							tasset2_ov.color = taur.tasset2_color
						all_armor += tasset2_ov
					overlays_standing[ARMOR_LAYER] = all_armor
				else
					overlays_standing[ARMOR_LAYER] = armor_overlay
			else
				overlays_standing[ARMOR_LAYER] = armor_overlay

			if(times)
				times.garment = TICK_USAGE_TO_MS(stage_start)
				stage_start = TICK_USAGE_REAL
			//add sleeve overlays, then offset
			var/list/sleeves = list()
			if(wear_armor.sleeved && armsindex > 0 && !should_hide_sleeves_for_layer(ARMORSLEEVE_LAYER))
				sleeves = get_sleeves_layer(wear_armor,armsindex,ARMORSLEEVE_LAYER)

			if(sleeves)
				for(var/mutable_appearance/S as anything in sleeves)
					if(gender == MALE)
						if(OFFSET_ARMOR in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_ARMOR][1]
							S.pixel_y += dna.species.offset_features[OFFSET_ARMOR][2]
					else
						if(OFFSET_ARMOR_F in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_ARMOR_F][1]
							S.pixel_y += dna.species.offset_features[OFFSET_ARMOR_F][2]
				horse?.occlude_north_clothing(sleeves)
				overlays_standing[ARMORSLEEVE_LAYER] = sleeves

			if(times)
				times.sleeves = TICK_USAGE_TO_MS(stage_start)

	if(times)
		stage_start = TICK_USAGE_REAL
	rebuild_obscured_flags()
	if(times)
		times.visibility = TICK_USAGE_TO_MS(stage_start)
	if(!defer_body)
		if(times)
			stage_start = TICK_USAGE_REAL
		update_body()
		if(times)
			times.body = TICK_USAGE_TO_MS(stage_start)
	// Fitted shirts depend on armor. A queued shirt runs later in this same batch.
	if(!shirt_pending)
		update_inv_shirt()

	if(times)
		stage_start = TICK_USAGE_REAL
	apply_overlay(ARMOR_LAYER)
	apply_overlay(ARMORSLEEVE_LAYER)
	if(times)
		times.overlays += TICK_USAGE_TO_MS(stage_start)

/mob/living/carbon/human/update_inv_pants()
	queue_icon_update(PENDING_UPDATE_INV_PANTS)

/mob/living/carbon/human/update_inv_pants_real(datum/controller/subsystem/processing/iconupdates/metrics)
	// Fit shoes between fitted cosmetics (+0.002) and other outer garments (+0.01).
	var/new_shoe_layer = SHOES_LAYER
	var/obj/item/clothing/under/roguetown/pants = wear_pants
	if(istype(pants))
		var/show_over_pants = pants.shoes_over_legs
		for(var/obj/item/clothing/under/roguetown/cosmetic in pants)
			if(cosmetic.shoes_over_legs)
				show_over_pants = TRUE
				break
			if(pants.hide_base)
				show_over_pants = FALSE
		if(show_over_pants)
			new_shoe_layer = LEGSLEEVE_LAYER - 0.005
	if(shoe_layer != new_shoe_layer)
		shoe_layer = new_shoe_layer
		if(overlays_standing[SHOES_LAYER])
			var/start_shoes = TICK_USAGE_REAL
			update_inv_shoes_real()
			if(metrics)
				metrics.pants_shoes_ms = TICK_USAGE_TO_MS(start_shoes)

	remove_overlay(PANTS_LAYER)
	remove_overlay(LEGSLEEVE_LAYER)

	var/obj/item/bodypart/taur/taur = get_taur_tail()
	var/draped_over_taur = taur?.clip_mask && taur.can_drape_garments && wear_pants?.taur_garment_draped
	var/icon/c_mask = draped_over_taur ? null : (taur?.clip_mask_legs || taur?.clip_mask)

	var/icon/clip_mask_init

	if(client && hud_used)
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_PANTS]
		inv.update_icon()

	if(wear_pants)
		wear_pants.screen_loc = rogueui_pants					//move the item to the appropriate screen loc
		if(client && hud_used && hud_used.hud_shown)
			if(hud_used.inventory_shown)			//if the inventory is open
				client.screen += wear_pants					//add it to client's screen
		update_observer_view(wear_pants,1)
		if(dna && dna.species.sexes)
			var/racecustom
			var/legsindex = get_limbloss_index(LEG_RIGHT, LEG_LEFT)
			var/mutable_appearance/pants_overlay
			if(isharpy(src) && !draped_over_taur)
				clip_mask_init = icon(icon = 'icons/roguetown/mob/bodies/f/harpy.dmi', icon_state = "harpy_clipmask")
				c_mask = clip_mask_init
			racecustom = get_custom_clothing_id()
			if(gender == FEMALE && !dna.species.use_m)
				pants_overlay = wear_pants.build_worn_icon(default_layer = PANTS_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, sleeveindex = legsindex, boobed_overlay = has_boobed_overlay(), clip_mask = c_mask)
			else
				if(dna.species.use_f)
					pants_overlay = wear_pants.build_worn_icon(default_layer = PANTS_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = TRUE, customi = racecustom, sleeveindex = legsindex, boobed_overlay = has_boobed_overlay(), clip_mask = c_mask)
				else
					pants_overlay = wear_pants.build_worn_icon(default_layer = PANTS_LAYER, default_icon_file = 'icons/mob/clothing/feet.dmi', female = FALSE, customi = racecustom, sleeveindex = legsindex, clip_mask = c_mask)

			if(gender == MALE)
				if(OFFSET_PANTS in dna.species.offset_features)
					pants_overlay.pixel_x += dna.species.offset_features[OFFSET_PANTS][1]
					pants_overlay.pixel_y += dna.species.offset_features[OFFSET_PANTS][2]
			else
				if(OFFSET_PANTS_F in dna.species.offset_features)
					pants_overlay.pixel_x += dna.species.offset_features[OFFSET_PANTS_F][1]
					pants_overlay.pixel_y += dna.species.offset_features[OFFSET_PANTS_F][2]
			overlays_standing[PANTS_LAYER] = pants_overlay

			//add sleeve overlays, then offset
			var/list/sleeves = list()
			var/femw = ((gender == FEMALE && !dna.species.use_m) || dna.species.use_f) ? "_f" : ""
			var/pants_down = wear_pants.is_adjusted()
			if(wear_pants.sleeved && legsindex > 0 && !pants_down && !should_hide_sleeves_for_layer(LEGSLEEVE_LAYER))
				sleeves = get_sleeves_layer(wear_pants,legsindex,LEGSLEEVE_LAYER)
			if(pants_down)
				var/mutable_appearance/overleg = mutable_appearance(wear_pants.mob_overlay_icon, "[wear_pants.icon_state][femw][racecustom ? "_[racecustom]" : ""]", -LEGSLEEVE_LAYER)
				overleg.color = wear_pants.color
				overleg.alpha = wear_pants.alpha
				sleeves += overleg
			if(sleeves)
				for(var/mutable_appearance/S as anything in sleeves)
					if(gender == MALE)
						if(OFFSET_PANTS in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_PANTS][1]
							S.pixel_y += dna.species.offset_features[OFFSET_PANTS][2]
					else
						if(OFFSET_PANTS_F in dna.species.offset_features)
							S.pixel_x += dna.species.offset_features[OFFSET_PANTS_F][1]
							S.pixel_y += dna.species.offset_features[OFFSET_PANTS_F][2]
				overlays_standing[LEGSLEEVE_LAYER] = sleeves

	var/start_flags = TICK_USAGE_REAL
	rebuild_obscured_flags()
	if(metrics)
		metrics.pants_flags_ms = TICK_USAGE_TO_MS(start_flags)
	var/start_body = TICK_USAGE_REAL
	update_body()
	if(metrics)
		metrics.pants_body_ms = TICK_USAGE_TO_MS(start_body)
	apply_overlay(PANTS_LAYER)
	apply_overlay(LEGSLEEVE_LAYER)

/mob/living/carbon/human/update_inv_mouth()
	defer_overlay_vision_updates()
	remove_overlay(MOUTH_LAYER)

	if(!isdullahan(src) && !get_bodypart(BODY_ZONE_HEAD)) //Decapitated
		resume_overlay_vision_updates()
		return

	if(client && hud_used && hud_used.inv_slots[SLOT_MOUTH])
		var/atom/movable/screen/inventory/inv = hud_used.inv_slots[SLOT_MOUTH]
		inv.update_icon()

	if(mouth)
		if(!(SLOT_MOUTH in check_obscured_slots()))
			var/gag_state = istype(mouth, /obj/item/natural/cloth) ? "cloth" : null
			overlays_standing[MOUTH_LAYER] = mouth.build_worn_icon(default_layer = MOUTH_LAYER, default_icon_file = 'icons/roguetown/clothing/onmob/mouth_items.dmi', override_state = gag_state)
		update_hud_mouth(mouth)

	var/mutable_appearance/mouth_overlay = overlays_standing[MOUTH_LAYER]
	if(mouth_overlay)
		if(gender == MALE)
			if(OFFSET_MOUTH in dna.species.offset_features)
				mouth_overlay.pixel_x += dna.species.offset_features[OFFSET_MOUTH][1]
				mouth_overlay.pixel_y += dna.species.offset_features[OFFSET_MOUTH][2]
		else
			if(OFFSET_MOUTH_F in dna.species.offset_features)
				mouth_overlay.pixel_x += dna.species.offset_features[OFFSET_MOUTH_F][1]
				mouth_overlay.pixel_y += dna.species.offset_features[OFFSET_MOUTH_F][2]
		overlays_standing[MOUTH_LAYER] = mouth_overlay
	apply_overlay(MOUTH_LAYER)
	
	rebuild_obscured_flags()
	resume_overlay_vision_updates()

/mob/living/carbon/human/proc/update_inv_armor_special()
	remove_overlay(ARMOR_LAYER)

	if(!skin_armor)
		return
	// Impure skin provides protection without a worn sprite.
	if(!skin_armor.icon_state && istype(skin_armor, /obj/item/clothing/suit/roguetown/armor/regenerating/skin/gnoll_armor/impure))
		return

	var/armor_icon = skin_armor.icon
	var/armor_icon_state = skin_armor.icon_state
	if(!(src.mobility_flags & MOBILITY_STAND))
		armor_icon_state = "[skin_armor.icon_state]_down"
	else if(!lying && istype(skin_armor, /obj/item/clothing/suit/roguetown/armor/regenerating/skin/gnoll_armor) && is_species(src, /datum/species/gnoll) && sexcon?.should_show_species_pintle())
		var/static/list/gnoll_armor_states = icon_states('modular_drakian/icons/mob/monster/gnoll_armor_no_loincloth.dmi')
		if(armor_icon_state in gnoll_armor_states)
			armor_icon = 'modular_drakian/icons/mob/monster/gnoll_armor_no_loincloth.dmi'

	var/mutable_appearance/armor_overlay = mutable_appearance(armor_icon, armor_icon_state, layer = ARMOR_LAYER)

	overlays_standing[ARMOR_LAYER] = armor_overlay

	add_overlay(armor_overlay)

//endrogue


/mob/living/carbon/human/update_inv_legcuffed()
	remove_overlay(LEGCUFF_LAYER)
	if(legcuffed)
		overlays_standing[LEGCUFF_LAYER] = mutable_appearance('icons/roguetown/mob/bodies/cuffed.dmi', "[legcuffed.icon_state]down", -LEGCUFF_LAYER)
		apply_overlay(LEGCUFF_LAYER)

/proc/wear_female_version(t_color, icon, layer, type)
	var/index = t_color
	var/icon/female_clothing_icon = GLOB.female_clothing_icons[index]
	if(!female_clothing_icon) 	//Create standing/laying icons if they don't exist
		generate_female_clothing(index,t_color,icon,type)
	return mutable_appearance(GLOB.female_clothing_icons[t_color], layer = -layer)

/proc/wear_dismembered_version(t_color, icon, layer, sleeveindex, type)
	var/index = "[icon]|[t_color]|[sleeveindex]|[type]"
	var/icon/clothing_icon = GLOB.dismembered_clothing_icons[index]
	if(!clothing_icon) 	//Create standing/laying icons if they don't exist
		generate_dismembered_clothing(index,t_color,icon,sleeveindex, type)
	return mutable_appearance(GLOB.dismembered_clothing_icons[index], layer = -layer)


/mob/living/carbon/human/proc/get_overlays_copy(list/unwantedLayers)
	var/list/out = new
	for(var/i in 1 to TOTAL_LAYERS)
		if(overlays_standing[i])
			if(i in unwantedLayers)
				continue
			out += overlays_standing[i]
	return out


//human HUD updates for items in our inventory

//update whether our head item appears on our hud.
/mob/living/carbon/human/update_hud_head(obj/item/I)
	I.screen_loc = rogueui_head
	if(client && hud_used && hud_used.hud_shown)
		if(hud_used.inventory_shown)
			client.screen += I
	update_observer_view(I,1)

//update whether our mask item appears on our hud.
/mob/living/carbon/human/update_hud_wear_mask(obj/item/I)
	I.screen_loc = rogueui_mask
	if(client && hud_used && hud_used.hud_shown)
		if(hud_used.inventory_shown)
			client.screen += I
	update_observer_view(I,1)

/mob/living/carbon/human/update_hud_mouth(obj/item/I)
	I.screen_loc = rogueui_mouth
	if(client && hud_used && hud_used.hud_shown)
		if(hud_used.inventory_shown)
			client.screen += I
	update_observer_view(I,1)

//update whether our neck item appears on our hud.
/mob/living/carbon/human/update_hud_neck(obj/item/I)
	I.screen_loc = rogueui_neck
	if(client && hud_used && hud_used.hud_shown)
		if(hud_used.inventory_shown)
			client.screen += I
	update_observer_view(I,1)

//update whether our back item appears on our hud.
/mob/living/carbon/human/update_hud_back(obj/item/I)
	I.screen_loc = ui_back
	if(client && hud_used && hud_used.hud_shown)
		client.screen += I
	update_observer_view(I)

//update whether our back item appears on our hud.
/mob/living/carbon/human/update_hud_backr(obj/item/I)
	I.screen_loc = ui_worn_position(I, rogueui_backr)
	if(client && hud_used && hud_used.hud_shown)
		client.screen += I
	update_observer_view(I)

//update whether our back item appears on our hud.
/mob/living/carbon/human/update_hud_backl(obj/item/I)
	I.screen_loc = ui_worn_position(I, rogueui_backl)
	if(client && hud_used && hud_used.hud_shown)
		client.screen += I
	update_observer_view(I)

/*
Does everything in relation to building the /mutable_appearance used in the mob's overlays list
covers:
 * inhands and any other form of worn item
 * centering large appearances
 * layering appearances on custom layers
 * building appearances from custom icon files

By Remie Richards (yes I'm taking credit because this just removed 90% of the copypaste in update_icons())

state: A string to use as the state, this is FAR too complex to solve in this proc thanks to shitty old code
so it's specified as an argument instead.

default_layer: The layer to draw this on if no other layer is specified

default_icon_file: The icon file to draw states from if no other icon file is specified

isinhands: If true then alternate_worn_icon is skipped so that default_icon_file is used,
in this situation default_icon_file is expected to match either the lefthand_ or righthand_ file var

femalueuniform: A value matching a uniform item's fitted var, if this is anything but NO_FEMALE_UNIFORM, we
generate/load female uniform sprites matching all previously decided variables


*/
#define CLOTHING_BLOOD_ICON_CACHE_LEN 256

/obj/item/proc/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state = null, female = FALSE, customi = null, sleeveindex, boobed_overlay = FALSE, icon/clip_mask = null)
	var/t_state
	var/sleevejazz = sleevetype
	if(worn_sprite_sex)
		female = (worn_sprite_sex == FEMALE)
	if(override_state)
		t_state = override_state
	else
		if(isinhands && item_state)
			t_state = item_state
		else
			if(female)
				t_state = icon_state + "_f"
				if(sleevejazz)
					sleevejazz += "_f"
			else
				t_state = icon_state
	if(customi)
		t_state += "_[customi]"
		if(sleevejazz)
			sleevejazz += "_[customi]"
	var/t_icon = mob_overlay_icon

	if(!t_icon)
		t_icon = default_icon_file

	//Find a valid icon file from variables+arguments
	var/file2use
	if(!isinhands && mob_overlay_icon)
		file2use = mob_overlay_icon
	if(!file2use)
		file2use = default_icon_file

	//Find a valid layer from variables+arguments
	var/layer2use
	if(alternate_worn_layer)
		layer2use = alternate_worn_layer
	if(!layer2use)
		layer2use = default_layer

	if(r_sleeve_status == SLEEVE_TORN || r_sleeve_status == SLEEVE_ROLLED)
		if(sleeveindex == 4 || sleeveindex == 2)
			sleeveindex -= 1
	if(l_sleeve_status == SLEEVE_TORN || l_sleeve_status == SLEEVE_ROLLED)
		if(sleeveindex == 4 || sleeveindex == 3)
			sleeveindex -= 2

	var/mutable_appearance/standing
	var/cut_sleeves
//	if(femaleuniform)
//		standing = wear_female_version(t_state,file2use,layer2use,femaleuniform)
	if(sleeved && sleevejazz && sleeveindex < 4) //cut out sleeves from north/south sprites
		if(!nodismemsleeves)
			cut_sleeves = "[sleeveindex]|[sleevejazz]"
			standing = wear_dismembered_version(t_state,file2use,layer2use,sleeveindex,sleevejazz)
		else
			sleeveindex = 4
	if(!standing)
		standing = mutable_appearance(file2use, t_state, -layer2use)

	//Get the overlays for this item when it's being worn
	//eg: ammo counters, primed grenade flashes, etc.
	var/list/worn_overlays = worn_overlays(isinhands, file2use)
	if(worn_overlays && worn_overlays.len)
//		for(var/mutable_appearance/MA in worn_overlays)
//			MA.blend_mode = BLEND_MULTIPLY
		standing.overlays.Add(worn_overlays)
	var/draw_fitted_chest = !isinhands && boobed_overlay && boobed
	if(draw_fitted_chest)
		var/mutable_appearance/boob_overlay = mutable_appearance(file2use, "[t_state]_boob", -layer2use)
		standing.overlays.Add(boob_overlay)

	var/detail_state = get_detail_state(t_state)

	if(get_detail_tag())
		var/mutable_appearance/pic = mutable_appearance(file2use, "[detail_state][get_detail_tag()]", -layer2use)
		pic.appearance_flags = RESET_COLOR
		if(get_detail_color())
			pic.color = get_detail_color()
		standing.overlays.Add(pic)
		if(draw_fitted_chest && boobed_detail)
			pic = mutable_appearance(file2use, "[detail_state]_boob[get_detail_tag()]", -layer2use)
			pic.appearance_flags = RESET_COLOR
			if(get_detail_color())
				pic.color = get_detail_color()
			standing.overlays.Add(pic)

	if(get_altdetail_tag())
		var/mutable_appearance/pic = mutable_appearance(file2use, "[detail_state][get_altdetail_tag()]", -layer2use)
		pic.appearance_flags = RESET_COLOR
		if(get_altdetail_color())
			pic.color = get_altdetail_color()
		standing.overlays.Add(pic)
		if(draw_fitted_chest && boobed_detail)
			pic = mutable_appearance(file2use, "[detail_state]_boob[get_altdetail_tag()]", -layer2use)
			pic.appearance_flags = RESET_COLOR
			if(get_altdetail_color())
				pic.color = get_altdetail_color()
			standing.overlays.Add(pic)


	if(!isinhands && HAS_BLOOD_DNA(src))
		var/static/list/bloody_onmob = list()
		var/blood_key = "[file2use]|[t_state]|[cut_sleeves]|[draw_fitted_chest]|[bloody_icon]|[bloody_icon_state]"
		var/icon/clothing_icon = bloody_onmob[blood_key]
		if(!clothing_icon)
			clothing_icon = build_clothing_blood(file2use, t_state, cut_sleeves ? standing.icon : null, draw_fitted_chest)
			if(clothing_icon)
				bloody_onmob[blood_key] = SSiconupdates.export_blood_icon(clothing_icon)
				trim_cache(bloody_onmob, CLOTHING_BLOOD_ICON_CACHE_LEN)
		if(clothing_icon)
			var/mutable_appearance/pic = mutable_appearance(clothing_icon, -layer2use)
			standing.overlays.Add(pic)

	standing = center_image(standing, isinhands ? inhand_x_dimension : worn_x_dimension, isinhands ? inhand_y_dimension : worn_y_dimension)

	//Handle held offsets
	var/mob/M = loc
	if(istype(M))
		var/list/L = get_held_offsets()
		if(L)
			standing.pixel_x += L["x"] //+= because of center()ing
			standing.pixel_y += L["y"]

	standing.alpha = alpha
	standing.color = color // Always apply color (will be null if no color set, which is fine)

	if(istype(clip_mask)) //For taur bodies/tails clipping off parts of uniforms and suits.
		// Keep the mask at the waist when the garment moves up with the torso.
		var/mask_y = 0
		if((default_layer == SHIRT_LAYER || default_layer == ARMOR_LAYER || default_layer == CLOAK_LAYER) && iscritter(loc))
			mask_y = -CRITTER_TAUR_LIFT
		standing.filters += filter(type = "alpha", icon = clip_mask, y = mask_y)

	return standing

/mob/living/carbon/human/proc/should_hide_sleeves_for_layer(layer)
	// Check if any higher-layer clothing covers arms without having sleeve overlays
	// This prevents lower-layer sleeve overlays from clipping through
	switch(layer)
		if(GLOVESLEEVE_LAYER)
			if(wear_armor && (wear_armor.body_parts_covered & ARMS) && !wear_armor.sleeved)
				return TRUE
			if(wear_shirt && (wear_shirt.body_parts_covered & ARMS) && !wear_shirt.sleeved)
				return TRUE
			if(wear_wrists && (wear_wrists.body_parts_covered & ARMS) && !wear_wrists.sleeved)
				return TRUE
		if(ARMORSLEEVE_LAYER)
			if(wear_armor && (wear_armor.body_parts_covered & ARMS) && !wear_armor.sleeved)
				return TRUE
			if(wear_shirt && (wear_shirt.body_parts_covered & ARMS) && !wear_shirt.sleeved)
				return TRUE
		if(WRISTSLEEVE_LAYER)
			if(wear_armor && (wear_armor.body_parts_covered & ARMS) && !wear_armor.sleeved)
				return TRUE
			if(wear_shirt && (wear_shirt.body_parts_covered & ARMS) && !wear_shirt.sleeved)
				return TRUE
		if(SHIRTSLEEVE_LAYER)
			if(wear_armor && (wear_armor.body_parts_covered & ARMS) && !wear_armor.sleeved)
				return TRUE
		if(SHOESLEEVE_LAYER, LEGSLEEVE_LAYER)
			if(wear_pants && (wear_pants.body_parts_covered & LEGS) && !wear_pants.sleeved)
				return TRUE
	return FALSE

/// The selected sleeve state already distinguishes its side, fit, and held pose.
/// A nonexistent state can make icon() return the entire sheet. Respect the default
/// sprite, and keep runtime resources out of the global static icon lookup.
/proc/clothing_sprite_state(source_file, state)
	if(!source_file)
		return null
	if(isfile(source_file) && length("[source_file]"))
		if(icon_exists(source_file, state))
			return state
		return icon_exists(source_file, "") ? "" : null
	var/list/states = icon_states(source_file)
	if(state in states)
		return state
	return ("" in states) ? "" : null

/obj/item/proc/build_clothing_blood(source_file, state, cut_icon, fitted)
	var/base_state = clothing_sprite_state(source_file, state)
	var/blood_state = clothing_sprite_state(bloody_icon, bloody_icon_state)
	if(isnull(base_state) || isnull(blood_state))
		return null
	var/icon/result = cut_icon ? icon(cut_icon, "") : icon(source_file, base_state)
	if(fitted)
		var/chest_state = clothing_sprite_state(source_file, "[state]_boob")
		if(!isnull(chest_state))
			result.Blend(icon(source_file, chest_state), ICON_OVERLAY)
	result.Blend("#fff", ICON_ADD)
	result.Blend(icon(bloody_icon, blood_state), ICON_MULTIPLY)
	return result

/obj/item/proc/build_bloody_sleeve(sleeve_state, layer)
	var/static/list/sleeve_blood_icons = list()
	var/blood_key = "[sleeved]|[sleeve_state]|[bloody_icon]|[bloody_icon_state]"
	var/icon/blood_overlay = sleeve_blood_icons[blood_key]
	if(!blood_overlay)
		blood_overlay = build_clothing_blood(sleeved, sleeve_state)
		if(!blood_overlay)
			return null
		sleeve_blood_icons[blood_key] = SSiconupdates.export_blood_icon(blood_overlay)
		trim_cache(sleeve_blood_icons, CLOTHING_BLOOD_ICON_CACHE_LEN)
	return mutable_appearance(blood_overlay, layer = layer)

#undef CLOTHING_BLOOD_ICON_CACHE_LEN

/mob/living/carbon/proc/get_sleeves_layer(obj/item/I,sleeveindex,layer2use)
	if(!I)
		return
	var/list/sleeves = list()
	var/original_sleeveindex = sleeveindex

	if(I.r_sleeve_status == SLEEVE_TORN || I.r_sleeve_status == SLEEVE_ROLLED)
		if(sleeveindex == 4 || sleeveindex == 2)
			sleeveindex -= 1
	if(I.l_sleeve_status == SLEEVE_TORN || I.l_sleeve_status == SLEEVE_ROLLED)
		if(sleeveindex == 4 || sleeveindex == 3)
			sleeveindex -= 2

	var/racecustom
	racecustom = get_custom_clothing_id()
	var/index = "[I.icon_state][((gender == FEMALE && !dna.species.use_m)|| dna.species.use_f) ? "_f" : ""][racecustom ? "_[racecustom]" : ""]"
	if(I.nodismemsleeves && sleeveindex) //armor pauldrons that show up above arms but don't get dismembered
		sleeveindex = 4

	var/leftused = FALSE
	var/rightused = FALSE
	if(I.inhand_mod) //cloak holding icons
		for(var/obj/item/H in held_items)
			var/rightorleft
			rightorleft = get_held_index_of_item(H) % 2
			if(rightorleft == 0)
				rightused = TRUE
			else
				leftused = TRUE

	if(sleeveindex == 2 || sleeveindex == 4 || !sleeveindex)
		var/used = "r_[index]"
		if(!sleeveindex)
			if(rightused)
				used = "xr_[index]"
		var/mutable_appearance/r_sleeve = mutable_appearance(I.sleeved, used, layer=-layer2use)
		r_sleeve.color = I.color
		r_sleeve.alpha = I.alpha
		sleeves += r_sleeve

		if(I.get_detail_tag() && I.sleeved_detail)
			var/mutable_appearance/pic = mutable_appearance(I.sleeved, "[used][I.get_detail_tag()]", -layer2use)
//			pic.appearance_flags = RESET_COLOR
			if(I.get_detail_color())
				pic.color = I.get_detail_color()
			sleeves += pic

		if(HAS_BLOOD_DNA(I))
			var/mutable_appearance/bloody_sleeve = I.build_bloody_sleeve(used, -layer2use)
			if(bloody_sleeve)
				sleeves += bloody_sleeve

	if(sleeveindex == 3 || sleeveindex == 4 || !sleeveindex)
		var/used = "l_[index]"
		if(!sleeveindex)
			if(leftused)
				used = "xl_[index]"
		var/mutable_appearance/l_sleeve = mutable_appearance(I.sleeved, used, layer=-layer2use)
		l_sleeve.color = I.color
		l_sleeve.alpha = I.alpha
		sleeves += l_sleeve

		if(I.sleeved_detail)
			var/detail = I.alternate_left_sleeve_detail ? I.get_altdetail_tag() : I.get_detail_tag()
			if(detail)
				var/mutable_appearance/pic = mutable_appearance(I.sleeved, "[used][detail]", -layer2use)
				pic.color = I.alternate_left_sleeve_detail ? I.get_altdetail_color() : I.get_detail_color()
				sleeves += pic

		if(HAS_BLOOD_DNA(I))
			var/mutable_appearance/bloody_sleeve = I.build_bloody_sleeve(used, -layer2use)
			if(bloody_sleeve)
				sleeves += bloody_sleeve

	// cosmetic gloves need their own limb sleeves too, or they vanish on east/west
	if(istype(I, /obj/item/clothing/gloves/roguetown))
		var/obj/item/clothing/gloves/roguetown/parent_gloves = I
		if(parent_gloves.attachment_component)
			var/datum/component/storage/concrete/roguetown/gloves/comp = parent_gloves.GetComponent(parent_gloves.attachment_component)
			if(comp && length(comp.item_to_grid_coordinates))
				for(var/obj/item/thing as anything in comp.item_to_grid_coordinates)
					if(!thing.sleeved || istype(thing, /obj/item/clothing/undergarment))
						continue
					var/list/extra_sleeves = get_sleeves_layer(thing, original_sleeveindex, layer2use - 0.01)
					if(extra_sleeves)
						sleeves += extra_sleeves
	if(istype(I, /obj/item/clothing/under/roguetown))
		var/obj/item/clothing/under/roguetown/parent_pants = I
		if(parent_pants.attachment_component)
			var/datum/component/storage/concrete/roguetown/under/comp = parent_pants.GetComponent(parent_pants.attachment_component)
			if(comp && length(comp.item_to_grid_coordinates))
				if(parent_pants.hide_base && comp.has_visible_cosmetic_attachments())
					sleeves.Cut()
				for(var/obj/item/thing as anything in comp.item_to_grid_coordinates)
					if(!thing.sleeved || istype(thing, /obj/item/clothing/undergarment))
						continue
					var/obj/item/clothing/under/roguetown/cosmetic = thing
					var/offset = (istype(cosmetic) && cosmetic.shoes_over_legs) ? 0.002 : 0.01
					var/list/extra_sleeves = get_sleeves_layer(thing, sleeveindex, layer2use - offset)
					if(extra_sleeves)
						sleeves += extra_sleeves
	if(istype(I, /obj/item/clothing/shoes))
		var/obj/item/clothing/shoes/parent_shoes = I
		if(parent_shoes.attachment_component)
			var/datum/component/storage/concrete/roguetown/shoes/comp = parent_shoes.GetComponent(parent_shoes.attachment_component)
			if(comp && length(comp.item_to_grid_coordinates))
				if(parent_shoes.hide_base && comp.has_visible_cosmetic_attachments())
					sleeves.Cut()
				for(var/obj/item/thing as anything in comp.item_to_grid_coordinates)
					if(!thing.sleeved || istype(thing, /obj/item/clothing/undergarment))
						continue
					var/list/extra_sleeves = get_sleeves_layer(thing, sleeveindex, layer2use - 0.01)
					if(extra_sleeves)
						sleeves += extra_sleeves
	return sleeves


/obj/item/proc/get_held_offsets()
	var/list/L
	if(ismob(loc))
		var/mob/M = loc
		L = M.get_item_offsets_for_index(M.get_held_index_of_item(src))
	return L


//Can't think of a better way to do this, sadly
/mob/proc/get_item_offsets_for_index(i)
	switch(i)
		if(3) //odd = left hands
			return list("x" = 0, "y" = 16)
		if(4) //even = right hands
			return list("x" = 0, "y" = 16)
		else //No offsets or Unwritten number of hands
			return list("x" = 0, "y" = 0)//Handle held offsets

//produces a key based on the human's limbs
/mob/living/carbon/human/generate_icon_render_key()
	if(!dna?.species)
		return "UNINITIALIZED"
	. = list(dna.species.limbs_id)

	if(dna.species.use_skintones && !(dna.species.mutant_skin_option && mutant_skin))
		. += "coloured"
		. += skin_tone
	else if(dna.species.fixed_mut_color)
		. += "coloured"
		. += dna.species.fixed_mut_color
	else if(dna.features["mcolor"])
		. += "coloured"
		. += dna.features["mcolor"]
	else
		. += "not_coloured"

	. += gender
	. += age
	. += obscured_flags

	for(var/obj/item/bodypart/BP as anything in bodyparts)
		. += BP.generate_limb_cache_key(hideaux = should_hide_bodypart_aux(BP))
		// Full-body appearances include markings, while the per-limb base cache does not.
		if(length(BP.markings) || length(BP.aux_markings))
			. += json_encode(list(BP.markings, BP.aux_markings))

	// Tail organs and tail features both select their sprite from this state.
	var/obj/item/organ/tail/tail = getorganslot(ORGAN_SLOT_TAIL)
	. += "tail-wag:[!!tail?.wagging]"

	. += "[obscured_flags]"	//features are drawn through is_visible(), which reads this
	// These change organ visibility/layers without changing clothing or organ appearance keys.
	. += "crotch:[sexcon?.bottom_exposed]-sprites:[sexcon?.hide_pintle_visuals]-underwear:[!!underwear]"
	. += "groin-cover:[underwear_covers_groin()]"
	. += "chest-cover:[underwear_covers_breasts()]"
	if(wear_shirt?.fitted_chest_icon && dna.species.sexes)
		. += wear_shirt.get_fitted_chest_key()

	if(HAS_TRAIT(src, TRAIT_HUSK))
		. += "husk"
	return jointext(., "-")

/mob/living/carbon/human/proc/update_observer_view(obj/item/I, inventory)
	if(observers && observers.len)
		for(var/M in observers)
			var/mob/dead/observer/observe = M
			if(observe.client && observe.client.eye == src)
				if(observe.hud_used)
					if(inventory && !observe.hud_used.inventory_shown)
						continue
					observe.add_observed_screen(I)
			else
				observers -= observe
				if(!observers.len)
					observers = null
					break

/mob/living/carbon/human/proc/should_hide_bodypart_aux(obj/item/bodypart/bodypart)
	switch(bodypart.body_zone)
		if(BODY_ZONE_CHEST)
			return (wear_armor?.flags_inv & HIDEBOOB) || (wear_shirt?.flags_inv & HIDEBOOB) || (cloak?.flags_inv & HIDEBOOB)
		if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
			return (wear_armor && (wear_armor.body_parts_covered & ARMS) && !wear_armor.sleeved) || \
				(wear_shirt && (wear_shirt.body_parts_covered & ARMS) && !wear_shirt.sleeved)
	return FALSE

/mob/living/carbon/human/update_body_parts(redraw = FALSE)
	update_gnoll_pintle_overlay()
	var/oldkey = icon_render_key
	var/datum/body_render_times/times = SSiconupdates?.active_body_times
	var/start
	if(times)
		start = TICK_USAGE_REAL
	icon_render_key = generate_icon_render_key()
	if(times)
		times.key_ms += TICK_USAGE_TO_MS(start)
	if(oldkey == icon_render_key && !redraw)
		if(times)
			times.unchanged++
		return

	defer_overlay_vision_updates()
	remove_overlay(BODYPARTS_LAYER)

	if(!redraw && limb_icon_cache[icon_render_key])
		if(times)
			times.hits++
			start = TICK_USAGE_REAL
		load_limb_from_cache()
		if(times)
			times.load_ms += TICK_USAGE_TO_MS(start)
			start = TICK_USAGE_REAL
		update_damage_overlays()
		if(times)
			times.damage_ms += TICK_USAGE_TO_MS(start)
		if(temporary_plump_sources)
			refresh_temporary_plump(body_redrawn = TRUE)
		resume_overlay_vision_updates()
		return

	if(times)
		if(redraw)
			times.forced++
		else
			times.misses++
	var/list/new_limbs = list()
	var/obj/item/bodypart/taur/critter_taur = istype(dna?.species, /datum/species/anthromorphsmall) ? get_taur_tail() : null

	for(var/obj/item/bodypart/BP as anything in bodyparts)
		if(times)
			start = TICK_USAGE_REAL
		BP.update_limb()
		var/list/parts = BP.get_limb_icon(hideaux = should_hide_bodypart_aux(BP))
		if(critter_taur && BP != critter_taur)
			for(var/image/part as anything in parts)
				new_limbs += raised_critter_layer(part)
		else
			new_limbs += parts
		if(times)
			var/elapsed = TICK_USAGE_TO_MS(start)
			times.limbs_ms += elapsed
			if(elapsed > times.slowest_ms)
				times.slowest_ms = elapsed
				times.slowest_zone = BP.body_zone

	if(isooze(src))
		for(var/image/limb_alpha in new_limbs)
			limb_alpha.alpha = 180

	if(wear_shirt?.fitted_chest_icon && dna?.species?.sexes)
		if(times)
			start = TICK_USAGE_REAL
		new_limbs += wear_shirt.get_fitted_chest_overlays(src, new_limbs)
		if(times)
			times.fitted_ms += TICK_USAGE_TO_MS(start)

	if(length(new_limbs))
		overlays_standing[BODYPARTS_LAYER] = new_limbs
		limb_icon_cache[icon_render_key] = new_limbs
		if(times)
			start = TICK_USAGE_REAL
		trim_cache(limb_icon_cache, LIMB_ICON_CACHE_LEN)
		if(times)
			times.trim_ms += TICK_USAGE_TO_MS(start)

	apply_overlay(BODYPARTS_LAYER)
	if(times)
		start = TICK_USAGE_REAL
	update_damage_overlays()
	if(times)
		times.damage_ms += TICK_USAGE_TO_MS(start)
	if(temporary_plump_sources)
		refresh_temporary_plump(body_redrawn = TRUE)
	resume_overlay_vision_updates()

/mob/proc/update_body_parts_head_only()
	return


// Only renders the head of the human
// TEMPORARILY REPLACED, this proc didn't properly use the overlays system
// and also doesn't use the limb icon cache.
/mob/living/carbon/human/update_body_parts_head_only()
	return update_body_parts()

/mob/living/carbon/proc/has_boobed_overlay()
	var/obj/item/organ/breasts/boobs = getorganslot(ORGAN_SLOT_BREASTS)
	if(!boobs)
		return FALSE
	if(boobs.breast_size == 0)
		return FALSE
	return TRUE

/mob/living/carbon/human/update_transform(forcepixel)
	var/previous_appearance = standardized_sprite ? appearance : null
	dna?.update_body_center_offset(TRUE)
	. = ..()
	dna?.update_body_center_offset()
	if(standardized_sprite && appearance != previous_appearance)
		standardized_sprite.queue_refresh()

/mob/living/carbon/human/setDir(newdir, ismousemovement)
	var/previous_dir = dir
	. = ..()
	if(dir != previous_dir)
		dna?.update_body_center_offset()
		if(head && dna?.species)
			var/list/head_offset_features = dna.species.offset_features
			var/list/head_offsets_by_dir = head_offset_features[OFFSET_HEAD_BY_DIR]
			if(head_offsets_by_dir && (head_offsets_by_dir[dir2text(previous_dir)] || head_offsets_by_dir[dir2text(dir)]))
				update_inv_head()
		if(has_buckled_mobs())
			var/datum/component/riding/human/riding = GetComponent(/datum/component/riding/human)
			if(riding?.piggyback_rider)
				riding.refresh_piggyback_position()
