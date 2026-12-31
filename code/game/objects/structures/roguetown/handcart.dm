/obj/structure/handcart
	name = "wooden handcart"
	desc = "A simple, reliable handcart crafted from robust timber, offering modest storage space and serving as a practical means of transporting goods."
	icon = 'icons/roguetown/misc/structure.dmi'
	icon_state = "cart-empty"
	density = TRUE
	max_integrity = 600
	anchored = FALSE
	climbable = TRUE
	facepull = FALSE
	throw_range = 1
	attacked_sound = list('sound/combat/hits/onwood/woodimpact (1).ogg', 'sound/combat/hits/onwood/woodimpact (2).ogg')
	break_sound = 'sound/combat/hits/onwood/destroywalldoor.ogg'

	var/is_metal_handcart = FALSE
	var/cart_empty_state = "cart-empty"
	var/cart_full_state = "cart-full"
	var/upgrade_slot_count = 1
	/// Cogs are installed hardware and are excluded from cargo.
	var/list/installed_cogs = list()
	var/base_capacity
	var/mapped_upgrade_level = 0
	var/mapped_upgrade_capacity = 0
	var/list/contained_items = list()
	var/list/contained_weights = list()
	var/current_capacity = 0
	var/maximum_capacity = 60
	var/arbitrary_living_creature_weight = 10
	var/upgrade_level = 0
	/// The first upgrade locks this cart to either "gears" or "wheelbraces".
	var/upgrade_family
	var/installed_upgrade_name
	var/list/cartloadable_structures = list(/obj/structure/fermentation_keg, /obj/structure/closet/crate/chest)
	var/structure_weight = 20
	var/bulk_moving = FALSE

/obj/structure/handcart/bronze
	name = "bronze handcart"
	desc = "A spacious handcart crafted from bronze, offering ample storage and room for upgrades."
	icon = 'icons/roguetown/misc/reinforcedhandcart.dmi'
	icon_state = "cart_bronze"
	cart_empty_state = "cart_bronze"
	cart_full_state = "cart_bronze_full"
	max_integrity = 800
	maximum_capacity = 240
	climbable = TRUE
	is_metal_handcart = TRUE
	attacked_sound = list('sound/combat/hits/onmetal/metalimpact (2).ogg', 'sound/combat/hits/onmetal/metalimpact (1).ogg')
	break_sound = 'sound/combat/hits/onmetal/sheet (1).ogg'
	throw_range = 1

/obj/structure/handcart/iron
	name = "iron handcart"
	desc = "A sturdy handcart forged from durable iron, providing slightly more storage space than its wooden counterpart."
	icon = 'icons/roguetown/misc/reinforcedhandcart.dmi'
	icon_state = "cart_iron"
	cart_empty_state = "cart_iron"
	cart_full_state = "cart_iron_full"
	max_integrity = 1200
	maximum_capacity = 65
	climbable = TRUE
	is_metal_handcart = TRUE
	attacked_sound = list('sound/combat/hits/onmetal/metalimpact (2).ogg', 'sound/combat/hits/onmetal/metalimpact (1).ogg')
	break_sound = 'sound/combat/hits/onmetal/sheet (1).ogg'
	throw_range = 1

/obj/structure/handcart/steel
	name = "steel handcart"
	desc = "An exceptionally durable handcart crafted from steel, boasting greater storage capacity than the iron model."
	icon = 'icons/roguetown/misc/reinforcedhandcart.dmi'
	icon_state = "cart_steel"
	cart_empty_state = "cart_steel"
	cart_full_state = "cart_steel_full"
	max_integrity = 2000
	maximum_capacity = 260
	upgrade_slot_count = 2
	climbable = TRUE
	is_metal_handcart = TRUE
	attacked_sound = list('sound/combat/hits/onmetal/metalimpact (2).ogg', 'sound/combat/hits/onmetal/metalimpact (1).ogg')
	break_sound = 'sound/combat/hits/onmetal/sheet (1).ogg'
	throw_range = 1

/obj/effect/decal/cleanable/debris/handcart/metal
	name = "metal scraps"
	icon = 'icons/effects/debris.dmi'
	icon_state = "tiny"

/obj/effect/decal/cleanable/debris/handcart/wood
	name = "wooden scraps"
	icon = 'icons/effects/debris.dmi'
	icon_state = "paper_shreds"

