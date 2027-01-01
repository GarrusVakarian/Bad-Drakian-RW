#define GNOLL_STEALTH_TIMER 60 SECONDS
#define GNOLL_ABDUCT_TIMER 20 SECONDS
#define GNOLL_ABDUCT_DAMAGE_THRESHOLD 100
/obj/effect/proc_holder/spell/self/claws/gnoll
	name = "Gnoll claws"
	claw_type = /obj/item/rogueweapon/werewolf_claw/gnoll

/obj/effect/proc_holder/spell/self/howl/gnoll
	breaks_invisibility = FALSE
	howl_sounds = list('sound/vo/mobs/gnoll/yeen_howl.ogg')
	howl_sounds_far = list('sound/vo/mobs/hyena/gnoll_distant.ogg')
	howl_antag_type = /datum/antagonist/gnoll
	howl_channels = list(HOWL_CHANNEL_GNOLL) // gnolls only — separate channel from werewolves/druids
	howl_distance_limit = 50
	howl_distance_volume = 25
	howl_prompt_text = "Howl at the bloodied sky..."
	howl_prompt_title = "GORESPAWN"
	howl_announcement_target = "bloodied sky"

/obj/effect/proc_holder/spell/invoked/track_scent
	name = "Track"
	recharge_time = 0.5 SECONDS
	chargetime = 0.1 SECONDS
	breaks_invisibility = FALSE
	overlay_icon = 'icons/mob/actions/gnollmiracles.dmi'
	action_icon = 'icons/mob/actions/gnollmiracles.dmi'
	overlay_state = "sniff"
	invocation_type = "none"
	action_icon_state = "sniff"
	hide_charge_effect = TRUE
	var/datum/weakref/tracked_target_ref = null
	var/list/target_warning_next_by_ref = list()
	var/last_selection
	var/first_warning

/obj/effect/proc_holder/spell/invoked/gnoll_sniff
	parent_type = /obj/effect/proc_holder/spell/invoked/track_scent
	desc = "Graggar has some worthy folks for you, hunt them down! Cast on self to set target, cast to track target, cast on a person to remember their scent temporarily"
	first_warning = "Faint cackles ride the wind. I need to be careful which shadows I tread through lest I find myself hunted!"
	var/shown_hunt_disclaimer = FALSE

/obj/effect/proc_holder/spell/invoked/gnoll_sniff/proc/sync_antag_tracked_target(mob/user, mob/living/target)
	var/datum/antagonist/gnoll/gnoll_antag = user?.mind?.has_antag_datum(/datum/antagonist/gnoll)
	if(!gnoll_antag)
		return
	gnoll_antag.set_tracked_target(target)

/obj/effect/proc_holder/spell/invoked/gnoll_sniff/cast(list/targets, mob/user)
	var/mob/living/target = targets[1]
	var/mob/living/tracked_target = gnoll_tracking_actor(tracked_target_ref?.resolve())

	if(!tracked_target || target == user)
		var/datum/mind/hunter = user.mind
		select_new_target(user)
		if(QDELETED(src) || QDELETED(user) || user.stat == DEAD || user.mind != hunter)
			return FALSE
	else
		give_tracking_directions(user)

	if(is_valid_hunted(target) && target != user)
		tracked_target_ref = WEAKREF(gnoll_tracking_owner(target))
		sync_antag_tracked_target(user, target)
		to_chat(user, span_notice("You catch the scent of <a href='?src=[REF(user)];task=gnoll_view_tracked;'>[html_encode(target.real_name)]</a>. The hunt begins![antagonist_secret_recall_link(user, target, "Gnoll")]"))
		notify_tracked_target(user, target)
		user.playsound_local(get_turf(user), 'sound/vo/mobs/wwolf/sniff.ogg', 50, TRUE)
	else if(!gnoll_tracking_actor(tracked_target_ref?.resolve()))
		sync_antag_tracked_target(user, null)
		to_chat(user, span_warning("[target] isn't something you can hunt."))
		revert_cast()
		return FALSE

	return TRUE

