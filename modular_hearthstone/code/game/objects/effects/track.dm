/turf
	///Default probatility of leaving a track when entering this turf
	var/track_prob = 0

//Base probabilities to leave a track.
/turf/open/floor/rogue/dirt
	track_prob = 20

/turf/open/floor/rogue/grass
	track_prob = 20

/turf/open/floor/rogue/grassyel
	track_prob = 20

/turf/open/floor/rogue/grassred
	track_prob = 20

/turf/open/floor/rogue/grasscold
	track_prob = 20

/turf/open/floor/rogue/snow
	track_prob = 40

/turf/open/floor/rogue/AzureSand
	track_prob = 40

/turf/open/floor/rogue/snowrough
	track_prob = 20

/turf/open/floor/carpet
	track_prob = 20

/turf/open/floor/rogue/wood
	track_prob = 10

/turf/open/floor/rogue/dirt/road
	track_prob = 20

/turf/open/floor/rogue/concrete
	track_prob = 10

/turf/open/floor/rogue/rooftop
	track_prob = 20

/turf/open/floor/rogue/cobble
	track_prob = 6

/turf/open/floor/rogue/blocks
	track_prob = 20

/turf/open/floor/rogue/tile/bath
	track_prob = 40

/turf/open/floor/rogue/tile
	track_prob = 20

/turf/open/floor/rogue/hexstone
	track_prob = 20

/turf/open/floor/rogue/churchmarble
	track_prob = 10

/turf/open/floor/rogue/churchbrick
	track_prob = 10

/turf/open/floor/rogue/cobblerock
	track_prob = 20

//Probabilities end (albeit mud is handled seperately).

//For highlighting tracks
/mob/living/carbon/human
	var/mob/living/current_mark
	var/datum/tracking_mark_observer/tracking_mark_observer

/mob/living/carbon/human/proc/set_tracking_mark(mob/living/mark)
	if(!istype(mark) || QDELETED(mark))
		mark = null
	if(current_mark == mark)
		return
	if(tracking_mark_observer)
		qdel(tracking_mark_observer)
	current_mark = mark
	if(current_mark)
		tracking_mark_observer = new(src, current_mark)
	SEND_SIGNAL(src, COMSIG_HUMAN_TRACKING_MARK_CHANGED)

/// Own the target-deletion signal separately from the mob's enemy and other signal handlers.
/datum/tracking_mark_observer
	var/mob/living/carbon/human/tracker
	var/mob/living/target

/datum/tracking_mark_observer/New(mob/living/carbon/human/new_tracker, mob/living/new_target)
	tracker = new_tracker
	target = new_target
	RegisterSignal(tracker, COMSIG_QDELETING, PROC_REF(on_mob_deleted))
	if(target != tracker)
		RegisterSignal(target, COMSIG_QDELETING, PROC_REF(on_mob_deleted))

/datum/tracking_mark_observer/proc/on_mob_deleted(datum/source)
	SIGNAL_HANDLER
	if(source == tracker)
		qdel(src)
	else
		tracker.set_tracking_mark(null)

/datum/tracking_mark_observer/Destroy(force)
	UnregisterSignal(tracker, COMSIG_QDELETING)
	UnregisterSignal(target, COMSIG_QDELETING)
	if(tracker && tracker.tracking_mark_observer == src)
		tracker.tracking_mark_observer = null
	tracker = null
	target = null
	return ..()

//Analysis levels depending on skillcheck during reveal.
#define ANALYSIS_TERRIBLE 1
#define ANALYSIS_BAD 2
#define ANALYSIS_DECENT 3
#define ANALYSIS_GOOD 4
#define ANALYSIS_PERFECT 5