/obj/structure/handcart/Initialize(mapload)
	. = ..()
	// Preserve pre-upgraded mapped carts, including the gold caravan's cart.
	base_capacity = initial(maximum_capacity)
	if(!upgrade_family && (upgrade_level || maximum_capacity > base_capacity))
		upgrade_family = "gears"
		mapped_upgrade_level = upgrade_level
		mapped_upgrade_capacity = maximum_capacity
	recalculate_capacity()
	if(mapload)
		addtimer(CALLBACK(src, PROC_REF(take_contents)), 0)
	if(upgrade_family == "gears")
		update_cog_capacity()
	else
		update_icon()

/obj/structure/handcart/examine(mob/user)
	. = ..()
	if(Adjacent(user))
		recalculate_capacity()
		. += span_notice("Capacity: [current_capacity]/[maximum_capacity].")
		. += span_notice("Contents: [counting_english_list(contained_items, output_icons = !!user.client, icon_viewer = user)].")
	if(length(installed_cogs))
		var/list/upgrade_descriptions = list()
		for(var/obj/item/roguegear/wood/cog as anything in installed_cogs)
			upgrade_descriptions += "[icon2html(cog, user)] <b>[html_encode(cog.name)]</b>"
		. += span_notice("Installed [length(upgrade_descriptions) == 1 ? "cog" : "cogs"]: [english_list(upgrade_descriptions)].")
	if(installed_upgrade_name)
		. += span_notice("Installed upgrade: [html_encode(installed_upgrade_name)].")
	if(upgrade_family)
		. += span_notice("This cart uses [upgrade_family]; upgrades from the other family cannot be installed.")

/obj/structure/handcart/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Left-click selects one piece of cargo or one passenger to unload.")
	. += span_info("Right-click dumps all cargo onto the cart's tile.")
	. += span_info("Click with a held item to load it. Middle-click loads eligible items, kegs and chests from the cart's tile.")
	. += span_info("Drag a ground item, keg or chest onto the cart to load eligible cargo from that object's tile.")
	. += span_info("Drag another creature onto the cart to load it after a short delay.")
	. += span_info("To climb inside, lie down and drag yourself onto the cart. Resist to climb back out.")
	. += span_info("Nearby crafting can use materials inside the cart.")
	. += span_info("Can hold [upgrade_slot_count] artificer [upgrade_slot_count == 1 ? "cog" : "cogs"]. Better cogs can replace weaker ones when the cart is full.")
	if(is_metal_handcart)
		. += span_info("Use Armor Plates, a Metal Scrap Kit or a hammer to repair it.")
	else
		. += span_info("Use a Structure Repair Kit or a hammer to repair it. Woodcutters' wheelbraces are a separate two-step capacity upgrade for wooden carts.")
	. += span_info("Right-click with a hammer to store it.")

/obj/structure/handcart/proc/can_use_cart(mob/user)
	return isliving(user) && !QDELETED(user) && !user.incapacitated() && isturf(user.loc) && isturf(loc) && Adjacent(user)

/obj/structure/handcart/should_click_on_mouse_up(atom/original_object)
	return original_object == src

/obj/structure/handcart/MiddleClick(mob/user, params)
	if(!can_use_cart(user) || user.cmode)
		return
	user.changeNext_move(CLICK_CD_MELEE)
	if(scoop_from_turf(get_turf(src)))
		playsound(loc, 'sound/foley/cartadd.ogg', 100, FALSE, -1)

/obj/structure/handcart/proc/scoop_from_turf(turf/T, include_chests = TRUE)
	if(!isturf(T))
		return FALSE
	recalculate_capacity()
	var/inserted_anything = FALSE
	bulk_moving = TRUE
	for(var/atom/movable/AM in T.contents.Copy())
		if(!isitem(AM) && !is_cartloadable_structure(AM))
			continue
		if(!include_chests && istype(AM, /obj/structure/closet/crate/chest))
			continue
		if(put_in(AM))
			inserted_anything = TRUE
	bulk_moving = FALSE
	update_icon()
	return inserted_anything

/obj/structure/handcart/MouseDrop_T(atom/movable/O, mob/living/user)
	if(!istype(O) || !isturf(O.loc) || !can_use_cart(user) || !user.Adjacent(O))
		return FALSE
	if(user == O)
		if(user.mobility_flags & MOBILITY_STAND)
			return ..()
		return load_passenger(user, user)
	if(user.used_intent?.type != INTENT_HELP && user.used_intent?.type != /datum/intent/grab/move)
		return FALSE
	user.changeNext_move(CLICK_CD_MELEE)
	if(isliving(O))
		return load_passenger(O, user)
	if(!isitem(O) && !is_cartloadable_structure(O))
		return FALSE
	if(scoop_from_turf(get_turf(O)))
		playsound(loc, 'sound/foley/cartadd.ogg', 100, FALSE, -1)
		return TRUE
	return FALSE

