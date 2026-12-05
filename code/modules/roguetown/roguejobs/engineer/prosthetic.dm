/obj/item/bodypart/proc/is_repairable_prosthetic()
	return status == BODYPART_ROBOTIC && !isnull(anvilrepair) && !!(body_part & (ARM_LEFT | ARM_RIGHT | LEG_LEFT | LEG_RIGHT))

/obj/item/bodypart/proc/needs_prosthetic_repair()
	return obj_integrity < max_integrity || get_damage() > 0 || has_wound(/datum/wound/jammed)

/// Applies one mechanical repair and returns the recovered item integrity.
/obj/item/bodypart/proc/repair_prosthetic(integrity_repair, brute_repair, burn_repair, jam_repair)
	if(!is_repairable_prosthetic())
		return 0
	var/restored = min(max_integrity - obj_integrity, integrity_repair)
	if(restored > 0)
		obj_integrity += restored
		if(obj_integrity == max_integrity && obj_broken)
			obj_fix()
	heal_damage(brute_repair, burn_repair, required_status = BODYPART_ROBOTIC)
	repair_jam(jam_repair)
	return max(0, restored)

/obj/item/bodypart/proc/prosthetic_attachment(mob/living/carbon/human/H, mob/user)
	if(!ishuman(H))
		return

	if(user.zone_selected != body_zone)
		to_chat(user, span_warning("[src] isn't the right type for [parse_zone(user.zone_selected)]."))
		return -1

	var/obj/item/bodypart/affecting = H.get_bodypart(check_zone(user.zone_selected))
	if(affecting)
		return

	if(user.temporarilyRemoveItemFromInventory(src))
		attach_limb(H)
		user.visible_message(span_notice("[user] attaches [src] to [H]."))
		return 1

/obj/item/contraption/bronzeprosthetic
	name = "bronze prosthetic"
	desc = "A prosthetic made of bronze. Use it in your hand to determine what limb it will function as."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prb_blank"

/obj/item/contraption/ironprosthetic
	name = "iron prosthetic"
	desc = "A prosthetic made of iron. Use it in your hand to determine what limb it will function as."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pri_blank"
	smeltresult = /obj/item/ingot/iron

/obj/item/contraption/steelprosthetic
	name = "steel prosthetic"
	desc = "A prosthetic made of steel. Use it in your hand to determine what limb it will function as."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prs_blank"
	smeltresult = /obj/item/ingot/steel

/obj/item/contraption/goldprosthetic
	name = "golden prosthetic"
	desc = "A prosthetic made of gold. Use it in your hand to determine what limb it will function as."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prc_blank"
	smeltresult = /obj/item/ingot/gold

/obj/item/contraption/bronzeprosthetic/attack_self(mob/user)
	. = ..()
	var/choice = input(user, "Choose the side and the limb") as null|anything in list("Left Arm", "Right Arm", "Left Leg", "Right Leg", "Cancel")
	switch(choice)
		if("Cancel")
			return
		if(null)
			return
		if("Left Arm")
			new /obj/item/bodypart/l_arm/prosthetic/bronzeleft(get_turf(src.loc))
			qdel(src)
			return
		if("Right Arm")
			new /obj/item/bodypart/r_arm/prosthetic/bronzeright(get_turf(src.loc))
			qdel(src)
			return
		if("Left Leg")
			new /obj/item/bodypart/l_leg/prosthetic/bronzeleft(get_turf(src.loc))
			qdel(src)
			return
		if("Right Leg")
			new /obj/item/bodypart/r_leg/prosthetic/bronzeright(get_turf(src.loc))
			qdel(src)
			return

/obj/item/contraption/ironprosthetic/attack_self(mob/user)
	. = ..()
	var/choice = input(user, "Choose the side and the limb") as null|anything in list("Left Arm", "Right Arm", "Left Leg", "Right Leg", "Cancel")
	switch(choice)
		if("Cancel")
			return
		if(null)
			return
		if("Left Arm")
			new /obj/item/bodypart/l_arm/prosthetic/iron(get_turf(src.loc))
			qdel(src)
			return
		if("Right Arm")
			new /obj/item/bodypart/r_arm/prosthetic/iron(get_turf(src.loc))
			qdel(src)
			return
		if("Left Leg")
			new /obj/item/bodypart/l_leg/prosthetic/iron(get_turf(src.loc))
			qdel(src)
			return
		if("Right Leg")
			new /obj/item/bodypart/r_leg/prosthetic/iron(get_turf(src.loc))
			qdel(src)
			return

