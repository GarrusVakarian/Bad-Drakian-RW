//Base hammer type. (Wood / Iron / Steel)
/obj/item/rogueweapon/hammer
	twirly = SKILL_LEVEL_EXPERT
	abstract_type = /obj/item/rogueweapon/hammer
	force = 21
	possible_item_intents = list(/datum/intent/mace/strike, /datum/intent/mace/smash)
	name = "template hammer"
	desc = "If you see this - scream, cry, piss, run, shit yourself, then report it to a dev. Shouldn't be here."
	icon_state = "hammer"
	icon = 'icons/roguetown/weapons/tools.dmi'
	sharpness = IS_BLUNT
	//dropshrink = 0.8
	wlength = WLENGTH_SHORT
	slot_flags = ITEM_SLOT_HIP
	w_class = WEIGHT_CLASS_NORMAL
	associated_skill = /datum/skill/combat/maces
	smeltresult = /obj/item/ash
	grid_width = 32
	grid_height = 64
	var/quality = 1
	is_tool = TRUE

/obj/item/rogueweapon/hammer/twirl_user_skill(mob/living/user)
	return max(
		user.get_skill_level(/datum/skill/combat/maces),
		user.get_skill_level(/datum/skill/craft/blacksmithing),
		user.get_skill_level(/datum/skill/craft/weaponsmithing),
		user.get_skill_level(/datum/skill/craft/armorsmithing),
		user.get_skill_level(/datum/skill/craft/carpentry),
	)

/obj/item/rogueweapon/hammer/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Use a hammer on eligible damaged equipment to repair it. Some repairs require an anvil or table and the appropriate crafting skill.")
	. += span_info("Damaged structures may also be repairable with a hammer; requirements depend on the structure.")
	. += span_info("Twirling uses your highest Maces, Blacksmithing, Weaponsmithing, Armorsmithing or Carpentry skill.")

/obj/item/rogueweapon/hammer/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -4,"nx" = -5,"ny" = -4,"wx" = -5,"wy" = -3,"ex" = 7,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.5,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/hammer/proc/repair_detached_prosthetic(obj/item/bodypart/limb, mob/living/user, repair_percent)
	if(!limb.needs_prosthetic_repair())
		to_chat(user, span_warning("There is nothing to repair on [limb]."))
		return
	var/skill = user.get_skill_level(limb.anvilrepair)
	var/repair_fraction = skill ? repair_percent * skill : repair_percent * 0.4
	while(limb.needs_prosthetic_repair())
		if(!do_after(user, 0.6 SECONDS, target = limb))
			return
		if(QDELETED(src) || QDELETED(limb) || QDELETED(user) || !user.is_holding(src) || user.cmode || !user.Adjacent(limb) || limb.owner || !limb.is_repairable_prosthetic())
			return
		var/restored = limb.repair_prosthetic(limb.max_integrity * repair_fraction, 10, 10, skill ? 20 : 10)
		playsound(src, 'sound/items/bsmith3.ogg', 100, FALSE)
		user.mind?.add_sleep_experience(limb.anvilrepair, restored / 2)

/obj/item/rogueweapon/hammer/attack_hand(mob/living/user)
	if(HAS_TRAIT(user, TRAIT_CURSE_MALUM))
		to_chat(user, span_warning("Your cursed hands burn at the touch of the hammer!"))
		user.freak_out()
		return
	. = ..()


