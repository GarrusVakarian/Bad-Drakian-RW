/mob
	/// If we are in the shifting setting.
	var/shifting = FALSE
	/// Cosmetic angle, independent of posture and facing.
	var/pixel_rotation = 0

	/// Takes the four cardinal direction defines. Any atoms moving into this atom's tile will be allowed to from the added directions.
	var/passthroughable = NONE

/datum/keybinding/mob/pixel_shift
	hotkey_keys = list() // purposefully left blank
	hold_binding = TRUE
	name = "pixel_shift"
	full_name = "Pixel Shift"
	description = "Hold to pose with your movement and Pixel Rotate keys. Use your empty hand with a grab in the other hand to pose the grabbed person."

/datum/keybinding/mob/pixel_shift/down(client/user)
	. = ..()
	if(.)
		return
	var/mob/M = user.mob
	if(!M)
		return FALSE
	if(!M.shifting)
		user.next_move_dir_add = NONE
		user.next_move_dir_sub = NONE
	M.shifting = TRUE
	return TRUE

/datum/keybinding/mob/pixel_shift/up(client/user)
	. = ..()
	if(.)
		return
	var/mob/M = user.mob
	if(!M)
		return FALSE
	M.shifting = FALSE
	user.next_move_dir_add = NONE
	user.next_move_dir_sub = NONE
	user.calculate_move_dir()
	return TRUE

/datum/keybinding/mob/pixel_rotate_left
	hotkey_keys = list("Q")
	name = KEYBIND_PIXEL_ROTATE_LEFT
	full_name = "Pixel Rotate Left"
	description = "Rotate left while holding Pixel Shift."

/datum/keybinding/mob/pixel_rotate_right
	hotkey_keys = list("E")
	name = KEYBIND_PIXEL_ROTATE_RIGHT
	full_name = "Pixel Rotate Right"
	description = "Rotate right while holding Pixel Shift."

/mob/proc/unpixel_shift()
	return

/mob/living/unpixel_shift()
	. = ..()
	reset_pixel_rotation()
	passthroughable = NONE
	if(is_shifted)
		is_shifted = FALSE
		pixel_x = get_standard_pixel_x_offset()
		pixel_y = get_standard_pixel_y_offset(lying)
		on_pixel_pose_changed()

/mob/proc/pixel_shift(direction)
	return

/mob/living/set_pull_offsets(mob/living/pull_target, grab_state)
	pull_target.unpixel_shift()
	return ..()

/mob/living/reset_pull_offsets(mob/living/pull_target, override)
	pull_target.unpixel_shift()
	return ..()

/mob/living/pixel_shift(direction)
	var/previous_x = pixel_x
	var/previous_y = pixel_y
	passthroughable = NONE
	if(CHECK_BITFIELD(direction, NORTH))
		if(pixel_y <= PIXEL_SHIFT_MAXIMUM + base_pixel_y)
			pixel_y++
			is_shifted = TRUE
	if(CHECK_BITFIELD(direction, EAST))
		if(pixel_x <= PIXEL_SHIFT_MAXIMUM + base_pixel_x)
			pixel_x++
			is_shifted = TRUE
	if(CHECK_BITFIELD(direction, SOUTH))
		if(pixel_y >= -PIXEL_SHIFT_MAXIMUM + base_pixel_y)
			pixel_y--
			is_shifted = TRUE
	if(CHECK_BITFIELD(direction, WEST))
		if(pixel_x >= -PIXEL_SHIFT_MAXIMUM + base_pixel_x)
			pixel_x--
			is_shifted = TRUE

	// Yes, I know this sets it to true for everything if more than one is matched.
	// Movement doesn't check diagonals, and instead just checks EAST or WEST, depending on where you are for those.
	if(pixel_y > PIXEL_SHIFT_PASSABLE_THRESHOLD)
		passthroughable |= EAST | SOUTH | WEST
	if(pixel_x > PIXEL_SHIFT_PASSABLE_THRESHOLD)
		passthroughable |= NORTH | SOUTH | WEST
	if(pixel_y < -PIXEL_SHIFT_PASSABLE_THRESHOLD)
		passthroughable |= NORTH | EAST | WEST
	if(pixel_x < -PIXEL_SHIFT_PASSABLE_THRESHOLD)
		passthroughable |= NORTH | EAST | SOUTH
	if(pixel_x != previous_x || pixel_y != previous_y)
		on_pixel_pose_changed()

/mob/proc/on_pixel_pose_changed()
	return

/mob/living/CanPass(atom/movable/mover, turf/target)
	if(!mover)	//On rare occasions, there isn't a mover present.
		return ..()
	// Make sure to not allow projectiles of any kind past where they normally wouldn't.
	if(!istype(mover, /obj/projectile) && !mover?.throwing && passthroughable & get_dir(src, mover))
		return TRUE
	return ..()

/datum/keybinding/mob/pixel_rotate_reset
	hotkey_keys = list()
	name = "pixel_rotate_reset"
	full_name = "Pixel Rotate: Reset"
	description = "Reset cosmetic rotation while keeping your pixel position."

/datum/keybinding/mob/pixel_rotate_reset/down(client/user)
	var/mob/living/target = user.mob.get_pixel_shift_target(allow_buckled_rotation = TRUE)
	if(isliving(target))
		target.reset_pixel_rotation()
		if(target != user.mob)
			user.mob.update_vision_cone()
	return TRUE