/obj/effect/proc_holder/spell/invoked/gnoll_sniff/proc/select_new_target(mob/user)
	var/list/hunted_targets = list()
	var/list/unwarned_targets = list()
	var/list/combat_targets = list()
	var/list/combat_roles = get_gnoll_tracking_combat_roles()
	var/list/name_counts = list()
	//Allows a fallback, if no hunted targets are available, we can track worthy prey (combat roles) instead.
	for(var/mob/living/carbon/human/human in GLOB.player_list)
		if(human == user || QDELETED(human) || human.stat == DEAD || istype(human, /mob/living/carbon/human/dummy) || !human.mind)
			continue
		var/mob/living/carbon/human/original = gnoll_tracking_owner(human)
		if(original.advsetup || !original.class_equip_finished) // Check setup on the original body.
			continue
		if(HAS_TRAIT(human, TRAIT_GNOLL_HUNTED))
			var/unwarned = is_unwarned_quarry(original)
			add_target_to_list(original, unwarned ? unwarned_targets : hunted_targets, name_counts)
		else if(original.job in combat_roles)
			add_target_to_list(original, combat_targets, name_counts)

	var/previous_selection = last_selection
	var/mob/living/selected_target = choose_quarry(user, hunted_targets, unwarned_targets, combat_targets)
	if(!selected_target)
		return

	if(!shown_hunt_disclaimer)
		to_chat(user, span_notice("You have chosen your first quarry. ") + span_biginfo("Go and see if this one is worthy of your attention. \
									If not, you can always seek out another."))
		shown_hunt_disclaimer = TRUE

	tracked_target_ref = WEAKREF(gnoll_tracking_owner(selected_target))
	sync_antag_tracked_target(user, selected_target)
	to_chat(user, "<span class='notice'>You focus your senses on [html_encode(selected_target.real_name)].</span> [last_selection != previous_selection ? "(<a href='?src=[REF(user)];task=gnoll_view_tracked;'>View</a>)" : ""][antagonist_secret_recall_link(user, selected_target, "Gnoll")]")
	notify_tracked_target(user, selected_target)
	give_tracking_directions(user)

/obj/effect/proc_holder/spell/invoked/track_scent/proc/choose_quarry(mob/user, list/hunted_targets, list/unwarned_targets, list/combat_targets)
	var/list/possible_targets
	var/list/option_groups
	if(length(unwarned_targets) || length(hunted_targets))
		possible_targets = sortTim(unwarned_targets, GLOBAL_PROC_REF(cmp_text_asc)) + sortTim(hunted_targets, GLOBAL_PROC_REF(cmp_text_asc))
		var/static/list/unwarned_group = list("title" = "Prey oblivious to the hunt", "description" = "They receive no warning when you take up their scent.")
		var/static/list/warned_group = list("title" = "Prey that may perceive our gaze", "description" = "They can sense when you take up their scent.")
		option_groups = list()
		for(var/entry in unwarned_targets)
			option_groups[entry] = unwarned_group
		for(var/entry in hunted_targets)
			option_groups[entry] = warned_group
	else
		possible_targets = sortTim(combat_targets, GLOBAL_PROC_REF(cmp_text_asc))

	if(!length(possible_targets))
		to_chat(user, span_warning("The air is stale. No worthy prey walks these lands."))
		return

	var/datum/mind/hunter = user.mind
	var/selection = tgui_input_list(user, "Whose scent shall we follow?", "The Great Hunt", possible_targets, last_selection, strict_modern = !!option_groups, window_width = option_groups ? 420 : null, window_height = option_groups ? 512 : null, option_groups = option_groups)
	if(!selection || QDELETED(src) || QDELETED(user) || user.stat == DEAD || !user.client || user.mind != hunter)
		return

	var/mob/living/selected_owner = possible_targets[selection]
	var/mob/living/selected_target = gnoll_tracking_actor(selected_owner)
	if(!selected_target || selected_target == user)
		to_chat(user, span_warning("That scent slips away before you can lock onto it."))
		return

	last_selection = selection
	return selected_target