/obj/structure/handcart/proc/load_passenger(mob/living/passenger, mob/living/user)
	recalculate_capacity()
	if(!can_use_cart(user) || !istype(passenger) || !user.Adjacent(passenger) || !insertion_allowed(passenger) || !fits_in_cart(passenger))
		return FALSE
	var/atom/old_cart_location = loc
	var/atom/old_passenger_location = passenger.loc
	var/atom/old_user_location = user.loc
	if(!do_after(user, 2 SECONDS, target = src))
		return FALSE
	if(QDELETED(src) || QDELETED(passenger) || !can_use_cart(user))
		return FALSE
	if(loc != old_cart_location || passenger.loc != old_passenger_location || user.loc != old_user_location || !user.Adjacent(passenger))
		return FALSE
	if(passenger == user && (user.mobility_flags & MOBILITY_STAND))
		return FALSE
	recalculate_capacity()
	if(!put_in(passenger))
		return FALSE
	playsound(loc, 'sound/foley/cartadd.ogg', 100, FALSE, -1)
	return TRUE

/obj/structure/handcart/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!can_use_cart(user) || user.cmode || !user.client)
		return
	recalculate_capacity()
	if(!length(contained_items))
		to_chat(user, span_warning("The cart is empty."))
		return
	var/list/targets = list()
	var/index = 0
	for(var/atom/movable/AM as anything in contained_items)
		index++
		targets["[index]. [AM.name]"] = AM
	var/selected = tgui_input_list(user, "Which item would you like to take out of the cart?", name, targets)
	if(!selected || QDELETED(src) || !can_use_cart(user) || user.cmode || !user.client)
		return
	return unload_item(targets[selected], user)

/obj/structure/handcart/proc/unload_item(atom/movable/AM, mob/living/user)
	if(!can_use_cart(user) || user.cmode || !istype(AM) || QDELETED(AM) || !(AM in contained_items) || AM.loc != src)
		return FALSE
	if(isitem(AM))
		// put_in_hands may merge a stack or drop it at the user's feet when full.
		user.put_in_hands(AM)
	else
		AM.forceMove(user.drop_location())
	return QDELETED(AM) || AM.loc != src

/obj/structure/handcart/attack_right(mob/user)
	if(!can_use_cart(user))
		return
	var/obj/item/held_item = user.get_active_held_item()
	if(istype(held_item, /obj/item/rogueweapon/hammer))
		if(put_in(held_item, user))
			playsound(loc, 'sound/foley/cartadd.ogg', 100, FALSE, -1)
		return TRUE
	. = ..()
	if(.)
		return
	user.changeNext_move(CLICK_CD_MELEE)
	if(length(contained_items))
		dump_contents()
		visible_message(span_info("[user] dumps out \the [src]!"))
		playsound(loc, 'sound/foley/cartdump.ogg', 100, FALSE, -1)

/obj/structure/handcart/attackby(obj/item/I, mob/user, params)
	if(!can_use_cart(user))
		return TRUE
	if(istype(I, /obj/item/rogueweapon/hammer))
		if(user.cmode)
			return ..()
		return repair_with_tool(user, I)
	if(istype(I, /obj/item/repair_kit/metal) || istype(I, /obj/item/construction/repairkit/structure))
		return repair_with_tool(user, I)
	if(istype(I, /obj/item/roguegear/wood) || istype(I, /obj/item/cart_upgrade))
		install_upgrade(I, user)
		return TRUE
	if(!user.cmode)
		if(put_in(I, user))
			playsound(loc, 'sound/foley/cartadd.ogg', 100, FALSE, -1)
		return TRUE
	return ..()

