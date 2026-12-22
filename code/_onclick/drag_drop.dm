/*
	MouseDrop:

	Called on the atom you're dragging.  In a lot of circumstances we want to use the
	receiving object instead, so that's the default action.  This allows you to drag
	almost anything into a trash can.
*/
/atom/MouseDrop(atom/over, src_location, over_location, src_control, over_control, params)
	if(!usr || !over)
		return
	if(SEND_SIGNAL(src, COMSIG_MOUSEDROP_ONTO, over, usr) & COMPONENT_CANCEL_MOUSEDROP_ONTO)	//Whatever is receiving will verify themselves for adjacency.
		return
	if(!Adjacent(usr) || !over.Adjacent(usr))
		return // should stop you from dragging through windows
	var/list/L = params2list(params)
	if (L["right"] && over != src)
		if(over.RightMouseDrop_T(src, usr))
			return TRUE
	else if (L["middle"])
		over.MiddleMouseDrop_T(src,usr)
	else
		if(over == src)
			return usr.client.Click(src, src_location, src_control, params)
		var/mob/actor = usr
		var/turf/source_turf = isturf(loc) ? loc : null
		var/handled = over.MouseDrop_T(src, actor)
		if(handled || QDELETED(actor) || QDELETED(src) || QDELETED(over) || !isitem(src) || !source_turf || loc != source_turf || actor.cmode)
			return
		if(!L["icon-x"] || !L["icon-y"])
			return
		if(!(isturf(over) || istype(over, /obj/structure/table) || istype(over, /obj/structure/flora/roguetree/stump) || istype(over, /obj/structure/rack)))
			return
		var/turf/drop_turf = get_turf(over)
		var/obj/item/item = src
		if(item.item_flags & (ABSTRACT | IN_STORAGE))
			return
		var/modifier = 1
		if(!isliving(actor))
			if(source_turf != drop_turf || !prob(10))
				return
			modifier = 16
		if(source_turf != drop_turf)
			var/mob/living/user = actor
			if(user.incapacitated() || !Adjacent(user) || !over.Adjacent(user) || !item.try_mouse_drop_to_turf(source_turf, drop_turf))
				return
		var/pixel_limit = world.icon_size / 2
		var/placement_x = item.base_pixel_x + round(CLAMP(text2num(L["icon-x"]) - pixel_limit, -pixel_limit, pixel_limit) / modifier)
		var/placement_y = item.base_pixel_y + round(CLAMP(text2num(L["icon-y"]) - pixel_limit, -pixel_limit, pixel_limit) / modifier)
		animate(item, pixel_x = placement_x, pixel_y = placement_y, time = 0.4 SECONDS, easing = CUBIC_EASING)

/obj/item/proc/try_mouse_drop_to_turf(turf/source_turf, turf/drop_turf)
	if(!source_turf || !drop_turf || loc != source_turf || anchored || (item_flags & (ABSTRACT | IN_STORAGE)))
		return FALSE
	if(source_turf.z != drop_turf.z || get_dist(source_turf, drop_turf) != 1 || !Adjacent(drop_turf))
		return FALSE
	return Move(drop_turf, get_dir(source_turf, drop_turf)) && loc == drop_turf

// receive a mousedrop
/atom/proc/MouseDrop_T(atom/dropping, mob/user)
	SEND_SIGNAL(src, COMSIG_MOUSEDROPPED_ONTO, dropping, user)
	return

// Preserve existing right-drag behavior unless a receiver handles it separately.
/atom/proc/RightMouseDrop_T(atom/dropping, mob/user)
	MouseDrop_T(dropping, user)

/atom/proc/MiddleMouseDrop_T(atom/dropping, mob/user)
	if(dropping == user && isliving(user))
		var/mob/living/L = user
		if(L.try_handle_middle_targeted_spell(src))
			return
	SEND_SIGNAL(src, COMSIG_MOUSEDROPPED_ONTO, dropping, user)
	return

/client
	var/list/atom/selected_target[2]
	var/obj/item/active_mousedown_item = null
	var/mouseParams = ""
	var/mouseLocation = null
	var/mouseObject = null
	var/mouseControlObject = null
	var/middragtime = 0
	var/atom/middragatom
	var/tcompare
	var/item_pickup_press_params
	var/turf/item_pickup_press_turf
	var/charging = 0
	var/chargedprog = 0
	var/sections
	var/lastplayed
	var/part
	var/goal
	var/progress
	var/doneset
	/// world.time at which the current charge reached full.
	var/full_charge_time = 0
	var/aghost_toggle
	var/show_lobby_ooc = TRUE // Admin preference: see lobby OOC even when not in lobby
	var/charge_start_time = 0
	var/charge_start_timeofday = 0
	/// Spell that earned the current mouse charge, retained until release is handled.
	var/obj/effect/proc_holder/spell/charging_spell
	var/last_cooldown_warn = 0
	var/charge_was_blocked_by_cooldown = FALSE

