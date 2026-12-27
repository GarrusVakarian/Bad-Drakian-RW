/obj/machinery/artificer_table
	name = "artificer table"
	desc = "An artificers wood work station, blessed by some odd machination, or perhaps... magic..."
	icon_state = "art_table"
	icon = 'icons/roguetown/misc/tables.dmi'
	var/obj/item/material
	var/mob/living/hammering_user
	damage_deflection = 25
	density = TRUE
	climbable = TRUE

/obj/item // This is probably a bad idea. Sorry...
	/// Artificers Recipe
	var/datum/artificer_recipe/artrecipe

/obj/machinery/artificer_table/examine(mob/user)
	. = ..()
	if(material)
		. += span_warning("There's a [initial(material.name)] ready to be worked.")

/obj/machinery/artificer_table/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("A Metal Construct or Doll can right-click the table and choose Repair and Recharge to restore energy and mend surface damage.")

/obj/machinery/artificer_table/verb/repair_and_recharge()
	set name = "Repair and Recharge"
	set src in oview(1)
	service_construct(usr)

/obj/machinery/artificer_table/proc/service_construct(mob/living/carbon/human/construct)
	if(!can_service_construct(construct))
		return
	if(!construct_needs_service(construct))
		to_chat(construct, span_info("My frame is undamaged and fully charged."))
		return
	to_chat(construct, span_notice("I begin repairing and recharging at [src]."))
	if(!do_after(construct, 10 SECONDS, target = src) || !can_service_construct(construct) || !construct_needs_service(construct))
		return
	construct.adjustBruteLoss(-12, updating_health = FALSE)
	construct.adjustFireLoss(-12, updating_health = FALSE)
	construct.updatehealth()
	construct.update_damage_overlays()
	construct.energy_add(construct.max_energy * 0.10, award_athletics_xp = FALSE)
	to_chat(construct, span_notice("[src] mends my frame and restores some of my energy."))

/obj/machinery/artificer_table/proc/can_service_construct(mob/living/carbon/human/construct)
	return !QDELETED(src) && ishuman(construct) && !QDELETED(construct) && construct.stat == CONSCIOUS && istype(construct.dna?.species, /datum/species/construct/metal) && !construct.cmode && construct.Adjacent(src)

/obj/machinery/artificer_table/proc/construct_needs_service(mob/living/carbon/human/construct)
	if(construct.energy < construct.max_energy)
		return TRUE
	if((construct.status_flags & GODMODE) || construct.is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder/blessed))
		return FALSE
	if(HAS_TRAIT(construct, TRAIT_SILVER_WEAK) && !construct.has_status_effect(STATUS_EFFECT_ANTIMAGIC) && construct.is_burning_with(/datum/status_effect/fire_handler/fire_stacks/sunder))
		return FALSE
	for(var/obj/item/bodypart/limb as anything in construct.bodyparts)
		if(limb.status == BODYPART_ORGANIC && limb.get_damage())
			return TRUE
	return FALSE

/obj/machinery/artificer_table/ui_interact(mob/living/user, datum/tgui/ui)
	if(isliving(user) && material)
		user.open_station_crafting(src, material)

/obj/machinery/artificer_table/attackby(obj/item/I, mob/living/user, params)
	if(istype(I, /obj/item/natural/wood/plank) || istype(I, /obj/item/ingot)||istype(I, /obj/item/rogueore)||istype(I, /obj/item/storage/backpack/rogue/satchel))
		if(!material)
			I.forceMove(src)
			material = I
			update_icon()
			return
	if(istype(I, /obj/item/rogueweapon/hammer))
		if(!material?.artrecipe || material.artrecipe.needed_item)
			user.changeNext_move(CLICK_CD_RAPID)
		if(!material)
			return
		if(!material.artrecipe)
			user.open_station_crafting(src, material, TRUE)
			return
		hammer_material(I, user)
		return
	if(material && material.artrecipe && material.artrecipe.hammered && istype(I, material.artrecipe.needed_item))
		material.artrecipe.item_added(user)
		qdel(I)
		return
	..()