/obj/structure/handcart/proc/install_upgrade(obj/item/upgrade, mob/living/user)
	if(!can_use_cart(user) || !user.is_holding(upgrade))
		return FALSE
	var/is_brace = istype(upgrade, /obj/item/cart_upgrade)
	var/family = is_brace ? "wheelbraces" : "gears"
	if(upgrade_family && upgrade_family != family)
		to_chat(user, span_warning("[src] already uses [upgrade_family]."))
		return FALSE
	if(is_brace)
		var/obj/item/cart_upgrade/brace = upgrade
		if(is_metal_handcart)
			to_chat(user, span_warning("Wheelbraces fit wooden handcarts."))
			return FALSE
		if(brace.ulevel < 1 || brace.ulevel > 2 || brace.ulevel != upgrade_level + 1)
			to_chat(user, span_warning("Install the normal wheelbrace first, and use each wheelbrace only once."))
			return FALSE
		if(!user.temporarilyRemoveItemFromInventory(brace))
			return FALSE
		upgrade_family = family
		upgrade_level = brace.ulevel
		maximum_capacity = upgrade_level == 1 ? 90 : 120
		installed_upgrade_name = brace.name
		to_chat(user, span_notice("I install [brace] into the cart."))
		qdel(brace)
		update_icon()
		playsound(loc, 'sound/foley/cartadd.ogg', 100, FALSE, -1)
		return TRUE

	var/obj/item/roguegear/wood/cog = upgrade
	if(!istype(cog) || !cog.cart_capacity || HAS_TRAIT(cog, TRAIT_NODROP))
		return FALSE
	var/upgrade_slot = get_upgrade_slot(cog)
	if(isnull(upgrade_slot))
		to_chat(user, span_warning("[src] has no available upgrade slot for [cog]."))
		return FALSE
	if(istype(src, /obj/structure/handcart/steel))
		var/obj/structure/handcart/steel/steel_cart = src
		if(steel_cart.handle_unstable_cog_event(cog, user))
			return TRUE
	// Register before the inventory transfer so Entered() does not count the cog as cargo.
	installed_cogs += cog
	if(!user.transferItemToLoc(cog, src) || QDELETED(cog) || cog.loc != src)
		installed_cogs -= cog
		return FALSE
	RegisterSignal(cog, COMSIG_QDELETING, PROC_REF(remove_from_signal))
	if(upgrade_slot)
		var/obj/item/roguegear/wood/replaced_cog = installed_cogs[upgrade_slot]
		remove_cog(replaced_cog)
		qdel(replaced_cog)
	mapped_upgrade_level = 0
	mapped_upgrade_capacity = 0
	installed_upgrade_name = null
	upgrade_family = family
	update_cog_capacity()
	playsound(src, pick('sound/combat/hits/onwood/fence_hit1.ogg', 'sound/combat/hits/onwood/fence_hit2.ogg', 'sound/combat/hits/onwood/fence_hit3.ogg'), 100, FALSE)
	shake_camera(user, 1, 1)
	to_chat(user, span_notice("I install [cog] into the cart."))
	return TRUE

/obj/structure/handcart/proc/get_upgrade_slot(obj/item/roguegear/wood/cog)
	if(mapped_upgrade_capacity && cog.cart_capacity <= mapped_upgrade_capacity)
		return null
	if(length(installed_cogs) < upgrade_slot_count)
		return 0
	var/replace_slot
	var/lowest_level = cog.ulevel
	for(var/index in 1 to length(installed_cogs))
		var/obj/item/roguegear/wood/installed_cog = installed_cogs[index]
		if(installed_cog.ulevel < lowest_level)
			lowest_level = installed_cog.ulevel
			replace_slot = index
	return replace_slot

/obj/structure/handcart/proc/remove_cog(obj/item/cog)
	UnregisterSignal(cog, COMSIG_QDELETING)
	installed_cogs -= cog
	update_cog_capacity()

/obj/structure/handcart/proc/update_cog_capacity()
	maximum_capacity = max(base_capacity, mapped_upgrade_capacity)
	upgrade_level = mapped_upgrade_level
	for(var/obj/item/roguegear/wood/cog as anything in installed_cogs)
		maximum_capacity += cog.cart_capacity
		upgrade_level = max(upgrade_level, cog.ulevel + 1)
	update_icon()