/atom
	var/blockscharging = FALSE

/client/proc/get_incapacitated_invocation(list/modifiers)
	if(!modifiers["middle"] || modifiers["left"] || modifiers["right"] || modifiers["shift"] || modifiers["ctrl"] || modifiers["alt"])
		return null
	var/obj/effect/proc_holder/spell/invoked/spell = mob.ranged_ability
	if(!QDELETED(spell) && istype(spell) && mob.mmb_intent?.type == INTENT_SPELL && spell.can_cast_while_incapacitated(mob))
		return spell
	return null

/client/MouseDown(object, location, control, params)
	flush_pending_map_click()
	item_pickup_press_params = null
	item_pickup_press_turf = null
	charge_was_blocked_by_cooldown = FALSE
	// A second press cancels the charge before the normal mouse-up cleanup.
	if(charging && istype(charging_spell, /obj/effect/proc_holder/spell/invoked/invisibility/gnoll))
		mob.stop_attack()
		return
	charging_spell = null
	var/list/modifiers = params2list(params)

	var/obj/effect/proc_holder/spell/invoked/incapacitated_invocation
	if(mob.incapacitated())
		incapacitated_invocation = get_incapacitated_invocation(modifiers)
		if(!incapacitated_invocation)
			return

	if(mob.stat != CONSCIOUS && !incapacitated_invocation)
		mob.atkswinging = null
		charging = null
		STOP_PROCESSING(SSmousecharge, src)
		mouse_pointer_icon = 'icons/effects/mousemice/human.dmi'
		return

	tcompare = object

	if(mouse_down_icon)
		mouse_pointer_icon = mouse_down_icon

	var/delay = incapacitated_invocation ? null : mob.CanMobAutoclick(object, location, params)

	var/was_charging = charging

	if(was_charging && mob.used_intent)
		mob.used_intent.on_mouse_up()

	mob.atkswinging = null
	charging = 0
	chargedprog = 0
	progress = 0
	goal = 0

	if(was_charging)
		STOP_PROCESSING(SSmousecharge, src)
		mouse_pointer_icon = 'icons/effects/mousemice/human.dmi'
		return

	if(is_erp_panel_click(modifiers) && ishuman(mob) && ishuman(object))
		return

	if(incapacitated_invocation)
		// Only the spell uses this input. Held items and ordinary clicks stay blocked.
		handle_middle_click(object, params, modifiers)
		if(!charging)
			mob.stop_attack()
		return

	if(!mob.fixedeye)
		mob.set_tempfixeye(TRUE)
		mob.nodirchange = TRUE

	if(!delay && mob.cmode && isitem(object) && is_plain_item_pickup_click(modifiers) && !mob.get_active_held_item() && !mob.in_throw_mode)
		var/obj/item/item = object
		if(modifiers["screen-loc"] && isturf(location) && item.loc == location)
			item_pickup_press_params = params
			item_pickup_press_turf = location

	if(delay)
		selected_target[1] = object
		selected_target[2] = params
		while(selected_target[1])
			Click(selected_target[1], location, control, selected_target[2])
			sleep(delay)

	active_mousedown_item = mob.canMobMousedown(object, location, params)
	if(active_mousedown_item)
		active_mousedown_item.onMouseDown(object, location, params, mob)

	if(modifiers["right"])
		handle_right_click(object, location, control, params, modifiers)
	else if(modifiers["middle"])
		handle_middle_click(object, params, modifiers)
	else if(modifiers["left"])
		handle_left_click(object, location, control, params, modifiers)

/client/proc/handle_right_click(atom/object, location, control, params, list/modifiers)
	if(!istype(object, /atom/movable/screen) && mob.oactive && !mob.can_perform_combat_action(object))
		return
	mob.face_atom(object, location, control, params)

	mob.atkswinging = "right"
	if(mob.oactive)
		var/cooldown = (mob.active_hand_index == 2) ? mob.next_lmove : mob.next_rmove
		if(cooldown > world.time)
			charge_was_blocked_by_cooldown = TRUE
			return
		mob.used_intent = mob.o_intent
		if(mob.used_intent.get_chargetime() && !object.blockscharging && !mob.in_throw_mode)
			mob.face_atom(object, location, control, params)
			updateprogbar()
		else
			mouse_pointer_icon = 'icons/effects/mousemice/human_attack.dmi'
	else
		mouse_pointer_icon = 'icons/effects/mousemice/human_looking.dmi'