/obj/item/contraption/steelprosthetic/attack_self(mob/user)
	. = ..()
	var/choice = input(user, "Choose the side and the limb") as null|anything in list("Left Arm", "Right Arm", "Left Leg", "Right Leg", "Cancel")
	switch(choice)
		if("Cancel")
			return
		if(null)
			return
		if("Left Arm")
			new /obj/item/bodypart/l_arm/prosthetic/steel(get_turf(src.loc))
			qdel(src)
			return
		if("Right Arm")
			new /obj/item/bodypart/r_arm/prosthetic/steel(get_turf(src.loc))
			qdel(src)
			return
		if("Left Leg")
			new /obj/item/bodypart/l_leg/prosthetic/steel(get_turf(src.loc))
			qdel(src)
			return
		if("Right Leg")
			new /obj/item/bodypart/r_leg/prosthetic/steel(get_turf(src.loc))
			qdel(src)
			return

/obj/item/contraption/goldprosthetic/attack_self(mob/user)
	. = ..()
	var/choice = input(user, "Choose the side and the limb") as null|anything in list("Left Arm", "Right Arm", "Left Leg", "Right Leg", "Cancel")
	switch(choice)
		if("Cancel")
			return
		if(null)
			return
		if("Left Arm")
			new /obj/item/bodypart/l_arm/prosthetic/gold(get_turf(src.loc))
			qdel(src)
			return
		if("Right Arm")
			new /obj/item/bodypart/r_arm/prosthetic/gold(get_turf(src.loc))
			qdel(src)
			return
		if("Left Leg")
			new /obj/item/bodypart/l_leg/prosthetic/gold(get_turf(src.loc))
			qdel(src)
			return
		if("Right Leg")
			new /obj/item/bodypart/r_leg/prosthetic/gold(get_turf(src.loc))
			qdel(src)
			return

/////     ARMS     /////

/obj/item/bodypart/l_arm/prosthetic/woodleft
	name = "wooden left arm"
	desc = "A left arm of wood."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pr_arm"
	item_state = "pr_arm"
	limb_material = "wood"
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC	//allows removals
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 40
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	sellprice = 30
	fingers = FALSE //can't swing weapons but can pick stuff up and punch
	anvilrepair = /datum/skill/craft/carpentry
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/l_arm/prosthetic/iron
	limb_material = "iron"
	name = "iron left arm"
	desc = "A left arm of iron."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pri_arm"
	prosthetic_prefix = "pri"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 150
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	brute_reduction = 5
	burn_reduction = 5
	sellprice = 30
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/iron

/obj/item/bodypart/l_arm/prosthetic/steel
	limb_material = "steel"
	name = "steel left arm"
	desc = "A left arm of steel."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prs_arm"
	prosthetic_prefix = "prs"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 200
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	brute_reduction = 10
	burn_reduction = 10
	sellprice = 40
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/steel

/obj/item/bodypart/l_arm/prosthetic/bronzeleft
	name = "bronze left arm"
	desc = "A replacement left arm, engineered out of bronze."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "bp_arm"
	prosthetic_prefix = "prs"
	limb_material = "bronze"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 220
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 350
	sellprice = 30
	fingers = TRUE // it acts like a normal arm
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/bronze
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/l_arm/prosthetic/gold
	limb_material = "gold"
	name = "golden left arm"
	desc = "A left arm of cogs and gold."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prc_arm"
	prosthetic_prefix = "prc"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 150
	w_class = WEIGHT_CLASS_BULKY
	max_integrity = 300
	fingers = TRUE
	sellprice = 70
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/gold

/obj/item/bodypart/l_arm/prosthetic
	static_icon = TRUE
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/l_arm/prosthetic/attack(mob/living/M, mob/user)
	prosthetic_attachment(M, user)

/obj/item/bodypart/r_arm/prosthetic/woodright
	name = "wooden right arm"
	desc = "A right arm of wood."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pr_arm"
	limb_material = "wood"
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 40
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	sellprice = 30
	fingers = FALSE //can't swing weapons but can pick stuff up and punch
	anvilrepair = /datum/skill/craft/carpentry
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/r_arm/prosthetic/iron
	limb_material = "iron"
	name = "iron right arm"
	desc = "A right arm of iron."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pri_arm"
	prosthetic_prefix = "pri"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 150
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	brute_reduction = 5
	burn_reduction = 5
	sellprice = 30
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/iron