/obj/structure/handcart/proc/repair_with_tool(mob/living/user, obj/item/tool)
	var/is_hammer = istype(tool, /obj/item/rogueweapon/hammer)
	var/is_metal_kit = istype(tool, /obj/item/repair_kit/metal)
	if(!is_hammer && is_metal_handcart != is_metal_kit)
		to_chat(user, span_warning("I need a [is_metal_handcart ? "metal" : "structure"] repair kit for [src]."))
		return TRUE
	var/obj/item/repair_kit/metal/metal_kit = is_metal_kit ? tool : null
	if(metal_kit && !metal_kit.can_repair)
		return TRUE
	if(obj_integrity >= max_integrity)
		to_chat(user, span_warning("[src] is not damaged."))
		return TRUE

	var/repair_cost = is_hammer ? 0 : (is_metal_kit ? 10 : 1)
	var/repair_fraction = is_hammer ? 0.025 : 0.1
	var/repair_time = is_hammer ? CLICK_CD_MELEE : 2 SECONDS
	while(can_use_cart(user) && !QDELETED(tool) && user.is_holding(tool) && obj_integrity < max_integrity)
		if(repair_cost && tool.obj_integrity <= 0)
			break
		if(!is_hammer)
			user.visible_message(span_notice("[user] starts repairing [src]."), span_notice("I start repairing [src]."))
			if(!is_metal_kit)
				playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
		if(!do_after(user, repair_time, target = src) || QDELETED(src) || !can_use_cart(user) || QDELETED(tool) || !user.is_holding(tool) || (is_hammer && user.cmode))
			return TRUE
		if(obj_integrity >= max_integrity || (repair_cost && tool.obj_integrity <= 0))
			break
		var/repair_skill = user.get_skill_level(/datum/skill/craft/carpentry)
		if(is_metal_handcart)
			repair_skill = max(user.get_skill_level(/datum/skill/craft/blacksmithing), user.get_skill_level(/datum/skill/craft/engineering))
		obj_integrity = min(max_integrity, obj_integrity + max_integrity * repair_fraction * (1 + repair_skill * 0.25))
		if(obj_broken && obj_integrity >= max_integrity)
			obj_fix()
		if(repair_cost)
			tool.obj_integrity = max(tool.obj_integrity - repair_cost, 0)
		if(is_metal_handcart)
			playsound(tool, pick('sound/items/bsmith1.ogg', 'sound/items/bsmith2.ogg', 'sound/items/bsmith3.ogg', 'sound/items/bsmith4.ogg'), 100, FALSE)
		else if(is_hammer)
			playsound(tool, pick('sound/items/hammerwood1.ogg', 'sound/items/hammerwood2.ogg', 'sound/items/hammerwood3.ogg', 'sound/items/hammerwood4.ogg', 'sound/items/hammerwood5.ogg'), 100, FALSE)
		else
			playsound(user, 'sound/misc/wood_saw.ogg', 100, TRUE)
		user.visible_message(span_info("[user] repairs [src]!"))
	if(repair_cost && !QDELETED(tool) && tool.obj_integrity <= 0)
		if(metal_kit)
			metal_kit.self_del()
		else
			qdel(tool)
	return TRUE

/obj/structure/handcart/proc/fits_in_cart(atom/movable/O)
	return istype(O) && !QDELETED(O) && current_capacity + get_atom_weight(O) <= maximum_capacity

/obj/structure/handcart/proc/put_in(atom/movable/O, mob/user)
	if(!istype(O) || QDELETED(O) || O == src || O.loc == src || !insertion_allowed(O))
		return FALSE
	if(!bulk_moving)
		recalculate_capacity()
	if(!fits_in_cart(O))
		if(user)
			to_chat(user, span_warning("The cart cannot hold any more weight!"))
		return FALSE
	if(user)
		if(!isitem(O) || !user.is_holding(O) || !user.transferItemToLoc(O, src))
			return FALSE
	else
		if(isliving(O))
			var/mob/living/passenger = O
			passenger.stop_pulling()
		O.forceMove(src)
	return !QDELETED(O) && O.loc == src

/obj/structure/handcart/Entered(atom/movable/AM, atom/oldLoc)
	. = ..()
	track_cargo(AM)
	update_stored_chat(AM)

/obj/structure/handcart/proc/track_cargo(atom/movable/AM)
	if((AM in contained_items) || (AM in installed_cogs))
		return
	if(!isitem(AM) && !isliving(AM) && !is_cartloadable_structure(AM))
		return
	contained_items += AM
	contained_weights[AM] = get_atom_weight(AM)
	current_capacity += contained_weights[AM]
	RegisterSignal(AM, COMSIG_QDELETING, PROC_REF(remove_from_signal))
	if(!bulk_moving)
		update_icon()

/obj/structure/handcart/Exited(atom/movable/AM, atom/newLoc)
	update_stored_chat(AM, TRUE)
	. = ..()
	if(AM in installed_cogs)
		remove_cog(AM)
	else
		remove_from(AM)

/obj/structure/handcart/proc/remove_from_signal(atom/movable/AM)
	SIGNAL_HANDLER
	if(AM in installed_cogs)
		remove_cog(AM)
	else
		remove_from(AM)

