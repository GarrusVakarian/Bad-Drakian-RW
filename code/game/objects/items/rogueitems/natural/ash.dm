/obj/item/ash
	name = "ash"
	desc = "A dark remnant of decadent flames."
	icon = 'icons/obj/objects.dmi'
	icon_state = "ash"
	w_class = WEIGHT_CLASS_TINY

/obj/item/ash/attack(mob/living/target, mob/living/user)
	var/mob/living/carbon/human/eater = user
	if(target != user || type != /obj/item/ash || !istype(eater) || eater.cmode || eater.used_intent?.type == INTENT_HARM || eater.incapacitated() || !eater.is_holding(src))
		return ..()
	var/covered = eater.get_mouth_covering_gear()
	if(covered)
		eater.warn_remove_mouth_cover(eater, covered)
		return TRUE
	if(!eater.get_bodypart(BODY_ZONE_HEAD) || !eater.can_bite())
		to_chat(eater, span_warning("I can't eat the ash right now."))
		return TRUE
	eater.visible_message(span_notice("[eater] eats a handful of ash."), span_notice("I eat a handful of ash. It tastes burnt."))
	qdel(src)
	return TRUE