/obj/item/bodypart/r_arm/prosthetic/steel
	limb_material = "steel"
	name = "steel right arm"
	desc = "A right arm of steel."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prs_arm"
	prosthetic_prefix = "prs"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 200
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	brute_reduction = 10
	burn_reduction = 10
	sellprice = 40
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/steel

/obj/item/bodypart/r_arm/prosthetic/bronzeright
	name = "bronze right arm"
	desc = "A replacement right arm, engineered out of bronze."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "bp_arm"
	prosthetic_prefix = "prs"
	limb_material = "bronze" // still need a different onmob sprite for bronze limbs brah
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 220
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 350
	sellprice = 30
	fingers = TRUE // it acts like a normal arm
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/bronze
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/r_arm/prosthetic/gold
	limb_material = "gold"
	name = "golden right arm"
	desc = "A right arm of cogs and gold."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prc_arm"
	prosthetic_prefix = "prc"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 150
	w_class = WEIGHT_CLASS_BULKY
	max_integrity = 300
	fingers = TRUE
	sellprice = 70
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/gold

/obj/item/bodypart/r_arm/prosthetic
	static_icon = TRUE
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/r_arm/prosthetic/attack(mob/living/M, mob/user)
	prosthetic_attachment(M, user)

/////     LEGS     /////

/obj/item/bodypart/l_leg/prosthetic
	static_icon = TRUE
	limb_material = "wood"
	name = "wooden left leg"
	desc = "A left leg made of wood."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pr_leg"
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 40
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	sellprice = 30
	anvilrepair = /datum/skill/craft/carpentry
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/l_leg/prosthetic/iron
	limb_material = "iron"
	name = "iron left leg"
	desc = "A left leg of iron."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pri_leg"
	prosthetic_prefix = "pri"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	max_damage = 150
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	organ_slowdown = 1.2
	brute_reduction = 5
	burn_reduction = 5
	sellprice = 30
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/iron

/obj/item/bodypart/l_leg/prosthetic/steel
	limb_material = "steel"
	name = "steel left leg"
	desc = "A left leg of steel."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prs_leg"
	prosthetic_prefix = "prs"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	max_damage = 200
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	organ_slowdown = 1.1
	brute_reduction = 10
	burn_reduction = 10
	sellprice = 40
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/steel

/obj/item/bodypart/l_leg/prosthetic/bronzeleft
	name = "bronze left leg"
	desc = "A replacement left leg, engineered out of bronze."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "bp_leg"
	prosthetic_prefix = "prs"
	limb_material = "bronze"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 220
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 350
	sellprice = 30
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/bronze

/obj/item/bodypart/l_leg/prosthetic/gold
	limb_material = "gold"
	name = "golden left leg"
	desc = "A left leg of cogs and gold."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prc_leg"
	prosthetic_prefix = "prc"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	max_damage = 150
	w_class = WEIGHT_CLASS_BULKY
	max_integrity = 300
	organ_slowdown = 0
	sellprice = 70
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/gold

/obj/item/bodypart/l_leg/prosthetic/attack(mob/living/M, mob/user)
	prosthetic_attachment(M, user)

/obj/item/bodypart/r_leg/prosthetic
	static_icon = TRUE
	limb_material = "wood"
	name = "wooden right leg"
	desc = "A right leg made of wood."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pr_leg"
	resistance_flags = FLAMMABLE
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 40
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	sellprice = 30
	anvilrepair = /datum/skill/craft/carpentry
	dismember_wound = /datum/wound/bruise/large

/obj/item/bodypart/r_leg/prosthetic/iron
	limb_material = "iron"
	name = "iron right leg"
	desc = "A right leg of iron."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "pri_leg"
	prosthetic_prefix = "pri"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 150
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	organ_slowdown = 1.2
	brute_reduction = 5
	burn_reduction = 5
	sellprice = 30
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/iron

/obj/item/bodypart/r_leg/prosthetic/steel
	limb_material = "steel"
	name = "steel right leg"
	desc = "A right leg of steel."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prs_leg"
	prosthetic_prefix = "prs"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 200
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 300
	organ_slowdown = 1.1
	brute_reduction = 10
	burn_reduction = 10
	sellprice = 40
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/steel

