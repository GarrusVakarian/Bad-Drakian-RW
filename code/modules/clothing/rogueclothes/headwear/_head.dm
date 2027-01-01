/obj/item/clothing/head/roguetown
	name = "hat"
	desc = ""
	icon = 'icons/roguetown/clothing/head.dmi'
	icon_state = "top_hat"
	item_state = "that"
	body_parts_covered = HEAD|HAIR
	body_parts_inherent = HEAD
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_HIP
	dynamic_hair_suffix = "+generic"
	bloody_icon_state = "helmetblood"
	experimental_onhip = FALSE
	var/mask_override = FALSE //override if we want to always respect our inv flags if the helm is in a mask slot
	experimental_inhand = FALSE
	var/overarmor = TRUE

/obj/item/clothing/head/roguetown/get_detail_state(base_state)
	if(!base_state)
		return base_state
	if(findtext(base_state, "_s_t"))
		return replacetext(base_state, "_s_t", "_t")
	if(copytext(base_state, -2) == "_s")
		return copytext(base_state, 1, -2)
	return base_state

/obj/item/clothing/head/roguetown/equipped(mob/user, slot)
	. = ..()
	user.update_fov_angles()
	flags_inv = adjust_inv_flags(initial(flags_inv))
	restore_snout()

/obj/item/clothing/head/roguetown/adjust_inv_flags(base)
	if(!mask_override && ishuman(loc))
		var/mob/living/carbon/human/H = loc
		if(H.head != src)
			return NONE
	return ..()

/obj/item/clothing/head/roguetown/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info(get_headwear_mmb_hint())

/obj/item/clothing/head/roguetown/proc/get_headwear_mmb_hint()
	return "Middle-clicking headwear cycles ears/horns/hair visual."

/obj/item/clothing/head/roguetown/MiddleClick(mob/user)
	if(!ishuman(user) || loc != user)
		return
	var/mob/living/carbon/human/H = user
	if(H.head != src && !mask_override)
		return
	cycle_headtop(user)
	user.update_inv_head()

/obj/item/clothing/proc/cycle_headtop(mob/living/carbon/human/H)
	var/obj/item/organ/ears = H.getorganslot(ORGAN_SLOT_EARS)
	var/obj/item/organ/antennae = H.getorganslot(ORGAN_SLOT_ANTENNAS)
	var/obj/item/organ/horns = H.getorganslot(ORGAN_SLOT_HORNS)
	if(!horns?.accessory_type)
		horns = H.getorganslot(ORGAN_SLOT_FRILLS)
	var/ear_features = antennae?.accessory_type ? "antennae" : "ears"
	var/hasears = ears?.accessory_type || antennae?.accessory_type
	var/hashorns = horns?.accessory_type
	var/list/steps = list(HIDE_HEADTOP)
	if(hasears)
		steps += HIDEHAIR
	if(hashorns)
		steps += HIDE_HEADTOP|SHOWHORNS
	if(hasears && hashorns)
		steps += HIDEHAIR|SHOWHORNS
	steps += NONE
	var/next = steps[(steps.Find(flags_inv & (HIDE_HEADTOP|SHOWHORNS)) % length(steps)) + 1]
	flags_inv = (flags_inv & ~(HIDE_HEADTOP|SHOWHORNS)) | next
	switch(next)
		if(HIDE_HEADTOP)
			to_chat(H, span_info("I tuck my hair[hasears ? (hashorns ? ", [ear_features] and horns" : " and [ear_features]") : (hashorns ? " and horns" : "")] under \the [src]."))
		if(HIDEHAIR)
			to_chat(H, span_info("I free my [ear_features] from under \the [src]."))
		if(HIDE_HEADTOP|SHOWHORNS)
			to_chat(H, span_info("I [hasears ? "tuck my [ear_features] back and " : ""]free my horns from under \the [src]."))
		if(HIDEHAIR|SHOWHORNS)
			to_chat(H, span_info("I free my [ear_features] and horns from under \the [src]."))
		else
			to_chat(H, span_info("I pull my hair out from under \the [src]."))
	persist_inv_flags(HIDE_HEADTOP|SHOWHORNS)

/obj/item/clothing/head/roguetown/dropped(mob/user)
	. = ..()
	user.update_fov_angles()
