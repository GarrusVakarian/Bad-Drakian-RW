/obj/structure/bondage
	name = "restraint"
	desc = "A crude restraint meant to hold someone in place."
	icon = 'icons/roguetown/misc/structure.dmi'
	anchored = TRUE
	density = TRUE
	can_buckle = TRUE
	max_buckled_mobs = 1
	buckle_lying = 0
	buckle_prevents_pull = TRUE
	buckle_blocks_spells = TRUE
	buckleverb = "strap"
	breakoutextra = 4 MINUTES
	attacked_sound = list('sound/combat/hits/onwood/woodimpact (1).ogg', 'sound/combat/hits/onwood/woodimpact (2).ogg')
	destroy_sound = 'sound/combat/hits/onwood/destroyfurniture.ogg'
	blade_dulling = DULLING_BASHCHOP
	max_integrity = 200
	resistance_flags = NONE

	var/strap_self_time = 2 SECONDS
	var/strap_other_time = 4 SECONDS

/obj/structure/bondage/Initialize(mapload)
	. = ..()
	LAZYINITLIST(buckled_mobs)

/obj/structure/bondage/buckle_mob(mob/living/M, force = FALSE, check_loc = TRUE)
	if(!anchored)
		return FALSE

	if(has_buckled_mobs())
		return FALSE

	if(force)
		return ..()

	var/mob/living/user = usr
	if(!user)
		return ..()

	if(!istype(M, /mob/living/carbon/human))
		to_chat(user, span_warning("It doesn't look like [M.p_they()] can fit into this properly!"))
		return FALSE

	if(M != user)
		var/valid_restraint = FALSE
		var/mob/living/carbon/carbon = M
		if(carbon.handcuffed)
			valid_restraint = TRUE

		if(!valid_restraint)
			for(var/obj/item/grabbing/G in M.grabbedby)
				if(G.grab_state >= GRAB_AGGRESSIVE)
					valid_restraint = TRUE
					break

		if(!valid_restraint)
			to_chat(user, span_warning("I must grab them more forcefully or restrain them to put them in [src]."))
			return FALSE

		M.visible_message(span_danger("[user] starts strapping [M] into [src]!"), \
			span_userdanger("[user] starts strapping you into [src]!"), blind_cue = "I hear someone being strapped in.")

		if(!do_after(user, strap_other_time, src))
			return FALSE
	else
		M.visible_message(span_notice("[user] starts positioning [user.p_them()]self into [src]..."), \
			span_notice("I start positioning myself into [src]..."))

		if(!do_after(user, strap_self_time, src))
			return FALSE

		// this is a *HACK* to force an layering render update, as when the mob faces the same direction as the gloryhole, they'll appear over it (remove this in the future when that bug is fixed)
		if(istype(src, /obj/structure/bondage/gloryhole) && user?.client && (dir == user.dir))
			user.setDir(dir)

	// Adjacent placement must still be within reach when the positioning delay ends.
	if(!check_loc && (QDELETED(M) || !isturf(M.loc) || !Adjacent(M) || !Adjacent(user)))
		return FALSE

	return ..(M, force, FALSE)

/obj/structure/bondage/chains
	name = "chains"
	desc = "Heavy chains bolted into place."
	icon_state = "CHAINS"
	base_pixel_x = 0
	base_pixel_y = 0
	pixel_x = 0
	pixel_y = 0
	density = FALSE
	layer = ABOVE_MOB_LAYER
	attacked_sound = list('sound/combat/hits/onmetal/metalimpact (1).ogg', 'sound/combat/hits/onmetal/metalimpact (2).ogg')
	destroy_sound = 'sound/combat/hits/onwood/destroyfurniture.ogg'
	buckleverb = "chain"

/obj/structure/bondage/x_pillory
	name = "x-pillory"
	desc = "A brutal restraint shaped like a cross."
	icon_state = "x_pillory"
	layer = OBJ_LAYER
	plane = GAME_PLANE
	var/buckle_offset_x = 0
	var/buckle_offset_y = 2

/obj/structure/bondage/x_pillory/post_buckle_mob(mob/living/M)
	. = ..()
	M.set_mob_offsets("bed_buckle", _x = buckle_offset_x, _y = buckle_offset_y)

