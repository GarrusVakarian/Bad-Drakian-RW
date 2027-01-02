//For use in wound closure enchantment only

/obj/effect/proc_holder/spell/invoked/wound_closure
	name = "Wound Closure"
	desc = "Closes healable wounds on a targeted limb. Cannot replace missing organs or repair disfigurement."
	overlay_icon = 'icons/mob/actions/genericmiracles.dmi'
	overlay_state = "heal"
	action_icon_state = "heal"
	releasedrain = 35
	chargedrain = 0
	chargetime = 3
	recharge_time = 5 MINUTES
	range = 1
	ignore_los = FALSE
	warnie = "spellwarning"
	movement_interrupt = TRUE
	chargedloop = /datum/looping_sound/wind
	sound = 'sound/magic/woundheal_crunch.ogg'
	invocation_type = "none"
	glow_color = GLOW_COLOR_ARCANE
	glow_intensity = GLOW_INTENSITY_MEDIUM
	associated_skill = /datum/skill/magic/arcane
	spell_tier = 3
	antimagic_allowed = FALSE
	miracle = FALSE
	var/delay = 4.5 SECONDS	//Reduced to 1.5 seconds with Legendary


/obj/effect/proc_holder/spell/invoked/wound_closure/cast(list/targets, mob/user = usr)
	if(ishuman(targets[1]))

		var/mob/living/carbon/human/target = targets[1]
		var/mob/living/carbon/human/HU = user
		var/def_zone = check_zone(user.zone_selected)
		var/obj/item/bodypart/affecting = target.get_bodypart(def_zone)

		if(!affecting)
			revert_cast()
			return FALSE
		if(!affecting.is_organic_limb())
			to_chat(user, span_warning("There is no flesh in this limb to mend!"))
			revert_cast(user)
			return FALSE
		if(length(affecting.embedded_objects))
			var/no_embeds = TRUE
			for(var/object in affecting.embedded_objects)
				if(!istype(object, /obj/item/natural/worms/leech))	//Leeches and surgical cheeles are made an exception.
					no_embeds = FALSE
			if(!no_embeds)
				to_chat(user, span_warning("We cannot seal wounds with objects inside this limb!"))
				revert_cast()
				return FALSE
		if(!wait_for_spell(HU, delay - (0.5 SECONDS * HU.get_skill_level(associated_skill))))
			if(QDELETED(HU) || QDELETED(src))
				return FALSE
			revert_cast(HU)
			to_chat(user, span_warning("We were interrupted!"))
			return FALSE
		if(QDELETED(affecting) || affecting.owner != target || !affecting.is_organic_limb())
			revert_cast(user)
			return FALSE
		return close_limb_wounds(user, affecting)

/obj/effect/proc_holder/spell/invoked/proc/close_limb_wounds(mob/user, obj/item/bodypart/limb)
	if(!length(limb.wounds))
		to_chat(user, span_warning("The limb is free of wounds."))
		revert_cast(user)
		return FALSE

	var/closed_wound = FALSE
	var/healed_damage = limb.brute_dam || limb.burn_dam
	for(var/datum/wound/wound in limb.wounds.Copy())
		if(!wound.healable_by_miracles || isnull(wound.whp))
			continue
		var/wound_name = wound.name
		if(wound.heal_wound(CEILING(wound.whp, DAMAGE_PRECISION)))
			healed_damage = TRUE
		if(wound in limb.wounds)
			continue
		closed_wound = TRUE
		user.visible_message("<font color='#488f33'>[capitalize(wound_name)] oozes a clear fluid and closes shut, forming into a sore bruise!</font>")
		limb.add_wound(/datum/wound/bruise/woundheal)

	if(closed_wound)
		playsound(limb.owner, 'sound/magic/woundheal_crunch.ogg', 100, TRUE)
	else if(healed_damage)
		to_chat(user, span_notice("The flesh mends, but the wounds remain."))
	else
		to_chat(user, span_warning("These wounds cannot be closed this way."))
		revert_cast(user)
		return FALSE

	limb.change_bodypart_status(BODYPART_ORGANIC, heal_limb = TRUE)
	limb.update_disabled()
	return TRUE