/obj/item/rogueweapon/hammer/attack_obj(obj/attacked_object, mob/living/user)
	if(!isliving(user) || !user.mind)
		return
	if(!user.cmode && user.doing)
		return
	var/mob/living/blacksmith = user
	var/repair_percent = 0.025 // 2.5% Repairing per hammer smack
	/// Repairing is MUCH better with an anvil!
	if(locate(/obj/machinery/anvil) in attacked_object.loc)
		repair_percent *= 2 // Double the repair amount if we're using an anvil
	var/exp_gained = 0

	if(isbodypart(attacked_object) && !user.cmode)
		var/obj/item/bodypart/limb = attacked_object
		if(limb.is_repairable_prosthetic() && !limb.owner)
			repair_detached_prosthetic(limb, user, repair_percent)
		return

	if(isitem(attacked_object) && !user.cmode)
		// basic principles: everybody repairs now at old squire level
		// however, if we're below journeyman, we can only field repair BROKEN objects to 60% integrity
		// skilled craftsmen can repair to 100% as usual
		var/obj/item/attacked_item = attacked_object
		if(!attacked_item.anvilrepair || (attacked_item.obj_integrity >= attacked_item.max_integrity) || !isturf(attacked_item.loc))
			return
		var/repair_skill = blacksmith.get_skill_level(attacked_item.anvilrepair)
		var/unskilled = repair_skill < SKILL_LEVEL_JOURNEYMAN
		var/integrity_percentage = attacked_item.max_integrity ? (attacked_item.obj_integrity / attacked_item.max_integrity) * 100 : 100 // some items have no integrity

		if(HAS_TRAIT(blacksmith, TRAIT_SQUIRE_REPAIR) || HAS_TRAIT(user, TRAIT_SELF_SUSTENANCE) || HAS_TRAIT(user, TRAIT_DWARF_REPAIR)) // squires are always considered skilled w/o other bonuses for the purposes of repair
			unskilled = FALSE

		if(!attacked_item.ontable(include_stumps = TRUE))
			to_chat(user, span_warning("I should put this on a table or an anvil first."))
			return

		if (unskilled && !attacked_item.obj_broken && attacked_item.shoddy_repair && integrity_percentage >= 60)
			to_chat(user, span_warning("I can't do anything else to fix this right now - I should see a skilled craftsman."))
			return

		if(repair_skill <= 0)
			if(locate(/obj/machinery/anvil) in attacked_object.loc)
				repair_percent = 0.035
			else if(attacked_item.ontable(include_stumps = TRUE))
				repair_percent = 0.015
			else
				repair_percent = 0.01
		else
			repair_percent *= blacksmith.get_skill_level(attacked_item.anvilrepair)

		playsound(src,'sound/items/bsmithfail.ogg', 40, FALSE)
		if(repair_percent)
			repair_percent *= attacked_item.max_integrity
			exp_gained = min(attacked_item.obj_integrity + repair_percent, attacked_item.max_integrity) - attacked_item.obj_integrity
			attacked_item.obj_integrity = min(attacked_item.obj_integrity + repair_percent, attacked_item.max_integrity)
			integrity_percentage = (attacked_item.obj_integrity / attacked_item.max_integrity) * 100
			if(repair_percent == 0.01) // If an inexperienced repair attempt has been successful
				to_chat(user, span_warning("You fumble your way into slightly repairing [attacked_item]."))
			else
				user.visible_message(span_info("[user] repairs [attacked_item]!"))
				if(attacked_item.body_parts_covered != attacked_item.body_parts_covered_dynamic)
					user.visible_message(span_info("[user] repairs [attacked_item]'s coverage!"))
					attacked_item.repair_coverage()
			if(attacked_item.obj_broken)
				var/do_fix = FALSE
				if (unskilled && integrity_percentage >= 60)
					attacked_item.shoddy_repair = TRUE
					blacksmith.visible_message(span_info("[blacksmith] finishes field-repairing [attacked_item]."))
					to_chat(user, span_warning("I should get this properly fixed by a skilled craftsman later."))
					do_fix = TRUE
				else if (!unskilled && integrity_percentage >= 100)
					if (attacked_item.shoddy_repair)
						attacked_item.shoddy_repair = FALSE
						to_chat(user, span_notice("My skilled hand has fully repaired this item."))
					do_fix = TRUE
				if (do_fix)
					attacked_item.obj_fix()
					return
			else if (!attacked_item.obj_broken && !unskilled && attacked_item.shoddy_repair && integrity_percentage >= 100)
				attacked_item.shoddy_repair = FALSE
				to_chat(user, span_notice("My skilled hand has fully repaired this item."))
			blacksmith.mind.add_sleep_experience(attacked_item.anvilrepair, exp_gained/2) //We gain as much exp as we fix divided by 2
			if(do_after(user, 0.6 SECONDS, target = attacked_object))
				attack_obj(attacked_object, user)
			return
		else
			user.visible_message(span_warning("[user] fumbles trying to repair [attacked_item]!"))
			if(do_after(user, 0.6 SECONDS, target = attacked_object))
				attack_obj(attacked_object, user)
			return

	if(isstructure(attacked_object) && !user.cmode)
		var/obj/structure/attacked_structure = attacked_object
		if(!attacked_structure.hammer_repair || !attacked_structure.max_integrity)
			return
		if(blacksmith.get_skill_level(attacked_structure.hammer_repair) <= 0)
			to_chat(user, span_warning("I don't know how to repair this.."))
			return
		repair_percent *= blacksmith.get_skill_level(attacked_structure.hammer_repair) * attacked_structure.max_integrity
		exp_gained = min(attacked_structure.obj_integrity + repair_percent, attacked_structure.max_integrity) - attacked_structure.obj_integrity
		attacked_structure.obj_integrity = min(attacked_structure.obj_integrity + repair_percent, attacked_structure.max_integrity)
		blacksmith.mind.add_sleep_experience(attacked_structure.hammer_repair, exp_gained) //We gain as much exp as we fix
		playsound(src,'sound/items/bsmithfail.ogg', 100, FALSE)
		user.visible_message(span_info("[user] repairs [attacked_structure]!"))
		if(attacked_object.obj_integrity <= attacked_object.max_integrity && do_after(user, 0.6 SECONDS, target = attacked_object))
			attack_obj(attacked_object, user)
		return

	. = ..()