/obj/effect/track
	name = "\improper track"
	desc = null
	anchored = TRUE
	resistance_flags = FIRE_PROOF | UNACIDABLE | ACID_PROOF
	invisibility = INVISIBILITY_MAXIMUM
	icon = 'modular_hearthstone/icons/obj/effects/track.dmi' //This sucks, but too bad!
	///The visible state for those that know this.
	var/real_icon_state = "tracks"
	///The image knowers see.
	var/image/real_image
	///List of mobs aware of this track.
	var/list/mob/living/known_by = list()
	///When this was created. Adjusts difficulty of locating / analyzing.
	var/creation_time = 0
	/// Distinguishes pooled uses even when they occur in the same tick.
	var/track_generation = 0
	var/in_track_pool = FALSE
	///What kind of foot, or footwear, created this.
	var/track_type = "codersock tracks"
	///Like above, except what you get if you are not good.
	var/ambiguous_track_type = "footwear tracks"
	///The way the mob was facing when this was created. Obviously can be messed with if you e.g. walk backwards.
	var/facing = "nowhere"
	///If the depth of the tracks is abnormal, e.g. because of heavy armor.
	var/depth
	///If the creator was moving in a special way, e.g. running / sneaking. Difficult to discern.
	var/special_movement
	///The exact mob that created this. Only used to see if the spotter can notice their own tracks (fairly easy)
	var/mob/living/creator
	///Some things may be easier or harder to track. This adjusts the base difficulty accordingly.
	var/tracking_modifier = 0
	///Tracks how many tracks have been chain-overwritten before this track. Could indicate a commonly passed area.
	var/overwrites = 0
	///The world.time when this track should expire (used by subsystem)
	var/expiry_time
	///Each viewer owns a distinct image and the client receiving it.
	var/list/viewer_images = list()
	var/list/viewer_clients = list()
	///A preserved dir for the highlights
	var/original_dir
	///Whether this track allows its owner to be Marked
	var/markable = TRUE
	var/mark_start_message = "You start taking note of the person's gait, weight and other distinct features."
	///Base difficulty for noticing these tracks
	var/base_diff = 11
	/// Time for age to add one point of difficulty to spotting and reading this track.
	var/age_penalty_interval = 60 SECONDS

/// Most footprints expire unseen. Special clues can provide their own image and layer.
/obj/effect/track/proc/get_track_image()
	if(!real_image)
		real_image = image(icon, src, real_icon_state, ABOVE_OPEN_TURF_LAYER, original_dir || SOUTH)
	return real_image

/obj/effect/track/Destroy(force)
	for(var/knowing_one as anything in known_by.Copy())
		remove_knower(knowing_one)
	if(creator)
		clear_creator_reference(creator)
	known_by = null
	real_image = null
	SStracks.remove_track(src)
	return ..()

/// Resets track state for reuse from pool - called before recycling
/obj/effect/track/proc/soft_reset()
	track_generation++
	// Clear all knowers
	for(var/knowing_one as anything in known_by.Copy())
		remove_knower(knowing_one)
	known_by = list()

	// Clear creator reference
	if(creator)
		clear_creator_reference(creator)
	creator = null

	// Reset variables to defaults
	creation_time = 0
	expiry_time = 0
	track_type = "codersock tracks"
	ambiguous_track_type = "footwear tracks"
	facing = "nowhere"
	depth = null
	special_movement = null
	tracking_modifier = 0
	overwrites = 0
	original_dir = null
	markable = initial(markable)

	// Reset image
	real_image = null
	real_icon_state = initial(real_icon_state)

/obj/effect/track/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	user.changeNext_move(CLICK_CD_MELEE)
	to_chat(user, span_info("You start concealing the tracks.."))
	if(!do_after(user, 4 SECONDS, target = src))
		return
	to_chat(user, span_warning("Nobody should be able to follow these tracks anymore.."))
	qdel(src)
	return TRUE

///Handles checks for if a mob can reveal this. Also returns FALSE if already known to mob.
/obj/effect/track/proc/check_reveal(mob/living/user)
	if(user in known_by)
		return FALSE
	var/success = FALSE
	if(!HAS_TRAIT(user, TRAIT_PERFECT_TRACKER))
		var/diff = base_diff //Base Tracking Difficulty
		diff += tracking_modifier
		diff += round((world.time - creation_time) / age_penalty_interval, 1)
		diff += rand(0, 5) //Entropy.

		var/competence = user.STAPER
		if(user.mind)
			competence += 2 * user.get_skill_level(/datum/skill/misc/tracking)

		if(competence >= diff)
			success = TRUE
		else if(diff - competence < 5)
			success = prob((100 - ((diff - competence) * 20)))
	else
		success = TRUE
	if(success && user.mind && creator != user)
		user.mind.add_sleep_experience(/datum/skill/misc/tracking, (user.STAINT*2))
	return success

