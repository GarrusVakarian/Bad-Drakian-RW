/obj/effect/proc_holder/spell/self/howl
	name = "Howl"
	desc = "Howl to the moon to communicate with my fellow wolves. Do beware, those versed in beasttongue may be listening."
	overlay_state = "howl"
	antimagic_allowed = TRUE
	recharge_time = 600 //1 minute
	ignore_cockblock = TRUE
	var/use_language = FALSE
	var/list/howl_sounds = list('sound/vo/mobs/wwolf/howl (1).ogg','sound/vo/mobs/wwolf/howl (2).ogg')
	var/list/howl_sounds_far = list('sound/vo/mobs/wwolf/howldist (1).ogg','sound/vo/mobs/wwolf/howldist (2).ogg')
	var/howl_antag_type = /datum/antagonist/werewolf
	// Who can hear this howl. Use HOWL_CHANNEL_* constants. Default: werewolves and druids.
	var/list/howl_channels = list(HOWL_CHANNEL_WEREWOLF, HOWL_CHANNEL_DRUID)
	var/howl_distance_limit = 50
	var/howl_distance_volume = 50
	var/howl_prompt_text = "Howl at the hidden moon..."
	var/howl_prompt_title = "MOONCURSED"
	var/howl_announcement_target = "hidden moon"

/obj/effect/proc_holder/spell/self/howl/proc/is_druid_howl_listener(mob/player)
	if(!player?.mind)
		return FALSE

	if(player.mind.assigned_role == "Druid" || player.mind.assigned_role == "Druidess")
		return TRUE

	var/mob/living/carbon/human/human_player = player
	if(istype(human_player) && human_player.patron?.type == /datum/patron/divine/dendor && player.mind.assigned_role == "Acolyte")
		return TRUE

	if(player.mind.get_spell(/obj/effect/proc_holder/spell/self/howl/call_of_the_moon))
		return TRUE

	return FALSE

/obj/effect/proc_holder/spell/self/howl/cast(mob/user = usr)
	..()
	var/message = sanitize(input(howl_prompt_text, howl_prompt_title) as text|null)
	if(!message) return
	var/formatted_message = parsemarkdown_basic(message, limited = TRUE, barebones = TRUE)

	var/datum/antagonist/antag_data = user.mind.has_antag_datum(howl_antag_type)

	// sound played for owner
	playsound(user, pick(howl_sounds_far), 75, TRUE)

	for(var/mob/player in GLOB.player_list)

		if(!player.mind) continue
		if(isbrain(player)) continue
		var/speaker_name = (!istype(user, /mob/living/carbon/human/species/werewolf) && antag_data && hasvar(antag_data, "wolfname")) ? antag_data:wolfname : user.real_name

		// Admin ghost visibility
		if(IsAdminGhost(player))
			to_chat(player, span_notice("[speaker_name] howls to the [howl_announcement_target]: [formatted_message]"))
			continue

		// Check each named channel to see if this player qualifies to hear the howl
		var/can_hear = FALSE
		if(HOWL_CHANNEL_WEREWOLF in howl_channels)
			can_hear = can_hear || player.mind.has_antag_datum(/datum/antagonist/werewolf)
		if(HOWL_CHANNEL_DRUID in howl_channels)
			can_hear = can_hear || is_druid_howl_listener(player)
		if(HOWL_CHANNEL_GNOLL in howl_channels)
			can_hear = can_hear || player.mind.has_antag_datum(/datum/antagonist/gnoll)
		if(can_hear)
			// Keep the heading bold while allowing emphasis within the message itself.
			to_chat(player, span_boldannounce("[speaker_name] howls to the [howl_announcement_target]: <span style='font-weight: normal'>[formatted_message]</span>"))

		//sound played for other players
		if(player == user) continue
		var/player_distance = get_dist(player, user)
		if(player_distance > 7 && player_distance <= howl_distance_limit)
			player.playsound_local(get_turf(player), pick(howl_sounds_far), howl_distance_volume, FALSE, pressure_affected = FALSE)

	user.log_message("howls: [message] ([howl_antag_type])", LOG_GAME)

