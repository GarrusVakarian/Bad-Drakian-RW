/obj/item/dildo
	name = "unfinished dildo"
	desc = "You have to finish it first."
	icon = 'modular/icons/obj/lewd/dildo.dmi'
	icon_state = "unfinished"
	item_state = "dildo"
	lefthand_file = 'modular/icons/mob/inhands/lewd/items_lefthand.dmi'
	righthand_file = 'modular/icons/mob/inhands/lewd/items_righthand.dmi'
	force = 1
	throwforce = 10
	w_class = WEIGHT_CLASS_TINY
	slot_flags = ITEM_SLOT_MOUTH
	obj_flags = CAN_BE_HIT
	sellprice = 1
	var/dildo_type = "human"
	var/dildo_size = "small"
	var/pleasure = 4
	var/can_custom = TRUE
	var/dildo_material
	var/is_attached_to_belt = FALSE // used to track attached toys so they can't be attached to more than one belt

/obj/item/dildo/New()
	. = ..()
	name = "unfinished [dildo_material] dildo"

/obj/item/dildo/attack_self(mob/living/user)
	. = ..()
	if(!istype(user))
		return
	if(can_custom)
		customize(user)

/obj/item/dildo/proc/customize(mob/living/user)
	if(!can_custom)
		return FALSE
	if(src && !user.incapacitated() && in_range(user,src))
		var/shape_choice = input(user, "Choose a shape for your dildo.","Dildo Shape") as null|anything in list("knotted", "human", "flared")
		if(src && shape_choice && !user.incapacitated() && in_range(user,src))
			dildo_type = shape_choice
	update_appearance()
	if(src && !user.incapacitated() && in_range(user,src))
		var/size_choice = input(user, "Choose a size for your dildo.","Dildo Size") as null|anything in list("small", "medium", "big")
		if(src && size_choice && !user.incapacitated() && in_range(user,src))
			dildo_size = size_choice
			switch(dildo_size)
				if("small")
					pleasure = 4
				if("medium")
					pleasure = 6
				if("big")
					pleasure = 8
	update_appearance()
	return TRUE

/obj/item/dildo/proc/update_appearance()
	icon_state = "dildo_[dildo_type]_[dildo_size]"
	name = "[dildo_size] [dildo_type] [dildo_material] dildo"
	desc = "To quench the woman's thirst."
	can_custom = FALSE

/obj/item/dildo/proc/can_wear_as_underwear(mob/living/user, mob/living/carbon/human/wearer)
	if(QDELETED(src) || QDELETED(user) || QDELETED(wearer) || user.incapacitated() || user.cmode)
		return FALSE
	if(user != wearer && (wearer.incapacitated() || wearer.cmode || !user.Adjacent(wearer)))
		return FALSE
	if(user.get_active_held_item() != src || is_attached_to_belt || wearer.underwear || wearer.chastity_device)
		return FALSE
	if(!wearer.get_bodypart(BODY_ZONE_CHEST) || !wearer.dna?.species || (NO_UNDERWEAR in wearer.dna.species.species_traits))
		return FALSE
	return get_location_accessible(wearer, BODY_ZONE_PRECISE_GROIN)

/obj/item/dildo/pre_attack(atom/target, mob/living/user, params)
	. = ..()
	if(. || !ishuman(user) || !ishuman(target) || user.zone_selected != BODY_ZONE_PRECISE_GROIN)
		return
	var/mob/living/carbon/human/wearer = target
	if(wearer.chastity_device)
		return
	if(!can_wear_as_underwear(user, wearer))
		var/warning = user == wearer ? "I can't wear [src] there right now." : "I can't put [src] on [wearer] right now."
		to_chat(user, span_warning(warning))
		return TRUE
	if(user == wearer)
		to_chat(user, span_notice("I start putting on [src]."))
	else
		user.visible_message(span_notice("[user] tries to put [src] on [wearer]..."))
	if(!do_after(user, 5 SECONDS, needhand = TRUE, target = wearer) || !can_wear_as_underwear(user, wearer))
		return TRUE
	if(user.transferItemToLoc(src, wearer) && !QDELETED(src) && loc == wearer)
		wearer.underwear = src
		wearer.queue_icon_update(PENDING_UPDATE_BODY)
	return TRUE