///Handles revealing the track, including checking how well the tracker can analyze it.
/obj/effect/track/proc/handle_revealing(mob/living/user)
	//Second layer of skill check: How much knowledge you get.
	var/analysis_result = 0
	if(!HAS_TRAIT(user, TRAIT_PERFECT_TRACKER))
		var/diff = 0
		diff += tracking_modifier
		diff += round((world.time - creation_time) / age_penalty_interval, 1)
		var/competence = abs(user.STAPER - 5)
		if(user.mind)
			competence += 5 * user.get_skill_level(/datum/skill/misc/tracking) //Skill is much more relevant for analysis.
		switch(competence - diff)
			if(30 to INFINITY)
				analysis_result = ANALYSIS_PERFECT
			if(20 to 29)
				analysis_result = ANALYSIS_GOOD
			if(10 to 19)
				analysis_result = ANALYSIS_DECENT
			if(0 to 9)
				analysis_result = ANALYSIS_BAD
			if(-INFINITY to 0)
				analysis_result = ANALYSIS_TERRIBLE
	else
		analysis_result = ANALYSIS_PERFECT
	add_knower(user, analysis_result)

//Handles value settings done for a track that need to be done.
/obj/effect/track/proc/handle_creation(mob/living/track_source)
	creator = track_source
	RegisterSignal(track_source, COMSIG_QDELETING, PROC_REF(on_related_mob_deleted), TRUE)
	creation_time = world.time
	track_source.get_track_info(src)
	if(track_source.m_intent == MOVE_INTENT_SNEAK)
		special_movement = "Their creator appears to have been sneaking.."
	else if(track_source.m_intent == MOVE_INTENT_RUN)
		special_movement = "Their creator appears to have been running!"
	switch(track_source.dir)
		if(NORTH)
			facing = "north"
		if(SOUTH)
			facing = "south"
		if(EAST)
			facing = "east"
		if(WEST)
			facing = "west"
		if(NORTHWEST)
			facing = "northwest"
		if(NORTHEAST)
			facing = "northeast"
		if(SOUTHWEST)
			facing = "southwest"
		if(SOUTHEAST)
			facing = "southeast"
	real_image = null
	original_dir = track_source.dir
	expiry_time = world.time + 15 MINUTES //Tracks naturally expire after 15 minutes
	SStracks.add_track(src)

///Adds a viewer without sharing their highlight state with other viewers.
/obj/effect/track/proc/add_knower(mob/living/tracker, competence = 1)
	known_by[tracker] = competence
	RegisterSignal(tracker, COMSIG_QDELETING, PROC_REF(on_related_mob_deleted), override = TRUE)
	if(markable)
		RegisterSignal(tracker, COMSIG_HUMAN_TRACKING_MARK_CHANGED, PROC_REF(update_viewer_image), override = TRUE)
	RegisterSignal(tracker, COMSIG_MOB_LOGIN, PROC_REF(update_viewer_image), override = TRUE)
	RegisterSignal(tracker, COMSIG_MOB_LOGOUT, PROC_REF(clear_viewer_image), override = TRUE)
	update_viewer_image(tracker)

/obj/effect/track/proc/should_highlight(mob/living/tracker)
	if(!markable || !creator || !ishuman(tracker))
		return FALSE
	var/mob/living/carbon/human/H = tracker
	return H.current_mark == creator && (H.get_skill_level(/datum/skill/misc/tracking) >= SKILL_LEVEL_EXPERT || HAS_TRAIT(H, TRAIT_PERFECT_TRACKER))

/obj/effect/track/proc/clear_viewer_image(mob/living/tracker)
	SIGNAL_HANDLER
	var/client/viewer = viewer_clients[tracker]
	if(viewer)
		viewer.images -= viewer_images[tracker]
	viewer_images -= tracker
	viewer_clients -= tracker

/obj/effect/track/proc/update_viewer_image(mob/living/tracker)
	SIGNAL_HANDLER
	if(!(tracker in known_by) || !tracker.client || in_track_pool)
		clear_viewer_image(tracker)
		return
	var/image/template = get_track_image()
	var/desired_state = should_highlight(tracker) ? "tracks_marked" : template.icon_state
	var/image/view_image = viewer_images[tracker]
	if(view_image && viewer_clients[tracker] == tracker.client)
		if(view_image.icon_state != desired_state)
			view_image.icon_state = desired_state
		return
	clear_viewer_image(tracker)
	view_image = image(template)
	view_image.loc = src
	view_image.icon_state = desired_state
	viewer_images[tracker] = view_image
	viewer_clients[tracker] = tracker.client
	tracker.client.images += view_image