/obj/structure/bondage/x_pillory/post_unbuckle_mob(mob/living/M)
	. = ..()
	M.reset_offsets("bed_buckle")

/obj/structure/bondage/x_pillory/user_unbuckle_mob(mob/living/buckled_mob, mob/living/user)
	// Someone else is unbuckling the victim
	if(user != buckled_mob)
		user.visible_message(span_notice("[user] starts unstrapping [buckled_mob] from [src]..."), \
			span_notice("You start unstrapping [buckled_mob] from [src]..."), blind_cue = "I hear straps being loosened.")
		if(do_after(user, 3 SECONDS, src))
			return ..()
		return

	// Victim trying to unbuckle self
	to_chat(user, span_warning("You struggle against the tight straps..."))
	if(do_after(user, 10 SECONDS, src))
		user.visible_message(span_warning("[user] manages to unstrap [user.p_them()]self from [src]!"), \
			span_notice("You manage to unstrap yourself from [src]!"), blind_cue = "I hear someone get free of their restraints!")
		return ..()

/obj/structure/bondage/gloryhole
	name = "gloryhole"
	desc = "A wooden partition with a suspicious hole."
	icon_state = "gloryhole"
	dir = SOUTH
	density = TRUE
	layer = MOB_LAYER
	plane = GAME_PLANE
	buckleverb = "position"
	buckle_blocks_spells = FALSE
	buckled_pixel_rotation_limit = PIXEL_ROTATION_STANDING_LIMIT
	var/buckle_offset_x = 0
	var/buckle_offset_y = 1
	var/obj/item/reagent_containers/glass/placed_container
	var/obj/effect/gloryhole_bucket/container_display
	var/placed_container_alpha
	var/placed_container_mouse_opacity

/obj/structure/bondage/gloryhole/iron
	name = "iron gloryhole"
	desc = "A sturdy iron partition with a suspicious hole."
	icon = 'modular_azurepeak/icons/obj/structures/iron_gloryhole.dmi'
	icon_state = "gloryhole_iron"
	color = "#A6A6A6"
	// Match regular iron cell bars (/obj/structure/bars).
	max_integrity = 700
	damage_deflection = 12
	integrity_failure = 0.15
	attacked_sound = list('sound/combat/hits/onmetal/metalimpact (1).ogg', 'sound/combat/hits/onmetal/metalimpact (2).ogg')
	destroy_sound = 'sound/foley/breaksound.ogg'

/obj/structure/bondage/gloryhole/attackby(obj/item/item, mob/user, params)
	if(istype(item, /obj/item/reagent_containers/glass) && isliving(user) && !user.cmode)
		place_liquid_container(item, user)
		return TRUE
	return ..()

/obj/structure/bondage/gloryhole/proc/place_liquid_container(obj/item/reagent_containers/glass/container, mob/living/user)
	if(placed_container)
		to_chat(user, span_warning("There is already a container at [src]."))
		return FALSE
	if(QDELETED(container) || !Adjacent(user) || user.get_active_held_item() != container || !isturf(loc))
		return FALSE
	var/turf/placement_turf = loc
	if(!user.transferItemToLoc(container, placement_turf, silent = FALSE))
		return FALSE
	// Inventory and turf callbacks can move or delete either object during the drop.
	if(QDELETED(src) || QDELETED(container) || loc != placement_turf || container.loc != placement_turf || placed_container)
		return FALSE

	// Keep the actual item on the turf for ordinary spill collection.
	placed_container = container
	placed_container_alpha = container.alpha
	placed_container_mouse_opacity = container.mouse_opacity
	container.alpha = 0
	container.mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	RegisterSignal(container, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING), PROC_REF(clear_container_placement))

	container_display = new(placement_turf)
	container_display.support = src
	container_display.plane = plane
	container_display.layer = layer + 0.01
	container_display.pixel_x = pixel_x
	container_display.pixel_y += pixel_y
	RegisterSignal(container_display, COMSIG_QDELETING, PROC_REF(clear_container_placement))
	return TRUE

