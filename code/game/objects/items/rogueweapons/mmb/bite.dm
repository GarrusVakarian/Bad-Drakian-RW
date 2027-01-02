/mob/living/carbon/human
	var/bite_venom = /datum/reagent/lam_venom

/datum/intent/bite
	name = "bite"
	chargedrain = 0
	chargetime = 0
	swingdelay = 0
	unarmed = TRUE
	noaa = FALSE
	animname = "bite"
	attack_verb = list("bites")

/datum/intent/bite/on_mmb(atom/target, mob/living/user, params)
	var/datum/species/dullahan/user_species
	if(isdullahan(user) && ishuman(target))
		var/mob/living/carbon/human/target_human = target
		var/mob/living/carbon/human/user_human = user
		user_species = user_human.dna.species
		var/obj/item/bodypart/head/dullahan/user_head = user_species.my_head

		var/same_tile = (get_turf(user_head) == get_turf(target_human))
		var/head_close = target_human.is_holding(user_head) || same_tile
		if((user_species.headless && !head_close) || (!user_species.headless && !target_human.Adjacent(user)))
			return
	else if(!target.Adjacent(user))
		return
	if(target == user)
		return
	if(user.incapacitated())
		return
	if(!get_location_accessible(user, BODY_ZONE_PRECISE_MOUTH, grabs="other"))
		if(!HAS_TRAIT(user, TRAIT_BITERHELM))
			to_chat(user, span_warning("My mouth is blocked."))
			return
	if(HAS_TRAIT(user, TRAIT_NO_BITE))
		to_chat(user, span_warning("I can't bite."))
		return
	if(!user_species || (user_species && !user_species.headless))
		user.face_atom(target)
	if(iscarbon(user))
		var/mob/living/carbon/carbon_user = user
		var/obj/item/grabbing/bite/bitey = carbon_user.get_mouth_contents()
		if(istype(bitey))
			bitey.bitelimb(carbon_user)
			. = ..()
			return
	user.changeNext_move(clickcd)
	if(!istype(target, /turf/open/water) || !user.is_gnoll_stalking())
		user.break_invisibility()
	if(iscarbon(target) && ishuman(user) && istype(user.rmb_intent, /datum/rmb_intent/weak) && (!user.cmode || !HAS_TRAIT(user, TRAIT_STRONGBITE)))
		var/mob/living/carbon/victim = target
		var/mob/living/carbon/human/biter = user
		if(!biter.can_bite())
			to_chat(user, span_warning("My mouth has something in it."))
			return
		if(user.pulling != victim && !victim.lying_attack_check(user))
			return
		victim.playful_nibble(user, user.zone_selected)
		return
	target.onbite(user)
	. = ..()
	return

/atom/proc/onbite(mob/user)
	return

/mob/living/onbite(mob/living/carbon/human/user)
	return

/mob/living/proc/get_bite_damage(chewing = FALSE)
	var/damage = chewing ? get_punch_dmg() : STASTR / 2
	if(HAS_TRAIT(src, TRAIT_STRONGBITE))
		damage *= 2
	if(istype(rmb_intent, /datum/rmb_intent/weak))
		damage *= WEAK_STANCE_DMG_MULT
	return damage

/mob/living/carbon/proc/playful_nibble(mob/living/user, zone)
	var/obj/item/bodypart/limb = get_bodypart(zone)
	if(!limb || (zone == BODY_ZONE_PRECISE_NOSE && HAS_TRAIT(src, TRAIT_MISSING_NOSE)))
		to_chat(user, span_warning("Nothing to nibble."))
		return FALSE

	if(limb.body_zone == BODY_ZONE_TAUR)
		zone = BODY_ZONE_TAUR

	var/part
	switch(zone)
		if(BODY_ZONE_HEAD)
			part = "cheek"
		if(BODY_ZONE_PRECISE_SKULL)
			part = "forehead"
		if(BODY_ZONE_PRECISE_L_EYE)
			part = "left brow"
		if(BODY_ZONE_PRECISE_R_EYE)
			part = "right brow"
		if(BODY_ZONE_PRECISE_MOUTH)
			part = "lip"
		if(BODY_ZONE_PRECISE_NECK)
			part = "neck"
		if(BODY_ZONE_PRECISE_STOMACH)
			part = "belly"
		if(BODY_ZONE_L_LEG)
			part = "left thigh"
		if(BODY_ZONE_R_LEG)
			part = "right thigh"
		if(BODY_ZONE_TAUR)
			part = "taur body"
		else
			part = parse_zone(zone)

	playsound(user, 'sound/gore/flesh_eat_01.ogg', 30)
	if(part)
		visible_message(span_emote("[user] playfully nibbles [src]'s [part]."), span_emote("[user] playfully nibbles my [part]."))
	else
		visible_message(span_emote("[user] playfully nibbles [src]."), span_emote("[user] playfully nibbles me."))
	return TRUE