/obj/effect/track/proc/remove_knower(mob/living/tracker)
	SIGNAL_HANDLER
	clear_viewer_image(tracker)
	UnregisterSignal(tracker, list(COMSIG_HUMAN_TRACKING_MARK_CHANGED, COMSIG_MOB_LOGIN, COMSIG_MOB_LOGOUT))
	known_by -= tracker
	if(tracker != creator)
		UnregisterSignal(tracker, COMSIG_QDELETING)

/// A creator can also be a viewer; keep both deletion responsibilities on one signal handler.
/obj/effect/track/proc/on_related_mob_deleted(mob/living/source)
	SIGNAL_HANDLER
	if(source == creator)
		clear_creator_reference(source)
	if(source in known_by)
		remove_knower(source)

/obj/effect/track/proc/clear_creator_reference(mob/living/creator_arg)
	SIGNAL_HANDLER
	if(!(creator in known_by))
		UnregisterSignal(creator, COMSIG_QDELETING)
	creator = null
	for(var/mob/living/tracker as anything in known_by)
		update_viewer_image(tracker)

///Called when the track's time expires, at which point it becomes indistinguishable (aka, deleted)
/obj/effect/track/proc/track_expire()
	qdel(src)

/obj/effect/track/examine(mob/user)
	. = ..()
	var/knowledge = known_by[user]
	if(!knowledge)
		return //Huh?
	if(isliving(user))
		update_viewer_image(user)
	. += knowledge_readout(user, knowledge)

/obj/effect/track/proc/knowledge_readout(mob/user, knowledge)
	if(knowledge >= ANALYSIS_DECENT)
		. += "Looks like some [track_type].<br>"
	else
		. += "Looks like some [ambiguous_track_type].<br>"
	. += "This track leads [facing].<br>"
	if(knowledge > ANALYSIS_DECENT)
		var/timepassed = ((world.time - creation_time) * SSticker.station_time_rate_multiplier)
		var/timetext = ""
		var/realtime = round((world.time - creation_time) / 600, 1)
		if(timepassed >= 36000)
			timetext = "[round(timepassed / 36000)] hour[(round(timepassed / 36000)) == 1 ? "" : "s"]"
		else
			timetext = "[round(timepassed / 600)] minute[(round(timepassed / 600)) == 1 ? "" : "s"]"
		. += "These tracks are about [timetext] old. <i>([realtime] minute[realtime == 1 ? "" : "s"] real-time)</i><br>"
		if(depth)
			. += "These tracks are [depth]!<br>"
	if(knowledge > ANALYSIS_GOOD && special_movement)
		. += "[span_danger("[special_movement]")]<br>"
	if(knowledge > ANALYSIS_TERRIBLE && creator == user)
		. += "[span_nicegreen("These are your own tracks!")]<br>"
	if(knowledge >= ANALYSIS_GOOD)
		if(overwrites > 10)
			. += "[span_warning("There are traces of many older tracks here, too..")]<br>"
		else if(overwrites >= 2)
			. += "[span_warning("There are traces of around [overwrites] older tracks here, too..")]<br>"
		if(ishuman(user))
			var/mob/living/carbon/human/H = user
			if(H.current_mark && H.current_mark == creator)
				. += span_nicegreen("This track belongs to your mark.")
			if(!QDELETED(creator) && H.get_skill_level(/datum/skill/misc/tracking) >= SKILL_LEVEL_EXPERT)
				. += span_nicegreen("<i><font size = 2>Right-click this track to Mark its owner.</font></i>")
	return .

///Gets special info for a track relative to a mob, such as type and depth. Override if desiring tracking modifier adjustment.
/mob/living/proc/get_track_info(obj/effect/track/this_track)
	var/mob/living/prototype = type
	this_track.track_type = "[initial(prototype.name)] tracks" //Lets not mess with someone naming their mob.
	this_track.ambiguous_track_type = "beast tracks" //Override proc if your mob has weird tracks.