/client/proc/handle_middle_click(atom/object, params, list/modifiers)
	if(!istype(object, /atom/movable/screen) && mob.mmb_intent && !mob.can_perform_combat_action(object))
		return
	if(mob.next_move > world.time)
		charge_was_blocked_by_cooldown = TRUE
		return

	mob.atkswinging = "middle"
	if(mob.mmb_intent)
		mob.used_intent = mob.mmb_intent
		if(mob.used_intent.type == INTENT_SPELL && mob.ranged_ability)
			var/obj/effect/proc_holder/spell/S = mob.ranged_ability
			// Mouse-up handles a revival rite's self-target as private instructions.
			if(object == mob && istype(S, /obj/effect/proc_holder/spell/invoked/revival_rite))
				return
			if(!S.cast_check(TRUE, mob))
				return

	if(!mob.mmb_intent)
		mouse_pointer_icon = 'icons/effects/mousemice/human_looking.dmi'
	else
		if(mob.mmb_intent.get_chargetime() && !object.blockscharging)
			updateprogbar()
		else
			mouse_pointer_icon = mob.mmb_intent.pointer

/client/proc/handle_left_click(atom/object, location, control, params, list/modifiers)
	if(!istype(object, /atom/movable/screen) && !mob.can_perform_combat_action(object))
		return
	if(!modifiers["shift"] || mob.BehindAtom(object, mob.dir))
		mob.face_atom(object, location, control, params)
	if(modifiers["right"])
		return

	var/cooldown = (mob.active_hand_index == 1) ? mob.next_lmove : mob.next_rmove
	if(cooldown > world.time)
		charge_was_blocked_by_cooldown = TRUE
		return

	mob.atkswinging = "left"
	mob.used_intent = mob.a_intent
	if(mob.used_intent.get_chargetime() && !object.blockscharging && !mob.in_throw_mode)
		updateprogbar()
	else
		mouse_pointer_icon = 'icons/effects/mousemice/human_attack.dmi'

/mob
	var/datum/intent/curplaying

/atom/proc/should_click_on_mouse_up(atom/original_object)
	return TRUE

/client/MouseUp(object, location, control, params)
	flush_pending_map_click()
	var/press_params = item_pickup_press_params
	var/turf/press_turf = item_pickup_press_turf
	item_pickup_press_params = null
	item_pickup_press_turf = null
	var/was_charging
	if(charging && isliving(mob))
		update_to_mob(mob, 0)
		was_charging = TRUE
		if(istype(charging_spell, /obj/effect/proc_holder/spell/invoked/invisibility/gnoll))
			var/list/release = params2list(params)
			if(mob.atkswinging != "middle" || mob.stat != CONSCIOUS || !release["middle"] || release["left"] || release["right"])
				mob.stop_attack()

	charging = 0

	mouse_pointer_icon = 'icons/effects/mousemice/human.dmi'

	if(mob.curplaying)
		mob.curplaying.on_mouse_up()

	if(mob.tempfixeye)
		mob.tempfixeye = FALSE

		if(!mob.fixedeye)
			mob.nodirchange = FALSE

	mob.update_eye_intent_hud()

	if(!mob.atkswinging)
		return

	var/list/modifiers = params2list(params)
	if(was_charging && mob.atkswinging == "middle" && charging_spell?.allow_incapacitated_cast && mob.incapacitated())
		var/obj/effect/proc_holder/spell/invoked/incapacitated_invocation = get_incapacitated_invocation(modifiers)
		var/atom/target = object
		if(istype(target, /atom/movable/screen/click_catcher))
			target = params2turf(modifiers["screen-loc"], get_turf(eye), src)
		if(incapacitated_invocation == charging_spell && mob.click_intercept == incapacitated_invocation && tcompare && get_turf(target) && target.should_click_on_mouse_up(tcompare) && world.time > mob.next_click)
			mob.check_click_intercept(params, target)
		mob.stop_attack()
		return

	if(modifiers["left"])
		if(mob.atkswinging != "left")
			mob.atkswinging = null
			return
	if(modifiers["right"])
		if(mob.oactive)
			if(mob.atkswinging != "right")
				mob.atkswinging = null
				return

	if(mob.stat != CONSCIOUS)
		chargedprog = 0
		mob.atkswinging = null
		mouse_pointer_icon = 'icons/effects/mousemice/human.dmi'
		return

	if (mouse_up_icon)
		mouse_pointer_icon = mouse_up_icon
	selected_target[1] = null

	if(tcompare)
		var/atom/target_atom = object
		var/is_spell_release = mob.atkswinging == "middle" && mob.used_intent?.type == INTENT_SPELL && istype(mob.ranged_ability, /obj/effect/proc_holder/spell/invoked)
		if(istype(target_atom) && target_atom.should_click_on_mouse_up(tcompare) && (tcompare != mob || is_spell_release) && (mob.atkswinging == "middle" || mob.used_intent?.tranged || (mob.atkswinging && object != tcompare)))
			var/obj/item/pressed_item = tcompare
			if(press_params && !was_charging && !active_mousedown_item && mob.cmode && mob.atkswinging == "left" && !mob.get_active_held_item() && !mob.in_throw_mode && istype(pressed_item) && pressed_item.loc == press_turf && is_item_pickup_drag(pressed_item, target_atom, modifiers, press_params))
				Click(pressed_item, press_turf, control, press_params)
			else
				target_atom.Click(location, control, params)
		tcompare = null

	if(active_mousedown_item)
		active_mousedown_item.onMouseUp(object, location, params, mob)
		active_mousedown_item = null

	if(was_charging)
		mob.stop_attack()