/mob/proc/pixel_rotate(angle)
	return

/mob/living/carbon/pixel_rotate(angle)
	if(notransform || !isturf(loc))
		return
	var/rotation_limit = (mobility_flags & MOBILITY_STAND) ? PIXEL_ROTATION_STANDING_LIMIT : PIXEL_ROTATION_FULL_TURN
	if(buckled)
		if(buckled.buckled_pixel_rotation_limit)
			rotation_limit = buckled.buckled_pixel_rotation_limit
		else if(!isliving(buckled) || !buckled.GetComponent(/datum/component/riding))
			return
	if(rotation_limit < PIXEL_ROTATION_FULL_TURN)
		// Stored angles wrap through 360. Limited poses lean relative to their base angle.
		var/current_lean = pixel_rotation > 180 ? pixel_rotation - PIXEL_ROTATION_FULL_TURN : pixel_rotation
		var/new_lean = clamp(current_lean + angle, -rotation_limit, rotation_limit)
		angle = new_lean - current_lean
	if(!angle)
		return
	var/matrix/new_transform = matrix(transform)
	new_transform.Turn(angle)
	transform = new_transform
	// Refresh the cached self-image used by the field-of-view system.
	update_vision_cone()
	pixel_rotation = ((pixel_rotation + angle) % 360 + 360) % 360
	is_shifted = TRUE
	on_pixel_pose_changed()

/mob/living/proc/reset_pixel_rotation()
	if(!pixel_rotation)
		return
	var/matrix/new_transform = matrix(transform)
	new_transform.Turn(-pixel_rotation)
	transform = new_transform
	// Refresh the cached self-image used by the field-of-view system.
	update_vision_cone()
	pixel_rotation = 0
	on_pixel_pose_changed()

/client
	/// Share one rotation step per tick between initial presses and held input.
	var/next_pixel_rotation = 0

/// null leaves a key available to movement. NONE reserves the active Pixel Shift chord.
/client/proc/pixel_rotation_key_direction(key)
	var/list/shift_chords = held_keybindings["pixel_shift"]
	for(var/chord in shift_chords)
		if(key in shift_chords[chord])
			return NONE
	var/direction = pixel_rotation_binding(get_held_key_chord(key))
	if(direction)
		return direction
	// A modifier held to activate Pixel Shift also allows the plain rotation binding.
	for(var/chord in shift_chords)
		direction = pixel_rotation_binding(get_held_key_chord(key, shift_chords[chord]))
		if(direction)
			return direction
	return null

/client/proc/pixel_rotation_binding(chord)
	var/list/bindings = prefs.key_bindings[chord]
	var/direction = NONE
	if(KEYBIND_PIXEL_ROTATE_LEFT in bindings)
		direction |= WEST
	if(KEYBIND_PIXEL_ROTATE_RIGHT in bindings)
		direction |= EAST
	return direction

/// Repeat held rotations and return the directions still available for pixel movement.
/client/proc/process_pixel_shift_input()
	var/rotation_dir = NONE
	var/movement_dir = NONE
	for(var/key in keys_held)
		var/key_direction = pixel_rotation_key_direction(key)
		if(isnull(key_direction))
			movement_dir |= movement_keys[key]
		else
			rotation_dir |= key_direction
			next_move_dir_add &= ~movement_keys[key]
	if(rotation_dir == WEST)
		step_pixel_rotation(-5)
	else if(rotation_dir == EAST)
		step_pixel_rotation(5)
	return movement_dir

/client/proc/step_pixel_rotation(angle)
	if(world.time < next_pixel_rotation)
		return
	next_pixel_rotation = world.time + world.tick_lag
	var/mob/target = mob.get_pixel_shift_target(allow_buckled_rotation = TRUE)
	target?.pixel_rotate(angle)
	if(target && target != mob)
		mob.update_vision_cone()

/mob/proc/shift_pixel_pose(direction)
	var/mob/target = get_pixel_shift_target()
	target?.pixel_shift(direction)

/mob/living/carbon/human/shift_pixel_pose(direction)
	if(stat == CONSCIOUS && !notransform && has_buckled_mobs() && has_active_hand() && !get_active_held_item())
		var/datum/component/riding/human/riding = GetComponent(/datum/component/riding/human)
		if(riding?.shift_shoulder_passenger(direction))
			return
	return ..()

/// Resolve the pose target afresh so hand swaps and released grabs take effect immediately.
/mob/proc/get_pixel_shift_target(allow_buckled_rotation = FALSE)
	return src

/mob/living/carbon/get_pixel_shift_target(allow_buckled_rotation = FALSE)
	if(stat != CONSCIOUS || notransform)
		return
	if(get_active_held_item() || !has_active_hand())
		return src
	var/obj/item/grabbing/grab = get_inactive_held_item()
	if(!istype(grab))
		return src
	if(QDELETED(grab) || grab.grabbee != src || !isliving(grab.grabbed))
		return
	var/mob/living/target = grab.grabbed
	if(QDELETED(target) || !Adjacent(target) || target.notransform || !isturf(target.loc))
		return
	// Only angle changes may target a buckled occupant, and only on furniture that allows them.
	if(target.buckled && !(allow_buckled_rotation && target.buckled.buckled_pixel_rotation_limit))
		return
	return target