/obj/item/rogueweapon/hammer/attack_hand(mob/living/user)
	if(HAS_TRAIT(user, TRAIT_CURSE_MALUM))
		to_chat(user, span_warning("Your cursed hands burn at the touch of the hammer!"))
		user.freak_out()
		return
	. = ..()

/obj/item/rogueweapon/hammer/attack(mob/living/M, mob/user)
	testing("attack")
	if(!user.cmode)
		hammerheal(M, user)
	else
		. = ..() //normal hit

/obj/item/rogueweapon/hammer/proc/hammerheal(mob/living/M, mob/user)
	if(!ishuman(M))
		return
	if(!isliving(user))
		return
	if(user.doing)
		return
	var/mob/living/carbon/human/patient = M
	var/zone = check_zone(user.zone_selected)
	var/obj/item/bodypart/prosthetic = patient.get_bodypart(zone)
	if(prosthetic?.is_repairable_prosthetic())
		if(!get_location_accessible(patient, zone))
			to_chat(user, span_warning("I need to uncover [prosthetic] to repair it."))
			return
		repair_attached_prosthetic(prosthetic, patient, user)
		return
	if(!M.can_inject(user, TRUE))
		return
	if(M.construct)
		var/mob/living/carbon/human/H = M
		var/obj/item/bodypart/affecting = H.get_bodypart(check_zone(user.zone_selected))
		if(!affecting)
			return
		var/datum/wound/integrity/integrity_wound = affecting.has_wound(/datum/wound/integrity)
		if(integrity_wound && H.has_construct_integrity() && H.has_status_effect(/datum/status_effect/debuff/integrity_rig))
			finish_integrity_repair(H, user, affecting, integrity_wound, zone)
			return
		if(user != H && istype(H.dna?.species, /datum/species/construct/metal))
			for(var/datum/wound/fracture/fracture in affecting.wounds)
				if(fracture.jury_rig_until > world.time && fracture.can_jury_rig(H, affecting))
					finish_jury_rig(H, user, affecting, fracture, zone)
					return

		while(affecting.get_damage() != 0 || length(affecting.wounds))
			var/used_time = 7 SECONDS
			if(M == user)
				to_chat(user, span_warning("Repairing myself is difficult..."))
				used_time += 3 SECONDS //repairing yourself as a golem is logistically going to be a lot more difficult than someone else doing it for you
			if(user.mind)
				used_time -= (user.get_skill_level(/datum/skill/craft/engineering) * 10)
			playsound(loc, 'sound/items/bsmith1.ogg', 100, FALSE)
			if(!do_mob(user, M, used_time))
				return
			playsound(loc, 'sound/items/bsmith4.ogg', 100, FALSE)

			var/brute_heal = (affecting.brute_dam / 2)+5 //scale golem healing based on how much damage the limb has so we're not hammering a super damaged golem for years but also not fully healing them in 7 seconds
			var/burn_heal = (affecting.burn_dam / 2)+5 //also keep in mind that this is healing one body part's damage, rather than the entire body's damage at once
			affecting.heal_damage(brute_heal, burn_heal)

			if(affecting.brute_dam == 0 && affecting.burn_dam == 0)
				affecting.heal_wounds(20)//heal wounds twice as fast if there's no other damage to patch up
			else
				affecting.heal_wounds(10) // Other heal are far more powerful and can heal skullcrack in 15 hits instead of 75

			H.update_damage_overlays()

			if(M == user)
				user.visible_message(span_notice("[user] hammers [user.p_their()] [affecting.name]."), span_notice("I hammer my [affecting.name]."))
			else
				user.visible_message(span_notice("[user] hammers [M]'s [affecting.name]."), span_notice("I hammer [M]'s [affecting.name]."))
		if(affecting.get_damage() == 0 && !length(affecting.wounds))//if the bodypart has no damage nor wounds on it...
			if(M == user)
				to_chat(user, span_warning("My [affecting.name] is undamaged."))
			else
				to_chat(user, span_warning("[M]'s [affecting.name] is undamaged."))
			return
	else //Non-construct.
		to_chat(user, span_warning("I can't tinker on living flesh!"))