/// Initial bite on target
/mob/living/carbon/onbite(mob/living/carbon/human/user)
	if(HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, span_warning("I don't want to harm [src]!"))
		return FALSE
	if(mind && user.has_status_effect(/datum/status_effect/debuff/deadite_grace))
		to_chat(user, span_warning("Ah, Lux... I calm down considerably, but my hunger only increases."))
		user.remove_status_effect(/datum/status_effect/debuff/deadite_grace)
	if(!user.can_bite())
		to_chat(user, span_warning("My mouth has something in it."))
		return FALSE

	if(user != src && user.client && has_status_effect(/datum/status_effect/debuff/deadite_grace))
		remove_status_effect(/datum/status_effect/debuff/deadite_grace)

	var/datum/intent/bite/bitten = new()
	if(checkdefense(bitten, user))
		return FALSE

	if(user.pulling != src)
		if(!lying_attack_check(user))
			return FALSE

	var/def_zone = check_zone(user.zone_selected)
	var/obj/item/bodypart/affecting = get_bodypart(def_zone)
	if(!affecting)
		to_chat(user, span_warning("Nothing to bite."))
		return

	next_attack_msg.Cut()

	user.do_attack_animation(src, "bite")
	playsound(user, 'sound/gore/flesh_eat_01.ogg', 100)
	var/nodmg = FALSE
	var/dam2do = user.get_bite_damage()
	if(!HAS_TRAIT(user, TRAIT_STRONGBITE))
		if(!affecting.has_wound(/datum/wound/bite))
			nodmg = TRUE
	if(!nodmg)
		var/armor_block = run_armor_check(user.zone_selected, "stab",blade_dulling=BCLASS_BITE)
		var/did_bite_damage = apply_damage(dam2do, BRUTE, def_zone, armor_block, user)
		if(did_bite_damage)
			animate_hit_flinch(user)
		if(!did_bite_damage)
			nodmg = TRUE
			next_attack_msg += span_warning("Armor stops the damage.")
		else if(!nodmg && (HAS_TRAIT(user, TRAIT_VAMPBITE)))
			var/ramount = 15
			var/rid = /datum/reagent/vampsolution
			reagents.add_reagent(rid, ramount)
			rid = /datum/reagent/vampsolution
	if(!nodmg)
		record_assassin_mark_hit(user)
		affecting.bodypart_attacked_by(BCLASS_BITE, dam2do, user, user.zone_selected, crit_message = TRUE)
	visible_message(span_danger("[user] bites [src]'s [parse_zone(user.zone_selected)]![next_attack_msg.Join()]"), \
					span_userdanger("[user] bites my [parse_zone(user.zone_selected)]![next_attack_msg.Join()]"))

	next_attack_msg.Cut()