/obj/item/bodypart/r_leg/prosthetic/bronzeright
	name = "bronze right leg"
	desc = "A replacement right leg, engineered out of bronze."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "bp_leg"
	prosthetic_prefix = "prs"
	limb_material = "bronze"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	brute_reduction = 0
	burn_reduction = 0
	max_damage = 220
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = 350
	sellprice = 30
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/bronze

/obj/item/bodypart/r_leg/prosthetic/gold
	limb_material = "gold"
	name = "golden right leg"
	desc = "A right leg of cogs and gold."
	icon = 'icons/roguetown/items/misc.dmi'
	icon_state = "prc_leg"
	prosthetic_prefix = "prc"
	resistance_flags = FIRE_PROOF
	obj_flags = CAN_BE_HIT
	status = BODYPART_ROBOTIC
	static_icon = TRUE			//returns icon to initial icon state after removal under get_limb_icon
	max_damage = 150
	w_class = WEIGHT_CLASS_BULKY
	max_integrity = 300
	organ_slowdown = 0
	sellprice = 70
	anvilrepair = /datum/skill/craft/engineering
	smeltresult = /obj/item/ingot/gold

/obj/item/bodypart/r_leg/prosthetic/attack(mob/living/M, mob/user)
	prosthetic_attachment(M, user)

/obj/item/bodypart
	var/starting_prosthetic = FALSE

/obj/item/bodypart/get_real_price()
	if(starting_prosthetic)
		return 0
	return ..()

// A starting limb cannot be sold or used as a source of ingots.
/obj/item/bodypart/l_arm/prosthetic/woodleft/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/obj/item/bodypart/r_arm/prosthetic/woodright/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/obj/item/bodypart/l_leg/prosthetic/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/obj/item/bodypart/r_leg/prosthetic/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/obj/item/bodypart/l_arm/prosthetic/bronzeleft/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/obj/item/bodypart/r_arm/prosthetic/bronzeright/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/obj/item/bodypart/l_leg/prosthetic/bronzeleft/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/obj/item/bodypart/r_leg/prosthetic/bronzeright/fitted
	starting_prosthetic = TRUE
	sellprice = 0
	smeltresult = null

/proc/prosthetic_zone(limb_type)
	var/obj/item/bodypart/limb = limb_type
	return initial(limb.body_zone)

/datum/species/proc/can_fit_prosthetic(limb_type, taur = FALSE)
	var/obj/item/bodypart/prosthetic = limb_type
	var/is_bronze = initial(prosthetic.limb_material) == "bronze"
	if(!is_bronze && (istype(src, /datum/species/construct) || istype(src, /datum/species/ooze)))
		return FALSE
	var/zone = prosthetic_zone(limb_type)
	if(zone == BODY_ZONE_L_LEG || zone == BODY_ZONE_R_LEG)
		return !taur && !forced_taur && (is_bronze || !istype(src, /datum/species/harpy))
	return TRUE

/mob/living/carbon/human/proc/can_fit_starting_prosthetic(limb_type)
	if(istype(src, /mob/living/carbon/human/species/skeleton) || mind?.has_antag_datum(/datum/antagonist/skeleton))
		return FALSE
	if(!dna?.species?.can_fit_prosthetic(limb_type, !!get_taur_tail()))
		return FALSE
	var/zone = prosthetic_zone(limb_type)
	var/obj/item/bodypart/old_limb = get_bodypart(zone)
	if(!old_limb)
		return TRUE
	if(old_limb.body_zone != zone)
		return FALSE
	// Keep existing construct prosthetics
	return old_limb.is_organic_limb() || (construct && !old_limb.is_repairable_prosthetic())

/// Relace limb once. Leave already fit limbs.
/mob/living/carbon/human/proc/fit_starting_prosthetic(limb_type)
	if(!can_fit_starting_prosthetic(limb_type))
		return FALSE
	var/obj/item/bodypart/old_limb = get_bodypart(prosthetic_zone(limb_type))
	var/obj/item/bodypart/new_limb = new limb_type()
	if(old_limb && !old_limb.drop_limb(TRUE))
		qdel(new_limb)
		return FALSE
	if(!new_limb.attach_limb(src, TRUE))
		if(old_limb)
			old_limb.attach_limb(src, TRUE)
		qdel(new_limb)
		return FALSE
	qdel(old_limb)
	return TRUE