/mob/living/carbon/human/get_track_info(obj/effect/track/this_track)
	if(!(mobility_flags & MOBILITY_STAND)) //Either pulled or crawling.
		this_track.track_type = "drag marks"
		this_track.track_type = "drag marks"
	else
		if(shoes && (shoes.body_parts_covered & FEET))
			this_track.track_type = "[shoes.name] tracks"
			this_track.ambiguous_track_type = "footwear tracks"
		else
			this_track.track_type = "[dna.species.name] footprints" //Look, I am not going to track the species of every single leg you do surgical malpractice with, so this will do.
			this_track.ambiguous_track_type = "humanoid footprints"

	var/bonus_weight = 0
	if(wear_armor)
		switch(wear_armor.armor_class)
			if(ARMOR_CLASS_HEAVY)
				bonus_weight += 1
			if(ARMOR_CLASS_MEDIUM)
				bonus_weight = 0.5
			else
	if(wear_shirt)
		switch(wear_shirt.armor_class)
			if(ARMOR_CLASS_HEAVY)
				bonus_weight += 1
			if(ARMOR_CLASS_MEDIUM)
				bonus_weight += 0.5
			else
	switch(bonus_weight)
		if(2 to INFINITY)
			this_track.depth = "very deep"
		if(1 to 2)
			this_track.depth = "deep"
		else
	return //This is needed at the moment.

//Checks if the mob should create a track, and creates one if the case (potentially replacing older tracks on the turf)
/mob/living/proc/check_track_creation(turf/new_turf)
	if(!new_turf)
		return //Guh?
	if(isnull(mind))
		return
	if(!(movement_type & GROUND) || (movement_type & (FLOATING|FLYING))) //For some reason some mobs have both ground and flying at once.
		return
	var/probability = round(track_creation_prob(new_turf), 0.1)
	if(!probability)
		return
	if(!prob(probability))
		return
	var/obj/effect/track/old_track
	for(var/obj/effect/track/possible_track in new_turf)
		if(possible_track.type == /obj/effect/track)
			old_track = possible_track
			break
	var/obj/effect/track/new_track = SStracks.get_track(/obj/effect/track, new_turf)
	if(old_track)
		new_track.overwrites = 1 + old_track.overwrites
		SStracks.recycle_track(old_track) // Recycle instead of qdel
	new_track.handle_creation(src)

//Gets the probability of this mob to create a track on the passed turf.
/mob/living/proc/track_creation_prob(turf/new_turf)
	. = new_turf.track_prob
	if(!.)
		return 0
	if(m_intent == MOVE_INTENT_SNEAK)
		var/remaining_mod = 0.7
		if(mind)
			remaining_mod -= 0.1 * get_skill_level(/datum/skill/misc/sneaking)
		. *= remaining_mod
	else if(m_intent == MOVE_INTENT_RUN)
		. *= 3

/mob/living/carbon/human/track_creation_prob(turf/new_turf)
	. = ..()
	if(!.)
		return
	var/bonus_weight = 0
	if(wear_armor)
		switch(wear_armor.armor_class)
			if(ARMOR_CLASS_HEAVY)
				bonus_weight += 0.5
			if(ARMOR_CLASS_MEDIUM)
				bonus_weight = 0.25
			else
	if(wear_shirt)
		switch(wear_shirt.armor_class)
			if(ARMOR_CLASS_HEAVY)
				bonus_weight += 0.5
			if(ARMOR_CLASS_MEDIUM)
				bonus_weight += 0.25
	if(bonus_weight)
		. *= (1 + bonus_weight)

/// Record the evidence at the time of the interaction, including when there is no living actor to Mark.
/proc/leave_structure_clue(turf/location, mob/living/actor, action, obj/item/tool, hand_traces = FALSE, impact_name, impact_kind, launcher_name)
	if(!location)
		return
	var/obj/effect/track/structure/clue = SStracks.get_track(/obj/effect/track/structure, location)
	clue.action_description = action
	if(tool)
		clue.record_tool(tool, actor, hand_traces ? /datum/skill/misc/lockpicking : tool.associated_skill)
	else
		clue.tool_used = impact_name
		clue.tool_used_ambiguous = impact_kind
		clue.launcher_used = launcher_name
	if(hand_traces && ishuman(actor))
		var/mob/living/carbon/human/human = actor
		clue.record_hand_traces(human.gloves)
	clue.handle_creation(actor)