//nodmg if they don't have an open wound
//nodmg if we don't have strongbite
//nodmg if our teeth can't break through their armour
	if(!nodmg)
		playsound(src, "smallslash", 100, TRUE, -1)
		if(ishuman(src) && user.mind)
			var/mob/living/carbon/human/bite_victim = src
			/*
				WEREWOLF FEEDING VIA BITE
			*/
			if(istype(user.dna.species, /datum/species/werewolf))
				if(HAS_TRAIT(src, TRAIT_SILVER_BLESSED))
					to_chat(user, span_warning("BLEH! [bite_victim] tastes of SILVER!"))
				else
					if(prob(30))
						user.werewolf_feed(bite_victim, 10)
			if(istype(user.dna.species, /datum/species/gnoll))
				if(prob(30))
					user.gnoll_feed(bite_victim, 10)
			if(istype(user.dna.species, /datum/species/dragon))
				if(prob(30))
					user.dragon_feed(bite_victim, 30)
			/*
				ZOMBIE INFECTION VIA BITE
			*/
			if(user.is_risen_deadite())
				if(bite_victim.zombie_infect_attempt())   // infect_attempt on bite
					to_chat(user, span_danger("You feel your gift trickling from your mouth into [bite_victim]'s wound..."))

	var/obj/item/grabbing/bite/B = new()
	if(user.hold_bite(B))
		var/used_limb = src.find_used_grab_limb(user)
		B.name = "[src]'s [parse_zone(used_limb)]"
		var/obj/item/bodypart/BP = get_bodypart(check_zone(used_limb))
		LAZYADD(BP.grabbedby, B)
		B.grabbed = src
		B.grabbee = user
		B.limb_grabbed = BP
		B.sublimb_grabbed = used_limb
		B.update_grabbed_spell_hud()
		if(user.npc_ai_active())
			B.show_grab_balloon()

		lastattacker = user.real_name
		lastattackerckey = user.ckey
		lastattacker_weakref = WEAKREF(user)
		if(mind)
			mind.attackedme[user.real_name] = world.time
		log_combat(user, src, "bit")
	return TRUE

/// Items actually held between the teeth, independent of a cosmetic scarf.
/mob/living/carbon/proc/get_mouth_contents() as /obj/item
	var/obj/item/clothing/head/roguetown/scarf/windy/scarf = mouth
	if(istype(scarf))
		return scarf.held_bite
	return mouth

/mob/living/carbon/human/proc/hold_bite(obj/item/grabbing/bite/bite)
	var/obj/item/clothing/head/roguetown/scarf/windy/scarf = mouth
	if(!istype(scarf))
		equip_to_slot_or_del(bite, SLOT_MOUTH)
		return mouth == bite
	if(scarf.held_bite || (!get_bodypart(BODY_ZONE_HEAD) && !isdullahan(src)))
		qdel(bite)
		return FALSE
	scarf.held_bite = bite
	// The scarf has cosmetic storage. Keep the abstract grab on the wearer.
	bite.forceMove(src)
	update_action_buttons_icon()
	return TRUE

/obj/item/grabbing/bite/Destroy()
	var/obj/item/clothing/head/roguetown/scarf/windy/scarf = grabbee?.mouth
	if(istype(scarf) && scarf.held_bite == src)
		scarf.held_bite = null
		if(!QDELETED(grabbee))
			grabbee.update_action_buttons_icon()
	return ..()

// Checking if the unit can bite
/mob/living/carbon/human/proc/can_bite(obj/item/grabbing/bite/held_bite)
	var/obj/item/mouth_item = get_mouth_contents()
	if(mouth_item != held_bite && mouth_item?.muteinmouth)
		return FALSE
	for(var/obj/item/grabbing/grab in grabbedby) // Grabbed by the mouth
		if(grab.sublimb_grabbed == BODY_ZONE_PRECISE_MOUTH)
			return FALSE

	return TRUE

/obj/item/grabbing/bite
	name = "bite"
	icon_state = "bite"
	d_type = "stab"
	slot_flags = ITEM_SLOT_MOUTH
	bleed_suppressing = 1
	var/last_drink

/obj/item/grabbing/bite/valid_check()
	// We require adjacency to count the grab as valid
	if(!grabbee || !grabbed)
		qdel(src)
		return FALSE

	if(isdullahan(grabbee) && ishuman(grabbed))
		var/mob/living/carbon/human/target = grabbed
		var/mob/living/carbon/human/user_human = grabbee

		var/datum/species/dullahan/user_species = user_human.dna.species
		var/obj/item/bodypart/head/dullahan/user_head = user_species.my_head

		if(!user_species.headless && user_human.Adjacent(target))
			return TRUE
		else if(user_species.headless && (get_turf(user_head) == get_turf(target) || target.is_holding(user_head)))
			return TRUE
	else if(grabbee.Adjacent(grabbed))
		return TRUE
	grabbee.stop_pulling(FALSE)
	qdel(src)
	return FALSE

