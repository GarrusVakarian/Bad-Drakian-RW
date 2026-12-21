/obj/item/cooking/pan
	twirly = SKILL_LEVEL_EXPERT
	twirl_cmode = TRUE
	name = "frypan"
	desc = "Two in one: Cook and smash heads."
	icon = 'modular/Neu_Food/icons/cookware/pan.dmi'
	//lefthand_file = 'modular/Neu_Food/icons/food_lefthand.dmi'
	//righthand_file = 'modular/Neu_Food/icons/food_righthand.dmi'
	experimental_inhand = TRUE
	experimental_onhip = TRUE
	icon_state = "pan"
	wlength = WLENGTH_SHORT
	sharpness = IS_BLUNT
	//dropshrink = 0.8
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	can_parry = TRUE
	associated_skill = /datum/skill/craft/cooking // This make pan a "viable" weapon for cook with high hit / parry chance. Won't carry them alone ofc.
	swingsound = list('sound/combat/wooshes/blunt/shovel_swing.ogg','sound/combat/wooshes/blunt/shovel_swing2.ogg')
	drop_sound = 'sound/foley/dropsound/shovel_drop.ogg'
	force = 20
	throwforce = 15
	possible_item_intents = list(/datum/intent/mace/strike/pan)
	wdefense = 2
	grid_width = 32
	grid_height = 64
	anvilrepair = /datum/skill/craft/weaponsmithing
	obj_flags = CAN_BE_HIT
	var/tmp/list/rendered_content_appearances = list()

/obj/item/cooking/pan/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/storage/concrete/grid/pan)

/obj/item/cooking/pan/proc/is_mounted()
	if(istype(loc, /obj/machinery/light/rogue/hearth))
		var/obj/machinery/light/rogue/hearth/hearth = loc
		return hearth.attachment == src
	if(istype(loc, /obj/machinery/light/rogue/campfire))
		var/obj/machinery/light/rogue/campfire/fire = loc
		return fire.pan == src
	return FALSE

/obj/item/cooking/pan/update_icon()
	. = ..()
	if(istype(loc, /obj/machinery/light/rogue/hearth) || istype(loc, /obj/machinery/light/rogue/campfire))
		loc.update_icon()

/obj/item/cooking/pan/update_overlays()
	. = ..()
	rendered_content_appearances.Cut()
	var/food_count = length(contents)
	var/food_index = 0
	for(var/obj/item/frying_item in contents)
		rendered_content_appearances[REF(frying_item)] = frying_item.appearance
		var/mutable_appearance/food_overlay = new(frying_item)
		// The storage grid belongs on the inventory item only.
		if(frying_item.storage_grid_underlay)
			food_overlay.underlays -= frying_item.storage_grid_underlay.appearance
		food_overlay.plane = FLOAT_PLANE
		food_overlay.layer = FLOAT_LAYER
		food_overlay.pixel_x = 0
		food_overlay.pixel_y = 0
		// A lone item is drawn at full size, several items are shrunk and spread over the four corners of the pan.
		if(food_count > 1)
			food_overlay.transform *= 0.6
			food_overlay.pixel_x = (food_index % 2) ? 5 : -5
			food_overlay.pixel_y = (food_index % 4 < 2) ? 4 : -4
		. += food_overlay
		food_index++

/obj/item/cooking/pan/attackby(obj/item/attacking_item, mob/living/user, params)
	if(!user.cmode && place_food(attacking_item, user))
		return TRUE
	return ..()

/obj/item/cooking/pan/attack_hand(mob/user)
	// Clicking a loaded pan held in the other hand opens it instead of swapping hands.
	if(loc == user && length(contents))
		SEND_SIGNAL(src, COMSIG_TRY_STORAGE_SHOW, user)
		return TRUE
	return ..()

/obj/item/cooking/pan/attack_self(mob/user)
	if(length(contents))
		flip_contents(user)
		return
	return ..()

/obj/item/cooking/pan/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(!length(contents))
		return
	scatter_contents(get_turf(src))

