//Generic system for picking up mobs.
//Currently works for head and hands.
/obj/item/clothing/head/mob_holder
	name = "bugged mob"
	desc = ""
	icon = null
	icon_state = ""
	item_flags = DROPDEL
	var/mob/living/held_mob
	var/can_head = TRUE
	var/destroying = FALSE

/obj/item/clothing/head/mob_holder/Initialize(mapload, mob/living/M, _worn_state, head_icon, lh_icon, rh_icon, _can_head = TRUE)
	. = ..()
	can_head = _can_head
	if(head_icon)
		mob_overlay_icon = head_icon
	if(_worn_state)
		item_state = _worn_state
	if(lh_icon)
		lefthand_file = lh_icon
	if(rh_icon)
		righthand_file = rh_icon
	if(!can_head)
		slot_flags = NONE
	deposit(M)

/obj/item/clothing/head/mob_holder/Destroy()
	destroying = TRUE
	if(held_mob)
		release(FALSE)
	return ..()

/obj/item/clothing/head/mob_holder/proc/deposit(mob/living/L)
	if(!istype(L))
		return FALSE
	L.setDir(SOUTH)
	update_visuals(L)
	held_mob = L
	L.forceMove(src)
	name = L.name
	desc = L.desc
	return TRUE

/obj/item/clothing/head/mob_holder/proc/update_visuals(mob/living/L)
	appearance = L.appearance

/obj/item/clothing/head/mob_holder/proc/release(del_on_release = TRUE)
	var/mob/living/occupant = held_mob
	held_mob = null
	if(QDELETED(occupant) || occupant.loc != src)
		if(del_on_release && !destroying)
			qdel(src)
		return FALSE

	var/turf/release_turf = get_turf(src)
	if(release_turf)
		occupant.forceMove(release_turf)
	occupant.reset_perspective()
	occupant.setDir(SOUTH)
	occupant.visible_message(span_warning("[occupant] uncurls!"))

	if(del_on_release && !destroying)
		if(isliving(loc))
			var/mob/living/carrier = loc
			to_chat(carrier, span_warning("[occupant] wriggles free!"))
		qdel(src)
	return TRUE

/obj/item/clothing/head/mob_holder/relaymove(mob/user, direction)
	release()

/obj/item/clothing/head/mob_holder/container_resist()
	release()

/obj/item/clothing/head/mob_holder/seelie
	w_class = WEIGHT_CLASS_SMALL

/obj/item/clothing/head/mob_holder/seelie/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state = null, female = FALSE, customi = null, sleeveindex, boobed_overlay = FALSE, icon/clip_mask = null)
	if(!isinhands || !ismob(loc))
		return ..()
	var/mob/carrier = loc
	var/mutable_appearance/held_appearance = new(appearance)
	held_appearance.layer = -default_layer
	held_appearance.plane = FLOAT_PLANE
	held_appearance.pixel_x += (carrier.get_held_index_of_item(src) % 2) ? -6 : 6
	return held_appearance