/obj/item/grabbing/bite/Click(location, control, params)
	var/list/modifiers = params2list(params)
	if(!valid_check())
		return
	if(iscarbon(usr))
		var/mob/living/carbon/C = usr
		if(C != grabbee || C.incapacitated() || C.stat == DEAD)
			qdel(src)
			return 1
		if(modifiers["right"])
			qdel(src)
			return 1
		var/_y = text2num(params2list(params)["icon-y"])
		if(_y>=17)
			bitelimb(C)
		else
			drinklimb(C)
	return 1

///Chewing after bite
///User is the one biting.
/obj/item/grabbing/bite/proc/bitelimb(mob/living/carbon/human/user) //implies limb_grabbed and sublimb are things
	if(!istype(user) || user.get_mouth_contents() != src)
		return FALSE
	var/datum/species/dullahan/user_species
	if(isdullahan(user))
		user_species = user.dna.species
	if(user_species && ishuman(grabbed))
		var/mob/living/carbon/human/target_human = grabbed
		var/obj/item/bodypart/head/dullahan/user_head = user_species.my_head

		var/same_tile = (get_turf(user_head) == get_turf(target_human))
		var/head_close = target_human.is_holding(user_head) || same_tile
		if((user_species.headless && !head_close) || (!user_species.headless && !target_human.Adjacent(user)))
			qdel(src)
			return
	else if(!user.Adjacent(grabbed))
		qdel(src)
		return
	if(world.time <= user.next_move)
		return
	if(HAS_TRAIT(user, TRAIT_NO_BITE))
		to_chat(user, span_warning("I can't bite."))
		return FALSE
	if(!user.can_bite(src))
		to_chat(user, span_warning("My mouth is blocked."))
		return FALSE
	if(!HAS_TRAIT(user, TRAIT_BITERHELM))
		if(user_species?.headless)
			var/obj/item/bodypart/head/dullahan/detached_head = user_species.my_head
			if(QDELETED(detached_head))
				return FALSE
			for(var/slot in detached_head.head_items)
				var/obj/item/gear = detached_head.head_items[slot]
				if(gear?.surgery_cover && zone2covered(BODY_ZONE_PRECISE_MOUTH, gear.body_parts_covered_dynamic))
					to_chat(user, span_warning("My mouth is blocked."))
					return FALSE
		else if(!get_location_accessible(user, BODY_ZONE_PRECISE_MOUTH, ignored_item = src))
			to_chat(user, span_warning("My mouth is blocked."))
			return FALSE

	user.changeNext_move(CLICK_CD_GRABBING)
	user.break_invisibility()
	var/mob/living/carbon/C = grabbed
	var/armor_block = C.run_armor_check(sublimb_grabbed, d_type, armor_penetration = BLUNT_DEFAULT_PENFACTOR)
	var/damage = user.get_bite_damage(chewing = TRUE)
	C.next_attack_msg.Cut()
	user.do_attack_animation(C, "bite")
	if(C.apply_damage(damage, BRUTE, limb_grabbed, armor_block))
		C.record_assassin_mark_hit(user)
		C.animate_hit_flinch(user)
		playsound(C.loc, "smallslash", 100, FALSE, -1)
		var/datum/wound/caused_wound = limb_grabbed.bodypart_attacked_by(BCLASS_BITE, damage, user, sublimb_grabbed, crit_message = TRUE)
		if(user.mind && caused_wound)
			/*
				WEREWOLF FEEDING VIA CHEW
			*/
			if(istype(user.dna.species, /datum/species/werewolf))
				if(HAS_TRAIT(C, TRAIT_SILVER_BLESSED))
					to_chat(user, span_warning("BLEH! [C] tastes of SILVER!"))
				else
					if(prob(30))
						user.werewolf_feed(C, 10)

			/*
				ZOMBIE CHEW. ZOMBIFICATION
			*/
			if(user.is_risen_deadite())
				var/existing_zombie = C.is_risen_deadite() || C.mind?.has_antag_datum(/datum/antagonist/zombie) // Already risen, or already pending
				if(!existing_zombie && caused_wound?.zombie_infect_attempt(user))   // infect_attempt on wound
					to_chat(user, span_danger("You feel your gift trickling into [C]'s wound...")) //message to the zombie they infected the target

			if(HAS_TRAIT(user, TRAIT_VENOMOUS))
				user.inject_bite_venom(C)