/// Tries to put an item in the pan. Returns TRUE if the item was something the pan can fry, even if there was no room for it.
/obj/item/cooking/pan/proc/place_food(obj/item/ingredient, mob/living/user)
	var/datum/component/storage/pan_storage = GetComponent(/datum/component/storage)
	if(!pan_storage || !is_type_in_typecache(ingredient, pan_storage.can_hold))
		return FALSE
	if(!SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, ingredient, user, TRUE))
		to_chat(user, span_warning("There is no room for [ingredient] on [src]."))
		return TRUE
	user.visible_message(span_notice("[user] places [ingredient] on [src]."), span_notice("I place [ingredient] on [src]."))
	return TRUE

/// Cooks everything in the pan by one step. The result of each item takes its place in the pan.
/obj/item/cooking/pan/proc/cook_contents(cook_input, burn_input, atom/heat_source)
	var/appearance_changed = length(contents) != length(rendered_content_appearances)
	for(var/obj/item/frying_item in contents.Copy())
		var/before_appearance = rendered_content_appearances[REF(frying_item)] || frying_item.appearance
		if(istype(frying_item, /obj/item/reagent_containers/food/snacks/egg) && frying_item.icon_state != "rawegg")
			playsound(get_turf(src), 'modular/Neu_Food/sound/eggbreak.ogg', 100, TRUE, -1)
			frying_item.icon_state = "rawegg"
		var/obj/item/cooked_item = frying_item.cooking(cook_input, burn_input, heat_source)
		if(QDELETED(frying_item))
			appearance_changed = TRUE
			continue
		if(!cooked_item)
			if(frying_item.appearance != before_appearance)
				appearance_changed = TRUE
			continue
		appearance_changed = TRUE
		SEND_SIGNAL(src, COMSIG_TRY_STORAGE_TAKE, frying_item, null)
		qdel(frying_item)
		if(SEND_SIGNAL(src, COMSIG_TRY_STORAGE_CAN_INSERT, cooked_item, null, TRUE))
			SEND_SIGNAL(src, COMSIG_TRY_STORAGE_INSERT, cooked_item, null, TRUE)
		else
			cooked_item.forceMove(get_turf(src))
	if(appearance_changed)
		update_icon()

/// Tips everything in the pan onto the tile in front of the user, or onto a tray if there is one.
/obj/item/cooking/pan/proc/flip_contents(mob/user)
	var/turf/target_turf = get_step(user, user.dir)
	if(!target_turf || target_turf.density || !user.CanReach(target_turf))
		to_chat(user, span_warning("There is no room to flip [src] there."))
		return
	var/obj/item/storage/bag/tray/serving_tray = locate() in target_turf
	var/obj/structure/table/serving_table = locate() in target_turf
	scatter_contents(target_turf, serving_tray)
	playsound(user, 'sound/foley/dropsound/shovel_drop.ogg', 40, TRUE, -1)
	user.visible_message(span_notice("[user] flips [src] over [serving_tray || serving_table || target_turf]."), span_notice("I flip [src] over [serving_tray || serving_table || target_turf]."))

/// Moves the contents of the pan to a turf, filling the given tray first while it has room.
/obj/item/cooking/pan/proc/scatter_contents(turf/target_turf, obj/item/storage/bag/tray/serving_tray)
	for(var/obj/item/spilled_item in contents.Copy())
		SEND_SIGNAL(src, COMSIG_TRY_STORAGE_TAKE, spilled_item, target_turf)
		if(serving_tray && SEND_SIGNAL(serving_tray, COMSIG_TRY_STORAGE_INSERT, spilled_item, null, TRUE))
			continue
		spilled_item.pixel_x = spilled_item.base_pixel_x + rand(-8, 8)
		spilled_item.pixel_y = spilled_item.base_pixel_y + rand(-8, 8)