/obj/effect/proc_holder/spell/invoked/track_scent/proc/add_target_to_list(mob/living/carbon/human/human, list/target_list, list/name_counts)
	var/base_name = "[human.real_name]"
	var/name_count = (name_counts[base_name] || 0) + 1
	name_counts[base_name] = name_count
	var/class = human.get_class_title()
	var/entry_name = name_count > 1 ? "[base_name] ([name_count])" : base_name
	if(length(class))
		entry_name += " - [class]"

	target_list[entry_name] = human
	return

/obj/effect/proc_holder/spell/invoked/gnoll_sniff/proc/give_tracking_directions(mob/user)
	var/mob/living/tracked_target = gnoll_tracking_actor(tracked_target_ref?.resolve())
	if(!tracked_target)
		to_chat(user, span_warning("The scent has gone cold... your target is no more."))
		tracked_target_ref = null
		sync_antag_tracked_target(user, null)
		return

	send_scent_directions(user, tracked_target)

/obj/effect/proc_holder/spell/invoked/track_scent/proc/send_scent_directions(mob/user, mob/living/tracked_target)
	var/turf/user_turf = get_turf(user)
	var/turf/target_turf = get_turf(tracked_target)

	if(!user_turf || !target_turf)
		return

	var/destination = describe_cross_map_tracking(user_turf, target_turf)
	if(destination)
		to_chat(user, span_notice("I catch [html_encode(tracked_target.real_name)]'s scent [destination]."))
		return

	if(user_turf.z != target_turf.z)
		to_chat(user, span_notice("The scent of [html_encode(tracked_target.real_name)] drifts from [describe_cross_level_tracking(user_turf, target_turf)]."))
	else
		if(user_turf == target_turf)
			to_chat(user, span_boldnotice("The prey is right here! Blood and steel!"))
			return

		var/dist = get_dist(user_turf, target_turf)
		var/dir_text = dir2text(get_dir(user_turf, target_turf))
		if(dist == 1)
			to_chat(user, span_boldnotice("The prey is 1 tile to the [dir_text]! Blood and steel!"))
		else if(dist < 10)
			to_chat(user, span_notice("The scent is thick. They are [dist] tiles to the [dir_text]."))
		else
			to_chat(user, span_notice("You catch a faint whiff of [html_encode(tracked_target.real_name)], [dist] tiles to the [dir_text]."))

/obj/effect/proc_holder/spell/invoked/track_scent/proc/is_unwarned_quarry(mob/living/target)
	return FALSE

/obj/effect/proc_holder/spell/invoked/gnoll_sniff/is_unwarned_quarry(mob/living/target)
	var/mob/living/carbon/human/original = gnoll_tracking_owner(target)
	return istype(original) && !QDELETED(original) && original.gnoll_tracking_unwarned && HAS_TRAIT(original, TRAIT_GNOLL_HUNTED)

/obj/effect/proc_holder/spell/invoked/track_scent/proc/notify_tracked_target(mob/hunter, mob/living/target)
	if(!is_valid_hunted(target))
		return
	if(is_unwarned_quarry(target))
		to_chat(hunter, span_notice("Your quarry feels no hunter's gaze as you take up their scent."))
		return

	var/target_ref = REF(gnoll_tracking_owner(target))
	var/next_warning_time = target_warning_next_by_ref[target_ref]
	if(isnull(next_warning_time))
		target_warning_next_by_ref[target_ref] = world.time + 10 MINUTES
		to_chat(target, span_warning(first_warning))
		return

	if(world.time < next_warning_time)
		return

	target_warning_next_by_ref[target_ref] = world.time + 10 MINUTES
	to_chat(target, span_warning("I feel the gaze of a hunter, they are after me!"))