/// Only unmodified left input can be recovered as a pickup click.
/proc/is_plain_item_pickup_click(list/modifiers)
	return modifiers["left"] && !modifiers["right"] && !modifiers["middle"] && !modifiers["shift"] && !modifiers["ctrl"] && !modifiers["alt"]

/client/proc/is_item_pickup_drag(obj/item/item, atom/over, list/release, press_params)
	if(over != item.loc && (!istype(over, /obj/structure/rack) || over.loc != item.loc))
		return FALSE
	if(!is_plain_item_pickup_click(release) || !item.Adjacent(mob) || !over.Adjacent(mob))
		return FALSE
	// A storage item can handle the gesture as a real drop, for example by emptying onto the floor.
	if(SEND_SIGNAL(item, COMSIG_CONTAINS_STORAGE))
		return FALSE
	var/list/press = params2list(press_params)
	return is_tiny_item_pickup_motion(press["screen-loc"], release["screen-loc"], view)

/// Screen coordinates stay comparable when the cursor moves from the sprite to the surface under it.
/proc/is_tiny_item_pickup_motion(start_loc, end_loc, view)
	var/static/regex/mouse_screen_loc = regex(@"^-?[0-9]+:-?[0-9]+,-?[0-9]+:-?[0-9]+$")
	if(!start_loc || !end_loc || !mouse_screen_loc.Find(start_loc) || !mouse_screen_loc.Find(end_loc))
		return FALSE
	var/list/start = screen_loc_to_offset(start_loc, view)
	var/list/end = screen_loc_to_offset(end_loc, view)
	var/dx = start[1] - end[1]
	var/dy = start[2] - end[2]
	return dx * dx + dy * dy <= 9

/client/proc/updateprogbar(atom/clicked_object)
	if(!mob)
		return
	if(!isliving(mob))
		return
	var/mob/living/L = mob
	if(!L.used_intent.can_charge(clicked_object))
		return
	L.used_intent.prewarning()

	if(!charging) //This is for spell charging
		charging = 1
		L.used_intent.on_charge_start()
		L.update_charging_movespeed(L.used_intent)
		progress = 0
		charge_start_time = world.time
		charge_start_timeofday = world.timeofday
		sections = null //commented //From what I can tell, this used to be for the mouse icon changing per % of the cast.
		goal = L.used_intent.get_chargetime() //How much charge to get in order to cast
		if(L.used_intent.type == INTENT_SPELL)
			charging_spell = L.ranged_ability
		part = 1
		lastplayed = 0
		doneset = 0
		chargedprog = 0
		full_charge_time = 0
		START_PROCESSING(SSmousecharge, src)

/client/Destroy()
	STOP_PROCESSING(SSmousecharge, src)
	return ..()

/client/process(seconds_per_tick)
	if(!isliving(mob))
		return PROCESS_KILL
	var/mob/living/L = mob
	if(!L?.client || !update_to_mob(L, seconds_per_tick))
		if(L.curplaying)
			L.curplaying.on_mouse_up()
		L.update_charging_movespeed()
		return PROCESS_KILL