/obj/item/cooking/pan/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.5,"sx" = -9,"sy" = -9,"nx" = 12,"ny" = -9,"wx" = -7,"wy" = -9,"ex" = 6,"ey" = -9,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = -1,"wflip" = -1,"eflip" = 5)
			if("wielded")
				return list("shrink" = 0.5,"sx" = 5,"sy" = -2,"nx" = -6,"ny" = -2,"wx" = -6,"wy" = -2,"ex" = 7,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -28,"sturn" = 29,"wturn" = -35,"eturn" = 32,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.4,"sx" = -4,"sy" = -6,"nx" = 5,"ny" = -6,"wx" = 0,"wy" = -6,"ex" = -1,"ey" = -6,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/cooking/pan/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Frying pans can be placed atop a hearth or campfire by left-clicking it. Left-click the fire with an ingredient to begin frying while it is lit.")
	. += span_info("A pan holds up to four ingredients, which all cook at once. Left-click a loaded pan on a hearth or campfire to take food out of it, or middle-click the fire to take the pan itself.")
	. += span_info("Using a loaded pan in your hand flips its contents onto the tile in front of you. If there is a tray there, the food lands on the tray.")
	. += span_info("Meats, cackleberries, and sliced vegetables are the ideal choices for frying. Other ingredients and recipes might require the gentle caress of an oven, instead.")
	. += span_info("Leaving a fully baked item on the pan for too long will cause it to burn away.")
	. += span_info("Right-click in combat mode, or use Alt-grip / Twirl (default Alt+G), to twirl it one-handed. Safe at Expert Cooking skill.")

/datum/intent/mace/strike/pan
	hitsound = list('sound/combat/hits/blunt/frying_pan(1).ogg', 'sound/combat/hits/blunt/frying_pan(2).ogg', 'sound/combat/hits/blunt/frying_pan(3).ogg', 'sound/combat/hits/blunt/frying_pan(4).ogg')


/obj/item/cooking/pan/decrepit
	name = "decrepit pan"
	desc = "Frayed bronze, wrought into a handheld griddle. Just a little oil's more than enough to slicken the surprisingly-unmarred surface."
	icon_state = "apan"
	color = "#bb9696"
	sellprice = 25

/obj/item/cooking/pan/bronze
	name = "bronze pan"
	desc = "Psydonia's greatest mystery isn't the meaning of lyfe, but how these pans are able to perfectly fry a nite's meal without needing even a single drop of oil."
	icon_state = "bronzepan"
	throwforce = 30 //We both know why.
	max_integrity = 200

/obj/item/cooking/pan/twirl_fumble(mob/living/user)
	return twirl_fumble_bonk(user, 'sound/combat/hits/blunt/frying_pan(1).ogg')

// Hotrock ported from Azure Peak #7763 (Ollanius), originally adapted from Vanderlin.
/obj/item/cooking/pan/stone
	name = "hotrock"
	desc = "Chiseled flat to fry flesh atop a hearth, these stones were the first to shepherd finer tastes to Psydonia's ur-civilizations."
	icon = 'modular/Neu_Food/icons/cookware/hotrock.dmi'
	icon_state = "stonepan"
	throwforce = 20
	w_class = WEIGHT_CLASS_HUGE
	twohands_required = TRUE
	blade_dulling = DULLING_BASH
	max_integrity = 100
	minstr = 9
	destroy_sound = 'sound/foley/smash_rock.ogg'
	attacked_sound = 'sound/foley/hit_rock.ogg'
	throw_range = 5
	grid_width = 64
	grid_height = 64
	slot_flags = null
	possible_item_intents = list(/datum/intent/hit, /datum/intent/mace/smash/wood)
	drop_sound = 'sound/foley/brickdrop.ogg'
	pickup_sound = 'sound/foley/brickdrop.ogg'

/obj/item/cooking/pan/stone/getonmobprop(tag)
	if(tag == "gen")
		return list("shrink" = 0.6,"sx" = -7,"sy" = -4,"nx" = 7,"ny" = -4,"wx" = -4,"wy" = -4,"ex" = 2,"ey" = -4,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)