/*
	Code below is for a zombie smashing the brains of unit. The code expects the brain to be part of the head which is not the case with AP. Kept for posterity in case it's used in an overhaul.
*/
/*			if(user.mind.has_antag_datum(/datum/antagonist/zombie))
				var/mob/living/carbon/human/H = C
				if(istype(H))
					INVOKE_ASYNC(H, TYPE_PROC_REF(/mob/living/carbon/human, zombie_infect_attempt))
				if(C.stat)
					if(istype(limb_grabbed, /obj/item/bodypart/head))
						var/obj/item/bodypart/head/HE = limb_grabbed
						if(HE.brain)
							QDEL_NULL(HE.brain)
							C.visible_message("<span class='danger'>[user] consumes [C]'s brain!</span>", \
								"<span class='userdanger'>[user] consumes my brain!</span>", "<span class='hear'>I hear a sickening sound of chewing!</span>", COMBAT_MESSAGE_RANGE, user)
							to_chat(user, "<span class='boldnotice'>Braaaaaains!</span>")
							if(!user.mob_timers["zombie_tri"])
								user.mob_timers["zombie_tri"] = world.time
							playsound(C.loc, 'sound/combat/fracture/headcrush (2).ogg', 100, FALSE, -1)
							return*/
	else
		C.next_attack_msg += " <span class='warning'>Armor stops the damage.</span>"
	C.visible_message(span_danger("[user] bites [C]'s [parse_zone(sublimb_grabbed)]![C.next_attack_msg.Join()]"), \
					span_userdanger("[user] bites my [parse_zone(sublimb_grabbed)]![C.next_attack_msg.Join()]"), span_hear("I hear a sickening sound of chewing!"), COMBAT_MESSAGE_RANGE, user)
	to_chat(user, span_danger("I bite [C]'s [parse_zone(sublimb_grabbed)].[C.next_attack_msg.Join()]"))
	C.next_attack_msg.Cut()
	log_combat(user, C, "limb chewed [sublimb_grabbed] ")

/mob/living/carbon/human/proc/inject_bite_venom(mob/living/carbon/target)
	var/requires_consent = bite_venom != /datum/reagent/lam_venom || HAS_TRAIT_FROM(src, TRAIT_VENOMOUS, TRAIT_VIRTUE)
	if(requires_consent && (target.client || target.mind?.key) && !target.client?.prefs?.venomous_bites)
		to_chat(src, span_warning("My venom has no effect on them."))
		return FALSE
	if(bite_venom == /datum/reagent/consumable/ethanol/beer/emberwine)
		var/mob/living/carbon/human/recipient = target
		if(!istype(recipient) || !recipient.sexcon || !recipient.client?.prefs?.sexable)
			return FALSE
	var/reagent_type = bite_venom
	if(reagent_type == /datum/reagent/sleep_powder/bite && target.cmode)
		reagent_type = /datum/reagent/sleep_powder/bite/combat
	var/dose = reagent_type == /datum/reagent/toxin/spidervenom_paralytic ? 1 : STACON / 4
	if(!target.reagents?.add_reagent(reagent_type, dose))
		return FALSE
	to_chat(src, span_necrosis("You inject venom into [target]!"))
	return TRUE

/// Drinks from a bleeding limb after Click validates the bite grab and its owner.
/obj/item/grabbing/bite/proc/drinklimb(mob/living/user)
	if(!limb_grabbed.get_bleed_rate())
		to_chat(user, span_warning("Sigh. It's not bleeding."))
		return

	user.break_invisibility()

	if(HAS_TRAIT(user, TRAIT_VAMPBITE))
		if(isliving(grabbed))
			var/mob/living/victim = grabbed
			if(!victim.has_status_effect(/datum/status_effect/debuff/kiss_ecstasy))
				victim.apply_status_effect(/datum/status_effect/debuff/kiss_ecstasy)

	user.drinksomeblood(grabbed, sublimb_grabbed)
