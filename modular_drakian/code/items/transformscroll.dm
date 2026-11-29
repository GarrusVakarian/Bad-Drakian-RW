/obj/item/transformscroll
	name = "transform scroll"
	desc = "A single-use scroll that briefly lets you change who you are by looking into mirrors."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "scrollpurple"
	w_class = WEIGHT_CLASS_TINY
	dropshrink = 0.6
	drop_sound = 'sound/foley/dropsound/paper_drop.ogg'
	pickup_sound =  'sound/blank.ogg'
	sellprice = 10
	static_price = TRUE
	simpleton_price = TRUE
	resistance_flags = FLAMMABLE
	var/used_up = FALSE

/obj/item/transformscroll/attack_self(mob/living/user)
	var/mob/living/carbon/human/H = user
	if(!istype(H))
		return
	if(used_up)
		return
	used_up = TRUE
	ADD_TRAIT(H, TRAIT_MIRROR_MAGIC, TRAIT_GENERIC)
	H.visible_message(span_notice("[H]'s reflection shimmers briefly."), span_notice("You feel a connection to mirrors forming..."))
	addtimer(CALLBACK(src, PROC_REF(remove_mirror_magic), H), 3 MINUTES)
	icon_state = "scroll"
	name = "spent transform scroll"
	desc = "A used-up transform scroll. Worthless. Burn it or toss it out."

/obj/item/transformscroll/proc/remove_mirror_magic(mob/living/carbon/human/H)
	if(!QDELETED(H))
		REMOVE_TRAIT(H, TRAIT_MIRROR_MAGIC, TRAIT_GENERIC)
		to_chat(H, span_warning("Your connection to mirrors fades away."))

/obj/item/transformscroll/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Activate the scroll in your hand to use it. It can only be used once.")
	. += span_info("After using it, you can look in a mirror or a reflective water surface to change your appearance.")

/datum/loadout_item/transformscroll
	name = "Transform Scroll"
	path = /obj/item/transformscroll
	sort_category = "Toys"
	triumph_cost = 3