/obj/item/dildo/Moved(atom/oldloc, direction, forced)
	. = ..()
	if(oldloc != loc && ishuman(oldloc))
		var/mob/living/carbon/human/wearer = oldloc
		wearer.clear_worn_underwear(src)

/obj/item/dildo/Destroy()
	if(ishuman(loc))
		var/mob/living/carbon/human/wearer = loc
		wearer.clear_worn_underwear(src)
	return ..()

/obj/item/dildo/examine()
	. = ..()
	. += "[span_notice("It can be attached onto most belts and chastity devices.")]"
	. += span_info("With this in hand, target Groin and click yourself or someone else to equip it in the underwear slot. This takes 5 seconds.")

/obj/item/dildo/afterattack(atom/target, mob/user, proximity_flag, click_parameters)  // lets you mount the dildo directly onto a chastity device or belt by clicking on the mob wearing it with the dildo in hand
	. = ..()
	if(!proximity_flag || !ishuman(target))
		return
	var/mob/living/carbon/human/H = target
	var/obj/item/chastity/device = H.chastity_device
	if(!istype(device) || device.attached_toy || is_attached_to_belt)
		return
	if(!get_location_accessible(H, BODY_ZONE_PRECISE_GROIN))
		to_chat(user, span_warning("[H]'s groin is not accessible!"))
		return
	if(!user.transferItemToLoc(src, null))
		to_chat(user, span_warning("\The [src] is stuck to your hand!"))
		return
	if(device.attach_toy(src, user))
		user.visible_message(span_warning("[user] equips \the [src] onto [H]'s [device]."))

/obj/item/dildo/proc/do_silver_check(mob/living/victim)
	if(!is_silver || !HAS_TRAIT(victim, TRAIT_SILVER_WEAK))
		return
	SEND_SIGNAL(victim, COMSIG_FORCE_UNDISGUISE)
	var/datum/component/silverbless/blesscomp = GetComponent(/datum/component/silverbless)
	if(blesscomp?.is_blessed)
		if(!victim.has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder))
			to_chat(victim, span_danger("Silver rebukes my presence! My vitae smolders, and my powers wane!"))
		victim.adjust_fire_stacks(3, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
	else
		if(!victim.has_status_effect(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed))
			to_chat(victim, span_danger("Blessed silver rebukes my presence! These fires are lashing at my very soul!"))
		victim.adjust_fire_stacks(3, /datum/status_effect/fire_handler/fire_stacks/sunder)
	victim.ignite_mob()

/obj/item/dildo/wood
	color = "#7D4033"
	resistance_flags = FLAMMABLE
	dildo_material = "wooden"
	sellprice = 1

/obj/item/dildo/iron
	color = "#9EA48E"
	dildo_material = "iron"
	sellprice = 5

/obj/item/dildo/copper
	color = "#8C4734"
	dildo_material = "copper"
	sellprice = 5

/obj/item/dildo/steel
	color = "#9BADB7"
	dildo_material = "steel"
	sellprice = 10

/obj/item/dildo/bronze
	color = "#cbbf9a"
	dildo_material = "bronze"
	sellprice = 12

/obj/item/dildo/silver
	color = "#C6D5E1"
	dildo_material = "silver"
	sellprice = 30
	is_silver = TRUE

/obj/item/dildo/gold
	color = "#c4b651"
	dildo_material = "golden"
	sellprice = 50

/obj/item/dildo/blacksteel
	color = "#A2CBE3"
	dildo_material = "blacksteel"
	sellprice = 150