/obj/structure/handcart/proc/remove_from(atom/movable/AM)
	if(!(AM in contained_items))
		return FALSE
	UnregisterSignal(AM, COMSIG_QDELETING)
	current_capacity = max(current_capacity - contained_weights[AM], 0)
	contained_weights -= AM
	contained_items -= AM
	if(!bulk_moving)
		update_icon()
	return TRUE

/obj/structure/handcart/proc/recalculate_capacity()
	var/was_bulk_moving = bulk_moving
	bulk_moving = TRUE
	// Items can also be constructed directly inside mapped or merchant carts.
	for(var/atom/movable/AM in src)
		track_cargo(AM)
	var/total = 0
	for(var/atom/movable/AM in contained_items.Copy())
		if(QDELETED(AM) || AM.loc != src)
			remove_from(AM)
			continue
		contained_weights[AM] = get_atom_weight(AM)
		total += contained_weights[AM]
	current_capacity = total
	bulk_moving = was_bulk_moving
	if(!bulk_moving)
		update_icon()

/obj/structure/handcart/proc/get_atom_weight(atom/movable/AM)
	if(isitem(AM))
		var/obj/item/I = AM
		return I.w_class
	if(isliving(AM))
		var/mob/living/L = AM
		return arbitrary_living_creature_weight * max(L.mob_size, 1)
	if(is_cartloadable_structure(AM))
		return structure_weight
	return 0

/obj/structure/handcart/proc/is_cartloadable_structure(atom/movable/AM)
	for(var/path in cartloadable_structures)
		if(istype(AM, path))
			return TRUE
	return FALSE

/obj/structure/handcart/proc/insertion_allowed(atom/movable/AM)
	if(!istype(AM) || QDELETED(AM) || AM == src || AM.anchored || AM.has_buckled_mobs())
		return FALSE
	if(isliving(AM))
		var/mob/living/L = AM
		return !L.buckled && !L.incorporeal_move && (L.mob_size <= MOB_SIZE_TINY || !L.cmode || L.stat == DEAD)
	if(is_cartloadable_structure(AM))
		return TRUE
	if(isitem(AM))
		var/obj/item/I = AM
		return !I.density && !HAS_TRAIT(I, TRAIT_NODROP) && !(I.item_flags & ABSTRACT)
	return FALSE

/obj/structure/handcart/container_resist(mob/living/user)
	if(user.loc == src && !user.incapacitated())
		user.forceMove(drop_location())

/obj/structure/handcart/dump_contents()
	bulk_moving = TRUE
	var/atom/destination = drop_location()
	for(var/atom/movable/AM in contents.Copy())
		if(AM in installed_cogs)
			continue
		if(destination)
			AM.forceMove(destination)
		else
			AM.moveToNullspace()
	bulk_moving = FALSE
	recalculate_capacity()
	update_icon()

/obj/structure/handcart/proc/take_contents()
	// Preserve chests deliberately placed alongside mapped carts.
	scoop_from_turf(get_turf(src), include_chests = FALSE)

/obj/structure/handcart/Destroy()
	var/turf/debris_turf = get_turf(src)
	if(debris_turf)
		if(is_metal_handcart)
			new /obj/effect/decal/cleanable/debris/handcart/metal(debris_turf)
		else
			new /obj/effect/decal/cleanable/debris/handcart/wood(debris_turf)
	dump_contents()
	for(var/obj/item/roguegear/wood/cog as anything in installed_cogs.Copy())
		UnregisterSignal(cog, COMSIG_QDELETING)
		qdel(cog)
	installed_cogs.Cut()
	return ..()

/obj/structure/handcart/update_icon()
	. = ..()
	cut_overlays()
	var/overlay_level = upgrade_level
	if(length(installed_cogs))
		overlay_level--
	if(overlay_level == 1)
		add_overlay(image(icon = 'icons/roguetown/misc/structure.dmi', icon_state = "ov_upgrade", dir = dir))
	else if(overlay_level == 2)
		add_overlay(image(icon = 'icons/roguetown/misc/structure.dmi', icon_state = "ov_upgrade2", dir = dir))
	icon_state = length(contained_items) ? cart_full_state : cart_empty_state

/obj/structure/handcart/Move(atom/newloc, direct, glide_size_override)
	. = ..()
	if(. && pulledby && dir != pulledby.dir)
		setDir(pulledby.dir)

/obj/structure/handcart/setDir(newdir)
	var/direction_changed = dir != newdir
	. = ..()
	if(direction_changed && upgrade_level)
		update_icon()

