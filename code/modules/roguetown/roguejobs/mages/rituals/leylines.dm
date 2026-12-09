GLOBAL_LIST_EMPTY(leyline_sites)

/proc/has_leyline_attunement(mob/living/user)
	return isarcyne(user) && (HAS_TRAIT(user, TRAIT_LEYLINE_ATTUNEMENT) || get_user_spell_tier(user))


/datum/mind
	/// Summoning charges spent this round. The number available grows as the week progresses.
	var/leyline_charges_spent = 0

/proc/get_leyline_charges(datum/mind/caster_mind)
	if(!caster_mind)
		return 0
	return max(GLOB.dayspassed + 1 - caster_mind.leyline_charges_spent, 0)

/proc/get_max_leyline_tier()
	if(GLOB.dayspassed >= 4)
		return 5
	if(GLOB.dayspassed >= 3)
		return 4
	return 3

/proc/find_ritual_leyline(turf/center)
	if(!center)
		return null
	var/obj/structure/leyline_crystal/nearest
	var/best_distance = 8
	for(var/obj/structure/leyline_crystal/site as anything in GLOB.leyline_sites)
		if(site.z != center.z)
			continue
		var/distance = get_dist(center, site)
		if(distance < best_distance)
			best_distance = distance
			nearest = site
	return nearest

/obj/structure/leyline_crystal
	name = "leyline crystal"
	desc = "Crystallized arcyne energy marks a thin place in the veil."
	icon = 'icons/effects/leyline_crystals.dmi'
	icon_state = "leylineunstable"
	anchored = TRUE
	density = FALSE
	resistance_flags = INDESTRUCTIBLE | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	var/alignment = "neutral"
	var/max_tier = 4
	var/daily_uses = 2
	var/uses_today = 0
	var/last_used_day

/obj/structure/leyline_crystal/Initialize(mapload)
	. = ..()
	GLOB.leyline_sites += src
	set_light(l_outer_range = 2, l_power = 1, l_color = color, l_on = TRUE)

/obj/structure/leyline_crystal/Destroy()
	GLOB.leyline_sites -= src
	return ..()

/obj/structure/leyline_crystal/proc/remaining_uses()
	return last_used_day == GLOB.dayspassed ? daily_uses - uses_today : daily_uses

/obj/structure/leyline_crystal/proc/use_charge()
	if(last_used_day != GLOB.dayspassed)
		last_used_day = GLOB.dayspassed
		uses_today = 0
	uses_today++

/obj/structure/leyline_crystal/examine(mob/user)
	. = ..()
	if(!isarcyne(user))
		return
	. += span_info("Ritual tier: up to [min(max_tier, get_max_leyline_tier())]. Uses left todae: [remaining_uses()]. Your attunement charges: [get_leyline_charges(user.mind)].")
	. += span_info("Draw a summoning circle within seven tiles to call creatures through the veil.")

/obj/structure/leyline_crystal/tamed
	name = "tamed leyline crystal"
	icon_state = "leylinestable"
	desc = "A warded crystal used to teach the basics of summoning."
	color = "#C0C0FF"
	daily_uses = 4
	max_tier = 1

/obj/structure/leyline_crystal/fae
	name = "sylvan leyline crystal"
	alignment = "fae"
	color = "#81C784"

/obj/structure/leyline_crystal/infernal
	name = "scorched leyline crystal"
	alignment = "infernal"
	color = "#EF5350"

/obj/structure/leyline_crystal/elemental
	name = "earthen leyline crystal"
	alignment = "elemental"
	color = "#D4A04A"

/obj/structure/leyline_crystal/void
	name = "unstable leyline crystal"
	alignment = "void"
	color = "#AB47BC"
	max_tier = 5