/client/proc/update_to_mob(mob/living/L, seconds_per_tick)
	if(charging)
		var/expected_timeofday = charge_start_timeofday + goal
		var/actual_timeofday = world.timeofday
		var/lag_buffer = max(0, (expected_timeofday - progress - actual_timeofday))

		if(progress < goal - lag_buffer) // Add a lag buffer to prevent accidentally losing a full charge due to a lag spike
			progress = world.time - charge_start_time
			progress = min(progress, goal)
			chargedprog = ((progress / goal) * 100)
			var/new_icon = SSmousecharge.access(chargedprog)
			if(mouse_pointer_icon != new_icon)
				mouse_pointer_icon = new_icon
		else //Fully charged spell
			if(!doneset)
				doneset = 1
				full_charge_time = world.time
				chargedprog = 100
				if(!(mob.used_intent.charge_pointer & mob.used_intent.charged_pointer))
					mouse_pointer_icon = 'icons/effects/mousemice/charge/default/100.dmi'
				else
					mouse_pointer_icon = mob.used_intent.charged_pointer
// Now we are done messing with the mouse_pointer_icon
//				if(sections)
//					L.say(L.used_intent.charge_invocation[L.used_intent.charge_invocation.len])
				if(L.curplaying && !L.used_intent.keep_looping)
					playsound(L, 'sound/magic/charged.ogg', 100, TRUE)
					L.curplaying.on_mouse_up()
				chargedprog = 100
				var/new_icon = 'icons/effects/mousemice/swang/acharged.dmi'
				if(mouse_pointer_icon != new_icon)
					mouse_pointer_icon = new_icon
			else
				var/drain = L.used_intent.get_chargedrain(world.time - full_charge_time)
				if(L.used_intent.ease_off_on_exhaust && L.would_exhaust(drain))
					to_chat(L, span_warning("My arms tremble; I ease off before I collapse."))
					L.stop_attack()
				else if(!L.stamina_add(drain))
					L.stop_attack()
		return TRUE
	else
		return FALSE

/mob/proc/CanMobAutoclick(object, location, params)
	pass()

/mob/living/carbon/CanMobAutoclick(atom/object, location, params)
	if(!object.IsAutoclickable())
		return
	var/obj/item/h = get_active_held_item()
	if(h)
		. = h.CanItemAutoclick(object, location, params)

/mob/proc/canMobMousedown(atom/object, location, params)

/mob/living/carbon/canMobMousedown(atom/object, location, params)
	var/obj/item/H = get_active_held_item()
	if(H)
		. = H.canItemMouseDown(object, location, params)

/obj/item/proc/CanItemAutoclick(object, location, params)

/obj/item/proc/canItemMouseDown(object, location, params)
	if(canMouseDown)
		return src

/obj/item/proc/onMouseDown(object, location, params, mob)
	return

/obj/item/proc/onMouseUp(object, location, params, mob)
	return

/obj/item/gun/CanItemAutoclick(object, location, params)
	. = automatic

/atom/proc/IsAutoclickable()
	. = 1

/atom/movable/screen/IsAutoclickable()
	. = 0

/atom/movable/screen/click_catcher/IsAutoclickable()
	. = 1

/client/MouseDrag(src_object,atom/over_object,src_location,over_location,src_control,over_control,params)

	if(mob.incapacitated())
		return

	if(mob.hud_used?.action_buttons_rearranging && istype(src_object, /atom/movable/screen/movable/action_button))
		var/atom/movable/screen/movable/action_button/dragged_button = src_object
		dragged_button.update_action_drag_target(mob, over_object)
		return

	var/list/L = params2list(params)
	// Opening or moving storage must not also click the drag's release target.
	if(tcompare && L["left"] && !L["middle"] && !L["right"] && src_object != over_object)
		var/atom/dragged = src_object
		if(istype(dragged) && SEND_SIGNAL(dragged, COMSIG_CONTAINS_STORAGE))
			selected_target[1] = null
			mob.stop_attack()
	if (L["middle"])
		if (src_object && src_location != over_location)
			middragtime = world.time
			middragatom = src_object
		else
			middragtime = 0
			middragatom = null
	mob.face_atom(over_object, over_location, over_control, params)

	mouseParams = params
	mouseLocation = over_location
	mouseObject = over_object
	mouseControlObject = over_control
	if(selected_target[1] && over_object && over_object.IsAutoclickable())
		selected_target[1] = over_object
		selected_target[2] = params
	if(active_mousedown_item)
		active_mousedown_item.onMouseDrag(src_object, over_object, src_location, over_location, params, mob)


/obj/item/proc/onMouseDrag(src_object, over_object, src_location, over_location, params, mob)
	return

/client/MouseDrop(src_object, over_object, src_location, over_location, src_control, over_control, params)
	flush_pending_map_click()
	if (middragatom == src_object)
		middragtime = 0
		middragatom = null
	..()