/obj/effect/track/structure
	name = "clue"
	real_icon_state = "tracks_structure"
	markable = FALSE
	base_diff = 7
	age_penalty_interval = 120 SECONDS
	mark_start_message = "You study the clue to pick out the trail."
	var/skill_level
	var/tool_used
	var/tool_used_ambiguous
	var/launcher_used
	var/action_description
	/// With a glove name this is its material. On its own, "bare hands" represents fingerprints.
	var/hand_trace
	var/glove_type

/obj/effect/track/structure/soft_reset()
	..()
	skill_level = null
	tool_used = null
	tool_used_ambiguous = null
	launcher_used = null
	action_description = null
	hand_trace = null
	glove_type = null

/obj/effect/track/structure/proc/record_tool(obj/item/tool, mob/living/actor, skill)
	tool_used = tool.name
	if(skill && !QDELETED(actor))
		skill_level = actor.get_skill_level(skill)
	var/static/list/tool_types = list(/obj/item/rogueweapon/sword, /obj/item/rogueweapon/mace, /obj/item/rogueweapon/spear, /obj/item/rogueweapon/greatsword, /obj/item/rogueweapon/pick, /obj/item/rogueweapon/huntingknife, /obj/item/rogueweapon/whip, /obj/item/lockpick)
	for(var/obj/item/tool_type as anything in tool_types)
		if(istype(tool, tool_type))
			tool_used_ambiguous = initial(tool_type.name)
			break

/obj/effect/track/structure/proc/record_hand_traces(obj/item/gloves)
	if(!gloves)
		hand_trace = "bare hands"
		return
	glove_type = initial(gloves.name)
	if(istype(gloves, /obj/item/clothing/gloves/roguetown/plate) || istype(gloves, /obj/item/clothing/gloves/roguetown/chain) || ispath(gloves.smeltresult, /obj/item/ingot))
		hand_trace = "metal"
	else if(istype(gloves, /obj/item/clothing/gloves/roguetown/leather) || istype(gloves, /obj/item/clothing/gloves/roguetown/otavan) || istype(gloves, /obj/item/clothing/gloves/roguetown/angle) || ispath(gloves.salvage_result, /obj/item/natural/hide))
		hand_trace = "leather"
	else
		hand_trace = "cloth"

/obj/effect/track/structure/handle_creation(mob/living/track_source)
	if(!QDELETED(track_source))
		creator = track_source
		RegisterSignal(creator, COMSIG_QDELETING, PROC_REF(on_related_mob_deleted))
	creation_time = world.time
	real_image = image(icon, src, real_icon_state, ABOVE_OPEN_TURF_LAYER, creator ? creator.dir : SOUTH)
	expiry_time = world.time + 30 MINUTES
	SStracks.add_track(src)

/obj/effect/track/structure/check_reveal(mob/living/user)
	return world.time < expiry_time && ..()

/obj/effect/track/structure/knowledge_readout(mob/user, knowledge)
	if(action_description)
		. += "[action_description]<br>"
	if(tool_used_ambiguous && (knowledge < ANALYSIS_PERFECT || !tool_used))
		. += "Looks like the marks of some kind of <font color = '#0d5381'>[html_encode(tool_used_ambiguous)].</font><br>"
	if(knowledge > ANALYSIS_TERRIBLE && creator == user)
		. += "[span_nicegreen("These are your own tracks!")]<br>"
	if(knowledge < ANALYSIS_DECENT)
		return .
	if(knowledge > ANALYSIS_DECENT)
		var/timepassed = ((world.time - creation_time) * SSticker.station_time_rate_multiplier)
		var/timetext = ""
		var/realtime = round((world.time - creation_time) / 600, 1)
		if(timepassed >= 36000)
			timetext = "[round(timepassed / 36000)] hour[(round(timepassed / 36000)) == 1 ? "" : "s"]"
		else
			timetext = "[round(timepassed / 600)] minute[(round(timepassed / 600)) == 1 ? "" : "s"]"
		. += "These tracks are about [timetext] old. <i>([realtime] minute[realtime == 1 ? "" : "s"] real-time)</i><br>"
	if(knowledge >= ANALYSIS_GOOD)
		if(skill_level)
			. += "The person was at <font color = '#ebebeb'>[SSskills.level_names_plain[skill_level]]</font> skill level with this item.<br>"
		if(hand_trace == "bare hands")
			. += knowledge >= ANALYSIS_PERFECT ? "Clear fingerprints show they worked bare-handed.<br>" : "Fingerprints suggest bare hands.<br>"
		else if(hand_trace)
			. += "The marks suggest [hand_trace] gloves.<br>"
	if(knowledge >= ANALYSIS_PERFECT)
		if(tool_used)
			. += "These marks were left by <font color = '#5ca2d1'>[html_encode(tool_used)].</font><br>"
		if(launcher_used)
			. += "It was fired from <font color = '#5ca2d1'>[html_encode(launcher_used)].</font><br>"
		if(glove_type)
			. += "The glove marks match <font color = '#5ca2d1'>[html_encode(glove_type)].</font><br>"
	if(ishuman(user) && !QDELETED(creator) && can_mark_from_track(user))
		var/mob/living/carbon/human/tracker = user
		if(tracker.get_skill_level(/datum/skill/misc/tracking) >= SKILL_LEVEL_EXPERT)
			. += span_nicegreen("<i><font size = 2>Right-click this clue to Mark whoever left it.</font></i>")
	return .