/obj/effect/proc_holder/spell/invoked/track_scent/proc/is_valid_hunted(atom/candidate)
	if(!isliving(candidate))
		return FALSE
	var/mob/living/target = candidate
	return !QDELETED(target) && target.stat != DEAD

/obj/effect/proc_holder/spell/invoked/abduct
	name = "Abduct"
	desc = "Cast on self to set a destination. Cast on an aggressively grabbed human to teleport them and nearby Gnolls to that destination. Much faster on hunted targets. There is a small blood tax for all gnolls involved, be careful. Pursuers may be able to follow. Can't be cast if damaged severely recently."
	var/turf/destination_turf
	var/blood_loss = 75
	recharge_time = 5 MINUTES
	invocation_type = "emote"
	invocation_emote_self = "<span class='notice'>I rip a tear in reality with my claw!</span>"
	overlay_icon = 'icons/mob/actions/gnollmiracles.dmi'
	action_icon = 'icons/mob/actions/gnollmiracles.dmi'
	overlay_state = "abduct"
	action_icon_state = "abduct"

/obj/effect/proc_holder/spell/invoked/abduct/cast(list/targets, mob/user)
	if(targets[1] == user)
		to_chat(user, span_notice("You begin setting your anchor for abduction."))
		if(do_after(user, 10 SECONDS, target = user))
			destination_turf = get_turf(user)
			to_chat(user, span_notice("You anchor your connection to graggar's plane here. Any abducted will be fetched here."))
		// We are reverting cast because we're only setting the destination.
		revert_cast()
		return FALSE

	var/mob/living/carbon/human/target = targets[1]
	if(!ishuman(target))
		to_chat(user, span_warning("This spell only works on humans or yourself!"))
		revert_cast()
		return FALSE

	if(user.pulling != target || user.grab_state < GRAB_AGGRESSIVE)
		to_chat(user, span_warning("You must have an aggressive grab on [target] to begin the ritual!"))
		revert_cast()
		return FALSE

	// Shouldn't ever prop up, but sanity check!
	if(!destination_turf)
		to_chat(user, span_warning("You haven't set a destination anchor yet!"))
		revert_cast()
		return FALSE

	var/datum/component/gnoll_combat_tracker/tracker = user.GetComponent(/datum/component/gnoll_combat_tracker)
	if(!tracker)
		tracker = user.AddComponent(/datum/component/gnoll_combat_tracker)

	if(tracker.get_recent_damage() > GNOLL_ABDUCT_DAMAGE_THRESHOLD)
		to_chat(user, span_warning("You've taken too much punishment recently to focus on the abduction, you flinch!"))
		revert_cast()
		return FALSE

	// Determine Channel Time
	var/channel_time = 15 SECONDS
	if(HAS_TRAIT(target, TRAIT_GNOLL_HUNTED))
		channel_time = 6 SECONDS

	to_chat(user, span_notice("You begin pulling [target] into graggar's plane"))
	to_chat(target, span_userdanger("The world around you begins to dissolve into a blood scented nightmare!"))
	user.visible_message(span_userdanger("[user] tears a blood red rift into space with a claw, and begins dragging [target] into it!"))
	tracker.channeling_abduction = TRUE

	if(!do_after(user, channel_time, target = target))
		tracker.channeling_abduction = FALSE
		revert_cast()
		return FALSE

	// Extra safety check
	if(tracker.get_recent_damage() > GNOLL_ABDUCT_DAMAGE_THRESHOLD)
		tracker.channeling_abduction = FALSE
		to_chat(user, span_warning("The pain of your wounds disrupts the abduction at the last moment!"))
		revert_cast()
		return FALSE

	// Ritual Execution
	var/turf/origin_turf = get_turf(target)
	var/gnoll_hitchhikers = 0

	do_teleport(user, destination_turf)
	do_teleport(target, destination_turf)

	if(ishuman(user))
		var/mob/living/carbon/human/userashuman = user
		userashuman.set_blood_volume(max(0, userashuman.get_blood_volume() - blood_loss))
	for(var/mob/living/carbon/human/H in range(7, origin_turf))
		if(H.dna?.species?.id == "gnoll" && H != user)
			gnoll_hitchhikers++
			H.set_blood_volume(max(0, H.get_blood_volume() - blood_loss))
			do_teleport(H, destination_turf)
			to_chat(H, span_notice("You are swept along in the wake of the blood abduction!"))

	// Basically, if a gnoll is badass enough to abduct his target alone, no one can follow
	if(gnoll_hitchhikers)
		var/obj/structure/portal_jaunt/portal = new(origin_turf)
		portal.linked_turf = destination_turf
		portal.safe_passage = TRUE
		portal.name = "fading blood rift"
		portal.color = "#570f04"
		portal.max_uses = 1
	new /obj/effect/gibspawner/human/bodypartless(origin_turf, target)

	to_chat(user, span_warning("The ritual is complete. You have brought them to your anchor."))
	tracker.channeling_abduction = FALSE
	return TRUE