/obj/effect/proc_holder/spell/self/claws
	name = "Lupine Claws"
	desc = "Unsheathe your claws"
	overlay_state = "claws"
	antimagic_allowed = TRUE
	recharge_time = 20 //2 seconds
	ignore_cockblock = TRUE
	var/list/extended_claw_record = list(FALSE, FALSE)
	var/claw_type = /obj/item/rogueweapon/werewolf_claw

/obj/effect/proc_holder/spell/self/claws/cast(list/targets, mob/user)
	. = ..()
	var/list/current_hands = list(FALSE, FALSE)
	current_hands[LEFT_HANDS] = user.get_item_for_held_index(LEFT_HANDS)
	current_hands[RIGHT_HANDS] = user.get_item_for_held_index(RIGHT_HANDS)
	var/extending_claws = FALSE
	// note the potential (and intentional) double negative for having a hand for that index; if you're missing
	// that arm, we need to return a truthy value to flip into a falsy value, so you don't try to extend claws
	// if you're missing one arm and trying to free up the other hand from your current claws
	if(!(current_hands[LEFT_HANDS] || !user.has_hand_for_held_index(LEFT_HANDS)) || !(current_hands[RIGHT_HANDS] || !user.has_hand_for_held_index(RIGHT_HANDS)))
		extending_claws = TRUE
	//LEFT_HANDS = 1, RIGHT_HANDS = 2, see code/__DEFINES/inventory.dm
	for(var/hand_index = 1, hand_index < 3, hand_index++)
		var/current_item = current_hands[hand_index]
		if(extending_claws)
			// don't try to force a claw into a hand holding something, like a succulent limb inconveniently
			// attached to a victim
			if(current_hands[hand_index])
				continue
			// don't try to force a claw into a hand that was detached from you, non-succulently
			if(!user.has_hand_for_held_index(hand_index))
				continue
			var/new_claw
			if(hand_index == LEFT_HANDS)
				var/left_claw_path = text2path("[claw_type]/left")
				new_claw = new left_claw_path(user)
				user.put_in_l_hand(new_claw)
				extended_claw_record[LEFT_HANDS] = new_claw
			else
				var/right_claw_path = text2path("[claw_type]/right")
				new_claw = new right_claw_path(user)
				user.put_in_r_hand(new_claw)
				extended_claw_record[RIGHT_HANDS] = new_claw
			RegisterSignal(new_claw, COMSIG_QDELETING, PROC_REF(clear_claw_entry))
			continue
		var/claw_entry = extended_claw_record[hand_index]
		if(claw_entry && current_item != claw_entry)
			var/msg = "[user] held item wasn't extended_claw_entry as expected; Expected: [claw_entry], Got: [current_item]"
			log_admin(msg)
			log_runtime(msg)
		if(istype(current_item, claw_type))
			if(!claw_entry)
				var/msg = "[user] had a werewolf claw that wasn't being tracked by the claw entries: [current_item]"
				log_admin(msg)
				log_runtime(msg)
			user.temporarilyRemoveItemFromInventory(I = current_item, force = TRUE)
			qdel(current_item)
		extended_claw_record[hand_index] = FALSE		
	return TRUE

/obj/effect/proc_holder/spell/self/claws/proc/clear_claw_entry(datum/source)
	SIGNAL_HANDLER
	var/claw_index = extended_claw_record.Find(source)
	if(claw_index)
		extended_claw_record[claw_index] = FALSE

/obj/effect/proc_holder/spell/invoked/werewolf_sniff
	parent_type = /obj/effect/proc_holder/spell/invoked/track_scent
	desc = "Cast on yourself to choose someone marked for werewolves, or on a marked person to take up their scent. Cast on the ground to follow the trail."
	first_warning = "A distant howl breaks the silence. A werewolf has caught my scent!"
	clothes_req = FALSE
	antimagic_allowed = TRUE
	ignore_cockblock = TRUE
	associated_skill = null