/// Whether this evidence can start a Mark. Clues can start a Mark without highlighting as footprints.
/obj/effect/track/proc/can_mark_from_track(mob/user)
	return markable

/obj/effect/track/structure/can_mark_from_track(mob/user)
	return world.time < expiry_time && known_by[user] >= ANALYSIS_GOOD

/obj/effect/track/attack_right(mob/user)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.get_skill_level(/datum/skill/misc/tracking) >= SKILL_LEVEL_EXPERT)
			var/static/gone_message = "Whoever left these tracks is no longer here."
			var/mob/living/marked_creator = creator
			var/creator_gone = QDELETED(marked_creator)
			if(creator_gone && markable)
				to_chat(H, span_warning(gone_message))
				return
			if(creator_gone || !can_mark_from_track(H))
				to_chat(H, span_warning("This is not enough to Mark them. I need clearer evidence."))
				return
			to_chat(H, span_info(mark_start_message))
			var/mark_generation = track_generation
			if(do_after(user, (50 - H.STAPER*2), target = src))
				if(QDELETED(src) || QDELETED(H) || track_generation != mark_generation)
					return
				if(QDELETED(marked_creator))
					if(markable && (!creator || creator == marked_creator))
						to_chat(H, span_warning(gone_message))
					return
				if(creator != marked_creator)
					return
				if(H.get_skill_level(/datum/skill/misc/tracking) < SKILL_LEVEL_EXPERT || !can_mark_from_track(H))
					return
				H.set_tracking_mark(marked_creator)
				to_chat(H, span_warning("You've marked this person. Previously discovered tracks have been updated, and you'll notice their new tracks."))
		else
			to_chat(H, span_info("I am not skilled enough for this! (Expert level required)"))

/obj/effect/track/thievescant
	name = "engraved symbols"
	gender = PLURAL
	real_icon_state = "thieves_cant"
	markable = FALSE
	base_diff = 5 //Easier to notice
	var/message

/obj/effect/track/thievescant/soft_reset()
	..()
	message = null
	alpha = initial(alpha)

/obj/effect/track/thievescant/handle_creation(mob/living/track_source, thiefmessage)
	creator = track_source
	RegisterSignal(track_source, COMSIG_QDELETING, PROC_REF(on_related_mob_deleted))
	creation_time = world.time
	track_source.get_track_info(src)
	real_image = image(icon, src, real_icon_state, BULLET_HOLE_LAYER, track_source.dir)
	alpha = 128
	message = thiefmessage
	// Thieves cant engravings persist much longer - 2 hours
	expiry_time = world.time + 2 HOURS
	SStracks.add_track(src)

/obj/effect/track/thievescant/knowledge_readout(mob/user, knowledge)
	if(!user.has_language(/datum/language/thievescant))
		. += "Looks like a bunch of meaningless engravings..."
	else
		. += "An engraved message left by [creator == user ? "me" : "one of my fellows"]. It reads...<br>"
		. += "<font color = '#0d5381'>\"[message]\"</font>"

	return .

/obj/effect/track/thievescant/attack_right(mob/user)
	to_chat(user,span_info("You can't distinguish an object like this."))
	return

#undef ANALYSIS_TERRIBLE
#undef ANALYSIS_BAD
#undef ANALYSIS_DECENT
#undef ANALYSIS_GOOD
#undef ANALYSIS_PERFECT
