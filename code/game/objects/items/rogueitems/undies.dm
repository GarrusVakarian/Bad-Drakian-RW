/obj/item/clothing/undergarment
	is_mouth_gag = TRUE
	spitoutmouth = FALSE
	allowed_race = null
	allowed_sex = null
	dropshrink = 0
	has_item_quality = FALSE
	salvage_result = null
	salvage_amount = 0
	fiber_salvage = FALSE
	lefthand_file = 'icons/mob/inhands/items_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/items_righthand.dmi'
	/// Four-direction sprite family for direct wear.
	var/headwear_sprite

/obj/item/clothing/undergarment/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state = null, female = FALSE, customi = null, sleeveindex, boobed_overlay = FALSE, icon/clip_mask = null)
	if(isinhands || !headwear_sprite)
		return ..()
	var/placement
	switch(default_layer)
		if(MOUTH_LAYER)
			placement = istype(src, /obj/item/undies) && headwear_sprite != "briefs" && headwear_sprite != "panties" ? "mask" : "mouth"
		if(HEAD_LAYER, MASK_LAYER)
			// Hat storage can hold a garment without displaying it.
			if(istype(loc, /obj/item/clothing/head))
				var/mutable_appearance/hidden = new
				hidden.alpha = 0
				return hidden
			placement = default_layer == HEAD_LAYER ? "head" : "mask"
		else
			return ..()
	return ..(default_layer, 'icons/roguetown/clothing/onmob/undergarment_headwear.dmi', FALSE, femaleuniform, "[headwear_sprite]_[placement]", FALSE, null, sleeveindex, boobed_overlay, clip_mask)

/obj/item/undies
	parent_type = /obj/item/clothing/undergarment
	name = "briefs"
	desc = "An absolute necessity."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "briefs"
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT
	break_sound = 'sound/foley/cloth_rip.ogg'
	blade_dulling = DULLING_CUT
	max_integrity = 200
	integrity_failure = 0.1
	drop_sound = 'sound/foley/dropsound/cloth_drop.ogg'
	slot_flags = ITEM_SLOT_MOUTH|ITEM_SLOT_HEAD|ITEM_SLOT_MASK|ITEM_SLOT_HANDS|ITEM_SLOT_POCKET|ITEM_SLOT_INBACK
	slot_equipment_priority = list(SLOT_MOUTH, SLOT_WEAR_MASK, SLOT_HEAD, SLOT_L_STORE, SLOT_R_STORE, SLOT_GENERC_DEXTROUS_STORAGE)
	headwear_sprite = "briefs"
	var/gendered
	var/race
	var/datum/bodypart_feature/underwear/undies_feature
	var/covers_breasts = FALSE
	sewrepair = TRUE
	var/covers_rear = TRUE
	grid_height = 32
	grid_width = 32
	throw_speed = 0.5
	var/sprite_acc = /datum/sprite_accessory/underwear/briefs

/obj/item/undies/attack(mob/M, mob/user, def_zone)
	if(try_apply_mouth_gag(M, user))
		return TRUE
	var/mob/living/carbon/human/H = M
	if(!istype(H) || H.underwear || !get_location_accessible(H, BODY_ZONE_PRECISE_GROIN))
		return
	user.visible_message(span_notice("[user] tries to put [src] on [H]..."))
	if(!do_after(user, 50, needhand = 1, target = H))
		return
	var/obj/item/bodypart/chest = H.get_bodypart(BODY_ZONE_CHEST)
	if(QDELETED(src) || !chest || H.underwear || !user.is_holding(src) || !get_location_accessible(H, BODY_ZONE_PRECISE_GROIN))
		return
	if(!user.transferItemToLoc(src, H) || loc != H)
		return
	if(!undies_feature)
		undies_feature = new
	undies_feature.accessory_type = sprite_acc
	undies_feature.accessory_colors = color
	undies_feature.underwear_item = src
	H.underwear = src
	chest.add_bodypart_feature(undies_feature)

/obj/item/undies/Destroy()
	undies_feature = null
	return ..()

/obj/item/undies/bikini
	headwear_sprite = "bikini"
	name = "bikini"
	icon_state = "bikini"
	covers_breasts = TRUE
	sprite_acc = /datum/sprite_accessory/underwear/bikini

/obj/item/undies/panties
	headwear_sprite = "panties"
	name = "panties"
	icon_state = "panties"
	sprite_acc = /datum/sprite_accessory/underwear/panties

/obj/item/undies/leotard
	headwear_sprite = "leotard"
	name = "leotard"
	icon_state = "leotard"
	covers_breasts = TRUE
	sprite_acc = /datum/sprite_accessory/underwear/leotard

/obj/item/undies/athletic_leotard
	headwear_sprite = "athletic_leotard"
	name = "athletic leotard"
	icon_state = "athletic_leotard"
	covers_breasts = TRUE
	sprite_acc = /datum/sprite_accessory/underwear/athletic_leotard

/obj/item/undies/braies
	headwear_sprite = "braies"
	name = "braies"
	desc = "A pair of linen underpants; Psydonia's most common."
	icon_state = "braies"
	sprite_acc = /datum/sprite_accessory/underwear/braies

/obj/item/undies/loinclothunder
	headwear_sprite = "loinclothunder"
	name = "Small Loincloth"
	desc = "A tight loincloth adjusted to fit like underwear, for those who like a breeze."
	icon_state = "loinclothunder"
	covers_rear = FALSE

// Craft

/datum/crafting_recipe/roguetown/sewing/loinclothunder
	name = "Small Loincloth (1 cloth)"
	result = list(/obj/item/undies/loinclothunder)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/loinclothadjusttwo
	name = "Adjust Small Loincloth to be looser (trousers)"
	result = list(/obj/item/clothing/under/roguetown/loincloth)
	reqs = list(/obj/item/undies/loinclothunder = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/sewing/undies
	name = "briefs (1 fibers, 1 cloth)"
	result = list(/obj/item/undies)
	reqs = list(/obj/item/natural/cloth = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/bikini
	name = "bikini (1 fibers, 2 cloth)"
	result = list(/obj/item/undies/bikini)
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/fibers = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/panties
	name = "panties (1 cloth)"
	result = list(/obj/item/undies/panties)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/sewing/leotard
	name = "leotard (1 fibers, 1 silk)"
	result = list(/obj/item/undies/leotard)
	reqs = list(/obj/item/natural/silk = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/athletic_leotard
	name = "athletic leotard (1 fibers, 1 silk)"
	result = list(/obj/item/undies/athletic_leotard)
	reqs = list(/obj/item/natural/silk = 1,
				/obj/item/natural/fibers = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/sewing/braies
	name = "braies (1 cloth)"
	result = list(/obj/item/undies/braies)
	reqs = list(/obj/item/natural/cloth = 1)
	craftdiff = 2