/obj/effect/proc_holder/spell/invoked/werewolf_sniff/proc/can_track_target(mob/user, mob/living/carbon/human/target)
	if(!istype(target) || target == user || !is_valid_hunted(target) || target.mind?.current != target)
		return FALSE
	if(!HAS_TRAIT(target, TRAIT_WEREWOLF_HUNTED) || istype(target, /mob/living/carbon/human/dummy) || istype(target, /mob/living/carbon/human/species/werewolf))
		return FALSE
	var/mob/living/carbon/human/original = target.get_shapeshift_owner()
	return original && original != user && !original.advsetup && original.class_equip_finished && HAS_TRAIT(original, TRAIT_WEREWOLF_HUNTED)

/obj/effect/proc_holder/spell/invoked/werewolf_sniff/is_unwarned_quarry(mob/living/carbon/human/target)
	var/mob/living/carbon/human/original = target.get_shapeshift_owner()
	return original?.werewolf_tracking_unwarned && HAS_TRAIT(original, TRAIT_WEREWOLF_HUNTED)

/obj/effect/proc_holder/spell/invoked/werewolf_sniff/proc/get_tracked_target(mob/user)
	if(!is_transformed_werewolf(user))
		return null
	var/mob/living/target = gnoll_tracking_actor(tracked_target_ref?.resolve())
	if(!can_track_target(user, target))
		tracked_target_ref = null
		return null
	return target

/obj/effect/proc_holder/spell/invoked/werewolf_sniff/proc/select_new_target(mob/user)
	var/list/hunted_targets = list()
	var/list/unwarned_targets = list()
	var/list/name_counts = list()
	for(var/mob/living/carbon/human/candidate in GLOB.player_list)
		if(!can_track_target(user, candidate))
			continue
		add_target_to_list(candidate.get_shapeshift_owner(), is_unwarned_quarry(candidate) ? unwarned_targets : hunted_targets, name_counts)
	return choose_quarry(user, hunted_targets, unwarned_targets, list())

/obj/effect/proc_holder/spell/invoked/werewolf_sniff/cast(list/targets, mob/user)
	if(!is_transformed_werewolf(user))
		return FALSE
	var/atom/clicked = targets[1]
	var/mob/living/carbon/human/quarry
	if(clicked == user)
		quarry = select_new_target(user)
		if(QDELETED(src) || !is_transformed_werewolf(user))
			return FALSE
		// Consume the self-click even on cancellation, or the middle-click intent can reopen the picker.
		if(QDELETED(quarry) || !quarry.client)
			return TRUE
	else if(isliving(clicked))
		quarry = clicked
	else
		quarry = get_tracked_target(user)
		if(!quarry)
			to_chat(user, span_warning("I have no trail to follow. I must focus on myself to choose a scent."))
			return FALSE
		send_scent_directions(user, quarry)
		return TRUE

	if(!can_track_target(user, quarry))
		to_chat(user, span_warning("I catch no trace of Dendor's mark."))
		return clicked == user
	tracked_target_ref = WEAKREF(quarry.get_shapeshift_owner())
	to_chat(user, span_notice("I catch the scent of <a href='?src=[REF(user)];task=werewolf_view_tracked;'>[html_encode(quarry.real_name)]</a>. The hunt begins!"))
	notify_tracked_target(user, quarry)
	user.playsound_local(get_turf(user), 'sound/vo/mobs/wwolf/sniff.ogg', 50, TRUE)
	send_scent_directions(user, quarry)
	return TRUE

/mob/living/carbon/human/proc/werewolf_view_tracked_char()
	set name = "Remember Your Prey"
	set category = "Werewolf"
	set desc = "View your Track target's flavortext panel."
	var/datum/antagonist/werewolf/wolf = mind?.has_antag_datum(/datum/antagonist/werewolf)
	var/obj/effect/proc_holder/spell/invoked/werewolf_sniff/tracking = wolf?.get_tracking_spell()
	var/mob/living/carbon/human/quarry = tracking?.get_tracked_target(src)
	if(!quarry)
		to_chat(src, span_warning("I have no scent to remember."))
		return
	var/datum/examine_panel/panel = new(quarry)
	panel.viewing = src
	panel.ui_interact(src)