/datum/component/gnoll_combat_tracker
	var/damage_taken = 0
	var/last_damage_time = 0
	var/death_loot_given = FALSE
	var/channeling_abduction = FALSE
	/// Only Stalk's own invisibility can survive travel interactions.
	var/stalk_expiry = 0

/datum/component/gnoll_combat_tracker/Initialize()
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	RegisterSignal(parent, COMSIG_MOB_APPLY_DAMGE, PROC_REF(on_damage))
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(parent, COMSIG_MOB_LOGOUT, PROC_REF(cancel_stalk_charge))

/mob/proc/is_gnoll_stalking()
	if(mob_timers[MT_INVISIBILITY] <= world.time || invisibility != SEE_INVISIBLE_LIVING + 3)
		return FALSE
	var/datum/component/gnoll_combat_tracker/tracker = GetComponent(/datum/component/gnoll_combat_tracker)
	return tracker && tracker.stalk_expiry == mob_timers[MT_INVISIBILITY]

/datum/component/gnoll_combat_tracker/proc/cancel_stalk_charge()
	SIGNAL_HANDLER
	var/mob/living/gnoll = parent
	if(gnoll.client?.charging)
		if(!istype(gnoll.client.charging_spell, /obj/effect/proc_holder/spell/invoked/invisibility/gnoll))
			return FALSE
	// Logout can detach the client before the body's charge has been cleaned up.
	else if(!istype(gnoll.ranged_ability, /obj/effect/proc_holder/spell/invoked/invisibility/gnoll) || gnoll.used_intent?.type != INTENT_SPELL || !gnoll.has_movespeed_modifier(MOVESPEED_ID_CHARGING))
		return FALSE
	gnoll.stop_attack()
	return TRUE

/datum/component/gnoll_combat_tracker/proc/on_damage(datum/source, damage, damagetype, def_zone)
	SIGNAL_HANDLER
	var/mob/living/carbon/human/H = parent
	last_damage_time = world.time
	damage_taken += damage
	if(cancel_stalk_charge())
		to_chat(H, span_warning("The pain interrupts my concentration!"))
	// Direct damage can bypass the usual reveal in run_armor_check().
	if(H.is_gnoll_stalking())
		H.break_invisibility()
	else
		H.invisibility = initial(H.invisibility)
	if(channeling_abduction && ishuman(parent) && get_recent_damage() >= GNOLL_ABDUCT_DAMAGE_THRESHOLD)
		// micro stun to break any do_afters
		// Defer to preserve signal behavior. Stun() never sleeps, so INVOKE_ASYNC would run it
		// inline inside this handler. A 0-delay timer preserves the original deferral.
		addtimer(CALLBACK(H, TYPE_PROC_REF(/mob/living, Stun), 1), 0)
		to_chat(H, span_userdanger("The pain interrupts your concentration!"))
		channeling_abduction = FALSE // Reset channel flag