/// An assistant seats the brace with a decisive strike, repairing just the braced fracture.
/obj/item/rogueweapon/hammer/proc/finish_jury_rig(mob/living/carbon/human/patient, mob/living/repairer, obj/item/bodypart/part, datum/wound/fracture/fracture, zone)
	if(!get_location_accessible(patient, zone))
		to_chat(repairer, span_warning("I need to uncover the brace first."))
		return
	var/brace_expiry = fracture.jury_rig_until
	if(!do_mob(repairer, patient, 4 SECONDS))
		return
	if(QDELETED(src) || QDELETED(repairer) || QDELETED(fracture) || !fracture.can_jury_rig(patient, part))
		return
	if(repairer.get_active_held_item() != src || repairer.cmode || repairer.incapacitated() || !repairer.Adjacent(patient) || check_zone(repairer.zone_selected) != zone)
		return
	if(brace_expiry <= world.time || fracture.jury_rig_until != brace_expiry || patient.get_bodypart(zone) != part || !get_location_accessible(patient, zone) || !patient.can_inject(repairer, TRUE))
		return
	if(patient.is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed) || (HAS_TRAIT(patient, TRAIT_SILVER_WEAK) && patient.is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder)))
		return
	fracture.jury_rig_until = 0
	fracture.heal_wound(fracture.whp)
	patient.update_damage_overlays()
	playsound(patient, 'sound/items/bsmith4.ogg', 60, TRUE)
	repairer.visible_message(span_notice("[repairer] hammers the brace into place on [patient]'s [part.name]."), span_notice("I hammer the brace into place and repair the fracture."))
	to_chat(patient, span_notice("[repairer] hammers my brace into place, repairing the fracture."))