/obj/structure/handcart/get_crafting_contents()
	recalculate_capacity()
	return contained_items.Copy()

/obj/structure/handcart/proc/destroy_cargo(turf/destination)
	bulk_moving = TRUE
	for(var/atom/movable/cargo as anything in contained_items.Copy())
		if(QDELETED(cargo) || cargo.loc != src)
			continue
		for(var/mob/living/passenger as anything in cargo.GetAllContents(/mob/living))
			if(!QDELETED(passenger))
				passenger.forceMove(destination)
		if(!isliving(cargo) && !QDELETED(cargo))
			var/list/contents_to_destroy = cargo.GetAllContents()
			for(var/index in length(contents_to_destroy) to 1 step -1)
				var/atom/entry = contents_to_destroy[index]
				if(!QDELETED(entry))
					qdel(entry)
	bulk_moving = FALSE
	update_icon()

/obj/structure/handcart/steel/proc/has_unstable_upgrade()
	for(var/obj/item/roguegear/wood/cog as anything in installed_cogs)
		if(istype(cog, /obj/item/roguegear/wood/unstable))
			return TRUE
	return FALSE

/obj/effect/temp_visual/handcart_cog_sparks
	icon = 'icons/effects/effects.dmi'
	icon_state = "sparks"
	randomdir = FALSE
	duration = 0.5 SECONDS
	fade_time = 0.2 SECONDS

/obj/effect/temp_visual/handcart_cog_electricity
	icon = 'icons/effects/effects.dmi'
	icon_state = "electricity"
	randomdir = FALSE
	duration = 0.5 SECONDS
	fade_time = 0.2 SECONDS

/obj/structure/handcart/steel/proc/handle_unstable_cog_event(obj/item/roguegear/wood/cog, mob/user)
	if(!has_unstable_upgrade())
		return FALSE
	if(istype(cog, /obj/item/roguegear/wood/basic) && prob(15))
		visible_message(span_warning("The steel handcart's metal cracks and spits electricity as [cog] shatters!"), blind_cue = "I hear a cog shatter with an electric crack!")
		qdel(cog)
		playsound(src, pick('sound/items/Upgradefail1.ogg', 'sound/items/Upgradefail2.ogg'), 100, FALSE)
		Shake(2, 2, 3)
		shake_camera(user, 3, 1)
		var/turf/effect_turf = get_turf(src)
		new /obj/effect/temp_visual/handcart_cog_sparks(effect_turf)
		new /obj/effect/temp_visual/handcart_cog_electricity(effect_turf)
		var/damage = min(round(max_integrity * 0.25), max(obj_integrity - 1, 0))
		if(damage)
			take_damage(damage, BRUTE, "blunt", FALSE)
		return TRUE
	if(istype(cog, /obj/item/roguegear/wood/reliable) && prob(20))
		trigger_cog_explosion(cog, user, FALSE)
		return TRUE
	if(istype(cog, /obj/item/roguegear/wood/unstable) && prob(45))
		trigger_cog_explosion(cog, user, TRUE)
		return TRUE
	return FALSE

/obj/structure/handcart/steel/proc/trigger_cog_explosion(obj/item/roguegear/wood/cog, mob/user, severe)
	var/turf/epicenter = get_turf(src)
	if(!epicenter)
		return FALSE
	if(severe)
		visible_message(span_reallybigredtext("<B><font color='#bb0000'>The unstable cog detonates! A violent blast hurls [user] backwards, shatters the steel handcart, and obliterates its contents!</font></B>"), blind_cue = "I hear an explosion and the clatter of metal!")
	else
		visible_message(span_redtextbig("<B><font color='#bb0000'>The reliable cog explodes! The blast hurls [user] backwards and shatters the steel handcart!</font></B>"), blind_cue = "I hear an explosion and the clatter of metal!")
	qdel(cog)
	destroy_cargo(epicenter)
	if(severe)
		explosion(epicenter, heavy_impact_range = 2, light_impact_range = 3, flash_range = 3, smoke = TRUE, soundin = pick('sound/misc/explode/explosionclose (1).ogg', 'sound/misc/explode/explosionclose (2).ogg', 'sound/misc/explode/explosionclose (3).ogg'))
	else
		explosion(epicenter, light_impact_range = 2, flash_range = 2, smoke = TRUE, soundin = pick('sound/misc/explode/explosionclose (1).ogg', 'sound/misc/explode/explosionclose (2).ogg', 'sound/misc/explode/explosionclose (3).ogg'))
	var/installer_in_heavy_range = apply_cog_explosion_effects(epicenter, severe, user)
	if(isliving(user))
		var/mob/living/initiator = user
		var/knockback_distance = severe ? 2 : 1
		var/knockback_direction = get_dir(src, initiator)
		if(!knockback_direction)
			knockback_direction = initiator.dir
		var/turf/knockback_target = get_ranged_target_turf(initiator, knockback_direction, knockback_distance)
		if(knockback_target)
			initiator.throw_at(knockback_target, knockback_distance, 7)
		var/incapacitation_duration = installer_in_heavy_range ? 8 SECONDS : 4 SECONDS
		initiator.Knockdown(incapacitation_duration)
		initiator.Stun(incapacitation_duration)
		shake_camera(initiator, 4, severe ? 2 : 1)
	obj_integrity = 0
	obj_break("explosion")
	if(!QDELETED(src) && !obj_destroyed)
		obj_destruction("explosion")
	return TRUE

