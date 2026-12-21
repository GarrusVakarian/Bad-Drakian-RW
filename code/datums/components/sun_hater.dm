#define SUNLIGHT_SHELTERED 0
#define SUNLIGHT_PROTECTED 1
#define SUNLIGHT_EXPOSED 2

/datum/component/sunlight_vulnerability
	/// How much damage per tick in sunlight
	var/burn_damage = 5
	/// How much bloodpool drain per tick
	var/bloodpool_drain = 2.5
	/// Last observed exposure, so chat only announces changes.
	var/sunlight_state = SUNLIGHT_SHELTERED

/datum/component/sunlight_vulnerability/Initialize(damage = 5, drain = 10)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

	burn_damage = damage
	bloodpool_drain = drain

	RegisterSignal(parent, COMSIG_HUMAN_LIFE, PROC_REF(check_sunlight))

/datum/component/sunlight_vulnerability/proc/check_sunlight(mob/living/source)
	var/mob/living/carbon/human/H = source
	if(!H || H.stat == DEAD || H.advsetup || GLOB.tod != "day" || !isturf(H.loc))
		sunlight_state = SUNLIGHT_SHELTERED
		return

	var/turf/T = H.loc
	if(!T.can_see_sky())
		if(sunlight_state == SUNLIGHT_EXPOSED)
			to_chat(H, span_notice("The scorching gaze of the Sun-Tyrant burns me no more."))
		sunlight_state = SUNLIGHT_SHELTERED
		return

	if(H.is_holding_item_of_type(/obj/item/rogueweapon/mace/parasol))
		if(sunlight_state != SUNLIGHT_PROTECTED)
			sunlight_state = SUNLIGHT_PROTECTED
			to_chat(H, span_danger("My parasol shields me from the Sun-Tyrant's scorn."))
		return

	if(sunlight_state != SUNLIGHT_EXPOSED)
		sunlight_state = SUNLIGHT_EXPOSED
		to_chat(H, span_danger("The sunlight burns my flesh!"))

	apply_sunlight_damage(H)

#undef SUNLIGHT_SHELTERED
#undef SUNLIGHT_PROTECTED
#undef SUNLIGHT_EXPOSED

/datum/component/sunlight_vulnerability/proc/apply_sunlight_damage(mob/living/carbon/human/H)
	H.adjust_bloodpool(-bloodpool_drain)
	var/datum/component/vampire_disguise/disguise_comp = H.GetComponent(/datum/component/vampire_disguise)
	if(disguise_comp && disguise_comp.disguised)
		if(H.get_bloodpool() > disguise_comp.min_bloodpool * 2)
			return
		disguise_comp.force_undisguise(H)
		to_chat(H, span_warning("The sunlight breaks my disguise!"))

	// Apply fire damage
	H.fire_act(1, burn_damage)

	// Freak out if on fire
	if(H.on_fire)
		H.freak_out()