/obj/item/rogueweapon/hammer/proc/repair_attached_prosthetic(obj/item/bodypart/limb, mob/living/carbon/human/patient, mob/living/repairer)
	if(!limb.needs_prosthetic_repair())
		to_chat(repairer, span_warning("[limb] is undamaged."))
		return
	var/skill = repairer.get_skill_level(limb.anvilrepair)
	var/used_time = skill ? 7 SECONDS - skill * 1 SECONDS : 10 SECONDS
	if(patient == repairer)
		used_time += 3 SECONDS
	to_chat(repairer, span_notice("I begin repairing [limb]."))
	while(limb.needs_prosthetic_repair())
		playsound(src, 'sound/items/bsmith1.ogg', 100, FALSE)
		if(!do_mob(repairer, patient, used_time))
			return
		if(QDELETED(src) || QDELETED(patient) || QDELETED(repairer) || QDELETED(limb) || limb.owner != patient || !limb.is_repairable_prosthetic() || !repairer.is_holding(src) || repairer.cmode)
			return
		if((repairer != patient && !repairer.Adjacent(patient)) || !get_location_accessible(patient, limb.body_zone) || !limb.needs_prosthetic_repair())
			return
		var/previous_damage = limb.get_damage()
		var/datum/wound/jammed/jam = limb.has_wound(/datum/wound/jammed)
		var/restored = limb.repair_prosthetic(limb.max_integrity * 0.05, skill ? limb.brute_dam / 2 + 5 : 10, skill ? limb.burn_dam / 2 + 5 : 10, skill ? 20 : 5)
		if(!restored && limb.get_damage() == previous_damage && !jam)
			return
		patient.update_damage_overlays()
		playsound(src, 'sound/items/bsmith4.ogg', 100, FALSE)
		repairer.visible_message(span_notice("[repairer] repairs [patient]'s [limb]."), span_notice("I repair [limb]."))


/obj/item/rogueweapon/hammer/wood	// wood hammer (mallet)
	name = "wooden mallet"
	desc = "A wooden mallet is an artificers second best friend! But it may also come in handy to a smith..."
	icon_state = "hammer_w"
	force = 16

/obj/item/rogueweapon/hammer/stone	// stone hammer
	name = "stone hammer"
	desc = "A makeshift hammer, made with a crudly chisled-down rock."
	icon_state = "hammer_r"
	force = 18
	max_integrity = 15

/obj/item/rogueweapon/hammer/ancient
	name = "ancient hammer"
	desc = "A hammer of polished gilbronze. Remade masterfully upon a smooth handle, it shall make forth the armaments of HER legionnaries and great works..."
	icon_state = "ahammer"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/hammer/ancient/decrepit
	name = "decrepit hammer"
	desc = "A hammer of wrought bronze. It has pounded out the beginning of a thousand legacies; of humble adventurers, of noble legionnaires, and of foolish heroes."
	force = 12
	max_integrity = 10

/obj/item/rogueweapon/hammer/bronze
	name = "bronze hammer"
	desc = "'I've been gripping this thing since before I could even walk - I didn't choose this, this is who I am. I just strike it. I don't think.' </br>'I spent my youth desperate to forge a better sword, become a more skilled smith, before I knew it..' </br>'I was old.' </br>'I don't even know what the hell I strike the iron for. But there is still one thing I like about it..' </br>'..the sparks. I like seeing sparks.. ..breathtaking, life, bursting before my eyes for just a moment..'"
	icon_state = "hammer_bronze"
	smeltresult = /obj/item/ingot/bronze
	force = 24
	max_integrity = 300

/obj/item/rogueweapon/hammer/copper
	name = "copper hammer"
	desc = "A copper hammer, slightly better than a stone hammer."
	icon_state = "hammer_c"
	force = 20
	max_integrity = 100

/obj/item/rogueweapon/hammer/iron	// iron hammer
	name = "hammer"
	desc = "Each strikes reverberate loudly chanting war!"
	icon_state = "hammer_i"
	smeltresult = /obj/item/ingot/iron

