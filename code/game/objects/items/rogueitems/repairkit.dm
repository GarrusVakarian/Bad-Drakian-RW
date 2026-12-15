///////////////
//Repair Kits//
///////////////

/obj/item/construction/repairkit/structure
	name = "structure repair kit"
	desc = "A structure repair kit for doors, windows and wooden handcarts. A skilled carpenter can use this to reinforce them as well"
	icon = 'icons/roguetown/items/crafting.dmi'
	icon_state = "strucrepairkit"
	grid_width = 32
	grid_height = 32
	attacked_sound = 'sound/misc/woodhit.ogg'
	drop_sound = 'sound/foley/dropsound/wooden_drop.ogg'
	possible_item_intents = list(/datum/intent/use)
	force = 1
	throwforce = 0
	obj_flags = null
	resistance_flags = FIRE_PROOF
	slot_flags = null
	max_integrity = 20
	w_class = WEIGHT_CLASS_NORMAL
	sellprice = 0

/obj/item/construction/repairkit/structure/examine(mob/user)
	. = ..()
	. += span_bold("Uses remaining: [obj_integrity].")

/obj/item/construction/repairkit/structure/proc/use_repair()
	obj_integrity = max(obj_integrity - 1, 0)
	if(!obj_integrity)
		qdel(src)

/obj/item/construction/repairkit/structure/attack_obj(obj/O, mob/living/user)
	if(!isliving(user) || user.get_active_held_item() != src)
		return FALSE
	if(obj_integrity <= 0)
		qdel(src)
		return TRUE
	. = ..()
	var/repair_time = 150 / max(1, user.get_skill_level(/datum/skill/craft/carpentry))
	if(istype(O, /obj/structure/mineral_door/))
		var/obj/structure/mineral_door/doorrepair = O
		if(doorrepair.obj_integrity < doorrepair.max_integrity)
			to_chat(user, span_warning("[doorrepair.obj_integrity]"))	
			user.visible_message(span_notice("[user] starts repairing [doorrepair.name]."), \
			span_notice("I start repairing [doorrepair.name]."))
			playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
			if(do_after(user, repair_time, target = O) && !QDELETED(src) && !QDELETED(O) && user.Adjacent(O) && user.get_active_held_item() == src && doorrepair.obj_integrity < doorrepair.max_integrity)
				use_repair()
				playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
				doorrepair.icon_state = "[doorrepair.base_state]"
				doorrepair.density = TRUE
				// Repair must preserve the transparency of barred and windowed doors
				doorrepair.set_opacity(!doorrepair.windowed)
				doorrepair.brokenstate = FALSE
				doorrepair.obj_broken = FALSE
				doorrepair.obj_integrity = doorrepair.max_integrity
				doorrepair.repair_state = 0		
				if(HAS_TRAIT(user,TRAIT_MASTER_CARPENTER)) //carpenter roles can buff the integrity of doors another 1000 over max
					doorrepair.obj_integrity = doorrepair.max_integrity	
					doorrepair.obj_integrity += 1000
				else
					doorrepair.obj_integrity = doorrepair.max_integrity							
				user.visible_message(span_notice("[user] repaired [doorrepair.name]."), \
				span_notice("I repaired [doorrepair.name]."))	
	if(istype(O, /obj/structure/roguewindow/))
		var/obj/structure/roguewindow/windowrepair = O
		if(windowrepair.obj_integrity < windowrepair.max_integrity)
			to_chat(user, span_warning("[windowrepair.obj_integrity]"))	
			user.visible_message(span_notice("[user] starts repairing [windowrepair.name]."), \
			span_notice("I start repairing [windowrepair.name]."))
			playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
			if(do_after(user, repair_time, target = O) && !QDELETED(src) && !QDELETED(O) && user.Adjacent(O) && user.get_active_held_item() == src && windowrepair.obj_integrity < windowrepair.max_integrity)
				use_repair()
				playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
				windowrepair.icon_state = "[windowrepair.base_state]"
				windowrepair.density = TRUE
				//windowrepair.opacity = TRUE //we're boarding up the window on this, but leaving this out for now.
				windowrepair.brokenstate = FALSE
				windowrepair.obj_broken = FALSE
				if(HAS_TRAIT(user,TRAIT_MASTER_CARPENTER)) //carpenter roles can buff the integrity of windows another 500 over max
					windowrepair.obj_integrity = windowrepair.max_integrity
					windowrepair.obj_integrity += 500
				else
					windowrepair.obj_integrity = windowrepair.max_integrity						
				user.visible_message(span_notice("[user] repaired [windowrepair.name]."), \
				span_notice("I repaired [windowrepair.name]."))	