/obj/structure/handcart/steel/proc/apply_cog_explosion_wound(mob/living/target, damage, wound_class)
	var/zone = BODY_ZONE_CHEST
	var/damage_flag = wound_class == BCLASS_CUT ? "slash" : "blunt"
	var/def_zone = zone
	var/obj/item/bodypart/affected_bodypart
	if(iscarbon(target))
		var/mob/living/carbon/carbon_target = target
		affected_bodypart = carbon_target.get_bodypart(zone)
		if(affected_bodypart)
			def_zone = affected_bodypart
	var/armor_block = target.run_armor_check(zone, damage_flag, damage = damage)
	if(!target.apply_damage(damage, BRUTE, def_zone, armor_block))
		return
	if(affected_bodypart)
		affected_bodypart.bodypart_attacked_by(wound_class, damage, zone_precise = zone, silent = TRUE, armor = armor_block)
		if(wound_class == BCLASS_CUT)
			var/datum/wound/cut_wound = affected_bodypart.has_wound(/datum/wound/dynamic/slash)
			if(cut_wound && cut_wound.bleed_rate < 1)
				cut_wound.set_bleed_rate(1)
	else
		var/datum/wound/cut_wound = target.simple_woundcritroll(wound_class, max(damage - armor_block, 0), null, zone, silent = TRUE)
		if(wound_class == BCLASS_CUT && cut_wound && cut_wound.bleed_rate < 1)
			cut_wound.set_bleed_rate(1)

/obj/structure/handcart/steel/proc/apply_cog_explosion_effects(turf/epicenter, severe, mob/installer)
	var/installer_in_heavy_range = FALSE
	for(var/mob/living/target in range(4, epicenter))
		var/in_heavy_range = severe && get_dist(target, epicenter) < 2
		var/cut_damage = in_heavy_range ? 40 : 20
		var/blunt_damage = in_heavy_range ? 60 : 40
		apply_cog_explosion_wound(target, cut_damage, BCLASS_CUT)
		apply_cog_explosion_wound(target, blunt_damage, BCLASS_BLUNT)
		if(target == installer)
			installer_in_heavy_range = in_heavy_range
			continue
		var/incapacitation_duration = in_heavy_range ? 8 SECONDS : 4 SECONDS
		target.Knockdown(incapacitation_duration)
		target.Stun(incapacitation_duration)
	for(var/obj/nearby_object in range(4, epicenter))
		if(nearby_object == src || QDELETED(nearby_object))
			continue
		var/distance = get_dist(nearby_object, epicenter)
		var/integrity_damage = severe ? (distance < 2 ? 150 : 75) : 50
		nearby_object.take_damage(integrity_damage, BRUTE, "blunt", FALSE)
	return installer_in_heavy_range

/obj/item/cart_upgrade
	name = "woodcutters wheelbrace"
	desc = "A wooden cart upgrade. It cannot be combined with artificer gears."
	icon_state = "upgrade"
	icon = 'icons/roguetown/misc/structure.dmi'
	var/ulevel = 0
	grid_width = 64
	grid_height = 32

/obj/item/cart_upgrade/level_1
	desc = "A wheelbrace, skillfully cut by a woodworker, that increases a cart's capacity to 90. It cannot be combined with artificer gears."
	ulevel = 1

/obj/item/cart_upgrade/level_2
	name = "reinforced woodcutters wheelbrace"
	desc = "An expertly crafted wheelbrace that increases a cart's capacity to 120. A normal wheelbrace must be installed first. It cannot be combined with artificer gears."
	icon_state = "upgrade2"
	ulevel = 2