/obj/structure/bondage/gloryhole/proc/clear_container_placement()
	SIGNAL_HANDLER
	if(placed_container)
		UnregisterSignal(placed_container, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
		if(!QDELETED(placed_container))
			placed_container.alpha = placed_container_alpha
			placed_container.mouse_opacity = placed_container_mouse_opacity
		placed_container = null
	if(container_display)
		UnregisterSignal(container_display, COMSIG_QDELETING)
		QDEL_NULL(container_display)

/obj/structure/bondage/gloryhole/Moved(atom/old_loc, direction, forced, list/old_locs, momentum_change)
	. = ..()
	if(loc != old_loc)
		clear_container_placement()

/obj/structure/bondage/gloryhole/Destroy()
	clear_container_placement()
	return ..()

/obj/effect/gloryhole_bucket
	name = "placed container"
	icon = 'icons/roguetown/misc/gloryhole_bucket.dmi'
	icon_state = "attached_bucket"
	pixel_y = -4
	mouse_opacity = MOUSE_OPACITY_ICON
	var/obj/structure/bondage/gloryhole/support

/obj/effect/gloryhole_bucket/attack_hand(mob/user)
	if(!QDELETED(support) && Adjacent(user) && !user.get_active_held_item())
		var/obj/item/container = support.placed_container
		if(!QDELETED(container) && container.loc == loc)
			container.attack_hand(user)
	return TRUE

/obj/effect/gloryhole_bucket/Destroy()
	support = null
	return ..()

/obj/structure/bondage/gloryhole/buckle_mob(mob/living/M, force = FALSE, check_loc = TRUE)
	if(force)
		return ..()
	if(!M || !isturf(M.loc) || !Adjacent(M))
		to_chat(M, span_warning("I need to be next to \the [src]."))
		return FALSE
	return ..(M, force, FALSE)

/obj/structure/bondage/gloryhole/post_buckle_mob(mob/living/M)
	. = ..()
	M.set_mob_offsets("bed_buckle", _x = buckle_offset_x, _y = buckle_offset_y)
	M.layer = LYING_MOB_LAYER
	M.plane = GAME_PLANE_LOWER

/obj/structure/bondage/gloryhole/post_unbuckle_mob(mob/living/M)
	. = ..()
	M.reset_offsets("bed_buckle")
	M.plane = initial(M.plane)

/obj/structure/bondage/gloryhole/user_unbuckle_mob(mob/living/buckled_mob, mob/user)
	if(user != buckled_mob && (!isturf(user?.loc) || !Adjacent(user) || get_dir(src, user) != turn(dir, 180)))
		to_chat(user, span_warning("I need to stand behind [src] to unbuckle someone else."))
		return FALSE
	return ..()

/obj/structure/bondage/gloryhole/attack_right(mob/living/user)
	. = ..()
	if(!ishuman(user) || !(user.mobility_flags & MOBILITY_STAND)) // must be standing
		return

	if(.)
		return
	var/adir = get_dir(loc, user)
	switch(adir)
		if(EAST)
			animate(user, pixel_x = -28, time = 2.7)
		if(SOUTH)
			animate(user, pixel_y = 26, time = 2.7)
		if(WEST)
			animate(user, pixel_x = 28, time = 2.7)
		else
			return
	user.is_shifted = TRUE
	user.passthroughable |= (NORTH | EAST | SOUTH | WEST)

/obj/structure/bondage/gloryhole/CanPass(atom/movable/mover, turf/target)
	if(has_buckled_mobs())
		return FALSE
	return get_dir(loc, mover) != dir

/obj/structure/bondage/gloryhole/Initialize(mapload)
	. = ..()
	init_connect_loc_element()

/obj/structure/bondage/gloryhole/MiddleMouseDrop_T(atom/movable/dragged, mob/living/user)
	if(!has_buckled_mobs() || !ishuman(dragged))
		return ..()
	var/mob/living/buckled_user = locate() in buckled_mobs
	if(isnull(buckled_user) || !istype(buckled_user)) // nobody's home, abort
		return ..()
	if((buckled_user == user) && ishuman(user) && ishuman(dragged) && !user.mmb_intent) // if buckled mob middle click dragged onto non-gloryhole buckled mob, open sexcon
		dragged.MiddleMouseDrop_T(user, user)
		return
	if((dragged == user) && ishuman(user) && !user.mmb_intent) // if non-buckled mob middle click dragged onto gloryhole buckled mob, open sexcon
		buckled_user.MiddleMouseDrop_T(user, user)
		return
	return ..()

/obj/structure/bondage/gloryhole/proc/init_connect_loc_element()
	var/static/list/loc_connections = list(COMSIG_ATOM_EXIT = PROC_REF(on_exit))
	AddElement(/datum/element/connect_loc, loc_connections)

/obj/structure/bondage/gloryhole/proc/on_exit(datum/source, atom/movable/leaving, atom/new_location)
	SIGNAL_HANDLER

	if(dir in CORNERDIRS)
		return

	if(isobserver(leaving))
		return

	if(get_dir(leaving.loc, new_location) != dir)
		return

	leaving.Bump(src)
	return COMPONENT_ATOM_BLOCK_EXIT

/obj/structure/bondage/torture_table
	name = "torture table"
	desc = "A cruel table meant for restraining captives."
	icon = 'icons/roguetown/misc/64x64.dmi'
	icon_state = "tort_table"
	base_pixel_x = -16
	base_pixel_y = 0
	pixel_x = -16
	pixel_y = 0
	layer = TABLE_LAYER
	plane = GAME_PLANE
	buckle_lying = 90
	breakoutextra = 2 MINUTES
	max_integrity = 250
	debris = list(/obj/item/natural/wood/plank = 1)
	var/buckle_offset_y = 8

/obj/structure/bondage/torture_table/post_buckle_mob(mob/living/M)
	. = ..()
	M.set_mob_offsets("bed_buckle", _x = 0, _y = buckle_offset_y)

/obj/structure/bondage/torture_table/post_unbuckle_mob(mob/living/M)
	. = ..()
	M.reset_offsets("bed_buckle")

/obj/structure/bondage/torture_table/user_unbuckle_mob(mob/living/buckled_mob, mob/living/user)
	// Someone else is unbuckling the victim
	if(user != buckled_mob)
		user.visible_message(span_notice("[user] starts unchaining [buckled_mob] from [src]..."), \
			span_notice("You start unchaining [buckled_mob] from [src]..."), blind_cue = "I hear chains being loosened.")
		if(do_after(user, 3 SECONDS, src))
			return ..()
		return

	// Victim trying to unbuckle self (long struggle)
	to_chat(user, span_warning("You struggle against the tight chains..."))
	if(do_after(user, 3 MINUTES, src))
		user.visible_message(span_warning("[user] manages to unstrap [user.p_them()]self from [src]!"), \
			span_notice("You manage to unstrap yourself from [src]!"), blind_cue = "I hear someone get free of their restraints!")
		return ..()

/obj/structure/bondage/torture_table/lever
	name = "torture table lever"
	desc = "A torture table with a built-in lever mechanism. Right click to use the lever."
	icon = 'icons/roguetown/misc/64x64.dmi'
	icon_state = "tort_table_lever"

/obj/structure/bondage/torture_table/lever/attack_right(mob/user)
	. = ..()
	if(.)
		return
	if(!has_buckled_mobs())
		to_chat(user, span_warning("There is nobody to tighten the chains on..."))
		return
	var/mob/living/L = locate() in buckled_mobs
	if(!L)
		return
	if(user == L)
		to_chat(user, span_warning("I can't reach the lever..."))
		return
	playsound(src, 'sound/foley/winch.ogg', 100, extrarange = 3)
	user.visible_message(span_warning("[user] begins to ratchet the chains on [L]!"), span_warning("You start tightening the chains!"), blind_cue = "I hear chains ratcheting tighter.")
	if(do_after(user, 2 SECONDS, src))
		var/mob/living/L_double_check = locate() in buckled_mobs
		if(!L_double_check || L != L_double_check) // they got off, abort
			return
		var/def_zone = pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM)
		var/obj/item/bodypart/BP = L.get_bodypart(def_zone)
		if(BP)
			L.visible_message(span_boldwarning("Chains pull and rip into [L]'s [BP.name]!"), span_userdanger("Chains rip into my [BP.name]!"))
			L.emote("agony")
			BP.add_wound(/datum/wound/fracture)
			BP.update_disabled()
			L.apply_damage(90, BRUTE, def_zone)
			L.Paralyze(80)