/obj/item/rogueweapon/hammer/steel	// steel hammer
	name = "claw hammer"
	desc = "Steel to drive the iron nail without mercy."
	icon_state = "hammer_s"
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/hammer/blacksteel
	force = 28
	name = "blacksteel hammer"
	desc = "A hammer made of blacksteel, to drive even the hardest metals into submission."
	icon = 'icons/roguetown/weapons/tools.dmi'
	icon_state = "bs_masterhammer"
	item_state = "bs_masterhammer"
	quality = 2
	max_integrity = 450
	smeltresult = /obj/item/ingot/blacksteel

/obj/item/rogueweapon/hammer/blacksteel/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -4,"nx" = -5,"ny" = -4,"wx" = -5,"wy" = -3,"ex" = 7,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.5,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/*
/obj/item/rogueweapon/hammer/steel/attack_turf(turf/T, mob/living/user)
	if(!user.cmode)
		if(T.hammer_repair && T.max_integrity && !T.obj_broken)
			var/repair_percent = 0.05
			if(user.mind)
				if(user.get_skill_level(I.hammer_repair) <= 0)
					to_chat(user, span_warning("I don't know how to repair this.."))
					return
				repair_percent = max(user.get_skill_level(I.hammer_repair) * 0.05, 0.05)
			repair_percent = repair_percent * I.max_integrity
			I.obj_integrity = min(obj_integrity+repair_percent, I.max_integrity)
			playsound(src,'sound/items/bsmithfail.ogg', 100, FALSE)
			user.visible_message(span_info("[user] repairs [I]!"))
			return
	..()
*/

/obj/item/rogueweapon/hammer/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -4,"nx" = -5,"ny" = -4,"wx" = -5,"wy" = -3,"ex" = 7,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.5,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/tongs
	force = 10
	possible_item_intents = list(/datum/intent/mace/strike)
	name = "tongs"
	desc = "A pair of iron jaws used to carry hot ingots."
	icon_state = "tongs"
	icon = 'icons/roguetown/weapons/tools.dmi'
	sharpness = IS_BLUNT
	//dropshrink = 0.8
	wlength = 10
	slot_flags = ITEM_SLOT_HIP
	tool_behaviour = TOOL_IMPROVISED_HEMOSTAT
	associated_skill = null
	var/obj/item/ingot/hingot = null
	var/hott = FALSE
	smeltresult = /obj/item/ingot/iron
	grid_width = 32
	grid_height = 64
	is_tool = TRUE

/obj/item/rogueweapon/tongs/examine(mob/user)
	. = ..()
	if(hott)
		. += span_warning("The tip is hot to the touch.")

/obj/item/rogueweapon/tongs/get_temperature()
	if(hott)
		return FIRE_MINIMUM_TEMPERATURE_TO_SPREAD
	return ..()

/obj/item/rogueweapon/tongs/fire_act(added, maxstacks)
	. = ..()
	hott = world.time
	update_icon()
	addtimer(CALLBACK(src, PROC_REF(make_unhot), world.time), 10 SECONDS)

/obj/item/rogueweapon/tongs/update_icon()
	. = ..()
	if(!hingot)
		icon_state = "[initial(icon_state)]"
	else
		if(hott)
			icon_state = "[initial(icon_state)]i1"
		else
			icon_state = "[initial(icon_state)]i0"

/obj/item/rogueweapon/tongs/proc/make_unhot(input)
	if(hott == input)
		hott = FALSE

/obj/item/rogueweapon/tongs/attack_self(mob/user)
	if(hingot)
		if(isturf(user.loc))
			hingot.forceMove(get_turf(user))
			hingot = null
			hott = FALSE
			update_icon()

/obj/item/rogueweapon/tongs/dropped()
	. = ..()
	if(hingot)
		hingot.forceMove(get_turf(src))
		hingot = null
	hott = FALSE
	update_icon()