/obj/effect/proc_holder/spell/invoked/voluntary_bite
	name = "Voluntary Bite"
	desc = "Offer the verevolf's curse to a willing person beside me. They must accept the bite to become a verevolf."
	overlay_state = "tamebeast"
	range = 1
	clothes_req = FALSE
	invocation_type = "none"
	antimagic_allowed = TRUE
	ignore_cockblock = TRUE
	associated_skill = null
	recharge_time = 6 MINUTES
	is_cdr_exempt = TRUE

/obj/effect/proc_holder/spell/invoked/voluntary_bite/cast(list/targets, mob/living/user)
	if(!user)
		return FALSE
	var/mob/living/carbon/human/target = LAZYACCESS(targets, 1)
	if(!ishuman(user) || !istype(target) || !target.can_receive_werewolf_bite(user))
		to_chat(user, span_warning("I must be in beast form beside an awake, willing soul who can receive the curse."))
		revert_cast(user)
		return FALSE
	if(target.werewolf_bite_pending)
		to_chat(user, span_warning("They are already deciding whether to accept the curse."))
		revert_cast(user)
		return FALSE
	user.visible_message(span_warning("[user] offers [target] the verevolf's curse through a deliberate bite."), span_notice("I offer [target] the verevolf's curse."))
	log_combat(user, target, "offered a voluntary werewolf bite")
	target.offer_werewolf_bite(user)
	return TRUE

/obj/effect/proc_holder/spell/invoked/shiftback
	name = "Give In To Daylight"
	desc = "Allows daylight to revert my verevolf form to normal."
	overlay_state = "tamebeast"
	clothes_req = FALSE
	human_req = FALSE
	chargedrain = 0
	chargetime = 5 SECONDS
	invocation_type = "none"
	antimagic_allowed = TRUE
	ignore_cockblock = TRUE
	recharge_time = 5 SECONDS
	cooldown_min = 50
	action_icon_state = "shapeshift"

/obj/effect/proc_holder/spell/invoked/shiftback/calculate_chargetime(mob/living/user)
	return chargetime

/obj/effect/proc_holder/spell/invoked/shiftback/cast(list/targets, mob/user)
	if(!user)
		return
	if(!user.mind)
		return // bad
	var/datum/antagonist/werewolf/antag_data = user.mind.has_antag_datum(/datum/antagonist/werewolf)
	if(!antag_data)
		to_chat(user, span_warning("I lacketh thine connectte to the varvolf curse!"))
		return // whatever
	if(!antag_data.transformed)
		to_chat(user, span_warning("I possess my mundane form already, and I cannot force the curse myself. I must wait for night."))
		return
	
	// can go one of a few ways, while wolf:
	// at night, where theyd need to wait for day to take effect
	// at day, where it'd take effect soon
	// at day, while untransforming, to cancel the transformation
	// off to on, easy
	// on to off, extra stuff i guess?
	var/untfing = antag_data.untransforming
	var/is_day = GLOB.tod != "night"
	antag_data.ready_to_untransform = !antag_data.ready_to_untransform

	if(antag_data.ready_to_untransform) // was off, now on
		if(is_day)
			to_chat(user, span_notice("I release my hold on this cursed form, and allow daytime to return me to mundanity."))
		else
			to_chat(user, span_notice("I release my hold on this cursed form, and when day breaks it shall return me to mundanity."))
	else // was on, turn off
		if(untfing) // will end up aborting the tf
			to_chat(user, span_notice("I fight back against the daylight, returning my hold on this cursed form.")) // should be dramatic enough
		else
			to_chat(user, span_notice("I steel my resolve to maintain my cursed form, daytime shall not rob me of my claws and fur.")) // should be dramatic enough
		antag_data.abort_untransformation(user) // either works
	return TRUE