/datum/component/gnoll_combat_tracker/proc/on_death()
	SIGNAL_HANDLER
	cancel_stalk_charge()
	if(!death_loot_given)
		var/obj/item/loot = pick(/obj/item/reagent_containers/food/snacks/rogue/meat/steak/gnoll, /obj/item/roguegem/blood_diamond)
		var/mob/living/gnoll = parent
		new loot(gnoll.loc)
		gnoll.visible_message(span_notice("A piece of [loot.name] is put down by a bloody ethereal hand, poised neatly by the gnoll's corpse."))
		death_loot_given = TRUE

/datum/component/gnoll_combat_tracker/proc/can_cast_stealth()
	// Returns TRUE if 1 minute has passed
	return (world.time >= last_damage_time + GNOLL_STEALTH_TIMER)

/datum/component/gnoll_combat_tracker/proc/get_recent_damage()
	if(world.time >= last_damage_time + GNOLL_ABDUCT_TIMER)
		damage_taken = 0
	return damage_taken

/obj/effect/proc_holder/spell/invoked/invisibility/gnoll
	name = "Stalk"
	desc = "Fade from view until you attack. Charging takes four seconds and slows your movement. Being hit interrupts the charge and prevents you from using Stalk for one minute."
	chargetime = 4 SECONDS
	charging_slowdown = 2
	recharge_time = 2 MINUTES
	overlay_icon = 'icons/mob/actions/gnollmiracles.dmi'
	action_icon = 'icons/mob/actions/gnollmiracles.dmi'
	overlay_state = "stalk"
	action_icon_state = "stalk"

/obj/effect/proc_holder/spell/invoked/invisibility/gnoll/calculate_chargetime(mob/living/user)
	return chargetime

/obj/effect/proc_holder/spell/invoked/invisibility/gnoll/cast_check(skipcharge, mob/user = usr)
	if(isliving(user))
		var/datum/component/gnoll_combat_tracker/tracker = user.GetComponent(/datum/component/gnoll_combat_tracker)
		if(tracker && !tracker.can_cast_stealth())
			if(skipcharge && user.atkswinging == "middle")
				user.stop_attack()
			var/wait = (tracker.last_damage_time + GNOLL_STEALTH_TIMER - world.time) / 10
			to_chat(user, span_warning("Your blood is pumping too fast to use it to shroud yourself! Wait [ceil(wait)] seconds."))
			return FALSE
	return ..()

/obj/effect/proc_holder/spell/invoked/invisibility/gnoll/cast(list/targets, mob/living/user)
	var/mob/living/target = user
	if(!isliving(target))
		return FALSE

	var/datum/component/gnoll_combat_tracker/tracker = user.GetComponent(/datum/component/gnoll_combat_tracker)
	if((tracker && !tracker.can_cast_stealth()) || target.anti_magic_check(TRUE, TRUE))
		revert_cast(user)
		return FALSE

	// Practically indefinite
	var/base_dur = 999 MINUTES

	target.visible_message(span_warning("[target] vanishes into the scent of the hunt!"), span_notice("You vanish, the hunt guides your shadows."))

	animate(target, alpha = 0, time = 1 SECONDS, easing = EASE_IN)
	target.set_invisibility_expiry(world.time + base_dur)
	if(tracker)
		tracker.stalk_expiry = target.mob_timers[MT_INVISIBILITY]
	user.set_mob_invisibility((SEE_INVISIBLE_LIVING)+3) //Gnolls are harder to spot when using their evil magicks.
	addtimer(CALLBACK(target, TYPE_PROC_REF(/mob/living, update_sneak_invis), TRUE), base_dur)
	addtimer(CALLBACK(target, TYPE_PROC_REF(/atom/movable, visible_message), span_warning("[target] lunges out of the shadows!"), span_notice("Your invisibility fades.")), base_dur)

	return TRUE

#undef GNOLL_STEALTH_TIMER
#undef GNOLL_ABDUCT_TIMER
#undef GNOLL_ABDUCT_DAMAGE_THRESHOLD