/// Both a hammer-opened recipe selection and a direct hammer click start a stage.
/obj/machinery/artificer_table/proc/hammer_material(obj/item/rogueweapon/hammer/hammer, mob/living/user)
	set waitfor = FALSE
	if(hammering_user || user.doing || !user.mind)
		return
	var/obj/item/workpiece = material
	var/datum/artificer_recipe/recipe = workpiece.artrecipe
	if(recipe.needed_item)
		to_chat(user, span_info("Now it's time to add \a [initial(recipe.needed_item.name)]."))
		return
	var/datum/mind/crafter = user.mind
	var/started_with_client = !!user.client
	var/atom/start_location = user.loc
	var/atom/table_location = loc
	var/first_strike = TRUE
	hammering_user = user
	user.doing = TRUE
	while(!QDELETED(src) && !QDELETED(user) && hammering_user == user && user.doing)
		if(user.mind != crafter || (started_with_client && !user.client) || user.loc != start_location || loc != table_location)
			break
		if(QDELETED(workpiece) || material != workpiece || workpiece.loc != src || QDELETED(recipe) || workpiece.artrecipe != recipe || recipe.needed_item)
			break
		if(QDELETED(hammer) || user.get_active_held_item() != hammer || user.stat || user.IsStun() || user.IsParalyzed())
			break
		if(!first_strike && (world.time <= user.next_click || world.time < user.next_move))
			stoplag()
			continue
		if(!user.Adjacent(src) || user.check_arm_grabbed(user.active_hand_index) || !user.has_hand_for_held_index(user.active_hand_index, TRUE))
			break
		first_strike = FALSE
		user.next_click = max(user.next_click, world.time + 1)
		user.changeNext_move(CLICK_CD_RAPID)
		hammer_strike(hammer, user)
	if(!QDELETED(user))
		user.doing = FALSE
	if(hammering_user == user)
		hammering_user = null

/obj/machinery/artificer_table/proc/hammer_strike(obj/item/rogueweapon/hammer/hammer, mob/living/user)
	if(material.artrecipe.hammered || material.artrecipe.progress == 100)
		playsound(src,'sound/combat/hits/onmetal/sheet (2).ogg', 100, TRUE)
		shake_camera(user, 1, 1)
	var/datum/effect_system/spark_spread/S = new()
	var/turf/front = get_turf(src)
	S.set_up(1, 1, front)
	S.start()
	var/skill = user.get_skill_level(material.artrecipe.appro_skill)
	if(material.artrecipe.progress == 100)
		if(islist(material.artrecipe.created_item))
			var/list/L = material.artrecipe.created_item
			for(var/IT in L)
				new IT(get_turf(src))
		else
			new material.artrecipe.created_item(get_turf(src))
		var/obj/item/created_item_instance = new(material.artrecipe.created_item)
		user.visible_message(span_info("[user] creates \a [created_item_instance.name]."))
		user.log_message("crafted [english_list(islist(material.artrecipe.created_item) ? material.artrecipe.created_item : list(material.artrecipe.created_item))] at [src] ([material.artrecipe.type])", LOG_GAME)
		user.mind.add_sleep_experience(material.artrecipe.appro_skill, (user.STAINT * (material.artrecipe.skill_level * 5))) //may need to be adjusted
		qdel(material)
		material = null
		update_icon()
		return
	if(skill < material.artrecipe.skill_level)
		if(prob(max(0, 25 - user.goodluck(2) - (skill * 2))))
			to_chat(user, span_warning("Ah yes, my incompetence bears fruit."))
			playsound(src,'sound/combat/hits/onwood/destroyfurniture.ogg', 100, FALSE)
			user.mind.add_sleep_experience(material.artrecipe.appro_skill, (user.STAINT * material.artrecipe.skill_level)) // Getting exp for failing
			qdel(material)
			material = null
			return
	if(!material.artrecipe.hammered)
		playsound(src, pick('sound/combat/hits/onwood/fence_hit1.ogg', 'sound/combat/hits/onwood/fence_hit2.ogg', 'sound/combat/hits/onwood/fence_hit3.ogg'), 100, FALSE)
		material.artrecipe.advance(hammer, user)

/obj/machinery/artificer_table/attack_hand(mob/user, params)
	if(!material)
		return
	hammering_user = null
	var/obj/item/I = material
	material = null
	I.loc = user.loc
	user.put_in_active_hand(I)
	update_icon()

/obj/machinery/artificer_table/update_icon()
	cut_overlays()
	if(!material)
		return
	var/obj/item/I = material
	I.pixel_x = 0
	I.pixel_y = 0
	var/mutable_appearance/M = new /mutable_appearance(I)
	M.transform *= 0.8
	M.pixel_y = 6
	M.pixel_x = 0
	add_overlay(M)