/obj/item/rogueweapon/tongs/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -11,"sy" = -8,"nx" = 12,"ny" = -8,"wx" = -5,"wy" = -8,"ex" = 6,"ey" = -8,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 90,"sturn" = -90,"wturn" = -90,"eturn" = 90,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.7,"sx" = 5,"sy" = -4,"nx" = -5,"ny" = -4,"wx" = -5,"wy" = -3,"ex" = 7,"ey" = -4,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -45,"sturn" = 45,"wturn" = -45,"eturn" = 45,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.5,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/rogueweapon/tongs/stone
	name = "stone tongs"
	icon_state = "stonetongs"
	force = 5
	smeltresult = null
	max_integrity = 15

/obj/item/rogueweapon/tongs/stone/update_icon()
	. = ..()
	if(!hingot)
		icon_state = "stonetongs"
	else
		if(hott)
			icon_state = "stonetongsi1"
		else
			icon_state = "stonetongsi0"

/obj/item/rogueweapon/tongs/ancient
	name = "ancient tongs"
	desc = "Wrought gilbranze pincers the molten alloy, putting it before the anvil and hammer. Soon, it will fashion a new legacy; one unmarred by this dogmatic millenia."
	force = 5
	max_integrity = 15
	icon_state = "atongs"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/tongs/blacksteel
	name = "blacksteel tongs"
	desc = "A pair of blacksteel jaws, almost certainly used as a sign of prestige."
	icon_state = "bs_tongs"
	wdefense = 6
	icon = 'icons/roguetown/weapons/tools.dmi'
	smeltresult = /obj/item/ingot/blacksteel
	force = 20
	max_integrity = 450

/obj/item/rogueweapon/tongs/blacksteel/update_icon()
	. = ..()
	if(!hingot)
		icon_state = "bs_tongs"
	else
		if(hott)
			icon_state = "bs_tongsi1"
		else
			icon_state = "bs_tongsi0"

/obj/item/rogueweapon/hammer/proc/finish_integrity_repair(mob/living/carbon/human/patient, mob/living/repairer, obj/item/bodypart/part, datum/wound/integrity/wound, zone)
/*	if(repairer == patient)
		to_chat(repairer, span_warning("I need someone else to hammer this brace into place."))
		return FALSE*/// Lets not guarentee that constructs will never heal, nobody plays artificer
	var/datum/status_effect/debuff/integrity_rig/brace = patient.has_status_effect(/datum/status_effect/debuff/integrity_rig)
	if(!brace)
		to_chat(repairer, span_warning("I need to brace the damaged conduit first."))
		return FALSE
	var/repair_zone = istype(wound, /datum/wound/integrity/neck) ? BODY_ZONE_PRECISE_NECK : zone
	if(!get_location_accessible(patient, repair_zone))
		to_chat(repairer, span_warning("I need to uncover [part] to repair it."))
		return FALSE
	if(!do_after(repairer, 4 SECONDS, target = patient))
		return FALSE
	if(QDELETED(src) || QDELETED(repairer) || QDELETED(patient) || QDELETED(wound) || wound.owner != patient || wound.bodypart_owner != part)
		return FALSE
	if(patient.stat == DEAD || !patient.has_construct_integrity() || repairer.get_active_held_item() != src || repairer.cmode || repairer.incapacitated())
		return FALSE
	if(patient.has_status_effect(/datum/status_effect/debuff/integrity_rig) != brace || patient.get_bodypart(zone) != part || check_zone(repairer.zone_selected) != zone)
		return FALSE
	if(!repairer.Adjacent(patient) || !(patient in view(1, repairer)) || !get_location_accessible(patient, repair_zone) || !patient.can_inject(repairer, TRUE))
		return FALSE
	qdel(wound)
	patient.remove_status_effect(/datum/status_effect/debuff/integrity_rig)
	patient.update_damage_overlays()
	playsound(patient, 'sound/items/bsmith4.ogg', 60, TRUE)
	repairer.visible_message(span_notice("[repairer] hammers the brace into place on [patient]'s [part.name]."), span_notice("I seat the brace and repair the damaged conduit."))
	return TRUE
